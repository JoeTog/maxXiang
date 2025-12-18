//
//  ShowTextViewController.h
//  nationalFitness
//
//  Created by joe on 2018/7/30.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "NFbaseViewController.h"
#import "NewHomeManager.h"
#import "JPUSHService.h"



@interface ShowTextViewController : NFbaseViewController

@property (weak, nonatomic) IBOutlet UITextView *textV;


@property(nonatomic,strong)NSString *messageId;


@property(nonatomic,strong)NSString *showText;

@property(nonatomic,strong)NSString *showTitle;


@end
