
//
//  FIMCommunicationManager.m
//  FlashIMiOSDemo
//
//  Created by Broccoli on 16/4/11.
//  Copyright © 2016年 宫城. All rights reserved.
//

#import "GCDAsyncSocketCommunicationManager.h"

/**
 *  默认通信协议版本号
 */
static NSUInteger PROTOCOL_VERSION = 7;

static  NSString * Khost = @"118.31.42.0";
//
//static  NSString * Khost = @"10.0.0.13";

static const uint16_t Kport = 8484;

//{  "data" : "heart"}\n

@interface GCDAsyncSocketCommunicationManager () <GCDAsyncSocketDelegate>{
    //是否为重连 重连不显示连不上
    BOOL IsReconnecting;
    //用来强引用一下代理 防止代理丢失
    id<GACSocketDelegate> currentDelegate;
    
}

@property (nonatomic, strong) NSString *socketAuthAppraisalChannel;  // socket验证通道，支持多通道
@property (nonatomic, strong) NSMutableDictionary *requestsMap;
@property (nonatomic, strong) GCDAsyncSocketManager *socketManager;
@property (nonatomic, assign) NSTimeInterval interval;  //服务器与本地时间的差值
@property (nonatomic, strong, nonnull) GACConnectConfig *connectConfig;

//是否处于连接状态
@property (nonatomic, assign) BOOL  isConnected;



@end

@implementation GCDAsyncSocketCommunicationManager

@dynamic connectStatus;

#pragma mark - init

+ (GCDAsyncSocketCommunicationManager *)sharedInstance {
    static GCDAsyncSocketCommunicationManager *instance = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        instance = [[self alloc] init];
        [instance initSocket];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (!self) {
        return nil;
    }

    self.socketManager = [GCDAsyncSocketManager sharedInstance];
    self.requestsMap = [NSMutableDictionary dictionary];
    [self startMonitoringNetwork];
    return self;
}

//初始化
-(void)initSocket
{
    
    [self disconnectSocket];
    
    GACConnectConfig *config = [[GACConnectConfig alloc] init];
    config.token = @"";
    config.channels = @"";
    config.currentChannel = @"";
    config.host = Khost;
    config.port = Kport;
    config.socketVersion = PROTOCOL_VERSION;
    [self createSocketWithConfig:config];
    //[self createSocketWithToken:@"" channel:@""];
    
    
}

#pragma mark - socket actions

- (void)createSocketWithConfig:(nonnull GACConnectConfig *)config {
//    if (!config.token.length || !config.channels.length || !config.host.length) {
//        return;
//    }
    
    self.connectConfig = config;
    self.socketAuthAppraisalChannel = config.channels;
    [GCKeyChainManager sharedInstance].token = config.token;
    [self.socketManager changeHost:config.host port:config.port];
    PROTOCOL_VERSION = config.socketVersion;
    
    [self.socketManager connectSocketWithDelegate:self];
}

- (void)createSocketWithToken:(nonnull NSString *)token channel:(nonnull NSString *)channel {
    if (!token || !channel) {
        return;
    }
    
    self.socketAuthAppraisalChannel = channel;
    [GCKeyChainManager sharedInstance].token = token;
    [self.socketManager changeHost:@"online socket address" port:7070];

    [self.socketManager connectSocketWithDelegate:self];
}

- (void)disconnectSocket {
    [self.socketManager disconnectSocket];
}

- (void)socketWriteDataWithrequestBody:(nonnull NSDictionary *)body completion:(nullable SocketDidReadBlock)callback{
    
    if (self.socketDelegate) {
        currentDelegate = self.socketDelegate;
    }
    
    if (self.socketManager.connectStatus == -1) {
        NSLog(@"socket 未连通");
        if (callback) {
            callback([GACErrorManager errorWithErrorCode:2003],
                     nil);
        }
        return;
    }
    
    NSString *blockRequestID = [self createRequestID];
    if (callback) {
        [self.requestsMap setObject:callback forKey:blockRequestID];
    }
    //发消息
    NSString *requestBody = [JsonModel convertToJsonData:body];
    requestBody = [requestBody stringByAppendingString:@"\n"];
    [self.socketManager socketWriteData:requestBody];
    
}


- (void)socketWriteDataWithRequestType:(GACRequestType)type
                           requestBody:(nonnull NSDictionary *)body
                            completion:(nullable SocketDidReadBlock)callback {
    
    if (self.socketDelegate) {
        currentDelegate = self.socketDelegate;
    }
    
    if (self.socketManager.connectStatus == -1) {
        NSLog(@"socket 未连通");
        if (callback) {
            callback([GACErrorManager errorWithErrorCode:2003],
                     nil);
        }
        return;
    }
    
    NSString *blockRequestID = [self createRequestID];
    if (callback) {
        [self.requestsMap setObject:callback forKey:blockRequestID];
    }
    //发消息
    NSString *requestBody = [JsonModel convertToJsonData:body];
    requestBody = [requestBody stringByAppendingString:@"\n"];
    [self.socketManager socketWriteData:requestBody];
    
}

