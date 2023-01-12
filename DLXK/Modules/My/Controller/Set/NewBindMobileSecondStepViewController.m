//
//  NewBindMobileSecondStepViewController.m
//  DLXK
//
//  Created by dlxk on 2021/12/2.
//

#import "NewBindMobileSecondStepViewController.h"

@interface NewBindMobileSecondStepViewController ()<UITextFieldDelegate>
@property (nonatomic, strong) UILabel * FirstLab;
@property (nonatomic, strong) UILabel * TwoLab;
@property (nonatomic, strong) UILabel * ThreeLab;
@property (nonatomic, strong) UILabel * FourLab;

@property (nonatomic, strong) UITextField * textField;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) NSTimeInterval timeInterval;
@property (nonatomic, strong) UIButton * YuYinYZMBtn;

@end

@implementation NewBindMobileSecondStepViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.navigationItem.title = Localized(@"MyBindMobileTitle", nil);
    
    UILabel * TitleLab = [[UILabel alloc]init];
    TitleLab.text = Localized(@"请输入验证码", nil);
    TitleLab.textColor = HexStringColor(@"#222222");
    TitleLab.frame = CGRectMake(36, 36, LL_ScreenWidth, 33);
    TitleLab.font = kFont(24);
    [self.view addSubview:TitleLab];
    
    UILabel * YFSLab = [[UILabel alloc]init];
    if (self.PhoneStr.length>8) {
        NSString *QMsub = [self.PhoneStr substringWithRange:NSMakeRange(0, self.PhoneStr.length-8)];
        NSString *HMsub = [self.PhoneStr substringWithRange:NSMakeRange(self.PhoneStr.length-4, 4)];
        YFSLab.text = [NSString stringWithFormat:@"已发送验证码到 +%@ %@****%@",self.countryCode,QMsub,HMsub];
    }else{
        YFSLab.text = [NSString stringWithFormat:@"已发送验证码到 +%@ %@",self.countryCode,self.PhoneStr];
    }
    YFSLab.textColor = HexStringColor(@"#222222");
    YFSLab.frame = CGRectMake(36, 87, LL_ScreenWidth, 22);
    YFSLab.textAlignment = 0;
    YFSLab.font = kFont(16);
    [self.view addSubview:YFSLab];
    
    UIView *Lineview = [[UIView alloc] init];
    Lineview.frame = CGRectMake(LL_ScaleWidth(37),221,LL_ScaleWidth(64),1);
    Lineview.backgroundColor = HexStringColor(@"#9C9C9C");
    [self.view addSubview:Lineview];
    
    UIView *Lineview2 = [[UIView alloc] init];
    Lineview2.frame = CGRectMake(LL_ScaleWidth(128),221,LL_ScaleWidth(64),1);
    Lineview2.backgroundColor = HexStringColor(@"#9C9C9C");
    [self.view addSubview:Lineview2];
    
    UIView *Lineview3 = [[UIView alloc] init];
    Lineview3.frame = CGRectMake(LL_ScaleWidth(221),221,LL_ScaleWidth(64),1);
    Lineview3.backgroundColor = HexStringColor(@"#9C9C9C");
    [self.view addSubview:Lineview3];
    
    UIView *Lineview4 = [[UIView alloc] init];
    Lineview4.frame = CGRectMake(LL_ScaleWidth(314),221,LL_ScaleWidth(64),1);
    Lineview4.backgroundColor = HexStringColor(@"#9C9C9C");
    [self.view addSubview:Lineview4];
    
    _FirstLab = [[UILabel alloc]init];
    _FirstLab.frame = CGRectMake(LL_ScaleWidth(37),163,LL_ScaleWidth(64),42);
    _FirstLab.textColor = HexStringColor(@"#222222");
    _FirstLab.textAlignment = 1;
    _FirstLab.font = kFont(30);
    [self.view addSubview:_FirstLab];
    
    _TwoLab = [[UILabel alloc]init];
    _TwoLab.frame = CGRectMake(LL_ScaleWidth(128),163,LL_ScaleWidth(64),42);
    _TwoLab.textColor = HexStringColor(@"#222222");
    _TwoLab.textAlignment = 1;
    _TwoLab.font = kFont(30);
    [self.view addSubview:_TwoLab];
    
    _ThreeLab = [[UILabel alloc]init];
    _ThreeLab.frame = CGRectMake(LL_ScaleWidth(221),163,LL_ScaleWidth(64),42);
    _ThreeLab.textColor = HexStringColor(@"#222222");
    _ThreeLab.textAlignment = 1;
    _ThreeLab.font = kFont(30);
    [self.view addSubview:_ThreeLab];
    
    _FourLab = [[UILabel alloc]init];
    _FourLab.frame = CGRectMake(LL_ScaleWidth(314),163,LL_ScaleWidth(64),42);
    _FourLab.textColor = HexStringColor(@"#222222");
    _FourLab.textAlignment = 1;
    _FourLab.font = kFont(30);
    [self.view addSubview:_FourLab];
    
    _textField = [[UITextField alloc] initWithFrame:CGRectMake(0, 163, LL_ScreenWidth, 59)];
    _textField.backgroundColor = [UIColor clearColor];
    //输入的文字颜色为白色
    _textField.textColor = [UIColor clearColor];
    //输入框光标的颜色为白色
    _textField.tintColor = [UIColor clearColor];
    _textField.delegate = self;
    _textField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _textField.keyboardType = UIKeyboardTypeNumberPad;
