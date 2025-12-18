//
//  NoticeParser.h
//  nationalFitness
//
//  Created by joe on 2019/1/14.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "NFBaseParser.h"
#import "NTESMeetingMember.h"

@interface NoticeParser : NFBaseParser


//根据uid请求用户信息
+ (id)getUserinfoManagerParser:(NSData *)data;

#pragma mark - 获取房间信息
+ (id)getRoomInfoManagerParser:(NSData *)data;

#pragma mark - 获取房间详细信息
+ (id)getRoomDetailInfoManagerParser:(NSData *)data;

#pragma mark - 获取房间所有人
+ (id)getAllMembersManagerParser:(NSData *)data;

#pragma mark - 请求房间成员详细信息
+ (id)MembersDetailInfoWChatIdsManagerParser:(NSData *)data;

#pragma mark -  请求房间用户列表
+ (id)requestRoomUserListManagerParser:(NSData *)data;











@end
