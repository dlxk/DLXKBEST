//
//  NewBindMobileViewController.m
//  DLXK
//
//  Created by dlxk on 2021/12/1.
//

#import "NewBindMobileViewController.h"
#import "SelectAreaViewController.h"
#import "NewBindMobileSecondStepViewController.h"
#import "CountryModel.h"
@interface NewBindMobileViewController ()<UITextFieldDelegate>
@property (nonatomic, strong) UILabel *DQNameLab;

@property (nonatomic, copy) NSString *countryCode;
@property (nonatomic, strong) UILabel *countryCodeLabel;

@property (nonatomic, strong) UITextField * OldPassTextF;

@property (nonatomic, strong) UIButton *loginButton;
@property (nonatomic, strong) UIView *BtnBGView;
@end

@implementation NewBindMobileViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.countryCode = @"886";
    self.navigationItem.title = Localized(@"MyBindMobileTitle", nil);
    
    UILabel * TitleLab = [[UILabel alloc]init];
    TitleLab.text = Localized(@"为了您的账号安全，请绑定手机号", nil);
    TitleLab.textColor = HexStringColor(@"#222222");
    TitleLab.frame = CGRectMake(0, 28, LL_ScreenWidth, 22);
    TitleLab.textAlignment = 1;
    TitleLab.font = kFont(16);
    [self.view addSubview:TitleLab];
    
    UILabel * QDLab = [[UILabel alloc]init];
    QDLab.text = Localized(@"地区", nil);
    QDLab.textColor = HexStringColor(@"#333333");
    QDLab.frame = CGRectMake(18, 70, 62, 46);
    QDLab.textAlignment = 0;
    QDLab.font = kFont(16);
    [self.view addSubview:QDLab];
    
    _DQNameLab = [[UILabel alloc]init];
    _DQNameLab.font = kFont(16);
    _DQNameLab.textColor = HexStringColor(@"#333333");
    _DQNameLab.frame = CGRectMake(18+62, 70, LL_ScreenWidth-36-62, 46);
    [self.view addSubview:_DQNameLab];
    
    UIView * lineView3 = [[UIView alloc]init];
    lineView3.backgroundColor = HexStringColor(@"#F5F5F5");
    lineView3.frame = CGRectMake(18, 70+46, LL_ScreenWidth-36, 1);
    [self.view addSubview:lineView3];
    
    UIView * DQView = [[UIView alloc]init];
    DQView.frame = CGRectMake(18, 70, LL_ScreenWidth-36, 46);
    DQView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:DQView];
    DQView.userInteractionEnabled = YES;
    UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap)];
    [DQView addGestureRecognizer:Otap];
    
    _countryCodeLabel = [[UILabel alloc]init];
    _countryCodeLabel.font = kFont(16);
    _countryCodeLabel.textColor = HexStringColor(@"#222222");
    [self.view addSubview:_countryCodeLabel];
    [_countryCodeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(70+47+18);
        make.left.equalTo(self.view).offset(18);
        make.height.equalTo(46);
    }];
    
    UIButton * ClickCodeBtn = [[UIButton alloc]init];
    [ClickCodeBtn addTarget:self action:@selector(ClickDQBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:ClickCodeBtn];
    [ClickCodeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(70+47+18);
        make.left.equalTo(self.countryCodeLabel);
        make.right.equalTo(self.countryCodeLabel);
        make.height.equalTo(46);
    }];
    
    _OldPassTextF = [[UITextField alloc]init];
    _OldPassTextF.textColor = HexStringColor(@"#212121");
    _OldPassTextF.font = kFont(16);
    _OldPassTextF.placeholder = Localized(@"phoneCheckNullTitle", nil);
    _OldPassTextF.userInteractionEnabled = YES;
    _OldPassTextF.frame = CGRectMake(36, 70+47+18, LL_ScreenWidth-72, 46);
    _OldPassTextF.delegate = self;
    [self.view addSubview:_OldPassTextF];
    
    [_OldPassTextF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(70+47+18);
        make.left.equalTo(self.countryCodeLabel.mas_right).offset(18);
        make.right.equalTo(self.view).offset(-18);
        make.height.equalTo(46);
    }];
    
    UIView * lineView2 = [[UIView alloc]init];
    lineView2.backgroundColor = HexStringColor(@"#F5F5F5");
    lineView2.frame = CGRectMake(18, 70+47+18+46, LL_ScreenWidth-36, 1);
    [self.view addSubview:lineView2];
    
    self.BtnBGView = [[UIView alloc]init];
    self.BtnBGView.frame = CGRectMake(18, 184+47, LL_ScreenWidth-36, 47);
    [self.view addSubview:self.BtnBGView];
    
    CAGradientLayer *gl = [CAGradientLayer layer];
    gl.frame = CGRectMake(0,0,screenWidth - 36,47);
    gl.startPoint = CGPointMake(0.5, 0);
    gl.endPoint = CGPointMake(0.5, 1);
    gl.colors = @[(__bridge id)[UIColor colorWithRed:255/255.0 green:147/255.0 blue:147/255.0 alpha:1.0].CGColor,(__bridge id)[UIColor colorWithRed:255/255.0 green:92/255.0 blue:92/255.0 alpha:1.0].CGColor];
    gl.locations = @[@(0),@(1.0f)];
    [self.BtnBGView.layer addSublayer:gl];

    self.BtnBGView.layer.cornerRadius = 23.5;
    self.BtnBGView.layer.masksToBounds = YES;
    
    self.loginButton = [[UIButton alloc]init];
    [self.loginButton setTitle:Localized(@"获取验证码", nil) forState:UIControlStateNormal];
    [self.loginButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    self.loginButton.titleLabel.font = kFont(18);
    self.loginButton.frame = CGRectMake(18, 184+47, LL_ScreenWidth-36, 47);
    [self.loginButton addTarget:self action:@selector(ClickSZXMM) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.loginButton];
    self.loginButton.layer.cornerRadius = 23.5;
    self.loginButton.layer.masksToBounds = YES;
    self.loginButton.backgroundColor = HexStringColor(@"#CCCCCC");
    self.loginButton.userInteractionEnabled = NO;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"1F1F1F");
        TitleLab.textColor = HexStringColor(@"#FFFFFF");
        QDLab.textColor = HexStringColor(@"#FFFFFF");
        lineView3.backgroundColor = HexStringColor(@"#313131");
        _countryCodeLabel.textColor = HexStringColor(@"#FFFFFF");
        _DQNameLab.textColor = HexStringColor(@"#FFFFFF");
        _OldPassTextF.textColor = HexStringColor(@"#FFFFFF");
        lineView2.backgroundColor = HexStringColor(@"#313131");
        _OldPassTextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"phoneCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        _OldPassTextF.keyboardAppearance = UIKeyboardAppearanceDark;
    }
    [self loadCountryCode];
    // Do any additional setup after loading the view.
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

