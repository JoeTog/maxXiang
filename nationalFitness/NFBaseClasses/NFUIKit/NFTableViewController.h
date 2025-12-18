//
//  NFTableViewController.h
//  nationalFitness
//
//  Created by 童杰 on 2017/3/31.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NFbaseViewController.h"
#import "NFTableViewController.h"


@interface NFTableViewController : UITableViewController


-(void)createDispatchWithDelay:(CGFloat)time block:(void(^)(void))block;

@end
