//
//  SocketRequest.m
//  nationalFitness
//
//  Created by joe on 2018/1/25.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "SocketRequest.h"

@implementation SocketRequest{
    
    SocketModel *socketModel;
    
}

+(instancetype)share
{
    static dispatch_once_t onceToken;
    static SocketRequest * instance=nil;
    dispatch_once(&onceToken,^{
        instance=[[self alloc]init];
    });
    return instance;
}

#pragma mark - 请求好友列表
-(void)getFriendList{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"action"] = @"getFriendList";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}


#pragma mark - 删除好友请求
-(void)deleteFriendRequest:(NSString *)friendId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"delFriend";
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"friendId"] = friendId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
    }
}

#pragma mark - 申请列表请求 为了显示 是否有添加好友请求
-(void)getIsExistUnReadApply{
    socketModel = [SocketModel share];
//    [SVProgressHUD show];
    //请求人列表获取
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getFriendRequestUnread";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求申请列表
-(void)getAddFriendList{
    socketModel = [SocketModel share];
//    [SVProgressHUD show];
    //请求人列表获取
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getFriendRequest";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 获取会话列表请求
-(void)getConversationList{
    socketModel = [SocketModel share];
    //    [SVProgressHUD show];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getConversationListNew";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求已收到 单聊 群聊根据ret区分
-(void)haveReceived:(NSString *)messageId otherPartyId:(NSString *)otherId isSingle:(BOOL)ret{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"typing"] = @"";
    if (ret) {
        self.parms[@"action"] = @"setMessageReceived";
    }else{
        self.parms[@"action"] = @"setMessageReceived";
    }
    self.parms[@"receiveId"] = otherId;
    self.parms[@"messageId"] = messageId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求已读群聊
-(void)readedRequest:(NSString *)messageId GroupId:(NSString *)groupId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setGroupMsgRead";
    self.parms[@"lastGroupMsgId"] = messageId;
    self.parms[@"groupId"] = groupId;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected] && messageId) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求已读单聊 【左滑删除】
-(void)readedRequest:(NSString *)messageId receiveName:(NSString *)receiveName{
//    [SVProgressHUD show];
    socketModel = [SocketModel share];
    __weak typeof(self)weakSelf=self;
    [weakSelf.parms removeAllObjects];
    weakSelf.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    weakSelf.parms[@"action"] = @"setMessageRead";
    weakSelf.parms[@"messageId"] = messageId;
    weakSelf.parms[@"receiveName"] = receiveName;
    NSString *Json = [JsonModel convertToJsonData:weakSelf.parms];
    [socketModel ping];
    if ([socketModel isConnected] && messageId) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求某人的个人信息 【自己的话就穿自己的id】
-(void)requestPersonalInfoWithID:(NSString *)friendId{//SecretLetterType_PersonalInfoDetail
//    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getUserInfo";
    self.parms[@"userId"] = friendId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求撤回
-(void)drowRequest:(UUMessage *)message{
    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"userOperationMsg";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"operation"] = @"user_cancel";
    self.parms[@"msgId"] = message.chatId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
        
    }
}

#pragma mark - 请求正在输入
-(void)enteringRequesst:(ZJContact *)contact{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"friendTyping";
    self.parms[@"typing"] = @"1";
    self.parms[@"receiveId"] = contact.friend_userid;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"receiveName"] = contact.friend_username;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
        //由于请求正在输入没有返回 所以这时候不设置超时计算
        [NFUserEntity shareInstance].timeOutCountBegin = NO;
    }else{
    }
}

#pragma mark - 请求结束正在输入
-(void)enteringEndRequest:(ZJContact *)contact{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"friendTyping";
    self.parms[@"typing"] = @"0";
    self.parms[@"receiveId"] = contact.friend_userid;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"receiveName"] = contact.friend_username;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
        //由于请求正在输入没有返回 所以这时候不设置超时计算
        [NFUserEntity shareInstance].timeOutCountBegin = NO;
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求群组详情
-(void)requestGroupDetail:(NSString *)groupId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"groupId"] = groupId;
    self.parms[@"action"] = @"getGroupDetail";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        [socketModel ping];
        if (socketModel.isConnected) {
            [socketModel sendMsg:Json];
        }else{
        }
    }else{
    }
}

