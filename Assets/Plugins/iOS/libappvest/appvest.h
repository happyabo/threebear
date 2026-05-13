//
//  appvest.h
//  appvest
//
//  Created by YY on 2017/11/25.
//  Copyright © 2017年 上海云盾信息技术有限公司. All rights reserved.
//

#ifndef appvest_h
#define appvest_h

#import <Foundation/Foundation.h>

typedef struct security_connect_s {
    char   ip[32];
    int    port;
} security_connection_t;

@interface AppVest : NSObject

-(int)init: (NSString*)accessKey  uuid:(NSString*)uuid;
-(int)reinit;
-(int)addListeningPort: (int)port;
-(int)getLocalPort: (int)port;
-(int)getHttpLocalPort: (NSString*)host  port:(int)port;
-(NSString*)getClientIP;
-(NSString*)getProxyServerIP;
-(int)setTimeouts:(int)read_timeout  write_timeout: (int)write_timeout;
-(int)getServerIPAndPort: (security_connection_t*)conn host:(NSString*)host port:(int)port;

@end

#endif /* appvest_framework_h */
