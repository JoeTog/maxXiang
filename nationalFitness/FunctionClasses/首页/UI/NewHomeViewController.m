//
//  NewHomeViewController.m
//  nationalFitness
//
//  Created by joe on 2018/3/9.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "NewHomeViewController.h"
#import "EGORefreshTableHeaderView.h"
#import "CycleScrollView.h"
#import "HomeButtonCell.h"
#import "NewHomeEntity.h"

#import "MineTableHeadView.h"
#import "CountDownLayer.h"
#import "UIImage+GIF.h"

#import <spawn.h>

#define kHomeWeatherHeight kPLUS_SCALE_X(220)



@interface NewHomeViewController ()<UITableViewDataSource,UITableViewDelegate,EGORefreshTableHeaderDelegate,CycleScrollViewDelegate,GACSocketDelegate>

//带标题的轮播图
@property (strong,nonatomic) CycleScrollView *networkTitleScrollView;
@end

@implementation NewHomeViewController{
    
    __weak IBOutlet UITableView *homeTableView;
    
    BOOL reloading_;
    BOOL needReloading_;
    //下滑到最后是否能刷新数据
    BOOL canRefreshLash_;
    //下滑到最后是否正在刷新
    BOOL isRefreshLashing_;
    
    EGORefreshTableHeaderView * refreshHeaderView_;
    
    //下发的功能按钮
    NSMutableArray *featureList_;
    NSArray *recommendArr_;     //服务器接口数据 暂无
    
    
    //单独的xib headview
    MineTableHeadView *headView;
    
    PickerViewChose *pickV;
    //最底下clear 背景
    UIView *backV_;
    //第二层 半透明背景
    UIView *secBackV;
    
    //我的消息条数
    NSString *messageCount;
    //我的访客
    NSString *myVisitor;
    //我的时长
    NSString *myTotalTime;
    //我的收益
    NSString *myEarn;
    //我的土豪
    NSString *myTreasure;
    //我的进度
    NSString *myProcess;
    NSArray *titleArr;
    NSArray *messageArr;
    NSArray *colorArr;
    //messageCount myVisitor myTotalTime myEarn myTreasure myProcess
    //记录日期串
    __block NSString *dateString;
    
    NSDictionary *monthDict;
    
    BOOL ret; //是否有权限 登录时服务器返回
    
    UIImageView *HUDImageView_;
    CountDownLayer *layer;
    
    SocketRequest *socketRequest;
    
    //tcp socket
    GCDAsyncSocketCommunicationManager *tcpSocketModel;
    
    BOOL bangDingSuccess;
    
    BOOL IsRequestingFirst;
    
    ServiceViewController *TulongToCtrol;
    
    
    
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    self.tabBarController.tabBar.hidden = YES;
    //当不是自动登录 则需要设置navationbar为显示
    if (![NFUserEntity shareInstance].IsAutoLogin) {
        self.navigationController.navigationBarHidden = NO;
    }
    self.navigationController.navigationBar.translucent = translucentBOOL;
    
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleLightContent animated:YES];
    
    
//    headView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 280);
//    homeTableView.tableHeaderView = headView;
    
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:YES];
    if ([NFUserEntity shareInstance].jumpType != JumpTypeGeneral) {
        //当点击跳转进来时，需要移除广告，当为跳转类型时才这么做
        [layer removeFromSuperview];
        [HUDImageView_ removeFromSuperview];
        dispatch_async(dispatch_get_main_queue(), ^(void) {
            //        self.navigationController.navigationBarHidden = NO;
            [[UIApplication sharedApplication] setStatusBarHidden:NO withAnimation:UIStatusBarAnimationFade];
            //等动画加载结束 再设置和请求数据
            [self initUI];
            [self homeRequestFirst:nil];
            
        });
    }
    //
    [[GCDTimerManager sharedInstance] cancelTimerWithName:@"requestVertifytoken"];
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:YES];
    homeTableView.userInteractionEnabled = NO;
    [self createDispatchWithDelay:0.5 block:^{
        homeTableView.userInteractionEnabled = YES;
    }];
    
    //在didappear中设置刷新
    //self.tableView.backgroundView=[[NFbaseViewController new] setThemeBackgroundImage];
    //[homeTableView reloadData];
    if (SCREEN_WIDTH <=375 && HitoSafeAreaHeight == 0) {
        headView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 260);
    }else if(SCREEN_WIDTH > 375 ){
        headView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 290);
    }
    homeTableView.tableHeaderView = headView;
    
    
    
}

