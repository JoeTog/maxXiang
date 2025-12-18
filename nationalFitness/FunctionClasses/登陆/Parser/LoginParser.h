//
//  LoginParser.h
//  nationalFitness
//
//  Created by 童杰 on 2017/3/13.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "NFBaseParser.h"
#import "LoginEntity.h"


@interface LoginParser : NFBaseParser


#pragma mark - 上传cookie
+ (id)uploadCookieManagerParser:(NSData *)data;


#pragma mark - 屠龙忘记密码
+ (id)tulongresetPswManagerParser:(NSData *)data;

#pragma mark - 退出请求
+ (id)requestQuitManagerParser:(NSData *)data;


//请求验证token.
+ (id)requestVertifytokenManagerParser:(NSData *)data;


//验证码请求


//登陆请求
+ (id)loginRequestManagerParser:(NSData *)data;

//登陆请求
+ (id)loginRequestManagerHttpParser:(NSData *)data;

//上传图片
+ (id)uploadPictureManagerParser:(NSData *)data;


//修改密码
+ (id)changePassWordManagerParser:(NSData *)data;

#pragma mark - 请求ip地址
+ (id)getIPManagerManagerParser:(NSData *)data;



+ (id)gotVerificationManagerParser:(NSData *)data;

#pragma mark - 注册请求
+ (id)registerNewAccountParser:(NSData *)data;

#pragma mark - 获取忘记密码验证码
+ (id)gotForgotVerificationManagerParser:(NSData *)data;

#pragma mark - 请求修改密码
+ (id)forgetPasswordManagerParser:(NSData *)data;


+ (id)openRequestManagerParser:(NSData *)data;














@end
