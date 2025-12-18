//
//  SDFaceToolBar.m
//  SDChat
//
//  Created by Megatron Joker on 2017/6/1.
//  Copyright © 2017年 SlowDony. All rights reserved.
//

#import "SDFaceToolBar.h"

@interface SDFaceToolBar ()



@end
@implementation SDFaceToolBar

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        //1.添加发送按钮
        //
        UIButton *sendBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [sendBtn setTitle:@"发送" forState:UIControlStateNormal];
        sendBtn.backgroundColor=UIColorFromRGB(0x157efb);
        [sendBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        sendBtn.titleLabel.font =[UIFont systemFontOfSize:15];
        [sendBtn  addTarget:self action:@selector(senderBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview: sendBtn];
        [sendBtn setTitleColor:[UIColor whiteColor] forState:(UIControlStateSelected)];
        [sendBtn setBackgroundImage:[UIImage imageWithColor:TheColor_BlueColor] forState:UIControlStateSelected];
        
        [sendBtn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
        [sendBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        
        self.sendBtn =sendBtn;
    }
    return self;
}

-(void)returnSend:(ReturnSendBlock)block{
    
    if (self.returnSendBlock != block) {
        self.returnSendBlock = block;
    }
    
}

-(void)layoutSubviews{
    [super layoutSubviews];
    //发送按钮
    self.sendBtn.width=50;
    self.sendBtn.height=self.height;
    self.sendBtn.x=SDDeviceWidth-50;
    //
    
}
-(void)senderBtn:(UIButton *)sender{
    
    self.returnSendBlock();
    SDLog(@"发送");
    [[NSNotificationCenter defaultCenter] postNotificationName:SDFaceDidSendNotification object:nil];
    
}























@end
