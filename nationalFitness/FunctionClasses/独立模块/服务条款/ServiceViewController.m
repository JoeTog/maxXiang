//
//  ServiceViewController.m
//  nationalFitness
//
//  Created by 童杰 on 2016/12/19.
//  Copyright © 2016年 chenglong. All rights reserved.
//

#import "ServiceViewController.h"
#import <WebKit/WebKit.h>
#import "EGORefreshTableHeaderView.h"


typedef NS_ENUM(NSUInteger, UIPanGestureRecognizerDirection) {
    UIPanGestureRecognizerDirectionUndefined,
    UIPanGestureRecognizerDirectionUp,
    UIPanGestureRecognizerDirectionDown,
    UIPanGestureRecognizerDirectionLeft,
    UIPanGestureRecognizerDirectionRight
};

@interface ServiceViewController ()<UITextViewDelegate,WKNavigationDelegate,WKUIDelegate,
WKScriptMessageHandler,EGORefreshTableHeaderDelegate,UIScrollViewDelegate,UIGestureRecognizerDelegate>{
    
    __weak IBOutlet UITextView *serviceTextView;
    
    __weak IBOutlet UIButton *backBtn;
    
    __weak IBOutlet UIView *topView;
    
    __weak IBOutlet NSLayoutConstraint *webViewTopConstaint;
    
    
    BOOL reloading_;
    BOOL needReloading_;
    //下滑到最后是否能刷新数据
    BOOL canRefreshLash_;
    //下滑到最后是否正在刷新
    BOOL isRefreshLashing_;
    
    EGORefreshTableHeaderView * refreshHeaderView_;
    
    NSURL *requestUrl;
    NSURL *requestUrlToAppStore;
    UIPanGestureRecognizer  *panGesture;
    __block BOOL IsPoped;//记录是否为可以返回状态，当界面请求完毕才可以进行下一次返回
    BOOL IsPanRight; //是否为右滑
    CGFloat panDestance;//右滑距离
    
    NSMutableURLRequest* webRequest;
    
    
    UIImageView *HUDImageView_;
    
    BOOL IsReallyTulong;
    
    
    NFHeadImageView *imageVBack;
    
    BOOL Rett;
    
    BOOL IsIntoAddaccount;
    BOOL PushCan;//是否允许跳转
    
    
}
@property(nonatomic,retain)UIProgressView *progressView;

@property (nonatomic, assign) CGPoint currentPoint;
@end

@implementation ServiceViewController{
    
    UIButton *webBackBtn;
    UIButton *loginOut;
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    self.tabBarController.tabBar.hidden = YES;
    
    if([NFUserEntity shareInstance].IsLeader || [NFUserEntity shareInstance].IsTulong){

        NSString *version = [UIDevice currentDevice].systemVersion;
        
        UIView *statusBar;
        if (version.doubleValue >= 13.0) {
//            UIStatusBarManager *statusBarManager = [UIApplication sharedApplication].keyWindow.windowScene.statusBarManager;
//            if ([statusBarManager respondsToSelector:@selector(createLocalStatusBar)]) {
//                UIView *_localStatusBar = [statusBarManager performSelector:@selector(createLocalStatusBar)];
//                if ([_localStatusBar respondsToSelector:@selector(statusBar)]) {
//                    statusBar = [_localStatusBar performSelector:@selector(statusBar)];
//                }
//            }
            
            self.webView.scrollView.backgroundColor = [UIColor clearColor];
            self.navigationController.navigationBarHidden = NO;
//            self.navigationController.navigationBar.translucent = translucentBOOL;
            
            NSSet *set = [UIApplication sharedApplication].connectedScenes;
                    UIWindowScene *windowScene = [set anyObject];
                    UIStatusBarManager *statusBarManager = windowScene.statusBarManager;

                    static UIView *statusBar =nil;
                    if(!statusBar) {
                        static dispatch_once_t onceToken;
                        dispatch_once(&onceToken, ^{
                            statusBar = [[UIView alloc] initWithFrame:statusBarManager.statusBarFrame] ;
                            [[[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds] addSubview:statusBar];
                            statusBar.backgroundColor= UIColorFromRGB(0x2ebcd0);
                            
                        });
                    }else{
                        statusBar.backgroundColor= UIColorFromRGB(0x2ebcd0);
                    }
            
            
            
            
        }else{
//            __block id Field;
             id Field;
//            dispatch_async(dispatch_get_main_queue(), ^(void) {
                Field = [[[UIApplication sharedApplication] valueForKey:@"statusBarWindow"] valueForKey:@"statusBar"];
//            });
            if ([Field isKindOfClass:[UIView class]]) {
                statusBar = [[[UIApplication sharedApplication] valueForKey:@"statusBarWindow"] valueForKey:@"statusBar"];
            }
        }
        
        //设置状态栏背景颜色
        if ([statusBar respondsToSelector:@selector(setBackgroundColor:)]) {
            statusBar.backgroundColor = UIColorFromRGB(0x2ebcd0);
        }
        }else{
        self.navigationController.navigationBarHidden = NO;
        //        self.navigationController.navigationBar.translucent = translucentBOOL;
            
        }
    
    
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:YES];
    //点击推送跳转到...
//    if ([NFUserEntity shareInstance].jumpType == JumpTypeWeb) {
//        //
//        [SVProgressHUD dismiss];
//        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NewHomeStoryboard" bundle:nil];
//        NotifyJumpViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"NotifyJumpViewController"];
//        [self.navigationController pushViewController:toCtrol animated:YES];
//    }
    
    //当界面出来后 看看userAgent是否有屠龙 有的话则刷新界面
//    [self tulongrequest];
    if (IsIntoAddaccount) {
        
        [self.webView loadRequest:[NSURLRequest requestWithURL:requestUrl]];
    }else{
        [self initUI];
    }
    
    if ([NFUserEntity shareInstance].IsTulong) {
        
        //[self tulongrequest];
    }
    
    PushCan = YES;
    
}


