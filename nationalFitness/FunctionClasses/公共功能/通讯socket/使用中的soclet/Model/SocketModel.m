//
//  SocketModel.m
//  WebSocket
//
//  Created by King on 2017/6/30.
//  Copyright © 2017年 King. All rights reserved.
//

#import "SocketModel.h"
#import "SRWebSocket.h"
#import "JsonModel.h"
#import "JQFMDB.h"

//#define dispatch_main_async_safe(block)\
//if ([NSThread isMainThread]) {\
//block();\
//} else {\
//dispatch_async(dispatch_get_main_queue(), block);\
//}

//是否开启测试框 0开启 1关闭
#define UseTest @"1"



//--ip地址
//上架环境
//static  NSString * Khost = @"116.62.6.189";
//#define ServerAddress @"116.62.6.189"
//开发环境
//static  NSString * Khost = @"116.62.53.142";
//#define ServerAddress @"116.62.53.142"


//--ip地址
//上架环境
//static  NSString * Khost = @"13.229.249.227";
//开发环境
static  NSString * Khost = @"118.31.42.0";
//
//inet6 addr: fe80::216:3eff:fe12:74cf/64 Scope:Link
//static  NSString * Khost = @"fe80::216:3eff:fe12:74cf/64";

//--端口号
//static const uint16_t Kport = 6062;
static const uint16_t Kport = 8484;

@interface SocketModel()<SRWebSocketDelegate>
{
    NSTimeInterval reConnecTime;
    
    
    // 是否手动处理statusBar点击
    BOOL _clicked;
    // 隐藏开启与否
    BOOL _flag;
    JQFMDB *jqFmdb;
    //重连次数
    int reconnectCount;
    //超时监听
    int TimeOutCount;
    //是否为重连 重连不显示连不上
    BOOL IsReconnecting;
    
    UIButton *bottomBtn;
    UIButton *clearBtn;
    UITextView *textView;
    UIButton *removeBtn;
    //用来强引用一下代理 防止代理丢失
    id<ChatHandlerDelegate> currentDelegate;
    //上一次请求登录时间间隔
    NSInteger loginRequestTime;
    
}

@property (nonatomic, strong)SRWebSocket * webSocket;
@property (nonatomic, strong)NSTimer * heartBeat;
@end

@implementation SocketModel

+(instancetype)share
{
    static dispatch_once_t onceToken;
    static SocketModel * instance=nil;
    dispatch_once(&onceToken,^{
        instance=[[self alloc]init];
        [instance initSocket];
        
    });
    return instance;
}

//初始化
-(void)initSocket
{
    return;
    _clicked = YES;
    _flag = YES;
    //默认处于未连接的状态
    _isConnected = NO;
    
    IsReconnecting = YES;
    [self disConnect];
    self.webSocket = [[SRWebSocket alloc]initWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"ws://%@:%d", Khost, Kport]]];
    self.webSocket.delegate=self;
    //  设置代理线程queue
    NSOperationQueue * queue=[[NSOperationQueue alloc]init];
    queue.maxConcurrentOperationCount=1;
    [self.webSocket setDelegateOperationQueue:queue];
    //  连接
    [self.webSocket open];
}

//主动连接成功的回调 当退出登录再次登录需要
-(void)returnConnectSuccedd:(ConnectSuccess)block{
    if (self.ConnectSucceedBlock != block) {
        self.ConnectSucceedBlock = block;
    }
}

//初始化心跳
-(void)initHearBeat
{
    dispatch_main_async_safe(^{
        [self destoryHeartBeat];
        //心跳设置为1分钟，NAT超时一般为5分钟
        self.heartBeat = [NSTimer scheduledTimerWithTimeInterval:1*60 target:self selector:@selector(sendhert) userInfo:self repeats:YES];
        [[NSRunLoop currentRunLoop] addTimer:self.heartBeat forMode:NSRunLoopCommonModes];
    })
}

//发送心跳
- (void)sendhert
{
    //和服务端约定好发送什么作为心跳标识，尽可能的减小心跳包大小
    NSLog(@"heart");
//    if (self.isConnected && [NFUserEntity shareInstance].appStatus) {
//        [self ping];
//    }
    if (self.isConnected && [NFUserEntity shareInstance].appStatus) {
        [self sendMsg:@"h"];
    }
}
//取消心跳
-(void)destoryHeartBeat
{
    dispatch_main_async_safe(^{
        if (self.heartBeat) {
            [self.heartBeat invalidate];
            self.heartBeat=nil;
        }
    })
}
//建立连接
-(void)connect
{
  [self initSocket];
}

