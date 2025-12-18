//
//  NewHomeParser.m
//  nationalFitness
//
//  Created by 童杰 on 2017/2/25.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "NewHomeParser.h"

@implementation NewHomeParser

#pragma mark - 主页数据请求第一个
+ (id)homeRequestFirstParser:(NSData *)data{
//    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        
        return bodyDic;
    }
    return nil;
}

#pragma mark - 检测
+(id)CheckManagerManagerParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

#pragma mark - 删除消息
+(id)delegateListWithIdParser:(NSData *)data{
    //    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

//标示已查看
+ (id)markedViewManagerParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

#pragma mark - 已读
+(id)readedListParser:(NSData *)data{
    NSDictionary * bodyDic = [self gotDataNoKeyParser:data];
    if (bodyDic) {
        
        return bodyDic;
    }
    return nil;
}

//DCL请求
+(id)getDCLListManagerParser:(NSData *)data{
    NSDictionary * bodyDict = [self gotDataNoKeyParser:data];
    if (bodyDict) {
        NSMutableArray *mutableArr = [NSMutableArray new];
        for (NSDictionary *dict in [bodyDict objectForKey:@"data"]) {
            MessageEntity *entity = [MessageEntity new];
            entity.datetime = [self NSStringWithNameKey:@"pushtime" fromDict:dict];
            entity.messageId = [self NSStringWithNameKey:@"id" fromDict:dict];
//            entity.messageId = [self NSStringWithKey:@"param" fromDict:dict];
//            if (entity.messageId.length == 0) {
//                entity.messageId = [self NSStringWithNameKey:@"id" fromDict:dict];
//            }
            entity.isread = [self NSStringWithNumKey:@"isread" fromDict:dict];
            entity.msgtype = [self NSStringWithNameKey:@"msgtype" fromDict:dict];
            entity.roomId = [self NSStringWithNameKey:@"roomId" fromDict:dict];
            entity.text = [self NSStringWithNameKey:@"text" fromDict:dict];
            [mutableArr addObject:entity];
        }
        return mutableArr;
        
    }
    return nil;
    
    
    
    
    
}

@end
