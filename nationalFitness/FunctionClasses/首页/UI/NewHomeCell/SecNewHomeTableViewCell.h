//
//  SecNewHomeTableViewCell.h
//  nationalFitness
//
//  Created by joe on 2018/7/21.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "UIButton+EnLarge.h"

@interface SecNewHomeTableViewCell : UITableViewCell

//我的消息
@property (weak, nonatomic) IBOutlet UIButton *myMessageBtn;

//我的访客
@property (weak, nonatomic) IBOutlet UIButton *myVistorBtn;



//我的时长
@property (weak, nonatomic) IBOutlet UIButton *myLiveTimeBtn;

//我的收益
@property (weak, nonatomic) IBOutlet UIButton *myEarnBtn;


//我的土豪
@property (weak, nonatomic) IBOutlet UIButton *mySenderBtn;


//真唱
@property (weak, nonatomic) IBOutlet UIButton *realSongBtn;


//视频去水印
@property (weak, nonatomic) IBOutlet UIButton *waterMarkBtn;

//盗号查询
@property (weak, nonatomic) IBOutlet UIButton *searchBtn;


//设置按钮
@property (weak, nonatomic) IBOutlet UIButton *settingBtn;


//消息
@property (weak, nonatomic) IBOutlet UILabel *messageLabel;

//访客
@property (weak, nonatomic) IBOutlet UILabel *vistorLabel;

//我的时长
@property (weak, nonatomic) IBOutlet UILabel *timeLabel;

//收益
@property (weak, nonatomic) IBOutlet UILabel *earnLabel;

//土豪
@property (weak, nonatomic) IBOutlet UILabel *senderLabel;

//真唱
@property (weak, nonatomic) IBOutlet UILabel *reallabel;











@end
