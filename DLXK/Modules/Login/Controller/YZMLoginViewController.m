//
//  YZMLoginViewController.m
//  DLXK
//
//  Created by dlxk on 2022/2/11.
//

#import "YZMLoginViewController.h"

#import <AuthenticationServices/AuthenticationServices.h>
#import <FBSDKLoginKit/FBSDKLoginKit.h>
#import <TencentOpenAPI/TencentOAuth.h>

#import "WXApi.h"
#import "WXApiManager.h"
#import "AppDelegate.h"

#import "CountryModel.h"
#import "UserProtocolViewController.h"
#import "SelectAreaViewController.h"
#import "LoginModel.h"
#import "BookDBRLMObject.h"
#import "BookReadRecordDBRLMObject.h"
@interface YZMLoginViewController ()<ASAuthorizationControllerDelegate,ASAuthorizationControllerPresentationContextProviding,TencentSessionDelegate,WXApiManagerDelegate,WXApiDelegate,UITextFieldDelegate>
{
    TencentOAuth *_tencentOAth;
}
@property (weak, nonatomic) IBOutlet UIImageView *HeadBGImgView;
@property (weak, nonatomic) IBOutlet UIView *BGView;

@property (weak, nonatomic) IBOutlet UIView *DQView;
@property (weak, nonatomic) IBOutlet UILabel *DQTitleLab;
@property (weak, nonatomic) IBOutlet UILabel *DQNameLab;
@property (weak, nonatomic) IBOutlet UIImageView *DQRightImgView;

@property (weak, nonatomic) IBOutlet UILabel *countryCodeLabel;
@property (weak, nonatomic) IBOutlet UITextField *phoneTextField;
@property (weak, nonatomic) IBOutlet UITextField *smsCodeTextField;
@property (weak, nonatomic) IBOutlet UIButton *smsButton;

@property (weak, nonatomic) IBOutlet UIView *PLineView;
@property (weak, nonatomic) IBOutlet UIView *PassLineView;
@property (weak, nonatomic) IBOutlet UIView *YZMLineView;

@property (weak, nonatomic) IBOutlet UIButton *YuYinYZMBtn;

@property (weak, nonatomic) IBOutlet UIButton *YYZHDLBtn;


@property (weak, nonatomic) IBOutlet UIButton *registerButton;

@property (weak, nonatomic) IBOutlet UIView *OtherLoginView;
@property (weak, nonatomic) IBOutlet UIView *OtherLeftLineView;
@property (weak, nonatomic) IBOutlet UIView *OtherRLineView;
@property (weak, nonatomic) IBOutlet UILabel *QTFSDLLab;

@property (weak, nonatomic) IBOutlet UIButton *FaceBookBtn;
@property (weak, nonatomic) IBOutlet UIButton *WeChatBtn;
@property (weak, nonatomic) IBOutlet UIButton *QQBtn;
@property (weak, nonatomic) IBOutlet UIButton *AppleBtn;

@property (weak, nonatomic) IBOutlet UIButton *AgreeBtn;

- (IBAction)clickSms:(UIButton *)sender;

- (IBAction)clickLogin:(id)sender;

- (IBAction)clickRegister:(id)sender;

@property (nonatomic, copy) NSString *countryCode;

@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSTimeInterval timeInterval;
@end

