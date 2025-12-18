//
//  NFMineManager.m
//  nationalFitness
//
//  Created by Joe on 2017/7/14.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "NFMineManager.h"

@implementation NFMineManager


#pragma mark - 注销
- (void)zhuxiaoManagerManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NFMineRequest gotRequest:infoDic andURL:zhuxiaoManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NFMineParser zhuxiaoManagerURLParser:data];
        return bizData;
    };
}


#pragma mark - 查看推送详情
-(void)lookPushStateDetailManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NFMineRequest gotRequest:infoDic andURL:lookPushStateDetailURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NFMineParser lookPushStateDetailParser:data];
        return bizData;
    };
}

#pragma mark - 修改推送
-(void)changePushStateManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NFMineRequest gotRequest:infoDic andURL:changePushStateURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NFMineParser changePushStateParser:data];
        return bizData;
    };
}

#pragma mark - 去水印
-(void)requestWatermarksManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NFMineRequest gotRequest:infoDic andURL:requestWatermarksURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
    id bizData = [NFMineParser requestWatermarksParser:data];
    return bizData;
    };
}

//意见反馈
-(void)SendAddviseManager{
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NFMineRequest gotRequest:infoDic andURL:@""];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
//        id bizData = [NFMineParser SendAddviseParser:data];
        //        return bizData;
        return @{};
    };
}





@end