#pragma mark - 请求所有单聊历史消息
-(void)getAllDataOfSingleChatWithFriendId:(NSString *)friendId FriendName:(NSString *)friendName{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"friendUserId"] = friendId;
    self.parms[@"friendUserName"] = friendName;
    self.parms[@"action"] = @"getAllMessageList";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if (socketModel.isConnected) {
        [socketModel sendMsg:Json];
    }else{
    }
}

#pragma mark - 请求所有单聊历史消息
-(void)getAllDataOfSingleChatWithFriendId:(NSString *)friendId FriendName:(NSString *)friendName LastMessageId:(NSString *)messageId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getAllMessageList";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"friendUserId"] = friendId;
    self.parms[@"friendUserName"] = friendName;
    self.parms[@"lastMsgId"] = messageId?messageId:@"0";
    self.parms[@"limit"] = limitCount;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if (socketModel.isConnected) {
        [socketModel sendMsg:Json];
    }else{
    }
}

#pragma mark - 请求单聊历史消息
-(void)getSingleChatDataWithFriendEntity:(ZJContact *)contact LastChatEntity:(MessageChatEntity *)chatEntity{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getMessageList";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"conversationUserId"] = contact.friend_userid;
    self.parms[@"conversationUserName"] = contact.friend_username;
    if ([chatEntity.isSelf isEqualToString:@"0"]) {
        //当最后一条数据有时间、chatid并且不是自己发的消息 则设置参数进行请求【当为自己发送的 则可能为自己转发的消息 如果根据这条消息来请求历史消息 那么转发消息时间之前的历史消息会丢失】
        self.parms[@"lastTime"] = @"0";
        self.parms[@"lastId"] = @"0";
    }else{
        self.parms[@"lastTime"] = chatEntity.localReceiveTimeString.length > 0?chatEntity.localReceiveTimeString:@"0";
        self.parms[@"lastId"] = chatEntity.chatId.length > 0?chatEntity.chatId:@"0";
    }
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求所有群聊历史消息
-(void)getAllDataOfGroupChatWithGroupId:(NSString *)friendId GroupName:(NSString *)friendName{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"groupId"] = friendId;
    self.parms[@"groupName"] = friendName;
    self.parms[@"action"] = @"getAllGroupMsgList";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if (socketModel.isConnected) {
        [socketModel sendMsg:Json];
    }else{
    }
}

#pragma mark - 请求所有群聊历史消息
-(void)getAllDataOfGroupChatWithGroupId:(NSString *)friendId GroupName:(NSString *)friendName LastMessageId:(NSString *)messageId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"groupId"] = friendId;
    self.parms[@"groupName"] = friendName;
    self.parms[@"action"] = @"getAllGroupMsgList";
    self.parms[@"lastMsgId"] = messageId?messageId:@"0";
    self.parms[@"limit"] = limitCount;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if (socketModel.isConnected) {
        [socketModel sendMsg:Json];
    }else{
    }
}

#pragma mark - 请求群聊历史消息 GroupCreateSuccessEntity 5012
-(void)getGroupChatData:(GroupCreateSuccessEntity *)groupCreateSEntity AndChatEntity:(MessageChatEntity *)chatEntity{
//    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getGroupMsgList";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"groupId"] = groupCreateSEntity.groupId;
//    self.parms[@"groupName"] = groupCreateSEntity.groupName;
    if (chatEntity.localReceiveTimeString && chatEntity.chatId && ![chatEntity.isSelf isEqualToString:@"0"]) {//当最后一条数据有时间、chatid并且不是自己发的消息 则设置参数进行请求【当为自己发送的 则可能为自己转发的消息 如果根据这条消息来请求历史消息 那么转发消息时间之前的历史消息会丢失】
        self.parms[@"lastMsgTime"] = chatEntity.localReceiveTimeString;
        self.parms[@"lastMsgId"] = chatEntity.chatId;
    }else{
        self.parms[@"lastMsgTime"] = @"0";
        self.parms[@"lastMsgId"] = @"0";
    }
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
                [SVProgressHUD showInfoWithStatus:@"重连时 socket断了"];
    }
}