@implementation YZMLoginViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)dealloc {
    if (self.timer) [self.timer invalidate];
    [self endCountDown];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    self.view.backgroundColor = [UIColor whiteColor];
    self.countryCode = @"886";
    
    self.DQView.userInteractionEnabled = YES;
    UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap)];
    [self.DQView addGestureRecognizer:Otap];
    
    NSString * ShowStr = [NSString stringWithFormat:@"%@%@",Localized(@"收不到短信？试试", nil),Localized(@"语音验证码", nil)];
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#9C9C9C") range:NSMakeRange(0,Localized(@"收不到短信？试试", nil).length)];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(Localized(@"收不到短信？试试", nil).length,ShowStr.length -Localized(@"收不到短信？试试", nil).length)];
    [self.YuYinYZMBtn setAttributedTitle:Availatt forState:UIControlStateNormal];
    
    NSString * YYZHStr = [NSString stringWithFormat:@"%@",Localized(@"已有账号？登录", nil)];
    NSMutableAttributedString *YYZHatt = [[NSMutableAttributedString alloc]initWithString:YYZHStr];
    [YYZHatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0,Localized(@"已有账号？登录", nil).length)];
    [YYZHatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#9C9C9C") range:NSMakeRange(0,5)];
    [YYZHatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(Localized(@"已有账号？登录", nil).length-2,2)];
    [self.YYZHDLBtn setAttributedTitle:YYZHatt forState:UIControlStateNormal];
    
    self.registerButton.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2];
    [self.registerButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
    self.phoneTextField.delegate = self;
    self.smsCodeTextField.delegate = self;

    [self setUpUI];
    self.AgreeBtn.selected = YES;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadCountryCode];
    
    [WXApiManager sharedManager].delegate = self;
}

- (void)loadCountryCode {
    [HttpTools getCountryCodeWithParams:@{} success:^(id  _Nonnull json) {
        CountryModel *model = json;
        if (model.country.length > 0) {
            self.countryCode = model.country;
        } else {
            self.countryCode = @"86";
        }
        self.countryCodeLabel.text = [NSString stringWithFormat:@"+%@", self.countryCode];
        [MBProgressHUD an_hideHudForView:self.view];
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        self.countryCode = @"86";
        self.countryCodeLabel.text = [NSString stringWithFormat:@"+%@", self.countryCode];
    }];
}

