//
//  AppDelegate.m
//  DLXK
//
//  Created by dlxk on 2021/5/19.
//

#import "AppDelegate.h"
#import "TabBarViewController.h"
#import "GuideViewController.h"
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "RealmManager.h"
#import "AFNetworkActivityIndicatorManager.h"
//#import <Bugly/Bugly.h>
#import "UITabBar+badge.h"

#import <UserNotifications/UserNotifications.h>
#import <FBSDKCoreKit/FBSDKCoreKit.h>

#import "WXApi.h"
#import "WXApiManager.h"
#import "WeiboSDK.h"

#import "WebSocketManager.h"
#import "UITabBar+badge.h"

#import "ListenBookMainViewController.h"
#import "ZYHBookReadViewController.h"
#import "ZYHReadBookContentViewController.h"
#import "RedSquareMainViewController.h"
#import "RedEnvelopePopView.h"

#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <AdSupport/AdSupport.h>

#ifdef NSFoundationVersionNumber_iOS_9_x_Max

#endif

@import Firebase;
@import GoogleMobileAds;
@interface AppDelegate ()<UNUserNotificationCenterDelegate,TencentSessionDelegate,WXApiDelegate,WeiboSDKDelegate,WebSocketManagerDelegate>

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application openURL:(NSURL *)url options:(nonnull NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options {
    if ([url.absoluteString containsString:@"ZJZS-HB?Id="]) {//红包
        NSString *profileID = [url query];
        TabBarViewController * NewTab = [[TabBarViewController alloc] init];
        NewTab.selectedIndex = 0;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
        NSArray *array = [profileID componentsSeparatedByString:@"="]; //从字符,中分隔成2个元素的数组
        if (array.count>0) {
            NSDictionary * MessDic = @{@"bid":[NSString stringWithFormat:@"%@",array[array.count-1]]};
            NSMutableDictionary *parm = [[NSMutableDictionary alloc]initWithDictionary:MessDic];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName:@"PushHomeOpenHB" object:parm];
            });
        }
    }
    if ([url.absoluteString containsString:@"ZJZS-GRZX?Id="]) {//个人中心
        NSString *profileID = [url query];
        TabBarViewController * NewTab = [[TabBarViewController alloc] init];
        NewTab.selectedIndex = 0;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
        NSArray *array = [profileID componentsSeparatedByString:@"="]; //从字符,中分隔成2个元素的数组
        if (array.count>0) {
            NSDictionary * MessDic = @{@"bid":[NSString stringWithFormat:@"%@",array[array.count-1]]};
            NSMutableDictionary *parm = [[NSMutableDictionary alloc]initWithDictionary:MessDic];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName:@"PushHomeOpenUserInfo" object:parm];
            });
        }
    }
    if ([url.absoluteString containsString:@"ZJZS-BookDetails?Id="]) {//书籍详情
        NSString *profileID = [url query];
        TabBarViewController * NewTab = [[TabBarViewController alloc] init];
        NewTab.selectedIndex = 0;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
        NSArray *array = [profileID componentsSeparatedByString:@"="]; //从字符,中分隔成2个元素的数组
        if (array.count>0) {
            NSDictionary * MessDic = @{@"bid":[NSString stringWithFormat:@"%@",array[array.count-1]]};
            NSMutableDictionary *parm = [[NSMutableDictionary alloc]initWithDictionary:MessDic];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName:@"PushHomeOpenBookDetails" object:parm];
            });
        }
    }
    if ([url.absoluteString containsString:@"dlxk.com?bid="]) {
        // Pull the profile ID number found in the query string.
        NSString *profileID = [url query];

        TabBarViewController * NewTab = [[TabBarViewController alloc] init];
        NewTab.selectedIndex = 1;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
        
        NSArray *array = [profileID componentsSeparatedByString:@"="]; //从字符,中分隔成2个元素的数组
        if (array.count>0) {
            NSDictionary * MessDic = @{@"bid":[NSString stringWithFormat:@"%@",array[array.count-1]]};
            NSMutableDictionary *parm = [[NSMutableDictionary alloc]initWithDictionary:MessDic];

            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                
                [[NSNotificationCenter defaultCenter] postNotificationName:@"PushOpenBook" object:parm];
            });
        }
    }
    [[FBSDKApplicationDelegate sharedInstance] application:application openURL:url options:options];
    [WeiboSDK handleOpenURL:url delegate:self];
    // QQ登录
    if ([TencentOAuth CanHandleOpenURL:url]) {
        [TencentOAuth HandleOpenURL:url];
    }
    if ([options[@"UIApplicationOpenURLOptionsSourceApplicationKey"] isEqualToString:@"com.tencent.xin"]) {
        [WXApi handleOpenURL:url delegate:[WXApiManager sharedManager]];
    }
    // 微信登录
    if ([url.host isEqualToString:@"oauth"]) {
        [WXApi handleOpenURL:url delegate:[WXApiManager sharedManager]];
    }
    // 微信分享 && [url.scheme isEqualToString:WeChatAppKey]
    if ([url.host isEqualToString:@"platformId=wechat"]) {
        [WXApi handleOpenURL:url delegate:[WXApiManager sharedManager]];
    }
    // QQ分享
    if ([url.host isEqualToString:@"response_from_qq"]) {
        [QQShareManager handleOpenQQURL:url];
    }
    return YES;
}

