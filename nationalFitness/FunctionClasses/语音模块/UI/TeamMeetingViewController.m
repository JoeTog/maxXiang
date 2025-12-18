


//
//  TeamMeetingViewController.m
//  nationalFitness
//
//  Created by joe on 2019/1/14.
//  Copyright © 2019年 chenglong. All rights reserved.
//

#import "TeamMeetingViewController.h"
//NIMSDK
//#import "NIMNetCallMeeting.h"
//#import "NIMNetCallManagerProtocol.h"
//#import "NIMAVChatHeader.h"
//#import "NIMAVChatHeader.h"
//#import "NIMAVChat.h"
//class
#import "NTESTimerHolder.h"

#define delayDelete 10

typedef NS_ENUM(NSInteger,NTESTeamMeetingRoleType) {
    NTESTeamMeetingRoleCaller,
    NTESTeamMeetingRoleCallee,
};

@interface TeamMeetingViewController ()<QNRTCEngineDelegate,
NTESTimerHolderDelegate,
PLPlayerDelegate,
ChatHandlerDelegate,
GACSocketDelegate>{
    
    NSInteger _meetingSeconds;
    BOOL _disableMic;
    BOOL _enableSpeaker;
    
    NSMutableArray *membersArr;
    NSMutableArray *secMembersArr;
    
    NSInteger leftedSecond;//离开n秒后，界面才能允许其再次加入
    NSMutableArray *leftmemberArr;//离开房间的人列表，防止网易接口延迟，当请求到的人中含有数组里面的人 则认为是已经离开 不再加入房间，等待一分钟后才能再次加入
    
    NSMutableArray *joinmemberArr;//刚进入房间的人列表，防止网易接口延迟，当请求到的人中不不含有数组里面的人 则认为是已经存在 不删除界面显示，等待一分钟后才允许删除
    
    NSInteger needRequestCount;
    BOOL IsRefreshingMembers;//检查刷新
    BOOL IsEnteringMember;//是否进了人，走了join方法
    
    BOOL IsNOFirst;//第一次进来 执行加入人时候 自己坐下来
    
    NSString *callIDRecord;
    
    SocketModel * socketModel;
    
    GCDAsyncSocketCommunicationManager *tcpSocketModel;
    SocketRequest *socketRequest;
    
    NSMutableArray *usersWithRoomid;
    NSMutableArray *usersDetailArr;
    
    
}



//collection 高度 设置与宽度一致
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *collectionHeightConstaint;


//所在的群 //要team id
//@property (nonatomic,strong) NIMTeam *team;

//邀请的人
@property (nonatomic,strong) NSMutableArray *invitedMembers;

//所在会议角色类型
@property (nonatomic,assign) NTESTeamMeetingRoleType role;

//会议
//@property (nonatomic,strong) NIMNetCallMeeting *meeting;

//等待被叫定时器
@property (nonatomic,strong) NTESTimerHolder *timerr;


@property (nonatomic, strong) NSMutableArray *mergeUserArray;//用户列表
@property (nonatomic, strong) NSMutableArray *mergeInfoArray;

@property (nonatomic, strong) QNRTCEngine *engine;

@property (nonatomic, strong) PLPlayer *player;

@end

@implementation TeamMeetingViewController



-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:YES];
    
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
        statusBar.backgroundColor = UIColorFromRGB(0x505053);
    }
    
    
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
//    [UIApplication sharedApplication].statusBarStyle =  UIStatusBarStyleDefault;
    
    
    //[UIApplication sharedApplication].statusBarHidden = YES;
    //[UIApplication sharedApplication].idleTimerDisabled = YES;
    self.navigationController.navigationBarHidden = YES;
    
    if (socketModel.delegate != self) {
        socketModel.delegate = self;
    }
    
    UIImageView *imageV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, self.tableView.frame.size.width, self.tableView.frame.size.height)];
    NSLog(@"width = %d",self.tableView.frame.size.width);
    imageV.image = [UIImage imageNamed:@"tableview背景"];
    imageV.alpha = backAlpha;
    self.tableView.backgroundView = imageV;
    self.topView.alpha = backAlpha;
    self.middViewImageV.alpha = backAlpha;
    
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    [UIApplication sharedApplication].statusBarHidden = NO;
    //[UIApplication sharedApplication].idleTimerDisabled = NO;
    self.navigationController.navigationBarHidden = NO;
    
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
    
    //[self leftMeeting];
    
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    if ([self isAdminUser:self.mergeUserId]) {
//        [self stopMergeStream];
    }
    [self.engine leaveRoom];
    //
    [[GCDTimerManager sharedInstance] cancelTimerWithName:@"refreshdetail"];
}

-(void)initScoket{
    //取单例
    //socketRequest = [SocketRequest share];
//    socketModel = [SocketModel share];
//    socketModel.delegate = self;
    
    tcpSocketModel = [GCDAsyncSocketCommunicationManager sharedInstance];
    socketRequest = [SocketRequest share];
    tcpSocketModel.socketDelegate = self;
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    
    //self.view.backgroundColor = UIColorFromRGB(0x1b1e20);
    [self initScoket];
    
    membersArr = [[NSMutableArray alloc] initWithCapacity:2];
    secMembersArr = [[NSMutableArray alloc] initWithCapacity:2];
    leftmemberArr = [[NSMutableArray alloc] initWithCapacity:2];
    joinmemberArr = [[NSMutableArray alloc] initWithCapacity:2];
    
    self.invitedMembers = [[NSMutableArray alloc] initWithCapacity:2];
    
    leftedSecond = delayDelete;//5秒内 不允许该人加入房间【界面上】
    //
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    self.collectionView.collectionViewLayout = layout;
    [self.collectionView registerNib:[UINib nibWithNibName:@"MeetingCollectionViewCell" bundle:[NSBundle mainBundle]] forCellWithReuseIdentifier:@"cell"];
    
    self.collectionHeightConstaint.constant = SCREEN_WIDTH/3/6*5*2;//设置高度与宽度相等
//    if (SCREEN_WIDTH <= 375) {
//        self.collectionHeightConstaint.constant = SCREEN_WIDTH/3*2 + CellHeightGap * 2;//设置高度与宽度相等
//    }
    
    self.tableView.tableFooterView = [UIView new];
    [self setupButtons];
    
    //NTESTeamMeetingCollectionSeparatorView *separatorView = [[NTESTeamMeetingCollectionSeparatorView alloc] initWithFrame:self.collectionView.bounds];
    //separatorView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    //separatorView.userInteractionEnabled = NO;
    //[self.collectionView addSubview:separatorView];
    
    self.topView.backgroundColor = [UIColor blackColor];
    
    //self.backgroundImageV.image = [UIImage imageNamed:@"语音背景"];
    
    //[self setupPlayer];
    
    [self checkServiceEnable:^(BOOL enable) {
        if (enable) {
            if (self.role == NTESTeamMeetingRoleCaller)
            {
                //[self reserveMeetting];
            }
            else if (self.role == NTESTeamMeetingRoleCallee)
            {
                //[self joinMeeting];
                //请求成员、请求token 以及加入房间
                
            }
            
            self.mergeInfoArray = [[NSMutableArray alloc] init];
            self.mergeUserArray = [[NSMutableArray alloc] init];
            [self setupEngine];
            
            //加入房间  ，在请求到房间成员后 加入房间
            [self joinRTCRoom];//token上个界面获取到了
            
            //请求房间成员信息 加入房间成功 请求房间信息
           // [self requestRoomUserListWithRoomName];
            
            //请求房间用户信息
            
            //_camera = NIMNetCallCameraFront;
            //_disableCamera = NO;
            
            [self addListeners];//添加代理
            
            //[self startVideoDataCheck];
            
        }else{
            [self dismiss];
        }
    }];
    
    __weak typeof(self)weakSelf=self;
    //定时刷新排行
    [[GCDTimerManager sharedInstance] scheduledDispatchTimerWithName:@"refreshdetail"
                                                        timeInterval:30
                                                               queue:nil
                                                             repeats:YES
                                                        actionOption:AbandonPreviousAction
                                                              action:^{
                                                                  [weakSelf requestRoomUserDetail];
                                                              }];
    
    
    
    return;
    
    //定时器，8秒刷新一次数据
//    [[GCDTimerManager sharedInstance] scheduledDispatchTimerWithName:@"checkRoomInfo"
//                                                        timeInterval:delayDelete
//                                                               queue:nil
//                                                             repeats:YES
//                                                        actionOption:AbandonPreviousAction
//                                                              action:^{
//                                                                  if(IsRefreshingMembers == NO && IsEnteringMember == NO){
//                                                                      NSLog(@"界面未再刷新中，进行检查界面数据");
//                                                                      //请求
//                                                                      //[weakSelf checkRoomInfos];
//                                                                  }else{
//                                                                      if(IsEnteringMember){
//                                                                          NSLog(@"正在进人。走了join");
//                                                                      }else{
//                                                                          NSLog(@"正在检查刷新，再等等刷新 wait wait wait");
//                                                                      }
//                                                                  }
//                                                                  //[[GCDTimerManager sharedInstance] cancelTimerWithName:@"checkRoomInfo"];
//                                                              }];
    
//    [self deleteFirstObjg];
//    [self JoindeleteFirstObjg];
    
    
    
    
}

#pragma mark - 收到消息
-(void)socketReadedData:(id)data forType:(GACRequestType)type{
    if(type == GACRequestType_bindSuccess){
        NSLog(@"绑定成功");
    }else if(type == GACRequestType_refreshDetail){
        [self requestRoomUserDetail];
    }
    
}

