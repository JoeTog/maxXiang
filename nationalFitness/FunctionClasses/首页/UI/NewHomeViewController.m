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
    
//    __weak IBOutlet UITableView *homeTableView;
    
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
    
    
    
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:YES];
    
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:YES];
    
    
    
}

- (void)viewDidLoad {
    //1411197154
    [super viewDidLoad];
    
    
    // Do any additional setup after loading the view.
    self.navigationItem.title = @"漫象数据";
    self.tabBarItem.title = @"漫象数据";
    
    
    
    
//    homeTableView.tableFooterView = [[UIView alloc]initWithFrame:CGRectZero];
//    self.tabBarController.edgesForExtendedLayout = UIRectEdgeNone;
//    self.view.backgroundColor = [UIColor whiteColor];
//    if (refreshHeaderView_ == nil)
//    {
//        EGORefreshTableHeaderView * refreshHeader = [[EGORefreshTableHeaderView alloc] initWithFrame:CGRectMake(0, 0 - homeTableView.bounds.size.height, homeTableView.frame.size.width, homeTableView.bounds.size.height)];
//        refreshHeader.delegate = self;
//        reloading_ = NO;
//        [homeTableView addSubview:refreshHeader];
//        refreshHeaderView_ = refreshHeader;
//    }
//    [refreshHeaderView_ refreshLastUpdatedDate];
//    needReloading_ = YES;
    
    
    
    
    //[self homeRequestFirst:dateString];
    
    
    
}



#pragma mark - tableViewDelegate & tableViewDateSource
//返回分区数
//-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
//    return 1;
//}
////返回分区行数
//-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
//    return 1;
//}
////每一行高度
//-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
//
//
//        return 300;
//
//}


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
