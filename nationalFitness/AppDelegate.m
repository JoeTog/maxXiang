//
//  AppDelegate.m
//  nationalFitness
//
//  Created by 程long on 14-10-22.
//  Copyright (c) 2014年 chenglong. All rights reserved.
//

#import "AppDelegate.h"
//#import "NFLoginManger.h"
/**
 *  ShareSDK
 */
//#import <ShareSDK/ShareSDK.h>
//#import "WeiboSDK.h"
//#import "WXApi.h"
//#import <TencentOpenAPI/QQApiInterface.h>
//#import <TencentOpenAPI/TencentOAuth.h>

//#import <ShareSDK/ShareSDK.h>
//#import <ShareSDKConnector/ShareSDKConnector.h>
//
//#import <TencentOpenAPI/TencentOAuth.h>
//#import <TencentOpenAPI/QQApiInterface.h>

//微信SDK头文件
//#import "WXApi.h"

//新浪微博SDK头文件
//#import "WeiboSDK.h"

//appkey 1f4c03c37bf08
//appsecret d426c533ab667b82c43e0212bc8db002

/**
 *  FMDB
 */
#import "PublicDefine.h"
#import "NFDatabaseQueue.h"
/**
 *  高德地图
 */
//#import <MAMapKit/MAMapKit.h>
//#include <sys/xattr.h>

#define kUpdateAlertViewTag         101

#define kLatestVersion    @"latestVersion"

#import <MediaPlayer/MediaPlayer.h>
#import "UIImageView+WebCache.h"
#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>

#include <sys/xattr.h>

//#import "BaiduMobStat.h"
#import "SVProgressHUD.h"

//#import "EMClient.h"

#import "AppDelegate+Parse.h"
//#import "UPPaymentControl.h"
#import "sys/utsname.h"

//极光推送
#import "JPUSHService.h"

//版本更新
#import "CCAppManager.h"

//云信
//#import "NIMSDK.h"
#import <QNRTCKit/QNRTCKit.h>

//真后台
#import "MMPDeepSleepPreventer.h"


#define IosAppVersion [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"]

//JPUSHRegisterDelegate
@interface AppDelegate ()<AVAudioPlayerDelegate>
//让代码再后台运行
@property (assign, nonatomic) UIBackgroundTaskIdentifier backgroundUpdateTask;



@end

@implementation AppDelegate{
    
    UIView *lunchView;
    
}

-(void)removeLun
{
    [lunchView removeFromSuperview];
}

#pragma mark - 注册远程通知 最下面
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
    NSSetUncaughtExceptionHandler(&uncaughtExceptionHandler);//奔溃断点
    
    //在这里检查一下appstore版本
    [[CCAppManager sharedInstance]configureApp];
    
    //将app状态设置为yes 允许sendping
    [NFUserEntity shareInstance].appStatus = YES;
    self.window.backgroundColor = [UIColor whiteColor];
    
    NSDictionary *info = [launchOptions objectForKey:@"UIApplicationLaunchOptionsRemoteNotificationKey"];
    if (launchOptions) {
        [self NSLOGGG];
        NSLog(@"launchOptions = %@  ",launchOptions);
        NSLog(@"info = %@  ",info);
        [self NSLOGGG];
        [NFUserEntity shareInstance].jumpId = [[info objectForKey:@"msgid"] description];
        NSLog(@"jumpId = %@",[NFUserEntity shareInstance].jumpId);
        if ([[[info objectForKey:@"msgtype"] description] isEqualToString:@"1"]){
            //昨日收入
            [NFUserEntity shareInstance].jumpType = JumpTypeYestoday;
        }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"2"]){
            //全网排行
            [NFUserEntity shareInstance].jumpType = JumpTypeAllWebRank;
        }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"3"]){
            ////短视频数量
            return YES;
            //[NFUserEntity shareInstance].jumpType = JumpTypeShortVideoCount;
        }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"4"]){
            // //公会日常推送
            NSLog(@"NSDictionary *apsInfo = [info objectForKey:");
            NSDictionary *apsInfo = [info objectForKey:@"aps"];
            [NFUserEntity shareInstance].dailyPushText = [[apsInfo objectForKey:@"alert"] description];
            [NFUserEntity shareInstance].jumpType = JumpTypeDailyPush;
            //
        }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"5"]){
            //开播时间提醒
            
            [NFUserEntity shareInstance].jumpType = JumpTypeLiveTime;
        }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"6"]){
            //土豪推送
            [NFUserEntity shareInstance].jumpType = JumpTypeSenderPush;
        }
    }
    
    
    NSString* phoneModel = [self iphoneType];
    
    if ([phoneModel containsString:@"6s"] || [phoneModel containsString:@"7"] || [phoneModel containsString:@"8"] || HitoSafeAreaHeight > 0) {
        //快捷菜单
        UIApplicationShortcutIcon *icon1=[UIApplicationShortcutIcon iconWithTemplateImageName:@"扫一扫图标"];
        UIApplicationShortcutItem *item1=[[UIApplicationShortcutItem alloc]initWithType:@"1"
                                                                         localizedTitle:@"扫一扫"
                                                                      localizedSubtitle:nil
                                                                                   icon:icon1
                                                                               userInfo:nil];
         [[UIApplication sharedApplication] setShortcutItems:@[item1]];
    }

    
    
    NSString *thisAppVerson = [[[NSBundle mainBundle] infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    //保存系统的版本号
    if (![KeepAppBox checkValueForkey:@"appVerson"])
    {
        [KeepAppBox keepVale:thisAppVerson forKey:@"appVerson"];
        DLog(@"%@",[KeepAppBox checkValueForkey:@"appVerson"]);
    }
    
    //默认经纬度
    [NFUserEntity shareInstance].userLongitude = 112.4305814012;
    [NFUserEntity shareInstance].userLatitude = 34.6240092102;
    
    //检查版本升级
    
    /**
     *  数据库
     */
    NSString *databasePath = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0]
                              stringByAppendingPathComponent: kFMDBFilename];
    
    if (![thisAppVerson isEqualToString:[KeepAppBox checkValueForkey:@"appVerson"]])
    {
        [[NSFileManager defaultManager] removeItemAtPath:databasePath error:nil];
        [KeepAppBox keepVale:thisAppVerson forKey:@"appVerson"];
        DLog(@"%@",[KeepAppBox checkValueForkey:@"appVerson"]);
    }
    
    if ([[NSFileManager defaultManager] fileExistsAtPath:databasePath])
    {
        NSLog(@"数据库已经存在");
    }
    else
    {
        NFDatabaseQueue *creatFMDB = [[NFDatabaseQueue alloc]init];
        [creatFMDB createAllTables];
    }
    
    application.applicationIconBadgeNumber = 0;
    
    /*
     *  注册推送通知功能
     */
    if (UIDeviceCurrentDevice >= 8.0)
    {
        [[UIApplication sharedApplication] registerUserNotificationSettings:[UIUserNotificationSettings
                                                                             settingsForTypes:(UIUserNotificationTypeSound |
                                                                                               UIUserNotificationTypeAlert |
                                                                                               UIUserNotificationTypeBadge)
                                                                             categories:nil]];
        
        
        [[UIApplication sharedApplication] registerForRemoteNotifications];
    }
    else
    {
        //这里还是原来的代码
        [application registerForRemoteNotificationTypes:(UIRemoteNotificationTypeAlert |
                                                         UIRemoteNotificationTypeBadge |
                                                         UIRemoteNotificationTypeSound)];
    }