- (void)setUpUI {
    if ([WXApi isWXAppInstalled]) {
        self.WeChatBtn.hidden = NO;
    }else{
        self.WeChatBtn.hidden = YES;
    }
    
    UIView * SCDLView = [[UIView alloc]init];
    SCDLView.backgroundColor = HexStringColor(@"#FF544C");
    UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 38, 13)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(6, 6)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
    maskLayer.frame = CGRectMake(0, 0, 38, 13);
    maskLayer.path = maskPath.CGPath;
    SCDLView.layer.mask = maskLayer;
    [self.OtherLoginView addSubview:SCDLView];
 
    UILabel * SCDLab = [[UILabel alloc]init];
    SCDLab.text = Localized(@"上次登录", nil);
    SCDLab.textColor = HexStringColor(@"#FFFFFF");
    SCDLab.font = kFont(8);
    SCDLab.textAlignment = 1;
    [self.OtherLoginView addSubview:SCDLab];
    //1 Facebook 2 qq 3 wx 4 apple
    NSString *logtype = [UserDefaults objectForKey:kLastLoginType];
    if (logtype.length > 0) {
        if ([logtype isEqualToString:@"1"]) {
            SCDLView.frame = CGRectMake(LL_ScreenWidth/2.0-20-40-40-40+22,
                                        37,
                                        38,
                                        13);
            SCDLab.frame = CGRectMake(LL_ScreenWidth/2.0-20-40-40-40+22,
                                      37,
                                      38,
                                      13);
        }else if ([logtype isEqualToString:@"2"]) {
            SCDLView.frame = CGRectMake(LL_ScreenWidth/2.0+20+22,
                                        37,
                                        38,
                                        13);
            SCDLab.frame = CGRectMake(LL_ScreenWidth/2.0+20+22,
                                      37,
                                      38,
                                      13);
        }else if ([logtype isEqualToString:@"3"]) {
            SCDLView.frame = CGRectMake(LL_ScreenWidth/2.0-20-40+22,
                                        37,
                                        38,
                                        13);
            SCDLab.frame = CGRectMake(LL_ScreenWidth/2.0-20-40+22,
                                      37,
                                      38,
                                      13);
        }else if ([logtype isEqualToString:@"4"]) {
            SCDLView.frame = CGRectMake(LL_ScreenWidth/2.0+20+40+40+22,
                                        37,
                                        38,
                                        13);
            SCDLab.frame = CGRectMake(LL_ScreenWidth/2.0+20+40+40+22,
                                      37,
                                      38,
                                      13);
        }
    }
    
    
    self.registerButton.layer.cornerRadius = 22;
    self.registerButton.layer.masksToBounds = YES;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        UIView * HSView = [[UIView alloc]init];
        HSView.frame = CGRectMake(0, 0, self.HeadBGImgView.ZH_width, self.HeadBGImgView.ZH_height);
        HSView.backgroundColor = HexStringColor(@"#000000");
        HSView.alpha = 0.33;
        [self.HeadBGImgView addSubview:HSView];
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.BGView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.OtherLoginView.backgroundColor = HexStringColor(@"#1F1F1F");
        
        self.DQTitleLab.textColor = HexStringColor(@"#FFFFFF");
        self.DQNameLab.textColor = HexStringColor(@"#FFFFFF");
        self.DQRightImgView.image = [UIImage imageNamed:@"Login_icon_DQRight_Dark"];
        
        self.countryCodeLabel.textColor = HexStringColor(@"#FFFFFF");
        
        self.phoneTextField.textColor = HexStringColor(@"#FFFFFF");
        self.phoneTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.phoneTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"phoneCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.smsCodeTextField.textColor = HexStringColor(@"#FFFFFF");
        self.smsCodeTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.smsCodeTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"smsCodeCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.PLineView.backgroundColor = HexStringColor(@"#313131");
        self.PassLineView.backgroundColor = HexStringColor(@"#313131");
        self.YZMLineView.backgroundColor = HexStringColor(@"#313131");
       
        self.OtherLeftLineView.backgroundColor = HexStringColor(@"#515151");
        self.OtherRLineView.backgroundColor = HexStringColor(@"#515151");
        self.QTFSDLLab.textColor = HexStringColor(@"#8C8C8C");
        
        [_FaceBookBtn setImage:[UIImage imageNamed:@"Login_icon_FaceBook_Dark"] forState:UIControlStateNormal];
        [_WeChatBtn setImage:[UIImage imageNamed:@"Login_icon_WeChat_Dark"] forState:UIControlStateNormal];
        [_QQBtn setImage:[UIImage imageNamed:@"Login_icon_QQ_Dark"] forState:UIControlStateNormal];
        [_AppleBtn setImage:[UIImage imageNamed:@"Login_icon_Apple_Dark"] forState:UIControlStateNormal];
        
        [self.smsButton setTitleColor:HexStringColor(@"#707070") forState:UIControlStateDisabled];
    }
}

