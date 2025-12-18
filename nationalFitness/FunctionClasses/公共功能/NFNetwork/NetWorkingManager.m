//
//  NetWorking.m
//  yktwHook
//
//  Created by Yuze on 2017/9/26.
//

#import "NetWorkingManager.h"

@interface NetWorkingManager()<NSURLConnectionDataDelegate>
{
    NSMutableData *_responseData; // response data
}
@property (nonatomic, copy) Callback callback;

@end

@implementation NetWorkingManager


- (NSString *)replaceUnicode:(NSString *)unicodeStr
{
    NSString *tempStr1 = [unicodeStr stringByReplacingOccurrencesOfString:@"\\u" withString:@"\\U"];
    NSString *tempStr2 = [tempStr1 stringByReplacingOccurrencesOfString:@"\"" withString:@"\\\""];
    NSString *tempStr3 = [[@"\"" stringByAppendingString:tempStr2] stringByAppendingString:@"\""];
    NSData *tempData = [tempStr3 dataUsingEncoding:NSUTF8StringEncoding];
    //旧方法
    //    NSString *returnStr = [NSPropertyListSerialization propertyListFromData:tempData mutabilityOption:NSPropertyListImmutable format:NULL errorDescription:NULL];
    //新方法
    NSString *returnStr = [NSPropertyListSerialization propertyListWithData:tempData options:NSPropertyListImmutable format:NULL error:NULL];
    return [returnStr stringByReplacingOccurrencesOfString:@"\\r\\n" withString:@"\n"];
}


+ (NSString *)toJSONData:(id)theData {
    NSError *error = nil;
    NSData *jsonData = [NSJSONSerialization dataWithJSONObject:theData
                                                       options:NSJSONWritingPrettyPrinted
                                                         error:&error];
    if ([jsonData length] > 0 && error == nil) {
        NSString *jsonString = [[NSString alloc] initWithData:jsonData
                                                     encoding:NSUTF8StringEncoding];
        return jsonString;
    }else{
        return nil;
    }
    
}

+ (NSString *)toGetString:(NSArray*)array
{
    NSString *string = @"[";
    for (int i=0; i<array.count; i++) {
        NSString *item = array[i];
        if (i != array.count-1) {
            string = [string stringByAppendingString:[NSString stringWithFormat:@"%@,",item]];
        }else{
            string = [string stringByAppendingString:[NSString stringWithFormat:@"%@]",item]];
        }
    }
    return string;
}




/**
 *  发起GET同步请求
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *  @param callback   回调方法
 */
- (void)sendGetSynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback {
    
    // 发起请求
    NSError *error = nil;
    // 接收请求返回数据
    NSData *data = [NSURLConnection sendSynchronousRequest:[self configGetUrlRequestWithMethod:method parameters:parameters] returningResponse:nil error:&error];
    
    if (error) {
        
        // 如果出错，就输出错误，并回调
        NSLog(@"request did failed with error message '%@'", [error localizedDescription]);
        callback(error, nil);
    } else {
        NSString *dataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        //NSLog(@" >>>>>>>>>>>>>>>> 数据 = %@",dataString);
        //NSLog(@"1111");
        if (dataString.length < 11) {
            NSLog(@"返回数据无法解析");
            return;
        }
        NSString *mydataString = [dataString substringToIndex:11];
        //NSLog(@" >>>>>>>>>>>>>>>> 裁剪的string = %@",mydataString);
        NSData *mydata = [dataString dataUsingEncoding: NSUTF8StringEncoding];
        // JSON解析，回调
        NSMutableDictionary *object = [self JSONObjectWithData:mydata];
        callback(nil, object);
    }
}

/**
 *  发起GET异步请求
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *  @param callback   回调方法
 */
- (void)sendGetAsynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback {
    
    self.callback = callback;
    
    [NSURLConnection connectionWithRequest:[self configGetUrlRequestWithMethod:method parameters:parameters] delegate:self];
}