#pragma mark - 单聊详情 暂无接口
-(void)getSingleDetail:(ZJContact *)contact{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"friendUserId"] = contact.friend_userid;
    self.parms[@"action"] = @"detail";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        [socketModel ping];
        if (socketModel.isConnected) {
            //            [socketModel sendMsg:Json];
        }else{
        }
    }else{
    }
}

#pragma mark - 请求拉黑或者取消拉黑
-(void)pullBlackType:(BOOL)type{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    if (type) {
        //1 拉黑
        self.parms[@"pullBlackType"] = @"1";
    }else{
        //2 取消拉黑
        self.parms[@"pullBlackType"] = @"2";
    }
    self.parms[@"action"] = @"pullBlack";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        [socketModel ping];
        if (socketModel.isConnected) {
            //            [socketModel sendMsg:Json];
        }else{
        }
    }else{
    }
}

#pragma mark - 请求屏蔽朋友圈
-(void)limitDynamicType:(BOOL)type{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    if (type) {
        //1 屏蔽
        self.parms[@"pullBlackType"] = @"1";
    }else{
        //2 取消屏蔽
        self.parms[@"pullBlackType"] = @"2";
    }
    self.parms[@"action"] = @"pullBlack";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        [socketModel ping];
        if (socketModel.isConnected) {
            //            [socketModel sendMsg:Json];
        }else{
        }
    }else{
    }
}

#pragma mark - 创建群组请求 request
-(void)createGroupRequest:(NSArray *)memberArr{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"createGroup";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSDate *currentDate = [NSDate date];
    NSTimeInterval interval = [currentDate timeIntervalSince1970];
    NSInteger time = interval;
    self.parms[@"createTime"] = [NSString stringWithFormat:@"%ld",time];
    ZJContact *contant = [memberArr firstObject];
    NSString *titleName = [NSString stringWithFormat:@"和%@等人的聊天",contant.friend_nickname];
    self.parms[@"groupName"] = titleName;
    NSMutableArray *arr = [NSMutableArray new];
    for (ZJContact *contact in memberArr) {
        NSMutableDictionary *dict = [NSMutableDictionary new];
        [dict setValue:contact.friend_username forKey:@"userName"];
        [dict setValue:contact.friend_userid forKey:@"userId"];
        [arr addObject:dict];
    }
    self.parms[@"groupUser"] = arr;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
    }
}

#pragma mark - 群组详情请求
-(void)getGroupDetail:(NSString *)groupId{
    socketModel = [SocketModel share];
//    [SVProgressHUD show];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"groupId"] = groupId;
    self.parms[@"action"] = @"getGroupDetail";
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        [socketModel ping];
        if (socketModel.isConnected) {
            [socketModel sendMsg:Json];
        }else{
            //            [SVProgressHUD showInfoWithStatus:kWrongMessage];
        }
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 设置群组信息
-(void)setGroupInfoWithDict:(NSDictionary *)infoDict WithGroupId:(NSString *)groupId{
    socketModel = [SocketModel share];
    [SVProgressHUD show];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setGroupInfo";
    self.parms[@"data"] = infoDict;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    if (groupId.length > 0) {
        self.parms[@"groupId"] = groupId;
    }else{
        self.parms[@"groupId"] = @"";
    }
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if ([socketModel isConnected]) {
        [socketModel ping];
    }
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 退出群组请求
-(void)requestExitGroup:(NSString *)groupId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"userExitGroup";
    self.parms[@"exitTime"] = [NFMyManage getCurrentTimeStamp];
    self.parms[@"groupId"] = groupId;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 解散群组请求
-(void)requestGroupDissolute:(NSString *)groupId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"adminInvalidGroup";
    self.parms[@"invalidTime"] = [NFMyManage getCurrentTimeStamp];
    self.parms[@"groupId"] = groupId;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma 编辑修改我的本群昵称
-(void)requestEditLocalGroupNickName:(NSString *)newName GroupId:(NSString *)groupId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"releaseGroup";
    self.parms[@"groupId"] = groupId;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"nickName"] = newName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
//        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma 保存、取消群聊到列表
-(void)saveGroupToList:(NSString *)type GroupId:(NSString *)groupId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"userSaveGroup";
    self.parms[@"groupId"] = groupId;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"type"] = type;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if (![ClearManager getNetStatus]) {
        //        [SVProgressHUD showInfoWithStatus:kWrongNetMissing];
        return;
    }
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 创建群组请求
-(void)createGroupRequest:(NSArray *)memberArr GroupCreateSuccessEntity:(GroupCreateSuccessEntity *)createSuccessE{
    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    NSMutableArray *arr = [NSMutableArray new];
    //如果已存在群组 则就是拉人进群
    if (createSuccessE) {
        self.parms[@"action"] = @"inviteJoinGroup";
        self.parms[@"groupId"] = createSuccessE.groupId;
        self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
        self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
        for (ZJContact *contact in memberArr) {
            NSMutableDictionary *dict = [NSMutableDictionary new];
            [dict setValue:contact.friend_username forKey:@"friendName"];
            [dict setValue:contact.friend_userid forKey:@"friendId"];
            [arr addObject:dict];
        }
        self.parms[@"groupUser"] = arr;
        NSString *Json = [JsonModel convertToJsonData:self.parms];
        [socketModel ping];
        if ([socketModel isConnected]) {
            [socketModel sendMsg:Json];
        }else{
            //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
        }
    }else{
        //否则就是创建新群组
        [self createGroupRequest:memberArr];
    }
}

