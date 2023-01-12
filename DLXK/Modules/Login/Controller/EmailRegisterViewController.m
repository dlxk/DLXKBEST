//
//  EmailRegisterViewController.m
//  DLXK
//
//  Created by dlxk on 2022/2/11.
//

#import "EmailRegisterViewController.h"
#import "CountryModel.h"
#import "UserProtocolViewController.h"
#import "SelectAreaViewController.h"
#import "LoginModel.h"
#import "BookDBRLMObject.h"
#import "BookReadRecordDBRLMObject.h"
@interface EmailRegisterViewController ()<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIScrollView *MainScrollView;
@property (weak, nonatomic) IBOutlet UIImageView *HeadBGImgView;
@property (weak, nonatomic) IBOutlet UIView *BGView;

@property (weak, nonatomic) IBOutlet UILabel *ZHTitleLab;
@property (weak, nonatomic) IBOutlet UILabel *YZMTitleLab;
@property (weak, nonatomic) IBOutlet UILabel *MMTitleLab;
@property (weak, nonatomic) IBOutlet UILabel *NCTitleLab;

@property (weak, nonatomic) IBOutlet UIView *PassLineView;
@property (weak, nonatomic) IBOutlet UIView *YZMLineView;
@property (weak, nonatomic) IBOutlet UIView *MMLineView;
@property (weak, nonatomic) IBOutlet UIView *NCLineView;

@property (weak, nonatomic) IBOutlet UIButton *YZHQDLBtn;

@property (weak, nonatomic) IBOutlet UITextField *phoneTextField;
@property (weak, nonatomic) IBOutlet UITextField *smsCodeTextField;
@property (weak, nonatomic) IBOutlet UIButton *smsButton;
@property (weak, nonatomic) IBOutlet UITextField *passwordTextField;
@property (weak, nonatomic) IBOutlet UIButton *secturyButton;
@property (weak, nonatomic) IBOutlet UITextField *nicknameTextField;

@property (weak, nonatomic) IBOutlet UIButton *registerButton;

@property (weak, nonatomic) IBOutlet UIButton *AgreeBtn;

- (IBAction)clickSms:(UIButton *)sender;
- (IBAction)clickSectury:(UIButton *)sender;
- (IBAction)clickLogin:(id)sender;
- (IBAction)clickRegister:(id)sender;


@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSTimeInterval timeInterval;
@end

