//
//  MessageTableViewCell.m
//  nationalFitness
//
//  Created by 童杰 on 2017/2/27.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "MessageTableViewCell.h"

@implementation MessageTableViewCell{
    //2017第一季度DCL
    __weak IBOutlet UILabel *titleLabel;
    //时间：2017-06-28
    __weak IBOutlet UILabel *timeLabel;
    //图片 已查看 未查看
    __weak IBOutlet UIImageView *cornerImageV;
    
    
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    
    
}


-(void)setDCLListEntity:(dailyAdminDCLListEntity *)DCLListEntity{
    
    titleLabel.text = DCLListEntity.title;
    //
    timeLabel.text = [NSString stringWithFormat:@"时间：%@",DCLListEntity.createtime];
    //0未阅1已阅2已确认
    if ([DCLListEntity.status isEqualToString:@"0"]) {
        cornerImageV.image = [UIImage imageNamed:@"everyday2_2"];//未查看
    }else if ([DCLListEntity.status isEqualToString:@"1"]){
        cornerImageV.image = [UIImage imageNamed:@"everyday2_3"];//已查看
    }else if ([DCLListEntity.status isEqualToString:@"2"]){
        cornerImageV.image = [UIImage imageNamed:@"everyday2_1"];
    }
    
}


-(void)setMessageEntity:(MessageEntity *)messageEntity{
    titleLabel.text = messageEntity.text;
    timeLabel.text = messageEntity.datetime;
    //is
    if ([messageEntity.msgtype isEqualToString:@"3"] || YES) {
        cornerImageV.image = [UIImage imageNamed:@""];//未查看
        return;
    }
    if ([messageEntity.isread isEqualToString:@"2"]) {
        cornerImageV.image = [UIImage imageNamed:@"everyday2_2"];//未查看
    }else if ([messageEntity.isread isEqualToString:@"1"]){
        cornerImageV.image = [UIImage imageNamed:@"everyday2_3"];//已查看
    }
    //
    
}




- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
