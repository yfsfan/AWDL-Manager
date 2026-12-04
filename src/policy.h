#ifndef AWDL_POLICY_H
#define AWDL_POLICY_H
#include <stdbool.h>
#include <stddef.h>
#include <string.h>
#include <ctype.h>

typedef enum { MODE_UNKNOWN, MODE_AUTO, MODE_BLOCK, MODE_ALLOW } mode_t_awdl;
typedef enum { LINK_UNKNOWN, LINK_WIFI, LINK_WIRED } link_t;
typedef enum { ACTION_NONE, ACTION_BLOCK, ACTION_ALLOW } action_t;

static inline mode_t_awdl parse_mode(const char *s) {
    if (!strcmp(s,"auto")) return MODE_AUTO;
    if (!strcmp(s,"block")) return MODE_BLOCK;
    if (!strcmp(s,"allow")) return MODE_ALLOW;
    return MODE_UNKNOWN;
}
static inline action_t policy(mode_t_awdl mode, link_t link) {
    if (mode == MODE_BLOCK) return ACTION_BLOCK;
    if (mode == MODE_ALLOW) return ACTION_ALLOW;
    if (mode != MODE_AUTO) return ACTION_NONE;
    return link == LINK_WIFI ? ACTION_BLOCK : link == LINK_WIRED ? ACTION_ALLOW : ACTION_NONE;
}
static inline bool valid_iface(const char *s) {
    size_t n = strlen(s);
    if (!n || n >= 16) return false;
    for (size_t i=0;i<n;i++) if (!isalnum((unsigned char)s[i])) return false;
    return true;
}
static inline bool contains_iface(const char *list, const char *iface) {
    const char *p=list; size_t n=strlen(iface);
    while (*p) {
        const char *q=strchr(p, ','); size_t len=q?(size_t)(q-p):strlen(p);
        if (len==n && !strncmp(p,iface,n)) return true;
        if (!q) break;
        p=q+1;
    }
    return false;
}
static inline link_t classify(const char *iface, const char *wifi, const char *wired) {
    if (!valid_iface(iface)) return LINK_UNKNOWN;
    if (!strcmp(iface,wifi)) return LINK_WIFI;
    if (contains_iface(wired,iface)) return LINK_WIRED;
    return LINK_UNKNOWN;
}
/* Only a single distinct physical gateway is safe to use as an unscoped
 * fallback. Multiple services sharing that gateway are not ambiguous. */
static inline bool merge_gateway(char out[16], const char *candidate) {
    if (!candidate[0] || strlen(candidate)>=16) return false;
    if (out[0]) return !strcmp(out,candidate);
    strcpy(out,candidate);
    return true;
}
/* Parse only the actual interface field of BSD route output. */
static inline bool parse_route(const char *buf, char out[16]) {
    out[0]='\0';
    for (const char *p=buf; *p;) {
        const char *q=strchr(p,'\n'); if (!q) q=p+strlen(p);
        while (p<q && (*p==' ' || *p=='\t')) p++;
        if ((size_t)(q-p)>=6 && !strncmp(p,"flags:",6)) {
            for (const char *f=p;f<q;f++) {
                if (((size_t)(q-f)>=6 && !strncmp(f,"REJECT",6)) ||
                    ((size_t)(q-f)>=9 && !strncmp(f,"BLACKHOLE",9))) return false;
            }
        }
        if ((size_t)(q-p)>=10 && !strncmp(p,"interface:",10)) {
            p+=10; while(p<q && (*p==' ' || *p=='\t')) p++;
            const char *e=q; while(e>p && isspace((unsigned char)e[-1])) e--;
            size_t len=(size_t)(e-p); if(!len || len>=16) return false;
            memcpy(out,p,len); out[len]='\0'; if(!valid_iface(out)) return false;
        }
        p=*q?q+1:q;
    }
    return out[0]!='\0';
}
#endif
