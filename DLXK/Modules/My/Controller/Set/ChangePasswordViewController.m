//
//  ChangePasswordViewController.m
//  DLXK
//
//  Created by dlxk on 2021/12/2.
//

#import "ChangePasswordViewController.h"

@interface ChangePasswordViewController ()<UITextFieldDelegate>

@property (nonatomic, strong) UITextField * NewPassTextF;

@property (nonatomic, strong) UITextField * OldPassTextF;

@property (nonatomic, strong) UIButton *loginButton;
@property (nonatomic, strong) UIView *BtnBGView;
@end

@implementation ChangePasswordViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = Localized(@"modifyPasswordPageTitle", nil);
    
    _NewPassTextF = [[UITextField alloc]init];
    _NewPassTextF.textColor = HexStringColor(@"#212121");
    _NewPassTextF.font = kFont(16);
    _NewPassTextF.placeholder = Localized(@"modifyNewPasswordCheckNullTitle", nil);
    _NewPassTextF.userInteractionEnabled = YES;
    _NewPassTextF.frame = CGRectMake(36, 0, LL_ScreenWidth-72, 70);
    _NewPassTextF.delegate = self;
    [self.view addSubview:_NewPassTextF];
    
    UIView * lineView = [[UIView alloc]init];
    lineView.backgroundColor = HexStringColor(@"#F5F5F5");
    lineView.frame = CGRectMake(36, 70, LL_ScreenWidth-72, 1);
    [self.view addSubview:lineView];
    
    _OldPassTextF = [[UITextField alloc]init];
    _OldPassTextF.textColor = HexStringColor(@"#212121");
    _OldPassTextF.font = kFont(16);
    _OldPassTextF.placeholder = Localized(@"modifyConfirmPasswordCheckNullTitle", nil);
    _OldPassTextF.userInteractionEnabled = YES;
    _OldPassTextF.frame = CGRectMake(36, 70, LL_ScreenWidth-72, 70);
    _OldPassTextF.delegate = self;
    [self.view addSubview:_OldPassTextF];
    
    UIView * lineView2 = [[UIView alloc]init];
    lineView2.backgroundColor = HexStringColor(@"#F5F5F5");
    lineView2.frame = CGRectMake(36, 70, LL_ScreenWidth-72, 1);
    [self.view addSubview:lineView2];
    
    self.BtnBGView = [[UIView alloc]init];
    self.BtnBGView.frame = CGRectMake(36, 184, LL_ScreenWidth-72, 47);
    [self.view addSubview:self.BtnBGView];
    
    CAGradientLayer *gl = [CAGradientLayer layer];
    gl.frame = CGRectMake(0,0,screenWidth - 72,47);
    gl.startPoint = CGPointMake(0.5, 0);
    gl.endPoint = CGPointMake(0.5, 1);
    gl.colors = @[(__bridge id)[UIColor colorWithRed:255/255.0 green:147/255.0 blue:147/255.0 alpha:1.0].CGColor,(__bridge id)[UIColor colorWithRed:255/255.0 green:92/255.0 blue:92/255.0 alpha:1.0].CGColor];
    gl.locations = @[@(0),@(1.0f)];
    [self.BtnBGView.layer addSublayer:gl];

    self.BtnBGView.layer.cornerRadius = 23.5;
    self.BtnBGView.layer.masksToBounds = YES;
    
    self.loginButton = [[UIButton alloc]init];
    [self.loginButton setTitle:Localized(@"设置新密码", nil) forState:UIControlStateNormal];
    [self.loginButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    self.loginButton.titleLabel.font = kFont(18);
    self.loginButton.frame = CGRectMake(36, 184, LL_ScreenWidth-72, 47);
    [self.loginButton addTarget:self action:@selector(ClickSZXMM) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.loginButton];
    self.loginButton.layer.cornerRadius = 23.5;
    self.loginButton.layer.masksToBounds = YES;
    self.loginButton.backgroundColor = HexStringColor(@"#CCCCCC");
    self.loginButton.userInteractionEnabled = NO;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"1F1F1F");
        _NewPassTextF.textColor = HexStringColor(@"#FFFFFF");
        _OldPassTextF.textColor = HexStringColor(@"#FFFFFF");
        lineView2.backgroundColor = HexStringColor(@"#313131");
        _NewPassTextF.keyboardAppearance = UIKeyboardAppearanceDark;
        _OldPassTextF.keyboardAppearance = UIKeyboardAppearanceDark;
        
        _NewPassTextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"modifyNewPasswordCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
        _OldPassTextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"modifyConfirmPasswordCheckNullTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
    }
    // Do any additional setup after loading the view.
}

- (void)ClickSZXMM{
    
}


- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    //string就是此时输入的那个字符
    //得到输入框的内容
    if (textField == self.OldPassTextF) {
        NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        if (toBeString.length>0) {
            if (self.NewPassTextF.text.length>0) {
                self.loginButton.backgroundColor = [UIColor clearColor];
                self.loginButton.userInteractionEnabled = YES;
            }
        }else{
            self.loginButton.backgroundColor = HexStringColor(@"#CCCCCC");
            self.loginButton.userInteractionEnabled = NO;
        }
    }else{
        NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        if (toBeString.length>0) {
            if (self.OldPassTextF.text.length>0) {
                self.loginButton.backgroundColor = [UIColor clearColor];
                self.loginButton.userInteractionEnabled = YES;
            }
        }else{
            self.loginButton.backgroundColor = HexStringColor(@"#CCCCCC");
            self.loginButton.userInteractionEnabled = NO;
        }
    }
    
    return YES;
}

@end
