//
//  QQShareManager.m
//  DLXK
//
//  Created by dlxk on 2021/9/30.
//

#import "QQShareManager.h"
#import <TencentOpenAPI/QQApiInterface.h>
#import <TencentOpenAPI/QQApiInterfaceObject.h>

@interface QQShareManager()<QQApiInterfaceDelegate>

@end
@implementation QQShareManager

+ (id)shareInstance {
    static QQShareManager *qqShareInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        qqShareInstance = [[QQShareManager alloc] init];
    });
    return qqShareInstance;
}

+ (BOOL)handleOpenQQURL:(NSURL *)url {
    return [QQApiInterface handleOpenURL:url delegate:[QQShareManager shareInstance]];
}

+ (void)handleQQShareWith:(QQBaseReq *)req {
    [QQApiInterface sendReq:req];
}

+ (void)handleQQZoneShareWith:(QQBaseReq *)req {
    [QQApiInterface SendReqToQZone:req];
}

#pragma mark - QQ分享回调

- (void)onResp:(QQBaseResp *)resp {
    if ([resp isKindOfClass:[SendMessageToQQResp class]]) {
        SendMessageToQQResp *response = (SendMessageToQQResp *)resp;;
        if ([response.result isEqualToString:@"0"]) {
            [MBProgressHUD an_showMessage:Localized(@"分享成功", nil) toView:nil];
        } else {
            [MBProgressHUD an_showMessage:Localized(@"分享失败", nil) toView:nil];
        }
    }
}

- (void)isOnlineResponse:(NSDictionary *)response {
    //
}


- (void)onReq:(QQBaseReq *)req {
    //
}

@end
