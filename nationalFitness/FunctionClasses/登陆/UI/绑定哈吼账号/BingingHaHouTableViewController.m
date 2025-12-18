

//
//  BingingHaHouTableViewController.m
//  nationalFitness
//
//  Created by joe on 2017/12/26.
//  Copyright © 2017年 chenglong. All rights reserved.
//

#import "BingingHaHouTableViewController.h"

#import "CCZTableButton.h"



@interface BingingHaHouTableViewController ()<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate,MBSliderViewDelegate>
@property(nonatomic,strong)HCDTimer *timer;
@end

@implementation BingingHaHouTableViewController{
    
    __weak IBOutlet UITextField *phoneNumberTextF;//手机号
    
    __weak IBOutlet UITextField *verificationTextF;//验证码
    
    __weak IBOutlet UITextField *numberLabel;//账户
    
    //密码
    __weak IBOutlet UITextField *passworddTextF;
    
    __weak IBOutlet UITextField *passwordTextfield;//确认密码
    
    __weak IBOutlet UIButton *commitBtn;//确定
    
    __weak IBOutlet UIButton *canSeebtn;
    
    __weak IBOutlet NSLayoutConstraint *commitCenterCinstaint;
    
    NSTimer * timer_;
    //秒
    int secTime_;
    //秒 发送验证码请求倒计时【滑块滑倒右边 当发送失败时【没网、返回报错、返回超时】】
    int requestOverTime_;
    BOOL notFirstCome_;
    
    forgetPassHeadView *headView;
    
    SocketModel * socketModel;
    
    UILabel *countDownLabel; //倒计时label
    
    //add菜单
    CCZTableButton *MenuTableV_;
    UIButton *rightButton;
    
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:YES];
    //self.tableView.backgroundView=[[NFbaseViewController new] setThemeBackgroundImage];
    [self.tableView reloadData];
    
    [self initColor];
//    id Field = [[[UIApplication sharedApplication] valueForKey:@"statusBarWindow"] valueForKey:@"statusBar"];
//    UIView *statusBar;
//    if ([Field isKindOfClass:[UIView class]]) {
//        statusBar = [[[UIApplication sharedApplication] valueForKey:@"statusBarWindow"] valueForKey:@"statusBar"];
//    }
//    if ([statusBar respondsToSelector:@selector(setBackgroundColor:)]) {
//        statusBar.backgroundColor = [UIColor colorThemeColor];
//        statusBar.backgroundColor = UIColorFromRGB(0x4d98a4);
//    }
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleLightContent];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:YES];
    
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
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleLightContent];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDefault;
    
    self.navigationItem.title =@"忘记密码";
    
    [self initUI];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapHideKeyBoard:)];
    
    [self.tableView addGestureRecognizer:tap];
    
    [NFUserEntity shareInstance].roleType = nil;
    
    
}


#pragma mark - 屠龙 获取验证码请求
/**
 *  获取验证码请求
 */
- (void)tolongverificationManager
{
    [SVProgressHUD show];
    //    NSMutableDictionary *userId = [[NSMutableDictionary alloc] initWithCapacity:2];
    //    [userId setObject:[NFUserEntity shareInstance].mobile forKey:@"mobileNumber"];
    //    [userId setObject:@"3" forKey:@"flag"];;
    http://118.31.42.0/kugou/public/index.php/mobile/dysms/sendSms/mobile/18262815943
    NSMutableDictionary *senDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [senDic setObject:phoneNumberTextF.text forKey:@"phone"];
    [LoginManager execute:@selector(tolongverificationManager) target:self callback:@selector(tolonggotVerificationCallBack:) args:senDic,nil];
}