//断开连接
-(void)disConnect
{
    if (self.webSocket){
        [self.webSocket close];
        self.webSocket=nil;
        self.isConnected = NO; //非连接状态
    }
}

//发送消息
-(void)sendMsg:(id)msg
{
//    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
//        [self getIPWithHostName:Khost];
//    });
    if (self.delegate) {
        currentDelegate = self.delegate;
    }
    //一旦发送请求，便进行超时监听 当发送为心跳 不计算超时
     if ([msg isKindOfClass:[NSString class]] &![msg isEqualToString:@"heart"]) {
        [NFUserEntity shareInstance].timeOutCountBegin = YES;
        //每次请求从0开始计算
        TimeOutCount = 0;
        //非心跳 才显示
        NSDictionary *MsgDic = [JsonModel dictionaryWithJsonString:msg];
        dispatch_queue_t mainQueue = dispatch_get_main_queue();
        dispatch_async(mainQueue, ^{
            [self setAlertView:MsgDic IsRequest:YES];
//            [self.myManage setAlertView:msg IsRequest:YES];
        });
        IsReconnecting = NO;//主动连接 重连为no
    }else{
        //发送心跳 不算超时计算
//        [NFUserEntity shareInstance].timeOutCountBegin = NO;
    }
    [self.webSocket send:msg];
    if (![msg isEqualToString:@"heart"]) {
        if (self.timer) {
            TimeOutCount = 0;
//            [NFUserEntity shareInstance].timeOutCountBegin = NO;
            [self.timer invalidate];
        }
        self.timer = [HCDTimer repeatingTimerWithTimeInterval:1 block:^{
            [self timeOutCountCaculation:999];
        }];
    }
}

