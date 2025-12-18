//
//  SocketRequest.m
//  nationalFitness
//
//  Created by joe on 2018/1/25.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "SocketRequest.h"

@implementation SocketRequest{
    
    SocketModel *socketModel;
    
    GCDAsyncSocketCommunicationManager *tcpModel;
    //
    
}

+(instancetype)share
{
    static dispatch_once_t onceToken;
    static SocketRequest * instance=nil;
    dispatch_once(&onceToken,^{
        instance=[[self alloc]init];
    });
    return instance;
}

#pragma mark - 绑定直播间
- (void)bangDingWithRoomId:(NSString *)roomid{
    tcpModel = [GCDAsyncSocketCommunicationManager sharedInstance];
    [self.parms removeAllObjects];
    [self.parms setObject:@"bind" forKey:@"opt"];
    [self.parms setObject:roomid forKey:@"roomid"];
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [tcpModel socketWriteDataWithrequestBody:self.parms completion:^(NSError * _Nullable error, id  _Nullable data) {
        NSLog(@"发送完成");
    }];
}




#pragma mark - 请求好友列表
-(void)getFriendList{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"action"] = @"getFriendList";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求某人的个人信息 【自己的话就穿自己的id】
-(void)requestPersonalInfoWithID:(NSString *)friendId{//SecretLetterType_PersonalInfoDetail
    //    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getUserInfo";
    self.parms[@"userId"] = friendId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}


#pragma mark - 设置头像请求
-(void)setHeadPicthWithUr:(NSString *)picPath{
    [NFUserEntity shareInstance].IsUploadingPicture = YES;
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setUserInfo";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"data"] = @{@"photo":picPath};
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 退出登录 不需要收到退出消息
-(void)quitSocketRequest{
    [SVProgressHUD show];
    socketModel = [SocketModel share];
    //请求人列表获取
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"userLogout";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 用户绑定极光id
-(void)setJPUSHServiceId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setUserInfo";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"data"] = @{@"reg_id":[JPUSHService registrationID]};
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected] && [JPUSHService registrationID]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 用户清空极光id
-(void)clearJPUSHServiceId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setUserInfo";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"data"] = @{@"reg_id":@""};
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected] && [JPUSHService registrationID]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}


#pragma mark - 账号密码登录
-(void)loginWithDefaultTypeWithName:(NSString *)userName AndPassWord:(NSString *)password{
    [NFUserEntity shareInstance].userType = NFUserGeneral;
    //调用获取ui中的值 需要在主线程中执行并且为strongself 不能为weakself。
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"userLogin";
    self.parms[@"username"] = userName;
    if (userName.length == 0) {
        return;
    }
    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:password];
    if (password.length == 0) {
        return;
    }
    self.parms[@"password"] = pwd;
    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"loginIp"] = [NFUserEntity shareInstance].netIP.length > 0?[NFUserEntity shareInstance].netIP:[SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"apns_production"] = APNSEnvironmental;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        //        [SVProgressHUD showInfoWithStatus:@"连接成功!"];
        [socketModel sendMsg:Json];
    }
}

#pragma mark - 微信登录请求
-(void)weixinLoginRequest:(NSDictionary *)userInfo{
    socketModel = [SocketModel share];
    [NFUserEntity shareInstance].userType = NFUserWX;
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"wxLogin";
    self.parms[@"headimgurl"] = [userInfo objectForKey:@"headimgurl"];
    self.parms[@"nickname"] = [userInfo objectForKey:@"nickname"];
    //    self.parms[@"headimgurl"] = [NFUserEntity shareInstance].WXHeadPicpath;
    //    self.parms[@"nickname"] = [NFUserEntity shareInstance].WXNickName;
    self.parms[@"openid"] = [userInfo objectForKey:@"openid"];
    
    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"loginIp"] = [NFUserEntity shareInstance].netIP.length > 0?[NFUserEntity shareInstance].netIP:[SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    
    self.parms[@"apns_production"] = APNSEnvironmental;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel sendMsg:Json];
}

#pragma mark - 扫码登录
-(void)QRCodeLoginWithWebClientId:(NSString *)ClientId{
//    [NFUserEntity shareInstance].userType = NFUserGeneral;
    //调用获取ui中的值 需要在主线程中执行并且为strongself 不能为weakself。
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"scanLogin";
    NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
    if (weixinId.length > 0) {
        [SVProgressHUD showWithStatus:@"请先绑定哈吼账号"];
        return;
    }
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:password];
    if (password.length == 0) {
        [SVProgressHUD showWithStatus:@"获取失败"];
        return;
    }
    self.parms[@"password"] = pwd;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"webClientId"] = ClientId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        //        [SVProgressHUD showInfoWithStatus:@"连接成功!"];
        [socketModel sendMsg:Json];
    }
}


















//懒加载
-(NSMutableDictionary *)parms{
    if (!_parms) {
        _parms = [[NSMutableDictionary alloc] init];
    }
    return _parms;
}

@end