- (void)viewDidLoad {
    //1411197154
    [super viewDidLoad];
    
    
    // Do any additional setup after loading the view.
    self.navigationItem.title = @"漫象数据";
    self.tabBarItem.title = @"漫象数据";
    
    
    
    //当为刚注册的用户，跳转到网页进行验证
    if ([NFUserEntity shareInstance].IsNOVertify) {
        //self.view.alpha = 0;
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
        toCtrol.IsVertify = YES;//是否为验证账号，验证账号的话 点击返回直接到登录界面
        //需要加载的url
        NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
        NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
        toCtrol.requestUrl = [NFUserEntity shareInstance].vertifyUrl?[NFUserEntity shareInstance].vertifyUrl:[NSString stringWithFormat:@"%@/username/%@/password/%@",@"http://118.31.42.0/kugou/public/index.php/mobile/login/authenlication",name,password];
        toCtrol.showTitle = @"验证账号";
        [self.navigationController pushViewController:toCtrol animated:YES];
        return;
    }else if([NFUserEntity shareInstance].IsLeader){
        //self.view.alpha = 0;
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
        toCtrol.IsVertify = YES;//是否为验证账号，验证账号的话 点击返回直接到登录界面
        
        //需要加载的url
        NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
        NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
        toCtrol.requestUrl = [NFUserEntity shareInstance].vertifyUrl?[NFUserEntity shareInstance].vertifyUrl:[NSString stringWithFormat:@"%@/username/%@/password/%@",@"http://118.31.42.0/kugou/public/index.php/clanapp/login/index",name,password];
        toCtrol.showTitle = @"工会管理系统";
        [self.navigationController pushViewController:toCtrol animated:YES];
        
        return;
    }else if ([NFUserEntity shareInstance].IsPay){
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
        toCtrol.IsVertify = YES;//是否为验证账号，验证账号的话 点击返回直接到登录界面
        //需要加载的url
        NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
        NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
        toCtrol.requestUrl = [NFUserEntity shareInstance].vertifyUrl?[NFUserEntity shareInstance].vertifyUrl:[NSString stringWithFormat:@"%@/username/%@/password/%@",@"http://118.31.42.0/kugou/public/index.php/clanapp/login/index",name,password];
        toCtrol.showTitle = @"付款";
        [self.navigationController pushViewController:toCtrol animated:YES];
        
        //return;
        
    }else if([NFUserEntity shareInstance].IsTulong){
        //self.view.alpha = 0;
        
        
        [self TuLONG];
        
//        [self.navigationController pushViewController:toCtrol animated:YES];
        
        return;
    }
    
    
    homeTableView.tableFooterView = [[UIView alloc]initWithFrame:CGRectZero];
    self.tabBarController.edgesForExtendedLayout = UIRectEdgeNone;
    self.view.backgroundColor = [UIColor whiteColor];
    
    if (refreshHeaderView_ == nil)
    {
        EGORefreshTableHeaderView * refreshHeader = [[EGORefreshTableHeaderView alloc] initWithFrame:CGRectMake(0, 0 - homeTableView.bounds.size.height, homeTableView.frame.size.width, homeTableView.bounds.size.height)];
        refreshHeader.delegate = self;
        reloading_ = NO;
        [homeTableView addSubview:refreshHeader];
        refreshHeaderView_ = refreshHeader;
    }
    [refreshHeaderView_ refreshLastUpdatedDate];
    needReloading_ = YES;
    
    titleArr = @[@"我的消息",@"我的访客",@"我的时长",@"我的收益",@"我的金主",@"我的进度",@"设置"];
    if ([NFUserEntity shareInstance].isShowProcess) {
        messageArr = @[@"0",@"0",@"0小时0分",@"0",@"0",@"0",@"LV 0"];
    }else{
        messageArr = @[@"0",@"0",@"0小时0分",@"0",@"0",@"0"];
    }
    colorArr = @[UIColorFromRGB(0xf7716b),UIColorFromRGB(0x837cc3),UIColorFromRGB(0x3a4b60),UIColorFromRGB(0xabd579),UIColorFromRGB(0xf8b145),UIColorFromRGB(0x61aede)];
//    [self initUI];
    
    
    NSDate *currentDate = [NSDate date];//获取当前时间，日期
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-M"];
    NSString *yearMonth = [dateFormatter stringFromDate:currentDate];
    //查看的日期
    dateString = [NSString stringWithFormat:@"%@-01",yearMonth];
    
    //每个月一号 查询上个月的数据
    NSDateFormatter *getTodayDateFormatter = [[NSDateFormatter alloc] init];
    [getTodayDateFormatter setDateFormat:@"d"];
    NSString *todayString = [getTodayDateFormatter stringFromDate:currentDate];
    
    [getTodayDateFormatter setDateFormat:@"M"];
    NSString *monthString = [getTodayDateFormatter stringFromDate:currentDate];
    
    if ([todayString isEqualToString:@"1"] && [monthString isEqualToString:@"1"]) {
        //当为 1月1号的时候 显示去年的一月一号
        NSDateFormatter *yearDateFormatter = [[NSDateFormatter alloc] init];
        [yearDateFormatter setDateFormat:@"yyyy"];
        NSString *yearString = [yearDateFormatter stringFromDate:currentDate];
        NSDateFormatter *monthDateFormatter = [[NSDateFormatter alloc] init];
        [monthDateFormatter setDateFormat:@"M"];
        NSString *monthString = [monthDateFormatter stringFromDate:currentDate];
        NSString *finalYearString = [NSString stringWithFormat:@"%d",[yearString integerValue]>1?[yearString integerValue]-1:[yearString integerValue]];
//        NSString *finalMonthString = [NSString stringWithFormat:@"%d",[monthString integerValue]>1?[monthString integerValue]-1:[monthString integerValue]];
        dateString = [NSString stringWithFormat:@"%@-12-01",finalYearString];
    }else if ([todayString isEqualToString:@"1"]) {
        //单反显示为每个月的1号
        NSDateFormatter *yearDateFormatter = [[NSDateFormatter alloc] init];
        [yearDateFormatter setDateFormat:@"yyyy"];
        NSString *yearString = [yearDateFormatter stringFromDate:currentDate];
        NSDateFormatter *monthDateFormatter = [[NSDateFormatter alloc] init];
        [monthDateFormatter setDateFormat:@"M"];
        NSString *monthString = [monthDateFormatter stringFromDate:currentDate];
        NSString *finalMonthString = [NSString stringWithFormat:@"%d",[monthString integerValue]>1?[monthString integerValue]-1:[monthString integerValue]];
        dateString = [NSString stringWithFormat:@"%@-%@-01",yearString,finalMonthString];
        
    }
    
    
    
    //[self homeRequestFirst:dateString];
    
    //设置 开机动画、检查版本更新等设置
    [self initSetting];
    [self initTCPSocket];
    
    //    // 验证token 如果验证失败 则
    __weak typeof(self)weakSelf=self;
    [self requestVertifytoken];
    [[GCDTimerManager sharedInstance] scheduledDispatchTimerWithName:@"requestVertifytoken"
                                                        timeInterval:15
                                                               queue:nil
                                                             repeats:YES
                                                        actionOption:AbandonPreviousAction
                                                              action:^{
                                                                  
                                                                  [weakSelf requestVertifytoken];
                                                                  
                                                              }];
    
    
    //版本更新
//    NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
//    NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
//    CCAppVersionModel *versionModel =[CCAppManager sharedInstance].versionInfo;
//
//    NSLog(@"当前版本%@,商店版本%@",currentVersion,versionModel.version);
//
//    if ([currentVersion floatValue] < [versionModel.version floatValue])
//    {
//        NotDismissAlertView *updateAlert = [[NotDismissAlertView alloc] initWithTitle:@"版本有更新" message:[NSString stringWithFormat:@"检测到新版本(%@),是否更新?",versionModel.version] delegate:self cancelButtonTitle:@"更新" otherButtonTitles:nil, nil];
//        updateAlert.notDisMiss = NO;
//        [updateAlert show];
//    }
    
    
}

-(void)TuLONG{
    self.view.alpha = 0;
    
//    tulongViewController *showImageViewCtrol = [[tulongViewController alloc] init];
//    [self.navigationController pushViewController:showImageViewCtrol animated:YES];
//    self.navigationController.navigationBarHidden = YES;
//
//    return;;
    
    
    
    
    
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    TulongToCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    TulongToCtrol.IsVertify = YES;//是否为验证账号，验证账号的话 点击返回直接到登录界面
    //屠龙
    NSString *name = [KeepAppBox checkValueForkey:kLoginUserName];
    NSString *password = [KeepAppBox checkValueForkey:kLoginPassWord];
    
#pragma mark - 测试版 打开或者注释这一行即可。
    //测试版 打开或者注释这一行即可。
    //[NFUserEntity shareInstance].vertifyUrl = @"http://192.168.50.31:8080/#/?username=15950392199&password=123qwe";
    
    //[NFUserEntity shareInstance].vertifyUrl  @"http://tulong.maxxiang.com/newtower/#/?username=15950392199&password=123qwe";
    //[NFUserEntity shareInstance].vertifyUrl = @"https://www.baidu.com";
    NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
    NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
    NSString *newUserAgent = [[NFUserEntity shareInstance].vertifyUrl stringByAppendingString:[NSString stringWithFormat:@"&type=%@_%@",IOSTong,currentVersion]];
    [NFUserEntity shareInstance].vertifyUrl = newUserAgent;
    
    
    //[NFUserEntity shareInstance].vertifyUrl = @"http://tulong.maxxiang.com/newtower/test-new/#/";
    
    TulongToCtrol.requestUrl = [NFUserEntity shareInstance].vertifyUrl?[NFUserEntity shareInstance].vertifyUrl:@"http://tulong.maxxiang.com/";
    TulongToCtrol.showTitle = @"塔防数据";
    
    //[TulongToCtrol tulongrequest];
//    TulongToCtrol.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, kStatusBarHeight, SCREEN_WIDTH, SCREEN_HEIGHT - kStatusBarHeight - HitoSafeAreaHeight)];
//    [self.view addSubview:TulongToCtrol.webView];
    
    [self.navigationController pushViewController:TulongToCtrol animated:YES];
    
    
    return;
    
    //TulongToCtrol.webView.alpha = 0.5;
    __weak typeof(self) weakSelf = self;
    [TulongToCtrol.webView evaluateJavaScript:@"navigator.userAgent" completionHandler:^(id result, NSError *error) {
        
        //@"native_iOSTong"
        
        NSString *userAgent = result;
        NSString *newUserAgent = [userAgent stringByAppendingString:IOSTong];
        
        //            NSDictionary *dictionary = [NSDictionary dictionaryWithObjectsAndKeys:newUserAgent, @"UserAgent", nil];
        //            [[NSUserDefaults standardUserDefaults] registerDefaults:dictionary];
        //            [[NSUserDefaults standardUserDefaults] synchronize];
        
        if (@available(iOS 9.0, *)) {
            [TulongToCtrol.webView setCustomUserAgent:newUserAgent];
        } else {
            [TulongToCtrol.webView setValue:newUserAgent forKey:@"applicationNameForUserAgent"];
        }
        
        //            NSDictionary *dictionary = [NSDictionary dictionaryWithObjectsAndKeys:newUserAgent, @"UserAgent", nil];
        //            [[NSUserDefaults standardUserDefaults] registerDefaults:dictionary];
        
        // [strongSelf -> _webView loadRequest:webRequest];
        
        //[TulongToCtrol.webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:[NFUserEntity shareInstance].vertifyUrl?[NFUserEntity shareInstance].vertifyUrl:@"http://tulong.maxxiang.com/"]]];
        
        [self.navigationController pushViewController:TulongToCtrol animated:YES];
        
        
//        [TulongToCtrol.webView evaluateJavaScript:@"navigator.userAgent" completionHandler:^(id result, NSError *error) {
//
//            DLog(@"userAgent :%@", result);
//            NSString *tulongString = result;
//            if (![tulongString containsString:@"native_iOSTong"]) {
//                [TulongToCtrol.webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:[NFUserEntity shareInstance].vertifyUrl?[NFUserEntity shareInstance].vertifyUrl:@"http://tulong.maxxiang.com/"]]];
//                [self TuLONG];
//            }else{
//
//                [self.navigationController pushViewController:TulongToCtrol animated:YES];
//            }
//
//        }];
//
//
//        [TulongToCtrol.webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:[NFUserEntity shareInstance].vertifyUrl?[NFUserEntity shareInstance].vertifyUrl:@"http://tulong.maxxiang.com/"]]];
        
    }];
}