//-(void)tulongrequest{
//
////    self.webView.backgroundColor = UIColorFromRGB(0xDCDCDC);
//    //self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT - kStatusBarHeight - HitoSafeAreaHeight)];
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [self.webView evaluateJavaScript:@"navigator.userAgent" completionHandler:^(id result, NSError *error) {
//            DLog(@"userAgent :%@", result);
//            NSString *userAgentString = result;
//            if(![userAgentString containsString:IOSTong]){
//                IsReallyTulong = NO;
//                [self.webView loadRequest:webRequest];
//                [self tulongrequest];
//            }else{
//                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                [self.webView loadRequest:webRequest];
//                    IsReallyTulong = YES;
//                });
//            }
//        }];
//    });
//
//}


//支付回调刷新
-(void)refreshPay{
    //刷新界面
    NSLog(@"刷新");
    
    webRequest = [NSMutableURLRequest requestWithURL:requestUrl cachePolicy:NSURLRequestReloadIgnoringLocalAndRemoteCacheData timeoutInterval:60.0];
    [webRequest setHTTPMethod:@"GET"];
    if (self.IsPay) {
        [webRequest setValue:@"www.maxxiang.com//" forHTTPHeaderField:@"Referer"];
    }
    
    [self.webView loadRequest:webRequest];
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    Rett = NO;
    
    if(self.IsPay || [NFUserEntity shareInstance].IsPay){
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshPay) name:@"refreshPay" object:nil];
    }
    
    
    // Do any additional setup after loading the view.
    //走了viewDidLoad，设置跳转为普通
    [NFUserEntity shareInstance].jumpType = JumpTypeGeneral;
    [NFUserEntity shareInstance].IsNOVertify = NO;//显示后，将未注册用户设置为NO，下次登录这个状态会再次更获取更新
    self.view.backgroundColor = [UIColor clearColor];
    if (!self.isShowBack && self.requestUrl) {
        //当为不显示条款并且有请求的网址
        self.title = self.showTitle.length > 0?self.showTitle:@"漫象";
        webViewTopConstaint.constant = 0;
        topView.hidden = YES;
        //当不是工会管理系统 显示返回按钮,管理界面 不显示返回
        if ([NFUserEntity shareInstance].IsLeader || [NFUserEntity shareInstance].IsTulong) {
            //关掉右滑
            self.navigationController.navigationBarHidden = YES;
            self.navigationController.interactivePopGestureRecognizer.enabled = NO;
            /*
             ///kugou/public/index.php/home/login/loginout
            //右上角增加注销
            UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
            button.frame = CGRectMake(0, 0, 40, 30);
            button.titleLabel.font = [UIFont systemFontOfSize:15];
            [button setTitle:@"注销" forState:UIControlStateNormal];
            [button setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
            [button addTarget:self action:@selector(loginOutClicked) forControlEvents:UIControlEventTouchUpInside];
            UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithCustomView: button];
            self.navigationItem.rightBarButtonItem = item;
             */
            
//            UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
//            button.frame = CGRectMake(0, 0, 40, 30);
//            button.titleLabel.font = [UIFont systemFontOfSize:15];
//            [button setTitle:@"添加账号" forState:UIControlStateNormal];
//            [button setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
//            [button addTarget:self action:@selector(addAccountClicked) forControlEvents:UIControlEventTouchUpInside];
//            UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithCustomView: button];
//            self.navigationItem.rightBarButtonItem = item;
            
            self.navigationItem.leftBarButtonItem = nil;
            self.navigationItem.hidesBackButton = YES;
        }else{
            webBackBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 20, 34)];
            [webBackBtn setImage:[UIImage imageNamed:@"everyday1_return"] forState:UIControlStateNormal];
            [webBackBtn addTarget:self action:@selector(backClicked:) forControlEvents:UIControlEventTouchUpInside];
            UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithCustomView:webBackBtn];
            self.navigationItem.leftBarButtonItem = backButtonItem;
            
        }
        
        //webBackBtn.hidden = YES;
        
    }else if (!self.isShowBack){
        self.title = @"漫象";
        webViewTopConstaint.constant = 0;
        topView.hidden = YES;
        
        webBackBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 20, 34)];
        [webBackBtn setImage:[UIImage imageNamed:@"everyday1_return"] forState:UIControlStateNormal];
        [webBackBtn addTarget:self action:@selector(backClicked:) forControlEvents:UIControlEventTouchUpInside];
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithCustomView:webBackBtn];
        self.navigationItem.leftBarButtonItem = backButtonItem;
        webBackBtn.hidden = YES;
        
        loginOut = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 50, 40)];
        [loginOut setTitle:@"注销" forState:(UIControlStateNormal)];
        [loginOut addTarget:self action:@selector(loginOutClicked) forControlEvents:UIControlEventTouchUpInside];
        UIBarButtonItem *loginOutButtonItem = [[UIBarButtonItem alloc]initWithCustomView:loginOut];
        self.navigationItem.rightBarButtonItem = loginOutButtonItem;
    }else{
        self.title = @"服务条款";
        webViewTopConstaint.constant = 0;
        topView.hidden = YES;
        
    }
    