#pragma mark - 极光推送
    [JPUSHService setupWithOption:launchOptions appKey:JPushAPPKey
                          channel:@"App Store"
                 apsForProduction:YES
            advertisingIdentifier:@""];
    
    
    
    [QNRTCEngine enableFileLogging];
    
    //配置额外配置信息 （需要在注册 appkey 前完成
    //self.sdkConfigDelegate = [[NTESSDKConfigDelegate alloc] init];
//    [[NIMSDKConfig sharedConfig] setDelegate:nil];
//    [[NIMSDKConfig sharedConfig] setShouldSyncUnreadCount:YES];
//    [[NIMSDKConfig sharedConfig] setMaxAutoLoginRetryTimes:10];
//    [[NIMSDKConfig sharedConfig] setMaximumLogDays:7];
//    [[NIMSDKConfig sharedConfig] setShouldCountTeamNotification:YES];
//    [[NIMSDKConfig sharedConfig] setAnimatedImageThumbnailEnabled:YES];
//    [[NIMSDKConfig sharedConfig] setFetchAttachmentAutomaticallyAfterReceiving:YES];
//    [[NIMSDKConfig sharedConfig] setFetchAttachmentAutomaticallyAfterReceivingInChatroom:YES];
    
    //多端登录时，告知其他端，这个端的登录类型，目前对于android的TV端，手表端使用。
    //[[NIMSDKConfig sharedConfig] setCustomTag:[NSString stringWithFormat:@"%ld",(long)NIMLoginClientTypeiOS]];
    //注册云信
    //推荐在程序启动的时候初始化 NIMSDK
//    NSString *appKey        = @"2c09b2036ecd6be21abe8c788cdb8fa5";
//    NIMSDKOption *option    = [NIMSDKOption optionWithAppKey:appKey];
//    option.apnsCername      = nil;
//    option.pkCername        = nil;
//    [[NIMSDK sharedSDK] registerWithOption:option];
    
    //JIGUANGService
    //registrationID
    
    /*
     *   苹果健康中心
     */
//    if (UIDeviceCurrentDevice >= 8.0) {
//        if ([HKHealthStore isHealthDataAvailable]) {
//            self.healthStore = [[HKHealthStore alloc] init];
//            NSSet *writeDataTypes = [self dataTypesToWrite];
//            NSSet *readDataTypes = [self dataTypesToRead];
//            
//            [self.healthStore requestAuthorizationToShareTypes:writeDataTypes readTypes:readDataTypes completion:^(BOOL success, NSError *error) {
//                
//                if (!success) {
//                    NSLog(@"You didn't allow HealthKit to access these read/write data types. In your app, try to handle this error gracefully when a user decides not to provide access. The error was: %@. If you're using a simulator, try it on a device.", error);
//                    return;
//                }
//                egate
    
//                // Handle success in your app here.
//                [self setupHealthStoreForTabBarControllers];
//            }];
////            [NFHealthKitManager shareManager];
//        }
//    }
    
    /**
     *  添加百度统计
     */
//    BaiduMobStat* statTracker = [BaiduMobStat defaultStat];
//    statTracker.enableExceptionLog = YES; // 是否允许截获并发送崩溃信息，请设置YES或者NO
//    statTracker.channelId = @"云动洛阳";//设置您的app的发布渠道
//    statTracker.logStrategy = BaiduMobStatLogStrategyAppLaunch;//根据开发者设定的发送策略,发送日志
//    statTracker.logSendWifiOnly = NO; //是否仅在WIfi情况下发送日志数据
//    statTracker.sessionResumeInterval = 10;//设置应用进入后台再回到前台为同一次session的间隔时间[0~600s],超过600s则设为600s，默认为30s
//    statTracker.shortAppVersion  = IosAppVersion; //参数为NSString * 类型,自定义app版本信息，如果不设置，默认从CFBundleVersion里取
//    statTracker.enableDebugOn = NO; //调试的时候打开，会有log打印，发布时候关闭
//    [statTracker startWithAppId:@"da7d16f4d1"];//设置您在mtj网站上添加的app的appkey,此处AppId即为应用的appKey
//    
//    /**
//     *  社会化分享组件初始化
//     */
//    
//
    //