#pragma mark - 群主踢人
-(void)groupOwnerOutMember:(NSArray *)memberArr GroupId:(NSString *)groupId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"adminOutGroupUser";
    self.parms[@"groupId"] = groupId;
    NSMutableArray *dropArr = [NSMutableArray new];
    for (ZJContact *contact in memberArr) {
        [dropArr addObject:@{@"dropId":contact.friend_userid,@"dropName":contact.friend_username}];
    }
    self.parms[@"groupUserArr"] = dropArr;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if ([socketModel isConnected]) {
        [socketModel ping];
    }
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 同意添加好友请求
-(void)acceptFriendAddRequest:(FriendAddListEntity *)entity{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"receiveUserName"] = entity.send_user_name;
    self.parms[@"action"] = @"responseFriendRequest";
    self.parms[@"responseAction"] = @"accept";
    self.parms[@"responseId"] = entity.addId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [SVProgressHUD show];
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求已读申请列表
-(void)haveReadApplyListRequest{
    //请求人列表获取
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"readFriendRequest";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }
}

#pragma mark - 删除、忽略该申请
-(void)ignoreApply:(FriendAddListEntity *)addEntity{
    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"ignoreFriendAdd";
    self.parms[@"friendAddId"] = addEntity.addId;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 发送好友请求
-(void)sendFriendAddRequest:(NSString *)friendName{
    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"addFriend";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"addTime"] = [NFMyManage getCurrentTimeStamp];
    self.parms[@"addUserName"] = friendName;
    if ([friendName isEqualToString:[NFUserEntity shareInstance].userName]) {
        [SVProgressHUD showInfoWithStatus:@"不可以添加自己喔"];
        return;
    }
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求群组
-(void)requestGroupArr{
    [SVProgressHUD show];
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getSaveGroupList";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 请求所有群组
-(void)requestAllGroupArr{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"getUserAllGroupList";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 搜索好友请求
-(void)searchFriendRequest:(NSString *)keyString{
    [self.parms removeAllObjects];
    socketModel = [SocketModel share];
    self.parms[@"action"] = @"searchFriend";
    self.parms[@"friendName"] = keyString;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 设置头像请求
-(void)setHeadPicthWithUr:(NSString *)picPath{
    [NFUserEntity shareInstance].IsUploadingPicture = YES;
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setUserInfo";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"data"] = @{@"photo":picPath};
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 退出登录 不需要收到退出消息
-(void)quitSocketRequest{
    [SVProgressHUD show];
    socketModel = [SocketModel share];
    //请求人列表获取
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"userLogout";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 用户绑定极光id
-(void)setJPUSHServiceId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setUserInfo";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"data"] = @{@"reg_id":[JPUSHService registrationID]};
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected] && [JPUSHService registrationID]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}

#pragma mark - 用户清空极光id
-(void)clearJPUSHServiceId{
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"setUserInfo";
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"data"] = @{@"reg_id":@""};
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel ping];
    if ([socketModel isConnected] && [JPUSHService registrationID]) {
        [socketModel sendMsg:Json];
    }else{
        //        [SVProgressHUD showInfoWithStatus:kWrongMessage];
    }
}


#pragma mark - 账号密码登录
-(void)loginWithDefaultTypeWithName:(NSString *)userName AndPassWord:(NSString *)password{
    [NFUserEntity shareInstance].userType = NFUserGeneral;
    //调用获取ui中的值 需要在主线程中执行并且为strongself 不能为weakself。
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"userLogin";
    self.parms[@"username"] = userName;
    if (userName.length == 0) {
        return;
    }
    
    
    
    
    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:password];
    if (password.length == 0) {
        return;
    }
    //idfv IDFV Vindor标示符
    NSString *adId = [[[ASIdentifierManager sharedManager] advertisingIdentifier] UUIDString];
    self.parms[@"password"] = pwd;
    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码 IDFA 广告标示符
    self.parms[@"phoneType"] = [self getDeviceVersion];//设备类型
    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"loginIp"] = [NFUserEntity shareInstance].netIP.length > 0?[NFUserEntity shareInstance].netIP:[SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"apns_production"] = APNSEnvironmental;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        //        [SVProgressHUD showInfoWithStatus:@"连接成功!"];
        [socketModel sendMsg:Json];
    }
}



