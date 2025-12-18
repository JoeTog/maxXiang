//
//  NewHomeParser.h
//  nationalFitness
//
//  Created by 童杰 on 2017/2/25.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "NFBaseParser.h"
#import "ZJContact.h"
#import "UIImageView+WebCache.h"
#import "NewHomeEntity.h"
#import "NFMyManage.h"
#import "YYModel.h"



@interface NewHomeParser : NFBaseParser

#pragma mark - 主页数据请求第一个
+ (id)homeRequestFirstParser:(NSData *)data;

//标示已查看
+ (id)markedViewManagerParser:(NSData *)data;

+(id)getDCLListManagerParser:(NSData *)data;

#pragma mark - 删除消息
+(id)delegateListWithIdParser:(NSData *)data;

#pragma mark - 已读
+(id)readedListParser:(NSData *)data;

#pragma mark - 检测
+(id)CheckManagerManagerParser:(NSData *)data;













@end
