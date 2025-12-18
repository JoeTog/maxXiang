//
//  LoginManager.h
//  nationalFitness
//
//  Created by 童杰 on 2017/3/13.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "NFBaseManager.h"
#import "LoginParser.h"
#import "LoginRequest.h"

@interface LoginManager : NFBaseManager

#pragma mark - 退出请求
-(void)requestQuitManager;


//屠龙忘记密码
-(void)tulongresetPswManager;

//验证码请求 注册
-(void)gotVerificationManager;
//验证码请求 屠龙注册
-(void)tolongverificationManager;

#pragma mark - 注册请求
-(void)registerNewAccountManager;
#pragma mark - tulong 注册请求
-(void)tolongregisterNewAccount;


#pragma mark - 获取忘记密码验证码请求
-(void)gotForgotVerificationManager;
#pragma mark - tulong 获取忘记密码验证码请求
-(void)tolonggotForgotVerificationManager;

#pragma mark - 请求修改密码
-(void)forgetPasswordManager;
#pragma mark - tulong 请求修改密码
-(void)tolongforgetPasswordManage;


#pragma mark - 上传cookie
-(void)uploadCookieManager;

-(void)testAPIManager;





//请求验证token
-(void)requestVertifytokenManager;




//登陆请求
-(void)loginRequestManager;

//修改密码
-(void)changePassWordManager;

//修改头像
-(void)changeHeadPicpathManager;

//获取图片后缀
+ (NSString *)typeForImageData:(NSData *)data;

//
-(void)getIPManagerManager;

#pragma mark - 登陆网易语音
-(void)loginWangYiYuYinManager;









@end