#pragma mark - 微信登录请求
-(void)weixinLoginRequest:(NSDictionary *)userInfo{
    socketModel = [SocketModel share];
    [NFUserEntity shareInstance].userType = NFUserWX;
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"wxLogin";
    self.parms[@"headimgurl"] = [userInfo objectForKey:@"headimgurl"];
    self.parms[@"nickname"] = [userInfo objectForKey:@"nickname"];
    //    self.parms[@"headimgurl"] = [NFUserEntity shareInstance].WXHeadPicpath;
    //    self.parms[@"nickname"] = [NFUserEntity shareInstance].WXNickName;
    self.parms[@"openid"] = [userInfo objectForKey:@"openid"];
    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
    self.parms[@"phoneType"] = [self getDeviceVersion];//设备类型
    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    self.parms[@"loginIp"] = [NFUserEntity shareInstance].netIP.length > 0?[NFUserEntity shareInstance].netIP:[SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
    
    self.parms[@"apns_production"] = APNSEnvironmental;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    [socketModel sendMsg:Json];
}

#pragma mark - 扫码登录
-(void)QRCodeLoginWithWebClientId:(NSString *)ClientId{
//    [NFUserEntity shareInstance].userType = NFUserGeneral;
    //调用获取ui中的值 需要在主线程中执行并且为strongself 不能为weakself。
    socketModel = [SocketModel share];
    [self.parms removeAllObjects];
    self.parms[@"action"] = @"scanLogin";
    
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:password];
    if (password.length == 0) {
        pwd = @"";
    }
    NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
    if (weixinId.length > 0 && [NFUserEntity shareInstance].isBang) {//有微信id并且绑定了哈吼账号 则传空
        
    }else if (weixinId.length > 0 && ![NFUserEntity shareInstance].isBang){//有微信id。但是没有绑定哈吼账号
        [SVProgressHUD showInfoWithStatus:@"请先绑定哈吼账号"];
        return;
    }
    self.parms[@"password"] = pwd;
    self.parms[@"userName"] = [NFUserEntity shareInstance].userName;
    self.parms[@"userId"] = [NFUserEntity shareInstance].userId;
    self.parms[@"webClientId"] = ClientId;
    NSString *Json = [JsonModel convertToJsonData:self.parms];
    if (socketModel.isConnected) {
        //        [SVProgressHUD showInfoWithStatus:@"连接成功!"];
        [socketModel sendMsg:Json];
    }
}

