-(void)initTCPSocket{
    
    tcpSocketModel = [GCDAsyncSocketCommunicationManager sharedInstance];
    socketRequest = [SocketRequest share];
    tcpSocketModel.socketDelegate = self;
    
}

#pragma mark - socket代理
-(void)socketDidConnect{
    NSLog(@"socket连上了");
}

-(void)socketReadedData:(id)data forType:(GACRequestType)type{
    if(type == GACRequestType_bindSuccess){
        NSLog(@"绑定成功");
    }
}


-(void)aaa{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = YES;
    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

-(void)initUI{
    //headView
    headView = [[[NSBundle mainBundle]loadNibNamed:@"MineTableHeadView" owner:nil options:nil] firstObject];
    if (SCREEN_WIDTH <=375 && HitoSafeAreaHeight == 0) {
        headView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 260);
    }else if(SCREEN_WIDTH > 375 ){
        headView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 290);
    }
    headView.nickNameWidthConstaint.constant = SCREEN_WIDTH/3;//设置昵称宽度约束
    homeTableView.tableHeaderView = headView;
    [headView.monthBtn addTarget:self action:@selector(chooseMonth) forControlEvents:(UIControlEventTouchUpInside)];
    NSDate *currentDate = [NSDate date];//获取当前时间，日期
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//    [dateFormatter setDateFormat:@"MM"];
    [dateFormatter setDateFormat:@"M"];
    NSString *monthString = [dateFormatter stringFromDate:currentDate];
    
    //每个月一号 查询上个月的数据
    NSDateFormatter *getTodayDateFormatter = [[NSDateFormatter alloc] init];
    [getTodayDateFormatter setDateFormat:@"d"];
    NSString *todayString = [getTodayDateFormatter stringFromDate:currentDate];
    if ([todayString isEqualToString:@"1"]) {
        NSDateFormatter *yearDateFormatter = [[NSDateFormatter alloc] init];
        [yearDateFormatter setDateFormat:@"YYYY"];
        NSString *yearString = [yearDateFormatter stringFromDate:currentDate];
        NSDateFormatter *monthDateFormatter = [[NSDateFormatter alloc] init];
        [monthDateFormatter setDateFormat:@"M"];
        NSString *monthStringg = [monthDateFormatter stringFromDate:currentDate];
        NSString *finalMonthString = [NSString stringWithFormat:@"%d",[monthStringg integerValue]>1?[monthStringg integerValue]-1:[monthStringg integerValue]];
        dateString = [NSString stringWithFormat:@"%@-%@-01",yearString,finalMonthString];
        //将图标也设置为当月的
        monthString = finalMonthString;
    }
    
    monthDict = @{@"1":@"一月",@"2":@"二月",@"3":@"三月",@"4":@"四月",@"5":@"五月",@"6":@"六月",@"7":@"七月",@"8":@"八月",@"9":@"九月",@"10":@"十月",@"11":@"十一月",@"12":@"十二月"};
    NSString *imageString = [monthDict objectForKey:monthString];
//    [headView.monthBtn setTitle:[NSString stringWithFormat:@"%@月",monthString] forState:(UIControlStateNormal)];
    [headView.monthBtn setTitle:@"" forState:(UIControlStateNormal)];
    [headView.monthBtn setImage:[UIImage imageNamed:imageString] forState:(UIControlStateNormal)];
    ViewRadius(headView.headImageView, headView.headImageView.frame.size.width/2);
    headView.backgroundImageV.backgroundColor = [UIColor whiteColor];
    ViewRadius(headView.backgroundImageV, headView.backgroundImageV.frame.size.width/2);
    //点击headview 1098878361
    [headView.headImageView afterClickHeadImage:^{
        SGPhoto *temp = [[SGPhoto alloc] init];
        temp.identifier = @"";
        temp.thumbnail = [NFUserEntity shareInstance].mineHeadViewImage?[NFUserEntity shareInstance].mineHeadViewImage:[UIImage imageNamed:@"联系人默认头像"];
        temp.fullResolutionImage = [NFUserEntity shareInstance].mineHeadViewImage?[NFUserEntity shareInstance].mineHeadViewImage:[UIImage imageNamed:@"联系人默认头像"];
        HDPictureShowViewController *showImageViewCtrol = [[HDPictureShowViewController alloc] init];
        showImageViewCtrol.imageUrlList = @[temp];
        showImageViewCtrol.mainImageIndex = 0;
        showImageViewCtrol.isLuoYang = YES;
        showImageViewCtrol.isNeedNavigation = NO;
        [self.navigationController pushViewController:showImageViewCtrol animated:YES];
        self.navigationController.navigationBarHidden = YES;
    }];
//    ViewBorderRadius(headView.headImageView, headView.headImageView.frame.size.width/2, 10, [UIColor whiteColor]);
    
    //cell底部引线
    homeTableView.separatorInset = UIEdgeInsetsMake( 0, SCREEN_WIDTH, 0, 0);
    
    [self createPickerView];
    
    UIButton *AddBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 30, 30)];
    [AddBtn setImage:[UIImage imageNamed:@"扫一扫我的"] forState:UIControlStateNormal];
    [AddBtn addTarget:self action:@selector(QRCodeClick) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *AddBtnItem = [[UIBarButtonItem alloc]initWithCustomView:AddBtn];
    //self.navigationItem.rightBarButtonItem = AddBtnItem;
    
    
    UIButton *payBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 30, 30)];
    [payBtn setImage:[UIImage imageNamed:@"xufei"] forState:UIControlStateNormal];
    [payBtn addTarget:self action:@selector(payBtnClick) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *payBtnItem = [[UIBarButtonItem alloc]initWithCustomView:payBtn];
    //self.navigationItem.leftBarButtonItem = payBtnItem;
    
    UIButton *noticeBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 50, 30)];
    [noticeBtn setTitle:@"语音" forState:(UIControlStateNormal)];
    //[noticeBtn setImage:[UIImage imageNamed:@"扫一扫我的"] forState:UIControlStateNormal];
    [noticeBtn addTarget:self action:@selector(noticeClick) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *noticeBtnItem = [[UIBarButtonItem alloc]initWithCustomView:noticeBtn];
    //self.navigationItem.rightBarButtonItem = noticeBtnItem;
    
}

