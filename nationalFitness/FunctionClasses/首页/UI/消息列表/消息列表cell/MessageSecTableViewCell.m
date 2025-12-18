


//
//  MessageSecTableViewCell.m
//  nationalFitness
//
//  Created by joe on 2018/7/26.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "MessageSecTableViewCell.h"

@implementation MessageSecTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    
}

-(void)setMessageEntity:(MessageEntity *)messageEntity{
    self.textLabell.text = messageEntity.text;
    self.timeLabel.text = messageEntity.datetime;
    //is
    
    if ([messageEntity.msgtype isEqualToString:@"1"]) {
        self.imageV.image = [UIImage imageNamed:@"收入cell"];
    }else if ([messageEntity.msgtype isEqualToString:@"2"]){
        self.imageV.image = [UIImage imageNamed:@"排行"];
    }else if ([messageEntity.msgtype isEqualToString:@"3"]){
        self.imageV.image = [UIImage imageNamed:@"短视频"];
    }else if ([messageEntity.msgtype isEqualToString:@"4"]){
        self.imageV.image = [UIImage imageNamed:@"推送"];
    }else if ([messageEntity.msgtype isEqualToString:@"5"]){
        self.imageV.image = [UIImage imageNamed:@"时间"];
    }else if ([messageEntity.msgtype isEqualToString:@"6"]){
        self.imageV.image = [UIImage imageNamed:@"土豪榜"];
//        self.imageV.image = [UIImage imageNamed:@"进驻榜"];
    }
    if([messageEntity.isread isEqualToString:@"1"] ||[messageEntity.msgtype isEqualToString:@"3"] ){
        self.redImagev.hidden = YES;//已查看
    }else{
        self.redImagev.hidden = NO;//未查看
    }
    return;
      
    if ([messageEntity.isread isEqualToString:@"2"]) {
        self.redImagev.hidden = NO;//未查看
    }else if ([messageEntity.isread isEqualToString:@"1"]){
        self.redImagev.hidden = YES;//已查看
    }
    //
    
}




- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
