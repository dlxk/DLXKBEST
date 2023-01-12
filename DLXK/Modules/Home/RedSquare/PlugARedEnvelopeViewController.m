//
//  PlugARedEnvelopeViewController.m
//  DLXK
//
//  Created by dlxk on 2022/1/6.
//

#import "PlugARedEnvelopeViewController.h"

#import "DynamicChooseBookViewController.h"

@interface PlugARedEnvelopeViewController ()<UITextFieldDelegate>
@property (nonatomic ,strong) UILabel *BookNameLab;

@property (nonatomic ,strong) UILabel *HongBaoTypeLab;
@property (nonatomic,copy) NSString * HongBaoTypeIDStr; //类型id

@property (nonatomic ,strong) UITextField *TotalAmountTextF;

@property (nonatomic ,strong) UITextField *NumberTextF;

@property (nonatomic ,strong) UILabel *MessageLab;
@property (nonatomic,copy) NSString * sloganIDStr; //描述id

@property (nonatomic ,strong) UIButton *FHBBtn;
@end

@implementation PlugARedEnvelopeViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = Localized(@"塞入红包", nil);
    self.view.backgroundColor = [UIColor whiteColor];
    self.BookIDStr = @"";
    [self BuildUI];
    
    // Do any additional setup after loading the view.
}

