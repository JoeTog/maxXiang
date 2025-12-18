//
//  MarkWaterTableViewController.m
//  nationalFitness
//
//  Created by joe on 2021/2/20.
//  Copyright © 2021 chenglong. All rights reserved.
//

#import "MarkWaterTableViewController.h"
#import "CLPlayerView.h"



@interface MarkWaterTableViewController ()

@property (weak, nonatomic) IBOutlet UIButton *imgPlayBtn;


@end

@implementation MarkWaterTableViewController{
    
    
    __weak IBOutlet CLPlayerView *playerView;
    
    
    
    __weak IBOutlet UITextField *textfirld_;
    
    __weak IBOutlet UIButton *parserBtn;
    
    __weak IBOutlet UIButton *copyBtn;
    
    __weak IBOutlet UIButton *downLoadBtn;
    
    
    
    
    NSString *urlString;//视频无水印网址
    NSString *imageString;//封面图片
    XMPlayerManager *playerManager;
    __block UILabel *processLabel;
    
    
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:YES];
    __weak typeof(self)weakSelf=self;
    UIPasteboard *board = [UIPasteboard generalPasteboard];
    NSString *boardStringg = [KeepAppBox checkValueForkey:@"boardString"];
    if ([board.string containsString:@"http"] && ![boardStringg isEqualToString:board.string]) {
        UIAlertController *alt = [UIAlertController alertControllerWithTitle:@"温馨提示" message:@"检测到粘贴板的链接，是否需要粘贴?" preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"粘贴" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            urlString = board.string;
//            [copyBtn setTitle:@"清除" forState:(UIControlStateNormal)];
            [copyBtn setTitle:@"清除" forState:(UIControlStateNormal)];
            textfirld_.text = board.string;
            [KeepAppBox keepVale:board.string forKey:@"boardString"];
            
        }];
        [alt addAction:cancelAction];
        [alt addAction:okAction];
        [self presentViewController:alt animated:YES completion:nil];
        
    }
    
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:YES];
    
    [playerView destroyPlayer];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    
    [self initUII];
    
    
}


-(void)initUII{
//    _imgPlayBtn = [[UIButton alloc] init];
    [_imgPlayBtn addTarget:self action:@selector(btnPlayClick:) forControlEvents:UIControlEventTouchUpInside];
//    [_imgPlayBtn setImage:[UIImage imageNamed:@"图片"] forState:UIControlStateNormal];
    
//    UIImageView *playImgView = [[UIImageView alloc] init];
//    playImgView.image = [UIImage imageNamed:@"play.png"];
//    playImgView.width = playImgView.height = 44;
//    playImgView.x = (_imgPlayBtn.width - playImgView.width)/2.0;
//    playImgView.y = (_imgPlayBtn.height - playImgView.height)/2.0;
//    NSLog(@" x = %f  y = %f",playImgView.x,playImgView.y);
//    [_imgPlayBtn addSubview:playImgView];
    
    
    self.tableView.tableFooterView = [UIView new];
    
    ViewBorderRadius(downLoadBtn, 0, 1, SecondGray);
    ViewBorderRadius(copyBtn, 0, 1, SecondGray);
    parserBtn.backgroundColor = MainColor;
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapBackgroundClickk)];
    [self.tableView addGestureRecognizer:tap];
    
    
    UIButton *button = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH - 30, SCREEN_HEIGHT - kTopHeight - 80, 30, 30 + 40)];
    [button addTarget:self action:@selector(copyy) forControlEvents:(UIControlEventTouchUpInside)];
    [self.view addSubview:button];
    
}

-(void)copyy{
    UIPasteboard *board = [UIPasteboard generalPasteboard];
    if ([board.string containsString:@"http"]) {
        textfirld_.text = board.string;
    }
}

-(void)tapBackgroundClickk{
    [self.view endEditing:YES];
}

- (void)btnPlayClick:(UIButton *)sender{
    //    NSLog(@"点击播放");
    playerManager = [[XMPlayerManager alloc] init];
    playerManager.sourceImagesContainerView = (UIView *)sender;  // 当前的View
    playerManager.currentImage = sender.currentImage;  // 当前的图片
    //    playerManager.isAllowDownload = NO; // 不允许下载视频
    //    playerManager.isAllowCyclePlay = NO;  // 不循环播放
    playerManager.videoURL = [NSURL URLWithString:urlString];  // 当前的视频URL
    [playerManager show];
}

- (IBAction)downLoadClick:(id)sender {

    //    processLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, downLoadBtn.frame.size.width, downLoadBtn.frame.size.height)];
    //    processLabel.backgroundColor = MainColor;
    //    processLabel.textAlignment = NSTextAlignmentCenter;
    //    processLabel.textColor = [UIColor whiteColor];
    //    [downLoadBtn addSubview:processLabel];
    //
    //    processLabel.text = @"完成";
    //    [SVProgressHUD showSuccessWithStatus:@"下载完成"];
    //    downLoadBtn.userInteractionEnabled = NO;
        
        
        //下载视频
        playerManager = [[XMPlayerManager alloc] init];
        playerManager.sourceImagesContainerView = (UIView *)sender;  // 当前的View
    //    playerManager.currentImage = sender.currentImage;  // 当前的图片
        //    playerManager.isAllowDownload = NO; // 不允许下载视频
        //    playerManager.isAllowCyclePlay = NO;  // 不循环播放
        playerManager.videoURL = [NSURL URLWithString:urlString];  // 当前的视频URL
        [playerManager saveImage];
        processLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 0, downLoadBtn.frame.size.height)];
        processLabel.backgroundColor = MainColor;
        processLabel.textAlignment = NSTextAlignmentCenter;
        processLabel.textColor = [UIColor whiteColor];
        [downLoadBtn addSubview:processLabel];
        [playerManager returnProgressBlock:^(CGFloat progress) {
            dispatch_async(dispatch_get_main_queue(), ^{
                processLabel.frame = CGRectMake(0, 0, progress * downLoadBtn.frame.size.width, downLoadBtn.frame.size.height);
            });
            [SVProgressHUD showProgress:progress];
            if (progress == 1) {
                processLabel.text = @"完成";
                [SVProgressHUD showSuccessWithStatus:@"已保存到相册"];
                downLoadBtn.userInteractionEnabled = NO;
            }
        }];
    
}


