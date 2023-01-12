//
//  EmailForgetPasswordViewController.m
//  DLXK
//
//  Created by dlxk on 2022/2/14.
//

#import "EmailForgetPasswordViewController.h"
#import "ModifyPasswordViewController.h"
#import "CountryModel.h"
#import "LoginModel.h"
#import "SelectAreaViewController.h"
@interface EmailForgetPasswordViewController ()<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIView *PassLineView;
@property (weak, nonatomic) IBOutlet UIView *YZMLineView;
@property (weak, nonatomic) IBOutlet UIView *MMLineView;

@property (weak, nonatomic) IBOutlet UITextField *phoneTextField;
@property (weak, nonatomic) IBOutlet UITextField *smsCodeTextField;
@property (weak, nonatomic) IBOutlet UIButton *smsButton;

@property (weak, nonatomic) IBOutlet UIView *CZMMView;
@property (weak, nonatomic) IBOutlet UITextField *passwordTextField;

@property (weak, nonatomic) IBOutlet UIButton *TGSJHBtn;

@property (weak, nonatomic) IBOutlet UIButton *loginButton;

@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSTimeInterval timeInterval;
@end

@implementation EmailForgetPasswordViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([self.ChangeType isEqualToString:@"Forget"]) {
        self.navigationItem.title = NSLocalizedStringForKey(@"forgetPageTitle", nil);
        self.CZMMView.hidden = NO;
        self.TGSJHBtn.hidden = NO;
    }else{
        self.navigationItem.title = NSLocalizedStringForKey(@"绑定邮箱", nil);
        self.CZMMView.hidden = YES;
        self.TGSJHBtn.hidden = YES;
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
 
        self.phoneTextField.textColor = HexStringColor(@"#FFFFFF");
        self.phoneTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.phoneTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"请输入邮箱", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.smsCodeTextField.textColor = HexStringColor(@"#FFFFFF");
        self.smsCodeTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.smsCodeTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"smsCodeCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.passwordTextField.textColor = HexStringColor(@"#FFFFFF");
        self.passwordTextField.keyboardAppearance = UIKeyboardAppearanceDark;
        self.passwordTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"modifyNewPasswordCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        
        self.PassLineView.backgroundColor = HexStringColor(@"#313131");
        self.YZMLineView.backgroundColor = HexStringColor(@"#313131");
        self.MMLineView.backgroundColor = HexStringColor(@"#313131");
        [self.smsButton setTitleColor:HexStringColor(@"#707070") forState:UIControlStateDisabled];
    }
    [self setUpUI];

}

- (void)setUpUI {
    
    self.loginButton.layer.cornerRadius = 22;
    self.loginButton.layer.masksToBounds = YES;
    
    self.phoneTextField.delegate = self;
    self.smsCodeTextField.delegate = self;
    
    self.loginButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2];
    [self.loginButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
    self.loginButton.userInteractionEnabled = NO;
    
    if ([self.ChangeType isEqualToString:@"Forget"]) {
        
    }else{
        [self.loginButton setTitle:Localized(@"settingsLogoutConfirmTitle", nil) forState:UIControlStateNormal];
    }
}


- (IBAction)clickSms:(UIButton *)sender {
    if (self.phoneTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"phoneCheckNullTitle", nil) toView:self.view];
        return;
    }
    
    if ([self.ChangeType isEqualToString:@"Forget"]) {
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        [params setObject:self.phoneTextField.text forKey:@"email"];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools registersendbindemailWithParams:params success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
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
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else{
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


- (IBAction)ClickZC:(UIButton *)sender {
    [self.view endEditing:YES];
    if (self.phoneTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"phoneCheckNullTitle", nil) toView:self.view];
        return;
    }
    if (self.smsCodeTextField.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"smsCodeCheckNullTitle", nil) toView:self.view];
        return;
    }

    if ([self.ChangeType isEqualToString:@"Forget"]) {
//        ModifyPasswordViewController *modifyVc = [[ModifyPasswordViewController alloc] init];
//        modifyVc.ChangeType = @"ForgetEmail";
//        modifyVc.phone = self.phoneTextField.text;
//        modifyVc.code = self.smsCodeTextField.text;
//        [self.navigationController pushViewController:modifyVc animated:YES];
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        [params setObject:self.phoneTextField.text forKey:@"email"];
        [params setObject:self.smsCodeTextField.text forKey:@"code"];
        [params setObject:self.passwordTextField.text forKey:@"password"];
        [params setObject:self.passwordTextField.text forKey:@"repassword"];
        
        [HttpTools registereditpassemailWithParams:params success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            LoginModel *model = json;
            if (model.success) {
                // 请求个人信息
                [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                } failure:^(NSError * _Nonnull error) {
                }];
                
                // 存储登录状态
                [UserDefaults setObject:self.phoneTextField.text forKey:kAccountKey];
                [UserDefaults synchronize];
                
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"loginSuccessTitle", nil) toView:self.view];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self dismissViewControllerAnimated:YES completion:nil];
                });
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else{
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        [params setObject:self.phoneTextField.text forKey:@"email"];
        [params setObject:self.smsCodeTextField.text forKey:@"code"];
        
        [HttpTools registerbindemailWithParams:params success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BaseModel *model = json;
            if (model.success) {
                // 请求个人信息
                [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
                    [[NSNotificationCenter defaultCenter] postNotificationName:@"LoginSuccessRefreshNotification" object:nil];
                } failure:^(NSError * _Nonnull error) {
                }];
                
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"modifyPasswordSuccessTitle", nil) toView:self.view];
                
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [self.navigationController popViewControllerAnimated:YES];
                });
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
}

- (void)dealloc{
    if (self.timer) [self.timer invalidate];
    [self endCountDown];
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    //string就是此时输入的那个字符
    //得到输入框的内容
    if (textField == self.phoneTextField) {
        NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        if (toBeString.length>0) {
            if (self.smsCodeTextField.text.length>0) {
                self.loginButton.userInteractionEnabled = YES;
                self.loginButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:1.0];
                [self.loginButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0] forState:UIControlStateNormal];
            }
        }else{
            self.loginButton.userInteractionEnabled = NO;
            self.loginButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2];
            [self.loginButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
        }
    }else{
        NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        if (toBeString.length>0) {
            if (self.phoneTextField.text.length>0) {
                self.loginButton.userInteractionEnabled = YES;
                self.loginButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:1.0];
                [self.loginButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0] forState:UIControlStateNormal];
            }
        }else{
            self.loginButton.userInteractionEnabled = NO;
            self.loginButton.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2];
            [self.loginButton setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
        }
    }
    
    return YES;
}


- (IBAction)ClickBackBtn:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


@end
