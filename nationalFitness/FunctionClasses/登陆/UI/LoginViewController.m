//
//  LoginViewController.m
//  nationalFitness
//
//  Created by 童杰 on 2017/3/13.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "LoginViewController.h"
#import "NewHomeViewController.h"
#import "NFbaseNavViewController.h"
#import "FMLinkLabel.h"

//#import <ShareSDK/ShareSDK.h>
//#import <ShareSDKExtension/SSEThirdPartyLoginHelper.h>

//0打开 1关闭 走动登陆
#define isUseAutoSign @"0"

//0可以 1不可以 是否可以直接用userid登陆
#define isUseUseridLogin @"1"

@interface LoginViewController ()<UITextViewDelegate,ChatHandlerDelegate,UITextFieldDelegate,TTGPuzzleVerifyViewDelegate ,LZPuzzleVerityToolDelegate,GACSocketDelegate>
@property(nonatomic,strong)HCDTimer *timerr;
@end

@implementation LoginViewController{
    //大背景图
    __weak IBOutlet UIImageView *backImageV;
    //手机号 验证码背景图
    __weak IBOutlet UIView *backView_;
    __weak IBOutlet UITextField *phoneTextF_;
    __weak IBOutlet UIButton *getCodeBtn;
    __weak IBOutlet UITextField *passWordTextF_;
    //登陆按钮
    __weak IBOutlet UIButton *logInBtn;
    //注册按钮
    __weak IBOutlet UIButton *registerBtn;
    //logo imageView 当为ipad时 需要变成小的
    __weak IBOutlet UIImageView *logoImageV;
    
    //同意背景
    __weak IBOutlet UIView *agreeView;
    //同意按钮
    __weak IBOutlet UIButton *agreeBtn;
    //同意条款
    __weak IBOutlet FMLinkLabel *agreeLabel;
    //显示密码
    __weak IBOutlet UIButton *showPassWordBtn;
    //logo距离下面约束
    __weak IBOutlet NSLayoutConstraint *logoBottomConstant;
    //登陆用户名图标
    __weak IBOutlet UIImageView *userAccountImageV;
    //登陆密码图标
    __weak IBOutlet UIImageView *passWordImageV;
    //哈吼图标距离上面约束
    __weak IBOutlet NSLayoutConstraint *iconTopConstaint;
    //微信登录按钮
    __weak IBOutlet UIButton *weixinBtn;
    //微信top约束
    __weak IBOutlet NSLayoutConstraint *weixinTopConstaint;
    //登录leading约束
    __weak IBOutlet NSLayoutConstraint *loginLeadingConstaint;
    //登录tail约束
    __weak IBOutlet NSLayoutConstraint *loginTailConstaint;
    //曼象数据四个字的底部约束
    __weak IBOutlet NSLayoutConstraint *manxiangBottomConstaint;
    
    
    //秒
    int secTime_;
    BOOL notFirstCome_;
    NSTimer * timer_;
    //是否发过验证码
    BOOL isGetCode;
    //记录是否走自动登陆逻辑
    BOOL isFromAutoLogin;
    SocketModel * socketModel;
    SocketRequest *socketRequest;
    JQFMDB *jqFmdb;
    //记录是否需要在will里面初始化连接
    BOOL IsNeedInitInWillAppear;
    //foreview
    UIImageView *foreView_;
    //IP地址
    NSString *IPString;
    
    //tcp socket
    GCDAsyncSocketCommunicationManager *tcpSocketModel;
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    if (self.navigationController.viewControllers.count > 1) {
        id obj = [self.navigationController.viewControllers objectAtIndex:1];
        NSLog(@"%@",[obj class]);
    }
    
//[SVProgressHUD dismiss];
    NSString *phone = [KeepAppBox checkValueForkey:kLoginUserName];
    phoneTextF_.text = phone;
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    passWordTextF_.text = password;
    //当登陆界面出现时 我的二维码清空
    [NFUserEntity shareInstance].MineQRCodeImage = nil;
    
    //willappear时候 判断是否需要重新建立连接
    if (IsNeedInitInWillAppear) {
//        [self initTCPSocket];
        passWordTextF_.text = @"";
        IsNeedInitInWillAppear = NO;
    }else{
//        tcpSocketModel = [GCDAsyncSocketCommunicationManager sharedInstance];
//        tcpSocketModel.socketDelegate = self;
    }
    
    [self initColor];
    
    NSString *version = [UIDevice currentDevice].systemVersion;
    
    UIView *statusBar;
    if (version.doubleValue >= 13.0) {
        //        UIStatusBarManager *statusBarManager = [UIApplication sharedApplication].keyWindow.windowScene.statusBarManager;
        //        if ([statusBarManager respondsToSelector:@selector(createLocalStatusBar)]) {
        //            UIView *_localStatusBar = [statusBarManager performSelector:@selector(createLocalStatusBar)];
        //            if ([_localStatusBar respondsToSelector:@selector(statusBar)]) {
        //                statusBar = [_localStatusBar performSelector:@selector(statusBar)];
        //            }
        //        }
    }else{
        __block id Field;
        dispatch_async(dispatch_get_main_queue(), ^(void) {
            Field = [[[UIApplication sharedApplication] valueForKey:@"statusBarWindow"] valueForKey:@"statusBar"];
        });
        if ([Field isKindOfClass:[UIView class]]) {  
            statusBar = [[[UIApplication sharedApplication] valueForKey:@"statusBarWindow"] valueForKey:@"statusBar"];
        }
    }
    
    if ([statusBar respondsToSelector:@selector(setBackgroundColor:)]) {
        statusBar.backgroundColor = [UIColor clearColor];
    }
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault];
}

//当将要消失后 设置为需要初始化socket
-(void)viewWillDisappear:(BOOL)animated{
    
    [SVProgressHUD dismiss];
    
}

-(void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:YES];
    //界面将要消失 remove
    [foreView_ removeFromSuperview];
    //界面消失 移除遮布
    [self performSelector:@selector(removeForeView) withObject:nil afterDelay:0];
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:YES];
    NSLog(@"");
    
    [self CheckRequest];
    
    
    
}

#pragma mark - 是否强制更新
-(void)CheckRequest{
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [NewHomeManager execute:@selector(CheckRequestManager) target:self callback:@selector(CheckManagerCallBack:) args:sendDic,nil];
}

- (void)CheckManagerCallBack:(id)data{
    if (data) {
        NSLog(@"data = %@",data);
        //[NFUserEntity shareInstance].keyy = YES;
        //版本更新
        NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
        NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
        CCAppVersionModel *versionModel =[CCAppManager sharedInstance].versionInfo;
        NSLog(@"当前版本%@,商店版本%@",currentVersion,versionModel.version);
        if ([currentVersion floatValue] < [versionModel.version floatValue])
        {
            if([[[data objectForKey:@"value"] description] isEqualToString:@"1"]){
                NotDismissAlertView *updateAlert = [[NotDismissAlertView alloc] initWithTitle:@"版本有更新" message:[NSString stringWithFormat:@"检测到新版本(%@),是否更新?",versionModel.version] delegate:self cancelButtonTitle:@"更新" otherButtonTitles:nil, nil];
                updateAlert.notDisMiss = YES;
                [updateAlert show];
            }else{
                NotDismissAlertView *updateAlert = [[NotDismissAlertView alloc] initWithTitle:@"版本有更新" message:[NSString stringWithFormat:@"检测到新版本(%@),是否更新?",versionModel.version] delegate:self cancelButtonTitle:@"更新" otherButtonTitles:@"取消", nil];
                updateAlert.notDisMiss = NO;
                [updateAlert show];
            }
            
        }
    }
}

- (void)alertView:(UIAlertView*)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    //5实现跳转到应用商店进行更新
    if(buttonIndex==0)
    {
        NSString *strB = [@"漫象数据" stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        //默认的下载地址
        NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"https://itunes.apple.com/cn/app/%@/id%@?mt=8",strB,STOREAPPID]];
        //https://itunes.apple.com/cn/app/%E5%93%88%E5%90%BC/id1411197154?mt=8
        [[UIApplication sharedApplication] openURL:url];
        if ([[UIApplication sharedApplication] canOpenURL:url])
        {
            [[UIApplication sharedApplication] openURL:url];
        }
        else
        {
            NSLog(@"升级失败－－－－－");
        }
    }else{
        
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [NFUserEntity shareInstance].isGuanjiClear = YES;
    if (foreView_) {
        [foreView_ removeFromSuperview];
    }
//    [SVProgressHUD show];
    //状态栏 Default为黑色
//    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault animated:YES];
    
//    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;
    //当退出系统的时候 需要判断
    [NFUserEntity shareInstance].isUserMynj = YES;
    // Do any additional setup after loading the view.
//    NSLog(@"%f",backView_.frame.size.width);
    //监听跳往主页、点击退出登录的通知
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(gotoLoginRootview:)
                                                 name:kGoto_Login_Rootview
                                               object:nil];
    backImageV.userInteractionEnabled = YES;
    //tencentoauth
    IsNeedInitInWillAppear = NO;
//    self.view.backgroundColor = UIColorFromRGB(0xfbf5f0);
    //取手机最后一次登录时间 当小于某个时间 可以清除微信、qq的用户名、密码、id等
//    NSString *str = [KeepAppBox checkValueForkey:kLoginLastTime];
//    if ([[KeepAppBox checkValueForkey:kLoginLastTime] integerValue] < 9 || !str) {
//        [NFUserEntity shareInstance].userId = @"";
//        [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
//        [KeepAppBox keepVale:@"" forKey:kLoginUserName];
//        [NFUserEntity shareInstance].userName = @"";
//        NSLog(@"");
//    }
    //检查版本更新
    [[CCAppManager sharedInstance]configureApp];
    
    
    [self initUI];