- (void)tolonggotVerificationCallBack :(id)data
{
    NSDictionary *dict = data;
    
    [SVProgressHUD dismiss];
    
    //        //发送验证码成功
    [_MBSlider setText:@"验证码发送成功"];
    self.MBSlider.enabled = NO;
    countDownLabel.hidden = NO;
    secTime_ = 59;
    if (requestOverTime_ > 0) {
        requestOverTime_ = 0;
        [self.timer invalidate];
    }
    countDownLabel.text = [NSString stringWithFormat:@"%d",secTime_];
    
    __weak typeof(self)weakSelf=self;
    self.timer = [HCDTimer repeatingTimerWithTimeInterval:1 block:^{
        __strong typeof(weakSelf)strongSelf=weakSelf;
        strongSelf ->secTime_--;
        if (strongSelf ->secTime_ == 0)
        {
            [strongSelf.timer invalidate];
            [strongSelf.MBSlider setText:@"滑动发送验证码"];
            strongSelf.MBSlider.enabled = YES;
            countDownLabel.hidden = YES;
        }
        else
        {
            countDownLabel.text = [NSString stringWithFormat:@"%d",secTime_];
        }
    }];
    
    
}

#pragma mark - 获取验证码请求
/**
 *  获取验证码请求
 */
- (void)verificationManager
{
    [SVProgressHUD show];
    NSMutableDictionary *senDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [senDic setObject:phoneNumberTextF.text forKey:@"mobile"];
    [LoginManager execute:@selector(gotForgotVerificationManager) target:self callback:@selector(gotVerificationCallBack:) args:senDic,nil];
}

- (void)gotVerificationCallBack :(id)data
{
    NSDictionary *dict = data;
    NSLog(@"验证码：%@",[dict objectForKey:@"code"]);
    if ([[[dict objectForKey:@"code"] description] isEqualToString:@"1"]) {
        [SVProgressHUD dismiss];
        
        //        //发送验证码成功
        [_MBSlider setText:@"验证码发送成功"];
        self.MBSlider.enabled = NO;
        countDownLabel.hidden = NO;
        secTime_ = 59;
        if (requestOverTime_ > 0) {
            requestOverTime_ = 0;
            [self.timer invalidate];
        }
        countDownLabel.text = [NSString stringWithFormat:@"%d",secTime_];
        
        __weak typeof(self)weakSelf=self;
        self.timer = [HCDTimer repeatingTimerWithTimeInterval:1 block:^{
            __strong typeof(weakSelf)strongSelf=weakSelf;
            strongSelf ->secTime_--;
            if (strongSelf ->secTime_ == 0)
            {
                [strongSelf.timer invalidate];
                [strongSelf.MBSlider setText:@"滑动发送验证码"];
                strongSelf.MBSlider.enabled = YES;
                countDownLabel.hidden = YES;
            }
            else
            {
                countDownLabel.text = [NSString stringWithFormat:@"%d",secTime_];
            }
        }];
    }else if([[[dict objectForKey:@"code"] description] isEqualToString:@"2"]){
        [SVProgressHUD showInfoWithStatus:[dict objectForKey:kWrongDlog]];
        //        [SVProgressHUD dismiss];
        [self.MBSlider setText:@"滑动发送验证码"];
        //        self.MBSlider.enabled = YES;
        secTime_ = 0;
    }else if ([[[dict objectForKey:@"code"] description] isEqualToString:@"0"]){
        [SVProgressHUD showErrorWithStatus:[dict objectForKey:kWrongDlog]];
        [self.timer invalidate];
        [self.MBSlider setText:@"滑动发送验证码"];
        self.MBSlider.enabled = YES;
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kDefaultMsg];
    }
}

