//
//  AccountsAndSecurityViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/23.
//

#import "AccountsAndSecurityViewController.h"

#import "ForgetPasswordViewController.h"
#import "EmailForgetPasswordViewController.h"

#import "NewBindMobileViewController.h"

#import "AccountsSecurityTableViewCell.h"

#import <AuthenticationServices/AuthenticationServices.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <TencentOpenAPI/TencentOAuth.h>

#import "WXApiManager.h"
#import "WebSocketManager.h"
@interface AccountsAndSecurityViewController ()<ASAuthorizationControllerDelegate,ASAuthorizationControllerPresentationContextProviding,TencentSessionDelegate,WXApiManagerDelegate,WXApiDelegate,UITableViewDelegate,UITableViewDataSource>
{
    TencentOAuth *_tencentOAth;
}
@property (nonatomic, strong) UITableView *MainTableView;

@property (nonatomic, strong) UIButton *tcbtn;

@property (nonatomic, strong) NSMutableArray *MainArr;

@end

@implementation AccountsAndSecurityViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
    self.navigationItem.title = Localized(@"账户与安全", nil);
    self.MainArr = [[NSMutableArray alloc]init];
    NSMutableArray * WeiBangArr = [[NSMutableArray alloc]init];
    NSMutableArray * BangDingArr = [[NSMutableArray alloc]init];
    if ([WXApi isWXAppInstalled]) {
        if (![[UserModel sharedUserModel].wx isEqualToString:@"0"]) {
            [WeiBangArr addObject:@"WX"];
        }else{
            [BangDingArr addObject:@"WX"];
        }
    }
    if (![[UserModel sharedUserModel].qq isEqualToString:@"0"]) {
        [WeiBangArr addObject:@"QQ"];
    }else{
        [BangDingArr addObject:@"QQ"];
    }
    if (![[UserModel sharedUserModel].mobile isEqualToString:@"0"]) {
        [WeiBangArr addObject:@"Phone"];
    }else{
        [BangDingArr addObject:@"Phone"];
    }
    if (![[UserModel sharedUserModel].facebook isEqualToString:@"0"]) {
        [WeiBangArr addObject:@"FB"];
    }else{
        [BangDingArr addObject:@"FB"];
    }
    if (![[UserModel sharedUserModel].apple isEqualToString:@"0"]) {
        [WeiBangArr addObject:@"Apple"];
    }else{
        [BangDingArr addObject:@"Apple"];
    }
    if (![[UserModel sharedUserModel].email isEqualToString:@""]) {
        [WeiBangArr addObject:@"Email"];
    }else{
        [BangDingArr addObject:@"Email"];
    }
    [self.MainArr addObjectsFromArray:BangDingArr];
    [self.MainArr addObjectsFromArray:WeiBangArr];
    [self.MainArr addObject:@"MM"];
    [self.MainTableView reloadData];
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F4F4F5");
    [self.view addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    UIView * FootView = [[UIView alloc]init];
    FootView.backgroundColor  = HexStringColor(@"#FFFFFF");
    FootView.frame = CGRectMake(0, 0, LL_ScreenWidth, 64);
    
    UIView * FoLineView = [[UIView alloc]init];
    FoLineView.backgroundColor  = HexStringColor(@"#F4F4F5");
    FoLineView.frame = CGRectMake(0, 0, LL_ScreenWidth, 6);
    [FootView addSubview:FoLineView];
    
    UIButton * ZXBtn = [[UIButton alloc]init];
    [ZXBtn setTitle:Localized(@"注销账号", nil) forState:UIControlStateNormal];
    [ZXBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
    ZXBtn.titleLabel.font = kFont(16);
    ZXBtn.frame = CGRectMake(0, 6, LL_ScreenWidth, 58);
    [ZXBtn addTarget:self action:@selector(ClickZXBtn) forControlEvents:UIControlEventTouchUpInside];
    [FootView addSubview:ZXBtn];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#111111");
        self.MainTableView.backgroundColor = HexStringColor(@"#111111");
        FootView.backgroundColor  = HexStringColor(@"#1F1F1F");
        FoLineView.backgroundColor = HexStringColor(@"#111111");
        [ZXBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    }
    self.MainTableView.tableFooterView = FootView;
    [WXApiManager sharedManager].delegate = self;
}


#pragma mark tableview
//返回列表分组数，默认为1
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.MainArr.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == self.MainArr.count-1) {
        return 87;
    }else{
        return 88;
    }
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}

