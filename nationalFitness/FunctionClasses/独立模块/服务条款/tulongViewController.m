//
//  tulongViewController.m
//  nationalFitness
//
//  Created by 童杰 on 2022/10/19.
//  Copyright © 2022 chenglong. All rights reserved.
//

#import "tulongViewController.h"

@interface tulongViewController ()<WKNavigationDelegate,WKUIDelegate,WKScriptMessageHandler>

@end

@implementation tulongViewController{
    
    
    BOOL uploadRet;
    
    
}

- (void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:NO];
    
    //[self.timer invalidate];
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidDisappear:NO];
    
    
}




- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    
    self.title = @"绑定账号";
    
    
    [self initUI];
    
//    NSArray * types = @[WKWebsiteDataTypeCookies];
//    NSSet*websiteDataTypes= [NSSet setWithArray:types];
//    NSDate *dateFrom = [NSDate dateWithTimeIntervalSince1970:0];
//    [[WKWebsiteDataStore defaultDataStore] removeDataOfTypes:websiteDataTypes modifiedSince:dateFrom completionHandler:^{
//
//    }];

    //清除cookies

    NSHTTPCookie*cookie;
    NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
    for(cookie in [storage cookies]){
        if ([cookie.value containsString:@"KugooID="] && [cookie.value containsString:@"KugooPwd"]) {
            [storage deleteCookie:cookie];
        }
    }
    
//    [self uploadCookie:@"KuGoo=KugooID=1962446158&KugooPwd=54DA6B904169948552F21B66BC308C59&NickName=%u8c22%u71d5%u7ea2%u60e0%u6c0f%u5e7f%u767e%u5317%u4eac%u8def&Pic=http://imge.kugou.com/kugouicon/165/20220324/20220324102315101800.jpg&RegState=1&RegFrom=&t=2b13134e42a197c220d3dcb57a600ed74937cac27dfc85fc0212fb02c19cc7ee&t_ts=1665499399&t_key=&a_id=1010&ct=1665499399&UserName=%u006b%u0067%u006f%u0070%u0065%u006e%u0031%u0039%u0036%u0032%u0034%u0034%u0036%u0031%u0035%u0038"];
}




#pragma mark - initUI
-(void)initUI{
    
    self.webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT - kTopHeight - HitoSafeAreaHeight-310 - 25)];
    NSURL *locationURL = [NSURL URLWithString:@"https://fanxing.kugou.com/webpage/recharge"];
    
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:locationURL cachePolicy:NSURLRequestReloadIgnoringLocalAndRemoteCacheData timeoutInterval:15.0];
    
    
//    NSURLRequest *request =[NSURLRequest requestWithURL:locationURL];
    
    self.webView.navigationDelegate = self;
    [self.webView sizeToFit];
    
    self.webView.UIDelegate = self;
    
    [self.webView loadRequest:request];
    self.webView.transform = CGAffineTransformMakeScale(2, 2);
    
    [self.view addSubview:self.webView];
    
//    self.firstLabel = [NFMyManage createFMLinkLabelWithText:@"1.用另一部手机的繁星app或者酷狗app扫一扫该二维码" ColorfulText:@"" NormalTextColor:[UIColor blackColor] SpecialColor:[UIColor redColor] Font:15 width:SCREEN_WIDTH height:40];
//    self.secondlabel = [NFMyManage createFMLinkLabelWithText:@"如果仅有一部手机，截图保存至相册，使用[酷狗音乐]app，识别手机相册二维码登录" ColorfulText:@"[酷狗音乐]" NormalTextColor:[UIColor blackColor] SpecialColor:[UIColor redColor] Font:15 width:SCREEN_WIDTH height:40];
//    self.thirdlabel = [NFMyManage createFMLinkLabelWithText:@"绑定账号遇到问题? 请联系客服wx: 97198003" ColorfulText:@"" NormalTextColor:[UIColor lightGrayColor] SpecialColor:[UIColor redColor] Font:13 width:SCREEN_WIDTH height:40];
    
    
    self.fffirstlabel.text = @"使用方法";
    self.firstLabel.text = @"1.用另一部手机的繁星app或者酷狗app扫一扫该二维码";
    self.secondlabel.text = @"2.如果仅有一部手机，截图保存至相册，使用[酷狗音乐]app，识别手机相册二维码登录";
    [self.secondlabel addClickText:@"[酷狗音乐]" attributeds:@{NSForegroundColorAttributeName : [UIColor redColor]} transmitBody:@"呵呵哒 被点击了" clickItemBlock:^(id transmitBody) {
        
    }];
    self.thirdlabel.text = @"绑定账号遇到问题? 请联系客服wx: 97198003";
    self.thirdlabel.textColor = [UIColor lightGrayColor];
    self.fffirstlabel.font = [UIFont systemFontOfSize:18];
    self.firstLabel.font = [UIFont systemFontOfSize:15];
    self.secondlabel.font = [UIFont systemFontOfSize:15];
    self.thirdlabel.font = [UIFont systemFontOfSize:13];
    self.firstLabel.numberOfLines = 0;
    self.secondlabel.numberOfLines = 0;
    self.thirdlabel.numberOfLines = 0;
    
