//
//  NewHomeManager.h
//  nationalFitness
//
//  Created by 童杰 on 2017/2/25.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "NFBaseManager.h"
#import "NewHomeEntity.h"
#import "NewHomeParser.h"
#import "NewHomeRequest.h"

@interface NewHomeManager : NFBaseManager

//联系人列表
-(void)contantListManager;

#pragma mark - 主页数据请求第一个
-(void)homeRequestFirstManager;

#pragma mark - exe首页接口homeFocusListtManager


#pragma mark -DCL请求
-(void)getDCLListManager;

//标示已查看
-(void)markedViewManager;

#pragma mark - 删除消息
-(void)delegateListWithIdManager;

#pragma mark - 已读
-(void)readedListManager;

#pragma mark - 检测
-(void)CheckRequestManager;












@end