- (IBAction)parserClick:(id)sender {
    
    
    if (textfirld_.text.length == 0) {
        [SVProgressHUD showInfoWithStatus:@"请输入地址"];
        return;
    }
    if (![textfirld_.text containsString:@"http"]) {
        [SVProgressHUD showInfoWithStatus:@"链接地址不正确"];
        return;
    }
    downLoadBtn.userInteractionEnabled = YES;
    processLabel.frame = CGRectMake(0, 0, 0, downLoadBtn.frame.size.height);
    NSMutableString *finishText = [NSMutableString stringWithFormat:@"%@",textfirld_.text];
    NSRange range = [finishText rangeOfString:@"http"];
    NSRange deleteRange = NSMakeRange(0, range.location);
    [finishText replaceCharactersInRange:deleteRange withString:@""];
    [self requestWatermarks:finishText];
}

- (IBAction)copyClick:(id)sender {

        imageString = @"";
        textfirld_.text = @"";
        urlString = @"";
    //    [copyBtn setTitle:@"粘贴" forState:(UIControlStateNormal)];
        [self.tableView reloadData];
        processLabel.textColor = [UIColor clearColor];
        processLabel.backgroundColor = [UIColor clearColor];
        processLabel.hidden = YES;
        
    //    if ([copyBtn.titleLabel.text isEqualToString:@"清除"]) {
    //        urlString = @"";
    //        imageString = @"";
    //        textfirld_.text = @"";
    //        [copyBtn setTitle:@"粘贴" forState:(UIControlStateNormal)];
    //        [self.tableView reloadData];
    //        processLabel.textColor = [UIColor clearColor];
    //        processLabel.backgroundColor = [UIColor clearColor];
    //        processLabel.hidden = YES;
    //    }else{
    //        [copyBtn setTitle:@"清除" forState:(UIControlStateNormal)];
    //        UIPasteboard *board = [UIPasteboard generalPasteboard];
    //        textfirld_.text = board.string;
    //    }
    
}


#pragma mark - 去水印请求
-(void)requestWatermarks:(NSString *)WatermarkHttp{
    [SVProgressHUD show];
    //url = "https://www.iesdouyin.com/share/video/6582090182227414286/?region=CN&mid=6582091172531931911&titleType=title&timestamp=1532568787&utm_campaign=client_share&app=aweme&utm_medium=ios&tt_from=copy&utm_source=copy&iid=39013830239
//    WatermarkHttp = @"https://www.iesdouyin.com/share/video/6582090182227414286/?region=CN&&&&&&&&&";
    NSMutableDictionary *sendDic = [[NSMutableDictionary alloc] initWithCapacity:3];
    [sendDic setObject:WatermarkHttp forKey:@"url"];
    [sendDic setObject:@"123123" forKey:@"abc"];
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
            if ([[data objectForKey:@"url"] isKindOfClass:[NSNull class]]) {
                [SVProgressHUD showInfoWithStatus:@"解析失败"];
                return;
            }
            [SVProgressHUD dismiss];
//            UIImageView *imageV = [UIImageView new];
//            [imageV sd_setImageWithURL:[NSURL URLWithString:[data objectForKey:@"img"]]];
//            [_imgPlayBtn setImage:[imageV.image imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
            __weak typeof(self)weakSelf=self;
            _imgPlayBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
            [_imgPlayBtn sd_setImageWithURL:[NSURL URLWithString:[data objectForKey:@"img"]] forState:UIControlStateNormal completed:^(UIImage *image, NSError *error, SDImageCacheType cacheType, NSURL *imageURL) {
                NSLog(@"");
                [weakSelf.tableView reloadData];
            }];
            imageString = [data objectForKey:@"img"];//点击图片后需要跳转
            urlString = [data objectForKey:@"url"];
        }
    }
    else
    {
        [SVProgressHUD showErrorWithStatus:kWrongMessage];
    }
}

#pragma mark - tableview Delegate
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == 3)
    {
        if (  urlString.length > 0) {
            downLoadBtn.hidden = NO;
            return 150;
        }else{
            downLoadBtn.hidden = YES;
            return 0.1;
        }
    }
    //
    return [super tableView:self.tableView heightForRowAtIndexPath:indexPath];
}

//-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
//    if (indexPath.row == 3 && urlString.length > 0) {
//        UIImageView *imageV = [UIImageView new];
//        [imageV sd_setImageWithURL:[NSURL URLWithString:imageString]];
//        [_imgPlayBtn setImage:[imageV.image imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
//        _imgPlayBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
//    }
//
//    return [super tableView:self.tableView cellForRowAtIndexPath:indexPath];
//}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    
    [self.view endEditing:YES];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


@end