//    [ShareSDK registerApp:@"2326177eba680" activePlatforms:@[
////                            @(SSDKPlatformTypeSinaWeibo),
////                            @(SSDKPlatformTypeMail),
////                            @(SSDKPlatformTypeSMS),
////                            @(SSDKPlatformTypeCopy),
////                            @(SSDKPlatformTypeQQ),
//                            @(SSDKPlatformTypeWechat)
//                            ]
//                 onImport:^(SSDKPlatformType platformType)
//     {
//         switch (platformType)
//         {
//             case SSDKPlatformTypeWechat:
//                 [ShareSDKConnector connectWeChat:[WXApi class]];
//                 break;
////             case SSDKPlatformTypeQQ:
////                 [ShareSDKConnector connectQQ:[QQApiInterface class] tencentOAuthClass:[TencentOAuth class]];
////                 break;
////             case SSDKPlatformTypeSinaWeibo:
////                 [ShareSDKConnector connectWeibo:[WeiboSDK class]];
////                 break;
//             default:
//                 break;
//         }
//     }
//          onConfiguration:^(SSDKPlatformType platformType, NSMutableDictionary *appInfo)
//     {
//         
//         switch (platformType)
//         {
//             case SSDKPlatformTypeSinaWeibo:
//                 //设置新浪微博应用信息,其中authType设置为使用ÔSSO＋Web形式授权
//                 [appInfo SSDKSetupSinaWeiboByAppKey:@"568898243"
//                                           appSecret:@"38a4f8204cc784f81f9f0daaf31e02e3"
//                                         redirectUri:@"http://www.sharesdk.cn"
//                                            authType:SSDKAuthTypeBoth];
//                 break;
//             case SSDKPlatformTypeWechat:
//                 //微信的分享
//                 //c5bdb58d0e1405cb7df7362e5806ff22
//                 //wxc85028718b16d1a3
//                 [appInfo SSDKSetupWeChatByAppId:@"wxc85028718b16d1a3"
//                                       appSecret:@"c5bdb58d0e1405cb7df7362e5806ff22"];
//                 break;
//             case SSDKPlatformTypeQQ:
//                 //qq分享
//                 [appInfo SSDKSetupQQByAppId:@"100371282"
//                                      appKey:@"aed9b0303e3ed1e27bae87c33761161d"
//                                    authType:SSDKAuthTypeBoth];
//                 break;
////             case SSDKPlatformTypeRenren:
////                 [appInfo        SSDKSetupRenRenByAppId:@"226427"
////                                                 appKey:@"fc5b8aed373c4c27a05b712acba0f8c3"
////                                              secretKey:@"f29df781abdd4f49beca5a2194676ca4"
////                                               authType:SSDKAuthTypeBoth];
////                 break;
////             case SSDKPlatformTypeGooglePlus:
////                 [appInfo SSDKSetupGooglePlusByClientID:@"232554794995.apps.googleusercontent.com"
////                                           clientSecret:@"PEdFgtrMw97aCvf0joQj7EMk"
////                                            redirectUri:@"http://localhost"];
////                 break;
//             default:
//                 break;
//         }
//     }];
    
    //注册高德地图
    //个人账号 com.developer.qmjs
//    [MAMapServices sharedServices].apiKey = @"27d54f7d031abe66d7bbf397f1615676";
//    appstore 提交的 com.smartsport.luoyang
//    [MAMapServices sharedServices].apiKey = @"0a31075a1e0273b7c697d22160edc348";
    // 常州299 com.changzhou.OlympicStadium
//    [MAMapServices sharedServices].apiKey = @"0977a36c819acec738b4b9faeb0e11d6";
    
    //关闭icloud
    [self closeUpIcloud];
    
    
    
    // 环信中有用到Parse，您的项目中需要添加 暂无用
    //[self parseApplication:application didFinishLaunchingWithOptions:launchOptions];
    
    //设置hud的样式
    [SVProgressHUD setDefaultMaskType:SVProgressHUDMaskTypeNone];
    [SVProgressHUD setDefaultStyle:SVProgressHUDStyleDark];
    [SVProgressHUD setDefaultAnimationType:SVProgressHUDAnimationTypeNative];
    [SVProgressHUD setFont:[UIFont boldSystemFontOfSize:14.0f]];
    //设置svphud最小显示时间为1.5 默认是5
    [SVProgressHUD setMinimumDismissTimeInterval:1.5];
    [SVProgressHUD setBackgroundColor:UIColorFromRGB(0xe4e6ea)];
    [SVProgressHUD setCornerRadius:10];
    [SVProgressHUD setRingNoTextRadius:10];
    [SVProgressHUD setRingRadius:10];
    [SVProgressHUD setMinimumSize:CGSizeMake(kPLUS_SCALE_X(70), kPLUS_SCALE_X(70))];
    
    //    [SVProgressHUD setDefaultStyle:SVProgressHUDStyleCustom];
    //    [SVProgressHUD setBackgroundColor:SsecondGray];
    //    [SVProgressHUD setForegroundColor:[UIColor blueColor]];
    //    [SVProgressHUD setBackgroundLayerColor:[UIColor yellowColor]];
    
//    [SVProgressHUD setSuccessImage:[UIImage imageNamed:@"success"]];
//    [SVProgressHUD setInfoImage:[UIImage imageNamed:@"success"]];
//    [SVProgressHUD setErrorImage:[UIImage imageNamed:@"success"]];
    
    
    //删除功能 默认为删除
    [NFUserEntity shareInstance].isGuanjiClear = YES;
    return YES;
}


-(void)application:(UIApplication *)application performActionForShortcutItem:(UIApplicationShortcutItem *)shortcutItem completionHandler:(void (^)(BOOL))completionHandler{
    if ([shortcutItem.type isEqualToString:@"1"]) {
        //二维码跳转
        if ([NFUserEntity shareInstance].PushQRCode) {
            if ([[NFUserEntity shareInstance].PushQRCode isEqualToString:@"0"]) {
                //当程序在后台的情况
                UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NFQRCodeStoryboard" bundle:nil];
                QRCodeScanViewController * qrcodeScanVC = [sb instantiateViewControllerWithIdentifier:@"QRCodeScanViewController"];
                UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
                UIViewController *currentVC = [self getCurrentVCFrom:rootViewController];
                [currentVC.navigationController pushViewController:qrcodeScanVC animated:YES];
            }
        }else{
            //点击了3d touch 并为第一次运行 到首页跳转到扫描二维码
            [NFUserEntity shareInstance].PushQRCode = @"1";
            
        }
    }
}

