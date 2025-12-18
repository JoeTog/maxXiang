//
//  SetUpTableViewController.m
//  nationalFitness
//
//  Created by joe on 2018/7/16.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "SetUpTableViewController.h"
#import "CCAppManager.h"

@interface SetUpTableViewController ()

@end

@implementation SetUpTableViewController{
    
    __weak IBOutlet UIButton *quitBtn;
    
    //昨日收入switch
    __weak IBOutlet UISwitch *yesterdaySwitch;
    
    //全网排行switch
    __weak IBOutlet UISwitch *wholeNetSwitch;
    
    //短视频数量switch
    __weak IBOutlet UISwitch *shortVideoSwitch;
    
    //工会日常推送switch
    __weak IBOutlet UISwitch *dailyPushSwitch;
    
    //开播时间switch
    __weak IBOutlet UISwitch *liveTimeSwitch;
    
    //土豪推送switch
    __weak IBOutlet UISwitch *senderPushSwitch;
    
    //版本号
    __weak IBOutlet UILabel *versionLabel;
    
    
    
    NSInteger whitchSwitch;//操作的哪一个switch
    
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = @"设置";
    
    quitBtn.backgroundColor = MainColor;
    
    [self lookPushStateDetail];
    
    CCAppVersionModel *versionModel =[CCAppManager sharedInstance].versionInfo;
    NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
    NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
    versionLabel.text = currentVersion;
    
    
    
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = CGRectMake(0, 0, 40, 30);
    button.titleLabel.font = [UIFont systemFontOfSize:15];
    [button setTitle:@"" forState:UIControlStateNormal];
    [button setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    [button addTarget:self action:@selector(sureButtonClick) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithCustomView: button];
    self.navigationItem.rightBarButtonItem = item;
    
}

-(void)sureButtonClick{
    
    
            //去水印
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NewHomeStoryboard" bundle:nil];
    MarkWaterTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"MarkWaterTableViewController"];
    [self.navigationController pushViewController:toCtrol animated:YES];
    
    
}

#pragma mark - 昨日收益

- (IBAction)yesterdayEarnClick:(UISwitch *)sender {
    
    whitchSwitch = 1;
    
    [self changePushState:@"msg1" IsOpen:sender.isOn];
}

#pragma mark - 全网排行

- (IBAction)wholeNetClick:(UISwitch *)sender {
    whitchSwitch = 2;
    [self changePushState:@"msg2" IsOpen:sender.isOn];
}

#pragma mark - 短视频数量
- (IBAction)shortVedioCountClick:(UISwitch *)sender {
    whitchSwitch = 3;
    [self changePushState:@"msg3" IsOpen:sender.isOn];
}

#pragma mark - 工会日常推送

- (IBAction)gonghuiDailyPushClick:(UISwitch *)sender {
    whitchSwitch = 3;
    [self changePushState:@"msg4" IsOpen:sender.isOn];
}


#pragma mark - 开播时间推送

- (IBAction)liveTimePushClick:(UISwitch *)sender {
    whitchSwitch = 3;
    [self changePushState:@"msg5" IsOpen:sender.isOn];
}


#pragma mark - 土豪推送

- (IBAction)senderPushClick:(UISwitch *)sender {
    whitchSwitch = 3;
    [self changePushState:@"msg6" IsOpen:sender.isOn];
}



#pragma mark - 查看推送详情lookPushStateDetailManager
-(void)lookPushStateDetail{
//    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    [NFMineManager execute:@selector(lookPushStateDetailManager) target:self callback:@selector(lookPushStateDetailManagerCallBack:) args:sendDic,nil];
}

-(void)lookPushStateDetailManagerCallBack:(id)data{
    if (data) {
        if ([data objectForKey:kWrongDlog]) {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
        }
        else
        {
            [SVProgressHUD dismiss];
            if ([data isKindOfClass:[NSDictionary class]]) {
                
                if ([[[data objectForKey:@"msg1"] description] isEqualToString:@"1"]) {
                    yesterdaySwitch.on = YES;
                }else{
                    yesterdaySwitch.on = NO;
                }
                if ([[[data objectForKey:@"msg2"] description] isEqualToString:@"1"]) {
                    wholeNetSwitch.on = YES;
                }else{
                    wholeNetSwitch.on = NO;
                }
                if ([[[data objectForKey:@"msg3"] description] isEqualToString:@"1"]) {
                    shortVideoSwitch.on = YES;
                }else{
                    shortVideoSwitch.on = NO;
                }
                if ([[[data objectForKey:@"msg4"] description] isEqualToString:@"1"]) {
                    dailyPushSwitch.on = YES;
                }else{
                    dailyPushSwitch.on = NO;
                }
                if ([[[data objectForKey:@"msg5"] description] isEqualToString:@"1"]) {
                    liveTimeSwitch.on = YES;
                }else{
                    liveTimeSwitch.on = NO;
                }
                if ([[[data objectForKey:@"msg6"] description] isEqualToString:@"1"]) {
                    senderPushSwitch.on = YES;
                }else{
                    senderPushSwitch.on = NO;
                }
            }
        }
    }
    else
    {
        [SVProgressHUD dismiss];
    }
}


#pragma mark - 修改推送
-(void)changePushState:(NSString *)msgType IsOpen:(BOOL)ret{
//    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    if ([NFUserEntity shareInstance].IsSuperMan) {
        [sendDic setObject:[NFUserEntity shareInstance].superRegisterId  forKey:@"registerid"];
    }
    [sendDic setObject:ret?@"1":@"0" forKey:msgType];
    [NFMineManager execute:@selector(changePushStateManager) target:self callback:@selector(changePushStateManagerCallBack:) args:sendDic,nil];
}