- (BOOL)application:(UIApplication *)application continueUserActivity:(NSUserActivity *)userActivity restorationHandler:(void(^)(NSArray<id<UIUserActivityRestoring>> * __nullable restorableObjects))restorationHandler
{
//    [TencentOAuth HandleUniversalLink:userActivity];
    return [WXApi handleOpenUniversalLink:userActivity delegate:[WXApiManager sharedManager]];
}

    
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
    
    [[AFNetworkActivityIndicatorManager sharedManager] setEnabled:YES];
    
//    [Bugly startWithAppId:@"b42560cb04"];
    [FIRApp configure];
    [[GADMobileAds sharedInstance] startWithCompletionHandler:nil];
    
    [[FBSDKApplicationDelegate sharedInstance] application:application didFinishLaunchingWithOptions:launchOptions];
//    FBSDKSettings.sharedSettings.advertiserTrackingEnabled = NO;
    
    _ApptencentOAth = [[TencentOAuth alloc] initWithAppId:@"1111060762" andDelegate:self];
//    _tencentOAth = [[TencentOAuth alloc] initWithAppId:@"1111060762" enableUniveralLink:YES universalLink:nil delegate:self];

    [WXApi registerApp:@"wx60c873bff77a5c99" universalLink:@"https://api.dlxk.com/dlxkapple/"];
    
    if (@available(iOS 13.0, *)) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;//黑色
    } else {
        // Fallback on earlier versions
    }
    
    //右上角数字
    [application setApplicationIconBadgeNumber:0];
    // 如果是调试模式 就打开这个
    [WeiboSDK enableDebugMode:YES];
    [WeiboSDK registerApp:@"572707394" universalLink:@"https://api.dlxk.com/dlxkapple/"];
    
    [[TXCommonHandler sharedInstance]  setAuthSDKInfo:@"pS7QyehWZw7711w8m5OLlye9bEajYDPyAWe3utj+LLz9xiUcA1OlMuf04uB2OnkCoTrP6ndGoqgw/e96mlIFoP0ndBC/Sst3/f7fVkX2fcgnlEBtPAZS2BytCoE89Yh8FO9F50lgC/Vgo4UBppOqe9nCoU4SFEIeRswDid8wrKEvCaug1Qts2Ddp76vXa6VSlUIy+3MjZO+2qU/J+SoorFATK54NOhwJmC0Cq0ltJUFOyxQWN0ze9oZcuOVoLby/"complete:^(NSDictionary * _Nonnull resultDic) {
        NSLog(@"设置秘钥结果：%@", resultDic);
    }];
    
    // 配置realm
    [RealmManager configRealm];
    
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.backgroundColor = [UIColor whiteColor];
    if ([UserDefaults boolForKey:kGuidesShowKey]) {
        self.window.rootViewController = [[TabBarViewController alloc] init];
    } else {
        [UserDefaults setBool:YES forKey:kGuidesShowKey];
        [UserDefaults synchronize];
        RLMResults<BookChapterDBRLMObject *> *BookChapters = [BookChapterDBRLMObject allObjects];
        RealmManager *manager = [[RealmManager alloc] init];
        [manager deleteObjects:BookChapters];
        self.window.rootViewController = [[TabBarViewController alloc] init];
        
//        GuideViewController *GuideVc = [[GuideViewController alloc] init];
//        NavigationViewController *nav = [[NavigationViewController alloc] initWithRootViewController:GuideVc];
//        nav.modalPresentationStyle = UIModalPresentationFullScreen;
//        self.window.rootViewController = nav;
    }
   
    [self.window makeKeyAndVisible];
    
    // 初始化全局播放按钮
    [self initPlayBtn];
    // 初始化播放器
    [kWYPlayerVC initialData];
    
    [UITextField appearance].tintColor = UIColorFromRGB(0xFF6473);
    [UITextView appearance].tintColor = UIColorFromRGB(0xFF6473);
    
    // 设置全局键盘
    [self setKeyboardSettings];
    
    
    
    // 请求个人信息
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length > 0) {
        [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
//            UserModel *model = json;
            UserModel *model = [UserModel mj_objectWithKeyValues:json];
            if (model.uid.length > 0) {
                [[NSNotificationCenter defaultCenter] postNotificationName:@"UserinfoRefreshNotification" object:nil];
                [self setCacheUserData];
            } else {
                
            }
        } failure:^(NSError * _Nonnull error) {
            
        }];
        [self JianLiWebSocket];
    }
    self.oldStatusBarHeight = StatusBarHeight;
    [HttpTools regisiterAllFont];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playStatusChanged:) name:@"playStateChangeNotification" object:nil];

    return YES;
}