- (BOOL)checkIsExistPropertyWithInstance:(id)instance verifyPropertyName:(NSString *)verifyPropertyName
{
    unsigned int outCount, i;
    
    // 获取对象里的属性列表
    objc_property_t * properties = class_copyPropertyList([instance
                                                           class], &outCount);
    
    for (i = 0; i < outCount; i++) {
        objc_property_t property =properties[i];
        //  属性名转成字符串
        NSString *propertyName = [[NSString alloc] initWithCString:property_getName(property) encoding:NSUTF8StringEncoding];
        // 判断该属性是否存在
        if ([propertyName isEqualToString:verifyPropertyName]) {
            free(properties);
            return YES;
        }
    }
    free(properties);
    
    return NO;
}


- (UIViewController *)getCurrentVCFrom:(UIViewController *)rootVC
{
    UIViewController *currentVC;
    
    if ([rootVC presentedViewController]) {
        // 视图是被presented出来的
        rootVC = [rootVC presentedViewController];
    }
    if ([rootVC isKindOfClass:[UITabBarController class]]) {
        // 根视图为UITabBarController
        currentVC = [self getCurrentVCFrom:[(UITabBarController *)rootVC selectedViewController]];
    } else if ([rootVC isKindOfClass:[UINavigationController class]]){
        // 根视图为UINavigationController
        currentVC = [self getCurrentVCFrom:[(UINavigationController *)rootVC visibleViewController]];
    } else {
        // 根视图为非导航类
        currentVC = rootVC;
    }
    return currentVC;
}

#pragma mark - 判断屏幕旋转
- (NSUInteger)application:(UIApplication *)application supportedInterfaceOrientationsForWindow:(UIWindow *)window
{
    // Get topmost/visible view controller
    UIViewController *currentViewController = [self topViewController];
    
    NSString *className = currentViewController ? NSStringFromClass([currentViewController class]) : nil;
    
    if ([className isEqualToString:@"AVFullScreenViewController"] || [className isEqualToString:@"MPMoviePlayerViewController"])
    {
        return UIInterfaceOrientationMaskAll;
//        return UIInterfaceOrientationMaskLandscapeRight;
    }
    
    // Only allow portrait (standard behaviour)
    return UIInterfaceOrientationMaskPortrait;
//    return UIInterfaceOrientationMaskLandscapeRight;
}

- (UIViewController*)topViewController
{
    return [KeepAppBox topViewController];
}

#pragma mark - push 设置 收到deviceToken回调 当在上面注册推送并成功后 会调用这里
- (void)application:(UIApplication *)app didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken
{
    //生成的deviceToken
    NSString* devToken = [NSString stringWithFormat:@"%@",deviceToken];
    NSString *devToken1 = [devToken stringByReplacingOccurrencesOfString:@" " withString:@""];
    NSString *token = [devToken1 substringWithRange:NSMakeRange(1,64)];
    [KeepAppBox keepVale:token forKey:kDeviceTokenKey];
    
    //环信token
//    [[EMClient sharedClient] bindDeviceToken:deviceToken];
    
#pragma mark - 极光推送
    /// Required - 注册 DeviceToken
    [JPUSHService registerDeviceToken:deviceToken];
    //tagsAliasCallback:tags:alias:
    [[NSNotificationCenter defaultCenter] addObserver:self  selector:@selector(networkDidLogin:) name:kJPFNetworkDidLoginNotification object:nil];
    
    
}

/**
 *  登录成功，设置别名，移除监听
 *
 *  @param notification notification description
 */
- (void)networkDidLogin:(NSNotification *)notification {
    NSLog(@"已登录");
//    [JPUSHService setTags:[NSSet set] alias:@"20" callbackSelector:@selector(tagsAliasCallback:tags:alias:) target:self];
    NSString *registrationID = [JPUSHService registrationID];
    if (![registrationID isEqualToString:[NFUserEntity shareInstance].JPushId]) {
        NSLog(@"");
    }
    
}

-(void)tagsAliasCallback:(int)codes tags:(NSSet *)iTags alias:(NSString *)iAlias{
    
    NSLog(@"\n-----JPUSHLogin-----\n%@",[JPUSHService registrationID]);
    //程序激活后 貌似不走这里
    SocketModel *socket = [SocketModel share];
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    if (password.length > 0 && ![NFUserEntity shareInstance].userIsConncected) {
        [socket loginWithDefaultTypeStrong];
    }
    NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
    //当非登录状态下才进行重连
    if (weixinId.length > 0 && ![NFUserEntity shareInstance].userIsConncected) {
        [socket weixinLoginRequest];
    }
    
}


- (void)application:(UIApplication *)app didFailToRegisterForRemoteNotificationsWithError:(NSError *)err
{
    NSLog(@"apns -> 注册推送功能时发生错误， 错误信息:\n %@", err);
}


#pragma mark - 程序在后台时 点击推送消息 进入这里
- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo
{
//    UIApplicationStateActive,
//    UIApplicationStateInactive,
//    UIApplicationStateBackground
    if (application.applicationState == 0) {//如果在前台直接return
        return;
    }
    
    [JPUSHService setBadge:0];
//    completionHandler(UIBackgroundFetchResultNewData);
//    NSDictionary *info = [userInfo objectForKey:@"extras"];
    //点击推送处理
    [self receiveServerAPSDict:userInfo];
    
}

//-(void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completionHandler{
//    
//    NSLog(@"");
//    
//}

#pragma mark - Convenience

// Set the healthStore property on each view controller that will be presented to the user. The root view controller is a tab
// bar controller. Each tab of the root view controller is a navigation controller which contains its root view controller—
// these are the subclasses of the view controller that present HealthKit information to the user.
- (void)setupHealthStoreForTabBarControllers
{
//    NSDictionary *dic = [NSDictionary dictionaryWithObjectsAndKeys:self.healthStore,@"healthStore", nil];
//    [[NSNotificationCenter defaultCenter]postNotificationName:@"healthStore" object:self userInfo:dic];
//    
//    UIApplication *app = [UIApplication sharedApplication];
}

- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
    application.applicationIconBadgeNumber = 0;
    NSLog(@"程序暂停");
    
    
}

// App进入后台
- (void)applicationDidEnterBackground:(UIApplication *)application {
//    [[EMClient sharedClient] applicationDidEnterBackground:application];
    //记录时间戳
    NSString *currentTimeString = [NFMyManage getCurrentTimeStamp];
    [KeepAppBox keepVale:currentTimeString forKey:@"enterBackTime"];
    
    
    //记录状态 进入后台 当进入前台的时候 防止sendping崩溃
    //将app状态设置为yes 刚进来的时候不允许sendping
    [NFUserEntity shareInstance].appStatus = NO;
    [JPUSHService setBadge:0];
    
    
    //保持后台一直链接
    [self beingBackgroundUpdateTask];
    
    
}

