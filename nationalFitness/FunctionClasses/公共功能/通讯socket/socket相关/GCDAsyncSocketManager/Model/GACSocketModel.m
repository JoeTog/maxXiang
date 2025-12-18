//
//  GACSocketModel.m
//  GCDAsyncSocketManagerDemo
//
//  Created by 宫城 on 16/6/23.
//  Copyright © 2016年 宫城. All rights reserved.
//

#import "GACSocketModel.h"

@implementation GACSocketModel

- (NSString *)socketModelToJSONString {
    //NSAssert(self.body != nil, @"Argument must be non-nil");
    
    NSString *jsonString = [self toJSONString];
//    jsonString = [jsonString stringByAppendingString:@"\r\n"];
    jsonString = [jsonString stringByAppendingString:@"\n"];
    return jsonString;
    
}

- (NSString *)dictionnaryObjectToString:(NSDictionary *)object {
    NSError *error = nil;
    NSData *stringData =
    [NSJSONSerialization dataWithJSONObject:object options:NSJSONWritingPrettyPrinted error:&error];
    if (error) {
        return nil;
    }
    
    NSString *jsonString = [[NSString alloc] initWithData:stringData encoding:NSUTF8StringEncoding];
    // 字典对象用系统JSON序列化之后的data，转UTF-8后的jsonString里面会包含"\n"及" "，需要替换掉
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    jsonString = [jsonString stringByReplacingOccurrencesOfString:@" " withString:@""];
    return jsonString;
}

- (NSString *)socketDictToJSONString:(NSDictionary *)dict {
    //NSAssert(self.body != nil, @"Argument must be non-nil");
    NSError *parseError = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dict options:NSJSONWritingPrettyPrinted error:&parseError];
    NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
    //    jsonString = [jsonString stringByAppendingString:@"\r\n"];
    jsonString = [jsonString stringByAppendingString:@"\n"];
    return jsonString;
    
}



@end
