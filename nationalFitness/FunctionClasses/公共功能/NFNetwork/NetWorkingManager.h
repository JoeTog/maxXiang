//
//  NetWorking.h
//  yktwHook
//
//  Created by Yuze on 2017/9/26.
//

#import <Foundation/Foundation.h>

typedef void (^Callback)(NSError *error, id result);


@interface NetWorkingManager : NSObject
- (NSString *)replaceUnicode:(NSString *)unicodeStr;

+ (NSString *)toJSONData:(id)theData;

+ (NSString *)toGetString:(NSArray *)array;

- (void)sendGetSynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback;
- (void)sendGetAsynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback;

- (void)sendPostSynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback;
- (void)sendPostAsynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback;

- (void)sendPostAsynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters fileData:( NSData*)fileData callback:(Callback)callback;


@end