//    [self.thirdlabel addClickText:@"" attributeds:@{NSForegroundColorAttributeName : [UIColor redColor]} transmitBody:@"呵呵哒 被点击了" clickItemBlock:^(id transmitBody) {
//
//    }];
    
    
    if (self.isShowBack) {
        UIButton *webBackBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 20, 34)];
        [webBackBtn setImage:[UIImage imageNamed:@"everyday1_return"] forState:UIControlStateNormal];
        [webBackBtn addTarget:self action:@selector(backClicked) forControlEvents:UIControlEventTouchUpInside];
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithCustomView:webBackBtn];
        self.navigationItem.leftBarButtonItem = backButtonItem;
    }
    
    
    
}

#pragma mark - 上传cookie uploadCookieManager

-(void)uploadCookie:(NSString *)cookie{
    [SVProgressHUD show];
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
//    NSString *cookie = @"";
    if (![cookie containsString:@"KuGoo"]) {
        cookie = [NSString stringWithFormat:@"KuGoo=%@",[cookie description]];
    }
    [sendDic setObject:cookie forKey:@"cook"];
    [sendDic setObject:[NFUserEntity shareInstance].mobile forKey:@"phone"];
    [LoginManager execute:@selector(uploadCookieManager) target:self callback:@selector(requestWatermarksManagerCallBack:) args:sendDic,nil];
    
    
    if (@available(iOS 12.0, *)) {//iOS11也有这种获取方式，但是我使用的时候iOS11系统可以在response里面直接获取到，只有iOS12获取不到
        WKHTTPCookieStore *cookieStore = self.webView.configuration.websiteDataStore.httpCookieStore;
        [cookieStore getAllCookies:^(NSArray* cookies) {
            NSLog(@"");
    //        [self setCookie:cookies];
            for (NSHTTPCookie *cookie in cookies) {
                if ([cookie.value containsString:@"KugooID="]) {
                        NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
                        [storage deleteCookie:cookie];
                    
                    
                }
                
            }
            
        }];
    }else{
        
    }
    
    
        __weak typeof(self)weakSelf=self;
        self.timer = [HCDTimer repeatingTimerWithTimeInterval:1 block:^{
            __strong typeof(weakSelf)strongSelf=weakSelf;
                [self clearCookieSec];
        }];
    
    
}



