//
//  GetUserLoaction.h
//  nationalFitness
//
//  Created by 程龙 on 15/9/9.
//  Copyright (c) 2015年 chenglong. All rights reserved.
//

#import <UIKit/UIKit.h>
//#import <AMapSearchKit/AMapSearchAPI.h>
//#import <MAMapKit/MAMapServices.h>
#import "PublicDefine.h"

//<AMapSearchDelegate>
@interface GetUserLoaction : NSObject

- (void)searchReGeocodeWithCoordinate:(CGFloat)Longitude userLatitude:(CGFloat)Latitude;





@end
