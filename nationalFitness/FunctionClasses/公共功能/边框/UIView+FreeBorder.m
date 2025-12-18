//
//  UIView+FreeBorder.m
//  BHBFreeBorder
//
//  Created by bihongbo on 15/12/30.
//  Copyright © 2015年 bihongbo. All rights reserved.
//

#import "UIView+FreeBorder.h"

@implementation UIView (FreeBorder)

CGFloat boldWidth;

- (void)addBorderWithColor:(UIColor *)color size:(CGFloat)size borderTypes:(NSArray *)types boldWidth:(CGFloat)w{
    if (w > 0) {
        boldWidth = w;
    }
    for (int i = 0 ; i < types.count; i ++) {
        id type = types[i];
        if ([type integerValue] == 0) {
//            BorderTypeTop,
//            BorderTypeLeft,
//            BorderTypeRight,
//            BorderTypeBottom
            [self addBorderLayerWithColor:color size:size borderType:BorderTypeTop];
        }else if ([type integerValue] == 1){
            [self addBorderLayerWithColor:color size:size borderType:BorderTypeLeft];
        }else if ([type integerValue] == 2){
            [self addBorderLayerWithColor:color size:size borderType:BorderTypeRight];
        }else if ([type integerValue] == 3){
            [self addBorderLayerWithColor:color size:size borderType:BorderTypeBottom];
        }
        
//        [self addBorderLayerWithColor:color size:size borderType:[types[i] integerValue]];
    }
}

- (void)addBorderLayerWithColor:(UIColor *)color size:(CGFloat)size borderType:(BorderType)boderType{
    CALayer * layer = [CALayer layer];
    layer.backgroundColor = color.CGColor;
    [self.layer addSublayer:layer];
    
    switch (boderType) {
        case BorderTypeTop:
            if (boldWidth > 0) {
                layer.frame = CGRectMake(0, 0, boldWidth, size);
//                layer.frame = CGRectMake(0, 0, self.frame.size.width, size);
            }
            break;
        case BorderTypeLeft:
            if (boldWidth > 0) {
                layer.frame = CGRectMake(0, 0, size, boldWidth);
            }
//            layer.frame = CGRectMake(0, 0, size, self.frame.size.height);
            break;
        case BorderTypeBottom:
            if (boldWidth > 0) {
                layer.frame = CGRectMake(0, boldWidth - size, boldWidth, size);
            }
//            layer.frame = CGRectMake(0, self.frame.size.height - size, self.frame.size.width, size);
            break;
        case BorderTypeRight:
            if (boldWidth > 0) {
                layer.frame = CGRectMake(boldWidth - size, 0, size, boldWidth);
            }
//            layer.frame = CGRectMake(self.frame.size.width - size, 0, size, self.frame.size.height);
            break;
        default:
            break;
    }

}

@end
