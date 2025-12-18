

//
//  NoticeManager.m
//  nationalFitness
//
//  Created by joe on 2019/1/14.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "NoticeManager.h"
#import "NoticeParser.h"
#import "NoticeRequest.h"

@implementation NoticeManager


#pragma mark -  请求房间用户列表
-(void)requestRoomUserListManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NoticeRequest gotRequest:infoDic andURL:requestRoomUserListManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NoticeParser requestRoomUserListManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
}


//根据uid请求用户信息
-(void)getUserinfoManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NoticeRequest gotRequest:infoDic andURL:getUserinfoManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NoticeParser getUserinfoManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
}


#pragma mark - 获取房间信息 
-(void)getRoomInfoManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NoticeRequest gotRequest:infoDic andURL:getRoomInfoManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NoticeParser getRoomInfoManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
    
}


#pragma mark - 获取房间详细信息
-(void)getRoomDetailInfoManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NoticeRequest gotRequest:infoDic andURL:getRoomDetailInfoManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NoticeParser getRoomDetailInfoManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
    
}

#pragma mark - 获取房间所有人
-(void)getAllMembersManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NoticeRequest gotRequest:infoDic andURL:getAllMembersManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NoticeParser getAllMembersManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
    
}

#pragma mark - 请求房间成员详细信息
-(void)MembersDetailInfoWChatIdsManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NoticeRequest gotRequest:infoDic andURL:MembersDetailInfoWChatIdsManagerURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NoticeParser MembersDetailInfoWChatIdsManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
    
}

#pragma mark - 获取成员头像昵称
-(void)getMemberheadAndNameWithRoomIdManager{
    
    __strong NSDictionary *infoDic = [_argList objectAtIndex:0];
    
    //获取request对象-----网络层构建
    requestGetter = ^ {
        NSURLRequest *request = [NoticeRequest gotRequest:infoDic andURL:getMemberheadAndNameWithRoomIdURL];
        
        return request;
    };
    
    //网络数据解析为结构化数据----解析层
    handler = ^(NSURLResponse* response, NSData* data, NSError* connectionError) {
        id bizData = [NoticeParser MembersDetailInfoWChatIdsManagerParser:data];
        //        return bizData;
        return bizData;
    };
    
    
}



@end