/**
 *  发起POST同步请求
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *  @param callback   回调方法
 */
- (void)sendPostSynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback {
    
    // 发起请求
    NSError *error = nil;
    // post参数配置(configPostURLRequestWithMethod会在后面介绍) 接收请求返回的数据
    NSData *data = [NSURLConnection sendSynchronousRequest:[self configPostURLRequestWithMethod:method parameters:parameters] returningResponse:nil error:&error];
    //NSLog(@"data  = %@",data);
    if (error) {
        
        // 如果出错，就输出错误，并回调
        NSLog(@"request did failed with error message '%@'", [error localizedDescription]);
        callback(error, nil);
    } else {
        NSString *dataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        //NSLog(@" >>>>>>>>>>>>>>>> 数据 = %@",dataString);
        //NSLog(@"2222");
        // JSON解析，回调
        NSMutableDictionary *object = [self JSONObjectWithData:data];
        callback(nil, dataString);
    }
}

/**
 *  发起POST异步请求
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *  @param callback   回调方法
 */
- (void)sendPostAsynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters callback:(Callback)callback {
    
    self.callback = callback;
    [NSURLConnection connectionWithRequest:[self configPostURLRequestWithMethod:method parameters:parameters] delegate:self];
}

/**
 *  发起POST同步带文件请求
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *  @param pictures   图片
 *  @param callback   回调方法
 */
- (void)sendPostAsynchronizeRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters fileData:( NSData*)fileData callback:(Callback)callback {
    
    // 发起请求
    NSError *error = nil;
    
    NSData *data =  [NSURLConnection sendSynchronousRequest:[self configPostRequestWithMethod:method parameters:parameters fileData:fileData] returningResponse:nil error:&error];
    if (error) {
        
        // 如果出错，就输出错误，并回调
        NSLog(@"request did failed with error message '%@'", [error localizedDescription]);
        callback(error, nil);
    } else {
        
        // JSON解析，回调
        NSMutableDictionary *object = [self JSONObjectWithData:data];
        callback(nil, object);
    }
}

/**
 *  配置GET请求
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *
 *  @return 配置完成的请求
 */
- (NSURLRequest *)configGetUrlRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters {
    
    // 因为GET的参数是拼接在URL地址后面的，所以将method参数copy为可变字符串
    NSMutableString *httpBodyString = [method mutableCopy];
    
    // GET请求的URL地址在参数前，需要加上?，表示参数列表开始
    //[httpBodyString appendString:@"?"];
    
    // 循环将参数拼接到URL后面
//    for (int i = 0; i<[parameters allKeys].count; i++) {
//        NSString *key = parameters[i];
//        if (i == 0) {
//            [httpBodyString appendFormat:@"?%@&%@", key, [parameters objectForKey:key]];
//        }else{
//            [httpBodyString appendFormat:@"&%@&%@", key, [parameters objectForKey:key]];
//        }
//    }
    int i = 0;
    for (NSString *key in parameters) {
        if (i == 0) {
            [httpBodyString appendFormat:@"?%@=%@", key, [parameters objectForKey:key]];
        }else{
            [httpBodyString appendFormat:@"&%@=%@", key, [parameters objectForKey:key]];
        }
        i++;
    }
    
    NSLog(@">>>>>>>>httpbodyString = %@",httpBodyString);
    httpBodyString = [httpBodyString  stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    // 将string转为URL
    NSURL *url = [NSURL URLWithString:httpBodyString];
    //通过url生成网络请求
    return [NSURLRequest requestWithURL:url];
}

/**
 *  配置POST请求
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *
 *  @return 配置完成的请求
 */
- (NSURLRequest *)configPostURLRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters {
    
    // POST请求的参数是放在httpbody中的，所以可以先将请求地址转为url
    NSURL *url = [NSURL URLWithString:method];
    // 需要不停地拼接参数，所以request需要是可变的
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    // 配置请求方法
    request.HTTPMethod = @"POST";
    // 请求超时时长
    request.timeoutInterval = 20;
    
//    [request addValue:@"application/x-www-form-urlencoded; charset=utf-8" forHTTPHeaderField:@"Content-Type"];
    [request addValue:@"application/json; charset=utf-8" forHTTPHeaderField:@"Content-Type"];
    //[request addValue:@"application/json;" forHTTPHeaderField:@"Content-Type"];
    //[request addValue:@"PHPSESSID=qbb0iujmgpj4amrop8601m9d56" forHTTPHeaderField:@"Cookie"]; charset=utf-8
    
    
    // 配置请求参数
    //NSString * httpBodyString = [self joinQueryWithDictionary:parameters];
    //NSData* jsonData = [NSJSONSerialization dataWithJSONObject:parameters options:NSJSONWritingPrettyPrinted error:nil];
    //NSString *jsonString = [[NSString alloc] initWithData:httpBodyString encoding:NSUTF8StringEncoding];
    //NSLog(@">>>>>>>  httpBodyString = %@",httpBodyString);
    // 将参数加在httpbody中
    //request.HTTPBody = [httpBodyString dataUsingEncoding:NSUTF8StringEncoding];
    NSLog(@"parameters = %@",parameters);
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:parameters options:NSJSONWritingPrettyPrinted error:nil];
    return request;
}