//    _textField.layer.borderColor = [[UIColor grayColor] CGColor];
//    _textField.layer.borderWidth = 1;
    [_textField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    [self.view addSubview:_textField];
    
    _YuYinYZMBtn = [[UIButton alloc]init];
    _YuYinYZMBtn.titleLabel.font = kFont(14);
    _YuYinYZMBtn.frame = CGRectMake(0, 163+59+15, LL_ScreenWidth, 40);
    NSString * ShowStr = [NSString stringWithFormat:@"%@%@",Localized(@"收不到短信？试试", nil),Localized(@"语音验证码", nil)];
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#9C9C9C") range:NSMakeRange(0,Localized(@"收不到短信？试试", nil).length)];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(Localized(@"收不到短信？试试", nil).length,ShowStr.length -Localized(@"收不到短信？试试", nil).length)];
    [self.YuYinYZMBtn setAttributedTitle:Availatt forState:UIControlStateNormal];
    [_YuYinYZMBtn addTarget:self action:@selector(ClickYuYinBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_YuYinYZMBtn];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"1F1F1F");
        TitleLab.textColor = HexStringColor(@"#FFFFFF");
        YFSLab.textColor = HexStringColor(@"#FFFFFF");
        Lineview.backgroundColor = HexStringColor(@"#313131");
        _FirstLab.textColor = HexStringColor(@"#FFFFFF");
        _TwoLab.textColor = HexStringColor(@"#FFFFFF");
        _ThreeLab.textColor = HexStringColor(@"#FFFFFF");
        _FourLab.textColor = HexStringColor(@"#FFFFFF");
        Lineview2.backgroundColor = HexStringColor(@"#313131");
        Lineview3.backgroundColor = HexStringColor(@"#313131");
        Lineview4.backgroundColor = HexStringColor(@"#313131");
        _textField.textColor = HexStringColor(@"#FFFFFF");
        _textField.keyboardAppearance = UIKeyboardAppearanceDark;
    }
    // Do any additional setup after loading the view.
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{
    NSLog(@"变化%@", string);
    if([string isEqualToString:@"\n"]) {
        //按回车关闭键盘
        [textField resignFirstResponder];
        return NO;
    } else if(string.length == 0) {
        //判断是不是删除键
        return YES;
    }
    else if(textField.text.length >= 4) {
        //输入的字符个数大于4，则无法继续输入，返回NO表示禁止输入
        return NO;
    } else {
        return YES;
    }
}

/**
 *  重置显示的点
 */
- (void)textFieldDidChange:(UITextField *)textField
{
    NSLog(@"%@", textField.text);
    if (textField.text.length == 0) {
        _FirstLab.text = @"";
        _TwoLab.text = @"";
        _ThreeLab.text = @"";
        _FourLab.text = @"";
    }
    if (textField.text.length == 1) {
        _FirstLab.text = textField.text;
        _TwoLab.text = @"";
        _ThreeLab.text = @"";
        _FourLab.text = @"";
    }
    if (textField.text.length == 2) {
        _FirstLab.text = [textField.text substringWithRange:NSMakeRange(0, 1)];
        _TwoLab.text = [textField.text substringWithRange:NSMakeRange(1, 1)];
        _ThreeLab.text = @"";
        _FourLab.text = @"";
    }
    if (textField.text.length == 3) {
        _FirstLab.text = [textField.text substringWithRange:NSMakeRange(0, 1)];
        _TwoLab.text = [textField.text substringWithRange:NSMakeRange(1, 1)];
        _ThreeLab.text = [textField.text substringWithRange:NSMakeRange(2, 1)];
        _FourLab.text = @"";
    }
    if (textField.text.length == 4) {
        _FirstLab.text = [textField.text substringWithRange:NSMakeRange(0, 1)];
        _TwoLab.text = [textField.text substringWithRange:NSMakeRange(1, 1)];
        _ThreeLab.text = [textField.text substringWithRange:NSMakeRange(2, 1)];
        _FourLab.text = [textField.text substringWithRange:NSMakeRange(3, 1)];
        [self BDSJH];
    }
}

- (void)BDSJH{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.countryCode forKey:@"country"];
    [params setObject:self.PhoneStr forKey:@"phone"];
    [params setObject:self.textField.text forKey:@"code"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools RegisterbindWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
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
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)ClickYuYinBtn{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.countryCode forKey:@"country"];
    [params setObject:self.PhoneStr  forKey:@"phone"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools RegistersendvoiceWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            self.YuYinYZMBtn.enabled = NO;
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
}

- (void)dealloc{
    if (self.timer) [self.timer invalidate];
    [self YuYinEnd];
}

@end
