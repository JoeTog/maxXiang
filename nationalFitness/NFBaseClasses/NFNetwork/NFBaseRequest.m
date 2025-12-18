//
//  NFBaseRequest.m
//  nationalFitness
//
//  Created by 程long on 14-10-28.
//  Copyright (c) 2014年 chenglong. All rights reserved.
//

#import "NFBaseRequest.h"

#define neiwang @"http://192.168.0.113:8080/api/";

#define kainuo @"http://116.62.6.189:7999/"

//http://118.31.42.0/kugou/public/index.php/mobile/login/login/username/cz123456/password/cz123456/registerid/12584
//#define manxiang @"http://118.31.42.0:8080/kugou/public/index.php/mobile/"
#define manxiang @"http://maxxiang.com/kugou/public/index.php/mobile/"
#define tulong @"http://tulong.maxxiang.com/towerDefence/user/"

//是否加密 0加密 1不加密
#define isUseKey @"1"

static NSString* NSStringFromQueryParameters(NSDictionary* queryParameters)
{
    NSMutableArray* parts = [NSMutableArray array];
    [queryParameters enumerateKeysAndObjectsUsingBlock:^(id key, id value, BOOL *stop) {
        NSString *part = [NSString stringWithFormat: @"%@=%@",
                          [key stringByAddingPercentEscapesUsingEncoding: NSUTF8StringEncoding],
                          [value stringByAddingPercentEscapesUsingEncoding: NSUTF8StringEncoding]
                          ];
        [parts addObject:part];
    }];
    return [parts componentsJoinedByString: @"&"];
}
//static NSURL* NSURLByAppendingQueryParameters(NSURL* URL, NSDictionary* queryParameters)
//{
//    NSString* URLString = [NSString stringWithFormat:@"%@?%@",
//                           [URL absoluteString],
//                           NSStringFromQueryParameters(queryParameters)
//                           ];
//    return [NSURL URLWithString:URLString];
//}

@implementation NFBaseRequest

+ (NSURLRequest *) gotRequest:(NSDictionary *)info andURL:(NSString *)url
{
    NSMutableURLRequest *request;
    //包含这个字断并且有orgcode
    NSString *newbaseUrl  = @"";
    if ([url rangeOfString:kServiceReplaceLocation].length > 0)
    {
        NSString *baseUrl = [NSString stringWithString:url];
        [NFUserEntity shareInstance].urlStr = manxiang;
        newbaseUrl = [baseUrl stringByReplacingOccurrencesOfString:kServiceReplaceLocation withString:[NFUserEntity shareInstance].urlStr];
        NSLog(@"newbaseUrl = %@",newbaseUrl);
        NSLog(@"info = %@",info);
        request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:newbaseUrl]];
    }else if ([url rangeOfString:tulongkServiceReplaceLocation].length > 0){
        
            NSString *baseUrl = [NSString stringWithString:url];
            //[NFUserEntity shareInstance].urlStr = tulong;
            newbaseUrl = [baseUrl stringByReplacingOccurrencesOfString:tulongkServiceReplaceLocation withString:tulong];
            NSLog(@"newbaseUrl = %@",newbaseUrl);
            NSLog(@"info = %@",info);
            request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:newbaseUrl]];
    }
    else
    {
        //url = [url  stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
        
        NSLog(@"newbaseUrl = %@",url);
        NSLog(@"info = %@",info);
        request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:url]];
    }
    
    [request setTimeoutInterval:kRequestTimeout];
    
    [request setHTTPMethod:@"POST"];
    
//    if([url rangeOfString:kServiceReplaceLocation].length == 0){
////        [request setHTTPMethod:@"GET"];
//        [request setHTTPMethod:@"POST"];
//    }
//    if([url rangeOfString:tulongkServiceReplaceLocation].length > 0){
////        [request setHTTPMethod:@"GET"];
//        [request setHTTPMethod:@"POST"];
//    }
    //拼接一个userid
//    NSMutableDictionary *mutableDict = [NSMutableDictionary dictionaryWithDictionary:info];
//    [NFUserEntity shareInstance].userId = @"123";
//    [mutableDict setObject:[NFUserEntity shareInstance].userId forKey:@"userId"];
    //info = [NSDictionary dictionaryWithDictionary:mutableDict];
    
    // 6、构造NSURLSessionConfiguration
//    NSURLSessionConfiguration *configuration = [NSURLSessionConfiguration defaultSessionConfiguration];
    // 7、创建网络会话