#pragma mark - 设置弹窗
-(void)setAlertView:(NSDictionary *)msg IsRequest:(BOOL)request{
    NSDictionary *messageDict = msg;
    NSString *title = [NSString new];
    if (request) {
        title = @"请求";
    }else{
        title = @"返回";
    }
    id obj = [messageDict objectForKey:@"result"];
    if ([obj isKindOfClass:[NSDictionary class]]) {
        NSDictionary *dict = [messageDict objectForKey:@"result"];
        NSArray *arr = [NSArray new];
        if ([dict objectForKey:@"singleChat"]) {
            arr = [dict objectForKey:@"singleChat"];
        }
        if (arr.count > 0) {
            NSMutableArray *arrr = [[NSMutableArray alloc] initWithCapacity:2];
            for (NSDictionary *dicc in arr) {
                NSString *contentString = [dicc objectForKey:@"lastMsgContent"];
                if (contentString.length > 10) {
                    //如果消息长度大于10 可能为语音 图片
                    contentString = [contentString substringToIndex:10];
                }
                if ([contentString isEqualToString:@"/+NARAAAAA"]) {
                    [dicc setValue:@"Voice" forKey:@"lastMsgContent"];
                    [arrr addObject:dicc];
                }else if ([contentString containsString:@"/9j/"]){
                    [dicc setValue:@"\n\npicture\n\n" forKey:@"lastMsgContent"];
                    [arrr addObject:dicc];
                }else{
                    if (contentString.length < 10000) {
                        [arrr addObject:dicc];
                    }else{
                        [dicc setValue:@"\n\n pictureOrPicture \n\n" forKey:@"lastMsgContent"];
                        [arrr addObject:dicc];
                    }
                }
            }
            messageDict =@{@"result":@{@"groupChat":@[],@"singleChat":arrr}};
        }
    }
    
    if (textView) {
        NSString *text = textView.text;
        NSMutableString *mutableString = [[NSMutableString alloc] initWithFormat:@"%@",text];
        [mutableString appendString:[NSString stringWithFormat:@"\n%@：%@\n**********************\n",title,(NSString *)messageDict]];
        textView.text = [NSString stringWithFormat:@"%@",mutableString];
        [textView scrollRectToVisible:CGRectMake(0, textView.contentSize.height-15, textView.contentSize.width, 10) animated:YES];
        if (mutableString.length < 1000) {
            //打印请求：:
//            NSLog(@"%@",mutableString);
        }
    }
    if (!textView) {
        textView = [[UITextView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 64.5, SCREEN_WIDTH/2, SCREEN_HEIGHT/2)];
        textView.font = [UIFont systemFontOfSize:13];
        textView.text = [NSString stringWithFormat:@"%@:%@",title,messageDict];
        [textView scrollRectToVisible:CGRectMake(0, textView.contentSize.height-15, textView.contentSize.width, 10) animated:YES];
    }
//    [textView scrollRectToVisible:CGRectMake(0, textView.contentSize.height-15, textView.contentSize.width, 10) animated:YES];
    ViewRadius(textView, 3);
    textView.backgroundColor = [UIColor blackColor];
    textView.textColor = [UIColor whiteColor];
//    NSLog(@"%d",[NFUserEntity shareInstance].IsNotNeedTestView);
    if (![NFUserEntity shareInstance].IsNotNeedTestView) {
        textView.alpha = 0.7;
    }
    textView.editable = NO;
    UIWindow *win = [[[UIApplication sharedApplication] windows] firstObject];
    
    if (!bottomBtn) {
        bottomBtn = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/4*3 + 2, SCREEN_HEIGHT/2 + 64, SCREEN_WIDTH/8, 35)];
    }else if (![NFUserEntity shareInstance].IsNotNeedTestView){
        [bottomBtn removeFromSuperview];
        bottomBtn = nil;
        bottomBtn = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/4*3 + 2, SCREEN_HEIGHT/2 + 64, SCREEN_WIDTH/8, 35)];
    }
    [bottomBtn setTitle:@"底部" forState:(UIControlStateNormal)];
    [bottomBtn addTarget:self action:@selector(BottomClick) forControlEvents:(UIControlEventTouchUpInside)];
    bottomBtn.backgroundColor = [UIColor lightGrayColor];
    [bottomBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    
    //clearBtn
    if (!clearBtn) {
        clearBtn = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/8*7 + 2 + 2, SCREEN_HEIGHT/2 + 64, SCREEN_WIDTH/8, 35)];
    }else if (![NFUserEntity shareInstance].IsNotNeedTestView){
        [clearBtn removeFromSuperview];
        clearBtn = nil;
        clearBtn = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/8*7 + 2 + 2, SCREEN_HEIGHT/2 + 64, SCREEN_WIDTH/8, 35)];
    }
    [clearBtn setTitle:@"清空" forState:(UIControlStateNormal)];
    [clearBtn addTarget:self action:@selector(clearClick) forControlEvents:(UIControlEventTouchUpInside)];
    clearBtn.backgroundColor = [UIColor lightGrayColor];
    [clearBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    
    if (!removeBtn) {
        removeBtn = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, SCREEN_HEIGHT/2 + 64, SCREEN_WIDTH/4, 35)];
    }
    [removeBtn setTitle:@"Hiden" forState:(UIControlStateNormal)];
    [removeBtn setTitle:@"Show" forState:(UIControlStateSelected)];
    [removeBtn addTarget:self action:@selector(removeOrAdd:) forControlEvents:(UIControlEventTouchUpInside)];
    removeBtn.backgroundColor = [UIColor lightGrayColor];
    [removeBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    
    if ([UseTest isEqualToString:@"0"]) {
        [win addSubview:textView];
        [win addSubview:removeBtn];
        [win addSubview:clearBtn];
        [win addSubview:bottomBtn];
    }
}
//展开收起
-(void)buttonClick:(UIButton *)sender{
    sender.selected = !sender.selected;
    if (sender.selected) {
        textView.alpha = 0;
    }else{
        textView.alpha = 0.7;
    }
}
//测试弹框滑到底部
-(void)BottomClick{
    [textView scrollRectToVisible:CGRectMake(0, textView.contentSize.height-15, textView.contentSize.width, 10) animated:YES];
}

//清空数据
-(void)clearClick{
    textView.text = @"";
}

//移除测试弹框
-(void)removeOrAdd:(UIButton *)sender{
    removeBtn.selected = !removeBtn.selected;
    if (removeBtn.selected) {
        bottomBtn.alpha = 0;
        clearBtn.alpha = 0;
        textView.alpha = 0;
        [NFUserEntity shareInstance].IsNotNeedTestView = YES;
    }else{
        [NFUserEntity shareInstance].IsNotNeedTestView = NO;
        bottomBtn.alpha = 1;
        clearBtn.alpha = 1;
        textView.alpha = 0.7;
    }
}

