//
//  TCPSocketModel.m
//  nationalFitness
//
//  Created by joe on 2019/2/16.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "TCPSocketModel.h"

static  NSString * Khost = @"118.31.42.0";

static const uint16_t Kport = 8484;


@interface TCPSocketModel()<GACSocketDelegate>{
    
    
    //是否为重连 重连不显示连不上
    BOOL IsReconnecting;
    
    //用来强引用一下代理 防止代理丢失
    id<GACSocketDelegate> currentDelegate;
    
    
}

//
@property (nonatomic, strong)GCDAsyncSocketCommunicationManager * tcpSocket;
@property(weak,nonatomic)id<GACSocketDelegate> delegate;


@end

@implementation TCPSocketModel

+(instancetype)share
{
    static dispatch_once_t onceToken;
    static TCPSocketModel * instance=nil;
    dispatch_once(&onceToken,^{
        instance=[[self alloc]init];
        [instance initSocket];
        
    });
    return instance;
}

//初始化
-(void)initSocket
{
    
    //默认处于未连接的状态
    _isConnected = NO;
    IsReconnecting = YES;
    self.tcpSocket = [GCDAsyncSocketCommunicationManager sharedInstance];
    [self disConnect];
    
    GACConnectConfig *config = [[GACConnectConfig alloc] init];
    config.token = @"";
    config.channels = @"";
    config.currentChannel = @"";
    config.host = @"";
    config.port = Kport;
    config.socketVersion = 1;
    [self.tcpSocket createSocketWithConfig:config];
    //[self.tcpSocket createSocketWithToken:@"" channel:@""];
    
    
    
}

//发送心跳
- (void)sendhert
{
    //和服务端约定好发送什么作为心跳标识，尽可能的减小心跳包大小
    NSLog(@"heart");
    
    if (self.isConnected && [NFUserEntity shareInstance].appStatus) {
        [self sendMsg:@"h"];
    }
}

-(void)sendMsg:(NSString *)msg{
    if (self.delegate) {
        currentDelegate = self.delegate;
    }
    
    
    
}










































//断开连接
-(void)disConnect
{
    if (self.tcpSocket){
        [self.tcpSocket disconnectSocket];
        self.tcpSocket=nil;
        self.isConnected = NO; //非连接状态
    }
}

@end
