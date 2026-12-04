/* AWDL Manager: macOS-only, root-owned launchd service. No external dependencies. */
#include "policy.h"
#include "discovery.h"
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <net/if.h>
#include <net/route.h>
#include <poll.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <syslog.h>
#include <time.h>
#include <unistd.h>
#include "control.h"

#define MODE_PATH "/Library/PrivilegedHelperTools/io.github.awdlmanager/mode"
#define FALLBACK_MS 5000
#define MIN_INTERVAL_MS 250
static volatile sig_atomic_t stopping=0, changed=0;
static char *const safe_env[]={"PATH=/usr/bin:/bin:/usr/sbin:/sbin", "LANG=C", NULL};
static void on_signal(int s) { if(s==SIGHUP) changed=1; else stopping=1; }
static int64_t now_ms(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC,&t); return (int64_t)t.tv_sec*1000+t.tv_nsec/1000000; }
static bool valid_target(const char *target) {
    struct in_addr addr;
    if(inet_pton(AF_INET,target,&addr)!=1) return false;
    uint32_t a=ntohl(addr.s_addr);
    return (a>>24)!=0 && (a>>24)!=127 && (a>>24)<224;
}
static bool valid_config(const char *target,const char *wifi,const char *wired) {
    if(!valid_target(target) || !valid_iface(wifi)) return false;
    if(!strcmp(wired,"-")) return true;
    if(!*wired || strlen(wired)>255 || contains_iface(wired,wifi)) return false;
    const char *p=wired;
    while(*p) {
        const char *q=strchr(p,','); size_t len=q?(size_t)(q-p):strlen(p);
        char tmp[16]; if(!len || len>=sizeof tmp) return false;
        memcpy(tmp,p,len); tmp[len]=0; if(!valid_iface(tmp)) return false;
        if(!q) return true;
        p=q+1;
    }
    return false;
}
static mode_t_awdl read_mode(void) {
    int fd=open(MODE_PATH,O_RDONLY|O_NOFOLLOW|O_CLOEXEC);
    if(fd<0) return MODE_UNKNOWN;
    struct stat st; char buf[16]; ssize_t n=-1;
    if(fstat(fd,&st)==0 && S_ISREG(st.st_mode) && st.st_uid==0 && !(st.st_mode&022)) n=read(fd,buf,sizeof buf-1);
    close(fd); if(n<=0 || n==(ssize_t)sizeof buf-1) return MODE_UNKNOWN;
    buf[n]=0; buf[strcspn(buf,"\r\n")]=0; return parse_mode(buf);
}
static bool interface_flags(const char *name, short *flags) {
    int fd=socket(AF_INET,SOCK_DGRAM,0); if(fd<0) return false;
    struct ifreq req; memset(&req,0,sizeof req); snprintf(req.ifr_name,sizeof req.ifr_name,"%s",name);
    bool ok=ioctl(fd,SIOCGIFFLAGS,&req)==0; if(ok) *flags=req.ifr_flags;
    close(fd); return ok;
}
static int wait_child(pid_t pid) {
    int st; pid_t r; do {r=waitpid(pid,&st,0);} while(r<0 && errno==EINTR);
    return r==pid && WIFEXITED(st)?WEXITSTATUS(st):-1;
}
/* Bounded route query. No shell, no inherited environment, no DNS lookup. */
static bool route_iface(const char *target,char out[16]) {
    int fds[2]; if(pipe(fds)<0) return false;
    posix_spawn_file_actions_t fa;
    if(posix_spawn_file_actions_init(&fa)!=0) {close(fds[0]);close(fds[1]);return false;}
    int rc=posix_spawn_file_actions_adddup2(&fa,fds[1],STDOUT_FILENO);
    rc|=posix_spawn_file_actions_addclose(&fa,fds[0]); rc|=posix_spawn_file_actions_addclose(&fa,fds[1]);
    rc|=posix_spawn_file_actions_addopen(&fa,STDERR_FILENO,"/dev/null",O_WRONLY,0);
    char *argv[]={"route","-n","get","-inet",(char *)target,NULL}; pid_t pid;
    if(!rc) rc=posix_spawn(&pid,"/sbin/route",&fa,NULL,argv,safe_env);
    posix_spawn_file_actions_destroy(&fa); close(fds[1]);
    if(rc) {close(fds[0]);return false;}
    char buf[4096]; size_t used=0; bool eof=false; int64_t deadline=now_ms()+1000;
    while(used<sizeof buf-1) {
        int64_t left=deadline-now_ms(); if(left<=0) break;
        struct pollfd p={.fd=fds[0],.events=POLLIN};
        int r=poll(&p,1,(int)left); if(r<0 && errno==EINTR) continue; if(r<=0) break;
        ssize_t n=read(fds[0],buf+used,sizeof buf-1-used);
        if(n==0) {eof=true;break;} if(n<0) {if(errno==EINTR)continue;break;} used+=(size_t)n;
    }
    close(fds[0]); if(!eof) kill(pid,SIGKILL); int st=wait_child(pid); buf[used]=0;
    return eof && st==0 && parse_route(buf,out);
}
/* Keep the normal physical route path unchanged. If it fails (e.g. a VPN
 * owns the global IPv4 route), collect a single distinct physical gateway
 * from active service state, then query its real, unscoped route. Do not
 * choose Ethernet merely because its cable is connected. */
