//
//  SDFaceToolBar.h
//  SDChat
//
//  Created by Megatron Joker on 2017/6/1.
//  Copyright © 2017年 SlowDony. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "UIImage+FW.h"

typedef void (^ReturnSendBlock)(void);
/**
 表情工具栏
 */
@interface SDFaceToolBar : UIView

@property(nonatomic,copy)ReturnSendBlock returnSendBlock;

//点击发送表情按钮
-(void)returnSend:(ReturnSendBlock)block;

/**
 发送按钮
 */
@property (nonatomic,strong)  UIButton *sendBtn;

@end