-(BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
    int a = [self.myManage checkIsHaveNumAndLetter:string];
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

#pragma mark - 隐藏键盘
-(void)tapHideKeyBoard:(UITapGestureRecognizer *)recognizer{
    NSLog(@"%f",self.tableView.contentOffset.y);
    if (self.tableView.contentOffset.y > 0) {
        [UIView animateWithDuration:0.2 animations:^{
            self.tableView.contentOffset = CGPointMake(0, -20);
        }];
    }
    [self.view endEditing:YES];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [self.view endEditing:YES];
    //直接进行绑定
//    [self bingingRepeat];
    
    return YES;
}

-(void)initColor{
    
    passwordTextfield.textColor = [UIColor blackColor];
    
    ViewRadius(commitBtn, 3);
    
}


-(void)initUI{
    SystemInfo *systemInfo = [SystemInfo shareSystemInfo];
    NSString *type = [[UIDevice currentDevice] model];
    if (SCREEN_WIDTH == 320 || [type isEqualToString:@"iPad"]) {
        commitCenterCinstaint.constant = -40;
    }
    
    self.tableView.scrollEnabled = NO;
    passwordTextfield.secureTextEntry = YES;
    passworddTextF.secureTextEntry = YES;
    
    phoneNumberTextF.keyboardType = UIKeyboardTypeNumberPad;
    passwordTextfield.keyboardType = UIKeyboardTypeASCIICapable;
    
    passwordTextfield.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"请输入密码" attributes:@{NSForegroundColorAttributeName:UIColorFromRGB(0x60636a)}];
//    numberLabel.keyboardType = UIKeyboardTypeNamePhonePad;
    
    //需要有headview
    headView = [[[NSBundle mainBundle]loadNibNamed:@"forgetPassHeadView" owner:nil options:nil] firstObject];
    headView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 44);
    headView.backgroundColor = [UIColor colorNavigationBackground];
//    [headView.backBtn addTarget:self action:@selector(backClick) forControlEvents:UIControlEventTouchUpInside];
    headView.backBtn.hidden = YES;
    
    [headView.passBtn addTarget:self action:@selector(passClick) forControlEvents:UIControlEventTouchUpInside];
    headView.titleText.text = @"用户注册";
//    self.tableView.tableHeaderView = headView;
    
    [canSeebtn setImage:[UIImage imageNamed:@"登陆眼睛未选中"] forState:(UIControlStateNormal)];
    [canSeebtn setImage:[UIImage imageNamed:@"登陆眼睛"] forState:(UIControlStateSelected)];
//    canSeebtn.selected = YES;
    //    [canSeebtn setImage:[UIImage imageNamed:@"登陆眼睛未选中"] forState:(UIControlStateSelected)];
    
    self.firstLabel.textColor = UIColorFromRGB(0xabb7cb);
    self.secondlabel.textColor = UIColorFromRGB(0xabb7cb);
    self.thirdLabel.textColor = UIColorFromRGB(0xabb7cb);
    self.forthLabel.textColor = UIColorFromRGB(0xabb7cb);
    self.fifthLabel.textColor = UIColorFromRGB(0xabb7cb);
    
    self.firstLineLabel.backgroundColor = UIColorFromRGB(0xabb7cb);
    self.secondLineLabel.backgroundColor = UIColorFromRGB(0xabb7cb);
    self.thirdLineLabel.backgroundColor = UIColorFromRGB(0xabb7cb);
    self.forthLineLabel.backgroundColor = UIColorFromRGB(0xabb7cb);
    self.fifthLineLabel.backgroundColor = UIColorFromRGB(0xabb7cb);
    
    self.firstLabel.font = [UIFont boldSystemFontOfSize:18];
    self.secondlabel.font = [UIFont boldSystemFontOfSize:18];
    self.thirdLabel.font = [UIFont boldSystemFontOfSize:20];
    self.forthLabel.font = [UIFont boldSystemFontOfSize:20];
    self.fifthLabel.font = [UIFont boldSystemFontOfSize:20];
    commitBtn.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    
    
    rightButton = [UIButton buttonWithType:UIButtonTypeCustom];
    rightButton.frame = CGRectMake(0, 0, 40, 30);
    rightButton.titleLabel.font = [UIFont systemFontOfSize:15];
    [rightButton setTitle:@"选择类型" forState:UIControlStateNormal];
//    [rightButton setTitleColor:[UIColor whiteColor] forState:(UIControlStateNormal)];
    [rightButton setTitleColor:[UIColor redColor] forState:(UIControlStateNormal)];
