//
//  QQShareManager.h
//  DLXK
//
//  Created by dlxk on 2021/9/30.
//

#import <Foundation/Foundation.h>

#import <TencentOpenAPI/QQApiInterface.h>
#import <TencentOpenAPI/QQApiInterfaceObject.h>
NS_ASSUME_NONNULL_BEGIN

@interface QQShareManager : NSObject
//QQShareManager 是腾讯QQ和分享管理类

+ (id)shareInstance;

+ (BOOL)handleOpenQQURL:(NSURL *)url;

+ (void)handleQQShareWith:(QQBaseReq *)req; // QQ好友

+ (void)handleQQZoneShareWith:(QQBaseReq *)req; // 动态
@end

NS_ASSUME_NONNULL_END