// App将要从后台返回
- (void)applicationWillEnterForeground:(UIApplication *)application {
    // 直接打开app时，图标上的数字清零
    application.applicationIconBadgeNumber = 0;
    [JPUSHService setBadge:0];
//    [[EMClient sharedClient] applicationWillEnterForeground:application];
    UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
    UIViewController *currentVC = [NFMyManage getCurrentVCFrom:rootViewController];
    
    
    NSDate *currentDate = [NSDate date];//获取当前时间，日期
    NSString *enterBackTime = [KeepAppBox checkValueForkey:@"enterBackTime"];
    NSDate *confromTimesp = [NSDate dateWithTimeIntervalSince1970:[enterBackTime integerValue]];
    NSTimeInterval time = [currentDate timeIntervalSinceDate:confromTimesp];
    NSInteger timme = time;
    //当进入后台的时间超过10分钟，进行重新连接socket
    if (timme >= 550) {
        NSLog(@"重新连接socket");
        
        
    }else{
        //检查是否断连
        
    }
    //将app状态设置为yes 允许sendping
     [NFUserEntity shareInstance].appStatus = YES;
    //将后台运行 一直关闭
    [self endBackgroundUpdateTask];
    
}

- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    //比较时间戳时间戳
    NSString *enterBackTime = [KeepAppBox checkValueForkey:@"enterBackTime"];
    if (enterBackTime.length == 0) {
        //第一次安装会有这样情况 因为没有退出过
        NSLog(@"没有获取到程序退出时间戳");
    }else{
        BOOL IsShanChuRet = [NFbaseViewController compaTodayDateReturnDeleteWithDate:[enterBackTime integerValue]];
        if (!IsShanChuRet) {
            //进行删除
            
        }
    }
    
    [[NSNotificationCenter defaultCenter] postNotificationName:@"refreshPay" object:nil];

    
    NSLog(@"程序再次激活");
}

- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    //记录时间戳
    NSString *currentTimeString = [NFMyManage getCurrentTimeStamp];
    [KeepAppBox keepVale:currentTimeString forKey:@"enterBackTime"];
//    [JPUSHServic
//    [JPUSHService setTags:[NSSet set] alias:@"" callbackSelector:nil target:self];
    NSLog(@"程序意外终止");
}

#pragma mark - 第三方回调
- (BOOL)application:(UIApplication *)application  handleOpenURL:(NSURL *)url
{
//    return [ShareSDK handleOpenURL:url
//                        wxDelegate:self];
    
    //return [WXApi handleOpenURL:url delegate:[wxapiman]];
    
    return YES;
}

