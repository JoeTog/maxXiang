

//
//  NewHomeTableViewCell.m
//  nationalFitness
//
//  Created by joe on 2018/7/17.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "NewHomeTableViewCell.h"
#import "UIView+FreeBorder.h"

@implementation NewHomeTableViewCell{
    
    __weak IBOutlet UIView *firstView;
    
    __weak IBOutlet UIView *secondView;
    
    __weak IBOutlet UIView *thirdView;
    
    __weak IBOutlet UIView *forthView;
    
    __weak IBOutlet UIView *fifthView;
    
    __weak IBOutlet UIView *sixthView;
    
    __weak IBOutlet UIView *seventhView;
    
    __weak IBOutlet UIView *eighthView;
    
    __weak IBOutlet UIView *ninthView;
    
    
    //竖线一
    __weak IBOutlet UILabel *lineFirstLabel;
    //竖线二
    __weak IBOutlet UILabel *lineSecLabel;
    
    //横线一
    __weak IBOutlet UILabel *hozFirstlabel;
    //横线二
    __weak IBOutlet UILabel *hozSeconfLabel;
    //
    __weak IBOutlet NSLayoutConstraint *firstConstaint;
    
    __weak IBOutlet NSLayoutConstraint *secondConstaint;
    
    __weak IBOutlet NSLayoutConstraint *thirdConstaint;
    
    __weak IBOutlet NSLayoutConstraint *forthConstaint;
    
    
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization cod
    
//    firstConstaint.constant = SCREEN_WIDTH/10;
//    secondConstaint.constant = SCREEN_WIDTH/10;
//    thirdConstaint.constant = SCREEN_WIDTH/10;
//    forthConstaint.constant = SCREEN_WIDTH/10;
    
    [self.myMessageBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.myVistorBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.myLiveTimeBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.myEarnBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.mySenderBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.myProcessBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.settingBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.waterMarkBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    [self.realSongBtn setEnlargeEdgeWithEdgeInsets:UIEdgeInsetsMake(50, 50, 50, 50)];
    
}

//我的消息
- (IBAction)myMessageClick:(id)sender {
    
    
    
}



//我的访客
- (IBAction)myVistorClick:(id)sender {
}


//我的时长
- (IBAction)myLiveTimeClick:(id)sender {
}



//我的收益
- (IBAction)myEarnClick:(id)sender {
}


//我的土豪
- (IBAction)mySenderClick:(id)sender {
}


//我的进度
- (IBAction)myProcessClick:(id)sender {
}



//设置
- (IBAction)settingClick:(id)sender {
}


//





- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}







@end