//    [rightButton setTitleColor:UIColorFromRGB(0xf0904e) forState:(UIControlStateNormal)];
    [rightButton addTarget:self action:@selector(ChangeItemButtonClick) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithCustomView: rightButton];
    self.navigationItem.rightBarButtonItem = item;
    
    
    MenuTableV_ = [[CCZTableButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH - 157 + 30, 65, 150 - 30, 0) CellHeight:44];
    MenuTableV_.offsetXOfArrow = 50;
    MenuTableV_.wannaToClickTempToDissmiss = YES; //不选cell 界面不消失，省去了一点麻烦
    [MenuTableV_ addItems:@[@"屠龙",@"主播"]];
    //MenuTableV_.TitleImageArr = @[@"扫一扫图标",@"添加好友下弹图标",@"清空会话列表"];
    MenuTableV_.CellBackColor = UIColorFromRGB(0xd8e3f5);
    MenuTableV_.CellTextColor = UIColorFromRGB(0x689eab);
    
    [MenuTableV_ selectedAtIndexHandle:^(NSUInteger index, NSString *itemName) {
        if (index == 0) {
            //屠龙
            [rightButton setTitle:itemName forState:UIControlStateNormal];
            [NFUserEntity shareInstance].roleType = @"0";
        }else if (index == 1){
            //主播
            [NFUserEntity shareInstance].roleType = @"1";
            [rightButton setTitle:itemName forState:UIControlStateNormal];
            
        }
    }];
    
    
    
//    self.tableView.backgroundColor = UIColorFromRGB(0x37373c);
}

#pragma mark - 点击切换类型
-(void)ChangeItemButtonClick{
    
    [MenuTableV_ show];
    
}





-(void)backClick{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - 跳过
-(void)passClick{
    [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_SportHome];
}


#pragma mark - 是否显示明文
- (IBAction)isLookPasswordClick:(UIButton *)sender {
    sender.selected = !sender.selected;
    if (sender.selected) {
        passwordTextfield.secureTextEntry = NO;
        passworddTextF.secureTextEntry = NO;
    }else{
        passwordTextfield.secureTextEntry = YES;
        passworddTextF.secureTextEntry = YES;
    }
}

#pragma mark - 真确定检验
- (IBAction)commit:(id)sender {
    [self.view endEditing:YES];
    //numberLabel
    if (![NFUserEntity shareInstance].roleType) {
        [SVProgressHUD showInfoWithStatus:@"请选择右上角类型"];
        return ;
    }
    if (phoneNumberTextF.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入手机号"];
        return;
    }
//    if (verificationTextF.text.length < 6) {
//        [SVProgressHUD showInfoWithStatus:@"请输入正确验证码"];
//        return;
//    }
//    if (numberLabel.text.length == 0) {
//        [SVProgressHUD showInfoWithStatus:@"请输入账号"];
//        return;
//    }
//    if (numberLabel.text.length < 6) {
//        [SVProgressHUD showInfoWithStatus:@"账号长度不得低于6位"];
//        return;
//    }
    if (passwordTextfield.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入密码"];
        return;
    }
//    if ([[NFMyManage new] checkIsHaveNumAndLetter:passwordTextfield.text] != 3) {
//        [SVProgressHUD showInfoWithStatus:@"请输入数字字母组合密码"];
//        return;
//    }
//    if ([self.myManage checkIsHaveNumAndLetter:numberLabel.text] == 4) {
//        [SVProgressHUD showInfoWithStatus:@"账号不能含有特殊符号"];
//        return ;
//    }
    if (![passwordTextfield.text isEqualToString:passworddTextF.text]) {
        [SVProgressHUD showInfoWithStatus:@"两次密码不相同"];
        return ;
    }
    if ([self.myManage checkIsHaveNumAndLetter:passwordTextfield.text] == 4) {
        [SVProgressHUD showInfoWithStatus:@"密码格式不正确"];
        return ;
    }
    
    
    
    if (![NFUserEntity shareInstance].roleType) {
        [SVProgressHUD showInfoWithStatus:@"请选择右上角类型"];
        return ;
    }
    if ([[NFUserEntity shareInstance].roleType isEqualToString:@"0"]) {
        //屠龙
        [self tolongforgetPasswordManage];
        
    }else{
        //主播
        [self forgetPasswordManage];
        
    }
    
    
    
    
}


#pragma mark - 屠龙 忘记密码 请求修改密码
-(void)tolongforgetPasswordManage{
    NSMutableDictionary *senDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [senDic setObject:phoneNumberTextF.text forKey:@"phone"];
    [senDic setObject:verificationTextF.text forKey:@"code"];
    [senDic setObject:passwordTextfield.text forKey:@"password"];
    
    [LoginManager execute:@selector(tolongforgetPasswordManage) target:self callback:@selector(tolongforgetPasswordManageCallBack:) args:senDic,nil];
}

- (void)tolongforgetPasswordManageCallBack :(id)data
{
    NSDictionary *dict = data;
    if (dict) {
        if ([[[dict objectForKey:@"status"] description] isEqualToString:@"200"]) {
            
                [SVProgressHUD showInfoWithStatus:@"修改成功"];
                __weak typeof(self)weakSelf=self;
                [[NFbaseViewController new] createDispatchWithDelay:1 block:^{
                    __strong typeof(weakSelf)strongSelf=weakSelf;
                    [strongSelf.navigationController popViewControllerAnimated:YES];
                }];
                
        }else{
        }
    }else
    {
        [SVProgressHUD showErrorWithStatus:kDefaultMsg];
    }
}


#pragma mark - 请求修改密码
-(void)forgetPasswordManage{
    NSMutableDictionary *senDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [senDic setObject:phoneNumberTextF.text forKey:@"mobile"];
    [senDic setObject:verificationTextF.text forKey:@"smscode"];
    [senDic setObject:passwordTextfield.text forKey:@"password"];
    
    [LoginManager execute:@selector(forgetPasswordManager) target:self callback:@selector(forgetPasswordCallBack:) args:senDic,nil];
}

- (void)forgetPasswordCallBack :(id)data
{
    NSDictionary *dict = data;
    if (dict) {
        if ([[[dict objectForKey:@"code"] description] isEqualToString:@"2"]) {
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
        }else{
            [SVProgressHUD showInfoWithStatus:@"修改成功"];
            __weak typeof(self)weakSelf=self;
            [[NFbaseViewController new] createDispatchWithDelay:1 block:^{
                __strong typeof(weakSelf)strongSelf=weakSelf;
                [strongSelf.navigationController popViewControllerAnimated:YES];
            }];
        }
    }else
    {
        [SVProgressHUD showErrorWithStatus:kDefaultMsg];
    }
}


-(void)popToRoot{
    [NFUserEntity shareInstance].userId = @"";
    [KeepAppBox keepVale:@"" forKey:kLoginPassWord];
    [KeepAppBox keepVale:@"" forKey:kLoginWeixinUserName];
    socketModel = [SocketModel share];
//    [socketModel disConnect];
    [[NSNotificationCenter defaultCenter] postNotificationName:kGoto_Login_Rootview object:kGoto_Login_Rootview_LgoinHome];
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    cell.backgroundColor = [UIColor clearColor];
}

//返回分区行数
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 8;
}

