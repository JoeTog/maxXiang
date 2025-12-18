//
//  LoginParser.m
//  nationalFitness
//
//  Created by 童杰 on 2017/3/13.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "LoginParser.h"

@implementation LoginParser


#pragma mark - 上传cookie
+ (id)uploadCookieManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}


#pragma mark - 屠龙忘记密码
+ (id)tulongresetPswManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}


#pragma mark - 注册请求
+ (id)registerNewAccountParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

#pragma mark - 请求修改密码
+ (id)forgetPasswordManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

#pragma mark - 获取忘记密码验证码
+ (id)gotForgotVerificationManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

+ (id)gotVerificationManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}


//上传图片
+ (id)uploadPictureManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

//请求验证token.
+ (id)requestVertifytokenManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

#pragma mark - 退出请求
+ (id)requestQuitManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}


+ (id)openRequestManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

//登陆请求
+ (id)loginRequestManagerParser:(NSDictionary *)data{
    if (data) {
        //        NSDictionary *resultDic = [NSDictionary new];
        //        resultDic = data[@"result"];
        //登陆
        data = [self nullDic:data];
        LoginEntity *entityy = [[LoginEntity alloc] init];
        entityy.clientId = [[data objectForKey:@"clientId"] description];
        if (!entityy.clientId) {
            entityy.clientId = @"";
        }
        entityy.nickName = [[data objectForKey:@"nick_name"] description];
        entityy.userId = [[data objectForKey:@"user_id"] description];
        entityy.userName = [[data objectForKey:@"user_name"] description];
        entityy.sign = [[data objectForKey:@"sign"] description];
        entityy.isBang = [[data objectForKey:@"isBang"] description];
        if (entityy.isBang.length == 0) {
            entityy.isBang = @"1";
        }
//        if ([[[data objectForKey:@"photo"] description] containsString:@"head_man"]) {
//            entityy.headPicPath = [[data objectForKey:@"photo"] description];
//        }else{
            if ([[[data objectForKey:@"photo"] description] containsString:@"http"] || [[[data objectForKey:@"photo"] description] containsString:@"wx.qlogo.cn"]) {
                entityy.headPicPath = [[data objectForKey:@"photo"] description];
            }else{
                entityy.headPicPath = [NSString stringWithFormat:@"%@%@",[NFUserEntity shareInstance].HeadPicpathAppendingString,[[data objectForKey:@"photo"] description]];
            }
//        }
        return entityy;
    }
    return nil;
}


//登陆请求
+ (id)loginRequestManagerHttpParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        if ([[[bodyDic objectForKey:@"status"] description] isEqualToString:@"0"]) {
            //发生错误
            if ( [[bodyDic objectForKey:@"data"] isKindOfClass:[NSArray class]]) {
                for (NSDictionary *errorDict in [bodyDic objectForKey:@"data"]) {
                    NSString *errorInfo = [[errorDict objectForKey:@"info"] description];
                    if (errorInfo.length > 0) {
                        return @{@"status":@"0",kWrongDlog:errorInfo};
                    }
                    
                }
            }
        }else if ([[[bodyDic objectForKey:@"status"] description] isEqualToString:@"1"]){
            return @{@"status":@"1"};
        }
        return bodyDic;
    }
    return nil;
}


//修改密码
+ (id)changePassWordManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        if ([[[bodyDic objectForKey:@"status"] description] isEqualToString:@"0"]) {
            //发生错误
            if ( [[bodyDic objectForKey:@"data"] isKindOfClass:[NSArray class]]) {
                for (NSDictionary *errorDict in [bodyDic objectForKey:@"data"]) {
                    NSString *errorInfo = [[errorDict objectForKey:@"info"] description];
                    if (errorInfo.length > 0) {
                        return @{@"status":@"0",kWrongDlog:errorInfo};
                    }
                    
                }
            }
        }else if ([[[bodyDic objectForKey:@"status"] description] isEqualToString:@"1"]){
            return @{@"status":@"1"};
        }
        return bodyDic;
    }
    return nil;
}

+ (id)getIPManagerManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}



@end
