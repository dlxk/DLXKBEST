//
//  ReadFirstPageViewController.m
//  DLXK
//
//  Created by dlxk on 2021/6/10.
//

#import "ReadFirstPageViewController.h"
@interface ReadFirstPageViewController ()
@property (nonatomic ,strong)UIView *BookCoverBGView;
@property (nonatomic ,strong)UIImageView *BookCoverImgView;

@property (nonatomic ,strong)UILabel *BookNameLab;
@property (nonatomic ,strong)UILabel *BookAuthorLab;
@property (nonatomic ,strong)UILabel *BookRemarkLab;

@property (nonatomic ,strong)UILabel *BookTypeLab;
@property (nonatomic ,strong)UILabel *BookAllSizeLab;
@property (nonatomic ,strong)UILabel *BookSJTimeLab;

@property (nonatomic ,strong)UILabel *BookStateLab;

@property (nonatomic ,strong)UIImageView *MainBackgroundView;
@property (nonatomic ,strong)UIImageView *coverSELFViewVIew;

@end

@implementation ReadFirstPageViewController

//- (void)viewWillAppear:(BOOL)animated {
//    [super viewWillAppear:animated];
//    [self.navigationController setNavigationBarHidden:YES animated:NO];
//}
//
//- (void)viewWillDisappear:(BOOL)animated {
//    [super viewWillDisappear:animated];
//    [self.navigationController setNavigationBarHidden:NO animated:NO];
//}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self BuildUI];
    
    UIImageView * LeftBackImg = [[UIImageView alloc]initWithFrame:CGRectMake(16, LL_StatusBarHeight+12, 20,20)];
    LeftBackImg.image = [UIImage imageNamed:@"ml_nav_back"];
    [self.view addSubview:LeftBackImg];
    
    UIButton * BackBtn = [[UIButton alloc]init];
    BackBtn.frame = CGRectMake(16, LL_StatusBarHeight, self.view.ZH_width-44-150,44);
    BackBtn.backgroundColor = [UIColor clearColor];
    [BackBtn addTarget:self action:@selector(ClickTopLeftBackBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:BackBtn];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
    [self.view addGestureRecognizer:tap];
        
    // Do any additional setup after loading the view.
}

- (void)ClickTopLeftBackBtn{
    if ([self.delegate respondsToSelector:@selector(ReadFirstPageClickLeftBackBtn)]) {
        [self.delegate ReadFirstPageClickLeftBackBtn];
    }
}

-(void)tap:(UITapGestureRecognizer *)tap
{
    CGPoint point = [tap locationInView:self.view];
    CGFloat width = self.view.ZH_width/3;
    if (point.x>2*width){
        if ([self.delegate respondsToSelector:@selector(ReadFirstPagenextPage)]) {
            [self.delegate ReadFirstPagenextPage];
        }
    }
}

