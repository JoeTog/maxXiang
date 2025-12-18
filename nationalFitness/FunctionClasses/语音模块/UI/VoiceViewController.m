
//
//  VoiceViewController.m
//  nationalFitness
//
//  Created by joe on 2019/1/12.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "VoiceViewController.h"

@interface VoiceViewController ()

@end

@implementation VoiceViewController{
    
    
    __weak IBOutlet UITextField *roomIdTextF;
    
    __weak IBOutlet UITextField *passwordTextF;
    
    __weak IBOutlet UIButton *sureBtn;
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.title = @"多人语音";
    
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBackgroundClickk)];
    [self.view addGestureRecognizer:tap];
    
    
    ViewRadius(sureBtn, sureBtn.frame.size.width/2);
    
    [NSString stringWithFormat:@","];
    NSDictionary *dict = nil;
    [dict objectForKey:@""];
    
    
}

-(void)tapBackgroundClickk{
    [self.view endEditing:YES];
}

#pragma mark - 进入聊天室
- (IBAction)sadas:(id)sender {
    
    NSDictionary *dict = @{@"teamId":@"1",@"cname":@"7777",@"members":@[]};
    NTESTeamMeetingCalleeInfo *info = [[NTESTeamMeetingCalleeInfo alloc] init];
    info.teamId  = [dict jsonString:NTESTeamMeetingTeamId];//要
    info.members = [dict jsonArray:NTESTeamMeetingMembers];//要 //看看state是什么
    info.meetingName = [dict jsonString:NTESTeamMeetingName];//要
    info.teamName = [dict jsonString:NTESTeamMeetingTeamName];
    
    //这里是被叫者，只有加入所以只有被叫着
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NoiceStoryboard" bundle:nil];
    TeamMeetingViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"TeamMeetingViewController"];
    //[toCtrol setCalleeInfo:info];
    [[NSUserDefaults standardUserDefaults] setObject:@"1111" forKey:QN_ROOM_NAME_KEY];
    toCtrol.mergeUserId = @"46061";
    [self.navigationController pushViewController:toCtrol animated:YES];
//    UIViewController *presentingViewController = self.presentingViewController;
//    [self dismissViewControllerAnimated:NO completion:^{
//        [presentingViewController presentViewController:vc animated:NO completion:nil];
//    }];
    
}

-(void)joinMeeting{
    
    NSDictionary *dict = @{@"teamId":@"1",@"cname":roomIdTextF.text,@"members":@[]};
    NTESTeamMeetingCalleeInfo *info = [[NTESTeamMeetingCalleeInfo alloc] init];
    info.teamId  = [dict jsonString:NTESTeamMeetingTeamId];//要
    info.members = [dict jsonArray:NTESTeamMeetingMembers];//要 //看看state是什么
    info.meetingName = [dict jsonString:NTESTeamMeetingName];//要
    info.teamName = [dict jsonString:NTESTeamMeetingTeamName];
    
    //这里是被叫者，只有加入所以只有被叫着
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NoiceStoryboard" bundle:nil];
    TeamMeetingViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"TeamMeetingViewController"];
    [toCtrol setCalleeInfo:info];
    [self.navigationController pushViewController:toCtrol animated:YES];
    
}