- (NSString *)joinQueryWithDictionary:(NSDictionary *)dictionary
{
    NSMutableString *result = [[NSMutableString alloc] init];
    for (NSArray *pair in [self flatten:dictionary]) {
        if (result.length) [result appendString:@"&"];
        [result appendString:pair[0]];
        [result appendString:@"/"];
        [result appendString:[self escape:[pair[1] description]]];
    }
    return result;
}

- (NSArray *)flatten:(NSDictionary *)dictionary
{
    NSMutableArray *result = [NSMutableArray arrayWithCapacity:dictionary.count];
    NSArray *keys = [dictionary.allKeys sortedArrayUsingSelector:@selector(compare:)];
    for (NSString *key in keys) {
        id value = [dictionary objectForKey:key];
        if ([value isKindOfClass:NSArray.class] || [value isKindOfClass:NSSet.class]) {
            NSString *k = [[self escape:key] stringByAppendingString:@"[]"];
            for (id v in value) {
                [result addObject:@[k, v]];
            }
        } else if ([value isKindOfClass:NSDictionary.class]) {
            for (NSString *k in value) {
                NSString *kk = [[self escape:key] stringByAppendingFormat:@"[%@]", [self escape:k]];
                [result addObject:@[kk, [value valueForKey:k]]];
            }
        } else {
            [result addObject:@[[self escape:key], value]];
        }
    }
    return result;
}

- (NSString *)escape:(NSString *)string
{
    return CFBridgingRelease(CFURLCreateStringByAddingPercentEscapes(NULL, (__bridge CFStringRef)string, NULL, CFSTR("*'();:@&=+$,/?!%#[]"), kCFStringEncodingUTF8));
}


/**
 *  配置POST带文件参数
 *
 *  @param method     网络请求地址
 *  @param parameters 参数
 *  @param pictures   图片参数
 *
 *  @return 配置完成的请求
 */
