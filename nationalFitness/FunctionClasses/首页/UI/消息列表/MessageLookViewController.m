//
//  MessageLookViewController.m
//  nationalFitness
//
//  Created by joe on 2018/7/16.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "MessageLookViewController.h"
#import "EGORefreshTableHeaderView.h"
#import "NoMoreCellTableViewCell.h"
#import "Masonry.h"


@interface MessageLookViewController ()<UITableViewDelegate,UITableViewDataSource,UITableViewDelegate,UITableViewDataSource,EGORefreshTableHeaderDelegate>

@end

@implementation MessageLookViewController{
    
    __weak IBOutlet NFBaseTableView *messageTableV_;
    
    dailyAdminDCLListEntity *DCLEntity_;
    
    NSMutableArray *DCLList_;
    
    BOOL reloading_;
    BOOL needReloading_;
    //下滑到最后是否能刷新数据
    BOOL canRefreshLash_;
    //下滑到最后是否正在刷新
    BOOL isRefreshLashing_;
    
    EGORefreshTableHeaderView * refreshHeaderView_;
    
    BOOL IsShowMore;
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
//    [self getDCLList];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.title = @"消息";
    [self initUI];
    //
    DCLList_ = [NSMutableArray new];
    for (int i = 0; i<10; i++) {
        dailyAdminDCLListEntity *entity = [[dailyAdminDCLListEntity alloc] init];
        NSDate *currentDate = [NSDate date];//获取当前时间，日期
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateFormat:@"YYYY-M-dd"];
        NSString *dateString = [dateFormatter stringFromDate:currentDate];
        entity.createtime = dateString;
        entity.dclId = @"1";
        int a = arc4random()%10;
        if (a%2 == 0) {
            entity.status = @"1";
        }else{
            entity.status = @"0";
        }
        entity.title = @"您的金主xxx上线了，赶紧去直播吧!";
//        [DCLList_ addObject:entity];
    }
//    [messageTableV_ reloadData];
    messageTableV_.showsVerticalScrollIndicator = NO;
    messageTableV_.tableFooterView = [UIView new];
    messageTableV_.isNeed = YES;
    [self getDCLList];
    
}

-(void)initUI{
    if (refreshHeaderView_ == nil)
    {
        EGORefreshTableHeaderView * refreshHeader = [[EGORefreshTableHeaderView alloc] initWithFrame:CGRectMake(-15, 0 - self.view.bounds.size.height, self.view.frame.size.width, self.view.bounds.size.height)];
        refreshHeader.delegate = self;
        reloading_ = NO;
        [messageTableV_ addSubview:refreshHeader];
        refreshHeaderView_ = refreshHeader;
    }
    messageTableV_.clipsToBounds = NO;//当tableview的宽度小于刷新view的宽度 需要设置剪切为NO
    NSLog(@"%f",self.view.frame.size.width);
    [refreshHeaderView_ refreshLastUpdatedDate];
#pragma mark - 设置UIBarButtonItem返回
    UIButton *backBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 20, 34)];
    [backBtn setImage:[UIImage imageNamed:@"everyday1_return"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithCustomView:backBtn];
    self.navigationItem.leftBarButtonItem = backButtonItem;
    
    //    messageTableV_.separatorInset=UIEdgeInsetsMake(0,30, 0, 30);
    
}

#pragma mark - 推送列表请求
//http://118.31.42.0/kugou/public/index.php/mobile/star/starmess/registerid/171976fa8ad6e387fe0/token/319940639/isread/2/page/1/pagesize/10
- (void)getDCLList
{
    [SVProgressHUD show];
    IsShowMore = NO;//每次刷新 初始化 显示更多【当用户删除完消息后，刷新界面 那么展示的消息可能小于4】
    [self requestVertifytoken];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:@"1" forKey:@"page"];
    [sendDic setObject:@"10" forKey:@"pagesize"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
//    [sendDic setObject:@"1" forKey:@"isread"];
    [NewHomeManager execute:@selector(getDCLListManager) target:self callback:@selector(getDCLListManagerCallBack:) args:sendDic,nil];
}