- (IBAction)clickYuYinBtn:(UIButton *)sender {
    if (self.phoneTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"phoneCheckNullTitle", nil) toView:self.view];
        return;
    }
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.countryCode forKey:@"country"];
    [params setObject:self.phoneTextField.text  forKey:@"phone"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools loginsendvoiceWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            sender.enabled = NO;
            self.smsButton.hidden = YES;
            self.timeInterval = -1;
            self.timer = [NSTimer timerWithTimeInterval:1 target:self selector:@selector(YuYinChanged) userInfo:nil repeats:YES];
            [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)YuYinChanged {
    self.timeInterval ++;
    if (self.timeInterval == 60) {
        [self.timer invalidate];
        [self YuYinEnd];
        return;
    }
    NSString * ShowStr = [NSString stringWithFormat:@"%@%@(%@s)",Localized(@"收不到短信？试试", nil),Localized(@"语音验证码", nil),@(60 - self.timeInterval)];
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#9C9C9C") range:NSMakeRange(0,Localized(@"收不到短信？试试", nil).length)];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(Localized(@"收不到短信？试试", nil).length,ShowStr.length -Localized(@"收不到短信？试试", nil).length)];
    [self.YuYinYZMBtn setAttributedTitle:Availatt forState:UIControlStateNormal];
}

- (void)YuYinEnd {
    NSString * ShowStr = [NSString stringWithFormat:@"%@%@",Localized(@"收不到短信？试试", nil),Localized(@"语音验证码", nil)];
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#9C9C9C") range:NSMakeRange(0,Localized(@"收不到短信？试试", nil).length)];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(Localized(@"收不到短信？试试", nil).length,ShowStr.length -Localized(@"收不到短信？试试", nil).length)];
    [self.YuYinYZMBtn setAttributedTitle:Availatt forState:UIControlStateNormal];
    self.YuYinYZMBtn.enabled = YES;
    self.smsButton.hidden = NO;
}


- (IBAction)clickSms:(UIButton *)sender {
    if (self.phoneTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"phoneCheckNullTitle", nil) toView:self.view];
        return;
    }
    
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.countryCode forKey:@"country"];
    [params setObject:self.phoneTextField.text forKey:@"phone"];
    
    [HttpTools sendSmsCodeWithParams:params success:^(id  _Nonnull json) {
        BaseModel *model = json;
        if (model.success) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"smsCodeHasSendTitle", nil) toView:self.view];
            self.YuYinYZMBtn.hidden = YES;
            sender.enabled = NO;
            
            self.timeInterval = -1;
            self.timer = [NSTimer timerWithTimeInterval:1 target:self selector:@selector(secondsChanged) userInfo:nil repeats:YES];
            [[NSRunLoop mainRunLoop] addTimer:self.timer forMode:NSRunLoopCommonModes];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)secondsChanged {
    self.timeInterval ++;
    if (self.timeInterval == 60) {
        [self.timer invalidate];
        [self endCountDown];
        return;
    }
    [self.smsButton setTitle:[NSString stringWithFormat:@"%@(%@s)",NSLocalizedStringForKey(@"smsCodeSendAgainTitle", nil) ,@(60 - self.timeInterval)] forState:UIControlStateNormal];
}

- (void)endCountDown {
    [self.smsButton setTitle:NSLocalizedStringForKey(@"smsCodeSendAgainTitle", nil) forState:UIControlStateNormal];
    self.smsButton.enabled = YES;
    self.YuYinYZMBtn.hidden = NO;
}

- (IBAction)clickLogin:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)clickRegister:(id)sender {
    [self.view endEditing:YES];
    if (self.AgreeBtn.selected == NO) {
        [MBProgressHUD an_showMessage:Localized(@"LoginNewFirstTitle", nil) toView:self.view];
        return;
    }
    if (self.phoneTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"phoneCheckNullTitle", nil) toView:self.view];
        return;
    }
    if (self.smsCodeTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"smsCodeCheckNullTitle", nil) toView:self.view];
        return;
    }
    
    self.registerButton.userInteractionEnabled = NO;
    
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.countryCode forKey:@"country"];
    [params setObject:self.phoneTextField.text forKey:@"phone"];
    [params setObject:self.smsCodeTextField.text forKey:@"code"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools loginBySmsCodeWithParams:params success:^(id  _Nonnull json) {
        self.registerButton.userInteractionEnabled = YES;
        [MBProgressHUD an_hideHudForView:self.view];
        LoginModel *model = json;
        if (model.success) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
            // 请求个人信息
            [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                [BookDBRLMObject LoggingSynchronousBookshelf];
                [[UIApplication sharedApplication] registerForRemoteNotifications];
            } failure:^(NSError * _Nonnull error) {
            }];
            // 存储登录状态
            [UserDefaults setObject:@"0" forKey:kLastLoginType];
            [UserDefaults setObject:self.phoneTextField.text forKey:kAccountKey];
            [UserDefaults synchronize];
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [UIApplication sharedApplication].delegate.window.rootViewController = [[TabBarViewController alloc] init];
            });
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        self.registerButton.userInteractionEnabled = YES;
    }];
}
- (IBAction)ClickDQBtn:(id)sender {
    SelectAreaViewController *vc = [[SelectAreaViewController alloc]init];
    
    vc.CountryCodeBlock = ^(NSString *countryCodeStr,NSString *IDStr,NSString *AreaStr) {
        self.countryCodeLabel.text = [NSString stringWithFormat:@"+%@",countryCodeStr];
        self.DQNameLab.text = AreaStr;
        self.countryCode = countryCodeStr;
    };
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)OGItap{
    SelectAreaViewController *vc = [[SelectAreaViewController alloc]init];
    vc.CountryCodeBlock = ^(NSString *countryCodeStr,NSString *IDStr,NSString *AreaStr) {
        self.countryCodeLabel.text = [NSString stringWithFormat:@"+%@",countryCodeStr];
        self.DQNameLab.text = AreaStr;
        self.countryCode = countryCodeStr;
    };
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)ClickAgreeBtn:(UIButton *)sender {
    self.AgreeBtn.selected = !sender.selected;
}