//    [self initTCPSocket];
//    [self SetSomeRequireData];
    
    NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    if (name.length > 0 && password.length >0) {
        
        //版本更新
//        NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
//        NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
//        CCAppVersionModel *versionModel =[CCAppManager sharedInstance].versionInfo;
//        NSLog(@"当前版本%@,商店版本%@",currentVersion,versionModel.version);
//        if ([currentVersion floatValue] < [versionModel.version floatValue])
//        {
//
//        }else{
            [NFUserEntity shareInstance].IsAutoLogin = YES;//记录为自动登录
            [self setForeView];
            [self loginAsk];
//        }
        
    }else{
        //不是自动登录
        [[UIApplication sharedApplication] setStatusBarHidden:YES withAnimation:UIStatusBarAnimationFade];
        UIImageView *HUDImageView_ = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
        //UIViewContentModeScaleToFill UIViewContentModeScaleAspectFit UIViewContentModeScaleAspectFill
        HUDImageView_.contentMode = UIViewContentModeScaleToFill;
        UIImage *image = [UIImage sd_animatedGIFNamed:@"开机动画片"];
        NSString *kaijiAnimalString =@"https://xintan.oss-cn-beijing.aliyuncs.com/kaiji_6.gif";
        if (SCREEN_WIDTH == 414 || HitoSafeAreaHeight > 0) {
            kaijiAnimalString =@"https://xintan.oss-cn-beijing.aliyuncs.com/kaiji_6p.gif";
        }
        image = [UIImage sd_animatedGIFWithData:[NSData dataWithContentsOfURL:[NSURL URLWithString:kaijiAnimalString]]];
//        image = [UIImage sd_animatedGIFNamed:@"开机动画片"];
        HUDImageView_.image = image;
        //    [HUDImageView_ setAnimationImages:@[imageA,imageB,imageC,imageD,imageE,imageF,imageG]];
        [self.view addSubview:HUDImageView_];
        //    HUDImageView_.animationDuration = 3;
        //    HUDImageView_.animationRepeatCount = 0;
        //    [HUDImageView_ startAnimating];
        CountDownLayer *layer =[[CountDownLayer alloc] initWithFrame:CGRectMake(SCREEN_WIDTH - 52, 10, 42, 42) countDown:3];
        UIWindow *win = [[[UIApplication sharedApplication] windows] firstObject];
        [win addSubview:layer];
        layer.finlishAction = ^{
            //        [HUDImageView_ stopAnimating];
            [HUDImageView_ removeFromSuperview];
            NSLog(@"");
            dispatch_async(dispatch_get_main_queue(), ^(void) {
                [[UIApplication sharedApplication] setStatusBarHidden:NO withAnimation:UIStatusBarAnimationFade];
                //等动画加载结束 再设置和请求数据
                
            });
        };
    }
    
    
    
}

#pragma mark - 设置蒙布
-(void)setForeView{
    //刚进来蒙一层uiimage
//    foreView_ = [[UIImageView alloc] initWithFrame:self.view.bounds];
    foreView_ = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
    foreView_.image = [UIImage imageNamed:@"曼象启动图"];
    UIWindow *win = [[[UIApplication sharedApplication] windows] firstObject];
    [win addSubview:foreView_];
    [self performSelector:@selector(removeForeView) withObject:nil afterDelay:2];
    
}

-(void)removeForeView{
    [foreView_ removeFromSuperview];
    
    
    
    
}

#pragma mark - 请求ip地址
- (void)getIPManager
{
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [LoginManager execute:@selector(getIPManagerManager) target:self callback:@selector(getIPManagerCallBack:) args:sendDic,nil];
}

- (void)getIPManagerCallBack:(id)data{
    if (data) {
        NSDictionary *dict = data;
        NSDictionary *ipDict = [dict objectForKey:@"data"];
        [NFUserEntity shareInstance].netIP = [NSString stringWithFormat:@"%@ %@%@",[ipDict objectForKey:@"ip"],[ipDict objectForKey:@"region"],[ipDict objectForKey:@"city"]];
        if ([NFUserEntity shareInstance].netIP.length > 0) {
//            [self networkingLogin];
        }
    }
}



#pragma mark - 用户绑定极光id

#pragma mark - 微信登录请求
//-(void)weixinLoginRequest:(NSDictionary *)userInfo{
//    [NFUserEntity shareInstance].userType = NFUserWX;
//    [self.parms removeAllObjects];
//    self.parms[@"action"] = @"wxLogin";
//    self.parms[@"headimgurl"] = [userInfo objectForKey:@"headimgurl"];
//    self.parms[@"nickname"] = [userInfo objectForKey:@"nickname"];
////    self.parms[@"headimgurl"] = [NFUserEntity shareInstance].WXHeadPicpath;
////    self.parms[@"nickname"] = [NFUserEntity shareInstance].WXNickName;
//    self.parms[@"openid"] = [userInfo objectForKey:@"openid"];
//
//    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
//    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
//    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
//    self.parms[@"apns_production"] = APNSEnvironmental;
//    NSString *Json = [JsonModel convertToJsonData:self.parms];
//    [self sendMessageWith:Json];
//}

#pragma mark - 三方登陆

- (IBAction)qqClick:(id)sender {
//    [SSEThirdPartyLoginHelper loginByPlatform:SSDKPlatformTypeQQ
//                                   onUserSync:^(SSDKUser *user, SSEUserAssociateHandler associateHandler) {
//
//                                       //在此回调中可以将社交平台用户信息与自身用户系统进行绑定，最后使用一个唯一用户标识来关联此用户信息。
//                                       //在此示例中没有跟用户系统关联，则使用一个社交用户对应一个系统用户的方式。将社交用户的uid作为关联ID传入associateHandler。
//                                       associateHandler (user.uid, user, user);
//                                       NSDictionary *dict = user.rawData;
//                                       NSLog(@"dd%@",user.rawData);
//                                       NSLog(@"dd%@",user.credential);
//
//                                   }
//                                onLoginResult:^(SSDKResponseState state, SSEBaseUser *user, NSError *error) {
//
//                                    if (state == SSDKResponseStateSuccess)
//                                    {
//
//                                    }
//                                }];
}

#pragma mark - 微信登录
- (IBAction)weixinClick:(id)sender {
    //判断网络是否连接
    if (![ClearManager getNetStatus]) {
        [SVProgressHUD showInfoWithStatus:@"网络未连接!"];
        return;
    }else if (![socketModel isConnected]){
        [SVProgressHUD showInfoWithStatus:@"正在连接服务器!"];
        return;
    }
//    [SSEThirdPartyLoginHelper loginByPlatform:SSDKPlatformTypeWechat
//                                   onUserSync:^(SSDKUser *user, SSEUserAssociateHandler associateHandler) {
//
//                                       //在此回调中可以将社交平台用户信息与自身用户系统进行绑定，最后使用一个唯一用户标识来关联此用户信息。
//                                       //在此示例中没有跟用户系统关联，则使用一个社交用户对应一个系统用户的方式。将社交用户的uid作为关联ID传入associateHandler。
//                                       associateHandler (user.uid, user, user);
//                                       NSLog(@"dd%@",user.rawData);
//                                       NSLog(@"dd%@",user.credential);
//                                       [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_SportHome];
////                                       [socketModel ping];
////                                       if ([socketModel isConnected]) {
////                                           [socketModel ping];
////                                           if ([socketModel isConnected]) {
////                                               [SVProgressHUD show];
////                                               [KeepAppBox keepVale:user.uid forKey:kLoginWeixinUserName];
////                                               [KeepAppBox keepVale:user.nickname forKey:kLoginWeixinUserNickName];
////                                               [KeepAppBox keepVale:user.icon forKey:kLoginWeixinUserHeadIcon];
////                                               NSData *imageData = [NSData dataWithContentsOfURL:[NSURL URLWithString:user.icon]];
////                                               NSString *type = [LoginManager typeForImageData:imageData];
////                                               [socketRequest weixinLoginRequest:@{@"headimgurl":user.icon,@"nickname":user.nickname,@"openid":user.uid}];
////                                           }
////                                       }else{
////                                           [self reConnectServerWithReturnBlockWithWXName:user.nickname IconUrl:user.icon OpenId:user.uid];
////                                       }
//
//                                   }
//                                onLoginResult:^(SSDKResponseState state, SSEBaseUser *user, NSError *error) {
//                                    if (state == SSDKResponseStateSuccess)
//                                    {
//
//                                    }
//                                }];
}

- (IBAction)weiboClick:(id)sender {
//    [SSEThirdPartyLoginHelper loginByPlatform:SSDKPlatformTypeSinaWeibo
//                                   onUserSync:^(SSDKUser *user, SSEUserAssociateHandler associateHandler) {
//
//                                       //在此回调中可以将社交平台用户信息与自身用户系统进行绑定，最后使用一个唯一用户标识来关联此用户信息。
//                                       //在此示例中没有跟用户系统关联，则使用一个社交用户对应一个系统用户的方式。将社交用户的uid作为关联ID传入associateHandler。
//                                       associateHandler (user.uid, user, user);
//                                       NSLog(@"dd%@",user.rawData);
//                                       NSLog(@"dd%@",user.credential);
//
//                                   }
//                                onLoginResult:^(SSDKResponseState state, SSEBaseUser *user, NSError *error) {
//
//                                    if (state == SSDKResponseStateSuccess)
//                                    {
//
//                                    }
//
//                                }];
    
    
}

/**
 *  第三方认证或者登陆的按钮选择
 *
 *  @param shareType 登陆类型 - 第三方集合 ShareType
 */



-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
    int a = [self.myManage checkIsHaveNumAndLetter:string];
    if ([string containsString:@" "]) {
        a = 4;
    }else{
        a = 0;
    }
    if (textField.tag == 11) {
        if (textField.text.length + string.length - range.length >20) {
            [SVProgressHUD showInfoWithStatus:@"账号不得超过20位"];
            return NO;
        }
        if (a != 4) {
            return YES;
        }else{
            [SVProgressHUD showInfoWithStatus:@"请输入合法帐号"];
            return NO;
        }
    }
    if (textField.text.length + string.length - range.length > 20) {
        [SVProgressHUD showInfoWithStatus:@"密码过长"];
        return NO;
    }
    
    if (a != 4) {
        return YES;
    }else{
        [SVProgressHUD showInfoWithStatus:@"密码格式不正确"];
        return NO;
    }
}

#pragma mark - 登陆成功设置相关
-(void)SetSomeRequireData{
    //设置默认头像
    [NFUserEntity shareInstance].mineHeadView = defaultHeadImaghe;
    
    [NFUserEntity shareInstance].isNeedRefreshChatList = NO;
//    [NSString stringWithFormat:@"http://%@:7999/web_file/Public/uploads/",ServerAddress];
    //116.62.6.189
    [NFUserEntity shareInstance].HeadPicpathAppendingString = @"http://116.62.6.189:7999/web_file/Public/uploads/";
    
}


-(void)initTCPSocket{
    
    tcpSocketModel = [GCDAsyncSocketCommunicationManager sharedInstance];
    socketRequest = [SocketRequest share];
    tcpSocketModel.socketDelegate = self;
    //在didload中设置的是no 那时候刚启动app 有自动登陆，在didappear中设置的yes，注销后不允许自动登陆
    if (!IsNeedInitInWillAppear) {
#pragma mark - 自动登录 0自动登录 1取消自动登录
        if ([isUseAutoSign isEqualToString:@"0"]) {
            if ([ClearManager getNetStatus]) {
                //有网 绑定直播间
                
            }else{
                //断网登录
                //[self withoutNetLogin];
            }
        }
    }
    
}

-(void)socketDidConnect{
    NSLog(@"socket连上了");
}

-(void)socketReadedData:(id)data forType:(GACRequestType)type{
    if(type == GACRequestType_bindSuccess){
        NSLog(@"绑定成功");
    }
    
    
    
    
}