#pragma mark - 初始化七牛语音
- (void)setupEngine {
    self.engine = [[QNRTCEngine alloc] init];
    self.engine.delegate = self;
    self.engine.statisticInterval = 3;
    self.engine.autoSubscribe = YES;
    
    [self.player.playerView addSubview:self.engine.previewView];
    
    //开启摄像头，开启后 对方能看到你的摄像头
    //[self.engine startCapture];
    
    _enableSpeaker = NO;//默认开启扬声器
    
}

- (void)setupPlayer {
    PLPlayerOption *option = [PLPlayerOption defaultOption];
    PLPlayFormat format = kPLPLAY_FORMAT_UnKnown;
    
    [option setOptionValue:@(format) forKey:PLPlayerOptionKeyVideoPreferFormat];
    [option setOptionValue:@(kPLLogNone) forKey:PLPlayerOptionKeyLogLevel];
    
    self.player = [PLPlayer playerWithURL:nil option:option];
    //[self.view  insertSubview:self.player.playerView atIndex:0];
    [self.view addSubview:self.player.playerView];
    [self.player.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view).insets(UIEdgeInsetsMake(0, 0, 0, 0));
    }];
    
    self.player.delegateQueue = dispatch_get_main_queue();
    self.player.playerView.contentMode = UIViewContentModeScaleAspectFit;
    self.player.delegate = self;
    
}