//  重连机制
-(void)reConnect
{
    IsReconnecting = YES;
    [self disConnect];
    //  重连2分钟后就不再进行重连操作，等待网络变化后 走推送登录进行重连
    if (reConnecTime>64) {
        return;
    }
    //重连时间间隔 第一次为0.1秒内重连，第二次开始则为1秒
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)([NFUserEntity shareInstance].reconnectTimeInterval * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.webSocket=nil;
        [self initSocket];
    });
    [NFUserEntity shareInstance].reconnectTimeInterval = 1;//首次快速重连后 后面重连间隔为1秒
    
    //   重连时间2的指数级增长
    if (reConnecTime == 0) {
        reConnecTime = 2;
    }else{
        reConnecTime += 1;
    }
}
// pingpong
-(void)ping{
//    Reachability *reachability   = [Reachability reachabilityWithHostName:@"www.apple.com"];
//    NetworkStatus internetStatus = [reachability currentReachabilityStatus];
//    if (internetStatus == NotReachable) {
//        self.isConnected = NO;
//    }else{
//        self.isConnected = YES;
//    }
    if (self.webSocket.readyState == SR_OPEN) {
        [self.webSocket sendPing:nil];
    }else{
        //重连
//        [self initSocket];
        //设置连接状态为NO
        self.isConnected = NO;
    }
    
}

#pragma mark - 超时计算
-(void)timeOutCountCaculation:(NSInteger)status{
    //三秒一次心跳 加一次超时计算 并且当请求时进行超时监听
//    if (status == 999 && [NFUserEntity shareInstance].timeOutCountBegin) {
//        TimeOutCount ++;
//    }
//    //一旦有回应 则将超时监听计算初始化
//    if (status != 999) {
//        TimeOutCount = 0;
//        [NFUserEntity shareInstance].timeOutCountBegin = NO;
//    }s
    TimeOutCount++;
    NSLog(@"%d",TimeOutCount);
    if (![NFUserEntity shareInstance].timeOutCountBegin) {
        TimeOutCount = 0;
        [self.timer invalidate];
    }
    if (TimeOutCount >5 && [NFUserEntity shareInstance].timeOutCountBegin) {
        TimeOutCount = 0;
        [self.timer invalidate];
        
        
    }
    
}

#pragma mark - 收到消息
-(void)webSocket:(SRWebSocket *)webSocket didReceiveMessage:(id)message
{
    NSString *messString = message;
    if ([messString isEqualToString:@"JSON_ERROR"]) {
        return;
    }
    NSDictionary *MsgDic = [JsonModel dictionaryWithJsonString:message];
    NSInteger  status = [MsgDic[@"status"] integerValue];
    SecretLetterModel messageType     = SecretLetterType_Unknow;
//    NSLog(@"%ld",status);
    if (status == 999) {
        return;
    }
    //测试框
//    dispatch_queue_t mainQueue = dispatch_get_main_queue();
//    dispatch_async(mainQueue, ^{
//        if ([UseTest isEqualToString:@"0"]) {
//            [self setAlertView:MsgDic IsRequest:NO];
//        }
////        [self.myManage setAlertView:message IsRequest:NO];
//    });
    
    //当有返回值饿初始化
    TimeOutCount = 0;
    reconnectCount = 0;
    [NFUserEntity shareInstance].timeOutCountBegin = NO;
    self.isConnected = YES; //当收到消息 设置为已连接
    switch (status) {
        case 2001:{
//            if(shouldResponseBusy){//是否忙线
//                NTESMainTabController *tabVC = [NTESMainTabController instance];
//                UINavigationController *nav = tabVC.selectedViewController;
//                return [nav.topViewController isKindOfClass:[NTESNetChatViewController class]];
//            }
            //不忙的话 显示来电
            
            NoiceEntity *entity = [NoiceEntity new];
            messageType = SecretLetterType_Unknow;
            entity.message_content = MsgDic[@"result"];
            if ([self.delegate respondsToSelector:@selector(didReceiveMessage:type:)]) {
                dispatch_queue_t mainQueue = dispatch_get_main_queue();
                dispatch_async(mainQueue, ^{
                    [self.delegate didReceiveMessage:entity type:messageType];
                });
            }
        }
            break;
        default:
            break;
    }
#pragma mark - 超时提醒 【当超时的时候 并且 界面在菊花转中 发出提醒】
//    [self timeOutCountCaculation:status];
}

