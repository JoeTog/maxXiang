//
//  MeetingTableViewCell.m
//  nationalFitness
//
//  Created by joe on 2019/1/23.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "MeetingTableViewCell.h"
#import "MeetingCollectionViewCell.h"

@implementation MeetingTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    ViewRadius(self.headImageV, self.imageView.frame.size.width/2);
    
    
    
    self.backgroundimageV.alpha = backAlpha;
    
}



-(void)clearView{
    
    self.headImageV.hidden = YES;
    self.nickNameLabel.hidden = YES;
    self.markImageV.hidden = YES;
    self.earnlabel.hidden = YES;
    
}


-(void)showView{
    
    self.headImageV.hidden = NO;
    self.nickNameLabel.hidden = NO;
    self.markImageV.hidden = NO;
    self.earnlabel.hidden = NO;
    
}




- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