#pragma mark - 请求房间用户列表
// 请求房间用户列表
-(void)requestRoomUserListWithRoomName{
    //http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/roomListUser?registerid=1AF2B225-9EC5-4769-8F25-F231BF374AF5&token=570504943&roomname=1084589
    NSString *httpRequest = [NSString stringWithFormat:@"http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/roomListUser?registerid=%@&token=%@&roomname=%@",[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId,[NFUserEntity shareInstance].clientId,self.roomName];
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
                usersWithRoomid = [[NSMutableArray alloc] initWithCapacity:2];
                for (NSDictionary *dict in userArr) {
                    NSLog(@"");
                    if (usersWithRoomid) {
                        [usersWithRoomid addObject:[dict objectForKey:@"userId"]];
                    }else{
                        usersWithRoomid = [NSMutableArray new];
                        [usersWithRoomid addObject:[dict objectForKey:@"userId"]];
                    }
                }
                //当请求到房间用户id列表，传入两个数组，将不同的地方初始化
                [self checkMembersWirhOriginal:self.invitedMembers AndNewArr:usersWithRoomid];
                
                needRequestCount = usersWithRoomid.count;
                //向酷狗请求数据
                for (NSString *roomid in usersWithRoomid) {
                    if (roomid) {
                        [self getMemberheadAndNameWithRoomId:roomid];
                    }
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

#pragma mark - 请求用户列表下面展示数据
-(void)requestRoomUserDetail{
    //@"1342653"
    //http://fx.service.kugou.com/fx-rank-service/web/rank/getCurrentRank.json?roomId=1492154&_v=7.0.0&_p=101
    NSString *httpRequest = [NSString stringWithFormat:@"http://fx.service.kugou.com/fx-rank-service/web/rank/getCurrentRank.json?roomId=%@&_v=7.0.0&_p=101",self.roomName];
    NetWorkingManager *NetWorking = [[NetWorkingManager alloc] init];
    [NetWorking sendGetAsynchronizeRequestWithMethod:httpRequest parameters:@{} callback:^(NSError *error, id result) {
        if(result){
            NSDictionary *dict = result;
            if ([dict objectForKey:@"data"] && [[dict objectForKey:@"data"] isKindOfClass:[NSArray class]]) {
                NSLog(@"");
                [SVProgressHUD dismiss];
                //将userId解析出来，再去向酷狗要数据
                NSArray *userDetailInfo = [dict objectForKey:@"data"];
                usersDetailArr = [NSMutableArray new];
                int num = 1;
                for (NSDictionary *detail in userDetailInfo) {
                    DetailEntity *entity = [DetailEntity new];
                    entity.num = num;
                    entity.headImageString = [[detail objectForKey:@"userLogo"] description];
                    entity.nickName = [[detail objectForKey:@"nickName"] description];
                    entity.levelString = [[detail objectForKey:@"richLevel"] description];
                    entity.starCount = [[detail objectForKey:@"total"] description];
                    num++;
                    [usersDetailArr addObject:entity];
                }
                [self.tableView reloadData];
                
            }else{
                [SVProgressHUD showErrorWithStatus:kWrongMessage];
            }
        }else{
            if(error){
            }
        }
    }];
}



- (void)requestRoomUserList {
    
//    [QRDNetworkUtil requestRoomUserListWithRoomName:self.roomName appId:self.appId completionHandler:^(NSError *error, NSDictionary *userListDic) {
//        [wself.view hideFullLoading];
//
//        if (error) {
//            [wself.view showFailTip:error.description];
//            //[wself addLogString:@"请求用户列表出错，请检查网络😂"];
//        } else {
//            [wself dealRoomUsers:userListDic];
//        }
//    }];
}

- (void)getRoomInfoManagerCallBack:(id)data
{
    if (data)
    {
        NSDictionary *dict = data;
        if ([dict objectForKey:@"data"] && [[dict objectForKey:@"data"] isKindOfClass:[NSDictionary class]]) {
            [SVProgressHUD dismiss];
            
            
        }else{
            [SVProgressHUD showErrorWithStatus:kWrongMessage];
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
    
}

#pragma mark - 处理房间用户
- (void)dealRoomUsers:(NSDictionary *)usersDic {
    NSArray * userArray = [usersDic objectForKey:@"users"];
    if (0 == userArray.count) {
        [self.view showTip:@"房间中暂时没有其他用户"];
        //[self addLogString:@"房间中暂时没有其他用户"];
    }
    
    BOOL isAdminExist = NO;
    for (NSDictionary *dic in userArray) {
        NSString *userId =[dic objectForKey:@"userId"];
        if ([self isAdminUser:userId]) {
            isAdminExist = YES;
        }
    }
    
    NSString *logStr = nil;
    if (![self isAdmin]) {
        if (!isAdminExist) {
            //self.mergeUserId = @"admin";
            //logStr = @"房间中不存在 admin，你将以 admin 身份控制合流";
        }
    }
    
    if (logStr) {
        [self.view showSuccessTip:logStr];
        //[self addLogString:logStr];
    }
    
    //[self requestToken];
    //[self joinRTCRoom];
    
    if ([self isAdminUser:self.mergeUserId]) {
        //[self setupSettingView];
    }
    
}

#pragma mark - 请求房间token
- (void)requestToken {
    [self.view showFullLoadingWithTip:@"请求 token..."];
    __weak typeof(self) wself = self;
    [QRDNetworkUtil requestTokenWithRoomName:self.roomName appId:self.appId userId:self.mergeUserId completionHandler:^(NSError *error, NSString *token) {
        
        [wself.view hideFullLoading];
        
        if (error) {
            [wself.view showFailTip:error.description];
            //[wself addLogString:@"请求 token 出错，请检查网络😂"];
        } else {
            NSString *str = [NSString stringWithFormat:@"获取到 token: %@", token];
            //房间 1111
            //4606 //qacl93r-n0q4YN7L4LEenRASh1lrew927KT95UnF:M3g3VKdivnSbPQwHHCisLt1Xpjg=:eyJhcHBJZCI6ImR6OGxoZThvbiIsInJvb21OYW1lIjoiMTExMSIsInVzZXJJZCI6IjQ2MDYxIiwiZXhwaXJlQXQiOjE1NDg1NjEzMjMsInBlcm1pc3Npb24iOiJ1c2VyIn0=
            //46061 //qacl93r-n0q4YN7L4LEenRASh1lrew927KT95UnF:PSjo-70dpo15wHK9CXxrLm_VV4U=:eyJhcHBJZCI6ImR6OGxoZThvbiIsInJvb21OYW1lIjoiMTExMSIsInVzZXJJZCI6IjQ2MDYiLCJleHBpcmVBdCI6MTU0ODU2MTMyMywicGVybWlzc2lvbiI6InVzZXIifQ==
            //46062  //qacl93r-n0q4YN7L4LEenRASh1lrew927KT95UnF:0Ljq9a6d4_PArunVZZ84qT5Z9Sg=:eyJhcHBJZCI6ImR6OGxoZThvbiIsInJvb21OYW1lIjoiMTExMSIsInVzZXJJZCI6IjQ2MDYyIiwiZXhwaXJlQXQiOjE1NDg1NjEzMjMsInBlcm1pc3Npb24iOiJ1c2VyIn0=
            
            //房间2222
            //9063 qacl93r-n0q4YN7L4LEenRASh1lrew927KT95UnF:6tI_8EKI165dmw7lIpOBbmsxdbs=:eyJhcHBJZCI6ImR6OGxoZThvbiIsInJvb21OYW1lIjoiMjIyMiIsInVzZXJJZCI6IjkwNjMiLCJleHBpcmVBdCI6MTU0ODU2MTMyMywicGVybWlzc2lvbiI6InVzZXIifQ==
            //90631  qacl93r-n0q4YN7L4LEenRASh1lrew927KT95UnF:cbUlubXPVoeskSk3eBj60DWN6rg=:eyJhcHBJZCI6ImR6OGxoZThvbiIsInJvb21OYW1lIjoiMjIyMiIsInVzZXJJZCI6IjkwNjMxIiwiZXhwaXJlQXQiOjE1NDg1NjEzMjMsInBlcm1pc3Npb24iOiJ1c2VyIn0=
            
            //[self addLogString:str];
            //token = @"qacl93r-n0q4YN7L4LEenRASh1lrew927KT95UnF:PSjo-70dpo15wHK9CXxrLm_VV4U=:eyJhcHBJZCI6ImR6OGxoZThvbiIsInJvb21OYW1lIjoiMTExMSIsInVzZXJJZCI6IjQ2MDYiLCJleHBpcmVBdCI6MTU0ODU2MTMyMywicGVybWlzc2lvbiI6InVzZXIifQ==";
            //wself.token = token;
            [wself joinRTCRoom];
            //user not exist
            
        }
    }];
}

#pragma mark - 加入房间
- (void)joinRTCRoom {
    [self.view showNormalLoadingWithTip:@"加入房间中..."];
    //self.token = @"qacl93r-n0q4YN7L4LEenRASh1lrew927KT95UnF:F8WM1QGQQBo1o8O9iGPQY6-CAxU=:eyJhcHBJZCI6ImR6OGxoZThvbiIsInJvb21OYW1lIjoiMjczMTAxNiIsInVzZXJJZCI6IjkwNjMzIiwiZXhwaXJlQXQiOjE1NTEyMzQ1OTEsInBlcm1pc3Npb24iOiJ1c2VyIn0=";
    [self.engine joinRoomWithToken:self.token];
}



- (IBAction)sdaf:(id)sender {
    
    if(IsRefreshingMembers == NO){
        NSLog(@"界面未再刷新中，进行检查界面数据");
        //请求
        [self checkRoomInfos];
    }else{
        NSLog(@"正在刷新数据，再等五秒");
    }
}


//刷新房间数据
-(void)checkRoomInfos{
    IsRefreshingMembers = YES;
    if(callIDRecord.length > 0){
        //根据callIDRecord 检查界面信息是否准确
        [self checkMembersCorrect];
    }
    
    
}

- (NSInteger)sections
{
    return 2;
}

- (NSInteger)rowsInSection
{
    return 3;
}

-(void)setupButtons{
    
    //静自己的音
    [self.micDisableButton setImage:[UIImage imageNamed:@"btn_meeting_mic_disable_normal"] forState:UIControlStateNormal];
    [self.micDisableButton setImage:[UIImage imageNamed:@"btn_meeting_mic_disable_pressed"] forState:UIControlStateHighlighted];
    [self.micDisableButton setImage:[UIImage imageNamed:@"btn_meeting_mic_disable_selected"] forState:UIControlStateSelected];
    [self.micDisableButton setImage:[UIImage imageNamed:@"btn_meeting_mic_disable_selected_pressed"] forState:UIControlStateSelected | UIControlStateHighlighted];
    
    //扬声器
    [self.speakerDisableButton setImage:[UIImage imageNamed:@"btn_meeting_speaker_disable_normal"] forState:UIControlStateNormal];
    [self.speakerDisableButton setImage:[UIImage imageNamed:@"btn_meeting_speaker_disable_pressed"] forState:UIControlStateHighlighted];
    
    [self.speakerDisableButton setImage:[UIImage imageNamed:@"听筒模式"] forState:UIControlStateSelected];
    
    //[self.speakerDisableButton setImage:[UIImage imageNamed:@"btn_meeting_speaker_disable_selected_pressed"] forState:UIControlStateSelected | UIControlStateHighlighted];
    
    //挂断
    [self.hangupButton setImage:[UIImage imageNamed:@"btn_meeting_hangup_normal"] forState:UIControlStateNormal];
    [self.hangupButton setImage:[UIImage imageNamed:@"btn_meeting_hangup_pressed"] forState:UIControlStateHighlighted];
    
}

#pragma mark - 静音
- (IBAction)micClick:(UIButton *)sender {
    
    _disableMic = !_disableMic;
    self.micDisableButton.selected = _disableMic;
//    [[NIMAVChatSDK sharedSDK].netCallManager setMute:_disableMic];
    //muteAudio
    [self.engine muteAudio:_disableMic];
}

#pragma mark - 扬声器
- (IBAction)disableSpeaker:(UIButton *)sender {
    
    _enableSpeaker = !_enableSpeaker;
    self.speakerDisableButton.selected = _enableSpeaker;
//    [[NIMAVChatSDK sharedSDK].netCallManager setSpeaker:_enableSpeaker];
    self.engine.muteSpeaker = _enableSpeaker;
    
}

#pragma mark -
- (IBAction)forbidUserSpeak:(id)sender {
    
}

#pragma mark - 挂断
- (IBAction)hangUpClick:(id)sender {
   
   [self leftMeeting];
   //[self.navigationController popViewControllerAnimated:YES];
    
}

-(void)leftMeeting{
    [self.engine leaveRoom];
//    [[NIMAVChatSDK sharedSDK].netCallManager leaveMeeting:self.meeting];
    [[GCDTimerManager sharedInstance] cancelTimerWithName:@"checkRoomInfo"];
    [[GCDTimerManager sharedInstance] cancelTimerWithName:@"deleteFirstObj"];
    [[GCDTimerManager sharedInstance] cancelTimerWithName:@"JoindeleteFirstObj"];
    
}

- (void)joinMeeting
{
    __weak typeof(self) weakSelf = self;
    dispatch_block_t onError = ^(void){
        // 直接插入一条空 Tip 消息
        [weakSelf sendJoinErrorTip];
        [weakSelf dismiss];
    };
    
//    [[NIMAVChatSDK sharedSDK].netCallManager joinMeeting:self.meeting completion:^(NIMNetCallMeeting * _Nonnull meeting, NSError * _Nonnull error) {
//        if (!error)
//        {
//            // 启动定时器
//            [weakSelf startTimer];
//            [[NIMAVChatSDK sharedSDK].netCallManager setSpeaker:YES];//设置为扬声器
//            callIDRecord = [NSString stringWithFormat:@"%ld",meeting.callID];
//            //根据chatid 获取群详情
//            [self getAllMembersWithChatId:[NSString stringWithFormat:@"%ld",meeting.callID]];
//        }
//        else
//        {
//            //DDLogError(@"join meeting error! error %@",error);
//            [SVProgressHUD showErrorWithStatus:[NSString stringWithFormat:@"join meeting error! error %@",error]];
//            dispatch_async_main_safe(onError);
//        }
//    }];
}

//#pragma mark - 检查界面信息
//-(void)checkMembersCorrect{
//    //用callIDRecord
//    if(callIDRecord.length > 0){
//        //根据chatid 获取群详情
//        [self getAllMembersWithChatId:callIDRecord];
//    }
//
//}

#pragma mark - 去重self.invitedMembers
-(void)checkIsRepeat{
    NSMutableArray *arr = [NSMutableArray new];
    for (NTESMeetingMember *member in self.invitedMembers) {
        int repeat = 0;
        for (NTESMeetingMember *memberObj in self.invitedMembers) {
            if ([member.userId isEqualToString:memberObj.userId]) {
                repeat ++;
            }
        }
        if (repeat > 1) {
            //如果大于1 则说明有重复的
            [arr addObject:member];
        }
    }
    
    if (arr.count > 0) {
        [self.invitedMembers removeObjectsInArray:arr];
    }
    
    //将房主放第一位
    NTESMeetingMember *fzMember = [NTESMeetingMember new];
    int changeIndex = 0;
    for (int i = 0; i<self.invitedMembers.count; i++) {
        NTESMeetingMember *memberr = [self.invitedMembers objectAtIndex:i];
        if ([memberr.roomId isEqualToString:self.roomName] && i > 0) {
            changeIndex = i;
        }
    }
    if (changeIndex > 0) {
        NTESMeetingMember *moveM = self.invitedMembers[0];
        self.invitedMembers[0] = self.invitedMembers[changeIndex];
        self.invitedMembers[changeIndex] = moveM;
    }
    [self.collectionView reloadData];
}

#pragma mark - 检查界面信息
-(void)checkMembersCorrect{
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:8];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:callIDRecord forKey:@"wangyi_roomid"];
    [NoticeManager execute:@selector(getAllMembersManager) target:self callback:@selector(checkMembersCorrectCallBack:) args:sendDic,nil];
}

- (void)checkMembersCorrectCallBack:(id)data
{
    if (data)
    {
        [SVProgressHUD dismiss];
        NSDictionary *dict = data;
        NSArray *memberArr = [dict objectForKey:@"members"];
        membersArr = [NSMutableArray new];
        int i = 0;
        for (NSDictionary *infoD in memberArr) {
            NTESMeetingMember *member = [NTESMeetingMember new];
            //member.accid = [[infoD objectForKey:@"accid"] description];
            member.state = NTESMeetingMemberStateConnected;
            [membersArr addObject:member];
            i++;
        }
        //核对
//      //需要添加的
        NSMutableArray *needAddArr = [NSMutableArray new];
        NSMutableString *cidStrings = [[NSMutableString alloc] initWithString:@""];
        for (int i = 0; i<membersArr.count; i++) {
            NTESMeetingMember *checkMember = membersArr[i];
            for (int j = 0; j<self.invitedMembers.count; j++) {
                NTESMeetingMember *checkedMember = self.invitedMembers[j];
                if ([checkMember.accid isEqualToString:checkedMember.accid] && checkedMember.avatarUrlString.length > 0) {
                    break;
                }else if (j == self.invitedMembers.count-1){
                    //到这里说明本地invitedMembers 和 服务器返回的membersArr 不一致，本地缺少成员，需要调整
                    //再次判断 是否该人是刚离开的，刚离开的 呗暂时拉黑界面
                    BOOL IsInBlack = NO;
                    for (NTESMeetingMember *delayBlack in leftmemberArr) {
                        if ([delayBlack.accid isEqualToString:checkMember.accid]) {
                            NSLog(@"accid = %@ 暂时拉黑 不能显示在房间里",delayBlack.accid);
                            IsInBlack = YES;
                        }
                    }
                    if(!IsInBlack){
                        [needAddArr addObject:checkMember];
                    }
                }
            }
        }
        
        NSMutableArray *needDeleteArr = [NSMutableArray new];
        //需要删除的
        for (int i = 0; i<self.invitedMembers.count; i++) {
            NTESMeetingMember *checkMember = self.invitedMembers[i];
            for (int j = 0; j<membersArr.count; j++) {
                NTESMeetingMember *checkedMember = membersArr[j];
                if ([checkMember.accid isEqualToString:checkedMember.accid]) {
                    break;
                }else if (j == membersArr.count-1){
                    //到这里说明本地invitedMembers 和 服务器返回的membersArr 不一致，本地多余成员，需要调整
                    
                    BOOL IsInWhite = NO;
                    for (NTESMeetingMember *delayWhite in joinmemberArr) {
                        if ([delayWhite.accid isEqualToString:checkMember.accid]) {
                            NSLog(@"accid = %@ 暂时白名单 不能从房间里删除",delayWhite.accid);
                            IsInWhite = YES;
                        }
                    }
//                    if(!IsInWhite && ![checkMember.accid isEqualToString:[NIMSDK sharedSDK].loginManager.currentAccount]){
                    if(!IsInWhite && NO){
                        //不在白名单 并且不能删除本人
                        [needDeleteArr addObject:checkMember];
                        NSLog(@"需要删除一个人 name = %@",checkMember.accid);
                    }
                    
                }
            }
        }
        [self.invitedMembers removeObjectsInArray:needDeleteArr];
        
        if (needAddArr.count > 0) {
            int i = 0;
            for (NTESMeetingMember *needAddMember in needAddArr) {
                if(i>0){
                    [cidStrings appendString:@","];
                }
                [cidStrings appendString:needAddMember.accid];
                
            }
            
            NSLog(@"本地invitedMembers数据与服务器membersArr数据不相同 self.invitedMembers = %@ || membersArr = %@ \\  needAddArr = %@",self.invitedMembers,membersArr,needAddArr);
            //[self.invitedMembers addObjectsFromArray:needAddArr];//add进去半成品 只有accid【通过accid获取 roomid和头像等】
            //[self MembersDetailInfoWChatIds:cidStrings];//请求详细信息
        }else if(needDeleteArr.count > 0){
            [self.collectionView reloadData];
            //刷新完
            IsRefreshingMembers = NO;//没有错误，允许进行下一次检查
            //NSLog(@"删除完多余人，允许进行下一次检查");
        }
        else{
            IsRefreshingMembers = NO;//没有错误，允许进行下一次检查
            //NSLog(@"没有错误，允许进行下一次检查");
        }
        
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
    
}


//http://118.31.42.0:8080/kugou/public/index.php/mobile/chat/roomListUser?registerid=1AF2B225-9EC5-4769-8F25-F231BF374AF5&token=570504943&roomname=1084589

#pragma mark - 获取房间所有人
-(void)getAllMembersWithChatId:(NSString *)chatid{
    //[SVProgressHUD show];
    
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:8];
    [sendDic setObject:[JPUSHService registrationID].length > 0?[JPUSHService registrationID]:[SystemInfo shareSystemInfo].deviceId forKey:@"registerid"];
    [sendDic setObject:[NFUserEntity shareInstance].clientId forKey:@"token"];
    [sendDic setObject:chatid forKey:@"wangyi_roomid"];
    
    [NoticeManager execute:@selector(getAllMembersManager) target:self callback:@selector(getAllMembersManagerCallBack:) args:sendDic,nil];
}

- (void)getAllMembersManagerCallBack:(id)data
{
    if (data)
    {
        [SVProgressHUD dismiss];
        NSDictionary *dict = data;
        NSArray *memberArr = [dict objectForKey:@"members"];
        NSMutableString *cidStrings = [[NSMutableString alloc] initWithString:@""];
        membersArr = [NSMutableArray new];
        int i = 0;
        for (NSDictionary *infoD in memberArr) {
            NTESMeetingMember *member = [NTESMeetingMember new];
            member.accid = [[infoD objectForKey:@"accid"] description];
            member.state = NTESMeetingMemberStateConnected;
            if(i>0){
                [cidStrings appendString:@","];
            }
            [cidStrings appendString:[[infoD objectForKey:@"accid"] description]];
            [membersArr addObject:member];
            i++;
        }
        //请求个人信息
        //[self MembersDetailInfoWChatIds:cidStrings];
        
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
    
}




#pragma mark - 获取成员头像昵称
-(void)getMemberheadAndNameWithRoomId:(NSString *)roomid{
    NSString *httpRequest = [NSString stringWithFormat:@"http://fx.service.kugou.com/VServices/RoomService.RoomService.roomInfo/%@",roomid];
    NetWorkingManager *NetWorking = [[NetWorkingManager alloc] init];
    [NetWorking sendGetAsynchronizeRequestWithMethod:httpRequest parameters:@{} callback:^(NSError *error, id result) {
        if(result == nil){
            
        }else{
            if(error){
                NSLog(@"头像昵称获取失败 error1 = %@",error);
            }else{
                NSDictionary *dict = result;
                NSDictionary *infoDict = [dict objectForKey:@"data"];
                //刷新cell,根据roomid 找到model，然后更改 再放回原位 刷新cell
                NTESMeetingMember *member = [self findMemberWithUserid:[[infoDict objectForKey:@"userId"] description]];
                if(!member){
                    //return ;
                    member = [NTESMeetingMember new];
                    member.userId = [[infoDict objectForKey:@"userId"] description];
                    member.roomId = [[infoDict objectForKey:@"roomId"] description];
                }
                if([self.roomName isEqualToString:member.roomId]){
                    member.IsFangZhu = YES;
                }
                member.showName = [[infoDict objectForKey:@"nickName"] description];
                NSMutableString *logoImageString = [[NSMutableString alloc] initWithString:[[infoDict objectForKey:@"userLogo"] description]];
                [logoImageString stringByReplacingOccurrencesOfString:@"45" withString:@"200"];
                [logoImageString stringByReplacingOccurrencesOfString:@"60" withString:@"200"];
                member.avatarUrlString = [NSString stringWithString:logoImageString];
                member.starIcon = [[infoDict objectForKey:@"starIcon"] description];
                NSUInteger index = [self findInvitedMembersIndex:member.userId];
                //当砸在本地根据accid查找index， 没找到则返回999大于100
                if(index > 100){
                    //说明是新进的人
                    //判断是否有空位置,如果没有空位 则add到最后
                    [self sitdownWithMember:member];
                    
                }else{
                    //一般不会走这里
//                    [self.invitedMembers replaceObjectAtIndex:index withObject:member];                //刷新cell
//                    NSIndexPath *indexPath = [self findIndexPath:member.accid];
//                    if (!indexPath) {
//                        return;
//                    }
//                    MeetingCollectionViewCell *cell = (MeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
//                    [cell refreshWithUserInfo:member];//刷新数据
                    //检查invitedMembers中是否有重复model，去除重复
                }
                
                [self checkIsRepeat];
                
                NSLog(@"请求到了 showName = %@ 的人头像昵称",member.showName);
                
                needRequestCount -- ;
                if (needRequestCount == 0) {
                    IsRefreshingMembers = NO;//当全部请求完毕才允许进行下次请求
                }
                
            }
        }
        
    }];
}

- (void)getMemberheadAndNameWithRoomIdManagerCallBack:(id)data
{
    if (data)
    {
        [SVProgressHUD dismiss];
        
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
}

- (void)addListeners
{
//    [[NIMAVChatSDK sharedSDK].netCallManager addDelegate:self];
}

- (void)removeListeners
{
//    [[NIMAVChatSDK sharedSDK].netCallManager removeDelegate:self];
}

- (void)dismiss
{
    //[self dismissViewControllerAnimated:YES completion:nil];
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)sendJoinErrorTip
{
//    NIMMessage *message = [NTESSessionMsgConverter msgWithTip:@"加入视频聊天失败"];
//    NIMSession *session = [NIM/Session session:self.team.teamId type:NIMSessionTypeTeam];
//    [[NIMSDK sharedSDK].conversationManager saveMessage:message forSession:session completion:nil];
}


- (void)startTimer
{
    _meetingSeconds = 0;
    _timerr = [[NTESTimerHolder alloc] init];
    [_timerr startTimer:1 delegate:self repeats:YES];
}

//- (NIMNetCallMeeting *)makeMeeting
//{
//    NIMNetCallMeeting *meeting = [[NIMNetCallMeeting alloc] init];
//    meeting.type = NIMNetCallMediaTypeAudio;
//    meeting.actor = YES;
//
//    //NIMNetCallOption *option = [[NIMNetCallOption alloc] init];
//    //[self fillUserSetting:option];
//    //option.videoCaptureParam.videoCrop = NIMNetCallVideoCrop1x1;
//    //meeting.option = option;
//
//    return meeting;
//}

//- (void)fillUserSetting:(NIMNetCallOption *)option
//{
//
//
//
//}

//当自己邀请 【查看是否超时 某人未接听】
- (void)checkForTimeoutCallee
{
    
}

//将已经走掉的人的userid 设置为nil，下次来人 如果userid为nil，则坐下
-(void)checkMembersWirhOriginal:(NSMutableArray *)inviteArr AndNewArr:(NSArray *)arr{
    NSMutableArray *delteArr = [NSMutableArray new];
    for (int i = 0; i<inviteArr.count; i++) {
        NTESMeetingMember *memberOld = inviteArr[i];
        BOOL ret = YES;
        for (NSString *roomid in arr) {
            if ([roomid isEqualToString:memberOld.roomId]) {
                //当有这个人 则不需要置空
                ret = NO;
            }
        }
        if(ret){
            [delteArr addObject:memberOld];
        }
        
//        if (ret) {
//            memberOld.userId = nil;
//            memberOld.roomId = nil;
//            [self.invitedMembers replaceObjectAtIndex:i withObject:memberOld];
//
//        }
    }
    if(delteArr.count > 0){
        [self.invitedMembers removeObjectsInArray:delteArr];
    }
    
}

//进人坐下
-(void)sitdownWithMember:(NTESMeetingMember *)member{
    for (int i = 0; i<self.invitedMembers.count; i++) {
        NTESMeetingMember *memberObj = [self.invitedMembers objectAtIndex:i];
        if(memberObj.userId == nil){
            [self.invitedMembers replaceObjectAtIndex:i withObject:member];
            return;
        }
    }
    [self.invitedMembers addObject:member];
}

//根据id获取self.invitedMembers中的index
-(NSUInteger)findInvitedMembersIndex:(NSString *)accid{
    for (int i = 0; i<self.invitedMembers.count; i++) {
        NTESMeetingMember *member = [self.invitedMembers objectAtIndex:i];
        if([member.userId isEqualToString:accid]){
            return i;
        }
    }
    
    return 999;
}

//根据id获取member
- (NTESMeetingMember *)findMember:(NSString *)accid
{
    for (NTESMeetingMember *member in self.invitedMembers)
    {
        if ([member.accid isEqualToString:accid]) {
            return member;
        }
    }
    return nil;
}


- (NTESMeetingMember *)findMemberWithUserid:(NSString *)userid
{
    for (NTESMeetingMember *member in secMembersArr)
    {
        if ([member.userId isEqualToString:userid]) {
            return member;
        }
    }
    return nil;
}

//根据userid获取indexpath
- (NSIndexPath *)findIndexPath:(NSString *)userId
{
    NSInteger index = 0;
    for (NTESMeetingMember *member in self.invitedMembers)
    {
        if ([member.accid isEqualToString:userId]) {
            break;
        }
        index++;
    }
    if (index >= self.invitedMembers.count) {
        return nil;
    }
    NSInteger section = index / self.sections;
    NSInteger row = index % self.rowsInSection;
    return [NSIndexPath indexPathForRow:row inSection:section];
}

//根据indexpath 获取member
- (NTESMeetingMember *)findMemberWithIndexPath:(NSIndexPath *)indexPath
{
    NSInteger index = indexPath.section * self.rowsInSection + indexPath.row;
    if (self.invitedMembers.count > index) {
        return [self.invitedMembers objectAtIndex:index];
    }
    return nil;
}

//根据uid请求用户信息
- (void)getUserinfo:(NSString *)uid AndMeetingName:(NSString *)name
{
    //[SVProgressHUD show];
    return;
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:uid forKey:@"uid"];
    [sendDic setObject:@"1qaz" forKey:@"teamId"];
    [sendDic setObject:@"1" forKey:@"section"];
    [sendDic setObject:@"2" forKey:@"row"];
    [NoticeManager execute:@selector(getUserinfoManager) target:self callback:@selector(getUserinfoManagerCallBack:) args:sendDic,nil];
}

- (void)getUserinfoManagerCallBack:(id)data
{
    if (data)
    {
        NSDictionary *userInfo = data;
        NTESMeetingMember *newMemberInfo = [userInfo objectForKey:@"member"];
        //根据indexpath 刷新cell
        NSUInteger index = [self findInvitedMembersIndex:newMemberInfo.accid];
        if(index > 5){
            [SVProgressHUD showWithStatus:@"系统错误getUserinfo"];
            return;
        }
        [self.invitedMembers replaceObjectAtIndex:index withObject:newMemberInfo];
        NSIndexPath *indexPath = [self findIndexPath:newMemberInfo.accid];
        if(!indexPath){
            return;
        }
        MeetingCollectionViewCell *cell = (MeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
        [cell refreshWithUserInfo:newMemberInfo];//刷新数据
        
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
    
}

-(void)resetMergeFrame{

}
//
- (void)resetUserList {

}
//
//- (void)playStream {
//
//}

- (void)addMergeInfoWithTracks:(NSArray *)tracks userId:(NSString *)userId {
    
    for (QNTrackInfo *trackInfo in tracks) {
        QRDMergeInfo *mergeInfo = [[QRDMergeInfo alloc] init];
        mergeInfo.trackId = trackInfo.trackId;
        mergeInfo.userId = userId;
        mergeInfo.kind = trackInfo.kind;
        mergeInfo.merged = YES;
        mergeInfo.trackTag = trackInfo.tag;
        
        if (trackInfo.kind == QNTrackKindVideo) {
            [self.mergeInfoArray insertObject:mergeInfo atIndex:0];
        }
        else {
            [self.mergeInfoArray addObject:mergeInfo];
        }
    }
    
    if (![self.mergeUserArray containsObject:userId]) {
        [self.mergeUserArray addObject:userId];
    }
}

- (void)removeMergeInfoWithTracks:(NSArray *)tracks userId:(NSString *)userId {
    for (QNTrackInfo *trackInfo in tracks) {
        [self removeMergeInfoWithTrackId:trackInfo.trackId];
    }
    
    BOOL deleteUser = YES;
    for (QRDMergeInfo *info in self.mergeInfoArray) {
        if ([info.userId isEqualToString:userId]) {
            deleteUser = NO;
            break;
        }
    }
    if (deleteUser) {
        [self.mergeUserArray removeObject:userId];
    }
}

- (void)removeMergeInfoWithUserId:(NSString *)userId {
    if (self.mergeInfoArray.count <= 0) {
        return;
    }
    
    for (NSInteger index = self.mergeInfoArray.count - 1; index >= 0; index--) {
        QRDMergeInfo *info = self.mergeInfoArray[index];
        if ([info.userId isEqualToString:userId]) {
            [self.mergeInfoArray removeObject:info];
        }
    }
    
    [self.mergeUserArray removeObject:userId];
}

- (void)removeMergeInfoWithTrackId:(NSString *)trackId {
    if (self.mergeInfoArray.count <= 0) {
        return;
    }
    
    for (NSInteger index = self.mergeInfoArray.count - 1; index >= 0; index--) {
        QRDMergeInfo *info = self.mergeInfoArray[index];
        if ([info.trackId isEqualToString:trackId]) {
            [self.mergeInfoArray removeObject:info];
        }
    }
}

#pragma mark - QNRTCEngineDelegate

/**
 * SDK 运行过程中发生错误会通过该方法回调，具体错误码的含义可以见 QNTypeDefines.h 文件
 */
- (void)RTCEngine:(QNRTCEngine *)engine didFailWithError:(NSError *)error {
    
    NSString *str = [NSString stringWithFormat:@"SDK 运行过程中发生错误会通过该方法回调，具体错误码的含义可以见 QNTypeDefines.h 文件:\nerror: %@",  error];
    //[self addLogString:str];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.view hiddenLoading];
        [self.view showFailTip:error.localizedDescription];
    });
}

/**
 * 房间状态变更的回调。当状态变为 QNRoomStateReconnecting 时，SDK 会为您自动重连，如果希望退出，直接调用 leaveRoom 即可
 */
- (void)RTCEngine:(QNRTCEngine *)engine roomStateDidChange:(QNRoomState)roomState {
    
    NSDictionary *roomStateDictionary =  @{
                                           @(QNRoomStateIdle) : @"Idle",
                                           @(QNRoomStateConnecting) : @"Connecting",
                                           @(QNRoomStateConnected): @"Connected",
                                           @(QNRoomStateReconnecting) : @"Reconnecting",
                                           @(QNRoomStateReconnected) : @"Reconnected"
                                           };
    NSString *str = [NSString stringWithFormat:@"房间状态变更的回调。当状态变为 QNRoomStateReconnecting 时，SDK 会为您自动重连，如果希望退出，直接调用 leaveRoom 即可:\nroomState: %@",  roomStateDictionary[@(roomState)]];
    //[self addLogString:str];
    if([roomStateDictionary[@(roomState)] isEqualToString:@"Idle"]){
        dispatch_async(dispatch_get_main_queue(), ^(void) {
            [self.navigationController popViewControllerAnimated:YES];
        });
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [self.view hiddenLoading];
        
        if (QNRoomStateConnected == roomState) {
            [self.view showSuccessTip:@"加入房间成功"];
            dispatch_main_async_safe(^{
                [self resetMergeFrame];
                [self resetUserList];
                //[self playStream];
                [self publish];//开启语音功能【或音视频】
                [self startTimer];
            });
        } else if (QNRoomStateReconnecting == roomState) {
            [self.view showNormalLoadingWithTip:@"正在重连..."];
        } else if (QNRoomStateReconnected == roomState) {
            [self.view showSuccessTip:@"重新加入房间成功"];
        }
        
        [self requestRoomUserListWithRoomName];
        [self requestRoomUserDetail];
        
    });
}

- (void)publish {
    
    self.bitrate = 1;
    self.videoEncodeSize = CGSizeMake(300, 300);//我方 视频头像框大小
    //[self.engine setExternalAudioSourceEnabled:NO];
    self.engine.muteSpeaker = _enableSpeaker;
    QNTrackInfo *audioTrack = [[QNTrackInfo alloc] initWithSourceType:QNRTCSourceTypeAudio master:YES];
    QNTrackInfo *cameraTrack =  [[QNTrackInfo alloc] initWithSourceType:(QNRTCSourceTypeCamera)
                                                                    tag:cameraTag
                                                                 master:YES
                                                             bitrateBps:self.bitrate
                                                        videoEncodeSize:self.videoEncodeSize];
    
//    [self.engine publishTracks:@[audioTrack,cameraTrack]];
    //[self.engine publishTracks:@[audioTrack]];
    [self.engine publishAudio];
}

/**
 * 远端用户发布音/视频的回调
 */
- (void)RTCEngine:(QNRTCEngine *)engine didPublishTracks:(NSArray<QNTrackInfo *> *)tracks ofRemoteUserId:(NSString *)userId {
    
    NSString *str = [NSString stringWithFormat:@"远端用户: %@ 发布成功的回调:\nTracks: %@",  userId, tracks];
    //[self addLogString:str];
    
    dispatch_main_async_safe(^{
        [self addMergeInfoWithTracks:tracks userId:userId];
        [self resetMergeFrame];
        [self resetUserList];
        
        //请求列表
        [self requestRoomUserListWithRoomName];
        [self requestRoomUserDetail];
        
    });
}

/**
 * 远端用户取消发布音/视频的回调
 */
- (void)RTCEngine:(QNRTCEngine *)engine didUnPublishTracks:(NSArray<QNTrackInfo *> *)tracks ofRemoteUserId:(NSString *)userId {
    
    NSString *str = [NSString stringWithFormat:@"远端用户: %@ 取消发布的回调:\nTracks: %@",  userId, tracks];
    //[self addLogString:str];
    
    dispatch_main_async_safe(^{
        [self removeMergeInfoWithTracks:tracks userId:userId];
        [self resetMergeFrame];
        [self resetUserList];
        [self requestRoomUserListWithRoomName];
        [self requestRoomUserDetail];
    })
}

- (void)RTCEngine:(QNRTCEngine *)engine didLeaveOfRemoteUserId:(NSString *)userId {
    
    NSString *str = [NSString stringWithFormat:@"远端用户: %@ 离开房间的回调", userId];
   // [self addLogString:str];
    
    dispatch_main_async_safe(^{
        [self removeMergeInfoWithUserId:userId];
        [self resetMergeFrame];
        [self resetUserList];
    })
}

- (void)RTCEngine:(QNRTCEngine *)engine didCreateMergeStreamWithJobId:(NSString *)jobId {
    NSString *str = [NSString stringWithFormat:@"创建合流 id 成功了, jobId: %@", jobId];
    //[self addLogString:str];
    dispatch_main_async_safe(^{
        self.title = @"合流已创建";
        [self.view hiddenLoading];
        [self.view showSuccessTip:str];
        
        [self resetMergeFrame];
        [self resetUserList];
        //[self playStream];
    });
}

/**
 * 远端用户加入房间的回调
 */
- (void)RTCEngine:(QNRTCEngine *)engine didJoinOfRemoteUserId:(NSString *)userId userData:(NSString *)userData {
    NSString *str = [NSString stringWithFormat:@"远端用户加入房间的回调:\nuserId: %@, userData: %@",  userId, userData];
    //[self addLogString:str];
}

/**
 * 被 userId 踢出的回调
 */
- (void)RTCEngine:(QNRTCEngine *)engine didKickoutByUserId:(NSString *)userId {
    NSString *str = [NSString stringWithFormat:@"被远端用户: %@ 踢出的回调",  userId];
    //[self addLogString:str];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.view showTip:str];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self dismissViewControllerAnimated:YES completion:nil];
        });
    });
}