-(void)noticeClick{
    
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NoiceStoryboard" bundle:nil];
    VoiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"VoiceViewController"];
    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

-(void)payBtnClick{
    
    if (![[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:@"weixin://"]]) {
        [SVProgressHUD showInfoWithStatus:@"请先安装微信客户端"];
        return;
    }
    
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】 为YES就是显示条款
    
    //后面拼接 token和registId 不同的人有不同的
    NSString *url = @"";
    //http://118.31.42.0:8080/kugou/public/mobile/main/apppay/registerid/191e35f7e01ee528161/token/545431140/id/8
    //url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appshowtime",YuMing];
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/apppay",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];
    //lastUrl = @"http://wxpay.weixin.qq.com/mch/pay/h5.v2.php";
    //需要加载的url
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"支付";
    toCtrol.IsPay = YES;
    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

-(void)QRCodeClick{
    //跳转扫描二维码
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NFQRCodeStoryboard" bundle:nil];
    QRCodeScanViewController * qrcodeScanVC = [sb instantiateViewControllerWithIdentifier:@"QRCodeScanViewController"];
    [self.navigationController pushViewController:qrcodeScanVC animated:YES];
}

-(void)initSetting{
    //当为自动登录 则需要显示开机动画
    if ([NFUserEntity shareInstance].IsAutoLogin) {
        self.navigationController.navigationBarHidden = YES;
        [[UIApplication sharedApplication] setStatusBarHidden:YES withAnimation:UIStatusBarAnimationFade];
        HUDImageView_ = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
        HUDImageView_.contentMode = UIViewContentModeScaleToFill;
        UIImage *image = [UIImage sd_animatedGIFNamed:@"开机动画片"];
        NSString *kaijiAnimalString =@"https://xintan.oss-cn-beijing.aliyuncs.com/kaiji_6.gif";
        if (SCREEN_WIDTH == 414 || HitoSafeAreaHeight > 0) {
            kaijiAnimalString =@"https://xintan.oss-cn-beijing.aliyuncs.com/kaiji_6p.gif";
        }
        image = [UIImage sd_animatedGIFWithData:[NSData dataWithContentsOfURL:[NSURL URLWithString:kaijiAnimalString]]];
        HUDImageView_.image = image;
        //    [HUDImageView_ setAnimationImages:@[imageA,imageB,imageC,imageD,imageE,imageF,imageG]];
        [self.view addSubview:HUDImageView_];
        //    HUDImageView_.animationDuration = 3;
        //    HUDImageView_.animationRepeatCount = 0;
        //    [HUDImageView_ startAnimating];
        layer =[[CountDownLayer alloc] initWithFrame:CGRectMake(SCREEN_WIDTH - 52, 10, 42, 42) countDown:3];
        UIWindow *win = [[[UIApplication sharedApplication] windows] firstObject];
        [self.view addSubview:layer];
        __weak typeof(self)weakSelf=self;
        layer.finlishAction = ^{
            __strong typeof(weakSelf)strongSelf=weakSelf;
            //        [HUDImageView_ stopAnimating];
            [strongSelf -> HUDImageView_ removeFromSuperview];
            //            dispatch_async(dispatch_get_main_queue(), ^(void) {
            weakSelf.navigationController.navigationBarHidden = NO;
            [[UIApplication sharedApplication] setStatusBarHidden:NO withAnimation:UIStatusBarAnimationFade];
            //等动画加载结束 再设置和请求数据
            [weakSelf initUI];
            [weakSelf homeRequestFirst:dateString];
            
            if (IsCheckUpdate) {
                //        [self checkAppUpdate];//检查版本更新
                //检查版本更新
                [[CCAppManager sharedInstance]configureApp];
                [[NSNotificationCenter defaultCenter] addObserver:weakSelf selector:@selector(shouldUpdateApp:) name:kNotificationAppShouldUpdate object:nil];
            }
            //自动登录完 看看是不是需要跳转
            if ([NFUserEntity shareInstance].jumpType != JumpTypeGeneral) {
                NSLog(@"\n\n\n  != JumpTypeGenera != JumpTypeGenera != JumpTypeGenera \n\n\n");
                UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
                ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
                toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
                //后面拼接 token和registId 不同的人有不同的
                ////http://118.31.42.0/kugou/public/mobile/sender/senderlist/registerid/123/token/123/date/2018-07-01
                NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/appvisitor";
                url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appvisitor",YuMing];
                if ([NFUserEntity shareInstance].jumpType == JumpTypeYestoday) {//昨日收益
                    //url = @"http://118.31.42.0/kugou/public/mobile/main/pushincomenews";
                    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushincomenews",YuMing];
                    toCtrol.showTitle = @"昨日收益";
                }else if ([NFUserEntity shareInstance].jumpType == JumpTypeAllWebRank){//全网排行
                    //url = @"http://118.31.42.0/kugou/public/mobile/main/pushordernews";
                    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushordernews",YuMing];
                    toCtrol.showTitle = @"全网排行";
                }else if ([NFUserEntity shareInstance].jumpType == JumpTypeShortVideoCount){//短视频
                    //url = @"";
                    toCtrol.showTitle = @"短视频";
                    return;
                }else if ([NFUserEntity shareInstance].jumpType == JumpTypeDailyPush){//工会日常推送
                    //url = @"";
                    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
                    ShowTextViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ShowTextViewController"];
                    toCtrol.showTitle = @"工会日常推送";
                    toCtrol.showText = [NFUserEntity shareInstance].dailyPushText;
                    toCtrol.messageId = [NFUserEntity shareInstance].jumpId;
                    [weakSelf.navigationController pushViewController:toCtrol animated:YES];
                    return;
                }else if ([NFUserEntity shareInstance].jumpType == JumpTypeLiveTime){//开播提醒
                    //url = @"http://118.31.42.0/kugou/public/mobile/main/pushtimenews";
                    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushtimenews",YuMing];
                    toCtrol.showTitle = @"开播提醒";
                }else if ([NFUserEntity shareInstance].jumpType == JumpTypeSenderPush){//土豪提醒
                    //url = @"http://118.31.42.0/kugou/public/mobile/sender/senderpush";
                    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/sender/senderpush",YuMing];
                    toCtrol.showTitle = @"金主详情";
                }
                
                //[NFUserEntity shareInstance].jumpId
                NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/id/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,[NFUserEntity shareInstance].jumpId];
                if ([NFUserEntity shareInstance].IsSuperMan) {
                    lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/id/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,[NFUserEntity shareInstance].jumpId];
                }
                //需要加载的url
                toCtrol.requestUrl = lastUrl;
                [weakSelf.navigationController pushViewController:toCtrol animated:YES];
            }
            //如果有3d touch 进来扫码，等0.5秒再跳转
            if([[NFUserEntity shareInstance].PushQRCode isEqualToString:@"1"]){
                __strong typeof(weakSelf)strongSelf=weakSelf;
                [weakSelf createDispatchWithDelay:0.3 block:^{
                    [strongSelf QRCodeClick];
                }];
            }
            
        };
    }else{
        [self initUI];
        [self homeRequestFirst:dateString];
        if (IsCheckUpdate) {
            //        [self checkAppUpdate];//检查版本更新
            //检查版本更新
            [[CCAppManager sharedInstance]configureApp];
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(shouldUpdateApp:) name:kNotificationAppShouldUpdate object:nil];
        }
    }
    
    
    
    
    
}


