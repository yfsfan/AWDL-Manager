#include "../src/policy.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
    assert(policy(MODE_AUTO,LINK_WIFI)==ACTION_BLOCK);
    assert(policy(MODE_AUTO,LINK_WIRED)==ACTION_ALLOW);
    assert(policy(MODE_AUTO,LINK_UNKNOWN)==ACTION_NONE);
    assert(policy(MODE_ALLOW,LINK_WIFI)==ACTION_ALLOW);
    assert(policy(MODE_BLOCK,LINK_WIRED)==ACTION_BLOCK);
    assert(policy(MODE_UNKNOWN,LINK_WIFI)==ACTION_NONE);
    assert(parse_mode("block")==MODE_BLOCK && parse_mode("bad")==MODE_UNKNOWN);
    assert(classify("en0","en0","en5,en10")==LINK_WIFI);
    assert(classify("en10","en0","en5,en10")==LINK_WIRED);
    assert(classify("en1","en0","en5,en10")==LINK_UNKNOWN);
    assert(classify("utun4","en0","en5,en10")==LINK_UNKNOWN);
    assert(classify("lo0","en0","-")==LINK_UNKNOWN);
    assert(!valid_iface("en0;bad") && !valid_iface(""));
    char out[16];
    assert(parse_route("   route to: 192.168.1.1\n interface: en0\n flags: <UP,HOST>\n",out) && !strcmp(out,"en0"));
    assert(parse_route("interface: en10\n",out) && !strcmp(out,"en10"));
    assert(!parse_route("interface: en0\n flags: <UP,REJECT>\n",out));
    assert(!parse_route("interface: en0\n flags: <UP,BLACKHOLE>\n",out));
    assert(!parse_route("interface: en0;bad\n",out));
    assert(!parse_route("gateway: 1.2.3.4\n",out));
    char gateway[16]="";
    assert(merge_gateway(gateway,"192.168.31.1"));
    assert(merge_gateway(gateway,"192.168.31.1"));
    assert(!merge_gateway(gateway,"192.168.0.1"));
    assert(!strcmp(gateway,"192.168.31.1"));
    assert(!merge_gateway(gateway,""));
    assert(!merge_gateway(gateway,"1234567890123456"));
    puts("25 policy/route/gateway assertions passed"); return 0;
}
