//
//  NoticeParser.m
//  nationalFitness
//
//  Created by joe on 2019/1/14.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "NoticeParser.h"

@implementation NoticeParser



//根据uid请求用户信息
+ (id)getUserinfoManagerParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

#pragma mark - 获取房间简单信息
+ (id)getRoomInfoManagerParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary *bodyDict = [self gotDataNoKeyParser:data];
    if (bodyDict) {
        
        return bodyDict;
        
    }
    return nil;
}

#pragma mark - 获取房间详细信息
+ (id)getRoomDetailInfoManagerParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary *bodyDict= [self gotDataNoKeyParser:data];
    if (bodyDict) {
        
        return bodyDict;
        
    }
    return nil;
}

#pragma mark - 获取房间所有人
+ (id)getAllMembersManagerParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary *bodyDict= [self gotDataNoKeyParser:data];
    if (bodyDict) {
        
        return bodyDict;
        
    }
    return nil;
}

#pragma mark - 请求房间成员详细信息
+ (id)MembersDetailInfoWChatIdsManagerParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary *bodyDict= [self gotDataNoKeyParser:data];
    if (bodyDict) {
        
        return bodyDict;
        
    }
    return nil;
}

#pragma mark -  请求房间用户列表
+ (id)requestRoomUserListManagerParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary *bodyDict= [self gotDataNoKeyParser:data];
    if (bodyDict) {
        
        return bodyDict;
        
    }
    return nil;
}












@end