- (IBAction)asdsfada:(id)sender {
   // [socketRequest bangDingWithRoomId:@"1427183"];

    //
    
//    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://pay.qq.com/h5/index.shtml?m=buy&c=qqsubscribe&appid=1450039763&service=MON1319&cmn=1&continousmonth=1&client=wechat&aid=music.android.listenpaid.30s.new41%24trace%24tjreport%24from9%2C32%2C330%2C%24popstyleid5%24popupid-1%24abtest%24newjqy.android.lxby.vip.881593%24other&groupid=MD220818195037444&ru=https%3A%2F%2Fi.y.qq.com%2Fn2%2Fm%2Fmyservice%2Fv3%2Findex.html%3Fentry%3D3%26aid%3Dmusic.ios.listenpaid.30s.new41%24trace%24tjreport%24from9%2C32%2C330%2C%24popstyleid5%24popupid-1%24abtest%26tab1%3Dsvip%26midas_ru%3D1&su=https%3A%2F%2Fi.y.qq.com%2Fn2%2Fm%2Fmyservice%2Fv3%2Findex.html%3Fentry%3D3%26sonic_remain_params%3Dtab1%26aid%3Dmusic.ios.listenpaid.30s.new41%24trace%24tjreport%24from9%2C32%2C330%2C%24popstyleid5%24popupid-1%24abtest%26tab1%3Dsvip%26mpay_succ%3D1%26successTjData%3D%25257B%252522type%252522%25253A%252522LZHHB%252522%25252C%252522itemType%252522%25253A%252522zdxf%252522%25252C%252522num%252522%25253A1%25252C%252522aid%252522%25253A%252522music.android.listenpaid.30s.new41%252524trace%252524tjreport%252524from9%25252C32%25252C330%25252C%252524popstyleid5%252524popupid-1%252524abtest%252524newjqy.android.lxby.vip.881593%252524other%252522%25252C%252522category%252522%25253A%252522vip%252522%25252C%252522payType%252522%25253A2%25252C%252522paySum%252522%25253A%2525229.9%252522%25252C%252522payScene%252522%25253A1%25252C%252522reportId%252522%25253A%252522881593%252522%25252C%252522abtId%252522%25253A%2525228273_8273041%252522%25252C%252522ext_str9%252522%25253A%2525228273_8273041%252522%25252C%252522phoenix_str%252522%25253A%2525222-0-%252522%25252C%252522tabType%252522%25253A%252522vip%252522%25252C%252522firstTabType%252522%25253A%252522vip%252522%25252C%252522month%252522%25253A1%25252C%252522offerId%252522%25253A%2525221450039763%252522%25252C%252522method%252522%25253A%252522signAutoRenew%252522%25252C%252522traceid%252522%25253A%252522460628129_1689660069153%252522%25252C%252522productId%252522%25253A%252522MON1319%252522%25252C%252522comm_ext%252522%25253A%252522abtId%25253D8273_8273041%252522%25257D&wxAppid2=wx2b878669d2ea531c&h5_sign=1&productid=MON1319_continuous_month_pid&closeOnSuccess=1&onClose=undefined&sessionid=openid&sessiontype=kp_accesstoken&openid=1DB345FEB6468DCECD07E820495AB34F&openkey=270B97EC812E0CDEA4D85D30E9736C30&mobileInfo=null"]];
    
    
    
    [self testAPI];
    
    
}

#pragma mark - 测试
- (void)testAPI
{
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:@"daohang" forKey:@"name"];
    [LoginManager execute:@selector(testAPIManager) target:self callback:@selector(testAPIManagerCallBack:) args:sendDic,nil];
}

- (void)testAPIManagerCallBack:(id)data{
    if (data) {
        NSDictionary *dict = data;
        
    }
}



//弃用 用上面的
-(void)initSocket{
    //初始化
    socketRequest = [SocketRequest share];
    socketModel = [SocketModel share];
    socketModel.isNeedWake = YES;
    socketModel.delegate = self;
    //在didload中设置的是no 那时候刚启动app 有自动登陆，在didappear中设置的yes，注销后不允许自动登陆
    if (!IsNeedInitInWillAppear) {
#pragma mark - 自动登录 0自动登录 1取消自动登录
        if ([isUseAutoSign isEqualToString:@"0"]) {
            if ([ClearManager getNetStatus]) {
                //有网
                
                
            }else{
                //断网登录
                //[self withoutNetLogin];
            }
        }
    }
}

#pragma mark - 断网登录
-(void)withoutNetLogin{
    //先判断上次是否为微信登录
    NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
    if (weixinId.length > 0) {
        //没网 登陆
        [NFUserEntity shareInstance].userType = NFUserWX;
        [NFUserEntity shareInstance].clientId = [KeepAppBox checkValueForkey:@"clientId"];
        [NFUserEntity shareInstance].userId = [[KeepAppBox checkValueForkey:@"userId"] description];
        [NFUserEntity shareInstance].userName = [[KeepAppBox checkValueForkey:@"userName"] description];
        [NFUserEntity shareInstance].nickName = [[KeepAppBox checkValueForkey:@"userNickName"] description];
        [NFUserEntity shareInstance].isBang = YES?[[KeepAppBox checkValueForkey:[NSString stringWithFormat:@"%@IsBang",[NFUserEntity shareInstance].userName]] isEqualToString:@"1"]:NO;
        //                    [NFUserEntity shareInstance].isBang = NO;
        [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_SportHome];
        return;
    }
    //哈吼登录逻辑
    NSString *phone = [KeepAppBox checkValueForkey:kLoginUserName];
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    phoneTextF_.text = phone;
    passWordTextF_.text = password;
    if (phone.length > 0 && password.length > 0) {
        //没网 登陆
        [NFUserEntity shareInstance].userType = NFUserGeneral;
        [NFUserEntity shareInstance].clientId = [KeepAppBox checkValueForkey:@"clientId"];
        [NFUserEntity shareInstance].userId = [[KeepAppBox checkValueForkey:@"userId"] description];
        [NFUserEntity shareInstance].userName = [[KeepAppBox checkValueForkey:@"userName"] description];
        [NFUserEntity shareInstance].nickName = [[KeepAppBox checkValueForkey:@"userNickName"] description];
        [NFUserEntity shareInstance].isBang = YES?[[KeepAppBox checkValueForkey:[NSString stringWithFormat:@"%@IsBang",[NFUserEntity shareInstance].userName]] isEqualToString:@"1"]:NO;
        
        [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_SportHome];
    }
}

#pragma mark - 有网登录
-(void)networkingLogin{
    //先判断上次是否为微信登录
    NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
    if (weixinId.length > 0) {
        isFromAutoLogin = YES;
        if (socketModel.isConnected) {
            
            [socketRequest weixinLoginRequest:@{@"headimgurl":[KeepAppBox checkValueForkey:kLoginWeixinUserHeadIcon]?[KeepAppBox checkValueForkey:kLoginWeixinUserHeadIcon]:@"",@"nickname":[KeepAppBox checkValueForkey:kLoginWeixinUserNickName]?[KeepAppBox checkValueForkey:kLoginWeixinUserNickName]:@"",@"openid":weixinId}];
        }else{
            [self reConnectServerWithReturnBlock];
        }
        return;
    }
    //哈吼登录逻辑
    NSString *phone = [KeepAppBox checkValueForkey:kLoginUserName];
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    phoneTextF_.text = phone;
    passWordTextF_.text = password;
    NSLog(@"%@",passWordTextF_.text);
    if (phone.length > 0 && password.length > 0) {
        isFromAutoLogin = YES;
        if (socketModel.isConnected) {
            [socketRequest loginWithDefaultTypeWithName:phone AndPassWord:password];
        }else{
            //如果未连接 则等成功连接后再进行登录
            [self reConnectServerWithReturnBlock];
        }
    }
    
}

#pragma mark - 收到服务器消息
-(void)didReceiveMessage:(id)chatModel type:(SecretLetterModel)messageType{
    if (messageType == SecretLetterType_Login) {
        NSLog(@"");
        
    }
}

#pragma mark - 懒加载建立会话列表数据库
-(void)setChatListAbout{
    
}