- (IBAction)ClickYHXYBtn:(UIButton *)sender {
    UserProtocolViewController *protocolVc = [[UserProtocolViewController alloc] init];
    protocolVc.url = [NSString stringWithFormat:@"%@/agreement/", NSLocalizedStringForKey(@"requestDomain", nil)];
    protocolVc.navigationItem.title = NSLocalizedStringForKey(@"registerUserProtocolTitle", nil);
    [self.navigationController pushViewController:protocolVc animated:YES];
}
- (IBAction)ClickYSZCBtn:(UIButton *)sender {
    UserProtocolViewController *protocolVc = [[UserProtocolViewController alloc] init];
    protocolVc.url = [NSString stringWithFormat:@"%@/privacy/", NSLocalizedStringForKey(@"requestDomain", nil)];
    protocolVc.navigationItem.title = NSLocalizedStringForKey(@"AboutUsYinSiZhengCeTitle", nil);
    [self.navigationController pushViewController:protocolVc animated:YES];
}

#pragma mark -- Facbook
- (IBAction)ClickFacbookBtn:(UIButton *)sender {
    if (self.AgreeBtn.selected == NO) {
        [MBProgressHUD an_showMessage:Localized(@"LoginNewFirstTitle", nil) toView:self.view];
        return;
    }
    
    
    FBSDKAccessToken * cur_asscessToken = [FBSDKAccessToken currentAccessToken];
    if (cur_asscessToken) {//已经登录了
        NSString *facebookToken =  cur_asscessToken.tokenString;
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools FBLoginWithParams:@{@"tk":facebookToken} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                // 请求个人信息
                [UserDefaults setObject:@"1" forKey:kLastLoginType];
                [UserDefaults setObject:[NSString stringWithFormat:@"%@",resDic[@"token"]] forKey:kTokenKey];
                [UserDefaults synchronize];
                AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
                [delegate JianLiWebSocket];
                [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                    [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                    [BookDBRLMObject LoggingSynchronousBookshelf];
                    
                    [[UIApplication sharedApplication] registerForRemoteNotifications];
                } failure:^(NSError * _Nonnull error) {
                }];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self dismissViewControllerAnimated:YES completion:nil];
                });
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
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
                  [HttpTools FBLoginWithParams:@{@"tk":facebookToken} success:^(id  _Nonnull json) {
                      NSDictionary * resDic = json;
                      if ([resDic[@"st"] intValue]==200) {
                          // 请求个人信息
                          [UserDefaults setObject:@"1" forKey:kLastLoginType];
                          [UserDefaults setObject:[NSString stringWithFormat:@"%@",resDic[@"token"]] forKey:kTokenKey];
                          [UserDefaults synchronize];
                          AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
                          [delegate JianLiWebSocket];
                          [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                              [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                              [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                              [BookDBRLMObject LoggingSynchronousBookshelf];
                              [[UIApplication sharedApplication] registerForRemoteNotifications];
                          } failure:^(NSError * _Nonnull error) {
                          }];
                          [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
                          
                          dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                              [self dismissViewControllerAnimated:YES completion:nil];
                          });
                      }else {
                          [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                      }
                  } failure:^(NSError * _Nonnull error) {
                      [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
                  }];
                 //用户的facebookId 传给后台 判断该用户是否绑定手机号，如果绑定了直接登录，如果没绑定跳绑定手机号页面
              }
        }];
    }
}
#pragma mark -- Tencent
- (IBAction)ClickQQBtn:(UIButton *)sender {
    if (self.AgreeBtn.selected == NO) {
        [MBProgressHUD an_showMessage:Localized(@"LoginNewFirstTitle", nil) toView:self.view];
        return;
    }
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
        [HttpTools QQLoginWithParams:@{@"access_token":_tencentOAth.accessToken,@"openid":_tencentOAth.openId} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                // 请求个人信息
                [UserDefaults setObject:@"2" forKey:kLastLoginType];
                [UserDefaults setObject:[NSString stringWithFormat:@"%@",resDic[@"token"]] forKey:kTokenKey];
                [UserDefaults synchronize];
                AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
                [delegate JianLiWebSocket];
                [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                    [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                    [BookDBRLMObject LoggingSynchronousBookshelf];
                    [[UIApplication sharedApplication] registerForRemoteNotifications];
                } failure:^(NSError * _Nonnull error) {
                }];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self dismissViewControllerAnimated:YES completion:nil];
                });
                
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
        //获取用户信息