//    NSURLSession *session = [NSURLSession sessionWithConfiguration:configuration];
    
    NSData *postBody;
    if ([isUseKey isEqualToString:@"0"] && [url rangeOfString:kServiceReplaceLocation].length > 0) {
        postBody = [NFPacketHandler appendingPostDataWithBodyDictionary:info];
    }else if ([isUseKey isEqualToString:@"1"] && [url rangeOfString:kServiceReplaceLocation].length > 0){
        //将json转成字符串，contentType设置成json，即可
        NSError *parseError = nil;
        NSData  *jsonData = [NSJSONSerialization dataWithJSONObject:info options:NSJSONWritingPrettyPrinted error:&parseError];
//        NSString * str = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
//        postBody = [str dataUsingEncoding:NSUTF8StringEncoding];
        postBody = jsonData;
//        postBody =  [str dataUsingEncoding:NSUTF8StringEncoding];
//        NSString *a = NSStringFromQueryParameters(info);
        
//        NSString *infoString = NSStringFromQueryParameters(info);
//        NSLog(@"");
//        postBody =  [NSStringFromQueryParameters(info) dataUsingEncoding:NSUTF8StringEncoding];
    }else if ([isUseKey isEqualToString:@"1"] && [url rangeOfString:tulongkServiceReplaceLocation].length > 0){
        //将json转成字符串，contentType设置成json，即可
        NSError *parseError = nil;
        NSData  *jsonData = [NSJSONSerialization dataWithJSONObject:info options:NSJSONWritingPrettyPrinted error:&parseError];
//        NSString * str = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
//        postBody = [str dataUsingEncoding:NSUTF8StringEncoding];
        postBody = jsonData;
//        postBody =  [str dataUsingEncoding:NSUTF8StringEncoding];
//        NSString *a = NSStringFromQueryParameters(info);
        
//        NSString *infoString = NSStringFromQueryParameters(info);
//        NSLog(@"");
//        postBody =  [NSStringFromQueryParameters(info) dataUsingEncoding:NSUTF8StringEncoding];
    }else{
        NSError *parseError = nil;
        NSData  *jsonData = [NSJSONSerialization dataWithJSONObject:info options:NSJSONWritingPrettyPrinted error:&parseError];
        //        NSString * str = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
        //        postBody = [str dataUsingEncoding:NSUTF8StringEncoding];
        postBody = jsonData;
    }
    
    NSString *content= @"application/json; charset=UTF-8";
    if([url rangeOfString:kServiceReplaceLocation].length == 0){
        //content= @"application/x-www-form-urlencoded; charset=UTF-8";//rap要用
        //content= @"text/html; charset=UTF-8";
    }
    if([url rangeOfString:tulongkServiceReplaceLocation].length > 0){
//        content= @"application/x-www-form-urlencoded; charset=UTF-8";
//        content= @"text/html; charset=UTF-8";
    }
//    content= @"application/x-www-form-urlencoded; charset=UTF-8";
    [request setValue:content forHTTPHeaderField:@"Content-Type"];
//    [request setValue:@"application/json,text/plain,*/*" forHTTPHeaderField:@"Accept"];
    [request setHTTPBody:postBody];
    
    
//    postBody = [NFPacketHandler appendingPostDataWithBodyDictionary:info];
//    [request setHTTPBody:postBody];
    
    
    //设置cookie
    NSLog(@"cookie:%@",[NFUserEntity shareInstance].currentCookie);
    if ([NFUserEntity shareInstance].currentCookie.length > 0) {
        [request setHTTPShouldHandleCookies:YES];
        [request setValue:[NFUserEntity shareInstance].currentCookie forHTTPHeaderField: @"Cookie"];
    }else{
        //当cookie没有的时候 设置cookie为空字符串【不设置 则会取缓存的cookie，必需要设置】
        [request setHTTPShouldHandleCookies:YES];
        [request setValue:@"" forHTTPHeaderField: @"Cookie"];
    }
    
    
    
    return request;
}

// 上传图片
+ (NSURLRequest *)uploadPicRequestWithParams:(NSDictionary*)params imageData:(NSData*)imageData
{
    NSMutableURLRequest *request;
//    if ([[params objectForKey:@"pictype"] isEqual:@"0"])
//    {
        NSString *baseUrl = [NSString stringWithString:uploadAlbumURL];
        NSString *newbaseUrl = [baseUrl stringByReplacingOccurrencesOfString:kServiceReplaceLocation withString:kainuo];
        request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:newbaseUrl]];
//    }
//    else
//    {
//        NSString *baseUrl = [NSString stringWithString:uploadAlbumURL];
//        NSString *newbaseUrl = [baseUrl stringByReplacingOccurrencesOfString:kServiceReplaceLocation withString:kainuo];
//        request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:newbaseUrl]];
//    }
    
    
    [request setTimeoutInterval:kRequestTimeout * 2];
    
    // 设置HTTPHeader中Content-Type的值
    NSString *content=[[NSString alloc]initWithFormat:@"multipart/form-data; boundary=%@",TWITTERFON_FORM_BOUNDARY];
//    NSString *content= @"multipart/form-data; boundary=----WebKitFormBoundary152rps24Q3uQvOnF";
    
    // 设置HTTPHeader
    NSData *postData;
    [request setValue:content forHTTPHeaderField:@"Content-Type"];
    if ([params objectForKey:@"imgaeType"]) {
        postData = [NFPacketHandler postFormRequestParams:params imageData:imageData imageName: [NSString stringWithFormat:@"photo.%@",[params objectForKey:@"imgaeType"]]];
    }else{
        postData = [NFPacketHandler postFormRequestParams:params imageData:imageData imageName:@"photo.png"];
    }
    