#pragma mark -- WeiboSDKDelegate
- (void)didReceiveWeiboResponse:(WBBaseResponse *)response {
    if ([response isKindOfClass:WBSendMessageToWeiboResponse.class])
    {
        if (response.statusCode == 0) {
            [MBProgressHUD an_showMessage:Localized(@"新浪微博分享成功", nil) toView:nil];
        }
        else {
            [MBProgressHUD an_showMessage:Localized(@"新浪微博分享失败", nil) toView:nil];
        }
    }
    else if ([response isKindOfClass:WBAuthorizeResponse.class]){
        if (response.statusCode == 0) {
            [MBProgressHUD an_showMessage:Localized(@"新浪微博授权成功", nil) toView:nil];
        }
        else {
            [MBProgressHUD an_showMessage:Localized(@"新浪微博授权失败", nil) toView:nil];
        }
    }
    
}

- (void)didReceiveWeiboRequest:(WBBaseRequest *)request {
    
}

- (void)setKeyboardSettings {
    IQKeyboardManager *keyboardManager = [IQKeyboardManager sharedManager]; // 获取类库的单例变量
    keyboardManager.enable = YES; // 控制整个功能是否启用
    keyboardManager.shouldResignOnTouchOutside = YES; // 控制点击背景是否收起键盘
    keyboardManager.shouldToolbarUsesTextFieldTintColor = YES; // 控制键盘上的工具条文字颜色是否用户自定义
    keyboardManager.toolbarManageBehaviour = IQAutoToolbarBySubviews; // 有多个输入框时，可以通过点击Toolbar 上的“前一个”“后一个”按钮来实现移动到不同的输入框
    keyboardManager.enableAutoToolbar = YES; // 控制是否显示键盘上的工具条
    keyboardManager.shouldShowToolbarPlaceholder = YES; // 是否显示占位文字
    keyboardManager.placeholderFont = kFont(15); // 设置占位文字的字体
    keyboardManager.keyboardDistanceFromTextField = 10.0f; // 输入框距离键盘
}

