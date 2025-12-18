//
//  HomeButtonCell.m
//  nationalFitness
//
//  Created by 程龙 on 15-3-26.
//  Copyright (c) 2015年 chenglong. All rights reserved.
//

#import "HomeButtonCell.h"
#import "NFPacketHandler.h"
//#import "NFActivityEntity.h"
//#import "NewsWebViewController.h"
#import "UIButton+WebCache.h"
//#import "SpCoachListViewController.h"
//#import "ActHomeListViewController.h"
//#import "SpClubListViewController.h"
//#import "SpVenuesListViewController.h"
//#import "DeviceListViewController.h"
//#import "HealthListViewController.h"
//#import "RoadListViewController.h"
//#import "KCListViewController.h"
#import "NFbaseViewController.h"
//#import "StopServiceViewController.h"
//#import "PriticeViewController.h"
//#import "SpecialMerchantViewController.h"
//#import "ActivityViewController.h"


//#import "testEntity.h"

//#import "newHomeEntity.h"


@implementation HomeButtonCell
{
    //8个按钮的第一行的4个按钮
    __weak IBOutlet UILabel *fourLab;
    __weak IBOutlet UILabel *thirdLab;
    __weak IBOutlet UILabel *secondLab;
    __weak IBOutlet UILabel *firstLab;
    __weak IBOutlet UIButton *fourBtn_;
    __weak IBOutlet UIButton *thirdBtn_;
    __weak IBOutlet UIButton *secondBtn_;
    __weak IBOutlet UIButton *firstBtn_;
    //8个按钮的下一行的4个按钮
    __weak IBOutlet UIButton *btnFirst_;
    __weak IBOutlet UILabel *titleFirst_;
    __weak IBOutlet UIButton *btnSecond_;
    __weak IBOutlet UILabel *titleSecond_;
    __weak IBOutlet UIButton *btnThi_;
    __weak IBOutlet UILabel *titleThi_;
    __weak IBOutlet UIButton *btnFor;
    __weak IBOutlet UILabel *titleFor;
    NSArray *picManagerListArr_;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)showViewWithInfo:(NSArray *)picManagerListArr
{
    
    picManagerListArr_ = picManagerListArr;
    
    for (int index = 0; index < 8; index ++)
    {
        UIButton *btn = (UIButton *)[self viewWithTag:index + 1];
        UILabel *lab = (UILabel *)[self viewWithTag:index + 11];
        if (index < picManagerListArr_.count)
        {
            homeFunctionListEntity *entity = [picManagerListArr_ objectAtIndex:index];
            lab.text = entity.functionTitle;
            [btn sd_setImageWithURL:[NSURL URLWithString:entity.functionPicPath] forState:UIControlStateNormal];
            [btn sd_setImageWithURL:[NSURL URLWithString:entity.functionPicPath] forState:UIControlStateSelected];
            [btn sd_setImageWithURL:[NSURL URLWithString:entity.functionPicPath] forState:UIControlStateHighlighted];
            btn.hidden = NO;
            lab.hidden = NO;
        }
        else
        {
            btn.hidden = YES;
            lab.hidden = YES;
        }
    }
}

- (IBAction)buttonClick:(UIButton *)sender
{
     NFbaseViewController *viewCtrol = (NFbaseViewController *)[self viewController];
    
    UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PublicFunctionStoryboard" bundle:nil];
    ServiceViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ServiceViewController"];
    toCtrol.isShowBack = YES;
    [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
    
    
    if (picManagerListArr_.count <= sender.tag - 1)
    {
        return;
    }
    homeFunctionListEntity *entity = [picManagerListArr_ objectAtIndex:sender.tag - 1];
    DLog(@"%@",entity.functionId);
    switch ([entity.functionId integerValue]) {
        case 1001:
        {
            //票务销售
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"TicketCard" bundle:nil];
//            StopServiceViewController * toCtrol = [sb instantiateViewControllerWithIdentifier:@"TicketCardViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
        }
            break;
        case 1002:
        {
            //停车服务
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"StopServiceStoryboard" bundle:nil];
//                StopServiceViewController * toCtrol = [sb instantiateViewControllerWithIdentifier:@"StopServiceViewController"];
//                [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
        }
            break;
        case 1003:
        {
            //特惠商城
        }
            break;
        case 1004:
        {
            //文体培训
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"PritiseStoryboard" bundle:nil];
//            PriticeViewController * toCtrol = [sb instantiateViewControllerWithIdentifier:@"PriticeViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
        }
            break;
        case 1005:
        {
            //大型活动
        }
            break;
        case 1006:
        {
            //特约商户 SpecialMerchantViewController
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"SpecialMerchantStoryboard" bundle:nil];
//            SpecialMerchantViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"SpecialMerchantViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
        }
            break;
        case 1007:
        {
            //官方活动
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"ActivityStoryboard" bundle:nil];
//            ActivityViewController *toCtrol = [sb instantiateViewControllerWithIdentifier:@"ActivityViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
        }
            break;
        default:
        {
            //HTML跳转
//            NewsWebViewController *derectCtrol = [[NewsWebViewController alloc] init];
//            derectCtrol.newsTitle = entity.functionTitle;
//            derectCtrol.newsURL = entity.functionHtml;
//            [viewCtrol.navigationController pushViewController:derectCtrol animated:YES];
        }
            break;
    }