//- (void)RTCEngine:(QNRTCEngine *)engine didSubscribeTracks:(NSArray<QNTrackInfo *> *)tracks ofRemoteUserId:(NSString *)userId {
//    [super RTCEngine:engine didSubscribeTracks:tracks ofRemoteUserId:userId];
//
//    dispatch_async(dispatch_get_main_queue(), ^{
//
//        for (QNTrackInfo *trackInfo in tracks) {
//            QRDUserView *userView = [self userViewWithUserId:userId];
//            if (!userView) {
//                userView = [self createUserViewWithTrackId:trackInfo.trackId userId:userId];
//                [self.userViewArray addObject:userView];
//                NSLog(@"createRenderViewWithTrackId: %@", trackInfo.trackId);
//            }
//            if (nil == userView.superview) {
//                [self addRenderViewToSuperView:userView];
//            }
//
//            QNTrackInfo *tempInfo = [userView trackInfoWithTrackId:trackInfo.trackId];
//            if (tempInfo) {
//                [userView.traks removeObject:tempInfo];
//            }
//            [userView.traks addObject:trackInfo];
//
//            if (trackInfo.kind == QNTrackKindVideo) {
//                if ([trackInfo.tag isEqualToString:screenTag]) {
//                    if (trackInfo.muted) {
//                        [userView hideScreenView];
//                    } else {
//                        [userView showScreenView];
//                    }
//                } else {
//                    if (trackInfo.muted) {
//                        [userView hideCameraView];
//                    } else {
//                        [userView showCameraView];
//                    }
//                }
//            } else if (trackInfo.kind == QNTrackKindAudio) {
//                [userView setMuteViewHidden:NO];
//                [userView setAudioMute:trackInfo.muted];
//            }
//        }
//    });
//}
//
///**
// * 远端用户视频首帧解码后的回调，如果需要渲染，则需要返回一个带 renderView 的 QNVideoRender 对象
// */
//- (QNVideoRender *)RTCEngine:(QNRTCEngine *)engine firstVideoDidDecodeOfTrackId:(NSString *)trackId remoteUserId:(NSString *)userId {
//    [super RTCEngine:engine firstVideoDidDecodeOfTrackId:trackId remoteUserId:userId];
//
//    QRDUserView *userView = [self userViewWithUserId:userId];
//    if (!userView) {
//        [self.view showFailTip:@"逻辑错误了 firstVideoDidDecodeOfRemoteUserId 中没有获取到 VideoView"];
//    }
//
//    userView.contentMode = UIViewContentModeScaleAspectFit;
//    QNVideoRender *render = [[QNVideoRender alloc] init];
//
//    QNTrackInfo *trackInfo = [userView trackInfoWithTrackId:trackId];
//    render.renderView =   [trackInfo.tag isEqualToString:screenTag] ? userView.screenView : userView.cameraView;
//    return render;
//}
//
///**
// * 远端用户视频取消渲染到 renderView 上的回调
// */
//- (void)RTCEngine:(QNRTCEngine *)engine didDetachRenderView:(UIView *)renderView ofTrackId:(NSString *)trackId remoteUserId:(NSString *)userId {
//    [super RTCEngine:engine didDetachRenderView:renderView ofTrackId:trackId remoteUserId:userId];
//
//    QRDUserView *userView = [self userViewWithUserId:userId];
//    if (userView) {
//        QNTrackInfo *trackInfo = [userView trackInfoWithTrackId:trackId];
//        if ([trackInfo.tag isEqualToString:screenTag]) {
//            [userView hideScreenView];
//        } else {
//            [userView hideCameraView];
//        }
//        //        [self removeRenderViewFromSuperView:userView];
//    }
//}


