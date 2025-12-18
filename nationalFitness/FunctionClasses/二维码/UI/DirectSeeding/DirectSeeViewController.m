//
//  DirectSeeViewController.m
//  nationalFitness
//
//  Created by 程龙 on 15/4/27.
//  Copyright (c) 2015年 chenglong. All rights reserved.
//

#import "DirectSeeViewController.h"

@interface DirectSeeViewController ()<UIWebViewDelegate>
{
    __weak IBOutlet UIWebView *webView_;
    UIButton *backBtn;
}

@end

@implementation DirectSeeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"详情";
    [self initUi];
    // Do any additional setup after loading the view from its nib.
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    NSLog(@"\n\n\n\n\ndidReceiveMemoryWarning\n\n\n\n\n");
    // Dispose of any resources that can be recreated.
}

- (void)initUi
{
    webView_.delegate = self;
    
    backBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 24, 24)];
    [backBtn setImage:[UIImage imageNamed:@"NavBack"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backClicked:) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithCustomView:backBtn];
    
    UIButton *closeBtn = [[UIButton alloc]initWithFrame:CGRectMake(0, 0, 40, 24)];
    closeBtn.titleLabel.font = [UIFont systemFontOfSize:15.0f];
    [closeBtn setTitle:@"关闭" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [closeBtn addTarget:self action:@selector(closeClicked:) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *closeBtnItem = [[UIBarButtonItem alloc]initWithCustomView:closeBtn];
    
    self.navigationItem.leftBarButtonItem = backButtonItem;
    self.navigationItem.rightBarButtonItem = closeBtnItem;
}

- (void)closeClicked:(id)sender
{
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)backClicked:(id)sender
{
    if (webView_.canGoBack)
    {
        [webView_ goBack];
    }
    else
    {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

// 切换横竖屏 调用该方法  自动切换
- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration
{
    BOOL landscape = (BOOL)UIInterfaceOrientationIsLandscape(toInterfaceOrientation); //判断是不是横屏
    if (landscape)
    {
        backBtn.hidden = YES;
    }
    else
    {
        backBtn.hidden = NO;;
    }
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    NSString *str1 = [_HtmlStr stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    NSURL *url = [NSURL URLWithString:str1];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    if ([_HtmlStr containsString:@".jpg"] || [_HtmlStr containsString:@".png"])
    {
        webView_.scalesPageToFit = YES;
    }
    [webView_ loadRequest:request];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    
    [webView_ stopLoading];
}

- (void) webViewDidStartLoad:(UIWebView *)webView
{
    NSLog(@"webViewDidStartLoad");
//    [SVProgressHUD show];
    self.navigationController.navigationBar.userInteractionEnabled = YES;
}

- (void) webViewDidFinishLoad:(UIWebView *)webView
{
    NSLog(@"webViewDidFinishLoad");
    [SVProgressHUD dismiss];
    if (self.title.length == 0)
    {
        NSString *title = [webView stringByEvaluatingJavaScriptFromString:@"document.title"];
        if (0 < title.length)
        {
            self.title = title;
        }
    }
}

- (void) webView:(UIWebView *)webView didFailLoadWithError:(NSError *)error
{
    NSLog(@"didFailLoadWithError:%@", error);
    [SVProgressHUD dismiss];
}

- (void)dealloc
{
    webView_.delegate = nil;
    webView_ = nil;
}

@end
