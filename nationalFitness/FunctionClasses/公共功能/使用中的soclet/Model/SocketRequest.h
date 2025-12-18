//
//  SocketRequest.h
//  nationalFitness
//
//  Created by joe on 2018/1/25.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "SocketModel.h"
#import "JsonModel.h"
#import <UIKit/UIKit.h>
#import "sys/utsname.h"
#import <AdSupport/AdSupport.h>//获取udid

#define limitCount @"1000" //所有消息历史的分页个数 pageSize

@interface SocketRequest : NSObject


//懒加载
@property (copy, nonatomic) NSMutableDictionary *parms;    //懒加载




+(instancetype)share;

#pragma mark - 请求好友列表
-(void)getFriendList;

#pragma mark - 删除好友请求
-(void)deleteFriendRequest:(NSString *)friendId;

#pragma mark - 申请列表请求 为了显示 是否有添加好友请求
-(void)getIsExistUnReadApply;

#pragma mark - 请求申请列表
-(void)getAddFriendList;

#pragma mark - 获取会话列表请求
-(void)getConversationList;

#pragma mark - 请求已收到 单聊 群聊根据ret区分
-(void)haveReceived:(NSString *)messageId otherPartyId:(NSString *)otherId isSingle:(BOOL)ret;

#pragma mark - 请求已读群聊
-(void)readedRequest:(NSString *)messageId GroupId:(NSString *)groupId;

#pragma mark - 请求已读单聊 【左滑删除】
-(void)readedRequest:(NSString *)messageId receiveName:(NSString *)receiveName;

#pragma mark - 请求某人的个人信息
-(void)requestPersonalInfoWithID:(NSString *)friendId;

#pragma mark - 请求撤回
-(void)drowRequest:(UUMessage *)message;

#pragma mark - 请求正在输入
-(void)enteringRequesst:(ZJContact *)contact;

#pragma mark - 请求结束正在输入
-(void)enteringEndRequest:(ZJContact *)contact;

#pragma mark - 请求群组详情
-(void)requestGroupDetail:(NSString *)groupId;

#pragma mark - 请求单聊历史消息
-(void)getSingleChatDataWithFriendEntity:(ZJContact *)contact LastChatEntity:(MessageChatEntity *)chatEntity;
    
#pragma mark - 请求群聊消息 GroupCreateSuccessEntity
-(void)getGroupChatData:(GroupCreateSuccessEntity *)groupCreateSEntity AndChatEntity:(MessageChatEntity *)chatEntity;

#pragma mark - 单聊详情 暂无接口
-(void)getSingleDetail:(ZJContact *)contact;

#pragma mark - 请求拉黑或者取消拉黑
-(void)pullBlackType:(BOOL)type;

#pragma mark - 请求屏蔽朋友圈
-(void)limitDynamicType:(BOOL)type;

#pragma mark - 创建群组请求 request
-(void)createGroupRequest:(NSArray *)memberArr;

#pragma mark - 群组详情请求
-(void)getGroupDetail:(NSString *)groupId;

#pragma mark - 设置群组信息
-(void)setGroupInfoWithDict:(NSDictionary *)infoDict WithGroupId:(NSString *)groupId;

#pragma mark - 退出群组请求
-(void)requestExitGroup:(NSString *)groupId;

#pragma mark - 解散群组请求
-(void)requestGroupDissolute:(NSString *)groupId;

#pragma 编辑修改我的本群昵称 暂无接口
-(void)requestEditLocalGroupNickName:(NSString *)newName GroupId:(NSString *)groupId;

#pragma 保存、取消群聊到列表
-(void)saveGroupToList:(NSString *)type GroupId:(NSString *)groupId;

#pragma mark - 创建群组请求
-(void)createGroupRequest:(NSArray *)memberArr GroupCreateSuccessEntity:(GroupCreateSuccessEntity *)createSuccessE;

#pragma mark - 群主踢人
-(void)groupOwnerOutMember:(NSArray *)memberArr GroupId:(NSString *)groupId;

#pragma mark - 同意添加好友请求
-(void)acceptFriendAddRequest:(FriendAddListEntity *)entity;

#pragma mark - 请求已读申请列表
-(void)haveReadApplyListRequest;

#pragma mark - 删除、忽略该申请
-(void)ignoreApply:(FriendAddListEntity *)addEntity;

#pragma mark - 搜索好友请求
-(void)searchFriendRequest:(NSString *)keyString;
    
#pragma mark - 发送好友请求
-(void)sendFriendAddRequest:(NSString *)friendName;

#pragma mark - 请求群组
-(void)requestGroupArr;

#pragma mark - 设置头像请求
-(void)setHeadPicthWithUr:(NSString *)picPath;

#pragma mark - 退出登录 不需要收到退出消息
-(void)quitSocketRequest;

#pragma mark - 用户绑定极光id
-(void)setJPUSHServiceId;

#pragma mark - 用户清空极光id
-(void)clearJPUSHServiceId;

#pragma mark - 账号密码登录
-(void)loginWithDefaultTypeWithName:(NSString *)userName AndPassWord:(NSString *)password;
    
#pragma mark - 微信登录请求
-(void)weixinLoginRequest:(NSDictionary *)userInfo;

#pragma mark - 扫码登录
-(void)QRCodeLoginWithWebClientId:(NSString *)ClientId;








#pragma mark - 数据恢复接口
#pragma mark - 请求所有单聊历史消息
-(void)getAllDataOfSingleChatWithFriendId:(NSString *)friendId FriendName:(NSString *)friendName;

#pragma mark - 请求所有单聊历史消息
-(void)getAllDataOfSingleChatWithFriendId:(NSString *)friendId FriendName:(NSString *)friendName LastMessageId:(NSString *)messageId;
    
    
#pragma mark - 请求所有群聊历史消息
-(void)getAllDataOfGroupChatWithGroupId:(NSString *)friendId GroupName:(NSString *)friendName;

#pragma mark - 请求所有群聊历史消息
-(void)getAllDataOfGroupChatWithGroupId:(NSString *)friendId GroupName:(NSString *)friendName LastMessageId:(NSString *)messageId;
    
    
#pragma mark - 请求所有群组
-(void)requestAllGroupArr;






@end