#pragma mark - 验证账号密码
-(void)roomVertifyWithRoomName:(NSString *)room password:(NSString *)passw{
    //http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/selectChatRoom?registerid=1AF2B225-9EC5-4769-8F25-F231BF374AF5&token=893272946&roomid=1084589&room_password=123
    NSString *httpRequest = [NSString stringWithFormat:@"http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/selectChatRoom?registerid=%@&token=%@&roomid=%@&room_password=%@",[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,room,passw];
    NetWorkingManager *NetWorking = [[NetWorkingManager alloc] init];
    [NetWorking sendGetAsynchronizeRequestWithMethod:httpRequest parameters:@{} callback:^(NSError *error, id result) {
        if(result){
            NSDictionary *dict = result;
            if ([dict objectForKey:@"data"] && [[dict objectForKey:@"data"] isKindOfClass:[NSDictionary class]]) {
                NSDictionary *infoDict = [dict objectForKey:@"data"];
                NSLog(@"");
                //[SVProgressHUD dismiss];
                
                //请求令牌
                [self requestQiNiuTokenWithRoomName:[[infoDict objectForKey:@"roomid"] description]];
                
            }else{
                [SVProgressHUD showInfoWithStatus:@"房间或密码不正确"];
            }
            
        }else{
            [SVProgressHUD showErrorWithStatus:kWrongMessage];
        }
    }];
}


#pragma mark - 请求房间用户列表
// 请求房间用户列表
-(void)requestRoomUserListWithRoomName{
    //http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/roomListUser?registerid=1AF2B225-9EC5-4769-8F25-F231BF374AF5&token=570504943&roomname=1084589
    NSString *httpRequest = [NSString stringWithFormat:@"http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/roomListUser?registerid=%@&token=%@&roomname=%@",[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,roomIdTextF.text];
    NetWorkingManager *NetWorking = [[NetWorkingManager alloc] init];
    [NetWorking sendGetAsynchronizeRequestWithMethod:httpRequest parameters:@{} callback:^(NSError *error, id result) {
        if(result){
            NSDictionary *dict = result;
            if ([dict objectForKey:@"data"] && [[dict objectForKey:@"data"] isKindOfClass:[NSArray class]]) {
                NSLog(@"");
                [SVProgressHUD dismiss];
                //将userId解析出来，再去向酷狗要数据
                NSArray *userInfo = [dict objectForKey:@"data"];
                NSDictionary *usersD = [userInfo firstObject];
                NSArray *userArr = [usersD objectForKey:@"users"];
                if (userArr.count == 0 || userArr.count >=6) {
                    [SVProgressHUD showInfoWithStatus:@"房间人数已满"];
                }else{
                    //验证账号密码
                    [self roomVertifyWithRoomName:roomIdTextF.text password:passwordTextF.text];
                }
            }else{
                [SVProgressHUD showErrorWithStatus:kWrongMessage];
            }
        }else{
            if(error){
            }
        }
    }];
}



#pragma mark - 请求房间token
-(void)requestQiNiuTokenWithRoomName:(NSString *)room{
    //保存房间name，加入房间后 请求用户列表要用
    [[NSUserDefaults standardUserDefaults] setObject:room forKey:QN_ROOM_NAME_KEY];
    //http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/appToken?registerid=1AF2B225-9EC5-4769-8F25-F231BF374AF5&token=570504943&qiniu_roomname=1417487
    NSString *httpRequest = [NSString stringWithFormat:@"http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/appToken?registerid=%@&token=%@&qiniu_roomname=%@",[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,room];
    NetWorkingManager *NetWorking = [[NetWorkingManager alloc] init];
    [NetWorking sendGetAsynchronizeRequestWithMethod:httpRequest parameters:@{} callback:^(NSError *error, id result) {
        if(result){
            NSDictionary *dict = result;
            if ([dict objectForKey:@"data"] && [[dict objectForKey:@"data"] isKindOfClass:[NSString class]]) {
                NSLog(@"");
                [SVProgressHUD dismiss];
                //加入房间
                UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NoiceStoryboard" bundle:nil];
                TeamMeetingViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"TeamMeetingViewController"];
                //[toCtrol setCalleeInfo:info];
                //toCtrol.mergeUserId = @"46061";
                toCtrol.token = [dict objectForKey:@"data"];
                [self.navigationController pushViewController:toCtrol animated:YES];
                
            }else{
                [SVProgressHUD showErrorWithStatus:kWrongMessage];
            }
            
        }else{
            if(error){
            }
        }
    }];
}

#pragma mark - 获取房间简单信息 //并且选择性验证房间密码，没有错则加入房间
- (void)getRoomInfo:(NSString *)roomName password:(NSString *)passw
{
    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:8];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:roomName forKey:@"roomid"];
    [sendDic setObject:passw forKey:@"room_password"];
    
//    if(passwordTextF.text.length > 0){
//        [sendDic setObject:passwordTextF.text forKey:@"room_password"];
//    }
    
    [NoticeManager execute:@selector(getRoomInfoManager) target:self callback:@selector(getRoomInfoManagerCallBack:) args:sendDic,nil];
}

