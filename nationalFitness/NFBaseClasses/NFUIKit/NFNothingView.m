//
//  NFNothingView.m
//  nationalFitness
//
//  Created by liumac on 15/7/4.
//  Copyright (c) 2015年 chenglong. All rights reserved.
//

#import "NFNothingView.h"

@implementation NFNothingView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.backgroundColor = [UIColor clearColor];
        UIImageView *faceImage = [[UIImageView alloc]initWithFrame:CGRectMake(0, 100,frame.size.width, 100)];
        NSArray *imageArr = @[@"空白页-14-14_03",@"空白页-14-14_06",@"空白页-14-14_08",@"空白页-14-14_10"];
        [faceImage setImage:[UIImage imageNamed:[imageArr objectAtIndex:arc4random()%4]]];
        faceImage.contentMode = UIViewContentModeCenter;
        [self addSubview:faceImage];
        
        UILabel *textLab = [[UILabel alloc]initWithFrame:CGRectMake(0, 220,frame.size.width , 30)];
        textLab.text = @"哎哟~ 您还未收到消息喔!";
        textLab.textAlignment = NSTextAlignmentCenter;
        textLab.textColor = [UIColor lightGrayColor];
        textLab.font = [UIFont systemFontOfSize:14.f];
        [self addSubview:textLab];
    }
    return self;
}

- (id)initWithFrame:(CGRect)frame WithTitle:(NSString *)title WithImageName:(NSString *)imageName
{
    self = [super initWithFrame:frame];
    if (self)
    {
        CGFloat height = SCREEN_HEIGHT / 4;
        self.backgroundColor = [UIColor clearColor];
        UIImageView *faceImage = [[UIImageView alloc]initWithFrame:CGRectMake(0, height,frame.size.width, 100)];
        [faceImage setImage:[UIImage imageNamed:imageName]];
        faceImage.contentMode = UIViewContentModeCenter;
        [self addSubview:faceImage];
        
        UILabel *textLab = [[UILabel alloc]initWithFrame:CGRectMake(0, height + 100 + 20,frame.size.width , 30)];
        textLab.text = title;
        textLab.font = [UIFont systemFontOfSize:14.f];
        textLab.textAlignment = NSTextAlignmentCenter;
        textLab.textColor = [UIColor lightGrayColor];
        [self addSubview:textLab];
    }
    return self;
}

//专门为聊天的好友列表做的
- (id)initWithFrame:(CGRect)frame WithTitle:(NSString *)title WithImageNam:(NSString *)imageName
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.backgroundColor = [UIColor clearColor];
        UIImageView *faceImage = [[UIImageView alloc]initWithFrame:CGRectMake(0, 100,200, 100)];
        [faceImage setImage:[UIImage imageNamed:imageName]];
        faceImage.contentMode = UIViewContentModeCenter;
        [self addSubview:faceImage];
        
        UILabel *textLab = [[UILabel alloc]initWithFrame:CGRectMake(0, 220,200 , 30)];
        textLab.text = title;
        textLab.font = [UIFont systemFontOfSize:14.f];
        textLab.textAlignment = NSTextAlignmentCenter;
        textLab.textColor = [UIColor lightGrayColor];
        [self addSubview:textLab];
    }
    return self;
}

- (id)init
{
    self = [super init];
    if (self)
    {
        
    }
    return self;
}

@end