static link_t active_link(const char *iface) {
    short f;
    if(!interface_flags(iface,&f) || !(f&IFF_UP) || !(f&IFF_RUNNING)) return LINK_UNKNOWN;
    return discover_link(iface);
}
static link_t automatic_link(SCDynamicStoreRef store,char iface[16]) {
    char gateway[INET_ADDRSTRLEN];
    if(discover_router(store,gateway,sizeof gateway) && valid_target(gateway) && route_iface(gateway,iface)) {
        link_t link=active_link(iface);
        if(link!=LINK_UNKNOWN) return link;
    }
    CFDictionaryRef services=discover_ipv4_services(store);
    if(!services) return LINK_UNKNOWN;
    /* A bounded snapshot; no network traffic, no scanning, no DNS. */
    CFIndex count=CFDictionaryGetCount(services);
    if(count<=0 || count>64) {CFRelease(services);return LINK_UNKNOWN;}
    const void *values[64];
    CFDictionaryGetKeysAndValues(services,NULL,values);
    char candidate[16]="", eligible[64][16];
    size_t used=0;
    bool ambiguous=false;
    for(CFIndex i=0;i<count;i++) {
        CFTypeRef v=values[i];
        if(CFGetTypeID(v)!=CFDictionaryGetTypeID()) continue;
        CFDictionaryRef service=(CFDictionaryRef)v;
        char name[16],router[16];
        if(!service_string(service,CFSTR("InterfaceName"),name,sizeof name) ||
           !service_string(service,CFSTR("Router"),router,sizeof router) ||
           !valid_target(router) || active_link(name)==LINK_UNKNOWN) continue;
        if(!merge_gateway(candidate,router)) {ambiguous=true;break;}
        strcpy(eligible[used++],name);
    }
    CFRelease(services);
    if(ambiguous || !used) return LINK_UNKNOWN;
    char actual[16];
    if(!route_iface(candidate,actual)) return LINK_UNKNOWN;
    /* The route must resolve to one of the services which declared the
     * gateway. A tunnel or an unrelated adapter is not a physical answer. */
    for(size_t i=0;i<used;i++) {
        if(strcmp(actual,eligible[i])) continue;
        link_t link=active_link(actual);
        if(link!=LINK_UNKNOWN) {strcpy(iface,actual);return link;}
    }
    return LINK_UNKNOWN;
}
static link_t configured_link(const char *target,const char *wifi,const char *wired,char iface[16]) {
    short f;
    if(valid_target(target) && route_iface(target,iface) && interface_flags(iface,&f) && (f&IFF_UP) && (f&IFF_RUNNING))
        return classify(iface,wifi,wired);
    return LINK_UNKNOWN;
}

