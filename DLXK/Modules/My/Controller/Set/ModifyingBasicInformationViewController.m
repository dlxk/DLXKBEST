//
//  ModifyingBasicInformationViewController.m
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import "ModifyingBasicInformationViewController.h"

@interface ModifyingBasicInformationViewController ()<UITextViewDelegate>

@property (nonatomic,strong) UITextField * PhonetextF;

@property (nonatomic,strong) UITextView * FeedbackContentTextView;

@property (nonatomic,strong) UILabel * TextViewPlaceholderLabel;

@property (nonatomic, strong) UILabel *SizeLab;
@end

@implementation ModifyingBasicInformationViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    UIButton * PrepaidphonerecordsBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [PrepaidphonerecordsBtn setTitle:Localized(@"保存", nil) forState:UIControlStateNormal];
    PrepaidphonerecordsBtn.titleLabel.font = kFont(20);
    [PrepaidphonerecordsBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    CGRect namerect = [Localized(@"保存", nil)  boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(20)} context:nil];
    PrepaidphonerecordsBtn.frame = CGRectMake(LL_ScreenWidth-namerect.size.width-15-2, LL_StatusBarHeight, namerect.size.width+2, 44);
    [PrepaidphonerecordsBtn addTarget:self action:@selector(SaveBtn) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]initWithCustomView:PrepaidphonerecordsBtn];
    
    if ([self.ModifyingType isEqualToString:@"1"]) {
        [self buildnameUI];
    }else if ([self.ModifyingType isEqualToString:@"2"]) {
        [self buildsignatureUI];
    }else if ([self.ModifyingType isEqualToString:@"3"]) {
        [self buildCityUI];
    }
    // Do any additional setup after loading the view.
}

#pragma mark 修改签名 Save
- (void)buildsignatureUI{
    self.navigationItem.title = Localized(@"更改签名", nil);
    
    self.FeedbackContentTextView = [[UITextView alloc] initWithFrame:CGRectMake(13, 59, LL_ScreenWidth-26, 40)];
    self.FeedbackContentTextView.backgroundColor = [UIColor whiteColor];
    //字体
    self.FeedbackContentTextView.font = kFont(14);
    //    //对齐
    //    textView.textAlignment = NSTextAlignmentCenter;
    //字体颜色
    self.FeedbackContentTextView.textColor = HexStringColor(@"#212121");
    //允许编辑
    self.FeedbackContentTextView.editable = YES;
    //用户交互     ///////若想有滚动条 不能交互 上为No，下为Yes
    self.FeedbackContentTextView.userInteractionEnabled = YES; ///
    self.FeedbackContentTextView.delegate = self;
    [self.view addSubview:self.FeedbackContentTextView];
    
//    [self.FeedbackContentTextView mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.view).offset(13);
//        make.top.equalTo(self.view).offset(18+30);
//        make.width.equalTo(LL_ScreenWidth-26);
//        make.height.equalTo(100);
//    }];
    
    self.TextViewPlaceholderLabel = [[UILabel alloc]init];
    self.TextViewPlaceholderLabel.text = Localized(@"个性签名在这里输入",nil);
    self.TextViewPlaceholderLabel.frame = CGRectMake(18, 18, LL_ScreenWidth-30, 22);
    self.TextViewPlaceholderLabel.textColor = HexStringColor(@"#6C6C6C");
    self.TextViewPlaceholderLabel.numberOfLines = 0;
    self.TextViewPlaceholderLabel.font = kFont(16);
    [self.view addSubview:self.TextViewPlaceholderLabel];
    
    
    _SizeLab = [[UILabel alloc]init];
    _SizeLab.textColor = HexStringColor(@"#9C9C9C");
    _SizeLab.font = kFont(12);
    _SizeLab.frame  = CGRectMake(18, 82, LL_ScreenWidth-36, 17);
    _SizeLab.text = @"0/30";
    _SizeLab.textAlignment = 2;
    [self.view addSubview:_SizeLab];
    
    UIView* markLabel = [[UIView alloc]initWithFrame:CGRectMake(18, 105, LL_ScreenWidth-36, 1)];
    markLabel.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:markLabel];
    
    UILabel *prlabel = [[UILabel alloc]init];
    prlabel.textColor = HexStringColor(@"#9C9C9C");
    prlabel.font = kFont(12);
    prlabel.frame  = CGRectMake(18, 118, LL_ScreenWidth-36, 17);
    prlabel.text = Localized(@"用签名介绍下你自己吧。", nil);
    [self.view addSubview:prlabel];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.FeedbackContentTextView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.FeedbackContentTextView.keyboardAppearance = UIKeyboardAppearanceDark;
        self.FeedbackContentTextView.textColor = HexStringColor(@"#FFFFFF");
        self.TextViewPlaceholderLabel.textColor = HexStringColor(@"#FFFFFF");
        _SizeLab.textColor = HexStringColor(@"#919191");
        markLabel.backgroundColor = HexStringColor(@"#313131");
        prlabel.textColor = HexStringColor(@"#A7A7A7");
    }
}

