//
//  MeetingCollectionViewCell.h
//  nationalFitness
//
//  Created by joe on 2019/1/23.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
//#import "NIMSDK.h"
#import "NoiceEntity.h"
#import "NIMKitInfo.h"
#import "NTESMeetingMember.h"
#import "NFShowImageView.h"

#define backAlpha 0.85
#define backlightAlpha 0.8

#define CellHeightGap 15 //当宽度小于414，高度比宽度多一个gap

@interface MeetingCollectionViewCell : UICollectionViewCell




@property (weak, nonatomic) IBOutlet UIImageView *backgroundimageV;

//头像
@property (weak, nonatomic) IBOutlet NFShowImageView *headImageV;

//昵称
@property (weak, nonatomic) IBOutlet UILabel *nickNamelabel;

//等级
@property (weak, nonatomic) IBOutlet NFShowImageView *levelImageV;



@property (weak, nonatomic) IBOutlet UIImageView *noiceImageV;

//音量
@property (weak, nonatomic) IBOutlet UIProgressView *progressView;

@property (nonatomic,copy) NSIndexPath *indexPath;

//时间
@property (weak, nonatomic) IBOutlet UILabel *timeLabel;

//星币数量
@property (weak, nonatomic) IBOutlet UILabel *earnLabel;


-(void)clearCell;
- (void)refreshWithUserInfo:(NTESMeetingMember *)user;
- (void)refreshWidthVolume:(UInt16)volume;
-(void)setMore;






@end