- (NSURLRequest *)configPostRequestWithMethod:(NSString *)method parameters:(NSDictionary *)parameters fileData:(NSData *)fileData {
    
    
    //根据url初始化request
    NSMutableURLRequest* request = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:method]
                                                           cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                                       timeoutInterval:20];
    NSString *boundary = @"wfWiEWrgEFA9A78512weF7106A";
    
    request.HTTPMethod = @"POST";
    request.allHTTPHeaderFields = @{
                                    @"Content-Type":[NSString stringWithFormat:@"multipart/form-data; boundary=%@",boundary]
                                    };
    
    //multipart/form-data格式按照构建上传数据
    NSMutableData *postData = [[NSMutableData alloc]init];
    for (NSString *key in parameters) {
        NSString *pair = [NSString stringWithFormat:@"--%@\r\nContent-Disposition: form-data; name=\"%@\"\r\n\r\n",boundary,key];
        [postData appendData:[pair dataUsingEncoding:NSUTF8StringEncoding]];
        
        id value = [parameters objectForKey:key];
        if ([value isKindOfClass:[NSString class]]) {
            [postData appendData:[value dataUsingEncoding:NSUTF8StringEncoding]];
        }else if ([value isKindOfClass:[NSData class]]){
            [postData appendData:value];
        }
        [postData appendData:[@"\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    //文件部分
    NSString *filename = @"filename.png";
    NSString *contentType = @"application/octet-stream";
    
//    NSString *filePair = [NSString stringWithFormat:@"--%@\r\nContent-Disposition: form-data; name=\"%@\"; filename=\"%@\";Content-Type=%@\r\n\r\n",boundary,@"myfile",filename,contentType];
    NSString *filePair = [NSString stringWithFormat:@"--%@\r\nContent-Disposition: form-data; name=\"%@\"; filename=\"%@\";Content-Type=%@\r\n\r\n",boundary,@"file",filename,contentType];
    [postData appendData:[filePair dataUsingEncoding:NSUTF8StringEncoding]];
    
    //[postData appendData:[@"测试文件数据" dataUsingEncoding:NSUTF8StringEncoding]];
    [postData appendData:fileData]; //加入文件的数据
    
    [postData appendData:[[NSString stringWithFormat:@"\r\n--%@--\r\n",boundary] dataUsingEncoding:NSUTF8StringEncoding]];
    request.HTTPBody = postData;
    [request setValue:[NSString stringWithFormat:@"%lu",(unsigned long)postData.length] forHTTPHeaderField:@"Content-Length"];
    
    return request;
}





/**
 *  JSON解析返回数据
 *
 *  @param data 返回的数据
 *
 *  @return 解析为JSON对象
 */
- (id)JSONObjectWithData:(NSData *)data {
    
    // 如果没有数据返回，则直接不解析
    if (data.length == 0) {
        
        return nil;
    }
    
    // 初始化解析错误
    NSError *error = nil;
    
    // JSON解析
    //id object = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableLeaves error:&error];
    //return object;
    NSString *dataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    NSData *jsonData = [dataString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data
                                                        options:NSJSONReadingMutableContainers
                                                          error:&err];
    return dic;
}

/**
 *  接收到数据时的代理
 *
 *  @param connection 网络连接
 *  @param data       接收到的数据
 */
- (void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data {
    
    if (!_responseData) {
        
        _responseData = [[NSMutableData alloc] init];
    }
    
    NSString *dataString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    //NSLog(@" >>>>>>>>>>>>>>>> 数据 = %@",dataString);
    //NSLog(@"333");
    // 在数据量较大时，会多次走这个方法，接收数据，需要将每次接收到的数据拼接起来
    [_responseData appendData:data];
}

/**
 *  请求完成代理
 *
 *  @param connection 网络连接
 */
- (void)connectionDidFinishLoading:(NSURLConnection *)connection {
    
    
    // 关闭网络连接
    [connection cancel];
    
    // JSON解析
    id object = [self JSONObjectWithData:_responseData];
    
    // 将接收数据的参数赋空，用于下次请求继续接收新的数据
    _responseData.length = 0;
    
    // 如果有回调方法，则走回调方法
    if (_callback) {
        
        _callback(nil, object);
    }
    // 释放回调方法
    self.callback = nil;
}

/**
 *  请求出错代理
 *
 *  @param connection 网络连接
 *  @param error      错误
 */
- (void)connection:(NSURLConnection *)connection didFailWithError:(NSError *)error {
    
    // 关闭网络连接
    [connection cancel];
    
    // 如果有回调方法，则走回调方法
    if (_callback) {
        
        _callback(error, nil);
    }
    // 释放回调方法
    self.callback = nil;
}


@end

