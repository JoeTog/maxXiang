//
//  MessageSecTableViewCell.h
//  nationalFitness
//
//  Created by joe on 2018/7/26.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NewHomeManager.h"

@interface MessageSecTableViewCell : UITableViewCell

//imageV
@property (weak, nonatomic) IBOutlet UIImageView *imageV;

//红点
@property (weak, nonatomic) IBOutlet UIImageView *redImagev;


@property (weak, nonatomic) IBOutlet UILabel *textLabell;


@property (weak, nonatomic) IBOutlet UILabel *timeLabel;

@property (nonatomic, strong) MessageEntity *messageEntity;



@end