/**
 * 远端用户音频状态变更为 muted 的回调
 */
- (void)RTCEngine:(QNRTCEngine *)engine didAudioMuted:(BOOL)muted ofTrackId:(NSString *)trackId byRemoteUserId:(NSString *)userId {
    NSString *str = [NSString stringWithFormat:@"远端用户: %@ trackId: %@ 音频状态变更为: %d 的回调",  userId, trackId, muted];
    //[self addLogString:str];
}

/**
 * 远端用户视频状态变更为 muted 的回调
 */
- (void)RTCEngine:(QNRTCEngine *)engine didVideoMuted:(BOOL)muted ofTrackId:(NSString *)trackId byRemoteUserId:(NSString *)userId {
    NSString *str = [NSString stringWithFormat:@"远端用户: %@ trackId: %@ 视频状态变更为: %d 的回调",  userId, trackId, muted];
    //[self addLogString:str];
}



#pragma mark - PLPlayerDelegate

- (void)player:(nonnull PLPlayer *)player stoppedWithError:(nullable NSError *)error {
    NSString *str = [NSString stringWithFormat:@"Player Errro: %@", error];
    //[self addLogString:str];
    
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(replayStream) object:nil];
    [self performSelector:@selector(replayStream) withObject:nil afterDelay:1];
}

