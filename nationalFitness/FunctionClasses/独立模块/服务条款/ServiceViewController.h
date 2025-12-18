//
//  ServiceViewController.h
//  nationalFitness
//
//  Created by 童杰 on 2016/12/19.
//  Copyright © 2016年 chenglong. All rights reserved.
//

#import "NFbaseViewController.h"
#import "UIColor+RYChat.h"
#import "NotifyJumpViewController.h"
#import "LWWeChatActionSheet.h"

#import "WKCookieSyncManager.h"

#import "LoginManager.h"
#import "JPUSHService.h"

#import <JavaScriptCore/JavaScriptCore.h>

#import "UIImage+GIF.h"

#import "NFHeadImageView.h"

 #import <sys/utsname.h>

#import  <AVFoundation/AVFoundation.h>

#import "tulongViewController.h"


#define IOSTong @"native_iOSTong"
//#define IOSTong @"/native_sss"


@interface ServiceViewController : NFbaseViewController


@property(nonatomic,retain)WKWebView *webView;

//这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】 显示条款逻辑为yes
@property(nonatomic ,assign)BOOL isShowBack;

//这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】 显示条款逻辑为yes
@property(nonatomic ,assign)BOOL IsVertify;


//是否为支付
@property(nonatomic ,assign)BOOL IsPay;

@property (nonatomic, strong) WKProcessPool *processPool;


//需要展示的url
@property(nonatomic,strong)NSString *requestUrl;

//显示的title
@property(nonatomic,strong)NSString *showTitle;


//id
@property(nonatomic,strong)NSString *msgId;

//type
@property(nonatomic,strong)NSString *msgType;



-(void)tulongrequest;


@end