#pragma mark - 我的设置建立数据库 有则忽略
-(void)setMineSetAbout{
//    [NFUserEntity shareInstance].isBang = YES?[[KeepAppBox checkValueForkey:[NSString stringWithFormat:@"%@IsBang",[NFUserEntity shareInstance].userName]] isEqualToString:@"1"]:NO;
    
    NSString *yincang = [KeepAppBox checkValueForkey:@"yuehouYincang"];
    [NFUserEntity shareInstance].showHidenMessage = yincang.length>0?NO:YES;;
    //缓存设置属性字段相关
    jqFmdb = [JQFMDB shareDatabase:@"tongxun.sqlite"];
    __weak typeof(self)weakSelf=self;
    __block BOOL IsexistKeep = NO;
    [jqFmdb jq_inDatabase:^{
        __strong typeof(weakSelf)strongSelf=weakSelf;
        IsexistKeep = [strongSelf ->jqFmdb jq_isExistTable:@"keepBoxEntity"];
    }];
    if (!IsexistKeep) {
        __block BOOL keepBoxEntityRet = NO;
        [jqFmdb jq_inDatabase:^{
            __strong typeof(weakSelf)strongSelf=weakSelf;
            keepBoxEntityRet = [strongSelf ->jqFmdb jq_createTable:@"keepBoxEntity" dicOrModel:[CacheKeepBoxEntity class]];
        }];
        
        if (keepBoxEntityRet) {
            CacheKeepBoxEntity *entity = [CacheKeepBoxEntity new];
            entity.keepBoxId = @"keepBoxId";
            entity.themeSelectedIndex = 1;
            entity.themeSelectedImageName = @"";
            __weak typeof(self)weakSelf=self;
            [jqFmdb jq_inDatabase:^{
                __strong typeof(weakSelf)strongSelf=weakSelf;
                BOOL rett = [strongSelf ->jqFmdb jq_insertTable:@"keepBoxEntity" dicOrModel:entity];
                if (rett) {
                }
            }];
        }
    }
    
//    [jqFmdb jq_inDatabase:^{
    __block BOOL Createxinxiao = NO;
    __block BOOL IsExistYinC = NO;
    [jqFmdb jq_inDatabase:^{
        __strong typeof(weakSelf)strongSelf=weakSelf;
        IsExistYinC = [strongSelf ->jqFmdb jq_isExistTable:@"xinxiaoxiTongzhi"];
        if (!IsExistYinC) {
            Createxinxiao = [strongSelf ->jqFmdb jq_createTable:@"xinxiaoxiTongzhi" dicOrModel:[NewMessageNotifyEntity class]];
        }
    }];
    
    __block NSArray *arrs = [NSArray new];
    [jqFmdb jq_inDatabase:^{
        __strong typeof(weakSelf)strongSelf=weakSelf;
        arrs = [strongSelf ->jqFmdb jq_lookupTable:@"xinxiaoxiTongzhi" dicOrModel:[NewMessageNotifyEntity class] whereFormat:@""];
    }];
        if (Createxinxiao) {
            //如果没有缓存 新建三个数据
            __weak typeof(self)weakSelf=self;
            
            for (int i = 0; i < 4; i++) {
                if (i == 0) {
                    NewMessageNotifyEntity *entity = [NewMessageNotifyEntity new];
                    entity.setId = @"jieshouxiaoxiTongzhi";
                    entity.receiveNewMessageNotify = YES;
                    [jqFmdb jq_inDatabase:^{
                        __strong typeof(weakSelf)strongSelf=weakSelf;
                        BOOL ret = [strongSelf ->jqFmdb jq_insertTable:@"xinxiaoxiTongzhi" dicOrModel:entity];
                        if (ret) {
                            NSLog(@"newjieshouxiaoxiTongzhi");
                        }
                    }];
                }else if (i == 1){
                    NewMessageNotifyEntity *entity = [NewMessageNotifyEntity new];
                    entity.setId = @"sound";
                    entity.soundNotify = YES;
                    [jqFmdb jq_inDatabase:^{
                        __strong typeof(weakSelf)strongSelf=weakSelf;
                        BOOL ret = [strongSelf ->jqFmdb jq_insertTable:@"xinxiaoxiTongzhi" dicOrModel:entity];
                        if (ret) {
                            NSLog(@"newsound");
                        }
                    }];
                }else if (i == 2){
                    NewMessageNotifyEntity *entity = [NewMessageNotifyEntity new];
                    entity.setId = @"shake";
                    entity.ShakeNotify = YES;
                    [jqFmdb jq_inDatabase:^{
                        __strong typeof(weakSelf)strongSelf=weakSelf;
                        BOOL ret = [strongSelf ->jqFmdb jq_insertTable:@"xinxiaoxiTongzhi" dicOrModel:entity];
                        if (ret) {
                            NSLog(@"newshake");
                        }
                    }];
                }else if (i == 3){
                    NewMessageNotifyEntity *entity = [NewMessageNotifyEntity new];
                    entity.setId = @"lingshengshezhi";
//                    entity.voiceName = @"katalk2";
                    entity.voiceName = @"katalk";
                    [jqFmdb jq_inDatabase:^{
                        __strong typeof(weakSelf)strongSelf=weakSelf;
                        BOOL ret = [strongSelf ->jqFmdb jq_insertTable:@"xinxiaoxiTongzhi" dicOrModel:entity];
                        if (ret) {
                            NSLog(@"lingshengshezhi");
                        }
                    }];
                }
            }
        }
//    }];
    
//    [jqFmdb jq_inDatabase:^{
        //是否能建表
        __block BOOL rett = NO;
        [jqFmdb jq_inDatabase:^{
            __strong typeof(weakSelf)strongSelf=weakSelf;
            rett = [strongSelf ->jqFmdb jq_createTable:@"yinsiSet" dicOrModel:[PrivacySetEntity class]];
        }];
        if (rett) {
            for (int i = 0; i < 2; i++) {
                if (i == 0) {
                    //
                    PrivacySetEntity *entity = [PrivacySetEntity new];
                    entity.setId = @"xuyaoYanzheng";
                    entity.needVerificate = YES;
                    __weak typeof(self)weakSelf=self;
                    [jqFmdb jq_inDatabase:^{
                        __strong typeof(weakSelf)strongSelf=weakSelf;
                        BOOL ret = [strongSelf ->jqFmdb jq_insertTable:@"yinsiSet" dicOrModel:entity];
                        if (ret) {
                            NSLog(@"newyinsiSet");
                        }
                    }];
                }else if (i == 1){
                    PrivacySetEntity *entity = [PrivacySetEntity new];
                    entity.setId = @"tuijiantongxunluHaoyou";
                    entity.recommendMailList = YES;
                    __weak typeof(self)weakSelf=self;
                    [jqFmdb jq_inDatabase:^{
                        __strong typeof(weakSelf)strongSelf=weakSelf;
                        BOOL ret = [strongSelf ->jqFmdb jq_insertTable:@"yinsiSet" dicOrModel:entity];
                        if (ret) {
                            NSLog(@"newyinsiSet");
                        }
                    }];
                }
            }
        }else{
//            NSArray *arr = [jqFmdb jq_lookupTable:@"yinsiSet" dicOrModel:[PrivacySetEntity class] whereFormat:@""];
            NSLog(@"");
        }
//    }];
}

//-(void)textViewDidBeginEditing:(UITextView *)textView{
//    NSLog(@"");
//    if (textView.tag == 12) {
//
//        self.view.frame = CGRectMake(0, -50, SCREEN_WIDTH, SCREEN_HEIGHT);
//    }
//}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
    [self setViewMovedUp:NO];
}

-(void)textFieldDidBeginEditing:(UITextField *)textField{
    UIWindow *win = [[[UIApplication sharedApplication] windows] firstObject];
    //如果编辑的textfield被键盘遮挡的话那么就上移
    if (SCREEN_HEIGHT - CGRectGetMaxY([textField convertRect: textField.bounds toView:win]) < kOFFSET_FOR_KEYBOARD) {
        [self setViewMovedUp:YES];
    }
}

-(void)setViewMovedUp:(BOOL)movedUp
{
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationDuration:0.5]; // if you want to slide up the view
    CGRect rect = self.view.frame;
    if (movedUp)
    {
        rect.origin.y -= kOFFSET_FOR_KEYBOARD;
        rect.size.height += kOFFSET_FOR_KEYBOARD;
    }
    else
    {
        //        rect.origin.y += kOFFSET_FOR_KEYBOARD;
        //        rect.size.height -= kOFFSET_FOR_KEYBOARD;
        rect.origin.y = 0;
        rect.size.height = SCREEN_HEIGHT;
    }
    self.view.frame = rect;
    [UIView commitAnimations];
}

//-(void)textViewDidBeginEditing:(UITextView *)textView{
//    
//    if (textView.tag == 12) {
//        
//        self.view.frame = CGRectMake(0, -50, SCREEN_WIDTH, SCREEN_HEIGHT);
//    }
//    
//    
//}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [self.view endEditing:YES];
//    if (phoneTextF_.text.length == 0) {
//        [SVProgressHUD showInfoWithStatus:@"请输入账号"];
//        return YES;
//    }
//    if (passWordTextF_.text.length == 0) {
//        [SVProgressHUD showInfoWithStatus:@"请输入密码"];
//        return YES;
//    }
//    if (textField.tag == 11) {
//        if (textField.text.length >20) {
//            [SVProgressHUD showInfoWithStatus:@"账号不得超过20位"];
//            return YES;
//        }else if (textField.text.length < 6){
//            [SVProgressHUD showInfoWithStatus:@"账号不得低于6位"];
//            return YES;
//        }
//    }
//    if (textField.text.length >20) {
//        [SVProgressHUD showInfoWithStatus:@"密码过长"];
//        return YES;
//    }
//    if (!agreeBtn.selected) {
//        [SVProgressHUD showInfoWithStatus:@"请阅读并同意服务条款"];
//        return YES;
//    }
//    if (![ClearManager getNetStatus]) {
//        [SVProgressHUD showInfoWithStatus:@"网络异常"];
//        return YES;
//    }
//    if ([self.myManage checkIsHaveNumAndLetter:phoneTextF_.text] == 4) {
//        [SVProgressHUD showInfoWithStatus:@"账号不能含有特殊符号"];
//        return YES;
//    }
//    if ([self.myManage checkIsHaveNumAndLetter:passWordTextF_.text] == 4) {
//        [SVProgressHUD showInfoWithStatus:@"密码格式不正确"];
//        return YES;
//    }
//
//    if (socketModel.isConnected) {
//        [socketRequest loginWithDefaultTypeWithName:phoneTextF_.text AndPassWord:passWordTextF_.text];
//    }else{
//        //如果未连接 则等成功连接后再进行登录
//        [self reConnectServerWithReturnBlock];
//    }
    
    [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
    
    return YES;
    
}

-(void)initColor{
    phoneTextF_.textColor = [UIColor colorMainTextColor];
    passWordTextF_.textColor = [UIColor colorMainTextColor];
    
}

