//
//  YourPacketHandler.h
//  SummaryHoperun
//
//  Created by 程long on 14-7-30.
//  Copyright (c) 2014年 chenglong. All rights reserved.
//

#import "PacketHandler.h"
#import "NSData+Encrypt.h"
#import "SystemInfo.h"

//外网
#define   kServiceIP   "http://ydly.lystyj.gov.cn/qmjs_FEP/"

//周
//#define   kServiceIP   "http://192.168.10.20:8088/qmjs_FEP/"

//李呆逼
//#define   kServiceIP   "http://192.168.0.122:8088/qmjs_FEP/"

//内网
//#define   kServiceIP   "http://192.168.0.104:8080/qmjs_FEP/"

//标示出会被修改的url
#define kServiceReplaceLocation    @"kServiceReplaceLocation"
//标示出会被修改的url
#define tulongkServiceReplaceLocation    @"tulonggServiceReplaceLocation"

#define kDefinePassword   @"111111"

#define kHealthReportUrl @"http://weixin.acmeway.com/healthWeb/report/web/getReportList?phoneNum=%@&userCode=160831&pwd=1"

#pragma mark - xmpp host

//头像的路径
#define EMClient_User_Head_Address    @"" kServiceIP"loadpic.jsp?path=/qmjs_files/person/"

//昵称
#define EMClient_User_NickNAME(username) [NSString stringWithFormat:@"user_name_%@",username]

/*********此处存放所有功能的网络请求地址********/
//版本升级服务地址
FOUNDATION_EXPORT                   NSString                *const updateVersionURL;

//自测
FOUNDATION_EXPORT                   NSString                *const selfTestUrl;

//验证码校验
FOUNDATION_EXPORT                   NSString                *const checkVerificationURL;

//忘记密码
FOUNDATION_EXPORT                   NSString                *const findPassWordURL;

//注册信息填写
FOUNDATION_EXPORT                   NSString                *const registerInfoURL;

//用户登录
FOUNDATION_EXPORT                   NSString                *const loginRequestURL;

//第三方登陆
FOUNDATION_EXPORT                   NSString                *const loginThirdURL;

//发布相册之前上传单张照片
FOUNDATION_EXPORT                       NSString                       *const uploadAlbumURL;

//注册
FOUNDATION_EXPORT                       NSString                       *const changePassWordURL;

//相册图片
FOUNDATION_EXPORT                   NSString                        *const albumPhotoListURL;

//发布相册
FOUNDATION_EXPORT                     NSString                        *const createAlbumURL;

#pragma mark - 联系人
//联系人列表
FOUNDATION_EXPORT                     NSString                        *const contantListManagerUrl;


//请求验证token.
FOUNDATION_EXPORT                     NSString                        *const requestVertifytokenURL;

#pragma mark - 退出请求
FOUNDATION_EXPORT                     NSString                        *const requestQuitManagerURL;

#pragma mark - 主页数据请求第一个
FOUNDATION_EXPORT                     NSString                        *const homeRequestFirstUrl;

#pragma mark - 去水印
FOUNDATION_EXPORT                     NSString                        *const requestWatermarksURL;

#pragma mark -DCL请求
FOUNDATION_EXPORT                     NSString                        *const getDCLListManagerUrl;

//标示已查看
FOUNDATION_EXPORT                     NSString                        *const markedViewManagerUrl;

#pragma mark - 修改推送
FOUNDATION_EXPORT                     NSString                        *const changePushStateURL;

#pragma mark - 查看推送详情
FOUNDATION_EXPORT                     NSString                        *const lookPushStateDetailURL;

#pragma mark - 删除消息
FOUNDATION_EXPORT                     NSString                        *const delegateListWithIdUrl;

#pragma mark - 已读
FOUNDATION_EXPORT                     NSString                        *const readedListUrl;

//获取验证码
FOUNDATION_EXPORT                     NSString                        *const gotVerificationURL;

#pragma mark - 注册请求
FOUNDATION_EXPORT                     NSString                        *const registerNewAccountURL;

#pragma mark - 注册请求
FOUNDATION_EXPORT                     NSString                        *const tolongregisterNewAccountURL;



//获取 忘记密码验证码
FOUNDATION_EXPORT                     NSString                        *const gotForgotVerificationManager;

//获取 tulong 验证码
FOUNDATION_EXPORT                     NSString                        *const tolonggotForgotVerificationManagerURL;

#pragma mark - 请求修改密码
FOUNDATION_EXPORT                     NSString                        *const forgetPasswordManagerURL;

#pragma mark - tulong 请求修改密码
FOUNDATION_EXPORT                     NSString                        *const tolongforgetPasswordManageURL;


#pragma mark - 检测
FOUNDATION_EXPORT                     NSString                        *const CheckManagerManagerUrl;


FOUNDATION_EXPORT                     NSString                        *const openRequestManagerURL;


#pragma mark - 多人语音
//根据uid请求用户信息
FOUNDATION_EXPORT                     NSString                        *const getUserinfoManagerURL;

#pragma mark - 获取房间信息
FOUNDATION_EXPORT                     NSString                        *const getRoomInfoManagerURL;

#pragma mark - 登陆网易语音
FOUNDATION_EXPORT                     NSString                        *const loginWangYiYuYinURL;

#pragma mark - 获取房间详细信息
FOUNDATION_EXPORT                     NSString                        *const getRoomDetailInfoManagerURL;

#pragma mark - 获取房间所有人
FOUNDATION_EXPORT                     NSString                        *const getAllMembersManagerURL;

#pragma mark - 请求房间成员详细信息
FOUNDATION_EXPORT                     NSString                        *const MembersDetailInfoWChatIdsManagerURL;

#pragma mark - 获取成员头像昵称
FOUNDATION_EXPORT                     NSString                        *const getMemberheadAndNameWithRoomIdURL;

#pragma mark -  请求房间用户列表
FOUNDATION_EXPORT                     NSString                        *const requestRoomUserListManagerURL;


#pragma mark - 注销
FOUNDATION_EXPORT                     NSString                        *const zhuxiaoManagerURL;






/*********此处存放所有功能的网络请求地址********/

static NSString *TWITTERFON_FORM_BOUNDARY = @"WebKitFormBoundary152rps24Q3uQvOnF";

static NSString * const FORM_FLE_INPUT = @"image";

static NSString * const AES_KEY = @"www.wowsport.cn";

@interface NFPacketHandler : PacketHandler

//普通
+ (NSData *)appendingPostDataWithBodyDictionary:(NSDictionary *)body;


//图片
+ (NSData *)postFormRequestParams: (NSDictionary *)postParems // IN
                        imageData: (NSData *)data  // IN
                        imageName: (NSString *)picFileName; // IN

//语音
+ (NSData *)postFormRequestParams: (NSDictionary *)postParems // IN
                        audioData: (NSData *)data  // IN
                        audioName: (NSString *)audioFileName; // IN



//NSData转换16进制字符
+ (NSString *)stringWithHexBytes :(NSData *)data;

//16进制字符转换为NSData
+ (NSData *) hexStringToNSData :(NSString *)keyStr;


@end