- (nullable UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    UIView *view = [[UIView alloc]init];
    view.backgroundColor = [UIColor whiteColor];

    return view;
}

-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    AccountsSecurityTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[AccountsSecurityTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.CellTypeStr = [NSString stringWithFormat:@"%@",self.MainArr[indexPath.row]];
    

    return cell;
}

#pragma mark 跳转

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if ([[UserModel sharedUserModel].mobile isEqualToString:@"0"]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:Localized(@"请先绑定手机号", nil) preferredStyle:UIAlertControllerStyleAlert];
            
            [alertController addAction:[UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
                
            }]];
            
            [alertController addAction:[UIAlertAction actionWithTitle:Localized(@"去绑定", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
                NewBindMobileViewController *modifyVc = [[NewBindMobileViewController alloc] init];
                [self.navigationController pushViewController:modifyVc animated:YES];
            }]];
            UIViewController *topRootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
            while (topRootViewController.presentedViewController)
            {
                topRootViewController = topRootViewController.presentedViewController;
            }
            [topRootViewController presentViewController:alertController animated:YES completion:nil];
        });
        return;
    }
    
    NSString *CellTypeStr = [NSString stringWithFormat:@"%@",self.MainArr[indexPath.row]];
    if ([CellTypeStr isEqualToString:@"WX"]) {
        if ([[UserModel sharedUserModel].wx isEqualToString:@"0"]) {
            [self BDWX];
        }else{
            [self JBWX];
        }
    }else if ([CellTypeStr isEqualToString:@"QQ"]) {
        if ([[UserModel sharedUserModel].qq isEqualToString:@"0"]) {
            [self BDQQ];
        }else{
            [self JBQQ];
        }
    }else if ([CellTypeStr isEqualToString:@"Phone"]) {
        NewBindMobileViewController *modifyVc = [[NewBindMobileViewController alloc] init];
        [self.navigationController pushViewController:modifyVc animated:YES];
    }else if ([CellTypeStr isEqualToString:@"FB"]) {
        if ([[UserModel sharedUserModel].facebook isEqualToString:@"0"]) {
            [self BDFB];
        }else{
            [self JBFB];
        }
    }else if ([CellTypeStr isEqualToString:@"Apple"]) {
        if ([[UserModel sharedUserModel].apple isEqualToString:@"0"]) {
            [self BDPG];
        }else{
            [self JBPG];
        }
    }else if ([CellTypeStr isEqualToString:@"MM"]) {
        ForgetPasswordViewController *forgetVc = [[ForgetPasswordViewController alloc] init];
        forgetVc.ChangeType = @"Forget";
        [self.navigationController pushViewController:forgetVc animated:YES];
    }else if ([CellTypeStr isEqualToString:@"Email"]) {
        EmailForgetPasswordViewController *modifyVc = [[EmailForgetPasswordViewController alloc] init];
        modifyVc.ChangeType = @"SetEmail";
        [self.navigationController pushViewController:modifyVc animated:YES];
    }
}

- (void)JBFB{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools FBUnbindWithParams:@{} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)JBWX{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools WXUnbindWithParams:@{} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)JBQQ{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools QQUnbindWithParams:@{} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)JBPG{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools AppleUnbindWithParams:@{} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}


