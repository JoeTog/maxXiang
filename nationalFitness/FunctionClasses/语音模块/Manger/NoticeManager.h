//
//  NoticeManager.h
//  nationalFitness
//
//  Created by joe on 2019/1/14.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "NFBaseManager.h"

@interface NoticeManager : NFBaseManager


//根据uid请求用户信息
-(void)getUserinfoManager;


#pragma mark - 获取房间信息
-(void)getRoomInfoManager;

#pragma mark - 获取房间详细信息
-(void)getRoomDetailInfoManager;

#pragma mark - 获取房间所有人
-(void)getAllMembersManager;

#pragma mark - 请求房间成员详细信息
-(void)MembersDetailInfoWChatIdsManager;

#pragma mark - 获取成员头像昵称
-(void)getMemberheadAndNameWithRoomIdManager;

//
#pragma mark -  请求房间用户列表
-(void)requestRoomUserListManager;








@end