//        [_tencentOAth getUserInfo];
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
      
//    NSData *imageData = [NSData dataWithContentsOfURL:[NSURL URLWithString:response.jsonResponse[@"figureurl_2"]]];
//    UIImage *image = [UIImage imageWithData:imageData scale:1];
//    self.headerImageView.image = image;
//    self.nameLabel.text = response.jsonResponse[@"nickname"];
//    self.sexLabel.text = response.jsonResponse[@"gender"];
//    self.provinceLabel.text = response.jsonResponse[@"province"];
//    self.cityLabel.text = response.jsonResponse[@"city"];
}
#pragma mark -- WeixinDelegate
- (IBAction)ClickWechatBtn:(UIButton *)sender {
    if (self.AgreeBtn.selected == NO) {
        [MBProgressHUD an_showMessage:Localized(@"LoginNewFirstTitle", nil) toView:self.view];
        return;
    }
    if ([WXApi isWXAppInstalled]) {
        SendAuthReq* req =[[SendAuthReq alloc]init];
        req.scope = @"snsapi_userinfo";
        req.state = @"123";
        //第三方向微信终端发送一个SendAuthReq消息结构
        [WXApi sendReq:req completion:^(BOOL success) {
        }];
    }else {
//        SendAuthReq* req =[[SendAuthReq alloc]init];
//        req.scope = @"snsapi_userinfo";
//        req.state = @"123";
//
//        [WXApi sendAuthReq:req viewController:self delegate:self completion:^(BOOL success) {
//
//        }];

        [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
//            @"请安装微信或者微信版本过低";
    }
}

///第一步 拿到code
- (void)managerDidRecvAuthResponse:(SendAuthResp *)response {
    if (response.errCode != 0) {
//        @"授权失败";
    }else {
        NSString *code = response.code;
//        [self getAccessTokenWithCode:code];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools WXLoginWithParams:@{@"code":code} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                // 请求个人信息
                [UserDefaults setObject:@"3" forKey:kLastLoginType];
                [UserDefaults setObject:[NSString stringWithFormat:@"%@",resDic[@"token"]] forKey:kTokenKey];
                [UserDefaults synchronize];
                AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
                [delegate JianLiWebSocket];
                [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                    [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                    [BookDBRLMObject LoggingSynchronousBookshelf];
                    [[UIApplication sharedApplication] registerForRemoteNotifications];
                } failure:^(NSError * _Nonnull error) {
                }];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self dismissViewControllerAnimated:YES completion:nil];
                });
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
}