- (void)BuildUI{
    UIView *view = [[UIView alloc] init];
    view.frame = CGRectMake(35,50,LL_ScreenWidth-70,53);
    view.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0];
    view.layer.cornerRadius = 26.5;
    [self.view addSubview:view];
    
    UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickChooseBook)];
    [view addGestureRecognizer:Otap];
    
    UILabel * LeftLab = [[UILabel alloc]init];
    LeftLab.frame = CGRectMake(24, 0, 100, 53);
    LeftLab.text = Localized(@"作品", nil);
    LeftLab.textColor = HexStringColor(@"#3C3C3C");
    LeftLab.font = kFont(18);
    [view addSubview:LeftLab];
    
    _BookNameLab = [[UILabel alloc]init];
    _BookNameLab.frame = CGRectMake(24, 0, LL_ScreenWidth-70-24-38, 53);
    _BookNameLab.text = Localized(@"请选择", nil);
    _BookNameLab.textColor = HexStringColor(@"#9C9C9C");
    _BookNameLab.font = kFont(18);
    _BookNameLab.textAlignment = 2;
    [view addSubview:_BookNameLab];
    
    UIImageView * RightImgV = [[UIImageView alloc]init];
    RightImgV.frame = CGRectMake(LL_ScreenWidth-70-18-16, 18+3, 12, 12);
    RightImgV.image = [UIImage imageNamed:@"RedEnvelope_icon_Right18"];
    [view addSubview:RightImgV];
    
    if ([self.BookNameStr isEqualToString:@"空"]) {
        
    }else{
        _BookNameLab.text = self.BookNameStr;
        _BookNameLab.textColor = HexStringColor(@"#3C3C3C");
    }
    
    UIView *view2 = [[UIView alloc] init];
    view2.frame = CGRectMake(35,131,LL_ScreenWidth-70,53);
    view2.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0];
    view2.layer.cornerRadius = 26.5;
    [self.view addSubview:view2];
    
    UILabel * LeftLab2 = [[UILabel alloc]init];
    LeftLab2.frame = CGRectMake(24, 0, 100, 53);
    LeftLab2.text = Localized(@"类型", nil);
    LeftLab2.textColor = HexStringColor(@"#3C3C3C");
    LeftLab2.font = kFont(18);
    [view2 addSubview:LeftLab2];
    
    _HongBaoTypeLab = [[UILabel alloc]init];
    _HongBaoTypeLab.frame = CGRectMake(24, 0, LL_ScreenWidth-70-24-38, 53);
    _HongBaoTypeLab.text = Localized(@"请选择", nil);
    _HongBaoTypeLab.textColor = HexStringColor(@"#9C9C9C");
    _HongBaoTypeLab.font = kFont(18);
    _HongBaoTypeLab.textAlignment = 2;
    [view2 addSubview:_HongBaoTypeLab];
    self.HongBaoTypeIDStr = @"未选择";
    
    UIImageView * RightImgV2 = [[UIImageView alloc]init];
    RightImgV2.frame = CGRectMake(LL_ScreenWidth-70-18-16, 18+3, 12, 12);
    RightImgV2.image = [UIImage imageNamed:@"RedEnvelope_icon_Right18"];
    [view2 addSubview:RightImgV2];
    
    UITapGestureRecognizer *Typetap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickChooseType)];
    [view2 addGestureRecognizer:Typetap];
    
    UIView *view3 = [[UIView alloc] init];
    view3.frame = CGRectMake(35,212,LL_ScreenWidth-70,53);
    view3.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0];
    view3.layer.cornerRadius = 26.5;
    [self.view addSubview:view3];
    
    UILabel * LeftLab3 = [[UILabel alloc]init];
    LeftLab3.frame = CGRectMake(24, 0, 100, 53);
    LeftLab3.text = Localized(@"总金额", nil);
    LeftLab3.textColor = HexStringColor(@"#3C3C3C");
    LeftLab3.font = kFont(18);
    [view3 addSubview:LeftLab3];
    
    _TotalAmountTextF = [[UITextField alloc]init];
    _TotalAmountTextF.textColor = HexStringColor(@"#FF544C");
    _TotalAmountTextF.font = kFont(18);
    _TotalAmountTextF.placeholder = Localized(@"填写个数", nil);
    _TotalAmountTextF.userInteractionEnabled = YES;
    _TotalAmountTextF.frame = CGRectMake(24+54, 0, LL_ScreenWidth-70-24-54-90, 53);
    _TotalAmountTextF.delegate = self;
    _TotalAmountTextF.textAlignment = 2;
    [view3 addSubview:_TotalAmountTextF];
    
    UILabel * RightLab3 = [[UILabel alloc]init];
    RightLab3.frame = CGRectMake(LL_ScreenWidth-70-24-54-12, 0, 54+12, 53);
    RightLab3.text = Localized(@"星空币", nil);
    RightLab3.textColor = HexStringColor(@"#3C3C3C");
    RightLab3.font = kFont(18);
    RightLab3.textAlignment = 2;
    [view3 addSubview:RightLab3];
    
    UILabel * JEZJLab = [[UILabel alloc]init];
    JEZJLab.frame = CGRectMake(0, 277, LL_ScreenWidth, 17);
    JEZJLab.text = Localized(@"红包总金额不低于500星空币", nil);
    JEZJLab.textColor = HexStringColor(@"#9C9C9C");
    JEZJLab.font = kFont(12);
    JEZJLab.textAlignment = 1;
    [self.view addSubview:JEZJLab];
    
    UIView *view4 = [[UIView alloc] init];
    view4.frame = CGRectMake(35,320,LL_ScreenWidth-70,53);
    view4.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0];
    view4.layer.cornerRadius = 26.5;
    [self.view addSubview:view4];
    
    UILabel * LeftLab4 = [[UILabel alloc]init];
    LeftLab4.frame = CGRectMake(24, 0, 100, 53);
    LeftLab4.text = Localized(@"个数", nil);
    LeftLab4.textColor = HexStringColor(@"#3C3C3C");
    LeftLab4.font = kFont(18);
    [view4 addSubview:LeftLab4];
    
    _NumberTextF = [[UITextField alloc]init];
    _NumberTextF.textColor = HexStringColor(@"#FF544C");
    _NumberTextF.font = kFont(18);
    _NumberTextF.placeholder = Localized(@"填写个数", nil);
    _NumberTextF.userInteractionEnabled = YES;
    _NumberTextF.frame = CGRectMake(24+54, 0, LL_ScreenWidth-70-24-54-54, 53);
    _NumberTextF.delegate = self;
    _NumberTextF.textAlignment = 2;
    [view4 addSubview:_NumberTextF];
    
    UILabel * RightLab4 = [[UILabel alloc]init];
    RightLab4.frame = CGRectMake(LL_ScreenWidth-70-24-18-12, 0, 18+12, 53);
    RightLab4.text = Localized(@"个", nil);
    RightLab4.textColor = HexStringColor(@"#3C3C3C");
    RightLab4.font = kFont(18);
    RightLab4.textAlignment = 2;
    [view4 addSubview:RightLab4];
    
    UILabel * HBGSZJLab = [[UILabel alloc]init];
    HBGSZJLab.frame = CGRectMake(0, 385, LL_ScreenWidth, 17);
    HBGSZJLab.text = Localized(@"红包个数不低于5个,不多于50个", nil);
    HBGSZJLab.textColor = HexStringColor(@"#9C9C9C");
    HBGSZJLab.font = kFont(12);
    HBGSZJLab.textAlignment = 1;
    [self.view addSubview:HBGSZJLab];
    
    UIView *view5 = [[UIView alloc] init];
    view5.frame = CGRectMake(35,428,LL_ScreenWidth-70,53);
    view5.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0];
    view5.layer.cornerRadius = 26.5;
    [self.view addSubview:view5];
    
    _MessageLab = [[UILabel alloc]init];
    _MessageLab.frame = CGRectMake(24, 0, LL_ScreenWidth-70-24-70, 53);
    _MessageLab.text = Localized(@"向全世界宣告我爱你", nil);
    _MessageLab.textColor = HexStringColor(@"#212121");
    _MessageLab.font = kFont(18);
    _MessageLab.textAlignment = 0;
    [view5 addSubview:_MessageLab];
    self.sloganIDStr = @"1";
    
    UIButton * HYHBtn = [[UIButton alloc]init];
    [HYHBtn setTitle:Localized(@"换一换", nil) forState:UIControlStateNormal];
    [HYHBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    HYHBtn.titleLabel.font = kFont(15);
    [HYHBtn addTarget:self action:@selector(ClickHYHB) forControlEvents:UIControlEventTouchUpInside];
    [view5 addSubview:HYHBtn];
    [HYHBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(view5);
        make.right.equalTo(view5).offset(-24);
        make.height.equalTo(53);
    }];
    
    _FHBBtn = [[UIButton alloc]initWithFrame:CGRectMake(75, 565, LL_ScreenWidth-150, 48)];
    [_FHBBtn setTitle:Localized(@"发红包", nil) forState:UIControlStateNormal];
    [_FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    _FHBBtn.titleLabel.font = BoldFont(18);
    _FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
    _FHBBtn.layer.cornerRadius = 24;
    _FHBBtn.layer.masksToBounds = YES;
    [_FHBBtn addTarget:self action:@selector(ClickFHB) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_FHBBtn];
    
    [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
    self.FHBBtn.alpha = 0.4;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
        self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
        self.FHBBtn.alpha = 1;
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        
        view.backgroundColor = HexStringColor(@"#242424");
        LeftLab.textColor = HexStringColor(@"#FFFFFF");
        _BookNameLab.textColor = HexStringColor(@"#797979");
        RightImgV.image = [UIImage imageNamed:@"RedEnvelope_icon_Right18_Dark"];
        
        view2.backgroundColor = HexStringColor(@"#242424");
        LeftLab2.textColor = HexStringColor(@"#FFFFFF");
        _HongBaoTypeLab.textColor = HexStringColor(@"#797979");
        RightImgV2.image = [UIImage imageNamed:@"RedEnvelope_icon_Right18_Dark"];
        
        view3.backgroundColor = HexStringColor(@"#242424");
        LeftLab3.textColor = HexStringColor(@"#FFFFFF");
        _TotalAmountTextF.textColor = HexStringColor(@"#FFFFFF");
        _TotalAmountTextF.keyboardAppearance = UIKeyboardAppearanceDark;
        _TotalAmountTextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"填写个数", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#494949")}];
        RightLab3.textColor = HexStringColor(@"#FFFFFF");
        JEZJLab.textColor = HexStringColor(@"#999999");
        
        view4.backgroundColor = HexStringColor(@"#242424");
        LeftLab4.textColor = HexStringColor(@"#FFFFFF");
        _NumberTextF.textColor = HexStringColor(@"#FFFFFF");
        _NumberTextF.keyboardAppearance = UIKeyboardAppearanceDark;
        _NumberTextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"填写个数", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#494949")}];
        RightLab4.textColor = HexStringColor(@"#FFFFFF");
        HBGSZJLab.textColor = HexStringColor(@"#999999");
        
        view5.backgroundColor = HexStringColor(@"#242424");
        _MessageLab.textColor = HexStringColor(@"#FFFFFF");
    }
}