@implementation EmailRegisterViewController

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
    self.navigationItem.title = NSLocalizedStringForKey(@"registerPageTitle", nil);
    
    self.registerButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2];
    [self.registerButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
    
    if (@available(iOS 11.0, *)) {
        self.MainScrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    self.phoneTextField.delegate = self;
    self.smsCodeTextField.delegate = self;
    self.passwordTextField.delegate = self;
    self.nicknameTextField.delegate = self;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        UIView * HSView = [[UIView alloc]init];
        HSView.frame = CGRectMake(0, 0, self.HeadBGImgView.ZH_width, self.HeadBGImgView.ZH_height);
        HSView.backgroundColor = HexStringColor(@"#000000");
        HSView.alpha = 0.33;
        [self.HeadBGImgView addSubview:HSView];
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MainScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.BGView.backgroundColor = HexStringColor(@"#1F1F1F");
        [self.YZHQDLBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        
        self.ZHTitleLab.textColor = HexStringColor(@"#FFFFFF");
        self.YZMTitleLab.textColor = HexStringColor(@"#FFFFFF");
        self.MMTitleLab.textColor = HexStringColor(@"#FFFFFF");
        self.NCTitleLab.textColor = HexStringColor(@"#FFFFFF");
        
        self.phoneTextField.textColor = HexStringColor(@"#FFFFFF");
        self.phoneTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.phoneTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"请输入邮箱", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.smsCodeTextField.textColor = HexStringColor(@"#FFFFFF");
        self.smsCodeTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.smsCodeTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"smsCodeCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.passwordTextField.textColor = HexStringColor(@"#FFFFFF");
        self.passwordTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.passwordTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"请设置密码（不少于6位）", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.nicknameTextField.textColor = HexStringColor(@"#FFFFFF");
        self.nicknameTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.nicknameTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"请设置您的昵称，不少于2个字符", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.PassLineView.backgroundColor = HexStringColor(@"#313131");
        self.YZMLineView.backgroundColor = HexStringColor(@"#313131");
        self.MMLineView.backgroundColor = HexStringColor(@"#313131");
        self.NCLineView.backgroundColor = HexStringColor(@"#313131");
       
        [self.secturyButton setImage:[UIImage imageNamed:@"regsiter_yc_Dark"] forState:UIControlStateNormal];
        [self.secturyButton setImage:[UIImage imageNamed:@"regsiter_yc_pre_Dark"] forState:UIControlStateSelected];
        
        [self.smsButton setTitleColor:HexStringColor(@"#707070") forState:UIControlStateDisabled];
        [self.registerButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
    }
    
    [self setUpUI];
    self.AgreeBtn.selected = YES;
}


- (void)setUpUI {

    self.registerButton.layer.cornerRadius = 22;
    self.registerButton.layer.masksToBounds = YES;
}

- (IBAction)clickSectury:(UIButton *)sender {
    sender.selected = !sender.selected;
    self.passwordTextField.secureTextEntry = !sender.selected;
}

- (IBAction)clickSms:(UIButton *)sender {
    if (self.phoneTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"phoneCheckNullTitle", nil) toView:self.view];
        return;
    }
    
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.phoneTextField.text forKey:@"email"];
    
    [HttpTools registersendemailWithParams:params success:^(id  _Nonnull json) {
        BaseModel *model = json;
        if (model.success) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"smsCodeHasSendTitle", nil) toView:self.view];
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

}

- (IBAction)clickLogin:(id)sender {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (IBAction)ClickSJZZC:(UIButton *)sender {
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
    if (self.passwordTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"passwordCheckNullTitle", nil) toView:self.view];
        return;
    }
    if (self.nicknameTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"nicknameCheckNullTitle", nil) toView:self.view];
        return;
    }

    self.registerButton.backgroundColor = HexStringColor(@"#CCCCCC");
    self.registerButton.userInteractionEnabled = NO;
    
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.phoneTextField.text forKey:@"email"];
    [params setObject:self.smsCodeTextField.text forKey:@"code"];
    [params setObject:self.passwordTextField.text forKey:@"password"];
    [params setObject:self.nicknameTextField.text forKey:@"nick"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools registeremailWithParams:params success:^(id  _Nonnull json) {
        self.registerButton.backgroundColor = [UIColor clearColor];
        self.registerButton.userInteractionEnabled = YES;
        [MBProgressHUD an_hideHudForView:self.view];
        LoginModel *model = json;
        if (model.success) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"registerSuccessTitle", nil) toView:self.view];
            // 请求个人信息
            [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                [BookReadRecordDBRLMObject LoggingSynchronousReadRecord];
                [BookDBRLMObject LoggingSynchronousBookshelf];
                [[UIApplication sharedApplication] registerForRemoteNotifications];
            } failure:^(NSError * _Nonnull error) {
            }];
            // 存储登录状态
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
        self.registerButton.backgroundColor = [UIColor clearColor];
        self.registerButton.userInteractionEnabled = YES;
    }];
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

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    //string就是此时输入的那个字符
    //得到输入框的内容
//    NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
    
    if(_phoneTextField.text.length>0&&_passwordTextField.text.length>0&&_smsCodeTextField.text.length>0&&_nicknameTextField.text.length>0) {
        self.registerButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:1.0];
        [self.registerButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0] forState:UIControlStateNormal];
    }else{
        self.registerButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2];
        [self.registerButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
    }
    return YES;
}

@end