- (BOOL)application:(UIApplication *)application
            openURL:(NSURL *)url
  sourceApplication:(NSString *)sourceApplication
         annotation:(id)annotation
{
    //scheme -- 智能门户返回值
    if ([[url scheme] isEqualToString:kAppScheme])
    {
        // 支付宝支付
        if ([[url host] isEqualToString:@"safepay"]) {
            NSString *query = [[url query] stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
            NSDictionary *dict = @{@"query": query};
            [[NSNotificationCenter defaultCenter] postNotificationName:@"AliPayNotification" object:nil userInfo:dict];
            return YES;
        }
        else if([[url host] isEqualToString:@"uppayresult"])
        {
//            [[UPPaymentControl defaultControl] handlePaymentResult:url completeBlock:^(NSString *code, NSDictionary *data) {
            
//                NSDictionary *dict = @{@"query": code};
//                [[NSNotificationCenter defaultCenter] postNotificationName:@"uppayresultNotification" object:nil userInfo:dict];
//            }];
        }
        //参数
        NSString *tHost = [[url host] stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        [[NSNotificationCenter defaultCenter] postNotificationName:@"LOGIN_FROM_MYNJ" object:tHost];
        return YES;
    }
    //scheme -- 第三方返回值
//    return [ShareSDK handleOpenURL:url
//                 sourceApplication:sourceApplication
//                        annotation:annotation
//                        wxDelegate:self];
    return YES;
}

#pragma mark - 微信支付回调
//-(void) onResp:(BaseResp*)resp
//{
//    if([resp isKindOfClass:[PayResp class]]){
//        NSDictionary *result = [[NSDictionary alloc] initWithObjectsAndKeys:resp,@"resp", nil];
//        [[NSNotificationCenter defaultCenter] postNotificationName:@"wxChatonResp" object:nil userInfo:result];
//    }
//}


#pragma mark - wtx
- (UIViewController *)topController{
    UIViewController *topController = [[[[UIApplication sharedApplication]delegate] window] rootViewController];
    while (topController.presentedViewController) {
        topController = topController.presentedViewController;
    }
    return topController;
}

#pragma mark - 关闭iCloud的方法
- (void)addSkipBackupAttributeToPath:(NSString*)path
{
    u_int8_t b = 1;
    setxattr([path fileSystemRepresentation], "com.apple.MobileBackup", &b, 1, 0, 0);
}

- (void)closeUpIcloud
{
    //为Document文件设置不iCloud存储属性，防止AppStore审核无法通过2.23条款
    NSString *notBackUpPathDoc = nil;
    notBackUpPathDoc = [NSString stringWithFormat:@"%@/Documents/",NSHomeDirectory()];
    [self addSkipBackupAttributeToPath:notBackUpPathDoc];
    
    NSString *notBackUpPathCach = nil;
    notBackUpPathCach = [NSString stringWithFormat:@"%@/Library/Caches/",NSHomeDirectory()];
    [self addSkipBackupAttributeToPath:notBackUpPathCach];
}



#pragma mark - Core Data stack

@synthesize managedObjectContext = _managedObjectContext;
@synthesize managedObjectModel = _managedObjectModel;
@synthesize persistentStoreCoordinator = _persistentStoreCoordinator;

- (NSURL *)applicationDocumentsDirectory {
    // The directory the application uses to store the Core Data store file. This code uses a directory named "com.boweifeng.BWF_coreData" in the application's documents directory.
    return [[[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] lastObject];
}

- (NSManagedObjectModel *)managedObjectModel {
    // The managed object model for the application. It is a fatal error for the application not to be able to find and load its model.
    if (_managedObjectModel != nil) {
        return _managedObjectModel;
    }
    NSURL *modelURL = [[NSBundle mainBundle] URLForResource:@"nationalFitness" withExtension:@"momd"];
    _managedObjectModel = [[NSManagedObjectModel alloc] initWithContentsOfURL:modelURL];
    return _managedObjectModel;
}

- (NSPersistentStoreCoordinator *)persistentStoreCoordinator {
    // The persistent store coordinator for the application. This implementation creates and returns a coordinator, having added the store for the application to it.
    if (_persistentStoreCoordinator != nil) {
        return _persistentStoreCoordinator;
    }
    
    // Create the coordinator and store
    
    _persistentStoreCoordinator = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:[self managedObjectModel]];
    NSURL *storeURL = [[self applicationDocumentsDirectory] URLByAppendingPathComponent:@"nationalFitness.sqlite"];
    NSError *error = nil;
    NSString *failureReason = @"There was an error creating or loading the application's saved data.";
    if (![_persistentStoreCoordinator addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:storeURL options:nil error:&error]) {
        // Report any error we got.
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        dict[NSLocalizedDescriptionKey] = @"Failed to initialize the application's saved data";
        dict[NSLocalizedFailureReasonErrorKey] = failureReason;
        dict[NSUnderlyingErrorKey] = error;
        error = [NSError errorWithDomain:@"YOUR_ERROR_DOMAIN" code:9999 userInfo:dict];
        // Replace this with code to handle the error appropriately.
        // abort() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
        NSLog(@"Unresolved error %@, %@", error, [error userInfo]);
        abort();
    }
    
    return _persistentStoreCoordinator;
    
}


- (NSManagedObjectContext *)managedObjectContext {
    // Returns the managed object context for the application (which is already bound to the persistent store coordinator for the application.)
    if (_managedObjectContext != nil) {
        return _managedObjectContext;
    }
    
    NSPersistentStoreCoordinator *coordinator = [self persistentStoreCoordinator];
    if (!coordinator) {
        return nil;
    }
    
    _managedObjectContext = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    [_managedObjectContext setPersistentStoreCoordinator:coordinator];
    return _managedObjectContext;
    
}

#pragma mark - Core Data Saving support
- (void)saveContext {
    NSManagedObjectContext *managedObjectContext = self.managedObjectContext;
    if (managedObjectContext != nil) {
        NSError *error = nil;
        if ([managedObjectContext hasChanges] && ![managedObjectContext save:&error]) {
            // Replace this implementation with code to handle the error appropriately.
            // abort() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
            NSLog(@"Unresolved error %@, %@", error, [error userInfo]);
            abort();
        }
    }
}

- (NSString *)iphoneType {
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *deviceString = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    
    if ([deviceString isEqualToString:@"iPhone3,1"])    return @"iPhone 4";
    if ([deviceString isEqualToString:@"iPhone3,2"])    return @"iPhone 4";
    if ([deviceString isEqualToString:@"iPhone3,3"])    return @"iPhone 4";
    if ([deviceString isEqualToString:@"iPhone4,1"])    return @"iPhone 4S";
    if ([deviceString isEqualToString:@"iPhone5,1"])    return @"iPhone 5";
    if ([deviceString isEqualToString:@"iPhone5,2"])    return @"iPhone 5 (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone5,3"])    return @"iPhone 5c (GSM)";
    if ([deviceString isEqualToString:@"iPhone5,4"])    return @"iPhone 5c (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone6,1"])    return @"iPhone 5s (GSM)";
    if ([deviceString isEqualToString:@"iPhone6,2"])    return @"iPhone 5s (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPhone7,1"])    return @"iPhone 6 Plus";
    if ([deviceString isEqualToString:@"iPhone7,2"])    return @"iPhone 6";
    if ([deviceString isEqualToString:@"iPhone8,1"])    return @"iPhone 6s";
    if ([deviceString isEqualToString:@"iPhone8,2"])    return @"iPhone 6s Plus";
    if ([deviceString isEqualToString:@"iPhone8,4"])    return @"iPhone SE";
    // 日行两款手机型号均为日本独占，可能使用索尼FeliCa支付方案而不是苹果支付
    if ([deviceString isEqualToString:@"iPhone9,1"] || [deviceString isEqualToString:@"iPhone9,3"]) {
        return @"iPhone 7";
    }
    if ([deviceString isEqualToString:@"iPhone9,2"] || [deviceString isEqualToString:@"iPhone9,4"]) {
        return @"iPhone 7 Plus";
    }
    if ([deviceString isEqualToString:@"iPhone10,1"] || [deviceString isEqualToString:@"iPhone10,4"]) {
        return @"iPhone 8";
    }
    if ([deviceString isEqualToString:@"iPhone10,2"] || [deviceString isEqualToString:@"iPhone10,5"]) {
        return @"iPhone 8 Plus";
    }
    if ([deviceString isEqualToString:@"iPhone10,3"] || [deviceString isEqualToString:@"iPhone10,6"]) {
        return @"iPhone X";
    }
    if ([deviceString isEqualToString:@"iPhone9,1"])    return @"国行、日版、港行iPhone 7";
    if ([deviceString isEqualToString:@"iPhone9,2"])    return @"港行、国行iPhone 7 Plus";
    if ([deviceString isEqualToString:@"iPhone9,3"])    return @"美版、台版iPhone 7";
    if ([deviceString isEqualToString:@"iPhone9,4"])    return @"美版、台版iPhone 7 Plus";
    if ([deviceString isEqualToString:@"iPhone10,1"])   return @"国行(A1863)、日行(A1906)iPhone 8";
    if ([deviceString isEqualToString:@"iPhone10,4"])   return @"美版(Global/A1905)iPhone 8";
    if ([deviceString isEqualToString:@"iPhone10,2"])   return @"国行(A1864)、日行(A1898)iPhone 8 Plus";
    if ([deviceString isEqualToString:@"iPhone10,5"])   return @"美版(Global/A1897)iPhone 8 Plus";
    if ([deviceString isEqualToString:@"iPhone10,3"])   return @"国行(A1865)、日行(A1902)iPhone X";
    if ([deviceString isEqualToString:@"iPhone10,6"])   return @"美版(Global/A1901)iPhone X";
    
    if ([deviceString isEqualToString:@"iPod1,1"])      return @"iPod Touch 1G";
    if ([deviceString isEqualToString:@"iPod2,1"])      return @"iPod Touch 2G";
    if ([deviceString isEqualToString:@"iPod3,1"])      return @"iPod Touch 3G";
    if ([deviceString isEqualToString:@"iPod4,1"])      return @"iPod Touch 4G";
    if ([deviceString isEqualToString:@"iPod5,1"])      return @"iPod Touch (5 Gen)";
    
    if ([deviceString isEqualToString:@"iPad1,1"])      return @"iPad";
    if ([deviceString isEqualToString:@"iPad1,2"])      return @"iPad 3G";
    if ([deviceString isEqualToString:@"iPad2,1"])      return @"iPad 2 (WiFi)";
    if ([deviceString isEqualToString:@"iPad2,2"])      return @"iPad 2";
    if ([deviceString isEqualToString:@"iPad2,3"])      return @"iPad 2 (CDMA)";
    if ([deviceString isEqualToString:@"iPad2,4"])      return @"iPad 2";
    if ([deviceString isEqualToString:@"iPad2,5"])      return @"iPad Mini (WiFi)";
    if ([deviceString isEqualToString:@"iPad2,6"])      return @"iPad Mini";
    if ([deviceString isEqualToString:@"iPad2,7"])      return @"iPad Mini (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad3,1"])      return @"iPad 3 (WiFi)";
    if ([deviceString isEqualToString:@"iPad3,2"])      return @"iPad 3 (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad3,3"])      return @"iPad 3";
    if ([deviceString isEqualToString:@"iPad3,4"])      return @"iPad 4 (WiFi)";
    if ([deviceString isEqualToString:@"iPad3,5"])      return @"iPad 4";
    if ([deviceString isEqualToString:@"iPad3,6"])      return @"iPad 4 (GSM+CDMA)";
    if ([deviceString isEqualToString:@"iPad4,1"])      return @"iPad Air (WiFi)";
    if ([deviceString isEqualToString:@"iPad4,2"])      return @"iPad Air (Cellular)";
    if ([deviceString isEqualToString:@"iPad4,4"])      return @"iPad Mini 2 (WiFi)";
    if ([deviceString isEqualToString:@"iPad4,5"])      return @"iPad Mini 2 (Cellular)";
    if ([deviceString isEqualToString:@"iPad4,6"])      return @"iPad Mini 2";
    if ([deviceString isEqualToString:@"iPad4,7"])      return @"iPad Mini 3";
    if ([deviceString isEqualToString:@"iPad4,8"])      return @"iPad Mini 3";
    if ([deviceString isEqualToString:@"iPad4,9"])      return @"iPad Mini 3";
    if ([deviceString isEqualToString:@"iPad5,1"])      return @"iPad Mini 4 (WiFi)";
    if ([deviceString isEqualToString:@"iPad5,2"])      return @"iPad Mini 4 (LTE)";
    if ([deviceString isEqualToString:@"iPad5,3"])      return @"iPad Air 2";
    if ([deviceString isEqualToString:@"iPad5,4"])      return @"iPad Air 2";
    if ([deviceString isEqualToString:@"iPad6,3"])      return @"iPad Pro 9.7";
    if ([deviceString isEqualToString:@"iPad6,4"])      return @"iPad Pro 9.7";
    if ([deviceString isEqualToString:@"iPad6,7"])      return @"iPad Pro 12.9";
    if ([deviceString isEqualToString:@"iPad6,8"])      return @"iPad Pro 12.9";
    if ([deviceString isEqualToString:@"iPad6,11"])    return @"iPad 5 (WiFi)";
    if ([deviceString isEqualToString:@"iPad6,12"])    return @"iPad 5 (Cellular)";
    if ([deviceString isEqualToString:@"iPad7,1"])     return @"iPad Pro 12.9 inch 2nd gen (WiFi)";
    if ([deviceString isEqualToString:@"iPad7,2"])     return @"iPad Pro 12.9 inch 2nd gen (Cellular)";
    if ([deviceString isEqualToString:@"iPad7,3"])     return @"iPad Pro 10.5 inch (WiFi)";
    if ([deviceString isEqualToString:@"iPad7,4"])     return @"iPad Pro 10.5 inch (Cellular)";
    
    if ([deviceString isEqualToString:@"AppleTV2,1"])    return @"Apple TV 2";
    if ([deviceString isEqualToString:@"AppleTV3,1"])    return @"Apple TV 3";
    if ([deviceString isEqualToString:@"AppleTV3,2"])    return @"Apple TV 3";
    if ([deviceString isEqualToString:@"AppleTV5,3"])    return @"Apple TV 4";
    
    if ([deviceString isEqualToString:@"i386"])         return @"Simulator";
    if ([deviceString isEqualToString:@"x86_64"])       return @"Simulator";
    
    return deviceString;
    
}