- (void)getRoomInfoManagerCallBack:(id)data
{
    if (data)
    {
        NSDictionary *dict = data;
        if ([dict objectForKey:@"data"] && [[dict objectForKey:@"data"] isKindOfClass:[NSDictionary class]]) {
            NSLog(@"");
            
            [SVProgressHUD dismiss];
            
            
            
            
        }else{
            [SVProgressHUD showErrorWithStatus:kWrongMessage];
        }
        
        
        //1084589
        //请求房间token
        
        //没报错则 进入房间
        //[self joinMeeting];
        
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
    
}

#pragma mark - 获取房间详细信息 测试接口
-(void)getRoomDetailInfo:(NSString *)roomId{
    [SVProgressHUD show];

    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:8];
    [sendDic setObject:@"0" forKey:@"is_live_encode"];
    [sendDic setObject:@"1" forKey:@"iscache"];
    [sendDic setObject:@"33.59867001421413" forKey:@"lat"];
    [sendDic setObject:@"119.0219688887806" forKey:@"lng"];
    [sendDic setObject:@"73151620" forKey:@"remoteid"];
    [sendDic setObject:@"1496194834219" forKey:@"roomid"];
    [sendDic setObject:@"m40059-seat2-privilege0" forKey:@"src"];
    [NoticeManager execute:@selector(getRoomDetailInfoManager) target:self callback:@selector(getRoomDetailInfoManagerCallBack:) args:sendDic,nil];
}

- (void)getRoomDetailInfoManagerCallBack:(id)data
{
    if (data)
    {
        NSDictionary *dict = data;
        return;
        if ([dict objectForKey:kWrongDlog]) {
            [SVProgressHUD showErrorWithStatus:kWrongMessage];
            return;
        }
        [SVProgressHUD dismiss];
        [@"" integerValue];
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
    
    if([@"" isKindOfClass:[NSString class]]){
        
    }
    
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(414 - 120, 70, 80, 25)];
    label.backgroundColor = [UIColor redColor];
    label.alpha = 0.7;
    
    [self.view addSubview:label];
    
    
}


//加入聊天
- (IBAction)joinClick:(id)sender {
    
    //[self getRoomDetailInfo:@""];
    //return;
    
    if(roomIdTextF.text.length == 0){
        [SVProgressHUD showInfoWithStatus:@"请输入房间号"];
        return;
    }
    
    //验证有无密码，能不能进入房间
//    [self getRoomInfo:roomIdTextF.text password:passwordTextF.text];
    [self requestRoomUserListWithRoomName];
    
    [SVProgressHUD showWithStatus:@"正在加入中..."];
    [self createDispatchWithDelay:8 block:^{
        
        [SVProgressHUD dismiss];
    }];
    
    
    //
    //[self joinMeeting];
    
    //
    
    
}

-(void)joinMeeting:(NSDictionary *)dict{
    NTESTeamMeetingCalleeInfo *info = [[NTESTeamMeetingCalleeInfo alloc] init];
    info.teamId  = [dict jsonString:NTESTeamMeetingTeamId];//要
    info.members = [dict jsonArray:NTESTeamMeetingMembers];//要 //看看state是什么
    info.meetingName = [dict jsonString:NTESTeamMeetingName];//要
    info.teamName = [dict jsonString:NTESTeamMeetingTeamName];
    
    //这里是被叫者，只有加入所以只有被叫着
    TeamMeetingViewController *vc = [[TeamMeetingViewController alloc] initWithCalleeInfo:info];
    vc.passward = passwordTextF.text;
    UIViewController *presentingViewController = self.presentingViewController;
    [self dismissViewControllerAnimated:NO completion:^{
        if (@available(iOS 13.0, *)) {
            vc.modalPresentationStyle =UIModalPresentationFullScreen;
        }
        [presentingViewController presentViewController:vc animated:NO completion:nil];
    }];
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
