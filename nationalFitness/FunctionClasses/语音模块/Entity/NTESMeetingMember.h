//
//  NTESMeetingUser.h
//  NIM
//
//  Created by chris on 2017/5/15.
//  Copyright © 2017年 Netease. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef NS_ENUM (NSInteger,NTESMeetingMemberState){
    NTESMeetingMemberStateConnecting,   //连接中
    NTESMeetingMemberStateTimeout,      //未连接
    NTESMeetingMemberStateConnected,    //已连接
    NTESMeetingMemberStateDisconnected, //已挂断
};

@interface NTESMeetingMember : NSObject


/**
 *  是否是房主
 */
@property (nonatomic,assign)   BOOL IsFangZhu;

/**
 *  accid
 */
@property (nonatomic,copy)   NSString *accid;

@property (nonatomic,copy)   NSString *userId;

@property (nonatomic,copy)   NSString *roomId;

@property (nonatomic,assign) NTESMeetingMemberState state;

@property (nonatomic,assign) BOOL mute;//是否静音


//后加
/**
 *  显示名
 */
@property (nonatomic,copy)   NSString *showName;

/**
 *  头像url
 */
@property (nonatomic,copy)   NSString *avatarUrlString;

/**
 *  财富等级logo
 */
@property (nonatomic,copy)   NSString *starIcon;

/**
 *  头像图片
 */
@property (nonatomic,strong) UIImage  *avatarImage;


@property (nonatomic,copy)   NSString *timeString;//时间


@property (nonatomic,copy)   NSString *earnString;



@end


@interface DetailEntity : NSObject


@property (nonatomic,assign)   int num;

@property (nonatomic,copy)   NSString *numString;

@property (nonatomic,copy)   NSString *headImageString;

@property (nonatomic,copy)   NSString *nickName;

@property (nonatomic,copy)   NSString *levelString;

@property (nonatomic,copy)   NSString *starCount;




@end




