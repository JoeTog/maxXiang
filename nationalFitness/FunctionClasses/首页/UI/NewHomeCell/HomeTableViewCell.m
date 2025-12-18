//
//  HomeTableViewCell.m
//  nationalFitness
//
//  Created by joe on 2018/7/10.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "HomeTableViewCell.h"

@implementation HomeTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    self.messageLabel.font = [UIFont boldSystemFontOfSize:11];
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
