//
//  TeamMeetingViewController.h
//  nationalFitness
//
//  Created by joe on 2019/1/14.
//  Copyright © 2019年 chenglong. All rights reserved.
//
//
#import "NFbaseViewController.h"
#import <AVFoundation/AVFoundation.h>

//#import "NTESTeamMeetingCollectionViewCell.h"
#import "MeetingTableViewCell.h"
#import "MeetingCollectionViewCell.h"

//#import "NTESSes/sionMsgConverter.h"
#import "UIActionSheet+NTESBlock.h"
#import "UIAlertView+NTESBlock.h"
#import "NTESMeetingMember.h"
#import "NTESTeamMeetingCallerInfo.h"
#import "NTESTeamMeetingCalleeInfo.h"

#import "NoticeManager.h"

#import "GCDTimerManager.h"

#import "JPUSHService.h"

#import "NetWorkingManager.h"

#import "SocketModel.h"

//语音
#import <QNRTCKit/QNRTCKit.h>
#import <PLPlayerKit/PLPlayerKit.h>
#import "QRDNetworkUtil.h"
#import "QRDMergeInfo.h"

#import "UIView+Alert.h"
#import "GCDAsyncSocketCommunicationManager.h"
#import "SocketRequest.h"

static NSString *cameraTag = @"camera";

@interface TeamMeetingViewController : NFbaseViewController

//背景图片
@property (weak, nonatomic) IBOutlet UIImageView *backgroundImageV;


@property (weak, nonatomic) IBOutlet UIView *topView;


@property (weak, nonatomic) IBOutlet UICollectionView *collectionView;

//中间条
@property (weak, nonatomic) IBOutlet UIImageView *middViewImageV;



@property (weak, nonatomic) IBOutlet UITableView *tableView;


@property (weak, nonatomic) IBOutlet UILabel *durationLabel;



@property (weak, nonatomic) IBOutlet UIButton *micDisableButton;


@property (weak, nonatomic) IBOutlet UIButton *speakerDisableButton;

@property (weak, nonatomic) IBOutlet UIButton *muteButton;

@property (weak, nonatomic) IBOutlet UIButton *hangupButton;

@property (nonatomic,copy) NSString *passward;

@property (nonatomic, strong) NSString *mergeUserId;//

@property (nonatomic, strong) NSString *token;//房间token


@property (nonatomic, strong) NSString *roomName;//房间name





//- (instancetype)initWithCallerInfo:(NTESTeamMeetingCallerInfo *)info;

- (instancetype)initWithCalleeInfo:(NTESTeamMeetingCalleeInfo *)info;

- (void)setCalleeInfo:(NTESTeamMeetingCalleeInfo *)info;


@property (nonatomic, assign) CGSize videoEncodeSize;
@property (nonatomic, assign) NSInteger bitrate;


@end