- (void)ClickChooseBook{
    DynamicChooseBookViewController *BookVC = [[DynamicChooseBookViewController alloc]init];
    BookVC.ChooseBookType = @"One";
    BookVC.clickSelectBookBlock = ^(NSDictionary * _Nonnull BookDic) {
        self.BookIDStr = [NSString stringWithFormat:@"%@",BookDic[@"BookId"]];
        self.BookNameLab.text = [NSString stringWithFormat:@"%@",BookDic[@"BookName"]];
        self.BookNameLab.textColor = HexStringColor(@"#3C3C3C");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.BookNameLab.textColor = HexStringColor(@"#FFFFFF");
        }
        if (self.NumberTextF.text.length>0&&self.TotalAmountTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    };
    [self.navigationController pushViewController:BookVC animated:YES];
}

- (void)ClickChooseType{
    //选择图片
    UIAlertController *alertC = [UIAlertController alertControllerWithTitle:Localized(@"请红包类型", nil) message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *action1 = [UIAlertAction actionWithTitle:Localized(@"书架", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        self.HongBaoTypeLab.text = Localized(@"书架", nil);
        self.HongBaoTypeLab.textColor = HexStringColor(@"#3C3C3C");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.HongBaoTypeLab.textColor = HexStringColor(@"#FFFFFF");
        }
        self.HongBaoTypeIDStr = @"1";
        if (self.NumberTextF.text.length>0&&self.TotalAmountTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    }];
    UIAlertAction *action2 = [UIAlertAction actionWithTitle:Localized(@"推荐票", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        self.HongBaoTypeLab.text = Localized(@"推荐票", nil);
        self.HongBaoTypeLab.textColor = HexStringColor(@"#3C3C3C");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.HongBaoTypeLab.textColor = HexStringColor(@"#FFFFFF");
        }
        self.HongBaoTypeIDStr = @"2";
        if (self.NumberTextF.text.length>0&&self.TotalAmountTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    }];
    UIAlertAction *action3 = [UIAlertAction actionWithTitle:Localized(@"送礼", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        self.HongBaoTypeLab.text = Localized(@"送礼", nil);
        self.HongBaoTypeLab.textColor = HexStringColor(@"#3C3C3C");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.HongBaoTypeLab.textColor = HexStringColor(@"#FFFFFF");
        }
        self.HongBaoTypeIDStr = @"3";
        if (self.NumberTextF.text.length>0&&self.TotalAmountTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    }];
    UIAlertAction *action4 = [UIAlertAction actionWithTitle:Localized(@"订阅", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        self.HongBaoTypeLab.text = Localized(@"订阅", nil);
        self.HongBaoTypeLab.textColor = HexStringColor(@"#3C3C3C");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.HongBaoTypeLab.textColor = HexStringColor(@"#FFFFFF");
        }
        self.HongBaoTypeIDStr = @"4";
        if (self.NumberTextF.text.length>0&&self.TotalAmountTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    }];
    UIAlertAction *action5 = [UIAlertAction actionWithTitle:Localized(@"新年红包", nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        self.HongBaoTypeLab.text = Localized(@"新年红包", nil);
        self.HongBaoTypeLab.textColor = HexStringColor(@"#3C3C3C");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.HongBaoTypeLab.textColor = HexStringColor(@"#FFFFFF");
        }
        self.HongBaoTypeIDStr = @"6";
        if ([self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]) {
            self.BookNameLab.text = Localized(@"无", nil);
            self.BookNameLab.textColor = HexStringColor(@"#3C3C3C");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                self.BookNameLab.textColor = HexStringColor(@"#FFFFFF");
            }
        }
        if (self.NumberTextF.text.length>0&&self.TotalAmountTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    }];
    UIAlertAction *action6 = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:nil];
    [alertC addAction:action1];
    [alertC addAction:action2];
    [alertC addAction:action3];
    [alertC addAction:action4];
    [alertC addAction:action5];
    [alertC addAction:action6];
    if (IS_PAD) {
        if ([alertC respondsToSelector:@selector(popoverPresentationController)]) {
            alertC.popoverPresentationController.sourceView = self.view; //必须加
            alertC.popoverPresentationController.sourceRect = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight);//可选，我这里加这句代码是为了调整到合适的位置
        }
    }
    [self presentViewController:alertC animated:YES completion:nil];
}