#pragma mark - Private

- (void)playStream {
    NSString * urlString = [self playUrl];
    
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    [pasteboard setString:urlString];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.view showSuccessTip:@"直播流地址已经复制到剪切板"];
    });
    
    [self.player playWithURL:[NSURL URLWithString:[self playUrl]] sameSource:YES];
}

- (void)replayStream {
    [self.player playWithURL:[NSURL URLWithString:[self playUrl]] sameSource:YES];
}

- (NSString *)playUrl {
    
    if ([self.appId isEqualToString:QN_RTC_DEMO_APPID]) {
        return [NSString stringWithFormat:@"rtmp://pili-rtmp.qnsdk.com/sdk-live/%@",self.roomName];
    }
    
    return [NSString stringWithFormat:@"rtmp://pili-rtmp.qnsdk.com/sdk-live/%@_%@",self.appId, self.roomName];
}


//
//#pragma mark - NIMNetCallManagerDelegate 云信信息交互
///**
// *  用户加入了多人会议
// *
// *  @param uid     用户 id
// *  @param meeting 用户加入的会议
// */
//- (void)onUserJoined:(NSString *)uid
//             meeting:(id)meeting
//{
//    //当加入房间 考虑一下 不让界面有任何动作，离开房间也是【在某人进入房间的时候 让其静音8秒】
//    //自己坐下来 要看一下放在哪里
////    if ([meeting.name isEqualToString:self.meeting.name])
//if (NO)
//    {
//        IsEnteringMember = YES;
//        enteringAccid = uid;
//        //这里先占一个坑 显示正在连接
//        NTESMeetingMember *joinedMember = [NTESMeetingMember new];
//        joinedMember.accid = uid;
////        joinedMember.mute = NO;//默认NO
//        joinedMember.state = NTESMeetingMemberStateConnected;
//        [self.invitedMembers addObject:joinedMember];
//        //刷新界面
//        [self MembersDetailInfoWChatIds:joinedMember.accid];//请求详细信息
//        [joinmemberArr addObject:joinedMember];
//
//        if(!IsNOFirst){
//            //自己坐下来
//            NTESMeetingMember *selfMember = [NTESMeetingMember new];
//            selfMember.accid = [NFUserEntity shareInstance].accId;
//            //        joinedMember.mute = NO;//默认NO
//            selfMember.state = NTESMeetingMemberStateConnected;
//            [self.invitedMembers addObject:selfMember];
//            [self MembersDetailInfoWChatIds:selfMember.accid];//请求详细信息
//            IsNOFirst = YES;
//        }
//
//        [self.collectionView reloadData];
//
//        return;
////        [self.player stop];
////        NTESMeetingMember *member = [self findMember:uid];
////        member.state = NTESMeetingMemberStateConnected;
//////        self.muteButton.enabled = YES;
////        NSIndexPath *indexPath = [self findIndexPath:uid];
////        if (indexPath)
////        {
////            NTESTeamMeetingCollectionViewCell *cell = (NTESTeamMeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
////            [cell refreshWithUserJoin:uid];
////        }
//    }
//}
///**
// *  用户离开了多人会议
// *
// *  @param uid     用户 id
// *  @param meeting 用户离开的会议
// */
//- (void)onUserLeft:(NSString *)uid
//           meeting:(id)meeting
//{
////    if ([meeting.name isEqualToString:self.meeting.name])
//    if (YES)
//    {
//        //离开 直接removeindexpath
//        NTESMeetingMember *member = [self findMember:uid];
//        if (!member) {
//            return;
//        }
//        [leftmemberArr addObject:member];//当这个人离开时，将他加入延迟黑名单【这个名单内的人五秒内不允许再界面显示，为了兼容网易接口的延迟】
//        [self.invitedMembers removeObject:member];
//        [self.collectionView reloadData];
//
////        return;
////        NSInteger meetingMembers = 0;
////        for (NTESMeetingMember *member in self.invitedMembers) {
////            if ([member.userId isEqualToString:uid]) {
////                member.state = NTESMeetingMemberStateDisconnected;
////            }
////            if (member.state == NTESMeetingMemberStateConnected) {
////                meetingMembers++;
////            }
////        }
//////        self.muteButton.enabled = meetingMembers > 1;
////        NSIndexPath *indexPath = [self findIndexPath:uid];
////        if (indexPath)
////        {
////            NTESTeamMeetingCollectionViewCell *cell = (NTESTeamMeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
////            [cell refreshWithUserLeft:uid];
////        }
//    }
//}
//
///**
// *  会议发生了错误
// *
// *  @param error   错误信息
// *  @param meeting 发生错误的会议
// */
//- (void)onMeetingError:(NSError *)error
//               meeting:(id)meeting
//{
//    //DDLogError(@"on meeting error! error %@",error);
////    [self.presentingViewController.view makeToast:@"连接断开，请检查网络设置"
////                                         duration:2
////                                         position:CSToastPositionCenter];
//    [SVProgressHUD showErrorWithStatus:@"连接断开，请检查网络设置"];
//    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
//        sleep(2);
//        dispatch_async(dispatch_get_main_queue(), ^{
//            [self dismiss];
//        });
//    });
//}
//
///**
// *  本地摄像头预览就绪
// *
// *  @param displayView 本地摄像头预览层
// */
//- (void)onLocalDisplayviewReady:(UIView *)displayView
//{
////    NSIndexPath *indexPath = [self findIndexPath:[NIMSDK sharedSDK].loginManager.currentAccount];
////    if (!indexPath) {
////        return;
////    }
////    if (indexPath)
////    {
////        NTESTeamMeetingCollectionViewCell *cell = (NTESTeamMeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
////        [cell refreshWidthCameraPreview:displayView];
////    }
//}
///**
// *  远程视频YUV数据就绪
// *
// *  @param yuvData  远程视频YUV数据, 紧凑型 (stride 等于 width)
// *  @param width    远程视频画面宽度
// *  @param height   远程视频画面长度
// *  @param user     远程视频画面属于的用户
// *
// *  @discussion 将YUV数据直接渲染在OpenGL上比UIImageView贴图占用更少的cpu
// */
//- (void)onRemoteYUVReady:(NSData *)yuvData
//                   width:(NSUInteger)width
//                  height:(NSUInteger)height
//                    from:(NSString *)user
//{
//    NSIndexPath *indexPath = [self findIndexPath:user];
//    if (indexPath)
//    {
////        NTESTeamMeetingCollectionViewCell *cell = (NTESTeamMeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
////        [cell refreshWidthYUV:yuvData width:width height:height];
//    }
//}
//
///**
// *  自己当前音量
// *
// *  @param volume 音量
// */
//-(void)onMyVolumeUpdate:(UInt16)volume
//{
////    NSIndexPath *indexPath = [self findIndexPath:[NIMSDK sharedSDK].loginManager.currentAccount];
////    if (indexPath)
////    {
////        MeetingCollectionViewCell *cell = (MeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
////        [cell refreshWidthVolume:volume];
////    }
//}
//
///**
// *  正在说话的用户信息汇报
// *
// *  @param report 用户信息，包含音量，如果为空，表示没有说话的人
// */
//- (void)onSpeakingUsersReport:(nullable NSArray<id> *)report
//{
//    NSMutableDictionary *dict = [[NSMutableDictionary alloc] init];
//    for ( id userInfo in report)
//    {
////        [dict setObject:userInfo forKey:userInfo.uid];
//        [dict setObject:userInfo forKey:@""];
//    }
//    for (NTESMeetingMember *member in self.invitedMembers)
//    {
//        NSIndexPath *indexPath = [self findIndexPath:member.accid];
//        if (indexPath)
//        {
//            MeetingCollectionViewCell *cell = (MeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
////            NIMNetCallUserInfo *userInfo = [dict objectForKey:member.accid];
////            NIMNetCallUserInfo *userInfo = [dict objectForKey:@""];
////            [cell refreshWidthVolume:userInfo.volume];
//        }
//    }
//}

