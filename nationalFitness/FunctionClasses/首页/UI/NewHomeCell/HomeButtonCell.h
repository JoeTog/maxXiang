//
//  HomeButtonCell.h
//  nationalFitness
//
//  Created by 程龙 on 15-3-26.
//  Copyright (c) 2015年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NewHomeEntity.h"
#import "ServiceViewController.h"

#define kHomeButtonCellHeight 145.0f

@interface HomeButtonCell : UITableViewCell

- (void)showViewWithInfo:(NSArray *)picManagerListArr;

@end