static bool set_awdl(bool up) {
    /* Fixed command and fixed interface; no shell, no arbitrary arguments. */
    char *argv[]={"ifconfig","awdl0",up?"up":"down",NULL}; pid_t pid;
    int rc=posix_spawn(&pid,"/sbin/ifconfig",NULL,NULL,argv,safe_env);
    return rc==0 && wait_child(pid)==0;
}
/* Darwin routing messages begin with length, version, and type. Ignore GET
 * replies (including our own route queries) to avoid feedback loops. */
static bool relevant_message(const unsigned char *buf, size_t n) {
    if(n<4 || buf[2]!=RTM_VERSION) return false;
    switch(buf[3]) {
        case RTM_IFINFO: case RTM_ADD: case RTM_DELETE: case RTM_CHANGE:
        case RTM_NEWADDR: case RTM_DELADDR:
#ifdef RTM_IFINFO2
        case RTM_IFINFO2:
#endif
#ifdef RTM_IFANNOUNCE
        case RTM_IFANNOUNCE:
#endif
            return true;
        default: return false;
    }
}
static int open_route_socket(void) {
    int fd=socket(PF_ROUTE,SOCK_RAW,0); if(fd<0) return -1;
    int f=fcntl(fd,F_GETFL); if(f<0 || fcntl(fd,F_SETFL,f|O_NONBLOCK)<0 || fcntl(fd,F_SETFD,FD_CLOEXEC)<0) {close(fd);return -1;}
    return fd;
}
/* Read-only diagnostic: same route and interface classifiers as the daemon.
 * This runs unprivileged only on menu open, never alters policy or AWDL. */
static int inspect_network(int argc, char **argv) {
    bool explicit_config=argc==5;
    if(argc!=2 && !explicit_config) return 2;
    if(explicit_config && !valid_config(argv[2],argv[3],argv[4])) return 2;
    SCDynamicStoreRef store=explicit_config?NULL:SCDynamicStoreCreate(NULL,CFSTR("AWDLManagerInspect"),NULL,NULL);
    char iface[16]="-";
    link_t link=explicit_config?configured_link(argv[2],argv[3],argv[4],iface):automatic_link(store,iface);
    if(store) CFRelease(store);
    printf("%s %s\n",link==LINK_WIFI?"wifi":link==LINK_WIRED?"wired":"unknown",valid_iface(iface)?iface:"-");
    return 0;
}