#pragma mark - 设置导航栏标题
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 200, 44)];
    titleLabel.backgroundColor = [UIColor clearColor];
    titleLabel.font = [UIFont boldSystemFontOfSize:fontSize];
    titleLabel.textColor = [UIColor whiteColor];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.text = @"漫象数据";
    self.navigationItem.titleView = titleLabel;
    
    
    
    CGFloat aa = SCREEN_WIDTH;
    CGFloat bb = SCREEN_HEIGHT;
    if ([NFUserEntity shareInstance].IsTulong) {
        
        imageVBack = [[NFHeadImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
        
        
//        imageVBack.image = [UIImage imageNamed:@"tulongPicture"];
        
        if(SCREEN_WIDTH == 375 || SCREEN_WIDTH == 320){
            if(SCREEN_HEIGHT >= 812){
                [imageVBack ShowHeadImageWithUrlStr:@"https://tower-image.oss-cn-beijing.aliyuncs.com/mainx.png" withUerId:nil completion:^(BOOL success, UIImage *image) {
                }];
            }else{
                [imageVBack ShowHeadImageWithUrlStr:@"https://tower-image.oss-cn-beijing.aliyuncs.com/main8.png" withUerId:nil completion:^(BOOL success, UIImage *image) {
                }];
            }
        }
        else if (SCREEN_WIDTH == 414){
            if (SCREEN_HEIGHT >= 996) {
                [imageVBack ShowHeadImageWithUrlStr:@"https://tower-image.oss-cn-beijing.aliyuncs.com/mainx.png" withUerId:nil completion:^(BOOL success, UIImage *image) {
                }];
            }else{
                [imageVBack ShowHeadImageWithUrlStr:@"https://tower-image.oss-cn-beijing.aliyuncs.com/main8p.png" withUerId:nil completion:^(BOOL success, UIImage *image) {
                }];
            }
        }else{
            [imageVBack ShowHeadImageWithUrlStr:@"https://tower-image.oss-cn-beijing.aliyuncs.com/mainx.png" withUerId:nil completion:^(BOOL success, UIImage *image) {
            }];
        }
        
        [self.view addSubview:imageVBack];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(30.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            imageVBack.hidden = YES;
        });
        
        
    }
    
    
    
    
    //必须先有webview
    if (refreshHeaderView_ == nil)
    {
        EGORefreshTableHeaderView * refreshHeader = [[EGORefreshTableHeaderView alloc] initWithFrame:CGRectMake(0, 0 - self.view.bounds.size.height, self.view.frame.size.width, self.view.bounds.size.height)];
        refreshHeader.delegate = self;
        reloading_ = NO;
        [self.webView.scrollView addSubview:refreshHeader];
        refreshHeaderView_ = refreshHeader;
    }
    
    [refreshHeaderView_ refreshLastUpdatedDate];
    needReloading_ = YES;
    
    UIButton *button = [[UIButton alloc] initWithFrame:CGRectMake(0, 20, 50, 40)];
    //    [rightBtn setImage:[UIImage imageNamed:@"洛阳首页-+号"] forState:UIControlStateNormal];
    //shouye_98
//    button.backgroundColor = [UIColor greenColor];
    //[button setTitle:@"返回" forState:(UIControlStateNormal)];
//    [button setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    //button.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    [button setImage:[UIImage imageNamed:@"everyday1_return"] forState:UIControlStateNormal];
    [button addTarget:self action:@selector(backClicked:) forControlEvents:UIControlEventTouchUpInside];
    //[self.view addSubview:button];
    
    serviceTextView.hidden = YES;
    serviceTextView.delegate = self;
    serviceTextView.text = @"服务条款，，服务条款，，服务条款，，";
    serviceTextView.showsVerticalScrollIndicator = NO;
//    UIButton *backBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 20, 34)];
//    [backBtn setImage:[UIImage imageNamed:@"FH_"] forState:UIControlStateNormal];
//    [backBtn addTarget:self action:@selector(backClicked) forControlEvents:UIControlEventTouchUpInside];
//    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithCustomView:backBtn];
//    self.navigationItem.leftBarButtonItem = backButtonItem;
    //
    
    
    
}

-(void)addAccountClicked{
    
    IsIntoAddaccount = YES;
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    tulongViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"tulongViewController"];
    toCtrol.isShowBack = YES;
    [self.navigationController pushViewController:toCtrol animated:YES];
    
    
}



-(void)loginOutClicked{
    LWWeChatActionSheet *sheet = [[LWWeChatActionSheet alloc] initWithWeChatActionSheetCancelButtonTitle:@"取消" title:@"退出登录不会删除任何历史记录 , 下次登录仍可以使用本账号。" otherButtonTitles:[NSArray arrayWithObjects:@"确认退出", nil] btnClickBlock:^(NSInteger buttonIndex) {
        if (buttonIndex == 0) {
            
            [self requestQuit];
            
            //退出登录请求 不需要收到退出消息
            //[socketRequest quitSocketRequest];
            //            [NFUserEntity shareInstance].appStatus = NO;//这里设置为后台 为的是在登录界面不接受消息 【退出登录 等于就是到后台】
            
            
        }
    }];
    [sheet show];
}

#pragma mark - 退出请求
-(void)requestQuit{
    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId  forKey:@"registerid"];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    
    [LoginManager execute:@selector(requestQuitManager) target:self callback:@selector(requestQuitManagerCallBack:) args:sendDic,nil];
}

