//
//  LoginManager.m
//  nationalFitness
//
//  Created by 童杰 on 2017/3/13.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "LoginManager.h"

@implementation LoginManager


-(void)testAPIManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    //
    //获取request对象-----网络层构建
    requestGetter = ^ {//
//        NSString *urlll  = @"http://192.168.2.248:8003/towerDefence/user/forget";
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:@"http://tulong.maxxiang.com/towerDefence/msg/querybyname"];
//        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:urlll];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser tulongresetPswManagerParser:data];
        return bizData;
        
    };
}



#pragma mark - 上传cookie
-(void)uploadCookieManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    //
    //获取request对象-----网络层构建
    requestGetter = ^ {//
//        NSString *cookieee = [NSString stringWithFormat:@"KuGoo=%@",[[[infoDic objectForKey:@"cook"] description] stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
//        cookieee = [cookieee stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
//        cookieee = [cookieee stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
//        cookieee = [cookieee stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
//        [value stringByAddingPercentEscapesUsingEncoding: NSUTF8StringEncoding]
//        NSString *url = [NSString stringWithFormat:@"http://tulong.maxxiang.com/towerDefence/getcookie/getcookiebyios?phone=%@&cook=%@",[[infoDic objectForKey:@"phone"] description],cookieee];
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:@"http://tulong.maxxiang.com/towerDefence/getcookie/getcookiebyios"];
//        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:urlll];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser uploadCookieManagerParser:data];
        return bizData;
        
    };
}



//屠龙忘记密码
-(void)tulongresetPswManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    //
    //获取request对象-----网络层构建
    requestGetter = ^ {//
//        NSString *urlll  = @"http://192.168.2.248:8003/towerDefence/user/forget";
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:@""];
//        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:urlll];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser tulongresetPswManagerParser:data];
        return bizData;
        
    };
}

#pragma mark - 屠龙 注册请求
-(void)tolongregisterNewAccount{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    //
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSString *urlll  = @"http://192.168.2.248:8003/towerDefence/user/register";
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:tolongregisterNewAccountURL];
//        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:urlll];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser registerNewAccountParser:data];
        return bizData;
        
    };
}


#pragma mark - 注册请求
-(void)registerNewAccountManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:registerNewAccountURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser registerNewAccountParser:data];
        return bizData;
        
    };
}


#pragma mark - 屠龙 请求修改密码
-(void)tolongforgetPasswordManage{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        
            NSString *urlll  = @"http://192.168.2.248:8003/towerDefence/user/forget";
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:tolongforgetPasswordManageURL];
//        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:urlll];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser forgetPasswordManagerParser:data];
        return bizData;
        
    };
}

#pragma mark - 请求修改密码
-(void)forgetPasswordManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:forgetPasswordManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser forgetPasswordManagerParser:data];
        return bizData;
        
    };
}

#pragma mark - 退出请求
-(void)requestQuitManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:requestQuitManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser requestQuitManagerParser:data];
        return bizData;
        
    };
}

//请求验证token.
-(void)requestVertifytokenManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:requestVertifytokenURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser requestVertifytokenManagerParser:data];
        return bizData;
        
    };
}

-(void)openRequestManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:openRequestManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser openRequestManagerParser:data];
        return bizData;
        
    };
}


#pragma mark - tulong 获取忘记密码验证码请求
-(void)tolonggotForgotVerificationManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:tolonggotForgotVerificationManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser gotForgotVerificationManagerParser:data];
        return bizData;
    };
}


#pragma mark - 获取忘记密码验证码
-(void)gotForgotVerificationManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:gotForgotVerificationManager];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser gotForgotVerificationManagerParser:data];
        return bizData;
    };
}

//验证码请求 屠龙
-(void)tolongverificationManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        
        NSString *urrl = [NSString stringWithFormat:@"" tulongkServiceReplaceLocation"sendcode?phone=%@",[infoDic objectForKey:@"phone"]];
//        urrl = @"http://tulong.maxxiang.com/towerDefence/monster/bynum?num=2000&group=a";
//        urrl = @"http://tulong.maxxiang.com/towerDefence/alipay/webPay";
        urrl = @"http://192.168.2.248:8003/towerDefence/user/sendcode";
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:tolonggotForgotVerificationManagerURL];
//        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:urrl];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser gotForgotVerificationManagerParser:data];
        return bizData;
    };
}




//验证码请求
-(void)gotVerificationManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:gotVerificationURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser gotVerificationManagerParser:data];
        return bizData;
    };
}

//登陆请求loginRequestManagerURL
-(void)loginRequestManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:loginRequestURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
                id bizData = [LoginParser loginRequestManagerHttpParser:data];
                return bizData;
        
    };
}

//修改密码
-(void)changePassWordManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
//    __strong NSData *imageData = [_argList objectAtIndex:1];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:changePassWordURL];
        
        return request;
    };
//    requestGetter = ^ {
//        NSURLRequest *request = [LoginRequest uploadPicRequestWithParams:infoDic imageData:imageData];
//
//        return request;
//    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser changePassWordManagerParser:data];
                return bizData;
//        return nil;
    };
}

//修改头像
-(void)changeHeadPicpathManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    __strong NSData *imageData = [_argList objectAtIndex:1];
    
    requestGetter = ^ {
        NSURLRequest *request = [LoginRequest uploadPicRequestWithParams:infoDic imageData:imageData];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser uploadPictureManagerParser:data];
        return bizData;
        //        return nil;
    };
}

#pragma mark - 请求ip地址
-(void)getIPManagerManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:@"http://ip.taobao.com/service/getIpInfo.php?ip=myip"];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser getIPManagerManagerParser:data];
        return bizData;
        //        return nil;
    };
}

#pragma mark - 登陆网易语音
-(void)loginWangYiYuYinManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    requestGetter = ^ {//
        NSURLRequest *request = [LoginRequest gotRequest:infoDic andURL:loginWangYiYuYinURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [LoginParser getIPManagerManagerParser:data];
        return bizData;
        //        return nil;
    };
}

//获取图片后缀
+ (NSString *)typeForImageData:(NSData *)data {
    uint8_t c;
    
    [data getBytes:&c length:1];
    
    switch (c) {
            
        case 0xFF:
            
            return @"jpeg";
            
        case 0x89:
            
            return @"png";
            
        case 0x47:
            
            return @"gif";
            
        case 0x49:
            
        case 0x4D:
            
            return @"tiff";
            
    }
    
    return nil;
    
}



@end