#pragma mark - 创建pickerView
-(void)createPickerView{
    NSInteger yearCount = 2018;
    NSMutableArray *firstArr = [NSMutableArray new];
    for (int i = 0; i<100; i++) {
        [firstArr addObject:[NSString stringWithFormat:@"%d",yearCount]];
        yearCount ++;
    }
    NSArray *arr = @[@"1月",@"2月",@"3月",@"4月",@"5月",@"6月",@"7月",@"8月",@"9月",@"10月",@"11月",@"12月"];
    pickV = [[PickerViewChose alloc] initWithFrame:CGRectMake(0, SCREEN_HEIGHT - 250 - HitoSafeAreaHeight, SCREEN_WIDTH, 250 + HitoSafeAreaHeight) FirstCompontArr:firstArr SecondCompont:arr ThirdCompont:@[] forthCompont:@[] rowHeight:50 ReturnEveryRowBlock:^(BOOL isSure,NSInteger firstRow, NSInteger secondRow, NSInteger thirdRow, NSInteger forthRow) {
        [UIView animateWithDuration:0.2 animations:^{
            //将某个tableview 经过动画缩小到一点
            pickV.frame = CGRectMake(0, SCREEN_HEIGHT, SCREEN_WIDTH, 0.1);
        } completion:^(BOOL finished) {
            pickV.frame = CGRectMake(0, SCREEN_HEIGHT - 250, SCREEN_WIDTH, 250);
            [backV_ removeFromSuperview];
        }];
        //日后exe
        if (isSure) {
//            [headView.monthBtn setTitle:[NSString stringWithFormat:@"%@",arr[secondRow]] forState:(UIControlStateNormal)];
            NSArray *arrr = @[@"1",@"2",@"3",@"4",@"5",@"6",@"7",@"8",@"9",@"10",@"11",@"12"];
        [headView.monthBtn setImage:[UIImage imageNamed:[monthDict objectForKey:arrr[secondRow]]] forState:(UIControlStateNormal)];
            //进行请求
            //2018-06-01//
            //获取今年 年份
            NSDate *currentDate = [NSDate date];//获取当前时间，日期
            NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
            [dateFormatter setDateFormat:@"YYYY"];
            NSString *year = [dateFormatter stringFromDate:currentDate];
            year = firstArr[firstRow];
            NSString *dateStr = [NSString stringWithFormat:@"%@-%@-01",year,[NSString stringWithFormat:@"%d",secondRow+1]];
            if (secondRow + 1 < 10) {
                dateStr = [NSString stringWithFormat:@"%@-%@-01",year,[NSString stringWithFormat:@"0%d",secondRow+1]];
            }
            dateString = [NSString stringWithFormat:@"%@",dateStr];
            [self homeRequestFirst:dateStr];
        }
    }];
    pickV.fontSizee = 20;
}

#pragma mark - 选择年月
-(void)chooseMonth{
    //将pickerview放到界面上去 backV_ secBackV
    backV_ = [[UIView alloc] initWithFrame:self.view.bounds];
    backV_ = [[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
    backV_.backgroundColor = [UIColor clearColor];
    UIWindow *win = [[[UIApplication sharedApplication] windows] firstObject];
    [win addSubview:backV_];
    
    secBackV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
    secBackV.backgroundColor = [UIColor blackColor];
    secBackV.alpha = 0.5;
    [backV_ addSubview:secBackV];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBackgroundClickk)];
    [secBackV addGestureRecognizer:tap];
    
    [backV_ addSubview:pickV];
    
}

-(void)tapBackgroundClickk{
    [UIView animateWithDuration:0.2 animations:^{
        //将某个tableview 经过动画缩小到一点
        pickV.frame = CGRectMake(0, SCREEN_HEIGHT, SCREEN_WIDTH, 0.1);
    } completion:^(BOOL finished) {
        pickV.frame = CGRectMake(0, SCREEN_HEIGHT - 250, SCREEN_WIDTH, 250);
        [backV_ removeFromSuperview];
    }];
}