-(NFMyManage *)myManage{
    if (!_myManage) {
        _myManage = [[NFMyManage alloc] init];
    }
    return _myManage;
} 

#pragma mark - 根据服务器推送给的额extra 进行后续处理
-(void)receiveServerAPSDict:(NSDictionary *)info{
    [NFUserEntity shareInstance].jumpId = [[info objectForKey:@"msgid"] description];
    if ([[[info objectForKey:@"msgtype"] description] isEqualToString:@"1"]){
        //昨日收入
        [NFUserEntity shareInstance].jumpType = JumpTypeYestoday;
    }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"2"]){
        //全网排行
        [NFUserEntity shareInstance].jumpType = JumpTypeAllWebRank;
    }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"3"]){
        ////短视频数量
        return;
        [NFUserEntity shareInstance].jumpType = JumpTypeShortVideoCount;
    }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"4"]){
        // //公会日常推送
        [NFUserEntity shareInstance].jumpType = JumpTypeDailyPush;
        //
        UIStoryboard * sbb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        ShowTextViewController *toCtroll = [sbb instantiateViewControllerWithIdentifier:@"ShowTextViewController"];
        NSDictionary *apsInfo = [info objectForKey:@"aps"];
        NSString *text = [[apsInfo objectForKey:@"alert"] description];
        toCtroll.showText = [[apsInfo objectForKey:@"alert"] description];
        toCtroll.showTitle = @"工会日常推送";
        UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
        UIViewController *currentVC = [self getCurrentVCFrom:rootViewController];
        UIViewController * viewVC = [currentVC.navigationController.viewControllers objectAtIndex:currentVC.navigationController.viewControllers.count - currentVC.navigationController.viewControllers.count];
        if ([currentVC isKindOfClass:[ShowTextViewController class]]) {
            [NFUserEntity shareInstance].jumpType = JumpTypeDailyPush;
            [NFUserEntity shareInstance].dailyPushText = [[apsInfo objectForKey:@"alert"] description];
            [viewVC.navigationController popViewControllerAnimated:NO];
            return;
        }
        [viewVC.navigationController pushViewController:toCtroll animated:YES];
        return;
    }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"5"]){
        //开播时间提醒
        [NFUserEntity shareInstance].jumpType = JumpTypeLiveTime;
    }else if([[[info objectForKey:@"msgtype"] description] isEqualToString:@"6"]){
        //土豪推送
        [NFUserEntity shareInstance].jumpType = JumpTypeSenderPush;
    }
    
    
    if ([NFUserEntity shareInstance].jumpType != JumpTypeGeneral) {
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
        toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
        //后面拼接 token和registId 不同的人有不同的
        ////http://118.31.42.0/kugou/public/mobile/sender/senderlist/registerid/123/token/123/date/2018-07-01
        NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/appvisitor";
        url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appvisitor",YuMing];
        if ([NFUserEntity shareInstance].jumpType == JumpTypeYestoday) {//昨日收益
            url = @"http://118.31.42.0/kugou/public/mobile/main/pushincomenews";
            url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushincomenews",YuMing];
            toCtrol.showTitle = @"昨日收益";
        }else if ([NFUserEntity shareInstance].jumpType == JumpTypeAllWebRank){//全网排行
            url = @"http://118.31.42.0/kugou/public/mobile/main/pushordernews";
            url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushordernews",YuMing];
            toCtrol.showTitle = @"全网排行";
        }else if ([NFUserEntity shareInstance].jumpType == JumpTypeShortVideoCount){//短视频
            url = @"";
            toCtrol.showTitle = @"短视频";
        }else if ([NFUserEntity shareInstance].jumpType == JumpTypeDailyPush){//工会日常推送
            url = @"";
            toCtrol.showTitle = @"工会日常推送";
        }else if ([NFUserEntity shareInstance].jumpType == JumpTypeLiveTime){//开播提醒
            url = @"http://118.31.42.0/kugou/public/mobile/main/pushtimenews";
            url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushtimenews",YuMing];
            toCtrol.showTitle = @"开播提醒";
        }else if ([NFUserEntity shareInstance].jumpType == JumpTypeSenderPush){//土豪提醒
            url = @"http://118.31.42.0/kugou/public/mobile/sender/senderpush";
            url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/sender/senderpush",YuMing];
            toCtrol.showTitle = @"金主详情";
        }
        
        //[NFUserEntity shareInstance].jumpId
        NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/id/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,[NFUserEntity shareInstance].jumpId];
        
        //需要加载的url
        toCtrol.requestUrl = lastUrl;
        UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
        UIViewController *currentVC = [self getCurrentVCFrom:rootViewController];
        UIViewController * viewVC = [currentVC.navigationController.viewControllers objectAtIndex:currentVC.navigationController.viewControllers.count - currentVC.navigationController.viewControllers.count];
        if (![currentVC isKindOfClass:[ServiceViewController class]]) {
            [viewVC.navigationController pushViewController:toCtrol animated:YES];
        }else if([currentVC isKindOfClass:[ServiceViewController class]]){
            //JumpTypeSenderRefresh
            [viewVC.navigationController popViewControllerAnimated:NO];
//            [NFUserEntity shareInstance].IsRefresh = YES;
        }
    }
}