#pragma mark 修改昵称 Save
- (void)buildnameUI{
    self.navigationItem.title = Localized(@"更改昵称",nil);

    _PhonetextF = [[UITextField alloc]init];
    _PhonetextF.textColor = HexStringColor(@"#212121");
    _PhonetextF.font = kFont(18);
    _PhonetextF.text = self.SetStr;
    _PhonetextF.userInteractionEnabled = YES;
    [self.view addSubview:_PhonetextF];
    
    [_PhonetextF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(0);
        make.right.equalTo(self.view).offset(-18);
        make.left.equalTo(self.view).offset(18);
        make.height.equalTo(61);
    }];
    
    UIView* markLabel = [[UIView alloc]initWithFrame:CGRectMake(18,  61, LL_ScreenWidth-36, 1)];
    markLabel.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:markLabel];
    
    UILabel *prlabel = [[UILabel alloc]init];
    prlabel.textColor = HexStringColor(@"#9C9C9C");
    prlabel.font = kFont(14);
    prlabel.frame  = CGRectMake(18,  79, LL_ScreenWidth-36, 20);
    prlabel.text = Localized(@"好名字可以让你的朋友更容易记住你。", nil);
    [self.view addSubview:prlabel];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.PhonetextF.textColor = HexStringColor(@"#FFFFFF");
        self.PhonetextF.keyboardAppearance = UIKeyboardAppearanceDark;
        markLabel.backgroundColor = HexStringColor(@"#313131");
        prlabel.textColor = HexStringColor(@"#A7A7A7");
    }
}

- (void)buildCityUI{
    self.navigationItem.title = Localized(@"更改城市",nil);

    _PhonetextF = [[UITextField alloc]init];
    _PhonetextF.textColor = HexStringColor(@"#212121");
    _PhonetextF.font = kFont(18);
    _PhonetextF.text = self.SetStr;
    _PhonetextF.userInteractionEnabled = YES;
    _PhonetextF.placeholder = Localized(@"请输入城市名",nil);
    [self.view addSubview:_PhonetextF];
    
    [_PhonetextF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(0);
        make.right.equalTo(self.view).offset(-18);
        make.left.equalTo(self.view).offset(18);
        make.height.equalTo(61);
    }];
    
    UIView* markLabel = [[UIView alloc]initWithFrame:CGRectMake(18,  61, LL_ScreenWidth-36, 1)];
    markLabel.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:markLabel];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.PhonetextF.textColor = HexStringColor(@"#FFFFFF");
        self.PhonetextF.keyboardAppearance = UIKeyboardAppearanceDark;
        markLabel.backgroundColor = HexStringColor(@"#313131");
        _PhonetextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"请输入城市名", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
    }
}

#pragma mark Save
- (void)SaveBtn{
    if ([self.ModifyingType isEqualToString:@"1"]) {
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        [params setObject:self.PhonetextF.text forKey:@"nick"];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools updateUserInfoWithParams:params success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BaseModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:@"保存成功！" toView:self.view];
                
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
    }else if ([self.ModifyingType isEqualToString:@"2"]) {
        if (self.FeedbackContentTextView.text.length>30) {
            [MBProgressHUD an_showMessage:@"签名在30字以内" toView:self.view];
            return;
        }
        
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        [params setObject:[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].nick] forKey:@"nick"];
        [params setObject:self.FeedbackContentTextView.text forKey:@"sign"];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools updateUserInfoWithParams:params success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BaseModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:@"保存成功！" toView:self.view];
                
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
    }else if ([self.ModifyingType isEqualToString:@"3"]) {
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        [params setObject:[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].nick] forKey:@"nick"];
        [params setObject:self.PhonetextF.text forKey:@"city"];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools updateUserInfoWithParams:params success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BaseModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:@"保存成功！" toView:self.view];
                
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

-(void)textViewDidChange:(UITextView *)textView
{
    //    self.examineText =  textView.text;
    
//    CGRect frame = textView.frame;
//    CGSize constraintSize = CGSizeMake(frame.size.width, MAXFLOAT);
//    CGSize size = [textView sizeThatFits:constraintSize];
//    [self.FeedbackContentTextView mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.view).offset(13);
//        make.top.equalTo(self.view).offset(18+30);
//        make.width.equalTo(LL_ScreenWidth-26);
//        make.height.equalTo(size.height);
//    }];
    
    if (textView.text.length == 0) {
//        self.TextViewPlaceholderLabel.text = Localized(@"个性签名在这里输入",nil);
        self.SizeLab.text = @"0/30";
    }else{
//        self.TextViewPlaceholderLabel.text = @"";
        self.SizeLab.text = [NSString stringWithFormat:@"%lu/30",(unsigned long)textView.text.length];
    }
}
@end
