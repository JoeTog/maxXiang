







//
//  ShowTextViewController.m
//  nationalFitness
//
//  Created by joe on 2018/7/30.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "ShowTextViewController.h"

@interface ShowTextViewController ()

@end

@implementation ShowTextViewController{
    
    
    __weak IBOutlet UITextView *textVieww;
    
    
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:YES];
    [NFUserEntity shareInstance].dailyPushText = nil;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [NFUserEntity shareInstance].jumpType = JumpTypeGeneral;
    
    self.title = self.showTitle?self.showTitle:@"工会日常推送";
    if (textVieww.text.length == 0 && self.showText.length >0) {
        textVieww.text = self.showText;
    }
    if ([NFUserEntity shareInstance].dailyPushText.length > 0) {
        textVieww.text = [NFUserEntity shareInstance].dailyPushText;
    }
    NSLog(@"&&&&&&&&\n\n\n\n&&&&&&&&&\n\n\n\n&&&&&&&");
    NSLog(@"[NFUserEntity shareInstance].jumpId = %@",[NFUserEntity shareInstance].jumpId);
    NSLog(@" textVieww = %@",textVieww.text);
    NSLog(@"&&&&&&&&\n\n\n\n&&&&&&&&&\n\n\n\n&&&&&&&");
    if (self.messageId.length > 0) {
        NSLog(@"self.messageId = %@",self.messageId);
        [self readedList:self.messageId];
    }else if([NFUserEntity shareInstance].jumpId.length > 0){
        [self readedList:[NFUserEntity shareInstance].jumpId];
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