- (void)BuildUI{
    [self.view addSubview:self.MainBackgroundView];
    
    _BookCoverBGView = [[UIView alloc]init];
    _BookCoverBGView.frame = CGRectMake(LL_ScreenWidth/2.0-62.5, LL_StatusBarHeight+LL_ScaleHeight(75), 125, 168);
    [self.MainBackgroundView addSubview:_BookCoverBGView];
    _BookCoverBGView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.08].CGColor;
    _BookCoverBGView.layer.shadowOffset = CGSizeMake(4,4);
    _BookCoverBGView.layer.shadowRadius = 40;
    _BookCoverBGView.layer.shadowOpacity = 1;
    _BookCoverBGView.layer.cornerRadius = 6;
    
    _BookCoverImgView = [[UIImageView alloc]init];
    _BookCoverImgView.frame = CGRectMake(0, 0, 125, 168);
    [self.BookCoverBGView addSubview:_BookCoverImgView];
    _BookCoverImgView.layer.cornerRadius = 6;
    _BookCoverImgView.layer.masksToBounds = YES;
    [_BookCoverImgView loadImageWithUrl:_BookMessageModel.cover placeHolder:@"cover_defaultW108"];
    
    _BookNameLab = [[UILabel alloc]initWithFrame:CGRectMake(0, _BookCoverBGView.ZH_bottom + LL_ScaleHeight(18), LL_ScreenWidth, 25)];
    _BookNameLab.font = BoldFont(18);
    _BookNameLab.textAlignment = 1;
    [self.MainBackgroundView addSubview:_BookNameLab];
    _BookNameLab.text = _BookMessageModel.title;
    
    _BookAuthorLab = [[UILabel alloc]initWithFrame:CGRectMake(0, _BookNameLab.ZH_bottom + LL_ScaleHeight(10), LL_ScreenWidth, 20)];
    _BookAuthorLab.font = kFont(14);
    _BookAuthorLab.textAlignment = 1;
    [self.MainBackgroundView addSubview:_BookAuthorLab];
    _BookAuthorLab.text = _BookMessageModel.author;
    
    _BookRemarkLab = [[UILabel alloc]initWithFrame:CGRectMake(85, _BookAuthorLab.ZH_bottom + LL_ScaleHeight(14), LL_ScreenWidth-170, 20)];
    _BookRemarkLab.font = kFont(14);
    _BookRemarkLab.textAlignment = 1;
    _BookRemarkLab.numberOfLines = 0;
    [self.MainBackgroundView addSubview:_BookRemarkLab];
    _BookRemarkLab.text = [NSString stringWithFormat:@"”%@“",_BookMessageModel.remark];
    
    [_BookRemarkLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_BookAuthorLab.mas_bottom).offset(LL_ScaleHeight(14));
        make.left.equalTo(self.MainBackgroundView).offset(85);
        make.width.equalTo(LL_ScreenWidth-170);
    }];
    
    
    UILabel * BQLab = [[UILabel alloc]initWithFrame:CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-LL_ScaleHeight(94)-17, LL_ScreenWidth, 17)];
    BQLab.font = kFont(12);
    BQLab.textAlignment = 1;
    BQLab.text = Localized(@"banQuanSuoYouTipsTitle", nil);
    [self.MainBackgroundView addSubview:BQLab];
    
    UILabel * ZZYFXLab = [[UILabel alloc]initWithFrame:CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-LL_ScaleHeight(102)-34, LL_ScreenWidth, 17)];
    ZZYFXLab.font = kFont(12);
    ZZYFXLab.textAlignment = 1;
    ZZYFXLab.text = Localized(@"zhiZuoFaXingTipsTitle", nil);
    [self.MainBackgroundView addSubview:ZZYFXLab];
    
    UIView * ZJView = [[UIView alloc]init];
    ZJView.backgroundColor = [UIColor clearColor];
    [self.MainBackgroundView addSubview:ZJView];
    [ZJView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_BookRemarkLab.mas_bottom);
        make.right.equalTo(self.MainBackgroundView);
        make.width.equalTo(LL_ScreenWidth);
        make.bottom.equalTo(ZZYFXLab.mas_top);
    }];
    
    _BookTypeLab = [[UILabel alloc]init];
    _BookTypeLab.font = kFont(14);
    _BookTypeLab.textAlignment = 1;
    [ZJView addSubview:_BookTypeLab];
    _BookTypeLab.text =_BookMessageModel.cat;
    [_BookTypeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(ZJView.mas_centerY).offset(-27);
        make.left.equalTo(self.MainBackgroundView).offset(35);
        make.width.equalTo(LL_ScreenWidth/3.0-70/3.0);
        make.height.equalTo(20);
    }];

    _BookAllSizeLab = [[UILabel alloc]init];
    _BookAllSizeLab.font = kFont(14);
    _BookAllSizeLab.textAlignment = 1;
    [ZJView addSubview:_BookAllSizeLab];
    _BookAllSizeLab.text =_BookMessageModel.size;
    [_BookAllSizeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(ZJView.mas_centerY).offset(-27);
        make.left.equalTo(self.BookTypeLab.mas_right);
        make.width.equalTo(LL_ScreenWidth/3.0-70/3.0);
        make.height.equalTo(20);
    }];

    _BookSJTimeLab = [[UILabel alloc]init];
    _BookSJTimeLab.font = kFont(14);
    _BookSJTimeLab.textAlignment = 1;
    [ZJView addSubview:_BookSJTimeLab];
    _BookSJTimeLab.text =_BookMessageModel.posted;
    [_BookSJTimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(ZJView.mas_centerY).offset(-27);
        make.right.equalTo(self.MainBackgroundView).offset(-35);
        make.width.equalTo(LL_ScreenWidth/3.0-70/3.0);
        make.height.equalTo(20);
    }];

    UILabel * LXLab = [[UILabel alloc]init];
    LXLab.font = kFont(10);
    LXLab.textAlignment = 1;
    LXLab.text = Localized(@"leixingTitle", nil);
    [ZJView addSubview:LXLab];
    [LXLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(ZJView.mas_centerY).offset(7);
        make.centerX.equalTo(self.BookTypeLab);
        make.width.equalTo(LL_ScreenWidth/3.0-70/3.0);
        make.height.equalTo(14);
    }];


    _BookStateLab = [[UILabel alloc]init];
    _BookStateLab.font = kFont(10);
    _BookStateLab.textAlignment = 1;
    
    if ([_BookMessageModel.zt isEqualToString:@"连载中"]||[_BookMessageModel.zt isEqualToString:@"連載中"]) {
        _BookStateLab.text = [NSString stringWithFormat:@"字/%@", Localized(@"lianZai", nil)];
    }else if ([_BookMessageModel.zt isEqualToString:@"已完结"]||[_BookMessageModel.zt isEqualToString:@"已完結"]) {
        _BookStateLab.text = [NSString stringWithFormat:@"字/%@", Localized(@"wanJie", nil)];
    }else{
        _BookStateLab.text = [NSString stringWithFormat:@"字/%@", _BookMessageModel.zt];
    }
    [ZJView addSubview:_BookStateLab];
    [_BookStateLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(ZJView.mas_centerY).offset(7);
        make.centerX.equalTo(self.BookAllSizeLab);
        make.width.equalTo(LL_ScreenWidth/3.0-70/3.0);
        make.height.equalTo(14);
    }];

    UILabel * SJLab = [[UILabel alloc]init];
    SJLab.font = kFont(10);
    SJLab.textAlignment = 1;
    SJLab.text = Localized(@"shangjiaTitle", nil);
    [ZJView addSubview:SJLab];
    [SJLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(ZJView.mas_centerY).offset(7);
        make.centerX.equalTo(self.BookSJTimeLab);
        make.width.equalTo(LL_ScreenWidth/3.0-70/3.0);
        make.height.equalTo(14);
    }];
    
    [self.MainBackgroundView addSubview:self.coverSELFViewVIew];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _BookNameLab.textColor = HexStringColor(@"#9C9C9C");
        _BookAuthorLab.textColor = HexStringColor(@"#9C9C9C");
        _BookRemarkLab.textColor = HexStringColor(@"#6C6C6C");
        BQLab.textColor = HexStringColor(@"#6C6C6C");
        ZZYFXLab.textColor = HexStringColor(@"#6C6C6C");
        _BookTypeLab.textColor = HexStringColor(@"#6C6C6C");
        _BookAllSizeLab.textColor = HexStringColor(@"#6C6C6C");
        _BookSJTimeLab.textColor = HexStringColor(@"#6C6C6C");
        LXLab.textColor = HexStringColor(@"#6C6C6C");
        _BookStateLab.textColor = HexStringColor(@"#6C6C6C");
        SJLab.textColor = HexStringColor(@"#6C6C6C");
    }else{
        _BookNameLab.textColor = HexStringColor(@"#212121");
        _BookAuthorLab.textColor = HexStringColor(@"#212121");
        _BookRemarkLab.textColor = HexStringColor(@"#3C3C3C");
        BQLab.textColor = HexStringColor(@"#212121");
        ZZYFXLab.textColor = HexStringColor(@"#212121");
        _BookTypeLab.textColor = HexStringColor(@"#212121");
        _BookAllSizeLab.textColor = HexStringColor(@"#212121");
        _BookSJTimeLab.textColor = HexStringColor(@"#212121");
        LXLab.textColor = HexStringColor(@"#6C6C6C");
        _BookStateLab.textColor = HexStringColor(@"#6C6C6C");
        SJLab.textColor = HexStringColor(@"#6C6C6C");
    }
}

-(void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    
    self.MainBackgroundView.frame = self.view.bounds;
    self.coverSELFViewVIew.frame = self.view.bounds;
    if (self.isMirror) {
        CGAffineTransform transform = CGAffineTransformIdentity;
        transform = CGAffineTransformScale(transform, -1, 1);
        self.MainBackgroundView.transform = transform;
        self.coverSELFViewVIew.alpha = 0.9;
    }
}

-(UIImageView *)MainBackgroundView
{
    if (!_MainBackgroundView) {
        _MainBackgroundView = [[UIImageView alloc] initWithImage:[ZYHReadConfigManager sharedInstance].backgroundImg];
    }
    return _MainBackgroundView;
}
-(UIImageView *)coverSELFViewVIew
{
    if (!_coverSELFViewVIew) {
        _coverSELFViewVIew = [[UIImageView alloc] initWithImage:[ZYHReadConfigManager sharedInstance].backgroundImg];
        _coverSELFViewVIew.alpha = 0;
    }
    return _coverSELFViewVIew;
}

@end