- (void)ClickDQBtn{
    SelectAreaViewController *vc = [[SelectAreaViewController alloc]init];
    
    vc.CountryCodeBlock = ^(NSString *countryCodeStr,NSString *IDStr,NSString *AreaStr) {
        self.countryCodeLabel.text = [NSString stringWithFormat:@"+%@",countryCodeStr];
        self.countryCode = countryCodeStr;
        self.DQNameLab.text = AreaStr;
    };
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)ClickSZXMM{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.countryCode forKey:@"country"];
    [params setObject:self.OldPassTextF.text forKey:@"phone"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getRegisterSmsCodeWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        BaseModel *model = json;
        if (model.success) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"smsCodeHasSendTitle", nil) toView:self.view];
            NewBindMobileSecondStepViewController *vc = [[NewBindMobileSecondStepViewController alloc]init];
            vc.PhoneStr = self.OldPassTextF.text;
            vc.countryCode = self.countryCode;
            [self.navigationController pushViewController:vc animated:YES];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)loadCountryCode {
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getCountryCodeWithParams:@{} success:^(id  _Nonnull json) {
        CountryModel *model = json;
        if (model.country.length > 0) {
            self.countryCode = model.country;
            self.DQNameLab.text = @"中国大陆";
        } else {
            self.countryCode = @"86";
            self.DQNameLab.text = @"中国大陆";
        }
        self.countryCodeLabel.text = [NSString stringWithFormat:@"+%@", self.countryCode];
        [MBProgressHUD an_hideHudForView:self.view];
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    //string就是此时输入的那个字符
    //得到输入框的内容
    NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
    if (toBeString.length>0) {
        self.loginButton.backgroundColor = [UIColor clearColor];
        self.loginButton.userInteractionEnabled = YES;
    }else{
        self.loginButton.backgroundColor = HexStringColor(@"#CCCCCC");
        self.loginButton.userInteractionEnabled = NO;
    }
    
    return YES;
}
@end