#pragma mark - 连接成功
-(void)webSocketDidOpen:(SRWebSocket *)webSocket
{
    NSLog(@"连接成功");
    reConnecTime = 0;
    //可以在这里处理断线重连情况，除了从登陆到这里是正常的连接成功，后面都是因为断线重连成功才能到这里
    //在这里进行某个请求会走到登录成功界面
    //初始化超时计算
    TimeOutCount = 0;
    reconnectCount = 0;
    //连接成功
    self.isConnected = YES;
    [NFUserEntity shareInstance].isNeedRefreshChatList = YES;
    //连接成功 开始发送心跳
    [self initHearBeat];
    //首次登录连接成功 不需要登录
    if ([NFUserEntity shareInstance].userType == NFUserWX && ![NFUserEntity shareInstance].userIsConncected) {
        [self weixinLoginRequest];
    }else if ([NFUserEntity shareInstance].userType == NFUserGeneral && ![NFUserEntity shareInstance].userIsConncected){
        [self loginWithDefaultType];
    }else if( ![NFUserEntity shareInstance].userIsConncected){
        [self loginWithDefaultType];
    }//连接成功 进行重连
    //通知刷新会话列表的界面【去除连接失败】 这里知识socket连接成功 而还需要登录成功才能成功发送消息
//    [self connectSuccess];
    
    //当有该block 再进行回调 应该在1002 登录成功中调用
//    if (self.ConnectSucceedBlock) {
//        self.ConnectSucceedBlock();
//    }
}



-(void)sendMessageWith:(NSString *)json{
    reconnectCount++;
    
    if (self.isConnected) {
        [self sendMsg:json];
    }
//    else{
//        [self performSelector:@selector(sendMessageWith:) withObject:nil afterDelay:0.2];
//    }
}

//open失败时调用
#pragma mark - 服务器通讯断开链接
-(void)webSocket:(SRWebSocket *)webSocket didFailWithError:(NSError *)error
{
    NSLog(@"连接失败。。。。。%@",error);
    //标记用户为非登录状态
    [NFUserEntity shareInstance].userIsConncected = NO;
    if (reConnecTime == 6) {
        [self showBreak];
    }else{
        if (![[NFUserEntity shareInstance].connectStatus isEqualToString:@"2"]) {
            //如果连接状态未 非【未连接状态 则通知服务器断开，已经断开则不管】
            [self showConnecting];
        }
    }
    
    if (!IsReconnecting) {
//        NSLog(@"%d",TimeOutCount);
//        [SVProgressHUD showInfoWithStatus:@"服务器正在开小差"];
    }else{
        //通知界面结束刷新
        //请求接口进行重连 【假断开可以重连上，如果真断开那么不能连上】
//        [self getAddFriendList];
//        if ([self.delegate respondsToSelector:@selector(didReceiveMessage:type:)]) {
//            dispatch_queue_t mainQueue = dispatch_get_main_queue();
//            dispatch_async(mainQueue, ^{
//                [self.delegate didReceiveMessage:@"" type:SecretLetterType_SocketRequestFailed];
//            });
//        }
    }
    
    //非连接状态
    self.isConnected = NO;
    [self reConnect];
    
}
//网络连接中断被调用
#pragma mark - 网络中断
-(void)webSocket:(SRWebSocket *)webSocket didCloseWithCode:(NSInteger)code reason:(NSString *)reason wasClean:(BOOL)wasClean
{
    NSLog(@"被关闭连接，code:%ld,reason:%@,wasClean:%d",code,reason,wasClean);
    //标记用户为非登录状态
    [NFUserEntity shareInstance].userIsConncected = NO;
    //非连接状态
    self.isConnected = NO;
    //如果是被用户自己中断的那么直接断开连接，否则开始重连 1001也属于手动断开
//    if (code == disConnectByServer) {
//        NSLog(@"");
//    }else if (code == disConnectByUser){
//        NSLog(@"");
//    }
    if (code == disConnectByUser || code == 1001) {
//        [self disConnect];
        [self reConnect];
    }else{
        [self reConnect];
    }
    
    //断开连接时销毁心跳
    [self destoryHeartBeat];
    
//    if (reConnecTime > 10) {
//        [self showBreak];
//    }else{
        if (![[NFUserEntity shareInstance].connectStatus isEqualToString:@"2"]) {
            //如果连接状态未 非【未连接状态 则通知服务器断开，已经断开则不管】
            [self showConnecting];
        }
//    }
    
}
//sendPing的时候，如果网络通的话，则会收到回调，但是必须保证ScoketOpen，否则会crash
- (void)webSocket:(SRWebSocket *)webSocket didReceivePong:(NSData *)pongPayload
{
    self.isConnected  = YES;
    NSLog(@"收到ping回调");
    
}