#pragma mark - 唐巧方法
//让程序在后台长久运行的示例代码如下
//- (void)applicationDidEnterBackground:(UIApplication *)application
//{
//    [self beingBackgroundUpdateTask];
//    // 在这里加上你需要长久运行的代码
//    [self endBackgroundUpdateTask];
//}

- (void)beingBackgroundUpdateTask
{
    
    MMPDeepSleepPreventer *ddd = [MMPDeepSleepPreventer shareMMPDeepSleepPreventer];
    ddd.isOnForeground = NO;
    if (!ddd.isVoiceOrVideoCall) {
        [ddd startPreventSleep];
    }
    
    
    
    //让app一直运行 当收到单聊、群聊消息时候 在后台情况下 不进行任何操作直接return，等打开app进入前台后再进行一系列操作
    //这里只是让app一直运行 只是为了保持socket不断
//    self.backgroundUpdateTask = [[UIApplication sharedApplication] beginBackgroundTaskWithExpirationHandler:^{
//        NSLog(@"");
////        [self endBackgroundUpdateTask];
//    }];
}

- (void)endBackgroundUpdateTask
{
    
    MMPDeepSleepPreventer *deepSleep = [MMPDeepSleepPreventer shareMMPDeepSleepPreventer];
    deepSleep.isOnForeground = YES;
    if (!deepSleep.isVoiceOrVideoCall) {
        [deepSleep stopPreventSleep];
    }
    
    
//    [[UIApplication sharedApplication] endBackgroundTask: self.backgroundUpdateTask];
//    self.backgroundUpdateTask = UIBackgroundTaskInvalid;
}

#pragma mark - 奔溃断点
void uncaughtExceptionHandler(NSException *exception) {
    NSLog(@"\n\n\nCRASH: %@\n\n", exception);
    NSLog(@"Stack Trace: %@\n\n\n", [exception callStackSymbols]);
    // Internal error reporting
}



-(void)NSLOGGG{
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
    NSLog(@"&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&");
}











@end