- (void)getDCLListManagerCallBack:(id)data
{
    if (data)
    {
        if ([data isKindOfClass:[NSDictionary class]] && [data objectForKey:kWrongDlog]) {
//            [SVProgressHUD dismiss];
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
        }else{
            [SVProgressHUD dismiss];
            //dcl
            DCLList_ = [NSMutableArray new];
            DCLList_ = data;
            if ([DCLList_ count] == 10)
            {
                canRefreshLash_ = YES;
            }
            else
            {
                canRefreshLash_ = NO;
            }
            if (DCLList_.count == 0) {
                [messageTableV_ showNone];
            }else{
                [messageTableV_ removeNone];
            }
            [messageTableV_ reloadData];
        }
    }
    else
    {
        [SVProgressHUD dismiss];
        //[SVProgressHUD showErrorWithStatus:kDefaultMsg];
    }
    //下拉刷新变量设置成可刷新状态
    //    needReloading_ = NO;
    [self doneLoadingTableViewData];
}

#pragma mark -DCL请求分页
- (void)refreshGetDCLList
{
    [SVProgressHUD show];
    [self requestVertifytoken];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:[NSString stringWithFormat:@"%@",@(DCLList_.count / 10 + 1)] forKey:@"page"];
    [sendDic setObject:@"10" forKey:@"pagesize"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    [NewHomeManager execute:@selector(getDCLListManager) target:self callback:@selector(refreshgetDCLListManagerCallBack:) args:sendDic,nil];
}

- (void)refreshgetDCLListManagerCallBack:(id)data
{
    if (data)
    {
        if ([data isKindOfClass:[NSDictionary class]] && [data objectForKey:kWrongDlog]) {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
        }else{
            [SVProgressHUD dismiss];
            //dcl
            NSArray * arr = data;
            [DCLList_ addObjectsFromArray:arr];
            if ([arr count] == 10)
            {
                canRefreshLash_ = YES;
            }
            else
            {
                canRefreshLash_ = NO;
            }
            [messageTableV_ reloadData];
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kDefaultMsg];
    }
    isRefreshLashing_ = NO;
}

#pragma mark - 分页
- (void)refreshFromLast
{
    isRefreshLashing_ = YES;
    [self refreshGetDCLList];
}

- (void)backClicked
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - tableView Delegate
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    if (DCLList_.count >4 || IsShowMore) {
        IsShowMore = YES;
        return DCLList_.count + 1;
    }
    return DCLList_.count;
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 80;
    if (indexPath.section == DCLList_.count&&DCLList_.count >4) {
        return 44;
    }
    MessageEntity *entity = DCLList_[indexPath.section];
    CGFloat width = SCREEN_WIDTH - 95 - 30;
    NSDictionary *attributes = @{NSFontAttributeName:[UIFont systemFontOfSize:15]};
    CGFloat height = [entity.text boundingRectWithSize:CGSizeMake(width, 2000) options:NSStringDrawingUsesLineFragmentOrigin attributes:attributes context:nil].size.height;
    return 70 + (height - 20) + 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 10;
}