/**
 *  收到对方网络通话控制信息，用于方便通话双方沟通信息
 *
 *  @param callID  相关网络通话的call id
 *  @param user    对方帐号
 *  @param control 控制类型
 */
//- (void)onControl:(UInt64)callID from:(NSString *)user type:(NIMNetCallControlType)control
//{
//    if (callID == self.meeting.callID)
//    {
//        //DDLogInfo(@"on receive control command %zd from %@",control,user);
//        if (control == NIMNetCallControlTypeCloseVideo)
//        {
//            [self onUserVideoDataTimeout:user];
//        }
//    }
//}

#pragma mark - NTESTimerHolderDelegate
- (void)onNTESTimerFired:(NTESTimerHolder *)holder
{
    _meetingSeconds++;
    
    if (_meetingSeconds == 45) {
        //开始等被叫进来,等 45 秒，然后刷界面结果
        [self checkForTimeoutCallee];//不走，检查是否为未接听什么的 邀请人才有，终端没邀请功能
    }
    
    NSInteger hour = _meetingSeconds / 3600;
    NSInteger minute = (_meetingSeconds % 3600) / 60;
    NSInteger second = (_meetingSeconds % 3600) % 60;
    self.durationLabel.text = [NSString stringWithFormat:@"%02zd:%02zd:%02zd",hour,minute,second];
}

#pragma mark - NTESVideoDataTimeoutProtocol
/**
 *  收到对方网络通话控制信息，用于方便通话双方沟通信息
 *
 *  @param callID  相关网络通话的call id
 *  @param user    对方帐号
 *  @param control 控制类型
 */
- (void)onUserVideoDataTimeout:(NSString *)user
{
    NSIndexPath *indexPath = [self findIndexPath:user];
    if (indexPath)
    {
        //请求用户数据 这里后面要合适一下 什么时候会调用 调用次数不多 则可以调用 【比如用户耍说话了、关麦了等等是可以的】
//        [self getUserinfo:user AndMeetingName:self.meeting.name];
        //NTESTeamMeetingCollectionViewCell *cell = (NTESTeamMeetingCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
        //[cell refreshWithDefaultAvatar:user];
    }
}


#pragma mark - NTESTeamMeetingMutesDelegate

//- (void)onTeamMembersMuteStateChange:(NSArray<NTESTeamMeetingMuteUser *> *)members
//{
//    for (NTESTeamMeetingMuteUser *user in members) {
//        [[NIMAVChatSDK sharedSDK].netCallManager setAudioMute:user.mute forUser:user.userId];
//        NTESMeetingMember *member = [self findMember:user.userId];
//        member.mute = user.mute;
//    }
//}


#pragma mark - Private

- (void)setup:(NSArray *)members teamId:(NSString *)teamId
{
    NSMutableArray *array = [[NSMutableArray alloc] init];
    for (NSString *uid in members) {
        NTESMeetingMember *member = [[NTESMeetingMember alloc] init];
        member.accid = uid;
//        if ([uid isEqualToString:[NIMSDK sharedSDK].loginManager.currentAccount]) {
        if (NO) {
            member.state = NTESMeetingMemberStateConnected;
        }
        [array addObject:member];
    }
    _invitedMembers = [NSMutableArray arrayWithArray:array];
//    _team = [[NIMSDK sharedSDK].teamManager teamById:teamId];
    //_enableSpeaker = NO;
    
}




//- (void)fillVideoCaptureSetting:(NIMNetCallVideoCaptureParam *)param
//{
//    param.preferredVideoQuality = [[NTESBundleSetting sharedConfig] preferredVideoQuality];
//    param.startWithBackCamera   = [[NTESBundleSetting sharedConfig] startWithBackCamera];
//}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    UIImageView *imageV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height)];
    imageV.image = [UIImage imageNamed:@"语音背景tableviewcell"];
    imageV.alpha = backlightAlpha;
    //[cell addSubview:imageV];
    
}

#pragma mark - tableView
//返回分区数
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
//返回分区行数
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    //return usersDetailArr.count;
    return 5;
}

//每一行高度
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    return 60;
    
}