-(void)changePushStateManagerCallBack:(id)data{
    if (data) {
        if ([[[data objectForKey:@"code"] description] isEqualToString:@"2"] && [data objectForKey:kWrongDlog]) {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
            if (whitchSwitch == 1) {
                yesterdaySwitch.on = !yesterdaySwitch.on;
            }else if(whitchSwitch == 2){
                wholeNetSwitch.on = !wholeNetSwitch.on;
            }else if(whitchSwitch == 3){
                shortVideoSwitch.on = !shortVideoSwitch.on;
            }else if(whitchSwitch == 4){
                dailyPushSwitch.on = !dailyPushSwitch.on;
            }else if(whitchSwitch == 5){
                liveTimeSwitch.on = !liveTimeSwitch.on;
            }else if(whitchSwitch == 6){
                senderPushSwitch.on = !senderPushSwitch.on;
            }
        }else{
            [SVProgressHUD dismiss];
            whitchSwitch = 0;
        }
    }
    else
    {
        [SVProgressHUD dismiss];
    }
}





#pragma mark - 退出登录
- (IBAction)quitClick:(id)sender {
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

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 3;
}
//返回分区行数
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == 1) {
        return 2;
    }else if (section == 0){
        return 8;
    }
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 2 && SCREEN_WIDTH <= 375) {
        return 70;
    }else if(indexPath.section == 0 && indexPath.row == 8){
        return 0.1;
    }
    return [super tableView:self.tableView heightForRowAtIndexPath:indexPath];
}

//头高度
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    if (section == 2 || section == 0) {
        return 0.1;
    }
    return 10;
    
}

//设置headview 颜色
-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tableView.bounds.size.width, 10)];
    [headerView setBackgroundColor:UIColorFromRGB(0xebebf1)];
    [headerView setBackgroundColor:[UIColor whiteColor]];
    return headerView;
}

//点击cell 不执行，看看是否在tableview上加了手势gesture 手势截取了点击事件
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:[tableView indexPathForSelectedRow] animated:YES];
//    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"SpecialMerchantStoryboard" bundle:nil];
//    SpActDetailViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"SpActDetailViewController"];
//    [self.navigationController pushViewController:toCtrol animated:YES];
    if (indexPath.section == 0 && indexPath.row == 6) {
        
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
        //跳转到反馈
        OpinionRequestViewController * toCtrol = [sb instantiateViewControllerWithIdentifier:@"OpinionRequestViewController"];
        //        toCtrol.tousu = YES;
        [self.navigationController pushViewController:toCtrol animated:YES];
    }else if(indexPath.section == 0 && indexPath.row == 7){
        //去水印
//        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NewHomeStoryboard" bundle:nil];
//        MarkWaterTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"MarkWaterTableViewController"];
//        [self.navigationController pushViewController:toCtrol animated:YES];
    }else if(indexPath.section == 1&& indexPath.row == 1){
        //注销
        NSLog(@"");
        
        UIStoryboard * sb = [UIStoryboard storyboardWithName:@"MineStoryboard" bundle:nil];
        ZhuxiaoTableViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ZhuxiaoTableViewController"];
        [self.navigationController pushViewController:toCtrol animated:YES];
        
        
    }
    else if (indexPath.section == 1&& indexPath.row == 0){
        //版本更新
        NSDictionary *infoDic=[[NSBundle mainBundle] infoDictionary];
        NSString *currentVersion=infoDic[@"CFBundleShortVersionString"];
        CCAppVersionModel *versionModel =[CCAppManager sharedInstance].versionInfo;
        
        NSLog(@"当前版本%@,商店版本%@",currentVersion,versionModel.version);
        
        if ([currentVersion floatValue] < [versionModel.version floatValue])
        {
            NotDismissAlertView *updateAlert = [[NotDismissAlertView alloc] initWithTitle:@"版本有更新" message:[NSString stringWithFormat:@"检测到新版本(%@),是否更新?",versionModel.version] delegate:self cancelButtonTitle:@"更新" otherButtonTitles:nil, nil];
            updateAlert.notDisMiss = NO;
            [updateAlert show];
        }else{
            NSLog(@"版本号好像比商店大噢!检测到不需要更新");
            UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"提示" message:@"已经是最新版本，无需更新" preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction *actionSure = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            }];
            [alertController addAction:actionSure];
            [self presentViewController:alertController animated:YES completion:nil];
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
        NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"https://itunes.apple.com/cn/app/%@/id%@?mt=8",strB,STOREAPPIDd]];
        //https://itunes.apple.com/cn/app/%E5%93%88%E5%90%BC/id1286622976?mt=8
        [[UIApplication sharedApplication] openURL:url];
        if ([[UIApplication sharedApplication] canOpenURL:url])
        {
            [[UIApplication sharedApplication] openURL:url];
        }
        else
        {
            NSLog(@"升级失败－－－－－");
        }
    }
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
                if (![[data objectForKey:@"url"] isKindOfClass:[NSNull class]]) {
                    textField.text = [data objectForKey:@"url"];
                }
            }];
            UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
            UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                UITextField *inputInfo = alt.textFields.firstObject;
            }];
            [alt addAction:cancelAction];
            [alt addAction:okAction];
            [self presentViewController:alt animated:YES completion:nil];
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