- (void)BDFB{
    FBSDKAccessToken * cur_asscessToken = [FBSDKAccessToken currentAccessToken];
    if (cur_asscessToken) {//已经登录了
        NSString *facebookToken =  cur_asscessToken.tokenString;
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools FBBindWithParams:@{@"tk":facebookToken} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {

            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else{
        FBSDKLoginManager *loginManager = [[FBSDKLoginManager alloc] init];
        [loginManager logInWithPermissions:@[@"public_profile"] fromViewController:self handler:^(FBSDKLoginManagerLoginResult * _Nullable result, NSError * _Nullable error) {
             if (error) {
                 NSLog(@"Process error");
              } else if (result.isCancelled) {
                 NSLog(@"Cancelled");
              } else {
//                  NSString *facebookId =  result.token.userID;
                  NSString *facebookToken =  result.token.tokenString;
                  [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                  [HttpTools FBBindWithParams:@{@"tk":facebookToken} success:^(id  _Nonnull json) {
                      NSDictionary * resDic = json;
                      if ([resDic[@"st"] intValue]==200) {
                          
                      }else {
                          [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                      }
                  } failure:^(NSError * _Nonnull error) {
                      [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
                  }];
                 //用户的facebookId 传给后台 判断该用户是否绑定手机号，如果绑定了直接登录，如果没绑定跳绑定手机号页面
              }
        }];
    }
}

- (void)BDQQ{
    _tencentOAth = [[TencentOAuth alloc] initWithAppId:@"1111060762" andDelegate:self];
    _tencentOAth.authShareType = AuthShareType_QQ;//特别要注意，登录前需要授权，否则会爆出未授权错误（多看文档还是有好处的哈）
//    _tencentOAth = [[TencentOAuth alloc] initWithAppId:@"1111060762" enableUniveralLink:Yes universalLink:nil delegate:self];
    //设置需要获取的权限列表，需要什么就写什么
    NSArray *permissions = [NSArray arrayWithObjects:@"get_user_info",@"get_simple_userinfo",@"add_t",nil];
      
    //调用此方法开始跳转进行授权
    [_tencentOAth authorize:permissions];
}

#pragma mark -- TencentSessionDelegate
//登陆完成调用
- (void)tencentDidLogin{
    if (_tencentOAth.accessToken &&0 != [_tencentOAth.accessToken length])
    {
        //这里可获取accessToken,Access Token凭证，用于后续访问各开放接口
        NSLog(@"accessToken %@",_tencentOAth.accessToken);
        //这里可获取openID,openId是用户授权登录后对该用户的唯一标识
        NSLog(@"openId %@",_tencentOAth.openId);
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools QQBindWithParams:@{@"access_token":_tencentOAth.accessToken,@"openid":_tencentOAth.openId} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
    else
    {
        NSLog(@"登录不成功没有获取accesstoken");
    }
}

//非网络错误导致登录失败：
-(void)tencentDidNotLogin:(BOOL)cancelled{
    NSLog(@"tencentDidNotLogin");
    if (cancelled)
    {
        NSLog(@"用户取消登录");
    }
    else
    {
        NSLog(@"登录失败");
    }
}
  
// 网络错误导致登录失败：
- (void)tencentDidNotNetWork{
    NSLog(@"tencentDidNotNetWork");
}
  
- (void)getUserInfoResponse:(APIResponse *)response{
    NSLog(@"respons:%@",response.jsonResponse);

}

- (void)BDWX{
    if ([WXApi isWXAppInstalled]) {
        SendAuthReq* req =[[SendAuthReq alloc]init];
        req.scope = @"snsapi_userinfo";
        req.state = @"123";
        //第三方向微信终端发送一个SendAuthReq消息结构
        [WXApi sendReq:req completion:^(BOOL success) {
        }];
    }else {
        [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
    }
}

///第一步 拿到code
- (void)managerDidRecvAuthResponse:(SendAuthResp *)response {
    if (response.errCode != 0) {
//        @"授权失败";
    }else {
        NSString *code = response.code;
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools WXBindWithParams:@{@"code":code} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
}


- (void)BDPG{
    if (@available(iOS 13.0, *)) {
        ASAuthorizationAppleIDProvider *provider = [[ASAuthorizationAppleIDProvider alloc] init];
        ASAuthorizationAppleIDRequest *request = [provider createRequest];
        request.requestedScopes = @[ASAuthorizationScopeFullName, ASAuthorizationScopeEmail];
        
        ASAuthorizationController *vc = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[request]];
        vc.delegate = self;
        vc.presentationContextProvider = self;
        [vc performRequests];
    }else{
        [MBProgressHUD an_showMessage:Localized(@"该功能仅支持iOS系统13及以上", nil) toView:self.view];
    }
}

///代理主要用于展示在哪里
-(ASPresentationAnchor)presentationAnchorForAuthorizationController:(ASAuthorizationController *)controller API_AVAILABLE(ios(13.0)){
    return self.view.window;
}

-(void)authorizationController:(ASAuthorizationController *)controller didCompleteWithAuthorization:(ASAuthorization *)authorization API_AVAILABLE(ios(13.0)){
    
        if([authorization.credential isKindOfClass:[ASAuthorizationAppleIDCredential class]]){
            ASAuthorizationAppleIDCredential *apple = (ASAuthorizationAppleIDCredential *)authorization.credential;
            ///将返回得到的user 存储起来 userID
            NSString *userIdentifier = apple.user;
//            NSString *state = apple.state;
            NSPersonNameComponents *fullName = apple.fullName;
            NSString *email = apple.email;
            //用于后台像苹果服务器验证身份信息
            NSString *authorizationCode = [[NSString alloc] initWithData:apple.authorizationCode encoding:NSUTF8StringEncoding];
            // 验证 token
            NSString *identityToken = [[NSString alloc] initWithData:apple.identityToken encoding:NSUTF8StringEncoding];
            // 用户 token
//            ASUserDetectionStatus realUserStatus = apple.realUserStatus;
//            NSArray *authorizedScopes = apple.authorizedScopes;
            NSLog(@"%@%@%@authorizationCode=%@\nidentityToken=%@",userIdentifier,fullName,email,authorizationCode,identityToken);
            NSString *nick = fullName.nickname;
            if (nick) {
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                [HttpTools AppleBindWithParams:@{@"identityToken":identityToken,@"nick":[NSString stringWithFormat:@"%@",nick]} success:^(id  _Nonnull json) {
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {

                    }else {
                        [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
                }];
            }else{
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                [HttpTools AppleBindWithParams:@{@"identityToken":identityToken,@"nick":@""} success:^(id  _Nonnull json) {
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        
                    }else {
                        [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
                }];
            }
        }else if ([authorization.credential isKindOfClass:[ASPasswordCredential class]]){
            //// Sign in using an existing iCloud Keychain credential.
//            ASPasswordCredential * pass = (ASPasswordCredential *)authorization.credential;
//            NSString *username = pass.user;
//            NSString *passw = pass.password;
        }
    
}

///回调失败
-(void)authorizationController:(ASAuthorizationController *)controller didCompleteWithError:(NSError *)error API_AVAILABLE(ios(13.0)){
    NSString *errorMsg = nil;
    switch (error.code) {
        case ASAuthorizationErrorCanceled:
            errorMsg = @"用户取消了授权请求";
            break;
        case ASAuthorizationErrorFailed:
            errorMsg = @"授权请求失败";
            break;
        case ASAuthorizationErrorInvalidResponse:
            errorMsg = @"授权请求响应无效";
            break;
        case ASAuthorizationErrorNotHandled:
            errorMsg = @"未能处理授权请求";
            break;
        case ASAuthorizationErrorUnknown:
            errorMsg = @"授权请求失败未知原因";
            break;
    }
    NSLog(@"%@ %@",error,errorMsg);
}


- (void)ClickZXBtn{
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:NSLocalizedStringForKey(@"注销账号", nil) message:@"" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *ok = [UIAlertAction actionWithTitle:NSLocalizedStringForKey(@"确认", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools MeCancelWithParams:@{} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                [UserDefaults removeObjectForKey:kTokenKey];
                [UserDefaults removeObjectForKey:kUserInfoKey];
                [UserDefaults synchronize];
                [[WebSocketManager shared] RMWebSocketClose];
                [[NSNotificationCenter defaultCenter] postNotificationName:@"LogoutRefreshNotification" object:nil];
                
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"注销成功", nil) toView:self.view];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self.navigationController popToRootViewControllerAnimated:YES];
                });
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
        
    }];
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
    }];
    [alertController addAction:cancel];
    [alertController addAction:ok];
    [self presentViewController:alertController animated:YES completion:nil];
}

@end
