//
//  MeetingCollectionViewCell.m
//  nationalFitness
//
//  Created by joe on 2019/1/23.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "MeetingCollectionViewCell.h"

@implementation MeetingCollectionViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    
    ViewRadius(self.headImageV, self.headImageV.frame.size.width/2);
    int a = arc4random()%2+1;
    if (a ==2) {
        self.noiceImageV.image = [UIImage imageNamed:@"说话开始"];
    }else{
        self.noiceImageV.image = [UIImage imageNamed:@"说话停止"];
        self.progressView.progress = 0;
    }
    
    
    
    
}

//22 15
-(void)setMore{
    if (self.indexPath.section == 0 && (self.indexPath.row == 0 || self.indexPath.row == 2)) {
        self.backgroundimageV.alpha = backAlpha;
    }else if (self.indexPath.section == 1 && self.indexPath.row == 1){
        self.backgroundimageV.alpha = backAlpha;
    }else{
        self.backgroundimageV.alpha = backlightAlpha;
    }
}

    
-(void)clearCell{
    
    //self.headImageV.hidden = YES;
    self.nickNamelabel.text = @"";
    self.levelImageV.hidden = YES;
    self.progressView.hidden = YES;
    self.noiceImageV.hidden = YES;
    self.headImageV.hidden = YES;
    self.timeLabel.text = @"";
    self.earnLabel.text = @"";
    
}

//根据用户信息 刷新cell
- (void)refreshWithUserInfo:(NTESMeetingMember *)user{
    if(!user){
        UIImage *placeHolder = [UIImage imageNamed:@"icon_meeting_default_avatar"];
        [self.headImageV ShowImageWithUrlStr:@"icon_meeting_default_avatar" placeHoldName:@"icon_meeting_default_avatar" completion:nil];
        return;
    }
    
    self.levelImageV.hidden = NO;
    self.progressView.hidden = YES;
    self.noiceImageV.hidden = YES;
    self.headImageV.hidden = NO;
    self.nickNamelabel.text = user.showName;
    self.timeLabel.text = user.timeString;
    self.earnLabel.text = user.earnString;
    [self.levelImageV ShowImageWithUrlStr:user.starIcon completion:^(BOOL success, UIImage *image) {
        NSLog(@"");
    }];
    [self.headImageV ShowImageWithUrlStr:user.avatarUrlString completion:^(BOOL success, UIImage *image) {
        NSLog(@"");
    }];
    
}

//刷新音量
- (void)refreshWidthVolume:(UInt16)volume
{
    self.progressView.hidden = NO;
    NSInteger volumeMax = 480;
    volume = MIN(volume, volumeMax);
    CGFloat vo = (CGFloat)volume / (CGFloat)volumeMax;
    self.progressView.progressTintColor = UIColorFromRGB(0x168cf6);
    self.progressView.trackTintColor = [UIColor clearColor];
    [self.progressView setProgress:vo animated:YES];
    if (vo > 0.1) {
        self.noiceImageV.image = [UIImage imageNamed:@"说话图片"];
    }else{
        self.noiceImageV.image = [UIImage imageNamed:@"没说话图片"];
        self.progressView.hidden = YES;
    }
}












@end