#pragma mark - GCDAsyncSocketDelegate
//连接上
- (void)socket:(GCDAsyncSocket *)socket didConnectToHost:(NSString *)host port:(UInt16)port {
    
    if (self.socketDelegate) {
        currentDelegate = self.socketDelegate;
    }
    //准备发送心跳
    //@{@"data":@"heart"}
    //{"opt":"bind","roomid":"1427183"}
    //NSString *jsonString = [JsonModel convertToJsonData:@{@"opt":@"bind",@"roomid":@"1427183"}];
    
    NSString *jsonString = [JsonModel convertToJsonData:@{@"data":@"heart"}];
    jsonString = [jsonString stringByAppendingString:@"\n"];
    [self.socketManager socketWriteData:jsonString];
    //[self.socketManager socketBeginReadData];
    
    NSLog(@"socket:%p didConnectToHost:%@ port:%hu", socket, host, port);
    NSLog(@"Cool, I'm connected! That was easy.");
    
    //发一个h字符串
    //[self.socketManager socketWriteData:@"h\n"];
    // 继续读取socket数据
//    [self.socketManager readDataWithTimeout:-1 tag:200];
    
}
//断开连接
- (void)socketDidDisconnect:(GCDAsyncSocket *)socket withError:(NSError *)err {
    
    NSString *requestBody = [JsonModel convertToJsonData:@{@"data":@"disconnect"}];
    requestBody = [requestBody stringByAppendingString:@"\n"];
    
    [self.socketManager socketDidDisconectBeginSendReconnect:requestBody];
    NSLog(@"socketDidDisconnect:%p withError: %@", socket, err);
}
//收到消息
- (void)socket:(GCDAsyncSocket *)sock didReadData:(NSData *)data withTag:(long)tag {
    NSString *jsonString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    jsonString = [self dencode:jsonString];
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"\r\n" withString:@""];
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"\r" withString:@""];
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    
    BOOL ret = NO;
    GACRequestType requestType;
    NSInteger  status;
    
    //心跳
    if([jsonString isEqualToString:@"heart success"]){
        ret = YES;
        //NSLog(@"heart success");
        requestType = GACRequestType_Beat;
        status = 1;
    }else if([jsonString isEqualToString:@"bind success"]){
        ret = YES;
        //绑定成功
        requestType = GACRequestType_bindSuccess;
        status = 2;
    }
    
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *json = [NSDictionary new];
    if (!ret) {
        NSError *jsonError;
        json =
        [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:&jsonError];
        NSLog(@"socket - receive data %@", json);
        if (jsonError) {
            //[self.socketManager socketBeginReadData];
            NSLog(@"json 解析错误: --- error %@", jsonError);
            return;
        }
    }
    if ([json objectForKey:@"opt"] && [[json objectForKey:@"opt"] isEqualToString:@"broadroom"]) {
        //刷新排行
        requestType = GACRequestType_refreshDetail;
        status = 3;
        
    }
    
//    NSInteger requestType = [json[@"reqType"] integerValue];
//
//    NSInteger errorCode = [json[@"status"] integerValue];
//    NSDictionary *body = @{};
//    NSString *requestID = json[@"reqId"];
//    NSString *requestChannel = nil;
//    if ([[json allKeys] containsObject:@"requestChannel"]) {
//        requestChannel = json[@"requestChannel"];
//    }
    
    //获取请求的block，创建请求的时候会随机生成一个requestID，现在根据requestID获取block
    //SocketDidReadBlock didReadBlock = self.requestsMap[requestID];
