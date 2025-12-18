//
//  tulongViewController.h
//  nationalFitness
//
//  Created by 童杰 on 2022/10/19.
//  Copyright © 2022 chenglong. All rights reserved.
//

#import "NFbaseViewController.h"

#import "WKCookieSyncManager.h"

#import <WebKit/WebKit.h>
#import <JavaScriptCore/JavaScriptCore.h>

 #import <sys/utsname.h>

#import  <AVFoundation/AVFoundation.h>

#import "MKPAlertView.h"


#import "LoginManager.h"

#import "HCDTimer.h"
#import "FMLinkLabel.h"


#import "Masonry.h"


NS_ASSUME_NONNULL_BEGIN

@interface tulongViewController : NFbaseViewController

@property(nonatomic,retain)WKWebView *webView;


@property (weak, nonatomic) IBOutlet FMLinkLabel *fffirstlabel;


@property (weak, nonatomic) IBOutlet FMLinkLabel *firstLabel;

@property (weak, nonatomic) IBOutlet FMLinkLabel *secondlabel;

@property (weak, nonatomic) IBOutlet FMLinkLabel *thirdlabel;



@property (weak, nonatomic) IBOutlet WKWebView *webViewSec;


//这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】 显示条款逻辑为yes
@property(nonatomic ,assign)BOOL isShowBack;

@property(nonatomic,strong)HCDTimer *timer;


@end

NS_ASSUME_NONNULL_END