/*
        30      正确返回
        31      "access_token" = “Oez*****8Q";
        32      "expires_in" = 7200;
        33      openid = ooVLKjppt7****p5cI;
        34      "refresh_token" = “Oez*****smAM-g";
        35      scope = "snsapi_userinfo";
        39      错误返回
        40      errcode = 40029;
        41      errmsg = "invalid code";
        42
 */
- (void)getAccessTokenWithCode:(NSString *)code {
    NSString *urlString =[NSString stringWithFormat:@"https://api.weixin.qq.com/sns/oauth2/access_token?appid=%@&secret=%@&code=%@&grant_type=authorization_code",@"wx60c873bff77a5c99",@"b3a78d25fef6f63f83ac2ba260ef6a13",code];
    NSURL *url = [NSURL URLWithString:urlString];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        NSString *dataStr = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:nil];
        NSData *data = [dataStr dataUsingEncoding:NSUTF8StringEncoding];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (data) {
                NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil];
                if ([dict objectForKey:@"errcode"]) {
                     
                }else {
//                    NSString * WXOpenid = [dict objectForKey:@"openid"];
//                    NSLog(@"==微信openid======%@=====",WXOpenid);
                }
            }
        });
    });
}


- (IBAction)ClickAppleBtn:(UIButton *)sender {
    if (self.AgreeBtn.selected == NO) {
        [MBProgressHUD an_showMessage:Localized(@"LoginNewFirstTitle", nil) toView:self.view];
        return;
    }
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

-(void)appleSignAction{
    if (@available(iOS 13.0, *)) {
        ASAuthorizationAppleIDProvider *provider = [[ASAuthorizationAppleIDProvider alloc] init];
        ASAuthorizationAppleIDRequest *request = [provider createRequest];
        request.requestedScopes = @[ASAuthorizationScopeFullName, ASAuthorizationScopeEmail];
        
        ASAuthorizationController *vc = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[request]];
        vc.delegate = self;
        vc.presentationContextProvider = self;
        [vc performRequests];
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
                [HttpTools AppleLoginWithParams:@{@"identityToken":identityToken,@"nick":[NSString stringWithFormat:@"%@",nick]} success:^(id  _Nonnull json) {
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        // 请求个人信息
                        [UserDefaults setObject:@"4" forKey:kLastLoginType];
                        [UserDefaults setObject:[NSString stringWithFormat:@"%@",resDic[@"token"]] forKey:kTokenKey];
                        [UserDefaults synchronize];
                        AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
                        [delegate JianLiWebSocket];
                        [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                            [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                            [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                            [BookDBRLMObject LoggingSynchronousBookshelf];
                            [[UIApplication sharedApplication] registerForRemoteNotifications];
                        } failure:^(NSError * _Nonnull error) {
                        }];
                        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
                        
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                            [self dismissViewControllerAnimated:YES completion:nil];
                        });
                    }else {
                        [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
                }];
            }else{
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                [HttpTools AppleLoginWithParams:@{@"identityToken":identityToken,@"nick":@""} success:^(id  _Nonnull json) {
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        // 请求个人信息
                        [UserDefaults setObject:@"4" forKey:kLastLoginType];
                        [UserDefaults setObject:[NSString stringWithFormat:@"%@",resDic[@"token"]] forKey:kTokenKey];
                        [UserDefaults synchronize];
                        AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
                        [delegate JianLiWebSocket];
                        [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                            [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                            [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                            [BookDBRLMObject LoggingSynchronousBookshelf];
                            [[UIApplication sharedApplication] registerForRemoteNotifications];
                        } failure:^(NSError * _Nonnull error) {
                        }];
                        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
                        
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                            [self dismissViewControllerAnimated:YES completion:nil];
                        });
                    }else {
                        [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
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


- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    //string就是此时输入的那个字符
    //得到输入框的内容
//    NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
    
    if(_phoneTextField.text.length>0&&_smsCodeTextField.text.length>0) {
        self.registerButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:1.0];
        [self.registerButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0] forState:UIControlStateNormal];
    }else{
        self.registerButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2];
        [self.registerButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
    }
    return YES;
}
@end