/** 点击图片回调 */
- (void)cycleScrollView:(CycleScrollView *)cycleScrollView didSelectItemAtIndex:(NSInteger)index
{
    //跳转到新闻详情页
//    homeNewsListEntity *entity = homeFocusEntityList_[index];
//    NewsWebViewController *toCtrol = [[NewsWebViewController alloc] init];
//    toCtrol.newsTitle = entity.newsTitle;
//    toCtrol.newsURL = entity.newsHtml;
//    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

#pragma mark tableView Delegate
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if (0 == section)
    {
        return 0.0f;
    }
    return 8.0f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section
{
    return 0.0f;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if (3 == section)
    {
        return recommendArr_.count;
    }
    else
    {
        return 1;
//        return 7;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (0 == indexPath.section)
    {
        return SCREEN_WIDTH*0.93;
    }
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString * cellIdentifier = nil;
    if (indexPath.section == 0)
    {
        if (![NFUserEntity shareInstance].isShowProcess) {
            //隐藏我的进度
            cellIdentifier = @"SecNewHomeTableViewCell";
            SecNewHomeTableViewCell  * cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
            if (cell == nil) {
                cell = [[[NSBundle mainBundle]loadNibNamed:@"SecNewHomeTableViewCell" owner:nil options:nil]firstObject];
            }
            [cell.myMessageBtn addTarget:self action:@selector(messageClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.myVistorBtn addTarget:self action:@selector(vistorClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.myLiveTimeBtn addTarget:self action:@selector(liveTimeClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.myEarnBtn addTarget:self action:@selector(earnClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.mySenderBtn addTarget:self action:@selector(senderClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.settingBtn addTarget:self action:@selector(settingClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.realSongBtn addTarget:self action:@selector(realSongClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.waterMarkBtn addTarget:self action:@selector(waterMarClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.searchBtn addTarget:self action:@selector(searchClick) forControlEvents:(UIControlEventTouchUpInside)];
            if (messageArr.count == 6) {
                cell.messageLabel.text = messageArr[0];
                cell.vistorLabel.text = messageArr[1];
                cell.timeLabel.text = messageArr[2];
                cell.earnLabel.text = messageArr[3];
                cell.senderLabel.text = messageArr[4];
                cell.reallabel.text = [messageArr[5] length] > 0?messageArr[5]:@"0";
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }else{
            //显示我的进度
            cellIdentifier = @"NewHomeTableViewCell";
            NewHomeTableViewCell  * cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
            if (cell == nil) {
                cell = [[[NSBundle mainBundle]loadNibNamed:@"NewHomeTableViewCell" owner:nil options:nil]firstObject];
            }
            [cell.myMessageBtn addTarget:self action:@selector(messageClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.myVistorBtn addTarget:self action:@selector(vistorClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.myLiveTimeBtn addTarget:self action:@selector(liveTimeClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.myEarnBtn addTarget:self action:@selector(earnClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.mySenderBtn addTarget:self action:@selector(senderClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.myProcessBtn addTarget:self action:@selector(processClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.settingBtn addTarget:self action:@selector(settingClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.realSongBtn addTarget:self action:@selector(realSongClick) forControlEvents:(UIControlEventTouchUpInside)];
            [cell.waterMarkBtn addTarget:self action:@selector(waterMarClick) forControlEvents:(UIControlEventTouchUpInside)];
            if (messageArr.count == 7) {
                cell.messageLabel.text = messageArr[0];
                cell.vistorLabel.text = messageArr[1];
                cell.timeLabel.text = messageArr[2];
                cell.earnLabel.text = messageArr[3];
                cell.senderLabel.text = messageArr[4];
                cell.processlabel.text = messageArr[5];
                cell.realLabel.text = messageArr[6];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            return cell;
        }
        
    }
    return nil;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [homeTableView deselectRowAtIndexPath:[homeTableView indexPathForSelectedRow] animated:YES];
}

#pragma mark - 盗号查询
-(void)searchClick{
    //http://118.31.42.0:8080/kugou/public/mobile/main/appshowersearch/registerid/191e35f7e01ee528161/token/161269418
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
    //后面拼接 token和registId 不同的人有不同的
    ////http://118.31.42.0/kugou/public/mobile/sender/senderlist/registerid/123/token/123/date/2018-07-01
    //http://maxxiang.com/kugou/public/mobile/main/appshowersearch/registerid/13065ffa4e5fbd1e8ca/token/938078424/date/2018-11-01?tdsourcetag=s_pctim_aiomsg
    NSString *url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appshowersearch",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@?tdsourcetag=s_pctim_aiomsg",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,dateString];
    }
    //需要加载的urlfpush
    
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"盗号查询";
    [self.navigationController pushViewController:toCtrol animated:YES];
}

//messageClick vistorClick liveTimeClick earnClick senderClick processClick settingClick
#pragma mark - 我的消息
-(void)messageClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NewHomeStoryboard" bundle:nil];
    MessageLookViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"MessageLookViewController"];
    [self.navigationController pushViewController:toCtrol animated:YES];
}

#pragma mark - 我的访客
-(void)vistorClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
    //后面拼接 token和registId 不同的人有不同的
    ////http://118.31.42.0/kugou/public/mobile/sender/senderlist/registerid/123/token/123/date/2018-07-01
    NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/appvisitor";
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appvisitor",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,dateString];
    }
    //需要加载的url
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"我的访客";
    [self.navigationController pushViewController:toCtrol animated:YES];
}

#pragma mark - 我的时长
-(void)liveTimeClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】 为YES就是显示条款
    
    //后面拼接 token和registId 不同的人有不同的
    NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/appshowtime";
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appshowtime",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,dateString];
    }
    //需要加载的url
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"我的时长";
    [self.navigationController pushViewController:toCtrol animated:YES];
}

#pragma mark - 我的收益
-(void)earnClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
    
    //后面拼接 token和registId 不同的人有不同的
    NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/appincome";
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appincome",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];        //需要加载的url
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,dateString];
    }
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"我的收益";
    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

#pragma mark - 我的土豪
-(void)senderClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
    
    //后面拼接 token和registId 不同的人有不同的
    NSString *url = @"http://118.31.42.0/kugou/public/mobile/sender/senderlist";
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/sender/senderlist",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,dateString];
    }
    //需要加载的url
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"我的金主";
    [self.navigationController pushViewController:toCtrol animated:YES];
}
#pragma mark - 我的进度
-(void)processClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
    //后面拼接 token和registId 不同的人有不同的
    NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/appprogress";
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appprogress",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,dateString];
    }
    //需要加载的url
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"我的进度";
    [self.navigationController pushViewController:toCtrol animated:YES];
}

#pragma mark - 设置
-(void)settingClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"MineStoryboard" bundle:nil];
    SetUpTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"SetUpTableViewController"];
    [self.navigationController pushViewController:toCtrol animated:YES];
}


#pragma mark - 真唱
//真唱数据的内页地址  main/apprealsong   传registerid  token  date
-(void)realSongClick{
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
    //后面拼接 token和registId 不同的人有不同的
    NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/apprealsong";
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/apprealsong",YuMing];
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,dateString];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/date/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,dateString];
    }
    //需要加载的url
    toCtrol.requestUrl = lastUrl;
    toCtrol.showTitle = @"真唱";
    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

#pragma mark - 多人语音
-(void)waterMarClick{
    
    if(bangDingSuccess){
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NoiceStoryboard" bundle:nil];
        VoiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"VoiceViewController"];
        [self.navigationController pushViewController:toCtrol animated:YES];
    }else{
        [SVProgressHUD showInfoWithStatus:@"请稍后重试"];
        
        
    }
    
    
    //MarkWaterTableViewController
//    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NewHomeStoryboard" bundle:nil];
//    MarkWaterTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"MarkWaterTableViewController"];
//    [self.navigationController pushViewController:toCtrol animated:YES];
    
    
    
}

#pragma mark - 去水印
-(void)requestWatermarks:(NSString *)WatermarkHttp{
    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:WatermarkHttp forKey:@"url"];
    [NFMineManager execute:@selector(requestWatermarksManager) target:self callback:@selector(requestWatermarksManagerCallBack:) args:sendDic,nil];
}

- (void)requestWatermarksManagerCallBack :(id)data
{
    [SVProgressHUD dismiss];
    if (data)
    {
        if ([data objectForKey:kWrongDlog])
        {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
            return;
        }
        else
        {
            [SVProgressHUD dismiss];
            UIAlertController *alt = [UIAlertController alertControllerWithTitle:@"温馨提示" message:@"去除水印成功" preferredStyle:UIAlertControllerStyleAlert];
            [alt addTextFieldWithConfigurationHandler:^(UITextField *textField){
                textField.placeholder = @"水印链接";
                textField.text = [data objectForKey:@"url"];
            }];
//            UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
            UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                UITextField *inputInfo = alt.textFields.firstObject;
            }];
//            [alt addAction:cancelAction];
            [alt addAction:okAction];
            [self presentViewController:alt animated:YES completion:nil];
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
}

#pragma mark - 退出登录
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


#pragma mark - 主页数据请求第一个
-(void)homeRequestFirst:(NSString *)dateStr{
    //return;
    if (IsRequestingFirst) {
        return;
    }
    IsRequestingFirst = YES;
    if (![NFUserEntity shareInstance].IsAutoLogin) {
        [SVProgressHUD show];
    }
//    // 验证token 如果验证失败 则
//    [self requestVertifytoken];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    if (dateStr) {
        [sendDic setObject:dateStr forKey:@"date"];
    }
    NSLog(@"主页数据请求第一个");
    bangDingSuccess = NO;
    [NewHomeManager execute:@selector(homeRequestFirstManager) target:self callback:@selector(homeRequestFirstCallBack:) args:sendDic,nil];
}
//今日收益 thirtydayIncome - today
//今日时长 thirtydayLivetime -  today
//我的访客
//我的时长 thirtydayLivetime 遍历month
//我的收益thirtydayIncome 遍历month
//我的土豪
- (void)homeRequestFirstCallBack:(id)data
{
    [self doneLoadingTableViewData];
    if (data && [data isKindOfClass:[NSDictionary class]]) {
        IsRequestingFirst = NO;
        if ([data objectForKey:kWrongDlog] && ![[[data objectForKey:@"code"] description] isEqualToString:@"2"]) {
            [SVProgressHUD dismiss];
            if ([[data objectForKey:kWrongDlog] isEqualToString:@"没有主播"]) {
//                [SVProgressHUD showInfoWithStatus:@"您已在其他设备登录，如非本人操作，请及时更改密码!"];
            }else{
                //[SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
                //暂无数据、返回报错的情况 将数据设置为0
                if ([NFUserEntity shareInstance].isShowProcess) {
                    messageArr = @[@"0",@"未统计",@"0小时0分",@"未统计",@"未统计",@"0",@"LV 0"];
                }else{
                    messageArr = @[@"0",@"未统计",@"0小时0分",@"未统计",@"未统计",@"0"];
                }
                headView.workdayLabel.text = @"0";//有效天数
                [homeTableView reloadData];
                //开小猜 继续请求
                [self homeRequestFirst:dateString];
            }
        }
        else
        {
            if ([[[data objectForKey:@"code"] description] isEqualToString:@"2"]) {
                UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"温馨提示" message:@"漫象数据个人版App现已于场控助手捆绑为统一账号。\n购买场控会员，赠送App免费使用\n漫象官网：maxxiang.com" preferredStyle:UIAlertControllerStyleAlert];
                UIAlertAction *actionSure = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
                    [self payBtnClick];
//                    [self createDispatchWithDelay:0.5 block:^{
//                        [NFUserEntity shareInstance].userId = @"";
//                        [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
//                        //            [KeepAppBox keepVale:@"" forKey:kLoginUserName];
//                        [NFUserEntity shareInstance].userName = @"";
//                        [NFUserEntity shareInstance].JPushId = @"";
//                        [NFUserEntity shareInstance].clientId = @"";
//                        [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
//                    }];
                    
                }];
                [alertController addAction:actionSure];
                [self presentViewController:alertController animated:YES completion:nil];
                
                return;
            }
            
