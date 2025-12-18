//
//  NewHomeTableViewCell.h
//  nationalFitness
//
//  Created by joe on 2018/7/17.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "UIButton+EnLarge.h"

@interface NewHomeTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIView *firstV;


@property (weak, nonatomic) IBOutlet UIView *secondV;

@property (weak, nonatomic) IBOutlet UIView *thirdV;

@property (weak, nonatomic) IBOutlet UIView *forthV;

@property (weak, nonatomic) IBOutlet UIView *fithV;

@property (weak, nonatomic) IBOutlet UIView *sixthV;

@property (weak, nonatomic) IBOutlet UIView *seventhV;

@property (weak, nonatomic) IBOutlet UIView *eightv;

//我的消息按钮
@property (weak, nonatomic) IBOutlet UIButton *myMessageBtn;



//我的访客按钮
@property (weak, nonatomic) IBOutlet UIButton *myVistorBtn;



//我的时长按钮
@property (weak, nonatomic) IBOutlet UIButton *myLiveTimeBtn;




//我的收益按钮
@property (weak, nonatomic) IBOutlet UIButton *myEarnBtn;


//我的土豪按钮
@property (weak, nonatomic) IBOutlet UIButton *mySenderBtn;



//我读进度按钮

@property (weak, nonatomic) IBOutlet UIButton *myProcessBtn;



//设置
@property (weak, nonatomic) IBOutlet UIButton *settingBtn;


//添加
@property (weak, nonatomic) IBOutlet UIButton *addBtn;
//真唱
@property (weak, nonatomic) IBOutlet UIButton *realSongBtn;



//视频去水印
@property (weak, nonatomic) IBOutlet UIButton *waterMarkBtn;



//消息
@property (weak, nonatomic) IBOutlet UILabel *messageLabel;

//访客
@property (weak, nonatomic) IBOutlet UILabel *vistorLabel;

//时长
@property (weak, nonatomic) IBOutlet UILabel *timeLabel;

//收益
@property (weak, nonatomic) IBOutlet UILabel *earnLabel;


//土豪
@property (weak, nonatomic) IBOutlet UILabel *senderLabel;

//进度
@property (weak, nonatomic) IBOutlet UILabel *processlabel;

//真唱
@property (weak, nonatomic) IBOutlet UILabel *realLabel;












@end