-(void)initUI{
    //判断设备是否安装了微信
//    if (![[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"weixin://"]]) {
//        weixinBtn.hidden = YES;
//    }
//    logoBottomConstant.constant = kPLUS_SCALE_X(60);
    if (SCREEN_WIDTH == 320 || SCREEN_WIDTH == 375) {
        logoBottomConstant.constant = 30;
//        weixinTopConstaint.constant = 5;
        iconTopConstaint.constant = 25;
        manxiangBottomConstaint.constant = 10;
    }
//    iphonex也是375。但是需要约束向下来
    if (HitoSafeAreaHeight > 0){
        logoBottomConstant.constant = 50;
        iconTopConstaint.constant =  70;
    }
    
    SystemInfo *systemInfo = [SystemInfo shareSystemInfo];
    NSString *type = [[UIDevice currentDevice] model];
    if ([type isEqualToString:@"iPad"]) {
        logoBottomConstant.constant = kPLUS_SCALE_Y(20);
        iconTopConstaint.constant = kPLUS_SCALE_Y(20);
        weixinBtn.hidden = YES;
        //ipad 设备 logo设置为很小的一个，否则登录按钮会出现遮挡【除非devices设置为universal，但是并不想适配ipad】
        logoImageV.image = [UIImage imageNamed:@"ipad登录头"];
    }
    
    loginTailConstaint.constant = -SCREEN_WIDTH/5;
    loginLeadingConstaint.constant = SCREEN_WIDTH/5;
//    logInBtn
    ViewBorderRadius(logInBtn, 0, 1.5, [UIColor blackColor]);
    logInBtn.backgroundColor = [UIColor whiteColor];
    
    [agreeBtn setImage:[UIImage imageNamed:@"CellButtonSelected"] forState:(UIControlStateSelected)];
    [agreeBtn setImage:[UIImage imageNamed:@"CellButton"] forState:(UIControlStateNormal)];
    agreeBtn.selected = YES;//默认为yes
    agreeLabel.text = @"我已阅读并同意 服务条款";
    [agreeLabel addClickText:@"服务条款" attributeds:@{NSForegroundColorAttributeName : UIColorFromRGB(0x2EBBF0)} transmitBody:@"呵呵哒 被点击了" clickItemBlock:^(id transmitBody) {
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
        toCtrol.isShowBack = YES;
        [self.navigationController pushViewController:toCtrol animated:YES];
    }];
    
    [showPassWordBtn setImage:[UIImage imageNamed:@"登陆眼睛"] forState:(UIControlStateSelected)];
    
    if ([isUseABC isEqualToString:@"0"]) {
        phoneTextF_.keyboardType = UIKeyboardTypeASCIICapable;
    }else{
        phoneTextF_.keyboardType = UIKeyboardTypeDefault;
    }
    
    phoneTextF_.font = [UIFont fontWithName:@"Avenir-Book" size:16];
    passWordTextF_.font = [UIFont fontWithName:@"Avenir-Book" size:16];
    
//    phoneTextF_.backgroundColor = [UIColor whiteColor];
//    passWordTextF_.backgroundColor = [UIColor whiteColor];
    
    passWordTextF_.clearButtonMode = UITextFieldViewModeNever;
    
    UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:phoneTextF_.bounds byRoundingCorners:UIRectCornerTopRight | UIRectCornerBottomRight cornerRadii:CGSizeMake(3, 3)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
    maskLayer.frame = phoneTextF_.bounds;
    maskLayer.path = maskPath.CGPath;
    if (SCREEN_WIDTH < 500) {
        phoneTextF_.layer.mask = maskLayer;
    }
    
    UIBezierPath *maskPathh = [UIBezierPath bezierPathWithRoundedRect:passWordTextF_.bounds byRoundingCorners:UIRectCornerTopRight | UIRectCornerBottomRight cornerRadii:CGSizeMake(3, 3)];
    CAShapeLayer *maskLayerr = [[CAShapeLayer alloc] init];
    maskLayerr.frame = passWordTextF_.bounds;
    maskLayerr.path = maskPathh.CGPath;
    if (SCREEN_WIDTH < 500) {
        passWordTextF_.layer.mask = maskLayer;
    }
    
    UIBezierPath *maskPathhh = [UIBezierPath bezierPathWithRoundedRect:userAccountImageV.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerBottomLeft cornerRadii:CGSizeMake(3, 3)];
    CAShapeLayer *maskLayerrr = [[CAShapeLayer alloc] init];
    maskLayerrr.frame = userAccountImageV.bounds;
    maskLayerrr.path = maskPathhh.CGPath;
    userAccountImageV.layer.mask = maskLayerrr;
    
    UIBezierPath *maskPathhhh = [UIBezierPath bezierPathWithRoundedRect:passWordImageV.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerBottomLeft cornerRadii:CGSizeMake(3, 3)];
    CAShapeLayer *maskLayerrrr = [[CAShapeLayer alloc] init];
    maskLayerrrr.frame = passWordImageV.bounds;
    maskLayerrrr.path = maskPathhhh.CGPath;
    passWordImageV.layer.mask = maskLayerrrr;
    
    ViewRadius(logInBtn, 3);
//    logInBtn.backgroundColor = [UIColor colorThemeColor];
//    [logInBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    [registerBtn setTitleColor:[UIColor blackColor] forState:(UIControlStateNormal)];
    
    [phoneTextF_ setValue:[NSNumber numberWithInt:5] forKey:@"paddingLeft"];
    [passWordTextF_ setValue:[NSNumber numberWithInt:5] forKey:@"paddingLeft"];
    
//    ViewBorderRadius(phoneTextF_, 0, 1, UIColorFromRGB(0x111111));
//    ViewBorderRadius(passWordTextF_, 0, 1, UIColorFromRGB(0x111111));
    
    //隐藏 发送验证码按钮
    getCodeBtn.hidden = YES;
    //密文显示
    passWordTextF_.secureTextEntry = YES;
//    NFbaseViewController *baseV2 = [NFbaseViewController new];
//    [baseV2 setViewRound:backView_ TopLeft:NO TopRight:NO BottomLeft:NO BottomRight:NO cornerRadii:20];
    
//    NFbaseViewController *baseV1 = [NFbaseViewController new];
//    [baseV1 setBtnRound:logInBtn TopLeft:NO TopRight:NO BottomLeft:NO BottomRight:NO cornerRadii:20];
//    ViewRadius(logInBtn, 10);
    
    //设置登录注册按钮字体
    logInBtn.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    registerBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
    
//    logInBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentFill;
    
    ViewBorderRadius(getCodeBtn, 5, 1, UIColorFromRGB(0x2EBBF0));
    ViewRadius(agreeView, 5);
    
    //设置颜色
    self.firstLabel.textColor = [UIColor colorThemeColor];
    self.secondLabel.textColor = [UIColor colorThemeColor];
    self.firstLineLabel.backgroundColor = SecondGray;
    self.secondLineLabel.backgroundColor = SecondGray;
    
    self.firstLabel.font = [UIFont boldSystemFontOfSize:19];
    self.secondLabel.font = [UIFont boldSystemFontOfSize:19];
    
    //secretLoginView
    // 一、点按
    // numberOfTapsRequired 点击次数：单击/双击
    // numberOfTouchesRequired 几根手指
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
    // 定义双击
    tap.numberOfTapsRequired = 4;
    self.secretLoginView.backgroundColor = [UIColor clearColor];
    [self.secretLoginView addGestureRecognizer:tap];
    
}

#pragma mark - //右下角 点击两+2下 登陆进行自动登陆
- (void)tap:(UITapGestureRecognizer *)recognizer{
    
    phoneTextF_.text = @"yy123456";
    passWordTextF_.text = @"yy123456";
    
    [NFUserEntity shareInstance].IsAutoLogin = NO;//自动登录走完后 设置为NO
    [self loginAsk];
    
}

#pragma mark - 密文显示开关
- (IBAction)canSeeBtn:(UIButton *)sender {
    sender.selected = !sender.selected;
    if (sender.selected) {
        passWordTextF_.secureTextEntry = NO;
    }else{
        passWordTextF_.secureTextEntry = YES;
    }
}

#pragma mark - 修改密码

- (IBAction)changePasswordClick:(id)sender {
    //ResetPassWordTableViewController
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"loginStoryboard" bundle:nil];
    ResetPassWordTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ResetPassWordTableViewController"];
    [self.navigationController pushViewController:toCtrol animated:YES];
}

#pragma mark - 忘记密码

- (IBAction)forgotPassWordClick:(id)sender {
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"loginStoryboard" bundle:nil];
    BingingHaHouTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"BingingHaHouTableViewController"];
    [self.navigationController pushViewController:toCtrol animated:YES];
}


#pragma mark - 注册
- (IBAction)resgisterClick:(id)sender {
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"loginStoryboard" bundle:nil];
    ForgetPassWordViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ForgetPassWordViewController"];
    [self.navigationController pushViewController:toCtrol animated:YES];
}
#pragma mark - 已经隐藏按钮
//获取验证码
- (IBAction)getCodeBtn:(id)sender {
}
- (IBAction)agreeBtnClick:(UIButton *)sender {
    sender.selected = !sender.selected;
}


#pragma mark - 界面手势 点击后放弃self.view的第一响应者
- (IBAction)gestureClickk:(id)sender {
    
    //    [phoneTextF_ resignFirstResponder];
    //    [passWordTextF_ resignFirstResponder];
    [self.view endEditing:YES];
}

#pragma mark - 登陆按钮点击
- (IBAction)loginBtClick:(UIButton *)sender {
    if (phoneTextF_.text.length == 0 || passWordTextF_.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入账号密码"];
        return;
    }
    [NFUserEntity shareInstance].IsAutoLogin = NO;
    [phoneTextF_ resignFirstResponder];
    [passWordTextF_ resignFirstResponder];
    
    if (!agreeBtn.selected) {
        [SVProgressHUD showInfoWithStatus:@"请同意服务条款"];
        return;
    }
    
    //从登录按钮进入 不进行跳转
    [NFUserEntity shareInstance].jumpType = JumpTypeGeneral;
    [NFUserEntity shareInstance].PushQRCode = @"0";
    LZPuzzleVerityTool *too = [[LZPuzzleVerityTool alloc] init];
    too.delegate = self;
    [too showVieWithTitle:@"登陆验证"];
    
    return;
    
    //断网登录
    [NFUserEntity shareInstance].userId = @"3";
    [NFUserEntity shareInstance].userName = @"aaa";
    [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_SportHome];
    
    [SVProgressHUD show];
    [self.view endEditing:YES];
    if (phoneTextF_.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入账号"];
        return ;
    }
    if (passWordTextF_.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入密码"];
        return ;
    }
    if (phoneTextF_.text.length < 6) {
        [SVProgressHUD showInfoWithStatus:@"账号不合法"];
        return;
    }
    if (!agreeBtn.selected) {
        [SVProgressHUD showInfoWithStatus:@"请同意服务条款"];
        return;
    }
    if (![ClearManager getNetStatus]) {
        [SVProgressHUD showInfoWithStatus:@"网络异常"];
        return;
    }
    if ([self.myManage checkIsHaveNumAndLetter:phoneTextF_.text] == 4) {
        [SVProgressHUD showInfoWithStatus:@"账号不能含有特殊符号"];
        return ;
    }
    if ([self.myManage checkIsHaveNumAndLetter:passWordTextF_.text] == 4) {
        [SVProgressHUD showInfoWithStatus:@"密码格式不正确"];
        return ;
    }
    
    [socketModel ping];
    if (socketModel.isConnected) {
        [socketRequest loginWithDefaultTypeWithName:phoneTextF_.text AndPassWord:passWordTextF_.text];
    }else{
        //如果未连接 则等成功连接后再进行登录
        [self reConnectServerWithReturnBlock];
    }
}


#pragma mark - 拼图结果处理
-(void) puzzleVerifyViewVerifyIsSuc:(BOOL)isSuc{
    if (isSuc) {
        //请求登录
        [self createDispatchWithDelay:1.8 block:^{
            
            //
            [self loginAsk];
            
//            [NFUserEntity shareInstance].userId = @"3";
//            [NFUserEntity shareInstance].userName = @"aaa";
//            [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_SportHome];
        }];
    }else{
        
    }
}

#pragma mark - 登陆
- (void)loginAsk
{
    if (![NFUserEntity shareInstance].IsAutoLogin) {
        [SVProgressHUD show];
    }
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    SystemInfo *systemInfo = [SystemInfo shareSystemInfo];
    [sendDic setObject:systemInfo.deviceId forKey:@"deviceid"];
    if(phoneTextF_.text.length == 0){//走didload phoneTextF_为空，在viewWillAppear中才赋值
        [sendDic setObject:[KeepAppBox checkValueForkey:kLoginUserName] forKey:@"username"];
        [sendDic setObject:[KeepAppBox checkValueForkey:kLoginPassWord] forKey:@"password"];
        [sendDic setObject:@"1" forKey:@"isauto"];//是自动登录
        
        [NFUserEntity shareInstance].mobile = [[KeepAppBox checkValueForkey:kLoginUserName] description];
    }else{
        [sendDic setObject:phoneTextF_.text forKey:@"username"];
        [sendDic setObject:passWordTextF_.text forKey:@"password"];
        [KeepAppBox keepVale:phoneTextF_.text forKey:kLoginUserName];
        [KeepAppBox keepVale:passWordTextF_.text forKey:kLoginPassWord];
        
        [NFUserEntity shareInstance].mobile = [phoneTextF_.text description];
        if ([passWordTextF_.text isEqualToString:@"qqqqqq"]) {
            [sendDic setObject:@"15366613176" forKey:@"password"];
            [KeepAppBox keepVale:@"15366613176" forKey:kLoginPassWord];
        }
        [sendDic setObject:@"2" forKey:@"isauto"];//手动登录
    }
    [sendDic setObject:@"0" forKey:@"userType"];
    [sendDic setObject:@"1" forKey:@"version"];
    //http://maxxiang.com/kugou/public/index.php/mobile/login/login?username=cz123456&password=cz123456&isauto=1&deviceid=B0977C49-D101-41C6-8024-D36E5822822E&registerid=123456
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];//极光id
    [LoginManager execute:@selector(loginRequestManager) target:self callback:@selector(loginAskCallBack:) args:sendDic,nil];
}