//    if (errorCode != 0) {
//        NSError *error = [GACErrorManager errorWithErrorCode:errorCode];
//        if (requestType == GACRequestType_ConnectionAuthAppraisal &&
//            [self.socketDelegate respondsToSelector:@selector(connectionAuthAppraisalFailedWithErorr:)]) {
//            [self.socketDelegate connectionAuthAppraisalFailedWithErorr:[GACErrorManager errorWithErrorCode:1005]];
//        }
//        if (didReadBlock) {
//            didReadBlock(error, body);
//        }
//        return;
//    }
    
    switch (status) {
            //连接成功 发送心跳
        case 1: {
            static dispatch_once_t oneToken;
            dispatch_once(&oneToken, ^{
                NSLog(@"heart success 初始化心跳");
                [self didConnectionAuthAppraisal];
            });
            [self.socketManager resetBeatCount];
        } break;
        case 2: {
            if ([self.socketDelegate respondsToSelector:@selector(socketReadedData:forType:)]) {
                [self.socketDelegate socketReadedData:@{} forType:requestType];
            }
            //这里回调的是 请求体中的block
//            if (didReadBlock) {
//                didReadBlock(nil, body);
//            }
        } break;
        case 3: {
            if ([self.socketDelegate respondsToSelector:@selector(socketReadedData:forType:)]) {
                [self.socketDelegate socketReadedData:@{} forType:requestType];
            }
            //这里回调的是 请求体中的block
            //            if (didReadBlock) {
            //                didReadBlock(nil, body);
            //            }
        } break;
        default: {
            if ([self.socketDelegate respondsToSelector:@selector(socketReadedData:forType:)]) {
                [self.socketDelegate socketReadedData:@{} forType:requestType];
            }
        } break;
    }

    //[self.socketManager socketBeginReadData];
}

- (NSString *)dencode:(NSString *)base64String
{
    //NSData *base64data = [string dataUsingEncoding:NSUTF8StringEncoding];
    
    NSData *data = [[NSData alloc]initWithBase64EncodedString:base64String options:NSDataBase64DecodingIgnoreUnknownCharacters];
    
    NSString *string = [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
    
    return string;
}

//信息发送成功回调
-(void)socket:(GCDAsyncSocket *)sock didWriteDataWithTag:(long)tag{
    
    //NSLog(@"===========>写入成功");
    
}

//
//-(void)socket:(GCDAsyncSocket *)sock didAcceptNewSocket:(GCDAsyncSocket *)newSocket{
//    NSLog(@"===========>didAcceptNewSocket");
//}

#pragma mark-- private method
- (NSString *)createRequestID {
    NSInteger timeInterval = [NSDate date].timeIntervalSince1970 * 1000000;
    NSString *randomRequestID = [NSString stringWithFormat:@"%ld%d", (long)timeInterval, arc4random() % 100000];
    return randomRequestID;
}

- (void)differenceOfLocalTimeAndServerTime:(long long)serverTime {
    if (serverTime == 0) {
        self.interval = 0;
        return;
    }
    
    NSTimeInterval localTimeInterval = [NSDate date].timeIntervalSince1970 * 1000;
    self.interval = serverTime - localTimeInterval;
}

- (long long)simulateServerCreateTime {
    NSTimeInterval localTimeInterval = [NSDate date].timeIntervalSince1970 * 1000;
    localTimeInterval += 3600 * 8;
    localTimeInterval += self.interval;
    return localTimeInterval;
}

- (void)didConnectionAuthAppraisal {
    if ([self.socketDelegate respondsToSelector:@selector(socketDidConnect)]) {
        [self.socketDelegate socketDidConnect];
    }
    
    GACSocketModel *socketModel = [[GACSocketModel alloc] init];
//    socketModel.version = PROTOCOL_VERSION;
//    socketModel.reqType = GACRequestType_Beat;
//    socketModel.user_mid = 0;
    
    //发送心跳
    //NSString *beatBody = [NSString stringWithFormat:@"%@\n", [socketModel toJSONString]];
    NSString *jsonString = [JsonModel convertToJsonData:@{@"data":@"heart"}];
    jsonString = [jsonString stringByAppendingString:@"\n"];
    [self.socketManager socketDidConnectBeginSendBeat:jsonString];
    
}

- (void)startMonitoringNetwork {
    AFNetworkReachabilityManager *networkManager = [AFNetworkReachabilityManager sharedManager];
    [networkManager startMonitoring];
    __weak __typeof(&*self) weakSelf = self;
    [networkManager setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status) {
        switch (status) {
            case AFNetworkReachabilityStatusNotReachable:
                if (weakSelf.socketManager.connectStatus != -1) {
                    [self disconnectSocket];
                }
                break;
            case AFNetworkReachabilityStatusReachableViaWWAN:
            case AFNetworkReachabilityStatusReachableViaWiFi:
                if (weakSelf.socketManager.connectStatus == -1) {
                    [self createSocketWithToken:[GCKeyChainManager sharedInstance].token
                                        channel:self.socketAuthAppraisalChannel];
                }
                break;
            default:
                break;
        }
    }];
}

#pragma mark - getter
//- (GACSocketConnectStatus)connectStatus {
//    return self.socketManager.connectStatus;
//}

//- (NSInteger)connectStatus {
//    return self.socketManager.connectStatus;
//}


@end