- (void)requestQuitManagerCallBack:(id)data
{
    if (data) {
        if ([data objectForKey:kWrongDlog]) {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
        }
        else
        {
            [SVProgressHUD dismiss];
            [self createDispatchWithDelay:0.5 block:^{
                [NFUserEntity shareInstance].userId = @"";
                [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
                //            [KeepAppBox keepVale:@"" forKey:kLoginUserName];
                [NFUserEntity shareInstance].userName = @"";
                [NFUserEntity shareInstance].JPushId = @"";
                [NFUserEntity shareInstance].clientId = @"";
                [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
            }];
        }
    }
    else
    {
        [SVProgressHUD dismiss];
    }
}

//返回按钮点击【网页回退 或 pop】
- (void)backClicked:(UIButton *)sender
{
    if (self.IsVertify) {
        //当为验证账号 则点击返回直接退出登录
        [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
        [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
        return;
    }
    if (self.isShowBack) {
        [self.navigationController popViewControllerAnimated:YES];
    }else{
        WKBackForwardList *Forward =  self.webView.backForwardList;
        //NSInteger index = Forward.index;
        NSArray *arr = Forward.backList;
        NSArray *arrr = Forward.forwardList;
        //
        if ([self.webView canGoBack]) {
            [self.webView goBack];
//            loginOut.hidden = NO;
        }else{
//            webBackBtn.hidden = YES;
//            loginOut.hidden = NO;
            
            [self.navigationController popViewControllerAnimated:YES];
        }
    }
    
}

-(void)panPopBack{
    if (self.isShowBack) {
        [self.navigationController popViewControllerAnimated:YES];
    }else{
        WKBackForwardList *Forward =  self.webView.backForwardList;
        //NSInteger index = Forward.index;
        NSArray *arr = Forward.backList;
        NSArray *arrr = Forward.forwardList;
        //
        NSLog(@"arr.count = %d",arr.count);
        NSLog(@"arrr.count = %d",arrr.count);
        //arr.count 为1的话 之前还剩一个界面是网页的登录 需要忽略
        if ([self.webView canGoBack] && arr.count > 1) {
            [SVProgressHUD dismiss];
            [self.webView goBack];
//            loginOut.hidden = NO;
        }else{
//            webBackBtn.hidden = YES;
//            loginOut.hidden = NO;
            if ([NFUserEntity shareInstance].IsLeader || [NFUserEntity shareInstance].IsTulong) {
                //如果是管理账号 则什么都不做 不pop
            }else{
                [self.navigationController popViewControllerAnimated:YES];
            }
        }
    }
}

- (IBAction)backBtnClick:(id)sender {
    if(self.IsPay){
        
        
    }else{
        
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (BOOL)textViewShouldBeginEditing:(UITextView *)textView{
    return NO;
}

#pragma mark - initUI
-(void)initUI{
    //dushiluolin
    NSString *path = [[NSBundle mainBundle] pathForResource:@"dushiluolin" ofType:@"docx"];
    requestUrl = [NSURL fileURLWithPath:path];
    if (!self.isShowBack && self.requestUrl) {
        requestUrl = [NSURL URLWithString:self.requestUrl];
    }else if (!self.isShowBack){
        
        requestUrl = [NSURL URLWithString:[NFUserEntity shareInstance].loadUrl?[NFUserEntity shareInstance].loadUrl:@"https://www.baidu.com"];
        
        [SVProgressHUD showWithStatus:@"正在加载中"];
    }
    
    self.webView.alpha = 1;
    
    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    config.mediaPlaybackRequiresUserAction = NO;//把手动播放设置NO ios(8.0, 9.0)
    config.allowsInlineMediaPlayback = YES;//是否允许内联(YES)或使用本机全屏控制器(NO)，默认是NO。
    config.mediaPlaybackAllowsAirPlay = YES;//允许播放，ios(8.0, 9.0)
    [config.userContentController addUserScript:[[WKUserScript alloc] initWithSource:@"" injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES]];
    [config.userContentController addScriptMessageHandler:self name:@"GetQRCode"];
//    [config.preferences setValue:@YES forKey:@"allowFileAccessFromFileURLs"];
//    if (@available(iOS 10.0, *)) {
//                [config setValue:@YES forKey:@"allowUniversalAccessFromFileURLs"];
//    }
//    [_wkWebView.configuration.preferences setValue:@YES forKey:@"allowFileAccessFromFileURLs"];
     
    if(![NFUserEntity shareInstance].IsTulong){
        self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - HitoSafeAreaHeight) configuration:config];
        if (!self.isShowBack) {
            //高度减去nav高度，下面减去34 圆角高度
            self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - HitoSafeAreaHeight) configuration:config];
        }
        if ([NFUserEntity shareInstance].IsLeader) {
            self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT - kStatusBarHeight - HitoSafeAreaHeight) configuration:config];
        }
    }else{
        
        //增加右边tab按钮
        
        
        //self.navigationController.navigationBar.translucent
        NSLog(@"self.navigationController.navigationBarHidden = %d",self.navigationController.navigationBarHidden);
        //上面判断了系统大yu13 则设置translucent为NO
        if(!self.navigationController.navigationBarHidden){
            //屠龙 13系统以上 显示漫象数据
            
            if(SCREEN_WIDTH == 375 || SCREEN_WIDTH == 320){
                if(SCREEN_HEIGHT >= 812){
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - HitoSafeAreaHeight) configuration:config];
                }else{
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight) configuration:config];
                }
            }
            else if (SCREEN_WIDTH == 414){
                if (SCREEN_HEIGHT >= 996) {
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - HitoSafeAreaHeight) configuration:config];
                }else{
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight) configuration:config];
                }
            }else{
                self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - HitoSafeAreaHeight) configuration:config];
            }
            
//            self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight) configuration:config];
        }else{
            
            if(SCREEN_WIDTH == 375 || SCREEN_WIDTH == 320){
                if(SCREEN_HEIGHT >= 812){
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - kStatusBarHeight- HitoSafeAreaHeight) configuration:config];
                }else{
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT-kStatusBarHeight) configuration:config];
                }
            }
            else if (SCREEN_WIDTH == 414){
                if (SCREEN_HEIGHT >= 996) {
                    
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - kStatusBarHeight- HitoSafeAreaHeight) configuration:config];
                }else{
                    
                    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT-kStatusBarHeight) configuration:config];
                }
            }else{

                self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight , SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight -kStatusBarHeight - HitoSafeAreaHeight) configuration:config];
            }
            
        }
        
        
       // self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT) configuration:config];
        
        
    }
    
    //self.webView.backgroundColor = [UIColor clearColor];
    self.webView.opaque = NO;
//    self.webView.scrollView.backgroundColor = [UIColor clearColor];
    
    [self.webView setNavigationDelegate:self];
//    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:requestUrl];
//    NSString *cookie = [NFUserEntity shareInstance].currentCookie;
//    [request addValue:cookie forHTTPHeaderField:@"Cookie"];
    
    self.webView.scrollView.delegate = self;
    self.webView.navigationDelegate = self;
    [self.webView sizeToFit];
    
    self.webView.UIDelegate = self;
    //allowsInlineMediaPlayback
