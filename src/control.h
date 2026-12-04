#ifndef AWDL_CONTROL_H
#define AWDL_CONTROL_H
/* Narrow local capability: the active console administrator (any process
 * of that UID) or root may request only three predefined modes. */
#include <launch.h>
#include <membership.h>
#include <grp.h>
#include <sys/un.h>
#define CONTROL_DIR "/Library/PrivilegedHelperTools/io.github.awdlmanager"
#define CONTROL_PATH CONTROL_DIR "/control.sock"
static bool control_dir_secure(void) {
    const char *paths[]={"/Library","/Library/PrivilegedHelperTools",CONTROL_DIR};
    for(size_t i=0;i<sizeof paths/sizeof paths[0];i++) {
        struct stat st;
        if(lstat(paths[i],&st)!=0 || !S_ISDIR(st.st_mode) || st.st_uid!=0 || (st.st_mode&022)) return false;
    }
    return true;
}
static char control_byte(const char *s) {
    return !strcmp(s,"auto")?'A':!strcmp(s,"block")?'B':!strcmp(s,"allow")?'L':0;
}
static const char *control_mode(char c) {
    return c=='A'?"auto":c=='B'?"block":c=='L'?"allow":NULL;
}
static bool control_fd_setup(int fd) {
    int flags=fcntl(fd,F_GETFL),yes=1;
    return flags>=0 && fcntl(fd,F_SETFL,flags|O_NONBLOCK)==0 &&
        fcntl(fd,F_SETFD,FD_CLOEXEC)==0 &&
        setsockopt(fd,SOL_SOCKET,SO_NOSIGPIPE,&yes,sizeof yes)==0;
}
static bool control_ready(int fd,short events,int timeout) {
    struct pollfd p={.fd=fd,.events=events};
    return poll(&p,1,timeout)>0 && (p.revents&events)!=0;
}
static int control_listener(void) {
    if(!control_dir_secure()) return -1;
    int *fds=NULL; size_t count=0;
    if(launch_activate_socket("Control",&fds,&count)!=0) return -1;
    int fd=-1;
    if(count==1 && control_fd_setup(fds[0])) fd=fds[0];
    for(size_t i=0;i<count;i++) if(fds[i]!=fd) close(fds[i]);
    free(fds);
    return fd;
}
static bool control_authorized(int fd) {
    uid_t uid,console_uid; gid_t gid,console_gid;
    if(getpeereid(fd,&uid,&gid)!=0) return false;
    if(uid==0) return true;
    CFStringRef user=SCDynamicStoreCopyConsoleUser(NULL,&console_uid,&console_gid);
    if(!user) return false;
    bool active=uid==console_uid && console_uid>=500 && !CFEqual(user,CFSTR("loginwindow"));
    CFRelease(user);
    if(!active) return false;
    struct group *admin=getgrnam("admin");
    if(!admin) return false;
    uuid_t user_uuid,group_uuid; int member=0;
    return mbr_uid_to_uuid(uid,user_uuid)==0 && mbr_gid_to_uuid(admin->gr_gid,group_uuid)==0 &&
        mbr_check_membership(user_uuid,group_uuid,&member)==0 && member==1;
}
static bool control_persist(const char *mode) {
    if(!mode || !control_byte(mode) || !control_dir_secure()) return false;
    char tmp[]=CONTROL_DIR "/.mode.XXXXXX";
    int fd=mkstemp(tmp); if(fd<0) return false;
    char data[8]; int n=snprintf(data,sizeof data,"%s\n",mode);
    bool ok=n>0 && (size_t)n<sizeof data && fchown(fd,0,0)==0 && fchmod(fd,0644)==0 &&
        write(fd,data,(size_t)n)==n && fsync(fd)==0;
    if(close(fd)!=0) ok=false;
    if(ok && rename(tmp,CONTROL_DIR "/mode")!=0) ok=false;
    if(!ok) unlink(tmp);
    return ok;
}
/* One request per interval, no waiting on a client for more than 50 ms.
 * An acknowledgment means persisted, not that the interface changed yet. */
static bool control_accept(int listener) {
    int fd=accept(listener,NULL,NULL); if(fd<0) return false;
    bool saved=false; char b=0;
    if(control_fd_setup(fd) && control_authorized(fd) && control_ready(fd,POLLIN,50) &&
        recv(fd,&b,1,0)==1) saved=control_persist(control_mode(b));
    char reply=saved?'0':'1';
    (void)send(fd,&reply,1,0);
    close(fd);
    return saved;
}
static int control_request(const char *mode) {
    char b=control_byte(mode),reply=0;
    if(!b) return 2;
    if(!control_dir_secure()) return 1;
    int fd=socket(AF_UNIX,SOCK_STREAM,0); if(fd<0) return 1;
    bool ok=control_fd_setup(fd);
    struct sockaddr_un addr; memset(&addr,0,sizeof addr);
    addr.sun_family=AF_UNIX; addr.sun_len=sizeof addr;
    if(sizeof CONTROL_PATH>sizeof addr.sun_path) ok=false;
    else memcpy(addr.sun_path,CONTROL_PATH,sizeof CONTROL_PATH);
    if(ok && connect(fd,(struct sockaddr *)&addr,sizeof addr)!=0) {
        if(errno!=EINPROGRESS || !control_ready(fd,POLLOUT,1000)) ok=false;
        else {int err=0; socklen_t n=sizeof err;ok=getsockopt(fd,SOL_SOCKET,SO_ERROR,&err,&n)==0 && err==0;}
    }
    uid_t uid; gid_t gid;
    if(ok) ok=getpeereid(fd,&uid,&gid)==0 && uid==0;
    if(ok) ok=send(fd,&b,1,0)==1 && control_ready(fd,POLLIN,3000) && recv(fd,&reply,1,0)==1 && reply=='0';
    close(fd); return ok?0:1;
}
#endif
