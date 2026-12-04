#ifndef AWDL_DISCOVERY_H
#define AWDL_DISCOVERY_H
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SystemConfiguration.h>
#include "policy.h"

/* The active IPv4 service's router is a local route probe, not a reachability
 * test. Do not guess a gateway or treat a tunnel as physical Ethernet. */
static inline bool discover_router(SCDynamicStoreRef store,char *out,size_t n) {
    if(!store) return false;
    CFPropertyListRef v=SCDynamicStoreCopyValue(store,CFSTR("State:/Network/Global/IPv4"));
    if(!v) return false;
    bool ok=false;
    if(CFGetTypeID(v)==CFDictionaryGetTypeID()) {
        CFTypeRef r=CFDictionaryGetValue((CFDictionaryRef)v,CFSTR("Router"));
        if(r && CFGetTypeID(r)==CFStringGetTypeID())
            ok=CFStringGetCString((CFStringRef)r,out,(CFIndex)n,kCFStringEncodingASCII);
    }
    CFRelease(v);
    return ok;
}
/* Use public SystemConfiguration interface types, not localized port names.
 * Restrict automatic classification to physical enN interfaces. Bridges,
 * virtual adapters and tunnels are deliberately unknown; explicit CLI config
 * remains available for unusual hardware. */
static inline link_t discover_link(const char *iface) {
    if(strncmp(iface,"en",2) || !iface[2]) return LINK_UNKNOWN;
    for(const char *p=iface+2;*p;p++) if(*p<'0'||*p>'9') return LINK_UNKNOWN;
    CFArrayRef a=SCNetworkInterfaceCopyAll();
    if(!a) return LINK_UNKNOWN;
    link_t link=LINK_UNKNOWN;
    for(CFIndex i=0;i<CFArrayGetCount(a);i++) {
        SCNetworkInterfaceRef item=(SCNetworkInterfaceRef)CFArrayGetValueAtIndex(a,i);
        CFStringRef name=SCNetworkInterfaceGetBSDName(item);
        char b[16];
        if(!name || !CFStringGetCString(name,b,sizeof b,kCFStringEncodingASCII) || strcmp(b,iface)) continue;
        CFStringRef t=SCNetworkInterfaceGetInterfaceType(item);
        if(t && CFEqual(t,kSCNetworkInterfaceTypeIEEE80211)) link=LINK_WIFI;
        else if(t && CFEqual(t,kSCNetworkInterfaceTypeEthernet)) link=LINK_WIRED;
        break;
    }
    CFRelease(a);
    return link;
}
/* A snapshot of active IPv4 service dictionaries, not setup preferences.
 * The caller validates addresses, interface flags and actual unscoped routes. */
static inline CFDictionaryRef discover_ipv4_services(SCDynamicStoreRef store) {
    if(!store) return NULL;
    const void *pattern=CFSTR("State:/Network/Service/[^/]+/IPv4");
    CFArrayRef patterns=CFArrayCreate(NULL,&pattern,1,&kCFTypeArrayCallBacks);
    if(!patterns) return NULL;
    CFDictionaryRef services=SCDynamicStoreCopyMultiple(store,NULL,patterns);
    CFRelease(patterns);
    return services;
}
static inline bool service_string(CFDictionaryRef dict,CFStringRef key,char *out,size_t n) {
    CFTypeRef v=CFDictionaryGetValue(dict,key);
    return v && CFGetTypeID(v)==CFStringGetTypeID() &&
        CFStringGetCString((CFStringRef)v,out,(CFIndex)n,kCFStringEncodingASCII);
}
#endif