//            今日收益 thirtydayIncome - today
            NSString *todayIncome;
//            今日时长 thirtydayLivetime -  today
            NSString *todayLivetime;
            //有效天数
            NSString *workDay;
//            我的访客 vistorByRoomid
            NSString *vistorByRoomid;
//            我的时长【小时】 thirtydayLivetime 遍历month
            NSString *totalLiveTimeHour;
//            我的时长【分钟】 thirtydayLivetime 遍历month
            NSString *totalLiveTimeMin;
//            我的收益thirtydayIncome 遍历month
            NSString *totalInCome;
//            我的土豪
            NSString *MySenderNum;
            //我的头像地址
            NSString *headUrl;
            //昵称
            NSString *nickname;
            //图标
            NSString *iconUrl;
            //我的进度
            NSString *process;
            //我的消息
            NSString *myMessage;
            //真唱数据
            NSString *realSong;
            MySenderNum = [NSString stringWithFormat:@"%@",[data objectForKey:@"thirtydaySenderNum"]];
            vistorByRoomid = [NSString stringWithFormat:@"%@",[data objectForKey:@"vistorByRoomid"]];
            workDay = [NSString stringWithFormat:@"%@",[data objectForKey:@"workDay"]?[data objectForKey:@"workDay"]:@"0"];
            id obj = [data objectForKey:@"starinfo"];
            NSDictionary *starInfo = [NSDictionary new];
            if ([obj isKindOfClass:[NSArray class]]) {
                NSArray *arr = obj;
                starInfo = [arr firstObject];
            }else{
                starInfo = [data objectForKey:@"starinfo"];
            }
            
            headUrl = [starInfo objectForKey:@"userlogo"];
            nickname = [starInfo objectForKey:@"nickname"];
            iconUrl = [starInfo objectForKey:@"badgeicon"];
            
            NSDictionary *incomInfo = [data objectForKey:@"thirtydayIncome"];
            //进日收益
            NSString *todayIn = [incomInfo objectForKey:@"today"];
            CGFloat todayInCount = [todayIn floatValue];
            todayInCount = todayInCount/10000;
            NSString *todayInCountString = [self formatFloat:todayInCount];
            todayIncome = [self formatFloat:[todayInCountString floatValue]];
//            todayIncome = [NSString stringWithFormat:@"%@万新币",[self formatFloat:[todayInCountString floatValue]]];
            //总收益
            CGFloat totalIncom = 0;
            NSArray *totalIncomArr = [incomInfo objectForKey:@"month"];
            for (NSDictionary *incomDict in totalIncomArr) {
                NSString *income = [incomDict objectForKey:@"income"];
                totalIncom += [income floatValue];
            }
//            totalIncom = [self formatFloat:totalIncom];
            totalIncom = totalIncom/10000;
            NSString *totalIncomString = [self formatFloat:totalIncom];
            totalInCome = [NSString stringWithFormat:@"%@万星币",[self formatFloat:[totalIncomString floatValue]]];
            //直播时长
            NSDictionary *liveinfo = [data objectForKey:@"thirtydayLivetime"];
            todayLivetime = [liveinfo objectForKey:@"today"];
            NSInteger totalTime = 0;
            NSArray *totalLiveArr = [liveinfo objectForKey:@"month"];
            for (NSDictionary *liveDict in totalLiveArr) {
                totalTime += [[liveDict objectForKey:@"liveminute"] integerValue];
            }
            totalLiveTimeHour = [NSString stringWithFormat:@"%d",totalTime/60];
            totalLiveTimeMin = [NSString stringWithFormat:@"%d",totalTime%60];
            //有效天数  monthActiveDay
            workDay = [[data objectForKey:@"monthActiveDay"] description];
//            if([workDay integerValue] == 0){
//                workDay = [NSString stringWithFormat:@"%d",totalLiveArr.count];
//            }
            //process 进度
            NSDictionary *processDict = [data objectForKey:@"starProgress"];
            process = [processDict objectForKey:@"level"];
            //消息个数
            myMessage = [NSString stringWithFormat:@"%@",[data objectForKey:@"starmess"]];
            
            NSInteger realCount = 0;//真唱数据
            NSArray *realSongArr = [data objectForKey:@"monthLevelNum"];
            for (NSDictionary *dict in realSongArr) {
                realCount += [[dict objectForKey:@"count"] integerValue];
            }
            realSong = [NSString stringWithFormat:@"%ld",realCount];
            if ([NFUserEntity shareInstance].isShowProcess) {
                messageArr = @[myMessage,vistorByRoomid,[NSString stringWithFormat:@"%@小时%@分",totalLiveTimeHour,totalLiveTimeMin],totalInCome,MySenderNum,[NSString stringWithFormat:@"LV %@",process],realSong];
            }else{
                messageArr = @[myMessage,vistorByRoomid,[NSString stringWithFormat:@"%@小时%@分",totalLiveTimeHour,totalLiveTimeMin],totalInCome,MySenderNum,realSong];
            }
            //刷新cell中的信息
            [homeTableView reloadData];
            
            //主播当前详情
            headView.nickNameLabel.text = nickname;
            [headView.iconImageV sd_setImageWithURL:[NSURL URLWithString:iconUrl]];
//            [headView.headImageView sd_setImageWithURL:[NSURL URLWithString:headUrl]];
            [headView.headImageView ShowHeadImageWithUrlStr:headUrl withUerId:nil completion:^(BOOL success, UIImage *image) {
                [NFUserEntity shareInstance].mineHeadViewImage = image;
            }];
            [NFUserEntity shareInstance].mineHeadViewImage =headView.headImageView.image;
            headView.todayReceiveLabel.text = todayIncome;//今日收益
            headView.todayTimeLabel.text = todayLivetime;//今日时长
            headView.workdayLabel.text = workDay;//有效天数
            
            
            //NSDictionary *starinfoDict = [data objectForKey:@"starinfo"];
            //绑定语音
            if([processDict objectForKey:@"roomid"]){
                [socketRequest bangDingWithRoomId:[processDict objectForKey:@"roomid"]];
                bangDingSuccess = YES;
            }
            
            
            [SVProgressHUD dismiss];
        }
    }
    else
    {
        [SVProgressHUD dismiss];
        //空的话
        if ([NFUserEntity shareInstance].isShowProcess) {
            messageArr = @[@"0",@"未统计",@"0小时0分",@"未统计",@"未统计",@"0",@"LV 0"];
        }else{
            messageArr = @[@"0",@"未统计",@"0小时0分",@"未统计",@"未统计",@"0"];
        }
        [homeTableView reloadData];
    }
}