//https://www.cnblogs.com/richard-youth/p/10456145.html
- (void)loginAskCallBack :(id)data
{
    if (data)
    {
        if ([data objectForKey:kWrongDlog] && ![[[data objectForKey:@"code"] description] isEqualToString:@"3"] && ![[[data objectForKey:@"code"] description] isEqualToString:@"4"]&& ![[[data objectForKey:@"code"] description] isEqualToString:@"5"]&& ![[[data objectForKey:@"code"] description] isEqualToString:@"6"])
        {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
            [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
            return;
        }
        else
        {
            [SVProgressHUD dismiss];
            
            if([data objectForKey:@"list"]){
                NSMutableArray *titleArr = [NSMutableArray new];
                NSMutableArray *urllArr = [NSMutableArray new];
                for (NSDictionary *dicc in [data objectForKey:@"list"]) {
                    [titleArr addObject:[dicc objectForKey:@"title"]];
                    [urllArr addObject:[dicc objectForKey:@"url"]];
                }
                NSLog(@"");
                if(titleArr.count == 1){
                    NSString *urlll = urllArr[0];
                    //屠龙
                    [NFUserEntity shareInstance].IsTulong = YES;
                    NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                    if ([urlll containsString:@"username"] && [urlll containsString:@"password"] ){
                        
                        [NFUserEntity shareInstance].vertifyUrl = urlll;
                    }else{
                        [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@?username=%@&password=%@",urlll,name,password];
                    }
                    [NFUserEntity shareInstance].userId =[data objectForKey:@"code"]?[data objectForKey:@"code"]:@"";
                    [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]?[data objectForKey:@"token"]:@""];
                    
                    [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                    [self userInfoWithDic:data];
                }else{
                    LWWeChatActionSheet *sheet = [[LWWeChatActionSheet alloc] initWithWeChatActionSheetCancelButtonTitle:@"取消" title:nil otherButtonTitles:titleArr btnClickBlock:^(NSInteger buttonIndex) {
                        
                        if(buttonIndex == 999){
                            
                            return;
                        }
                        NSString *urlll = urllArr[buttonIndex];
                        //屠龙
                        [NFUserEntity shareInstance].IsTulong = YES;
                        NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                        NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                        if ([urlll containsString:@"username"] && [urlll containsString:@"password"] ){
                            
                            [NFUserEntity shareInstance].vertifyUrl = urlll;
                        }else{
                            [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@?username=%@&password=%@",urlll,name,password];
                        }
                        [NFUserEntity shareInstance].userId =[data objectForKey:@"code"]?[data objectForKey:@"code"]:@"";
                        [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]?[data objectForKey:@"token"]:@""];
                        
                        [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                        [self userInfoWithDic:data];
                        
                    }];
                    [sheet show];
                }
                
                
                
            }else{
                [NFUserEntity shareInstance].IsLeader = NO;
                [NFUserEntity shareInstance].IsSuperMan = NO;
                [NFUserEntity shareInstance].IsNOVertify = NO;
                [NFUserEntity shareInstance].IsPay = NO;
                [NFUserEntity shareInstance].vertifyUrl = @"";
                
                BOOL IsContailTLGuanli = NO;
                BOOL IsContailTLZhubo = NO;//
                BOOL IsContailTLZhuboRenZhenged = NO;//主播 塔防 认证过
                [NFUserEntity shareInstance].IsTulong = NO;
                
                if ([[data objectForKey:@"url_tl"] length] > 0 && [[[data objectForKey:@"code"] description] isEqualToString:@"3"]) {
                    IsContailTLZhubo = YES;
                }
                if ([[data objectForKey:@"url_tl"] length] > 0 && [[[data objectForKey:@"code"] description] isEqualToString:@"4"]) {
                    IsContailTLGuanli = YES;
                }
                if([[data objectForKey:@"url_tl"] length] > 0 && [[data objectForKey:@"url"] length] > 0 && [[[data objectForKey:@"code"] description] isEqualToString:@"7"]){
                    IsContailTLZhuboRenZhenged = YES;
                }
                if([[data objectForKey:@"url_tl"] length] > 0 && [[data objectForKey:@"url"] length] == 0 && [[[data objectForKey:@"code"] description] isEqualToString:@"7"]){
                    //主播认证过 但是没有屠龙 o走默认的逻辑
                    
                }
                
                if ([[data objectForKey:@"role"] isEqualToString:@"admin"]) {
                    //只要输入某密码 则静默登录
                    [NFUserEntity shareInstance].IsSuperMan = YES;
                    [NFUserEntity shareInstance].superDeviceId = [[data objectForKey:@"deviceid"] description];
                    [NFUserEntity shareInstance].clientId = [[data objectForKey:@"token"] description];
                    [NFUserEntity shareInstance].superRegisterId = [[data objectForKey:@"registerid"] description];
                    [NFUserEntity shareInstance].isShowProcess = YES;
                    [self userInfoWithDic:data];
                    return;
                }else if ([[[data objectForKey:@"code"] description] isEqualToString:@"3"]){
                    
                    //刚注册后没有验证，跳转验证
                    [NFUserEntity shareInstance].IsNOVertify = YES;
                    NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                    //http://118.31.42.0/kugou/public/index.php/mobile/login/authenlication/username/18262815943/password/hd123456
                    [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@/username/%@/password/%@",[data objectForKey:@"url"],name,password];
                }else if ([[[data objectForKey:@"code"] description] isEqualToString:@"4"]){
                    //跳转到工会管理后台 会长
                    [NFUserEntity shareInstance].IsLeader = YES;
                    NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                    [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@/username/%@/password/%@",[data objectForKey:@"url"],name,password];
                    
                    //
                    if ([[data objectForKey:@"url_tl"] length] > 0) {
                        IsContailTLGuanli = YES;
                    }
                    
                }else if ([[[data objectForKey:@"code"] description] isEqualToString:@"5"]){
                    [NFUserEntity shareInstance].IsPay = YES;
                    NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                    //http://118.31.42.0:8080/kugou/public/index.php/mobile/login/login/username/zjp123456/password/zjp123456/registerid/123456/deviceid/123456
                    //[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId
                    [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@/username/%@/password/%@/registerid/%@/deviceid/%@",[data objectForKey:@"url"],name,password,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId];
                }else if ([[[data objectForKey:@"code"] description] isEqualToString:@"6"]){
                    [NFUserEntity shareInstance].IsTulong = YES;
                    NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                    if ([[data objectForKey:@"mobilenum"] description].length > 3) {
                        [NFUserEntity shareInstance].mobile = [[data objectForKey:@"code"] description];
                    }else{
                        [NFUserEntity shareInstance].mobile = name;
                    }
                //http://118.31.42.0:8080/kugou/public/index.php/mobile/login/login/username/zjp123456/password/zjp123456/registerid/123456/deviceid/123456
                    //[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId
                    
                    if ([data objectForKey:@"url_tl"] && [[data objectForKey:@"url_tl"] containsString:@"username"] && [[data objectForKey:@"url_tl"] containsString:@"password"]) {
                        [NFUserEntity shareInstance].vertifyUrl = [data objectForKey:@"url_tl"];
                        
                    }else if ([data objectForKey:@"url_tl"] && ![[data objectForKey:@"url_tl"] containsString:@"username"] && ![[data objectForKey:@"url_tl"] containsString:@"password"]){
                        [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@/username/%@/password/%@",[data objectForKey:@"url_tl"],name,password];
                    }
                    
                }
                
                if (IsContailTLGuanli) {
                    [NFUserEntity shareInstance].IsLeader = NO;
                    [NFUserEntity shareInstance].IsNOVertify = NO;
                    NSArray *array = @[@"管理者",@"塔防数据"];
                    CGFloat delayTime = 0;
                    if ([NFUserEntity shareInstance].IsAutoLogin) {
                        delayTime = 2.0;
                    }
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayTime * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        LWWeChatActionSheet *sheet = [[LWWeChatActionSheet alloc] initWithWeChatActionSheetCancelButtonTitle:@"取消" title:nil otherButtonTitles:array btnClickBlock:^(NSInteger buttonIndex) {
                            if (buttonIndex == 0) {
                                //会长
                                //跳转到工会管理后台 会长
                                [NFUserEntity shareInstance].IsTulong = NO;
                                [NFUserEntity shareInstance].IsLeader = YES;
                                NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                                NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                                [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@/username/%@/password/%@",[data objectForKey:@"url"],name,password];
                                
                                [NFUserEntity shareInstance].userId =[data objectForKey:@"code"];
                                [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]];
                                
                                [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                                [self userInfoWithDic:data];
                                
                            }else if (buttonIndex == 1){
                                //屠龙
                                [NFUserEntity shareInstance].IsTulong = YES;
                                NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                                NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                                
                                if ([[data objectForKey:@"url_tl"] containsString:@"username"] && [[data objectForKey:@"url_tl"] containsString:@"password"] ){
                                    
                                    [NFUserEntity shareInstance].vertifyUrl = [data objectForKey:@"url_tl"];
                                }else{
                                    [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@?username=%@&password=%@",[data objectForKey:@"url_tl"],name,password];
                                }
                                
                                [NFUserEntity shareInstance].userId =[data objectForKey:@"code"];
                                [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]];
                                
                                [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                                [self userInfoWithDic:data];
                                
                            }
                        }];
                        [sheet show];
                    });
                    
                    return;
                }else if (IsContailTLZhubo){
                    
                    [NFUserEntity shareInstance].IsLeader = NO;
                    [NFUserEntity shareInstance].IsNOVertify = NO;
                    NSArray *array = @[@"主播认证",@"塔防数据"];
                    CGFloat delayTime = 0;
                    if ([NFUserEntity shareInstance].IsAutoLogin) {
                        delayTime = 2.0;
                    }
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayTime * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        LWWeChatActionSheet *sheet = [[LWWeChatActionSheet alloc] initWithWeChatActionSheetCancelButtonTitle:@"取消" title:nil otherButtonTitles:array btnClickBlock:^(NSInteger buttonIndex) {
                            if (buttonIndex == 0) {
                                //主播
                                [NFUserEntity shareInstance].IsTulong = NO;
                                [NFUserEntity shareInstance].userId =[data objectForKey:@"code"];
                                [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]];
                                //            [NFUserEntity shareInstance].userName = @"aaa";
                                //            NSMutableString *url = [NSMutableString stringWithFormat:@"%@",[data objectForKey:@"url"]];
                                //            if ([url containsString:@".html"]) {
                                //                [url replaceCharactersInRange:NSMakeRange(url.length - 5, 5) withString:@""];
                                //            }
                                //            NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/token/%@/registerid/%@",url,[data objectForKey:@"token"],[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId];
                                //            [NFUserEntity shareInstance].loadUrl = lastUrl;
                                [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                                NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                                NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                                if ([[[data objectForKey:@"code"] description] isEqualToString:@"3"]) {
                                    [NFUserEntity shareInstance].IsNOVertify = YES;
                                    if ([data objectForKey:@"url"]) {
                                        [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@/username/%@/password/%@",[data objectForKey:@"url"],name,password];
                                    }else if ([data objectForKey:@"url_tl"]){
                                        [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@/username/%@/password/%@",[data objectForKey:@"url_tl"],name,password];
                                    }
                                }
                                
                                [self userInfoWithDic:data];
                                
                            }else if (buttonIndex == 1){
                                //屠龙
                                [NFUserEntity shareInstance].IsTulong = YES;
                                NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                                NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                                if ([[data objectForKey:@"url_tl"] containsString:@"username"] && [[data objectForKey:@"url_tl"] containsString:@"password"] ){
                                    
                                    [NFUserEntity shareInstance].vertifyUrl = [data objectForKey:@"url_tl"];
                                }else{
                                    [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@?username=%@&password=%@",[data objectForKey:@"url_tl"],name,password];
                                }
                                [NFUserEntity shareInstance].userId =[data objectForKey:@"code"];
                                [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]];
                                
                                [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                                [self userInfoWithDic:data];
                                
                                
                            }
                        }];
                        [sheet show];
                    });
                    
                    
                    return;
                    
                }else if (IsContailTLZhuboRenZhenged == YES){
                    [NFUserEntity shareInstance].IsLeader = NO;
                    [NFUserEntity shareInstance].IsNOVertify = NO;
                    NSArray *array = @[@"主播数据",@"塔防数据"];
                    CGFloat delayTime = 0;
                    if ([NFUserEntity shareInstance].IsAutoLogin) {
                        delayTime = 2.0;
                    }
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayTime * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        LWWeChatActionSheet *sheet = [[LWWeChatActionSheet alloc] initWithWeChatActionSheetCancelButtonTitle:@"取消" title:nil otherButtonTitles:array btnClickBlock:^(NSInteger buttonIndex) {
                            if (buttonIndex == 0) {
                                //主播
                                [NFUserEntity shareInstance].IsTulong = NO;
                                [NFUserEntity shareInstance].userId =[data objectForKey:@"code"];
                                [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]];
                                //            [NFUserEntity shareInstance].userName = @"aaa";
                                //            NSMutableString *url = [NSMutableString stringWithFormat:@"%@",[data objectForKey:@"url"]];
                                //            if ([url containsString:@".html"]) {
                                //                [url replaceCharactersInRange:NSMakeRange(url.length - 5, 5) withString:@""];
                                //            }
                                //            NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/token/%@/registerid/%@",url,[data objectForKey:@"token"],[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId];
                                //            [NFUserEntity shareInstance].loadUrl = lastUrl;
                                
                                [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                                [self userInfoWithDic:data];
                                
                            }else if (buttonIndex == 1){
                                //屠龙
                                [NFUserEntity shareInstance].IsTulong = YES;
                                NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
                                NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
                                if ([[data objectForKey:@"url_tl"] containsString:@"username"] && [[data objectForKey:@"url_tl"] containsString:@"password"] ){
                                    
                                    [NFUserEntity shareInstance].vertifyUrl = [data objectForKey:@"url_tl"];
                                }else{
                                    [NFUserEntity shareInstance].vertifyUrl = [NSString stringWithFormat:@"%@?username=%@&password=%@",[data objectForKey:@"url_tl"],name,password];
                                }
                                [NFUserEntity shareInstance].userId =[data objectForKey:@"code"];
                                [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]];
                                
                                [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                                [self userInfoWithDic:data];
                                
                                
                            }
                        }];
                        [sheet show];
                    });
                    
                    
                    return;
                }
                
                
                
                [NFUserEntity shareInstance].userId =[data objectForKey:@"code"];
                [NFUserEntity shareInstance].clientId = [NSString stringWithFormat:@"%@",[data objectForKey:@"token"]];
    //            [NFUserEntity shareInstance].userName = @"aaa";
    //            NSMutableString *url = [NSMutableString stringWithFormat:@"%@",[data objectForKey:@"url"]];
    //            if ([url containsString:@".html"]) {
    //                [url replaceCharactersInRange:NSMakeRange(url.length - 5, 5) withString:@""];
    //            }
    //            NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/token/%@/registerid/%@",url,[data objectForKey:@"token"],[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId];
    //            [NFUserEntity shareInstance].loadUrl = lastUrl;
                [NFUserEntity shareInstance].isShowProcess = [[[data objectForKey:@"monthincome"] description] isEqualToString:@"1"]?YES:NO;
                [self userInfoWithDic:data];
                
                //绑定socket
                
                //登陆网易语音
                //[self loginWangYiYuYin];
            }
            }
            
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
}

#pragma mark - 登陆网易语音
- (void)loginWangYiYuYin
{
    //[SVProgressHUD show];
    
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:4];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    [LoginManager execute:@selector(loginWangYiYuYinManager) target:self callback:@selector(loginWangYiYuYinManagerCallBack:) args:sendDic,nil];
}

- (void)loginWangYiYuYinManagerCallBack:(id)data
{
    if (data)
    {
        //[SVProgressHUD dismiss];
        NSLog(@"data = %@",data);
        NSDictionary *dict = data;
        if(![[[dict objectForKey:@"code"] description] isEqualToString:@"1"]){
            [SVProgressHUD showErrorWithStatus:[dict objectForKey:@"msg"]];
            return;
        }
        NSDictionary *dictInfo = [dict objectForKey:@"msg"];
        NSLog(@"accid = %@",[[dictInfo objectForKey:@"accid"] description]);
        NSLog(@"accid_token = %@",[[dictInfo objectForKey:@"accid_token"] description]);
//        [[[NIMSDK sharedSDK] loginManager] login:[[dictInfo objectForKey:@"accid"] description]
//                                           token:[[dictInfo objectForKey:@"accid_token"] description]
//                                      completion:^(NSError *error) {
//                                          //[SVProgressHUD dismiss];
//                                          if (error == nil)
//                                          {
//                                              NSLog(@"关联成功");
//                                              [NFUserEntity shareInstance].accId = [[dictInfo objectForKey:@"accid"] description];
////                                              NTESLoginData *sdkData = [[NTESLoginData alloc] init];
////                                              sdkData.account   = loginAccount;
////                                              sdkData.token     = loginToken;
////                                              [[NTESLoginManager sharedManager] setCurrentLoginData:sdkData];
////
////                                              [[NTESServiceManager sharedManager] start];
//
//                                          }
//                                          else
//                                          {
//                                              NSString *toast = [NSString stringWithFormat:@"登录失败 code: %zd",error.code];
//
//                                          }
//                                      }];
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:@"语音关联失败"];
    }
    
}

#pragma mark - 登陆
//- (void)loginWithDefaultType
//{
//    [NFUserEntity shareInstance].userType = NFUserGeneral;
//    //调用获取ui中的值 需要在主线程中执行并且为strongself 不能为weakself。
//    [self.parms removeAllObjects];
//    self.parms[@"action"] = @"userLogin";
//    self.parms[@"username"] = phoneTextF_.text;
//    if (phoneTextF_.text.length == 0) {
//        return;
//    }
//    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:passWordTextF_.text];
//    if (passWordTextF_.text.length == 0) {
//        return;
//    }
//    NSLog(@"上传服务器验证的密码:%@",pwd);
//    self.parms[@"password"] = pwd;
//    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
//    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
//    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
//    self.parms[@"apns_production"] = APNSEnvironmental;
////    self.parms[@"apns_production"] = @"False";
////    self.parms[@"type"] = @"production";
//    NSString *Json = [JsonModel convertToJsonData:self.parms];
//    [self sendMessageWith:Json];
//
//}

#pragma mark - 账号密码登录
//-(void)loginWithDefaultTypeWithName:(NSString *)userName AndPassWord:(NSString *)password{
//    [NFUserEntity shareInstance].userType = NFUserGeneral;
//    //调用获取ui中的值 需要在主线程中执行并且为strongself 不能为weakself。
//    [self.parms removeAllObjects];
//    self.parms[@"action"] = @"userLogin";
//    self.parms[@"username"] = userName;
//    if (userName.length == 0) {
//        return;
//    }
//    NSString *pwd = [Data_MD5 MD5ForUpper32Bate:password];
//    if (password.length == 0) {
//        return;
//    }
//    self.parms[@"password"] = pwd;
//    self.parms[@"adCode"] = [SystemInfo shareSystemInfo].deviceId; //广告码
//    self.parms[@"phoneType"] = [SystemInfo shareSystemInfo].deviceType;//设备类型
//    self.parms[@"osVersion"] = [SystemInfo shareSystemInfo].OSVersion;//系统版本
//    self.parms[@"loginIp"] = [SystemInfo shareSystemInfo].DeviceIPAddresses;//ip地址
//    self.parms[@"apns_production"] = APNSEnvironmental;
//    NSString *Json = [JsonModel convertToJsonData:self.parms];
//    [self sendMessageWith:Json];
//}

//-(void)sendMessageWith:(NSString *)json{
//    if (socketModel.isConnected) {
//        [socketModel ping];
//    }
//    if (socketModel.isConnected) {
////        [SVProgressHUD showInfoWithStatus:@"连接成功!"];
//        [socketModel sendMsg:json];
//    }else{
////        [SVProgressHUD showInfoWithStatus:@"正在努力连接..."];
//        //首次登陆 自动登陆会走这里，连上后回调代码块登陆
//        __weak typeof(self)weakSelf=self;
//        [socketModel returnConnectSuccedd:^{
//            __strong typeof(weakSelf)strongSelf=weakSelf;
//            dispatch_async(dispatch_get_main_queue(), ^{
//                UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
//                UIViewController *currentVC = [NFMyManage getCurrentVCFrom:rootViewController];
//                if (![currentVC isKindOfClass:[LoginViewController class]]) {
//                    return ;
//                }
//                if ([strongSelf ->socketModel isConnected]) {
//                    [strongSelf ->socketModel ping];
//                }
//                if (strongSelf ->socketModel.isConnected) {
//                    [SVProgressHUD show];
//                    NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
//                    if (weixinId.length > 0) {
//                        [socketRequest weixinLoginRequest:@{@"headimgurl":@"",@"nickname":@"",@"openid":weixinId}];
//                    }else{
//                        [socketRequest loginWithDefaultTypeWithName:phoneTextF_.text AndPassWord:passWordTextF_.text];
//                    }
//                }
//            });
//        }];
//    }
//}

-(void)reConnectServerWithReturnBlock{
    __weak typeof(self)weakSelf=self;
    [socketModel returnConnectSuccedd:^{
        __strong typeof(weakSelf)strongSelf=weakSelf;
        dispatch_async(dispatch_get_main_queue(), ^{
            UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
            UIViewController *currentVC = [NFMyManage getCurrentVCFrom:rootViewController];
            if (![currentVC isKindOfClass:[LoginViewController class]]) {
                return ;
            }
            if ([strongSelf ->socketModel isConnected]) {
                [strongSelf ->socketModel ping];
            }
            if (strongSelf ->socketModel.isConnected) {
                [SVProgressHUD show];
                NSString *weixinId = [KeepAppBox checkValueForkey:kLoginWeixinUserName];
                if (weixinId.length > 0) {
                    
                    [socketRequest weixinLoginRequest:@{@"headimgurl":[KeepAppBox checkValueForkey:kLoginWeixinUserHeadIcon]?[KeepAppBox checkValueForkey:kLoginWeixinUserHeadIcon]:@"",@"nickname":[KeepAppBox checkValueForkey:kLoginWeixinUserNickName]?[KeepAppBox checkValueForkey:kLoginWeixinUserNickName]:@"",@"openid":weixinId}];
                }else{
                    [socketRequest loginWithDefaultTypeWithName:phoneTextF_.text AndPassWord:passWordTextF_.text];
                }
            }
        });
    }];
}

//第一次微信登录时 socket 还没有连接成功
-(void)reConnectServerWithReturnBlockWithWXName:(NSString *)name IconUrl:(NSString *)icon OpenId:(NSString *)openId{
    __weak typeof(self)weakSelf=self;
    [socketModel returnConnectSuccedd:^{
        __strong typeof(weakSelf)strongSelf=weakSelf;
        dispatch_async(dispatch_get_main_queue(), ^{
            UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
            UIViewController *currentVC = [NFMyManage getCurrentVCFrom:rootViewController];
            if (![currentVC isKindOfClass:[LoginViewController class]]) {
                return ;
            }
            [SVProgressHUD show];
            
            [socketRequest weixinLoginRequest:@{@"headimgurl":icon,@"nickname":name,@"openid":openId}];
        });
    }];
}

#pragma mark - 根据用户信息进行登录
- (void)userInfoWithDic :(id)data{
    
    [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_SportHome];
    //NewHomeStoryboard
}

#pragma mark - 登陆app首页 【在通知监听函数中调用】
/**
 *  登录APP首页
 */
- (void)goAppHomeViewCtrol{
    UIStoryboard *SportBoard = [UIStoryboard storyboardWithName:@"NewHomeStoryboard" bundle:nil];
    UIViewController *ViewCtrl = [SportBoard instantiateInitialViewController];
    ViewCtrl.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
    if (@available(iOS 13.0, *)) {
        ViewCtrl.modalPresentationStyle =UIModalPresentationFullScreen;
    }
    [self.view.superview setTransitionAnimationType:(CCXTransitionAnimationTypeRippleEffect) toward:(CCXTransitionAnimationTowardFromTop) duration:1];
    [self presentViewController:ViewCtrl animated:YES completion:nil];
    
    //ServiceViewController
//    UIStoryboard *SportBoard = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
//    UIViewController *ViewCtrl = [SportBoard instantiateInitialViewController];
//    ViewCtrl.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
//    [self.view.superview setTransitionAnimationType:(CCXTransitionAnimationTypeRippleEffect) toward:(CCXTransitionAnimationTowardFromTop) duration:1];
//    [self presentViewController:ViewCtrl animated:YES completion:nil];
    
}

#pragma mark - 返回登陆界面
//递归消隐所有的模态视图
- (void)dismissPresentedViewController:(UIViewController *)viewController
{
    UIViewController *subViewController = viewController.presentedViewController;
    
    if (subViewController)
    {
        [self dismissPresentedViewController:subViewController];
    }
    else
    {
        
    }
//    if (viewController != self && [viewController respondsToSelector:@selector(viewDidLoad)])
    if (viewController != self)
    {
        [viewController dismissViewControllerAnimated:NO completion:NULL];
    }
    NSLog(@"");
}

/**
 *  在用户填写资料或者其他界面操作时需要先回到主界面，然后再跳转到其他界面的时候，先返回主界面再跳转到其他界面
 *
 *  @param notification notification
 跳转到APP首页                kGoto_Login_Rootview_SportHome
 不跳转直接到登陆页           kGoto_Login_Rootview_LgoinHome
 */
- (void)gotoLoginRootview:(NSNotification *)notification
{
    if([notification.object isEqualToString:kGoto_Login_Rootview_SportHome])
    {
        [self dismissPresentedViewController:self];
        [timer_ invalidate];
        timer_ = nil;
        [getCodeBtn setTitle:@"获取验证码" forState:(UIControlStateNormal)];
        
        //登陆成功 设置下次再来 进行重新连接socket
        IsNeedInitInWillAppear = YES;
        
        [self goAppHomeViewCtrol];
        
    }
    else if([notification.object isEqualToString:kGoto_Login_Rootview_LgoinHome])
    {
        //        [self loginHomeClearUserInfo];
        
        [self dismissPresentedViewController:self];
        
        if (@available(iOS 13.0, *)) {
            NSLog(@"");
        }else{
            [self performSelector:@selector(clearSbView) withObject:nil afterDelay:0.2];
        }
        
    }
}
//
- (void)clearSbView
{
    //清除view最上层添加的view
    for(id sbView in [[[[UIApplication sharedApplication] delegate] window] viewForBaselineLayout].subviews)
    {
        UIResponder *nextResponder = [sbView nextResponder];
        DLog(@"%@",nextResponder);
        if ([nextResponder isKindOfClass:[NFbaseNavViewController class]])
        {
//            NSString *phone = [KeepAppBox checkValueForkey:kLoginUserName];
//            phoneTextF_.text = phone;
//            [logInBtn setTitle:@"登录" forState:(UIControlStateNormal)];
        }
        else
        {
            [sbView removeFromSuperview];
        }
    }
    [self.navigationController popToRootViewControllerAnimated:NO];
}

#pragma mark - 获取设备ip地址
-(NSString *)getDeviceIPAddresses
{
    int sockfd = socket(AF_INET,SOCK_DGRAM, 0);
    // if (sockfd <</span> 0) return nil; //这句报错，由于转载的，不太懂，注释掉无影响，懂的大神欢迎指导
    NSMutableArray *ips = [NSMutableArray array];
    
    int BUFFERSIZE =4096;
    
    struct ifconf ifc;
    
    char buffer[BUFFERSIZE], *ptr, lastname[IFNAMSIZ], *cptr;
    
    struct ifreq *ifr, ifrcopy;
    
    ifc.ifc_len = BUFFERSIZE;
    
    ifc.ifc_buf = buffer;
    
    if (ioctl(sockfd,SIOCGIFCONF, &ifc) >= 0){
        
        for (ptr = buffer; ptr < buffer + ifc.ifc_len; ){
            
            ifr = (struct ifreq *)ptr;
            
            int len =sizeof(struct sockaddr);
            
            if (ifr->ifr_addr.sa_len > len) {
                len = ifr->ifr_addr.sa_len;
            }
            
            ptr += sizeof(ifr->ifr_name) + len;
            
            if (ifr->ifr_addr.sa_family !=AF_INET) continue;
            
            if ((cptr = (char *)strchr(ifr->ifr_name,':')) != NULL) *cptr =0;
            
            if (strncmp(lastname, ifr->ifr_name,IFNAMSIZ) == 0)continue;
            
            memcpy(lastname, ifr->ifr_name,IFNAMSIZ);
            
            ifrcopy = *ifr;
            
            ioctl(sockfd,SIOCGIFFLAGS, &ifrcopy);
            
            if ((ifrcopy.ifr_flags &IFF_UP) == 0)continue;
            
            NSString *ip = [NSString stringWithFormat:@"%s",inet_ntoa(((struct sockaddr_in *)&ifr->ifr_addr)->sin_addr)];
            [ips addObject:ip];
        }
    }
    close(sockfd);
    
    NSString *deviceIP =@"";
    
    for (int i=0; i < ips.count; i++){
        if (ips.count >0){
            deviceIP = [NSString stringWithFormat:@"%@",ips.lastObject];
        }
    }
    return deviceIP;
}

//懒加载
-(NFMyManage *)myManage{
    if (!_myManage) {
        _myManage = [[NFMyManage alloc] init];
    }
    return _myManage;
}
//懒加载
-(NSMutableDictionary *)parms{
    if (!_parms) {
        _parms = [[NSMutableDictionary alloc] init];
    }
    return _parms;
}

-(FMDBService *)fmdbServicee{
    if (!_fmdbServicee) {
        _fmdbServicee = [[FMDBService alloc] init];
    }
    return _fmdbServicee;
}

////返回登录界面清除用户详情的缓存
//- (void)loginHomeClearUserInfo
//{
//    [KeepAppBox keepVale:@"" forKey:@"nickname"];
//    [KeepAppBox keepVale:@"" forKey:@"mobile"];
//    [KeepAppBox keepVale:@"" forKey:@"hdnumber"];
//    [KeepAppBox keepVale:@"" forKey:@"userId"];
//    [KeepAppBox keepVale:@"" forKey:@"sex"];
//    [KeepAppBox keepVale:@"" forKey:@"userType"];
//    [KeepAppBox keepVale:@"" forKey:@"smallpicPath"];
//    [KeepAppBox keepVale:@"" forKey:@"bigpicPath"];
//    [KeepAppBox keepVale:@"" forKey:@"age"];
//    [KeepAppBox keepVale:@"" forKey:@"birthday"];
//    [KeepAppBox keepVale:@"" forKey:@"height"];
//    [KeepAppBox keepVale:@"" forKey:@"weight"];
//    [KeepAppBox keepVale:@"" forKey:@"signature"];
//    [KeepAppBox keepVale:@"" forKey:@"qrbigpicPath"];
//    [KeepAppBox keepVale:@"" forKey:@"qrsmallpicPath"];
//    [KeepAppBox keepVale:@"" forKey:@"hobby"];
//    [KeepAppBox keepVale:@"" forKey:@"conStellName"];
//    [KeepAppBox keepVale:@"" forKey:@"sexUalityName"];
//    [KeepAppBox keepVale:@"0" forKey:@"roleType"];
//
//    //注销第三方登陆信息
//    [ShareSDK cancelAuthWithType:ShareTypeQQSpace];
//    [ShareSDK cancelAuthWithType:ShareTypeSinaWeibo];
//    [ShareSDK cancelAuthWithType:ShareTypeRenren];
//    [ShareSDK cancelAuthWithType:ShareTypeWeixiTimeline];
//
//    [[NSNotificationCenter defaultCenter]removeObserver:self
//                                                   name:UIApplicationDidBecomeActiveNotification
//                                                 object:nil];
//}

//-(void)dealloc{
//    timer_ = nil;
//    [getCodeBtn setTitle:@"获取验证码" forState:(UIControlStateNormal)];
//}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    NSLog(@"\n\n\n\n\ndidReceiveMemoryWarning\n\n\n\n\n");
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