//每一行高度
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 0)
    {
        if (indexPath.row == 0) {
            SystemInfo *systemInfo = [SystemInfo shareSystemInfo];
            NSString *type = [[UIDevice currentDevice] model];
            if ([type isEqualToString:@"iPad"]) {
                return 10;
            }
            return 60;
        }
        else if (indexPath.row == 4){
            return 0.0;
        }
    }
    return [super tableView:self.tableView heightForRowAtIndexPath:indexPath];
}

//返回每一行的内容
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    if(indexPath.row == 2){
        static NSString *cellId = @"cellId";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
        if (!cell) {
            cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleValue2 reuseIdentifier:@"cellId"];
        }
        //添加滑块
        _MBSlider = [[MBSliderView alloc] initWithFrame:CGRectMake(50.0, 10, [[UIScreen mainScreen] bounds].size.width-40-15-35, 35.0)];
        _MBSlider.tag = 0;
        //边框颜色
        _MBSlider.layer.borderWidth = 1;
        _MBSlider.layer.borderColor =  [[UIColor orangeColor] CGColor];
        //背景颜色
        _MBSlider.backgroundColor = [UIColor colorWithRed:255/255.0 green:250/255.0 blue:250/255.0 alpha:1.0];
        //边角弧度
        _MBSlider.layer.cornerRadius = 3.0;
        //设置显示字体
        [_MBSlider setText:@"滑动发送验证码"];
        //滑块颜色
        [_MBSlider setThumbColor:[UIColor colorWithRed:255/255.0 green:109/255.0 blue:11/255.0 alpha:1.0]];
        //闪动字体颜色
        [_MBSlider setLabelColor:[UIColor colorWithRed:255/255.0 green:109/255.0 blue:11/255.0 alpha:1.0]];
        //设置代理
        [_MBSlider setDelegate:self];
        if (!countDownLabel) {
            countDownLabel = [[UILabel alloc] initWithFrame:CGRectMake(20.0 , 10, 25, 35.0)];
        }
        countDownLabel.font = [UIFont systemFontOfSize:17];
        countDownLabel.textColor = [UIColor blackColor];
        if (secTime_ <= 0) {
            countDownLabel.hidden = YES;
        }
        
        //将验证滑块放在cell上
        [[GCDTimerManager sharedInstance] scheduledDispatchTimerWithName:@"wangjiaddSubview"
        timeInterval:0.1
               queue:nil
             repeats:YES
        actionOption:AbandonPreviousAction
              action:^{
            dispatch_async(dispatch_get_main_queue(), ^(void) {
                [cell addSubview:_MBSlider];
                [cell addSubview:countDownLabel];
            });
            [[GCDTimerManager sharedInstance] cancelTimerWithName:@"wangjiaddSubview"];
            
        }];
        
        if (secTime_ >0) {
            _MBSlider.enabled = NO;
            __weak typeof(self)weakSelf=self;
            self.timer = [HCDTimer repeatingTimerWithTimeInterval:1 block:^{
                __strong typeof(weakSelf)strongSelf=weakSelf;
                strongSelf ->secTime_--;
                if (strongSelf ->secTime_ == 0)
                {
                    [strongSelf.timer invalidate];
                    [strongSelf.MBSlider setText:@"滑动发送验证码"];
                    strongSelf.MBSlider.enabled = YES;
                    countDownLabel.hidden = YES;
                }
                else
                {
                    countDownLabel.text = [NSString stringWithFormat:@"%d",secTime_];
                }
            }];
        }
        //        [_MBSlider mas_makeConstraints:^(MASConstraintMaker *make) {
        //            make.centerY.mas_equalTo(cell.centerY);
        //        }];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }
    
    return [super tableView:self.tableView cellForRowAtIndexPath:indexPath];
}