- (NSString *)getDeviceVersion{
    // 需要#import "sys/utsname.h"
#warning 题主呕心沥血总结！！最全面！亲测！全网独此一份！！
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *deviceString = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    
    if ([deviceString isEqualToString:@"iPhone3,1"])    return @"iPhone 4";
    if ([deviceString isEqualToString:@"iPhone3,2"])    return @"iPhone 4";
    if ([deviceString isEqualToString:@"iPhone3,3"])    return @"iPhone 4";
    if ([deviceString isEqualToString:@"iPhone4,1"])    return @"iPhone 4S";
    if ([deviceString isEqualToString:@"iPhone5,1"])    return @"iPhone 5";
    if ([deviceString isEqualToString:@"iPhone5,2"])    return @"iPhone 5 (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone5,3"])    return @"iPhone 5c (GSM)";
    if ([deviceString isEqualToString:@"iPhone5,4"])    return @"iPhone 5c (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone6,1"])    return @"iPhone 5s (GSM)";
    if ([deviceString isEqualToString:@"iPhone6,2"])    return @"iPhone 5s (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone7,1"])    return @"iPhone 6 Plus";
    if ([deviceString isEqualToString:@"iPhone7,2"])    return @"iPhone 6";
    if ([deviceString isEqualToString:@"iPhone8,1"])    return @"iPhone 6s";
    if ([deviceString isEqualToString:@"iPhone8,2"])    return @"iPhone 6s Plus";
    if ([deviceString isEqualToString:@"iPhone8,4"])    return @"iPhone SE";
    // 日行两款手机型号均为日本独占，可能使用索尼FeliCa支付方案而不是苹果支付
    if ([deviceString isEqualToString:@"iPhone9,1"] || [deviceString isEqualToString:@"iPhone9,3"]) {
        return @"iPhone 7";
    }
    if ([deviceString isEqualToString:@"iPhone9,2"] || [deviceString isEqualToString:@"iPhone9,4"]) {
        return @"iPhone 7 Plus";
    }
    if ([deviceString isEqualToString:@"iPhone10,1"] || [deviceString isEqualToString:@"iPhone10,4"]) {
        return @"iPhone 8";
    }
    if ([deviceString isEqualToString:@"iPhone10,2"] || [deviceString isEqualToString:@"iPhone10,5"]) {
        return @"iPhone 8 Plus";
    }
    if ([deviceString isEqualToString:@"iPhone10,3"] || [deviceString isEqualToString:@"iPhone10,6"]) {
        return @"iPhone X";
    }
    if ([deviceString isEqualToString:@"iPhone9,1"])    return @"国行、日版、港行iPhone 7";
    if ([deviceString isEqualToString:@"iPhone9,2"])    return @"港行、国行iPhone 7 Plus";
    if ([deviceString isEqualToString:@"iPhone9,3"])    return @"美版、台版iPhone 7";
    if ([deviceString isEqualToString:@"iPhone9,4"])    return @"美版、台版iPhone 7 Plus";
    if ([deviceString isEqualToString:@"iPhone10,1"])   return @"国行(A1863)、日行(A1906)iPhone 8";
    if ([deviceString isEqualToString:@"iPhone10,4"])   return @"美版(Global/A1905)iPhone 8";
    if ([deviceString isEqualToString:@"iPhone10,2"])   return @"国行(A1864)、日行(A1898)iPhone 8 Plus";
    if ([deviceString isEqualToString:@"iPhone10,5"])   return @"美版(Global/A1897)iPhone 8 Plus";
    if ([deviceString isEqualToString:@"iPhone10,3"])   return @"国行(A1865)、日行(A1902)iPhone X";
    if ([deviceString isEqualToString:@"iPhone10,6"])   return @"美版(Global/A1901)iPhone X";
    
    if ([deviceString isEqualToString:@"iPod1,1"])      return @"iPod Touch 1G";
    if ([deviceString isEqualToString:@"iPod2,1"])      return @"iPod Touch 2G";
    if ([deviceString isEqualToString:@"iPod3,1"])      return @"iPod Touch 3G";
    if ([deviceString isEqualToString:@"iPod4,1"])      return @"iPod Touch 4G";
    if ([deviceString isEqualToString:@"iPod5,1"])      return @"iPod Touch (5 Gen)";
    
    if ([deviceString isEqualToString:@"iPad1,1"])      return @"iPad";
    if ([deviceString isEqualToString:@"iPad1,2"])      return @"iPad 3G";
    if ([deviceString isEqualToString:@"iPad2,1"])      return @"iPad 2 (WiFi)";
    if ([deviceString isEqualToString:@"iPad2,2"])      return @"iPad 2";
    if ([deviceString isEqualToString:@"iPad2,3"])      return @"iPad 2 (CDMA)";
    if ([deviceString isEqualToString:@"iPad2,4"])      return @"iPad 2";
    if ([deviceString isEqualToString:@"iPad2,5"])      return @"iPad Mini (WiFi)";
    if ([deviceString isEqualToString:@"iPad2,6"])      return @"iPad Mini";
    if ([deviceString isEqualToString:@"iPad2,7"])      return @"iPad Mini (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad3,1"])      return @"iPad 3 (WiFi)";
    if ([deviceString isEqualToString:@"iPad3,2"])      return @"iPad 3 (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad3,3"])      return @"iPad 3";
    if ([deviceString isEqualToString:@"iPad3,4"])      return @"iPad 4 (WiFi)";
    if ([deviceString isEqualToString:@"iPad3,5"])      return @"iPad 4";
    if ([deviceString isEqualToString:@"iPad3,6"])      return @"iPad 4 (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad4,1"])      return @"iPad Air (WiFi)";
    if ([deviceString isEqualToString:@"iPad4,2"])      return @"iPad Air (Cellular)";
    if ([deviceString isEqualToString:@"iPad4,4"])      return @"iPad Mini 2 (WiFi)";
    if ([deviceString isEqualToString:@"iPad4,5"])      return @"iPad Mini 2 (Cellular)";
    if ([deviceString isEqualToString:@"iPad4,6"])      return @"iPad Mini 2";
    if ([deviceString isEqualToString:@"iPad4,7"])      return @"iPad Mini 3";
    if ([deviceString isEqualToString:@"iPad4,8"])      return @"iPad Mini 3";
    if ([deviceString isEqualToString:@"iPad4,9"])      return @"iPad Mini 3";
    if ([deviceString isEqualToString:@"iPad5,1"])      return @"iPad Mini 4 (WiFi)";
    if ([deviceString isEqualToString:@"iPad5,2"])      return @"iPad Mini 4 (LTE)";
    if ([deviceString isEqualToString:@"iPad5,3"])      return @"iPad Air 2";
    if ([deviceString isEqualToString:@"iPad5,4"])      return @"iPad Air 2";
    if ([deviceString isEqualToString:@"iPad6,3"])      return @"iPad Pro 9.7";
    if ([deviceString isEqualToString:@"iPad6,4"])      return @"iPad Pro 9.7";
    if ([deviceString isEqualToString:@"iPad6,7"])      return @"iPad Pro 12.9";
    if ([deviceString isEqualToString:@"iPad6,8"])      return @"iPad Pro 12.9";
    if ([deviceString isEqualToString:@"iPad6,11"])    return @"iPad 5 (WiFi)";
    if ([deviceString isEqualToString:@"iPad6,12"])    return @"iPad 5 (Cellular)";
    if ([deviceString isEqualToString:@"iPad7,1"])     return @"iPad Pro 12.9 inch 2nd gen (WiFi)";
    if ([deviceString isEqualToString:@"iPad7,2"])     return @"iPad Pro 12.9 inch 2nd gen (Cellular)";
    if ([deviceString isEqualToString:@"iPad7,3"])     return @"iPad Pro 10.5 inch (WiFi)";
    if ([deviceString isEqualToString:@"iPad7,4"])     return @"iPad Pro 10.5 inch (Cellular)";
    
    if ([deviceString isEqualToString:@"AppleTV2,1"])    return @"Apple TV 2";
    if ([deviceString isEqualToString:@"AppleTV3,1"])    return @"Apple TV 3";
    if ([deviceString isEqualToString:@"AppleTV3,2"])    return @"Apple TV 3";
    if ([deviceString isEqualToString:@"AppleTV5,3"])    return @"Apple TV 4";
    
    if ([deviceString isEqualToString:@"i386"])         return @"Simulator";
    if ([deviceString isEqualToString:@"x86_64"])       return @"Simulator";
    
    return deviceString;
}

//懒加载
-(NSMutableDictionary *)parms{
    if (!_parms) {
        _parms = [[NSMutableDictionary alloc] init];
    }
    return _parms;
}

@end
