//
//  NewHomeManager.m
//  nationalFitness
//
//  Created by 童杰 on 2017/2/25.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "NewHomeManager.h"

@implementation NewHomeManager


#pragma mark - 
-(void)CheckRequestManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NewHomeRequest gotRequest:infoDic andURL:openRequestManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NewHomeParser CheckManagerManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
}

#pragma mark - 已读
-(void)readedListManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NewHomeRequest gotRequest:infoDic andURL:readedListUrl];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NewHomeParser readedListParser:data];
        //        return bizData;
        return bizData;
    };
    
}

#pragma mark - 删除消息
-(void)delegateListWithIdManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NewHomeRequest gotRequest:infoDic andURL:delegateListWithIdUrl];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NewHomeParser delegateListWithIdParser:data];
        //        return bizData;
        return bizData;
    };
    
}

#pragma mark - 主页数据请求第一个
-(void)homeRequestFirstManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NewHomeRequest gotRequest:infoDic andURL:homeRequestFirstUrl];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NewHomeParser homeRequestFirstParser:data];
        //        return bizData;
        return bizData;
    };
    
}

#pragma mark -DCL请求
-(void)getDCLListManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NewHomeRequest gotRequest:infoDic andURL:getDCLListManagerUrl];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NewHomeParser getDCLListManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
}

//标示已查看
-(void)markedViewManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NewHomeRequest gotRequest:infoDic andURL:markedViewManagerUrl];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NewHomeParser markedViewManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
}

//联系人列表
-(void)contantListManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NewHomeRequest gotRequest:infoDic andURL:contantListManagerUrl];

        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = nil;
//                id bizData = [NewHomeParser contantListManagerParserr:@[]];
        //        return bizData;
        return bizData;
    };
    
}
















@end