- (void)requestWatermarksManagerCallBack :(id)data
{
    [SVProgressHUD dismiss];
    if (data)
    {
        if ([[[data objectForKey:@"status"] description] isEqualToString:@"200"]) {
//            [SVProgressHUD showSuccessWithStatus:[[data objectForKey:@"data"] description]];
            
            MKPAlertView *alertView = [[MKPAlertView alloc]initWithTitle:@"" message:@"绑定成功" sureBtn:@"确认" cancleBtn:nil];
            alertView.resultIndex = ^(NSInteger index)
            {
//                [SVProgressHUD show];
                
                [self.navigationController popViewControllerAnimated:YES];
                
            };
            [alertView showMKPAlertView];
            
            //[self clearCookie];
            
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
}


-(void)backClicked{
    if (self.isShowBack) {
        [self.navigationController popViewControllerAnimated:YES];
    }
}





//观察者方法
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSString *,id> *)change context:(void *)context{
    NSLog(@"");
    if (object == self.webView && [keyPath isEqualToString:@"title"]) {
            //todo
        NSLog(@"");
        }
}

#pragma mark --WKScriptMessageHandler
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message{
    NSLog(@"-----------%@",message.body);
    
     if ([message.name isEqualToString:@"iOS"]) {
            NSDictionary *dict = message.body;
            //todo
         
     }
    
    
}






- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    NSString *urlString = [[navigationAction.request URL] absoluteString];
    
    NSLog(@"decidePolicyForNavigationAction = %@",urlString);
    urlString = [urlString stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    
    if (uploadRet) {
        decisionHandler(WKNavigationActionPolicyAllow);
        return;
    }
    
    if (@available(iOS 12.0, *)) {//iOS11也有这种获取方式，但是我使用的时候iOS11系统可以在response里面直接获取到，只有iOS12获取不到
            WKHTTPCookieStore *cookieStore = self.webView.configuration.websiteDataStore.httpCookieStore;
            [cookieStore getAllCookies:^(NSArray* cookies) {
                NSLog(@"");
//                [self setCookie:cookies];
                for (NSHTTPCookie *cookie in cookies) {
                    if ([cookie.value containsString:@"KugooID="] && [cookie.value containsString:@"KugooPwd"] && !uploadRet) {
                        uploadRet = YES;
                        [self uploadCookie:cookie.value];
                        
                    }
                    
                }
                
            }];
    }else{
        
    }
    
    decisionHandler(WKNavigationActionPolicyAllow);
    
    
    
}


-(void)setCookie:(NSArray *)cookies {
    if (cookies.count > 0) {
        for (NSHTTPCookie *cookie in cookies) {
            [[NSHTTPCookieStorage sharedHTTPCookieStorage] setCookie:cookie];
        }
    }
}

#pragma mark - UIWebViewDelegate
- (void)webViewDidFinishLoad:(UIWebView *)webView {
    //创建设置cookie单例
//    WKCookieSyncManager *cookiesManager = [WKCookieSyncManager sharedWKCookieSyncManager];
//    //搬移cookies
//    [cookiesManager setCookie];
    
    
    
    
//    [HUDImageView_ removeFromSuperview];
    
}



-(void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
    
    //更改webview背景颜色
    //[webView evaluateJavaScript:@"document.body.style.backgroundColor=\"#2ebcd0\"" completionHandler:nil];
    NSLog(@"");
    
//    NSString *injectionJSString = @"var script = document.createElement('meta');"
//        "script.name = 'viewport';"
//        "script.content=\"width=device-width, user-scalable=no;"
//        "document.getElementsByTagName('head')[0].appendChild(script);";
//    [webView evaluateJavaScript:injectionJSString completionHandler:nil];
    
    
    
}



-(void)clearCookieSec{
    
    NSHTTPCookie*cookie;
    NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
    for(cookie in [storage cookies]){
        if ([cookie.value containsString:@"KugooID="] && [cookie.value containsString:@"KugooPwd"]) {
            
                NSLog(@"clearCookieSec");
            [storage deleteCookie:cookie];
            
        }
        
    }
    
}


-(void)clearCookie {
    // allWebsiteDataTypes清除所有缓存

    NSArray * types = @[WKWebsiteDataTypeCookies];

    NSSet*websiteDataTypes= [NSSet setWithArray:types];

    NSDate *dateFrom = [NSDate dateWithTimeIntervalSince1970:0];

    [[WKWebsiteDataStore defaultDataStore] removeDataOfTypes:websiteDataTypes modifiedSince:dateFrom completionHandler:^{



    }];

    //清除cookies

    NSHTTPCookie*cookie;

    NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];

    for(cookie in [storage cookies]){
        
        [storage deleteCookie:cookie];

    }
}
































@end