//    newsEntity *entity = [picManagerListArr_ objectAtIndex:sender.tag - 1];
//    switch ([entity.moduleCode integerValue]) {
//        case 1001: //场地:1001
//        {
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"SpActivityStoryboard" bundle:nil];
//            SpVenuesListViewController * toCtrol = [sb instantiateViewControllerWithIdentifier:@"SpVenuesListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//        }
//            break;
//        case 1002: // 活动:1002
//        {
//            UIStoryboard *board = [UIStoryboard storyboardWithName:@"NFActivityStoryboard" bundle:nil];
//            ActHomeListViewController * toCtrol = [board instantiateViewControllerWithIdentifier:@"ActHomeListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//        }
//            break;
//        case 1003: // 培训:1003
//        {
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"NFkechengStoryboard" bundle:nil];
//            KCListViewController * toCtrol = [sb instantiateViewControllerWithIdentifier:@"KCListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//            
//        }
//            break;
//        case 1004: // 教练:1004
//        {
//            UIStoryboard * sb = [UIStoryboard storyboardWithName:@"SpActivityStoryboard" bundle:nil];
//            SpCoachListViewController * toCtrol = [sb instantiateViewControllerWithIdentifier:@"SpCoachListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//        }
//            break;
//        case 1005: // 俱乐部:1005
//        {
//            UIStoryboard *story = [UIStoryboard storyboardWithName:@"SpActivityStoryboard" bundle:nil];
//            SpClubListViewController *toCtrol = [story instantiateViewControllerWithIdentifier:@"SpClubListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//        }
//            break;
//        case 1006: // 国民体质:1006
//        {
//            UIStoryboard *story = [UIStoryboard storyboardWithName:@"UserHealthStoryboard" bundle:nil];
//            HealthListViewController *toCtrol = [story instantiateViewControllerWithIdentifier:@"HealthListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//        }
//            break;
//        case 1007: // 智能步道:1007
//        {
//            UIStoryboard *story = [UIStoryboard storyboardWithName:@"UserHealthStoryboard" bundle:nil];
//            RoadListViewController *toCtrol = [story instantiateViewControllerWithIdentifier:@"RoadListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//        }
//            break;
//        case 1008: // 健身设施:1008
//        {
//            UIStoryboard *story = [UIStoryboard storyboardWithName:@"NFDeviceStoryboard" bundle:nil];
//            DeviceListViewController *toCtrol = [story instantiateViewControllerWithIdentifier:@"DeviceListViewController"];
//            [viewCtrol.navigationController pushViewController:toCtrol animated:YES];
//        }
//            break;
//        default:
//        {
//            DirectSeeViewController *derectCtrol = [[DirectSeeViewController alloc] init];
//            derectCtrol.title = entity.title;
//            derectCtrol.HtmlStr = entity.htmlUrl;
//            [viewCtrol.navigationController pushViewController:derectCtrol animated:YES];
//        }
//            break;
//    }
}

- (UIViewController *)viewController
{
    for (UIView *next = [self superview]; next; next = next.superview)
    {
        UIResponder *nextResponder = [next nextResponder];
        if ([nextResponder isKindOfClass:[UIViewController class]])
        {
            return (UIViewController *)nextResponder;
        }
    }
    return nil;
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