int main(int argc,char **argv) {
    if(argc>=2 && !strcmp(argv[1],"--request")) return argc==3?control_request(argv[2]):2;
    if(argc>=2 && !strcmp(argv[1],"--inspect-network")) return inspect_network(argc,argv);
    bool automatic=argc==1 || (argc==2 && !strcmp(argv[1],"--auto-detect"));
    bool validate=argc==5 && !strcmp(argv[1],"--validate");
    int i=validate?2:1;
    if(!automatic && (argc!=i+3 || !valid_config(argv[i],argv[i+1],argv[i+2]))) {
        fprintf(stderr,"Usage: awdl-manager [--auto-detect] or [--validate] IPv4-target wifi-interface wired-interface-list-or--\n"); return 2;
    }
    if(validate) return 0;
    if(geteuid()!=0) {fprintf(stderr,"Must run as root via launchd\n");return 1;}
    const char *target=automatic?NULL:argv[i],*wifi=automatic?NULL:argv[i+1],*wired=automatic?NULL:argv[i+2];
    SCDynamicStoreRef store=automatic?SCDynamicStoreCreate(NULL,CFSTR("AWDLManager"),NULL,NULL):NULL;
    struct sigaction sa; memset(&sa,0,sizeof sa); sa.sa_handler=on_signal; sigemptyset(&sa.sa_mask);
    sigaction(SIGTERM,&sa,NULL);sigaction(SIGINT,&sa,NULL);sigaction(SIGHUP,&sa,NULL);
    openlog("AWDLManager",LOG_PID,LOG_DAEMON);
    int control_fd=control_listener();
    if(control_fd<0) syslog(LOG_NOTICE,"Mode control socket unavailable; sudo CLI remains available");
    int64_t next_control=0;
    int fd=-1; int64_t next=0,last=-MIN_INTERVAL_MS; bool pending=true, restored=false;
    action_t previous=ACTION_NONE; mode_t_awdl previous_mode=MODE_UNKNOWN;
    while(!stopping) {
        int64_t now=now_ms(); if(changed){changed=0;pending=true;}
        if(now>=next) pending=true;
        if(pending && now-last>=MIN_INTERVAL_MS) {
            if(fd<0) fd=open_route_socket();
            mode_t_awdl mode=read_mode(); link_t link=LINK_UNKNOWN; char iface[16]; short f;
            if(mode==MODE_AUTO) {
                if(automatic && !store) store=SCDynamicStoreCreate(NULL,CFSTR("AWDLManager"),NULL,NULL);
                link=automatic?automatic_link(store,iface):configured_link(target,wifi,wired,iface);
            }
            action_t action=policy(mode,link);
            if(action!=previous || mode!=previous_mode) {syslog(LOG_NOTICE,"policy: mode=%d link=%d action=%d",mode,link,action);restored=false;}
            if(interface_flags("awdl0",&f)) {
                bool up=(f&IFF_UP)!=0;
                if(action==ACTION_BLOCK && up) {
                    if(set_awdl(false)) syslog(LOG_NOTICE,"AWDL disabled"); else syslog(LOG_WARNING,"AWDL disable failed");
                } else if(action==ACTION_ALLOW && !restored) {
                    /* Allow restores once on entering mode; never forces AWDL up repeatedly. */
                    if(!up && !set_awdl(true)) syslog(LOG_WARNING,"AWDL restore failed; OS remains in control");
                    restored=true;
                }
            }
            previous=action;previous_mode=mode; last=now_ms();next=last+FALLBACK_MS;pending=false;
        }
        now=now_ms(); int64_t due=pending?last+MIN_INTERVAL_MS:next;
        int timeout=(int)(due>now?due-now:0); if(timeout>FALLBACK_MS) timeout=FALLBACK_MS;
        bool accept_ready=control_fd>=0 && now>=next_control;
        if(control_fd>=0 && !accept_ready && next_control-now<timeout) timeout=(int)(next_control-now);
        struct pollfd p[2]={{.fd=fd,.events=POLLIN},{.fd=accept_ready?control_fd:-1,.events=POLLIN}};
        int r=poll(p,2,timeout);
        if(r>0 && (p[1].revents&(POLLERR|POLLHUP|POLLNVAL))) {
            close(control_fd); control_fd=-1;
        } else if(r>0 && (p[1].revents&POLLIN)) {
            if(control_accept(control_fd)) pending=true;
            next_control=now_ms()+MIN_INTERVAL_MS;
        }
        if(r>0 && (p[0].revents&(POLLERR|POLLHUP|POLLNVAL))) {close(fd);fd=-1;pending=true;}
        else if(r>0 && (p[0].revents&POLLIN)) {
            /* Relevant interface/route changes; bounded drain and debounce. */
            unsigned char buf[8192];
            for(int n=0;n<64;n++) {
                ssize_t len=read(fd,buf,sizeof buf);
                if(len<=0) break;
                if(relevant_message(buf,(size_t)len)) pending=true;
            }
        } else if(r<0 && errno!=EINTR) {if(fd>=0)close(fd);fd=-1;pending=true;}
    }
    if(fd>=0) close(fd);
    if(control_fd>=0) close(control_fd);
    if(store) CFRelease(store);
    closelog();
    return 0;
}
