//
//  MineTableHeadView.h
//  nationalFitness
//
//  Created by Joe on 2017/8/26.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NFHeadImageView.h"


@interface MineTableHeadView : UIView

//头像
@property (weak, nonatomic) IBOutlet NFHeadImageView *headImageView;

//头像下面imagev 用于边框
@property (weak, nonatomic) IBOutlet UIImageView *backgroundImageV;

//icon
@property (weak, nonatomic) IBOutlet UIImageView *iconImageV;


//昵称
@property (weak, nonatomic) IBOutlet UILabel *nickNameLabel;
//昵称宽度约束
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *nickNameWidthConstaint;

//个性签名 没有
@property (weak, nonatomic) IBOutlet UILabel *signLabel;
//个性签名 宽度约束。没有
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *signWidthConstaint;



//点击手势
@property (weak, nonatomic) IBOutlet UITapGestureRecognizer *tapGestureClick;

//波浪view
@property (weak, nonatomic) IBOutlet UIView *waveView;

//月份
@property (weak, nonatomic) IBOutlet UIButton *monthBtn;


//今日收益
@property (weak, nonatomic) IBOutlet UILabel *todayReceiveLabel;

//今日时长
@property (weak, nonatomic) IBOutlet UILabel *todayTimeLabel;

//有效天数
@property (weak, nonatomic) IBOutlet UILabel *workdayLabel;








@end

