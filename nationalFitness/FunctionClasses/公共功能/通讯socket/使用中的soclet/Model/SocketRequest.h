//
//  SocketRequest.h
//  nationalFitness
//
//  Created by joe on 2018/1/25.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SocketModel.h"
#import "JsonModel.h"
#import <UIKit/UIKit.h>
#import "GCDAsyncSocketCommunicationManager.h"

//极光推送
#import "JPUSHService.h"

#define limitCount @"1000" //所有消息历史的分页个数 pageSize

@interface SocketRequest : NSObject


//懒加载
@property (copy, nonatomic) NSMutableDictionary *parms;    //懒加载




+(instancetype)share;

#pragma mark - 请求某人的个人信息
-(void)requestPersonalInfoWithID:(NSString *)friendId;


#pragma mark - 设置头像请求
-(void)setHeadPicthWithUr:(NSString *)picPath;

#pragma mark - 退出登录 不需要收到退出消息
-(void)quitSocketRequest;

#pragma mark - 用户绑定极光id
-(void)setJPUSHServiceId;

#pragma mark - 用户清空极光id
-(void)clearJPUSHServiceId;

#pragma mark - 账号密码登录
-(void)loginWithDefaultTypeWithName:(NSString *)userName AndPassWord:(NSString *)password;
    
#pragma mark - 微信登录请求
-(void)weixinLoginRequest:(NSDictionary *)userInfo;

#pragma mark - 扫码登录
-(void)QRCodeLoginWithWebClientId:(NSString *)ClientId;






- (void)bangDingWithRoomId:(NSString *)roomid;







@end
