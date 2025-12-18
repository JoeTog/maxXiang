


//
//  NotifyJumpViewController.m
//  nationalFitness
//
//  Created by joe on 2018/7/5.
//  Copyright © 2018年 chenglong. All rights reserved.
//

#import "NotifyJumpViewController.h"
#import <WebKit/WebKit.h>

@interface NotifyJumpViewController ()<UITextViewDelegate,WKNavigationDelegate,WKUIDelegate>

@property(nonatomic,strong)WKWebView *webView;
@property(nonatomic,strong)UIProgressView *progressView;
@end

@implementation NotifyJumpViewController{
    
    
    
}


- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    
    self.tabBarController.tabBar.hidden = YES;
    self.navigationController.navigationBarHidden = NO;
    self.navigationController.navigationBar.translucent = translucentBOOL;
    
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.title = @"推送";
    
    [self initUI];
    
    [NFUserEntity shareInstance].jumpType = JumpTypeGeneral;
    
}

-(void)initUI{
    //dushiluolin
    NSString *path = [[NSBundle mainBundle] pathForResource:@"dushiluolin" ofType:@"docx"];
    NSURL *url = [NSURL fileURLWithPath:path];
    if (YES) {
        url = self.webUrl.length > 0?[NSURL URLWithString:self.webUrl]:[NSURL URLWithString:@"https://www.baidu.com"];
        [SVProgressHUD showWithStatus:@"正在加载中"];
    }
    _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 64, SCREEN_WIDTH, SCREEN_HEIGHT)];
    if (YES) {
        _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)];
    }
    //[_webView loadRequest:[NSURLRequest requestWithURL:url]];
    [_webView sizeToFit];
    //    _webView.sizeToFit = YES;
    _webView.UIDelegate = self;
    [self.view addSubview:_webView];
    
    //进度条
    _progressView = [[UIProgressView alloc] initWithFrame:CGRectMake(0, 1, JOESIZE.width, 2)];
    //    _progressView.backgroundColor = [UIColor colorThemeColor];
    //    _progressView.tintColor = [UIColor colorThemeColor];
    //    _progressView.progressTintColor = [UIColor colorThemeColor];
    _progressView.progressTintColor = [UIColor purpleColor];
    [self.view addSubview:_progressView];
    //为wkwebview添加观察者，观察estimatedProgress。
    [_webView addObserver:self forKeyPath:@"estimatedProgress" options:NSKeyValueObservingOptionNew|NSKeyValueObservingOptionOld context:nil];
    [_webView loadRequest:[NSURLRequest requestWithURL:url]];
    
}

//观察者方法
-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSString *,id> *)change context:(void *)context{
    if ([keyPath isEqualToString:@"estimatedProgress"]&&object == _webView) {
        [self.progressView setAlpha:1.0f];
        [self.progressView setProgress:_webView.estimatedProgress animated:YES];
        if(_webView.estimatedProgress >= 0.9){
            [SVProgressHUD dismiss];
        }
        if (_webView.estimatedProgress == 1.0f) {
            //加载完毕
            [UIView animateWithDuration:0.3 delay:0.3 options:UIViewAnimationOptionCurveEaseInOut animations:^{
                [self.progressView setAlpha:0.0f];
            } completion:^(BOOL finished) {
                [self.progressView setProgress:0.0f animated:NO];
            }];
        }
    }else{
        [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
    }
}

-(void)dealloc{
    [_webView removeObserver:self forKeyPath:@"estimatedProgress"];
    [_webView setNavigationDelegate:nil];
    [_webView setUIDelegate:nil];
    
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