- (UIView *) tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tableView.bounds.size.width, 10)];
    
    [headerView setBackgroundColor:[UIColor clearColor]];
    return headerView;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0.1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    //分页请求数据
    static NSString* cellIdentifier = nil;
    if ([DCLList_ count] == indexPath.section && DCLList_.count >4) {
        //分页相关
        cellIdentifier = @"cell_more";
        NoMoreCellTableViewCell  * cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
        if (cell == nil) {
            cell = [[[NSBundle mainBundle]loadNibNamed:@"NoMoreCellTableViewCell" owner:nil options:nil]firstObject];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        //分页请求数据
        if (canRefreshLash_ && !isRefreshLashing_)
        {
            cell.titleLabel.text = @"加载更多...";
            [self performSelector:@selector(refreshFromLast) withObject:nil afterDelay:0.2f];
        }
        else if (!canRefreshLash_)
        {
            cell.titleLabel.text = @"没有更多了";
        }
        return cell;
    }
    
    cellIdentifier = @"MessageSecTableViewCell";
    MessageSecTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (!cell) {
        cell = [[[NSBundle mainBundle]loadNibNamed:@"MessageSecTableViewCell" owner:nil options:nil]firstObject];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    ViewBorderRadius(cell, 0, 1, UIColorFromRGB(0xc4c4c4));
    cell.messageEntity = DCLList_[indexPath.section];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == DCLList_.count&&DCLList_.count >4) {
        return;
    }
    //点击某个cell 先设置为已读
    MessageEntity *entity = DCLList_[indexPath.section];
    entity.isread = @"1";
    MessageSecTableViewCell *cell = (MessageSecTableViewCell *)[tableView cellForRowAtIndexPath:indexPath];
    cell.redImagev.hidden = YES;
    
//    DCLEntity_ = DCLList_[indexPath.section];
//    if ([DCLEntity_.status isEqualToString:@"2"]) {
//        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"DailyAdminStoryboard" bundle:nil];
//        MessageDetailTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"MessageDetailTableViewController"];
//        toCtrol.titleText = DCLEntity_.title;
//        toCtrol.dclId = DCLEntity_.dclId;
//        toCtrol.status =DCLEntity_.status;
//        [self.navigationController pushViewController:toCtrol animated:YES];
//    }else{
//        [self markedView:DCLEntity_.status];
//    }
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = NO;//显示pop按钮 【这个参数变成了 走加载网页逻辑 还是单纯显示条款逻辑】
    //后面拼接 token和registId 不同的人有不同的
    ////http://118.31.42.0/kugou/public/mobile/sender/senderlist/registerid/123/token/123/date/2018-07-01
    NSString *url = @"http://118.31.42.0/kugou/public/mobile/main/appvisitor";
    url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/appvisitor",YuMing];
    if ([entity.msgtype isEqualToString:@"1"]) {//昨日收益
        url = @"http://118.31.42.0/kugou/public/mobile/main/pushincomenews";
        url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushincomenews",YuMing];
        toCtrol.showTitle = @"昨日收益";
    }else if ([entity.msgtype isEqualToString:@"2"]){//全网排行
        url = @"http://118.31.42.0/kugou/public/mobile/main/pushordernews";
        url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushordernews",YuMing];
        toCtrol.showTitle = @"全网排行";
    }else if ([entity.msgtype isEqualToString:@"3"]){//短视频
        url = @"";
        toCtrol.showTitle = @"短视频";
        return;
    }else if ([entity.msgtype isEqualToString:@"4"]){//工会日常推送
        
        //http://%@/kugou/public/mobile/main/pushdaymes/registerid/161a3797c85f33089a4/token/256832018/id/45054
        url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushdaymes",YuMing];
        toCtrol.showTitle = @"工会日常推送";
        
        /*
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        ShowTextViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ShowTextViewController"];
        
        toCtrol.showText = entity.text;
        //设置已读
        if ([entity.isread isEqualToString:@"1"]) {
            toCtrol.messageId = entity.messageId;
        }
        [self.navigationController pushViewController:toCtrol animated:YES];
        return;
         */
    }else if ([entity.msgtype isEqualToString:@"5"]){//开播提醒
        url = @"http://118.31.42.0/kugou/public/mobile/main/pushtimenews";
        url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/main/pushtimenews",YuMing];
        toCtrol.showTitle = @"开播提醒";
    }else if ([entity.msgtype isEqualToString:@"6"]){//土豪提醒
        url = @"http://118.31.42.0/kugou/public/mobile/sender/senderpush";
        url = [NSString stringWithFormat:@"http://%@/kugou/public/mobile/sender/senderpush",YuMing];
        toCtrol.showTitle = @"金主提醒";
    }
    NSString *lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/id/%@",url,[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,entity.messageId];    //需要加载的url
    if ([NFUserEntity shareInstance].IsSuperMan) {
        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/id/%@",url,[NFUserEntity shareInstance].superRegisterId,[NFUserEntity shareInstance].clientId,entity.messageId];
    }
//    if([entity.msgtype isEqualToString:@"6"]){
//        lastUrl = [NSMutableString stringWithFormat:@"%@/registerid/%@/token/%@/senderid/%@",url,[JPUSHService registrationID]?[JPUSHService registrationID]:@"",[NFUserEntity shareInstance].clientId,entity.messageId];    //需要加载的url
//    }
    
    
    toCtrol.requestUrl = lastUrl;
    [self.navigationController pushViewController:toCtrol animated:YES];
}