//    postData = [@"" dataUsingEncoding:NSUTF8StringEncoding];
    
    //设置Content-Length
    [request setValue:[NSString stringWithFormat:@"%@", @([postData length])] forHTTPHeaderField:@"Content-Length"];
    
    //设置http body
    [request setHTTPBody:postData];
    
    //http method
    [request setHTTPMethod:@"POST"];
    
    return request;
}

//上传相册
+ (NSURLRequest *)uploadAlbumWithParams:(NSDictionary*)params imageData:(NSData*)imageData
{
    NSMutableURLRequest *request;
    NSString *baseUrl = [NSString stringWithString:uploadAlbumURL];
    NSString *newbaseUrl = [baseUrl stringByReplacingOccurrencesOfString:kServiceReplaceLocation withString:[NFUserEntity shareInstance].urlStr];
    request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:newbaseUrl]];
    [request setTimeoutInterval:kRequestTimeout * 4];
    
    // 设置HTTPHeader中Content-Type的值
    NSString *content=[[NSString alloc]initWithFormat:@"multipart/form-data; boundary=%@",TWITTERFON_FORM_BOUNDARY];
    
    // 设置HTTPHeader
    NSData *postData;
    [request setValue:content forHTTPHeaderField:@"Content-Type"];
    postData = [NFPacketHandler postFormRequestParams:params imageData:imageData imageName:@"image.png"];
    
    //设置Content-Length
    [request setValue:[NSString stringWithFormat:@"%@", @([postData length])] forHTTPHeaderField:@"Content-Length"];
    
    //设置http body
    [request setHTTPBody:postData];
    
    //http method
    [request setHTTPMethod:@"POST"];
    
    return request;
}

//上传徽章
+ (NSURLRequest *)uploadBadgeWithParams:(NSDictionary*)params imageData:(NSData*)imageData
{
    NSMutableURLRequest *request;
    NSString *baseUrl = [NSString stringWithString:uploadAlbumURL];
    NSString *newbaseUrl = [baseUrl stringByReplacingOccurrencesOfString:kServiceReplaceLocation withString:[NFUserEntity shareInstance].urlStr];
    request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:newbaseUrl]];
    [request setTimeoutInterval:kRequestTimeout * 4];
    
    // 设置HTTPHeader中Content-Type的值
    NSString *content=[[NSString alloc]initWithFormat:@"multipart/form-data; boundary=%@",TWITTERFON_FORM_BOUNDARY];
    
    // 设置HTTPHeader
    NSData *postData;
    [request setValue:content forHTTPHeaderField:@"Content-Type"];
    postData = [NFPacketHandler postFormRequestParams:params imageData:imageData imageName:@"image.png"];
    
    //设置Content-Length
    [request setValue:[NSString stringWithFormat:@"%@", @([postData length])] forHTTPHeaderField:@"Content-Length"];
    
    //设置http body
    [request setHTTPBody:postData];
    
    //http method
    [request setHTTPMethod:@"POST"];
    
    return request;
}

//上传举报图片
+ (NSURLRequest *)uploadReportWithParams:(NSDictionary*)params imageData:(NSData*)imageData
{
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:uploadAlbumURL]];
    [request setTimeoutInterval:kRequestTimeout * 4];
    
    // 设置HTTPHeader中Content-Type的值
    NSString *content=[[NSString alloc]initWithFormat:@"multipart/form-data; boundary=%@",TWITTERFON_FORM_BOUNDARY];
    
    // 设置HTTPHeader
    NSData *postData;
    [request setValue:content forHTTPHeaderField:@"Content-Type"];
    postData = [NFPacketHandler postFormRequestParams:params imageData:imageData imageName:@"image.png"];
    
    //设置Content-Length
    [request setValue:[NSString stringWithFormat:@"%@", @([postData length])] forHTTPHeaderField:@"Content-Length"];
    
    //设置http body
    [request setHTTPBody:postData];
    
    //http method
    [request setHTTPMethod:@"POST"];
    
    return request;
}

//上传语音
+ (NSURLRequest *)uploadAudioWithParams:(NSDictionary*)params audioData:(NSData*)audioData
{
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] initWithURL:[NSURL URLWithString:uploadAlbumURL]];
    [request setTimeoutInterval:kRequestTimeout * 4];
    
    // 设置HTTPHeader中Content-Type的值
    NSString *content=[[NSString alloc]initWithFormat:@"audio/x-caf; boundary=%@",TWITTERFON_FORM_BOUNDARY];
    
    // 设置HTTPHeader
    NSData *postData;
    [request setValue:content forHTTPHeaderField:@"Content-Type"];
    postData = [NFPacketHandler postFormRequestParams:params audioData:audioData audioName:@"image.png"];
    
    //设置Content-Length
    [request setValue:[NSString stringWithFormat:@"%@", @([postData length])] forHTTPHeaderField:@"Content-Length"];
    
    //设置http body
    [request setHTTPBody:postData];
    
    //http method
    [request setHTTPMethod:@"POST"];
    
    return request;
}






@end
