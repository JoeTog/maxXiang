//
//  SecNewHomeTableViewCell.m
//  nationalFitness
//
//  Created by joe on 2018/7/21.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "SecNewHomeTableViewCell.h"

@implementation SecNewHomeTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    [self.myMessageBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.myVistorBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.myLiveTimeBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.myEarnBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.mySenderBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.settingBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.waterMarkBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.realSongBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