-(NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return @"删除";
}

-(UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath{
    return UITableViewCellEditingStyleDelete;
}

-(void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    MessageEntity *entity = DCLList_[indexPath.section];
    if (editingStyle ==UITableViewCellEditingStyleDelete)
    {
        __weak typeof(self)weakSelf=self;
        [self delegateListWithId:entity.messageId Block:^(BOOL ret) {
            __strong typeof(weakSelf)strongSelf=weakSelf;
            if (ret) {
                [strongSelf -> DCLList_ removeObjectAtIndex:indexPath.section];
                [strongSelf -> messageTableV_ deleteSections:[NSIndexSet indexSetWithIndex:indexPath.section]
                              withRowAnimation:UITableViewRowAnimationFade];
                strongSelf -> messageTableV_.editing = NO;
            }
        }];
    }
}

#pragma mark - 删除消息
-(void)delegateListWithId:(NSString *)messageId Block:(ReturnResultBlock)block{
    if (self.returnResultBlock != block) {
        self.returnResultBlock = block;
    }
    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];//极光id
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    [sendDic setObject:messageId forKey:@"id"];
    [NewHomeManager execute:@selector(delegateListWithIdManager) target:self callback:@selector(delegateListWithIdCallBack:) args:sendDic,nil];
}

- (void)delegateListWithIdCallBack:(id)data{
    if (data)
    {
        if ([data isKindOfClass:[NSDictionary class]] && [[[data objectForKey:@"code"] description] isEqualToString:@"1"]) {
            [SVProgressHUD dismiss];
            self.returnResultBlock(YES);
        }else if([data objectForKey:kWrongDlog]){
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
            self.returnResultBlock(NO);
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kDefaultMsg];
        self.returnResultBlock(NO);
    }
}

#pragma mark - 已读
-(void)readedList:(NSString *)messageId{
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];//极光id
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    [sendDic setObject:messageId forKey:@"id"];
    [NewHomeManager execute:@selector(readedListManager) target:self callback:@selector(readedListManagerCallBack:) args:sendDic,nil];
}

- (void)readedListManagerCallBack:(id)data{
    if (data)
    {
//        if ([data objectForKey:kWrongDlog])
//        {
//            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
//            return;
//        }
    }
    else
    {
        
    }
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section < DCLList_.count) {
        return YES;
    }
    return NO;
}


//点击确定需要调用接口 让服务器知道已经查看了 callback后 pop
//标示已查看
- (void)markedView:(NSString *)status
{
    [SVProgressHUD show];
    
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:@"1" forKey:@"status"];
    
    //dclId
    [sendDic setObject:DCLEntity_.dclId forKey:@"dclId"];
    [sendDic setObject:[NFUserEntity shareInstance].userId forKey:@"userId"];
    
    [NewHomeManager execute:@selector(markedViewManager) target:self callback:@selector(markedViewManagerCallBack:) args:sendDic,nil];
    
    //请求已读
//    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"DailyAdminStoryboard" bundle:nil];
//    MessageDetailTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"MessageDetailTableViewController"];
//    toCtrol.titleText = DCLEntity_.title;
//    toCtrol.dclId = DCLEntity_.dclId;
//    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

- (void)markedViewManagerCallBack:(id)data
{
    if (data)
    {
        if ([data objectForKey:kWrongDlog]) {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
            
        }else{
            [SVProgressHUD dismiss];
            
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kDefaultMsg];
    }
    //下拉刷新变量设置成可刷新状态
    //    needReloading_ = NO;
    //    [self doneLoadingTableViewData];
}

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
            [SVProgressHUD dismiss];
        }
    }
    else
    {
        [SVProgressHUD dismiss];
    }
    //    [self doneLoadingTableViewData];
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
    
    [refreshHeaderView_ egoRefreshScrollViewDataSourceDidFinishedLoading:messageTableV_];
}

#pragma mark - 下拉刷新委托回调

//调用结束刷新和刷新列表
- (void)egoRefreshTableHeaderDidTriggerRefresh:(EGORefreshTableHeaderView*)view
{
    [self reloadTableViewDataSource];
    //此处刷新接口数据
    [self getDCLList];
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