#pragma mark - 滑动完发送验证码
- (void) sliderDidSlide:(MBSliderView *)slideView {
    if (![KeepAppBox isValidatePhone:phoneNumberTextF.text]) {
        [SVProgressHUD showInfoWithStatus:@"请输入合法手机号"];
        return;
    }
    switch ((long)slideView.tag) {
        case 0:{
            
            
            if (![NFUserEntity shareInstance].roleType) {
                [SVProgressHUD showInfoWithStatus:@"请选择右上角类型"];
                return ;
            }
            if ([[NFUserEntity shareInstance].roleType isEqualToString:@"0"]) {
                //屠龙
                [self tolongverificationManager];
                
            }else{
                //主播
                [self verificationManager];
                
            }
            
            //[self verificationManager];
            
            
            
                NSLog(@"Happy New Year!");
                [_MBSlider setText:@"验证码发送中"];
                _MBSlider.enabled = NO;
            
            requestOverTime_ = 5;//倒计时五秒
            __weak typeof(self)weakSelf=self;
            self.timer = [HCDTimer repeatingTimerWithTimeInterval:1 block:^{
                __strong typeof(weakSelf)strongSelf=weakSelf;
                strongSelf ->requestOverTime_--;
                if (strongSelf ->requestOverTime_ == 0)
                {
                    [strongSelf.timer invalidate];
                    [strongSelf.MBSlider setText:@"重新发送验证码"];
                    strongSelf.MBSlider.enabled = YES;
                }
            }];
            
            
            
        }
            break;
        case 1:
            NSLog(@"滑动来解锁");
            break;
        case 2:
            NSLog(@"滑动来获取验证码");
            break;
        case 3:
            NSLog(@"滑动来获取红包");
            break;
        default:
            break;
    }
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

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


@end