//返回每一行的内容
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString* cellIdentifier = @"MeetingTableViewCell";
    MeetingTableViewCell  * cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[[NSBundle mainBundle]loadNibNamed:@"MeetingTableViewCell" owner:nil options:nil]firstObject];
    }
    if (indexPath.row == 0) {
        cell.xunZhangImageV.image = [UIImage imageNamed:@"第一名"];
    }else if (indexPath.row == 1){
        cell.xunZhangImageV.image = [UIImage imageNamed:@"第二名"];
    }else if (indexPath.row == 2){
        cell.xunZhangImageV.image = [UIImage imageNamed:@"第三名"];
    }else if (indexPath.row == 3){
        cell.xunZhangImageV.image = [UIImage imageNamed:@"第四名"];
    }else if (indexPath.row == 4){
        cell.xunZhangImageV.image = [UIImage imageNamed:@"第五名"];
    }
    //usersDetailArr
    DetailEntity *entity = usersDetailArr.count>indexPath.row?usersDetailArr[indexPath.row]:nil;
    if(!entity){
        [cell clearView];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }
    
    [cell showView];
    [cell.headImageV ShowImageWithUrlStr:entity.headImageString completion:^(BOOL success, UIImage *image) {
    }];
    cell.nickNameLabel.text = entity.nickName;
    NSString *levelImageString = [NSString stringWithFormat:@"http://s3.fx.kgimg.com/fxstatic/images/richLevel/pc/%@.gif", entity.levelString];
    [cell.markImageV ShowImageWithUrlStr:levelImageString completion:^(BOOL success, UIImage *image) {
    }];
    cell.nickNameLabel.text = entity.nickName;
    cell.earnlabel.text = [NSString stringWithFormat:@"%@星币",entity.starCount];
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}




#pragma mark - UICollectionViewDelegateFlowLayout
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    CGFloat width  = collectionView.width / self.rowsInSection;
    //width -= 1;
    CGFloat height = width/6*5;
//    if(SCREEN_WIDTH <= 375){
//        height += CellHeightGap;
//    }
    return CGSizeMake(width, height);
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section
{
    return UIEdgeInsetsZero;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section
{
    return 0;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section
{
    return 0;
}



#pragma mark - UICollectionViewDataSource

- (void)collectionView:(UICollectionView *)collectionView willDisplayCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath{
    
    
//    UIImageView *imageV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, cell.frame.size.width, cell.frame.size.height)];
//    imageV.image = [UIImage imageNamed:@"语音背景collectioncell"];
//    if (indexPath.section == 0 && (indexPath.row == 0 || indexPath.row == 2)) {
//        imageV.alpha = 1;
//    }else if (indexPath.section == 1 && indexPath.row == 1){
//        imageV.alpha = 1;
//    }else{
//        imageV.alpha = 0.4;
//    }
//    [cell addSubview:imageV];
    
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return 2;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.rowsInSection;
}



- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    MeetingCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"cell" forIndexPath:indexPath];
    cell.indexPath = indexPath;
    [cell setMore];
    //cell.team = self.team;
    if (cell == nil) {
        cell = [[[NSBundle mainBundle]loadNibNamed:@"MeetingCollectionViewCell" owner:nil options:nil] firstObject];
    }
    
    NTESMeetingMember *member = [self findMemberWithIndexPath:indexPath];
//    if (indexPath.section > 0 && member) {
//        NSLog(@"");
//    }
    //NTESMeetingMember *memberr = [self findMemberWithIndexPath:indexPath];
    if (member.userId)
    {
        
        [cell refreshWithUserInfo:member];//刷新
        
    }else{
        
        [cell clearCell];
    }
    return cell;
}


- (BOOL)shouldAutorotate
{
    return NO;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    return UIInterfaceOrientationMaskPortrait;
}



#pragma mark - 收到服务器消息 socket连接
-(void)didReceiveMessage:(id)chatModel type:(SecretLetterModel)messageType{
    if (messageType == SecretLetterType_Login) {
        NSLog(@"");
//        searchResultEntity = chatModel;
        
        
    }
    
}






- (void)checkServiceEnable:(void(^)(BOOL))result{
    AVAuthorizationStatus audioStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];
    AVAuthorizationStatus videoStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    
//    if (videoStatus == AVAuthorizationStatusRestricted
//        || videoStatus == AVAuthorizationStatusDenied) {
//        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil
//                                                        message:@"相机权限受限,无法视频聊天"
//                                                       delegate:nil
//                                              cancelButtonTitle:@"确定"
//                                              otherButtonTitles:nil];
//        [alert showAlertWithCompletionHandler:^(NSInteger idx) {
//            if (result) {
//                result(NO);
//            }
//        }];
//        return;
//    }
    
    if (audioStatus == AVAuthorizationStatusRestricted
        || audioStatus == AVAuthorizationStatusDenied ) {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil
                                                        message:@"麦克风权限受限,无法聊天"
                                                       delegate:nil
                                              cancelButtonTitle:@"确定"
                                              otherButtonTitles:nil];
        [alert showAlertWithCompletionHandler:^(NSInteger idx) {
            if (result) {
                result(NO);
            }
        }];
        return;
    }
    
    if ([[AVAudioSession sharedInstance] respondsToSelector:@selector(requestRecordPermission:)]) {
        [[AVAudioSession sharedInstance] performSelector:@selector(requestRecordPermission:) withObject:^(BOOL granted) {
            dispatch_async_main_safe(^{
                if (granted) {
                    NSString *mediaType = AVMediaTypeVideo;
                    AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:mediaType];
                    if(authStatus == AVAuthorizationStatusRestricted || authStatus == AVAuthorizationStatusDenied){
                        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil
                                                                        message:@"相机权限受限,无法视频聊天"
                                                                       delegate:nil
                                                              cancelButtonTitle:@"确定"
                                                              otherButtonTitles:nil];
                        [alert showAlertWithCompletionHandler:^(NSInteger idx) {
                            if (result) {
                                result(NO);
                            }
                        }];
                    }else{
                        if (result) {
                            result(YES);
                        }
                    }
                }
                else {
                    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:nil
                                                                    message:@"麦克风权限受限,无法聊天"
                                                                   delegate:nil
                                                          cancelButtonTitle:@"确定"
                                                          otherButtonTitles:nil];
                    [alert showAlertWithCompletionHandler:^(NSInteger idx) {
                        if (result) {
                            result(NO);
                        }
                    }];
                }
                
            });
        }];
    } else {
        dispatch_async_main_safe(^{
            if (result) {
                result(NO);
            }
        });
    }
}




-(void)deleteFirstObjg{
    __weak typeof(self)weakSelf=self;
    //每隔leftedSecond秒删除数组中第一个元素
    [[GCDTimerManager sharedInstance] scheduledDispatchTimerWithName:@"deleteFirstObj"
                                                        timeInterval:leftedSecond
                                                               queue:nil
                                                             repeats:YES
                                                        actionOption:AbandonPreviousAction
                                                              action:^{
                                                                  if (leftmemberArr.count > 0 && !IsRefreshingMembers && !IsEnteringMember) {
                                                                      NSLog(@"允许某人再次显示 mamber = %@",leftmemberArr[0]);
                                                                      [leftmemberArr removeObjectAtIndex:0];
                                                                      //leftedSecond = delayDelete;//当进来后 允许删除
                                                                  }
                                                                  //                                                                  else if(IsRefreshingMembers || IsEnteringMember){
                                                                  //                                                                      //如果是正在刷新中 则将删除定时加快
                                                                  //                                                                      leftedSecond = 2;
                                                                  //                                                                      [[GCDTimerManager sharedInstance] cancelTimerWithName:@"deleteFirstObj"];
                                                                  //                                                                      [weakSelf deleteFirstObjg];
                                                                  //                                                                  }
                                                                  
                                                              }];
}

-(void)JoindeleteFirstObjg{
    __weak typeof(self)weakSelf=self;
    //每隔leftedSecond秒删除数组中第一个元素
    [[GCDTimerManager sharedInstance] scheduledDispatchTimerWithName:@"JoindeleteFirstObj"
                                                        timeInterval:leftedSecond
                                                               queue:nil
                                                             repeats:YES
                                                        actionOption:AbandonPreviousAction
                                                              action:^{
                                                                  if (joinmemberArr.count > 0 && !IsRefreshingMembers && !IsEnteringMember) {
                                                                      NSLog(@"允许某人删除显示 mamber = %@",joinmemberArr[0]);
                                                                      [joinmemberArr removeObjectAtIndex:0];
                                                                      //leftedSecond = delayDelete;
                                                                  }
                                                                  //                                                                  else if(IsRefreshingMembers || IsEnteringMember){
                                                                  //                                                                      //如果是正在刷新中 则将删除定时加快
                                                                  //                                                                      leftedSecond = 2;
                                                                  //                                                                      [[GCDTimerManager sharedInstance] cancelTimerWithName:@"JoindeleteFirstObj"];
                                                                  //                                                                      [weakSelf JoindeleteFirstObjg];
                                                                  //                                                                  }
                                                                  
                                                              }];
}

- (NSString *)roomName {
    return [[NSUserDefaults standardUserDefaults] stringForKey:QN_ROOM_NAME_KEY];
}

- (BOOL)isAdminUser:(NSString *)userId {
    return [userId.lowercaseString isEqualToString:@"admin"];
}

- (BOOL)isAdmin {
    return [self.userId.lowercaseString isEqualToString:@"admin"];
}

- (NSString *)userId {
    return [[NSUserDefaults standardUserDefaults] stringForKey:QN_USER_ID_KEY];
}

- (NSString *)appId {
    NSString *appId = [[NSUserDefaults standardUserDefaults] stringForKey:QN_APP_ID_KEY];
    if (0 == appId.length) {
        appId = QN_RTC_DEMO_APPID;
        [[NSUserDefaults standardUserDefaults] setObject:appId forKey:QN_APP_ID_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    return appId;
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