- (void)setCacheUserData {
    NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
    if (userJsonStr.length > 0) {
        UserModel *model = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
        [[UserModel sharedUserModel] setDataWithModel:model];
    }
}
#pragma mark -- WebSocket
- (void)JianLiWebSocket{
    if ([WebSocketManager shared].connectType != WebSocketConnect) {
        [[WebSocketManager shared] connectServer];
        [WebSocketManager shared].delegate = self;
    }
}

- (void)webSocketManagerDidReceiveMessageWithString:(NSString *)string{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"PushWebSocketXiaoxi" object:string];
    
    NSData *jsonData = [string dataUsingEncoding:NSUTF8StringEncoding];
    NSError *error;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
    NSLog(@"%@",dic);
    if (error) {
      //解析出错
    }else{
        if ([dic[@"type"] isEqualToString:@"detail"]) {
            [[UIApplication sharedApplication].delegate.window.rootViewController.tabBarController.tabBar showBadgeOnItemIndex:3];
        }
        if ([dic[@"type"] isEqualToString:@"hongbao"]) {
            if ([[self getCurrentVC] isKindOfClass:[ZYHBookReadViewController class]]||[[self getCurrentVC] isKindOfClass:[ZYHReadBookContentViewController class]]) {
                RedEnvelopePopView * HBView = [[RedEnvelopePopView alloc]initWithType:@"Right" AndHBDic:dic];
                HBView.backgroundColor = [UIColor clearColor];
                [self.window addSubview:HBView];
                
                [HBView mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.window).offset(LL_StatusBarAndNavigationBarHeight);
                    make.right.equalTo(self.window);
                    make.width.mas_equalTo(88);
                    make.height.mas_equalTo(80.0f);
                }];
            }else if ([[self getCurrentVC] isKindOfClass:[RedSquareMainViewController class]]) {
                [[NSNotificationCenter defaultCenter] postNotificationName:@"PushHBListRefresh" object:string];
            }else{
                RedEnvelopePopView * HBView = [[RedEnvelopePopView alloc]initWithType:@"Bottom" AndHBDic:dic];
                [self.window addSubview:HBView];
                
                [HBView mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.bottom.equalTo(self.window).offset(0-18-kTabBarHeight);
                    make.left.equalTo(self.window).offset(16);
                    make.width.mas_equalTo(LL_ScreenWidth-32);
                    make.height.mas_equalTo(70.0f);
                }];
            }
        }
    }
}

//获取当前屏幕显示的viewcontroller
- (UIViewController *)getCurrentVC
{
    UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;

    UIViewController *currentVC = [self getCurrentVCFrom:rootViewController];

    return currentVC;
}

- (UIViewController *)getCurrentVCFrom:(UIViewController *)rootVC
{
    UIViewController *currentVC;
    if ([rootVC presentedViewController]) {
        // 视图是被presented出来的
        rootVC = [rootVC presentedViewController];
    }
    if ([rootVC isKindOfClass:[UITabBarController class]]) {
        // 根视图为UITabBarController
        currentVC = [self getCurrentVCFrom:[(UITabBarController *)rootVC selectedViewController]];
    } else if ([rootVC isKindOfClass:[UINavigationController class]]){
        // 根视图为UINavigationController
        currentVC = [self getCurrentVCFrom:[(UINavigationController *)rootVC visibleViewController]];
    }
    else {
        // 根视图为非导航类
        currentVC = rootVC;
    }
    return currentVC;
}