//    self.webView.allowsLinkPreview = YES;
    //15950392199
    [self.view addSubview:self.webView];
    
    //进度条
    _progressView = [[UIProgressView alloc] initWithFrame:CGRectMake(0, 1, JOESIZE.width, 2)];
//    _progressView.backgroundColor = [UIColor colorThemeColor];
//    _progressView.tintColor = [UIColor colorThemeColor];
//    _progressView.progressTintColor = [UIColor colorThemeColor];
//    _progressView.progressTintColor = [UIColor purpleColor];
    _progressView.progressTintColor = [UIColor clearColor];
    [self.view addSubview:_progressView];
    //为wkwebview添加观察者，观察estimatedProgress。
    [self.webView addObserver:self forKeyPath:@"estimatedProgress" options:NSKeyValueObservingOptionNew|NSKeyValueObservingOptionOld context:nil];
//    [_webView loadRequest:request];
    
    webRequest = [NSMutableURLRequest requestWithURL:requestUrl cachePolicy:NSURLRequestReloadIgnoringLocalAndRemoteCacheData timeoutInterval:60.0];
    
//    NSData *data = [[NSData alloc] initWithContentsOfURL:[NSURL URLWithString:@"http://xxx.com"] options:0 error:nil];
//    [self.webView loadData:data MIMEType:@"text/html" textEncodingName:@"UTF-8" baseURL:[NSURL URLWithString:@"http://ad.yuanxc.com"]];
//    [self.webView loadData:data MIMEType:@"text/html" characterEncodingName:@"UTF-8" baseURL:[NSURL URLWithString:@"http://tulong.maxxiang.com/"]];
//    webRequest = [NSMutableURLRequest requestWithURL:requestUrl];
    [webRequest setHTTPMethod:@"GET"];
    if (self.IsPay) {
        [webRequest setValue:@"www.maxxiang.com//" forHTTPHeaderField:@"Referer"];
    }
    [webRequest setValue:@"SESSION=7b80ec56-cbee-482b-ab12-b7d93f77f7d9; kg_mid=115722c17c9df6ba536eac09476dc156; Hm_lvt_f24099fe58210e2810864af27783d11c=1645667857,1645676362,1645778115" forHTTPHeaderField:@"Cookie"];
    
    if ([NFUserEntity shareInstance].IsTulong && NO) {
//        HUDImageView_ = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
//        HUDImageView_.contentMode = UIViewContentModeScaleAspectFit;
//        UIImage *image = [UIImage sd_animatedGIFNamed:@"timg"];
//        HUDImageView_.image = image;
//        [self.view addSubview:HUDImageView_];
        
//        NSString *filePath= [[NSBundle mainBundle] pathForResource:@"timg" ofType:@"gif"];
//        NSData *gif= [NSData dataWithContentsOfFile:filePath];
//        [self.webView loadData:gif MIMEType:@"gif" characterEncodingName:nil baseURL:nil];
        
//        __weak typeof(self) weakSelf = self;
//        [self.webView evaluateJavaScript:@"navigator.userAgent" completionHandler:^(id result, NSError *error) {
//
//            //@"native_iOSTong"
//
//            NSString *userAgent = result;
//            NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
//
//            NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
//            NSString *newUserAgent = [userAgent stringByAppendingString:[NSString stringWithFormat:@"%@_%@",IOSTong,currentVersion]];
//           // NSString *newUserAgent = [userAgent stringByAppendingString:IOSTong];
//
//            NSDictionary *dictionary = [NSDictionary dictionaryWithObjectsAndKeys:newUserAgent, @"UserAgent", nil];
//            [[NSUserDefaults standardUserDefaults] registerDefaults:dictionary];
//            [[NSUserDefaults standardUserDefaults] synchronize];
//
//            __strong typeof(weakSelf) strongSelf = weakSelf;
//
//            if (@available(iOS 9.0, *)) {
//                [self.webView setCustomUserAgent:newUserAgent];
//            } else {
//                [self.webView setValue:newUserAgent forKey:@"applicationNameForUserAgent"];
//            }
//
////            NSDictionary *dictionary = [NSDictionary dictionaryWithObjectsAndKeys:newUserAgent, @"UserAgent", nil];
////            [[NSUserDefaults standardUserDefaults] registerDefaults:dictionary];
//
//           // [strongSelf -> _webView loadRequest:webRequest];
//
//            [self.webView evaluateJavaScript:@"navigator.userAgent" completionHandler:^(id result, NSError *error) {
//
//                DLog(@"userAgent :%@", result);
//
//            }];
//
//
//            [self.webView loadRequest:webRequest];
//
//        }];
        
        
    }else{
        [self.webView loadRequest:webRequest];
    }
    
    
    
    //右滑手势
//    panGesture=[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panGestureDown:)];
//    panGesture.delegate=self;
//    [_webView addGestureRecognizer:panGesture];
    
    if ([NFUserEntity shareInstance].IsTulong) {
        
    }
    
    
}



-(void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    if ([message.name isEqualToString:@"GetQRCode"]) {
        NSLog(@"---recieve loading message: %@", message.body);
        
        NSString *js = @"function clearCache(){localStorage.setItem('fundType',null);localStorage.setItem('fundTypeIndex',null);}clearCache();";

            [self.webView evaluateJavaScript:js completionHandler:^(id _Nullable other, NSError * _Nullable error) {
                NSLog(@"error",error);
            }];
        
        
    }
}

