//
//  MeetingTableViewCell.h
//  nationalFitness
//
//  Created by joe on 2019/1/23.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NFShowImageView.h"

@interface MeetingTableViewCell : UITableViewCell




@property (weak, nonatomic) IBOutlet UIImageView *backgroundimageV;

//勋章
@property (weak, nonatomic) IBOutlet NFShowImageView *xunZhangImageV;


//头像
@property (weak, nonatomic) IBOutlet NFShowImageView *headImageV;


//昵称
@property (weak, nonatomic) IBOutlet UILabel *nickNameLabel;

//标签
@property (weak, nonatomic) IBOutlet NFShowImageView *markImageV;



//星币数量
@property (weak, nonatomic) IBOutlet UILabel *earnlabel;

-(void)showView;
-(void)clearView;










@end