#pragma mark - 保留小数点
- (NSString *)formatFloat:(float)f
{
    if (fmodf(f, 1)==0) {//如果有一位小数点
        return [NSString stringWithFormat:@"%.0f",f];
    } else if (fmodf(f*10, 1)==0) {//如果有两位小数点
        return [NSString stringWithFormat:@"%.1f",f];
    } else {
        return [NSString stringWithFormat:@"%.2f",f];
    }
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


#pragma mark -
//- (void)getIPManager
//{
//    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
//    [LoginManager execute:@selector(getIPManagerManager) target:self callback:@selector(getIPManagerCallBack:) args:sendDic,nil];
//}
//
//- (void)getIPManagerCallBack:(id)data{
//    if (data) {
//        NSDictionary *dict = data;
//        NSDictionary *ipDict = [dict objectForKey:@"data"];
//        if ([[ipDict objectForKey:@"city"] containsString:@""]) {
//            NSLog(@"");
//        }else{
//            NSLog(@"");
//        }
//    }
//}


#pragma mark - 请求验证token
-(void)requestVertifytoken{
    //http://118.31.42.0/kugou/public/index.php/mobile/login/checkRegisterid/token/123/registerid/123
//    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];//极光id
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    [LoginManager execute:@selector(requestVertifytokenManager) target:self callback:@selector(requestVertifytokenCallBack:) args:sendDic,nil];
}

- (void)requestVertifytokenCallBack:(id)data
{
    if (data) {
        if ([data objectForKey:kWrongDlog]) {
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
//            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
//            [self createDispatchWithDelay:1 block:^{
//                //登录失败 返回登录界面
//                [NFUserEntity shareInstance].userId = @"";
//                [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
//                [NFUserEntity shareInstance].userName = @"";
//                [NFUserEntity shareInstance].JPushId = @"";
//                [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
//            }];
        }
        else
        {
            //[SVProgressHUD dismiss];
        }
    }
    else
    {
        //[SVProgressHUD dismiss];
    }
    //    [self doneLoadingTableViewData];
}

#pragma mark - exe首页接口
//- (void)getHomeFocusList
//{
//    [SVProgressHUD show];
//    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
//    //根据接口添加是否需要直接取出缓存
//    BOOL needGetCache = needReloading_;
//    NSString *needGetCacheStr = needGetCache? @"1":@"0";
//
//    [NewHomeManager execute:@selector(homeFocusListtManager) target:self callback:@selector(homeFocusListCallBack:) args:sendDic,needGetCacheStr,nil];
//}
//
//- (void)homeFocusListCallBack:(id)data
//{
//    if (data) {
//        if ([data objectForKey:kWrongDlog]) {
//            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
//        }
//        else
//        {
//            [SVProgressHUD dismiss];
//        }
//    }
//    else
//    {
//        [SVProgressHUD dismiss];
//    }
//}

#pragma mark - 退出请求
-(void)requestQuit{
    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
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
                //            [KeepAppBox keepVale:@"" forKey:kLoginUserName];//名字不清空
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

#pragma mark - 请求到商店版本号
- (void)shouldUpdateApp:(NSNotification *)notification {
    
    
    [self CheckRequest];
    
    
//    NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
//    NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
//    CCAppVersionModel *versionModel =[CCAppManager sharedInstance].versionInfo;
//    NSLog(@"当前版本%@,商店版本%@",currentVersion,versionModel.version);
//    if ([currentVersion floatValue] < [versionModel.version floatValue])
//    {
////        NSString *cancelString = @"取消";
//        NotDismissAlertView *updateAlert = [[NotDismissAlertView alloc] initWithTitle:@"版本有更新" message:[NSString stringWithFormat:@"检测到新版本(%@),是否更新?",versionModel.version] delegate:self cancelButtonTitle:@"更新" otherButtonTitles:nil, nil];
//        updateAlert.notDisMiss = NO;
//        [updateAlert show];
//    }else{
//        NSLog(@"版本号好像比商店大噢!检测到不需要更新");
//    }
    //
    //[jqFmdb dropDatabase];
    //jq_columnNameArray
    //    jqFmdb = [JQFMDB shareDatabase:@"tongxun.sqlite"];
    //    NSArray *conversationArr = [jqFmdb jq_columnNameArray:@"huihualiebiao"];
    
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
    [refreshHeaderView_ egoRefreshScrollViewDataSourceDidFinishedLoading:homeTableView];
}

#pragma mark - 下拉刷新委托回调

//调用结束刷新和刷新列表
- (void)egoRefreshTableHeaderDidTriggerRefresh:(EGORefreshTableHeaderView*)view
{
    [self reloadTableViewDataSource];
    //自动登录设置为NO，显示转圈
    [NFUserEntity shareInstance].IsAutoLogin = NO;
    //此处刷新接口数据
    //[self getHomeFocusList];
//    [self jiaRefresh];
//    NSDate *currentDate = [NSDate date];//获取当前时间，日期
//    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
////    [dateFormatter setDateFormat:@"MM"];
//    [dateFormatter setDateFormat:@"M"];
//    NSString *monthString = [dateFormatter stringFromDate:currentDate];
////    [headView.monthBtn setTitle:[NSString stringWithFormat:@"%@月",monthString] forState:(UIControlStateNormal)];
//    
////    NSDate *currentDatee = [NSDate date];//获取当前时间，日期
//    NSDateFormatter *dateFormatterr = [[NSDateFormatter alloc] init];
//    [dateFormatterr setDateFormat:@"YYYY-MM"];
//    NSString *yearMonth = [dateFormatterr stringFromDate:currentDate];
//    dateString = [NSString stringWithFormat:@"%@-01",yearMonth];
//    
//    NSDateFormatter *getTodayDateFormatter = [[NSDateFormatter alloc] init];
//    [getTodayDateFormatter setDateFormat:@"d"];
//    NSString *todayString = [getTodayDateFormatter stringFromDate:currentDate];
//    if ([todayString isEqualToString:@"1"]) {
//        NSDateFormatter *yearDateFormatter = [[NSDateFormatter alloc] init];
//        [yearDateFormatter setDateFormat:@"YYYY"];
//        NSString *yearString = [yearDateFormatter stringFromDate:currentDate];
//        NSDateFormatter *monthDateFormatter = [[NSDateFormatter alloc] init];
//        [monthDateFormatter setDateFormat:@"M"];
//        NSString *monthStringg = [monthDateFormatter stringFromDate:currentDate];
//        NSString *finalMonthString = [NSString stringWithFormat:@"%d",[monthStringg integerValue]>1?[monthStringg integerValue]-1:[monthStringg integerValue]];
//        dateString = [NSString stringWithFormat:@"%@-%@-01",yearString,finalMonthString];
//        //如果为每个月1号 那么就修改month为上个月
//        monthString = finalMonthString;
//    }
//    [headView.monthBtn setImage:[UIImage imageNamed:[monthDict objectForKey:monthString]] forState:(UIControlStateNormal)];
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        [self homeRequestFirst:dateString];
    });
    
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

- (void)jiaRefresh
{
    dispatch_async(dispatch_get_main_queue(), ^(void) {
        [self doneLoadingTableViewData];
    });
}

- (void)dealloc
{
    _networkTitleScrollView.delegate = nil;
    _networkTitleScrollView = nil;
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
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