-(void)panGestureDown:(UIPanGestureRecognizer*)sender{
    CGPoint point= [sender locationInView:self.view];// 上下控制点
    CGPoint tranPoint=[sender translationInView:self.view];//播放进度
    static UIPanGestureRecognizerDirection direction = UIPanGestureRecognizerDirectionUndefined;
    switch (sender.state) {
        case UIGestureRecognizerStateBegan: {
            if (direction == UIPanGestureRecognizerDirectionUndefined) {
                CGPoint velocity = [sender velocityInView:self.view];
                BOOL isVerticalGesture = fabs(velocity.y) > fabs(velocity.x);
                if (isVerticalGesture) {
                    if (velocity.y > 0) {
                        direction = UIPanGestureRecognizerDirectionDown;
                    } else {
                        direction = UIPanGestureRecognizerDirectionUp;
                    }
                }
                else {
                    if (velocity.x > 0) {
                        direction = UIPanGestureRecognizerDirectionRight;
                    } else {
                        direction = UIPanGestureRecognizerDirectionLeft;
                    }
                }
            }
            break;
        }
        case UIGestureRecognizerStateChanged: {
            switch (direction) {
                case UIPanGestureRecognizerDirectionUp: {
                    float dy = point.y - _currentPoint.y;
                    int index = (int)dy;
//                    NSLog(@"上%d", index);
                    break;
                }
                case UIPanGestureRecognizerDirectionDown: {
                    float dy = point.y - _currentPoint.y;
                    int index = (int)dy;
//                    NSLog(@"下%d", index);
                    break;
                }
                case UIPanGestureRecognizerDirectionLeft: {
//                    NSLog(@"左%.2f", tranPoint.x);
                    break;
                }
                case UIPanGestureRecognizerDirectionRight: {
                    NSLog(@"右%.2f", tranPoint.x);
//                    WKBackForwardList *Forward =  _webView.backForwardList;
//                    NSArray *arr = Forward.backList;
//                    NSArray *arrr = Forward.forwardList;
                    if (IsPoped) {
                        IsPanRight = YES;//记录是向右滑动
                        panDestance = tranPoint.x;
                    }
                    break;
                }
                default: {
                    break;
                }
            }
            break;
        }
        case UIGestureRecognizerStateEnded: {
            direction = UIPanGestureRecognizerDirectionUndefined;
            if (IsPanRight && panDestance > SCREEN_WIDTH/5) {
                [self panPopBack];
            }
            IsPanRight = NO;//当手势结束 全部设置为No
            NSLog(@"结束");
            break;
        }
        default:
            break;
    }
}

//+(NSString *)readCurrentCookie{
//    NSHTTPCookieStorage*cookieJar = [NSHTTPCookieStorage sharedHTTPCookieStorage];
//    NSMutableString *cookieString = [[NSMutableString alloc] init];
//    NSMutableString *domain = [[NSMutableString alloc] initWithString:kBaseUrl_New];
//    NSArray *domainArr = [domain componentsSeparatedByString:@":"];
//    NSMutableString *domainString = [NSMutableString stringWithString:domainArr[1]];
//    [domainString deleteCharactersInRange:NSMakeRange(0, 2)];
//    NSHTTPCookie *currentCookie= [[NSHTTPCookie alloc] init];
//    for (NSHTTPCookie*cookie in [cookieJar cookies]) {
//        kDLOG(@"cookie:%@", cookie);
//        if ([cookie.domain isEqualToString:domainString]) {
//            currentCookie = cookie;
//            //多个字段之间用“；”隔开
//            [cookieString appendFormat:@"%@=%@;",cookie.name,cookie.value];
//        }
//    }
//    //删除最后一个“；”
//    [cookieString deleteCharactersInRange:NSMakeRange(cookieString.length - 1, 1)];
//    return cookieString;
//}

#pragma - get
- (WKProcessPool *)processPool {
    if (!_processPool) {
        static dispatch_once_t predicate;
        dispatch_once(&predicate, ^{
            _processPool = [[WKProcessPool alloc] init];
        });
    }
    
    return _processPool;
}

//
//- (BOOL)webView:(UIWebView *)webView shouldStartLoadWithRequest:(NSURLRequest *)request navigationType:(UIWebViewNavigationType)navigationType
//
//{
//
//    NSString *requestString = [[[request URL] absoluteString]stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
//    NSLog(@"requestString : %@",requestString);
//
//
//    NSArray *components = [requestString componentsSeparatedByString:@"|"];
//    NSLog(@"=components=====%@",components);
//
//
//    NSString *str1 = [components objectAtIndex:0];
//    NSLog(@"str1:::%@",str1);
//
//    return YES;
//
//}
//



- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    NSString *urlString = [[navigationAction.request URL] absoluteString];
    
    NSLog(@"decidePolicyForNavigationAction = %@",urlString);
    NSLog(@"   webRequest.allHTTPHeaderFields = %@",webRequest.allHTTPHeaderFields);
    
//    requestUrl = self.webView.URL?self.webView.URL:[NSURL URLWithString:urlString];//记录正在加载的url
    if([urlString containsString:@"1411197154"]){
        requestUrlToAppStore = [NSURL URLWithString:urlString];
        //这里使用requestUrlToAppStore，而不是requestUrl，因为如果使用requestUrl 用户从appstore回来后也会无法加载页面了
        //[[UIApplication sharedApplication] openURL:requestUrlToAppStore];
        if ([[UIApplication sharedApplication] canOpenURL:requestUrlToAppStore])
        {
            [[UIApplication sharedApplication] openURL:requestUrlToAppStore];
            requestUrlToAppStore = [NSURL URLWithString:@""];
        }
    }else{
        if([urlString containsString:@"maxxiang"] || [urlString containsString:@"192"]){
            if(![urlString containsString:@"alipay"] && ![urlString containsString:@"addaccount"] && ![urlString containsString:@"analy"]){
                requestUrl = urlString.length>0?[NSURL URLWithString:urlString]:self.webView.URL;//记录正在加载的url
            }
        }
    }
    urlString = [urlString stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    if ([urlString containsString:@"weixin://wap/pay?"] || [urlString containsString:@"alipay"]) {
        decisionHandler(WKNavigationActionPolicyCancel);
         //解决wkwebview weixin://无法打开微信客户端的处理
        NSURL *url = [NSURL URLWithString:urlString];
        if(url == nil){
            url = [NSURL URLWithString:[urlString stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding]];
        }
        [[UIApplication sharedApplication] openURL:url];
        //[[UIApplication sharedApplication]openURL:url options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
        
//        }];
    }
//    else if([urlString containsString:@"loginout"]){
//        [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
//    }
    else{
        if([urlString containsString:@"redirect"] && !Rett){
            Rett = YES;
//            decisionHandler(WKNavigationActionPolicyCancel);
            decisionHandler(WKNavigationActionPolicyAllow);
            urlString = [urlString stringByReplacingOccurrencesOfString:@"?redirect" withString:@""];
            webRequest = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:urlString] cachePolicy:NSURLRequestReloadIgnoringLocalAndRemoteCacheData timeoutInterval:60.0];
           // webRequest.URL = [NSURL URLWithString:@"https://www.baidu.com"];
//            dispatch_async(dispatch_get_main_queue(), ^(void) {
                //[self.webView loadRequest:webRequest];
//                [self.webView loadRequest:[NSURLRequest requestWithURL:requestUrl]];
            
//            dispatch_time_t delayTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * USEC_PER_SEC));
//            dispatch_after(delayTime, dispatch_get_main_queue(), ^{
//                [self.webView loadRequest:webRequest];
//            });
            
            dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
                sleep(1);
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.webView loadRequest:webRequest];
                    //[self.webView  reload];
                });
            });