- (void)ClickHYHB{
    if ([self.sloganIDStr isEqualToString:@"1"]) {
        _MessageLab.text = Localized(@"为大大送上我的小心心", nil);
        self.sloganIDStr = @"2";
    }else if ([self.sloganIDStr isEqualToString:@"2"]) {
        _MessageLab.text = Localized(@"种下一个红包能长出更新吗？", nil);
        self.sloganIDStr = @"3";
    }else if ([self.sloganIDStr isEqualToString:@"3"]) {
        _MessageLab.text = Localized(@"拍案叫绝，此文只应天上有！", nil);
        self.sloganIDStr = @"4";
    }else if ([self.sloganIDStr isEqualToString:@"4"]) {
        _MessageLab.text = Localized(@"千金相赠，助大大纸墨风流！", nil);
        self.sloganIDStr = @"5";
    }else if ([self.sloganIDStr isEqualToString:@"5"]) {
        _MessageLab.text = Localized(@"向全世界宣告我爱你", nil);
        self.sloganIDStr = @"1";
    }
}

- (void)ClickFHB{
    if ([self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"请先选择书籍", nil) toView:self.view];
        return;
    }
    if ([self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"请选择红包类型", nil) toView:self.view];
        return;
    }
    if (self.NumberTextF.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"请填写红包个数", nil) toView:self.view];
        return;
    }
    if (self.TotalAmountTextF.text.length == 0) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"请填写红包总金额", nil) toView:self.view];
        return;
    }
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools HongbaoPushWithParams:@{@"bid":self.BookIDStr,
                                       @"money":self.TotalAmountTextF.text,
                                       @"num":self.NumberTextF.text,
                                       @"type":self.HongBaoTypeIDStr,
                                       @"slogan":self.sloganIDStr,
                                     } success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:nil];
            [self.navigationController popViewControllerAnimated:YES];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
    }];
}

#pragma mark ================    textFdelegate   =========================
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {

    //string就是此时输入的那个字符
    //得到输入框的内容
    NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
    
    if (textField == _NumberTextF) {
        if (toBeString.length>0&&_TotalAmountTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    }
    if (textField == _TotalAmountTextF) {
        if (toBeString.length>0&&_NumberTextF.text.length>0&&![self.BookNameLab.text isEqualToString:Localized(@"请选择", nil)]&&![self.HongBaoTypeLab.text isEqualToString:Localized(@"请选择", nil)]) {
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 1;
        }else{
            [self.FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.FHBBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [self.FHBBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.FHBBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.FHBBtn.alpha = 1;
            }
        }
    }
    return YES;
}
@end
