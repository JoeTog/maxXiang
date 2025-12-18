//
//  ZhuxiaoTableViewController.m
//  nationalFitness
//
//  Created by 童杰 on 2023/8/26.
//  Copyright © 2023 chenglong. All rights reserved.
//

#import "ZhuxiaoTableViewController.h"

@interface ZhuxiaoTableViewController ()

@property (weak, nonatomic) IBOutlet UITextField *accountLabel;

@property (weak, nonatomic) IBOutlet UITextField *firstPasswordTF;

@property (weak, nonatomic) IBOutlet UITextField *secPasswordTF;




@end

@implementation ZhuxiaoTableViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    
    NSLog(@"");
    
    
    self.firstPasswordTF.secureTextEntry = YES;
    self.secPasswordTF.secureTextEntry = YES;
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapHideKeyBoard:)];
    
    [self.tableView addGestureRecognizer:tap];
    
    
    self.tableView.backgroundColor = [UIColor whiteColor];
    
    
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


- (IBAction)lookclickkk:(UIButton *)sender {
    
    sender.selected = !sender.selected;
    if (sender.selected) {
        self.firstPasswordTF.secureTextEntry = NO;
        self.secPasswordTF.secureTextEntry = NO;
    }else{
        self.firstPasswordTF.secureTextEntry = YES;
        self.secPasswordTF.secureTextEntry = YES;
    }
    
}




- (IBAction)sureClick:(id)sender {
    
    if(![_firstPasswordTF.text isEqualToString:_secPasswordTF.text]){
        [SVProgressHUD showErrorWithStatus:@"两次密码不一样"];
        return;
    }else if (_firstPasswordTF.text.length == 0 || _secPasswordTF.text.length == 0 || _accountLabel.text.length == 0){
        
        [SVProgressHUD showErrorWithStatus:@"请输入账号密码"];
            return;
    }else if(_firstPasswordTF.text.length > 200 || _secPasswordTF.text.length > 200|| _accountLabel.text.length > 200){
        
        [SVProgressHUD showErrorWithStatus:@"账号密码过长"];
            return;
    }
    
    
    LWWeChatActionSheet *sheet = [[LWWeChatActionSheet alloc] initWithWeChatActionSheetCancelButtonTitle:@"取消" title:@"注销后将不可恢复账号数据，是否确认操作" otherButtonTitles:[NSArray arrayWithObjects:@"确认注销", nil] btnClickBlock:^(NSInteger buttonIndex) {
        if (buttonIndex == 0) {
            
            [self zhuxiaoManager];
        }
    }];
    [sheet show];
    
    
    
    
    
    
}


#pragma mark - 注销
- (void)zhuxiaoManager
{
        
        
    //username,password
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:2];
    [sendDic setObject:self.accountLabel.text forKey:@"username"];
    [sendDic setObject:self.firstPasswordTF.text forKey:@"password"];
    
    [NFMineManager execute:@selector(zhuxiaoManagerManager) target:self callback:@selector(zhuxiaoManagerManagerCallBack:) args:sendDic,nil];
    
}

- (void)zhuxiaoManagerManagerCallBack:(id)data{
    if (data) {
        NSDictionary *dict = data;
        if( [[[dict objectForKey:kWrongDlog] description] containsString:@"成功"]){
            [SVProgressHUD showSuccessWithStatus:[data objectForKey:kWrongDlog]];
            
//                self.firstPasswordTF.text = @"";
//                self.secPasswordTF.text = @"";
            dispatch_queue_t mainQueue = dispatch_get_main_queue();
            dispatch_async(mainQueue, ^{
                
                
                __weak typeof(self)weakSelf=self;
                weakSelf.firstPasswordTF.text = @"";
                weakSelf.secPasswordTF.text = @"";
                [[NFbaseViewController new] createDispatchWithDelay:1 block:^{
                    __strong typeof(weakSelf)strongSelf=weakSelf;
                    [strongSelf.navigationController popViewControllerAnimated:YES];
                }];
            });
            
            
        }else if (![[[dict objectForKey:kWrongDlog] description] containsString:@"失败"]){
            
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
            
        }else{
            [SVProgressHUD showErrorWithStatus:[data objectForKey:kWrongDlog]];
        }
        
        
        
        
    }
}











- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [self.view endEditing:YES];
    
//    if (numberLabel.text.length == 0) {
//        [SVProgressHUD showInfoWithStatus:@"请输入账号"];
//        return YES;
//    }
//    if (passwordTextfield.text.length == 0) {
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
//        if ([self.myManage checkIsHaveNumAndLetter:textField.text] == 4) {
//            [SVProgressHUD showInfoWithStatus:@"账号不能含有特殊符号"];
//            return YES;
//        }
//    }
//
//    if (textField.text.length >20) {
//        [SVProgressHUD showInfoWithStatus:@"密码设置过长"];
//        return YES;
//    }
//    if ([self.myManage checkIsHaveNumAndLetter:textField.text] == 4) {
//        [SVProgressHUD showInfoWithStatus:@"密码格式不正确"];
//        return YES;
//    }
//
//    [self zhuceClick];
    
    return YES;
}


//每一行高度
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    #pragma mark - 分页9
    if (indexPath.row == 3) {
        return SCREEN_HEIGHT/5*3;
    }
    return 55;
    
}

//头高度
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0;
    
}

@end