//懒加载 fmdbServicee
-(FMDBService *)fmdbServicee{
    if (!_fmdbServicee) {
        _fmdbServicee = [[FMDBService alloc] init];
    }
    return _fmdbServicee;
}
//懒加载
-(NSMutableDictionary *)parms{
    if (!_parms) {
        _parms = [[NSMutableDictionary alloc] init];
    }
    if (![_parms isKindOfClass:[NSMutableDictionary class]]) {
        _parms = [[NSMutableDictionary alloc] init];
    }
    
    return _parms;
}


-(NFMyManage *)myManage{
    if (!_myManage) {
        _myManage = [[NFMyManage alloc] init];
    }
    return _myManage;
}

#pragma mark - 登陆
- (void)loginWithDefaultType
{
    [NFUserEntity shareInstance].userType = NFUserGeneral;
    loginRequestTime += 1;
    NSString *phone = [KeepAppBox checkValueForkey:kLoginUserName];
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    [self.parms removeAllObjects];
    self.parms[@"username"] = phone;
    if (password.length == 0) {
        return;
    }
    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:password];
//    NSLog(@"上传服务器验证的密码:%@",pwd);
    self.parms[@"password"] = pwd;
    self.parms[@"action"] = @"userLogin";
    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"loginIp"] = [NFUserEntity shareInstance].netIP.length > 0?[NFUserEntity shareInstance].netIP:[SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    
    self.parms[@"apns_production"] = APNSEnvironmental;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    //for 循环请求 当连接时候进行发送
    [self ping];
    [self sendMessageWith:Json];
    
}

#pragma mark - 不做任何连接判断 强行连接
-(void)loginWithDefaultTypeStrong{
    [NFUserEntity shareInstance].userType = NFUserGeneral;
    NSString *phone = [KeepAppBox checkValueForkey:kLoginUserName];
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    [self.parms removeAllObjects];
    self.parms[@"username"] = phone;
    if (!password) {
        return;
    }
    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:password];
    //    NSLog(@"上传服务器验证的密码:%@",pwd);
    self.parms[@"password"] = pwd;
    self.parms[@"action"] = @"userLogin";
    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"loginIp"] = [NFUserEntity shareInstance].netIP.length > 0?[NFUserEntity shareInstance].netIP:[SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"apns_production"] = APNSEnvironmental;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
//    NSLog(@"%d",self.webSocket.readyState);
    if (self.webSocket.readyState == 0) {
        [self initSocket];
    }else{
        [self sendMsg:Json];
    }
}

#pragma mark - 微信登录
-(void)weixinLoginRequest{
    [NFUserEntity shareInstance].userType = NFUserWX;
    loginRequestTime += 1;
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"wxLogin";
    
//    self.parms[@"headimgurl"] = [userInfo objectForKey:@"headimgurl"];
//    self.parms[@"nickname"] = [userInfo objectForKey:@"nickname"];
//    self.parms[@"openid"] = [userInfo objectForKey:@"openid"];
    
    self.parms[@"headimgurl"] = [KeepAppBox checkValueForkey:kLoginWeixinUserHeadIcon]?[KeepAppBox checkValueForkey:kLoginWeixinUserHeadIcon]:@"";
    self.parms[@"nickname"] = [KeepAppBox checkValueForkey:kLoginWeixinUserNickName]?[KeepAppBox checkValueForkey:kLoginWeixinUserNickName]:@"";
    NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
    if (weixinId.length > 0) {
        self.parms[@"openid"] = weixinId;
    }else{
        return;
    }
    self.parms[@"openid"] = weixinId;
    
    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"loginIp"] = [NFUserEntity shareInstance].netIP.length > 0?[NFUserEntity shareInstance].netIP:[SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    
    self.parms[@"apns_production"] = APNSEnvironmental;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (self.webSocket.readyState == 0) {
        [self initSocket];
    }else{
        [self sendMsg:Json];
    }
}



//connectStatus :1断开 2接受中 0成功
-(void)showBreak{
    [NFUserEntity shareInstance].connectStatus = @"1";
    [[NSNotificationCenter defaultCenter] postNotificationName:@"connectBreak" object:@{@"connectStatus":@"1"}];
    
}

-(void)showConnecting{
    [NFUserEntity shareInstance].connectStatus = @"1";
    [[NSNotificationCenter defaultCenter] postNotificationName:@"connectBreak" object:@{@"connectStatus":@"2"}];
    
}

-(void)connectSuccess{
    [NFUserEntity shareInstance].connectStatus = @"0";
    [[NSNotificationCenter defaultCenter] postNotificationName:@"connectBreak" object:@{@"connectStatus":@"0"}];
}



@end
