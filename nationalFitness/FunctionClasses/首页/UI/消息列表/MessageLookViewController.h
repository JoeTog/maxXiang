//
//  MessageLookViewController.h
//  nationalFitness
//
//  Created by joe on 2018/7/16.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "NFbaseViewController.h"
#import "MessageTableViewCell.h"
#import "MessageSecTableViewCell.h"

//详情
#import "ServiceViewController.h"
#import "ShowTextViewController.h"

#import "OpinionRequestViewController.h"

#import "NewHomeManager.h"
#import "JPUSHService.h"

typedef void (^ReturnResultBlock)(BOOL ret);


@interface MessageLookViewController : NFbaseViewController

@property(nonatomic,copy)ReturnResultBlock returnResultBlock;




@end