#pragma mark -- ListenBook
- (void)initPlayBtn {
    [self.window addSubview:self.ListenPopView];
    
    [self.ListenPopView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.window).offset(-166);
        make.left.equalTo(self.window).offset(16);
        make.width.mas_equalTo(128.0f);
        make.height.mas_equalTo(48.0f);
    }];
}

- (UIView *)ListenPopView {
    if (!_ListenPopView) {
        _ListenPopView = [[UIView alloc] initWithFrame:CGRectMake(16, screenHeight-166-48, 128, 48)];
        _ListenPopView.layer.cornerRadius = 24;
        _ListenPopView.layer.masksToBounds = YES;
        _ListenPopView.layer.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1400].CGColor;

        // blur
        UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight];
        UIVisualEffectView *visualView = [[UIVisualEffectView alloc]initWithEffect:blurEffect];
        visualView.frame = CGRectMake(0,0,128,48);
        [_ListenPopView addSubview:visualView];
        
        _ListenPopView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(BackListenBookView)];
        [_ListenPopView addGestureRecognizer:tap];
        
        _PopBookCoverImgV = [[RotatingImageView alloc]init];
        _PopBookCoverImgV.frame = CGRectMake(2, 2, 44, 44);
        _PopBookCoverImgV.layer.cornerRadius = 22;
        _PopBookCoverImgV.layer.masksToBounds = YES;
        _PopBookCoverImgV.userInteractionEnabled = YES;
        [_ListenPopView addSubview:_PopBookCoverImgV];
        
        _playBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _playBtn.frame = CGRectMake(54, 0, 38, 48);
        [_playBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_play"] forState:UIControlStateNormal];
        [_playBtn addTarget:self action:@selector(topbarPlayBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        [_ListenPopView addSubview:_playBtn];
        
        _PopCloseBtn = [[UIButton alloc]init];
        _PopCloseBtn.frame = CGRectMake(92, 0, 30, 48);
        [_PopCloseBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_Close"] forState:UIControlStateNormal];
        [_PopCloseBtn addTarget:self action:@selector(PopViewClose) forControlEvents:UIControlEventTouchUpInside];
        [_ListenPopView addSubview:_PopCloseBtn];
    }
    return _ListenPopView;
}

- (void)BackListenBookView{
//    UIViewController *vc = [GKWYMusicTool visibleViewController];
//    [vc.navigationController.childViewControllers enumerateObjectsUsingBlock:^(__kindof UIViewController * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        if ([obj isKindOfClass:[ListenBookMainViewController class]]) {
//            [obj removeFromParentViewController];
//        }
//    }];
//    [[GKWYMusicTool visibleViewController].navigationController pushViewController:kWYPlayerVC animated:YES];
    NavigationViewController *nav = [[NavigationViewController alloc] initWithRootViewController:kWYPlayerVC];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [[GKWYMusicTool visibleViewController] presentViewController:nav animated:YES completion:nil];
}

- (void)topbarPlayBtnClick:(id)sender {
    if (!kWYPlayerVC.isPlaying) {
        [kWYPlayerVC playMusic];
        [self.playBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_Stop"] forState:UIControlStateNormal];
        [self.PopBookCoverImgV resumeRotate];
    }else{
        [kWYPlayerVC pauseMusic];
        [self.playBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_play"] forState:UIControlStateNormal];
        [self.PopBookCoverImgV stopRotating];
    }
}

- (void)PopViewClose{
    [GKWYMusicTool hidePlayBtn];
    [kWYPlayerVC stopMusic];
}

- (void)playStatusChanged:(NSNotification *)notify {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (kWYPlayerVC.isPlaying) {
            [self.playBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_Stop"] forState:UIControlStateNormal];
            [self.PopBookCoverImgV resumeRotate];
        }else {
            [self.playBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_play"] forState:UIControlStateNormal];
            [self.PopBookCoverImgV stopRotating];
        }
    });
}


- (void)applicationWillResignActive:(UIApplication *)application {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    NSLog(@"当电话过来了 App从活动状态转移到非活动状态时");
}


- (void)applicationDidEnterBackground:(UIApplication *)application {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    NSLog(@"App进入后台");
//    [application setApplicationIconBadgeNumber:0];
}


- (void)applicationWillEnterForeground:(UIApplication *)application {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    NSLog(@"App进入前台");
}


- (void)applicationDidBecomeActive:(UIApplication *)application {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    NSLog(@"App已经变成活跃状态");
    /// 弹出广告追踪权限弹框
//    if (@available(iOS 14, *)) {
//            // iOS14及以上版本需要先请求权限
//            [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
//                // 获取到权限后，依然使用老方法获取idfa
//                switch (status) {
//                    case ATTrackingManagerAuthorizationStatusNotDetermined:
//                        NSLog(@"申请tracking权限，用户为做选择或未弹窗");
//                        break;
//                    case ATTrackingManagerAuthorizationStatusRestricted:
//                        NSLog(@"申请tracking权限，用户为做选择或未弹窗");
//                        break;
//                    case ATTrackingManagerAuthorizationStatusDenied:
//                        NSLog(@"申请tracking权限，用户拒绝");
//                        break;
//                    case ATTrackingManagerAuthorizationStatusAuthorized:
//                        NSLog(@"用户允许广告追踪");
//                        break;
//                }
//            }];
//        }else{
//            // iOS14以下版本依然使用老方法
//            // 判断在设置-隐私里用户是否打开了广告跟踪
//            if ([[ASIdentifierManager sharedManager] isAdvertisingTrackingEnabled]) {
//                NSString *idfa = [[ASIdentifierManager sharedManager].advertisingIdentifier UUIDString];
//                NSLog(@"用户允许广告追踪 idfa:%@",idfa);
//            } else {
//                NSLog(@"用户限制了广告追踪");
//            }
//        }
    
    [application setApplicationIconBadgeNumber:0];
    if ([WebSocketManager shared].connectType == WebSocketDisconnect) {
        [[WebSocketManager shared] connectServer];
    }
}


- (void)applicationWillTerminate:(UIApplication *)application {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    NSLog(@"App被杀死了");
}

+(CGFloat)getStatusHeight{
    
    AppDelegate *appdelegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    
    return appdelegate.oldStatusBarHeight;
}

- (BOOL)application:(UIApplication *)application willFinishLaunchingWithOptions:(NSDictionary<UIApplicationLaunchOptionsKey,id> *)launchOptions{

    UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
    center.delegate = self;//设置该代理对象尽量在willFinishLaunchingWithOptions方法中，设置太晚可能无法及时处理通知消息
    UNAuthorizationOptions options = UNAuthorizationOptionBadge + UNAuthorizationOptionAlert + UNAuthorizationOptionSound;
    //请求指定推送设置的权限
    [center requestAuthorizationWithOptions:options completionHandler:^(BOOL granted, NSError * _Nullable error) {
        NSLog(@"granted:%@, error:%@", @(granted), error);
        //获得权限后注册远程推送通知
        if (granted) {
            // 点击允许
            NSLog(@"注册成功");
            dispatch_async(dispatch_get_main_queue(), ^{
                [[UIApplication sharedApplication] registerForRemoteNotifications];
            });
            [center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings * _Nonnull settings) {
                NSLog(@"%@", settings);
            }];
        } else {
            // 点击不允许
            NSLog(@"注册失败");
        }
    }];

    return YES;
}

- (NSString *)stringFromData:(NSData *)data {
    Byte *bytes = (Byte *)[data bytes];
    NSString *string = @"";
    for (NSInteger i = 0; i<data.length; i++) {
        NSString *newHexStr = [NSString stringWithFormat:@"%x", bytes[i] & 0xff]; //16进制数
        newHexStr = [newHexStr uppercaseString];
        if ([newHexStr length] == 1) {
            newHexStr = [NSString stringWithFormat:@"0%@",newHexStr];
        }
        string = [string stringByAppendingString:newHexStr];
    }
    return string;
}


- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken
{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {

    }else{
        NSString *string = [self stringFromData:deviceToken];
        NSLog(@"iOS8以后 远程推送注册完成，token：%@", deviceToken);
        [UserDefaults setObject:string forKey:kPushToken];
        [UserDefaults synchronize];
        [HttpTools PushIosWithParams:@{@"tk":string} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {

            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
        }];
    }

   //TODO: 将token上传到自己的推送服务器上
}

- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(NSError *)error
{
   NSLog(@"iOS8以后 远程推送注册失败，error：%@", error);
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler
API_AVAILABLE(ios(10.0)){
    NSLog(@"iOS10 App位于前台时，接收到本地、远程推送时的处理");

    // 收到推送的请求
//    NSDictionary * userInfo = notification.request.content.userInfo;
//    UNNotificationRequest *request = notification.request;
//    UNNotificationContent *content = request.content; // 收到推送的消息内容
//    NSNumber *badge = content.badge;  // 推送消息的角标
//    NSString *body = content.body;    // 推送消息体
//    UNNotificationSound *sound = content.sound;  // 推送消息的声音
//    NSString *subtitle = content.subtitle;  // 推送消息的副标题
//    NSString *title = content.title;  // 推送消息的标题

    if ([notification.request.trigger isKindOfClass:[UNPushNotificationTrigger class]]) {
        //远程推送
    }else {
        //本地推送
    }

    UNNotificationPresentationOptions options = UNNotificationPresentationOptionAlert + UNNotificationPresentationOptionBadge + UNNotificationPresentationOptionSound;
    completionHandler(options);
    // 需要执行这个方法，选择是否提醒用户，有Badge、Sound、Alert三种类型可以设置
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void (^)(void))completionHandler
API_AVAILABLE(ios(10.0)){
    NSLog(@"iOS10 点击推送消息时处理推送消息");
    NSDictionary * userInfo = response.notification.request.content.userInfo;
//    UNNotificationRequest *request = response.notification.request; // 收到推送的请求
//    UNNotificationContent *content = request.content; // 收到推送的消息内容
//    NSNumber *badge = content.badge;  // 推送消息的角标
//    NSString *body = content.body;    // 推送消息体
//    UNNotificationSound *sound = content.sound;  // 推送消息的声音
//    NSString *subtitle = content.subtitle;  // 推送消息的副标题
//    NSString *title = content.title;  // 推送消息的标题

    if ([response.notification.request.trigger isKindOfClass:[UNPushNotificationTrigger class]]) {//远程推送
        NSDictionary * MessDic = userInfo[@"aps"];
        
        NSArray * KeyArr = [MessDic allKeys];
        if ([KeyArr containsObject:@"bid"]) {
            TabBarViewController * NewTab = [[TabBarViewController alloc] init];
            NewTab.selectedIndex = 1;
            [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
           
            NSMutableDictionary *parm = [[NSMutableDictionary alloc]initWithDictionary:MessDic];

            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                
                [[NSNotificationCenter defaultCenter] postNotificationName:@"PushOpenBook" object:parm];
            });
        }else if([KeyArr containsObject:@"type"]){
            if ([MessDic[@"type"] intValue]==3) {
                
                TabBarViewController * NewTab = [[TabBarViewController alloc] init];
                NewTab.selectedIndex = 3;
                [NewTab.tabBar showBadgeOnItemIndex:3];
                [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"PushOpenXiaoxi" object:nil];
                });
            }
        }else{
            TabBarViewController * NewTab = [[TabBarViewController alloc] init];
            NewTab.selectedIndex = 1;
            [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
            
        }
    }else {//本地推送
        
    }

    completionHandler();
}


- (void)tencentDidLogin {
    
}

- (void)tencentDidNotLogin:(BOOL)cancelled {
    
}

- (void)tencentDidNotNetWork {
    
}

@end