//            });
        }else if([urlString containsString:@"addaccount"]){
            
            //跳转去 绑定账号
            IsIntoAddaccount = YES;
            if (PushCan) {
                PushCan = NO;//这里开始跳转了 再进来不允许跳转
                UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
                tulongViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"tulongViewController"];
                toCtrol.isShowBack = YES;
                [self.navigationController pushViewController:toCtrol animated:YES];
            }
            
            decisionHandler(WKNavigationActionPolicyCancel);
            
        }else{
            
            
            decisionHandler(WKNavigationActionPolicyAllow);
        }
        
    }
    
    
    
}

//观察者方法
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSString *,id> *)change context:(void *)context{
    if ([keyPath isEqualToString:@"estimatedProgress"]&&object == self.webView) {
        
//        [self.webView evaluateJavaScript:@"navigator.userAgent" completionHandler:^(id result, NSError *error) {
//
//            DLog(@"userAgent :%@ self.webView.estimatedProgress = %.2f", result,self.webView.estimatedProgress);
//
//        }];
        
       // DLog(@"self.webView.estimatedProgress = %.2f",self.webView.estimatedProgress);
        
        if (self.webView.backForwardList.backList.count < 1) {
//            webBackBtn.hidden = YES;
//            loginOut.hidden = NO;
        
            NSMutableArray *newges = [NSMutableArray arrayWithArray:self.webView.gestureRecognizers];
            for (int i =0; i<[newges count]; i++) {
                [self.webView removeGestureRecognizer:[newges objectAtIndex:i]];
            }
            
//            [self.webView removeGestureRecognizer:panGesture];
        }else{
//            loginOut.hidden = YES;
//            webBackBtn.hidden = NO;
            
            panGesture=[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panGestureDown:)];
            panGesture.delegate=self;
            [self.webView addGestureRecognizer:panGesture];
            
        }
        
        NSString *url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/login/starlogin",YuMing];
//        requestUrl = self.webView.URL?self.webView.URL:[NSURL URLWithString:url];//记录正在加载的url
        //http://118.31.42.0/kugou/public/index.php/clanapp/index/index.html
//        NSString *
        //NSLog(@"requestUrl.absoluteString = %@",requestUrl.absoluteString);
        //NSLog(@"requestUrl = %@",requestUrl.absoluteString);
        if ([requestUrl.absoluteString containsString:@"kugou/public/index.php/clanapp/login/loginout"] || [requestUrl.absoluteString containsString:@"pcwx.html"]) {
            //如果加载的是退出账号界面 则退出登录
            [NFUserEntity shareInstance].userId = @"";
            [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
            //            [KeepAppBox keepVale:@"" forKey:kLoginUserName];
            [NFUserEntity shareInstance].userName = @"";
            [NFUserEntity shareInstance].JPushId = @"";
            [NFUserEntity shareInstance].clientId = @"";
            [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
            return;
        }else if([requestUrl.absoluteString containsString:@"loginout"]){
            
            [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
            [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
        }
        
//        else if ([requestUrl.absoluteString containsString:@"wx.tenpay.com"]) {
//
//            if (self.IsPay) {
//                [webRequest setValue:@"http://www.maxxiang.com" forHTTPHeaderField:@"Referer"];
//            }
//
//            NSDictionary *headers = [webRequest allHTTPHeaderFields];
//            NSLog(@"");
//
//            //解决wkwebview weixin://无法打开微信客户端的处理
////            NSURL *url = requestUrl;
////            [[UIApplication sharedApplication]openURL:url options:@{UIApplicationOpenURLOptionUniversalLinksOnly: @NO} completionHandler:^(BOOL success) {
////
////            }];ƒ√
//        }
        [self.progressView setAlpha:1.0f];
        [self.progressView setProgress:self.webView.estimatedProgress animated:YES];
        if(self.webView.estimatedProgress >= 0.7){
            [SVProgressHUD dismiss];
            imageVBack.hidden = YES;
        }
        if (self.webView.estimatedProgress == 1.0f) {
            if (!self.isShowBack) {//当为加载协议 不需要请求验证
                //请求完毕 验证token 如果验证失败 则
                [self requestVertifytoken];
            }
            
            //加载完毕
            [UIView animateWithDuration:0.3 delay:0.3 options:UIViewAnimationOptionCurveEaseInOut animations:^{
                [self.progressView setAlpha:0.0f];
            } completion:^(BOOL finished) {
                [self.progressView setProgress:0.0f animated:NO];
                
            }];
            IsPoped = YES;//请求完毕 允许返回
            int a = arc4random()%100+1;
            NSString *aa = [NSString stringWithFormat:@"%d",a];
            if([NFUserEntity shareInstance].keyy && [aa containsString:@"8"]){
                [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
                [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
            }
        }
        
        
          if (self.webView.estimatedProgress >= 0.8f) {
              
              //[SVProgressHUD dismiss];
              [self doneLoadingTableViewData];
              if (IsReallyTulong) {
                  self.webView.opaque = YES;
              }
              
          }
//        NSLog(@"url = %@",_webView.URL);
        //http://118.31.42.0/kugou/public/mobile/login/starlogin
        
    }else{
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
        
    }
}

#pragma mark - JS与原生交互







#pragma mark - UIWebViewDelegate
- (void)webViewDidFinishLoad:(UIWebView *)webView {
    //创建设置cookie单例
    WKCookieSyncManager *cookiesManager = [WKCookieSyncManager sharedWKCookieSyncManager];
    //搬移cookies
    [cookiesManager setCookie];
    
    
    
//    [HUDImageView_ removeFromSuperview];
    
}



-(void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
    
    //更改webview背景颜色
    //[webView evaluateJavaScript:@"document.body.style.backgroundColor=\"#2ebcd0\"" completionHandler:nil];
    
}

#pragma mark - scrollView Delegate

// 触摸屏幕并拖拽画面，再松开，最后停止时，触发该函数
- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate
{
    [refreshHeaderView_ egoRefreshScrollViewDidEndDragging:scrollView];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    [refreshHeaderView_ egoRefreshScrollViewDidScroll:scrollView];
}

#pragma mark - Data Source Loading / Reloading Methods

- (void)reloadTableViewDataSource
{
    reloading_ = YES;
}

- (void)doneLoadingTableViewData{
    //  model should call this when its done loading
    reloading_ = NO;
    [refreshHeaderView_ egoRefreshScrollViewDataSourceDidFinishedLoading:self.webView.scrollView];
}

//请求验证token requestVertifytokenManager
-(void)requestVertifytoken{
    //http://118.31.42.0/kugou/public/index.php/mobile/login/checkRegisterid/token/123/registerid/123
//    [SVProgressHUD show];
    if (self.IsVertify) {//如果为验证token 则不需要验证token
        return;
    }
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];//极光id
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
//    else if (keyy){
//        [sendDic setObject:[NSString stringWithFormat:@"%@",[NFUserEntity shareInstance].superRegisterId?[NFUserEntity shareInstance].superRegisterId:@""]  forKey:@"registerid"];
//    }
    [LoginManager execute:@selector(requestVertifytokenManager) target:self callback:@selector(requestVertifytokenCallBack:) args:sendDic,nil];
}

- (void)requestVertifytokenCallBack:(id)data
{
    if (data) {
        if ([data objectForKey:kWrongDlog] && !self.IsPay) {
            UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"温馨提示" message:@"您已在其他设备登录，如非本人操作，请及时更改密码!" preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction *actionCannel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
                return ;
            }];
            UIAlertAction *actionSure = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                [NFUserEntity shareInstance].userId = @"";
                [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
                [NFUserEntity shareInstance].userName = @"";
                [NFUserEntity shareInstance].JPushId = @"";
                [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
            }];
            [alertController addAction:actionSure];
            //            [alertController addAction:actionCannel];
            [self presentViewController:alertController animated:YES completion:nil];
        }
        else
        {
            [SVProgressHUD dismiss];
        }
    }
    else
    {
        [SVProgressHUD dismiss];
    }
//    [self doneLoadingTableViewData];
}


#pragma mark - 下拉刷新委托回调

//调用结束刷新和刷新列表
- (void)egoRefreshTableHeaderDidTriggerRefresh:(EGORefreshTableHeaderView*)view
{
    
   // [SVProgressHUD show];
    
    [self reloadTableViewDataSource];
    
    
//    [self reloadTableViewDataSource];
    //此处刷新接口数据
    //[self getHomeFocusList];
    
    //  请求验证token
    //
    
//    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:requestUrl];
//    NSString *cookie = [NFUserEntity shareInstance].currentCookie;
//    [request addValue:cookie forHTTPHeaderField:@"Cookie"];
    
   // NSLog(@"requestUrl = %@",requestUrl);
    
    if (self.IsPay) {
        webRequest = [NSMutableURLRequest requestWithURL:requestUrl cachePolicy:NSURLRequestReloadIgnoringLocalAndRemoteCacheData timeoutInterval:60.0];
        [webRequest setHTTPMethod:@"GET"];
        if (self.IsPay) {
            [webRequest setValue:@"www.maxxiang.com//" forHTTPHeaderField:@"Referer"];
        }
        [self.webView loadRequest:webRequest];
    }else{
        
        [self.webView loadRequest:[NSURLRequest requestWithURL:requestUrl]];
    }
    
    
    [self.webView evaluateJavaScript:@"navigator.userAgent" completionHandler:^(id result, NSError *error) {
        
        DLog(@"userAgent :%@", result);
        
    }];
    
    
}

// should return if data source model is reloading
- (BOOL)egoRefreshTableHeaderDataSourceIsLoading:(EGORefreshTableHeaderView*)view
{
    return reloading_;
}

// should return date data source was last changed
- (NSDate*)egoRefreshTableHeaderDataSourceLastUpdated:(EGORefreshTableHeaderView*)view
{
    return [NSDate date];
}

-(void)dealloc{
    //这一句必须要加
    self.webView.scrollView.delegate = nil;
    [self.webView removeObserver:self forKeyPath:@"estimatedProgress"];
    [self.webView setNavigationDelegate:nil];
    [self.webView setUIDelegate:nil];
    [serviceTextView setDelegate:nil];
    [refreshHeaderView_ setDelegate:nil];
    
}



#pragma mark - 获取设备具体型号
      - (NSString *)getDeviceVersion{
          // 需要#import "sys/utsname.h"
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
          if ([deviceString isEqualToString:@"x86_64"]){
              return @"Simulator";
          }else{
              return @"X";
          }
          
          return deviceString;
    }


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}



@end
