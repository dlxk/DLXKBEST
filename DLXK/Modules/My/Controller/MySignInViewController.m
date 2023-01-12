//
//  MySignInViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/26.
//

#import "MySignInViewController.h"
#import "HomeCollectionsTableViewCell.h"
#import "HomeSectionHeaderView.h"
#import "NSDate+ANTransform.h"
#import "MyHelpCenterViewController.h"
#import "UICountingLabel.h"
#import "SignModel.h"

@interface MySignInViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UIButton *HeadNavigationBackButton;
@property (nonatomic, strong) UILabel *HeadNavigationTitleLab;
@property (nonatomic, strong) UIButton *HeadNavigationRightButton;

@property (nonatomic, strong) UIView *TabHeadView;

@property (nonatomic, copy) NSString *OldBalanceStr;
@property (nonatomic, strong) UICountingLabel *XKBBalanceLab;

@property (nonatomic, strong) UILabel *LXQDLab;
@property (nonatomic, strong) UILabel *BQKLab;
@property (nonatomic, copy) NSString *BQKNumberStr;

@property (nonatomic, strong) UIView *QianDaoBGView;
@property (nonatomic, strong) UIView *CloseQianView;
@property (nonatomic, strong) UIView *QianDaoView;
@property (nonatomic, strong) UILabel *ZKRLLab;
@property (nonatomic, strong) UIImageView *ZKImgView;

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;

@property (nonatomic, strong) NSMutableArray *SignTimeIntArr;
@property (nonatomic, strong) NSMutableArray *RLTimeArr;
@property (nonatomic, strong) NSMutableArray *RLViewArr;
@property (nonatomic, strong) NSMutableArray *RLBtnArr;

@property (nonatomic, strong) NSMutableArray *CLTimeArr;
@property (nonatomic, strong) NSMutableArray *CLViewArr;
@property (nonatomic, strong) NSMutableArray *CLBtnArr;

@property (nonatomic, assign) NSInteger SeleInx;

@property (nonatomic, assign) double HeadHeight;

@property (nonatomic, assign) double OneBtnHeight;
@end

@implementation MySignInViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:YES];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = HexStringColor(@"#FFFFFF");
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.navigationItem.title = Localized(@"MyQianDaoTitle", nil);
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        self.HeadHeight = LL_ScreenWidth/375.0*274.0;
        self.OneBtnHeight = 45;
    } else {
        self.HeadHeight = 362+LL_StatusBarAndNavigationBarHeight;
        self.OneBtnHeight = 34;
    }
    
    self.BQKNumberStr = @"0";
    self.OldBalanceStr = @"0";
    self.SeleInx = 99;
    [self buildUI];
    [self loadData];
    
    if ([[UserModel sharedUserModel].daka isEqualToString:@"0"]) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools signInWithParams:@{} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            SignModel *model = json;
            if (model.success) {
                [self loadData];
                [self findUserFinance];
                [MBProgressHUD an_showMessage:Localized(@"MyQianDaoChengGongTitle", nil) toView:self.view];
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else{

    }
   
    // 1.调整(iOS7以上)表格分隔线边距
    if ([self.MainTableView respondsToSelector:@selector(setSeparatorInset:)]) {
        self.MainTableView.separatorInset = UIEdgeInsetsZero;
    }
    // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
    if ([self.MainTableView respondsToSelector:@selector(setLayoutMargins:)]) {
        self.MainTableView.layoutMargins = UIEdgeInsetsZero;
    }
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    // Do any additional setup after loading the view.
}

-(void)findUserFinance{
    [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
        NSString *HSStr = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].last];
        NSString *newStr = [NSString stringWithFormat:Localized(@"MyYiJingLianXuQianDaoTitle", nil),HSStr];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:newStr];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(newStr.length-HSStr.length-1,HSStr.length)];
        self.LXQDLab.attributedText = Availatt;
        
        
        //设置变化范围及动画时间
        [self.XKBBalanceLab countFrom:[self.OldBalanceStr floatValue]
                            to:[[UserModel sharedUserModel].money floatValue]
                  withDuration:1.0f];
        self.OldBalanceStr = [UserModel sharedUserModel].money;
    } failure:^(NSError * _Nonnull error) {
    }];
}

- (void)buildUI{
    _TabHeadView = [[UIView alloc]init];//362+LL_StatusBarAndNavigationBarHeight
    _TabHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, self.HeadHeight);
    _TabHeadView.backgroundColor = [UIColor whiteColor];
    
    UIImageView * BGImg = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenWidth/375.0*274.0)];
    BGImg.image = [UIImage imageNamed:@"MySignIn_img_HeadBg"];
    [_TabHeadView addSubview:BGImg];
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        BGImg .frame = CGRectMake(0, -100, LL_ScreenWidth, LL_ScreenWidth/375.0*274.0);
    }
    
    _HeadNavigationTitleLab = [[UILabel alloc]init];
    _HeadNavigationTitleLab.font = BoldFont(20);
    _HeadNavigationTitleLab.textColor = HexStringColor(@"#FFFFFF");
    _HeadNavigationTitleLab.textAlignment = 1;
    _HeadNavigationTitleLab.frame = CGRectMake(0, LL_StatusBarHeight, LL_ScreenWidth, 44);
    _HeadNavigationTitleLab.text = Localized(@"每日签到", nil);
    [_TabHeadView addSubview:_HeadNavigationTitleLab];
    
    _HeadNavigationBackButton = [[UIButton alloc]init];
    _HeadNavigationBackButton.frame = CGRectMake(5, LL_StatusBarHeight, 44, 44);
    [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"MySignIn_icon_LeftBack"] forState:UIControlStateNormal];
    [_HeadNavigationBackButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [_TabHeadView addSubview:_HeadNavigationBackButton];
    
    UIView * BGView = [[UIView alloc]init];
    BGView.frame = CGRectMake(LL_ScreenWidth-88, LL_StatusBarHeight+8, 188, 28);
    BGView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.23];
    BGView.layer.cornerRadius = 14;
    BGView.layer.masksToBounds = YES;
    [_TabHeadView addSubview:BGView];
    
    _HeadNavigationRightButton = [[UIButton alloc]init];
    _HeadNavigationRightButton.frame = CGRectMake(LL_ScreenWidth-88, LL_StatusBarHeight, 88, 44);
    [_HeadNavigationRightButton setTitle:Localized(@"补签规则", nil) forState:UIControlStateNormal];
    _HeadNavigationRightButton.titleLabel.font = kFont(14);
    [_HeadNavigationRightButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    [_HeadNavigationRightButton addTarget:self action:@selector(ClickNavLeftBtn) forControlEvents:UIControlEventTouchUpInside];
    [_TabHeadView addSubview:_HeadNavigationRightButton];
    
    UILabel * WDXKBLab = [[UILabel alloc]init];
    WDXKBLab.font = kFont(14);
    WDXKBLab.text = Localized(@"我的星空币", nil);
    WDXKBLab.textColor = HexStringColor(@"#FFFFFF");
    WDXKBLab.frame = CGRectMake(18, LL_StatusBarHeight+44+14, LL_ScreenWidth-36, 20);
    WDXKBLab.textAlignment = 0;
    [_TabHeadView addSubview:WDXKBLab];
    
    _XKBBalanceLab = [[UICountingLabel alloc] initWithFrame:CGRectMake(18, LL_StatusBarHeight+44+40, LL_ScreenWidth-36, 48)];
    _XKBBalanceLab.textAlignment = 0;
    _XKBBalanceLab.font = [UIFont fontWithName:Localized(@"DINCondensedFontName", nil) size:42];
    _XKBBalanceLab.textColor = HexStringColor(@"#FFFFFF");
    [_TabHeadView addSubview:_XKBBalanceLab];
    //设置格式
    _XKBBalanceLab.format = @"%.0f";
    //设置分隔符样式
    _XKBBalanceLab.positiveFormat = @"#,###";
    NSString *str = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].money];
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc]init];
    formatter.numberStyle = NSNumberFormatterDecimalStyle;//kCFNumberFormatterDecimalStyle
    [formatter setPositiveFormat:@"#,###"];
    self.OldBalanceStr = str;
    self.XKBBalanceLab.text = [NSString stringWithFormat:@"%@",[formatter stringFromNumber:[NSNumber numberWithFloat:[str floatValue]]]];
    
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        WDXKBLab.font = kFont(LL_ScreenWidth/375.0*14.0);
        WDXKBLab.frame = CGRectMake(18, LL_StatusBarHeight+44+25, LL_ScreenWidth-36, LL_ScreenWidth/375.0*20.0);
        _XKBBalanceLab.frame = CGRectMake(18, LL_StatusBarHeight+44+35+LL_ScreenWidth/375.0*20.0, LL_ScreenWidth-36, LL_ScreenWidth/375.0*48.0);
        _XKBBalanceLab.font = [UIFont fontWithName:Localized(@"DINCondensedFontName", nil) size:LL_ScreenWidth/375.0*42.0];
    }
    
    _QianDaoBGView = [[UIView alloc]initWithFrame:CGRectMake(18, LL_StatusBarHeight+110, LL_ScreenWidth-36, 236)];
    _QianDaoBGView.layer.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0].CGColor;
    _QianDaoBGView.layer.cornerRadius = 12;
    _QianDaoBGView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.11].CGColor;
    _QianDaoBGView.layer.shadowOffset = CGSizeMake(0,2);
    _QianDaoBGView.layer.shadowOpacity = 1;
    _QianDaoBGView.layer.shadowRadius = 6;
    [_TabHeadView addSubview:_QianDaoBGView];
    
    _LXQDLab = [[UILabel alloc]init];
    _LXQDLab.font = BoldFont(16);
    _LXQDLab.textColor = HexStringColor(@"#333333");
    _LXQDLab.frame = CGRectMake(16, 16, LL_ScreenWidth-36-16, 22);
    _LXQDLab.textAlignment = 0;
    [_QianDaoBGView addSubview:_LXQDLab];
    NSString *HSStr = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].last];
    NSString *newStr = [NSString stringWithFormat:Localized(@"MyYiJingLianXuQianDaoTitle", nil),HSStr];
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:newStr];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(newStr.length-HSStr.length-1,HSStr.length)];
    _LXQDLab.attributedText = Availatt;
    
    _BQKLab = [[UILabel alloc]init];
    _BQKLab.font = BoldFont(16);
    _BQKLab.textColor = HexStringColor(@"#333333");
    _BQKLab.frame = CGRectMake(16, 16, LL_ScreenWidth-36-16-16, 22);
    _BQKLab.textAlignment = 2;
    [_QianDaoBGView addSubview:_BQKLab];
    
    UILabel * NowYueLab = [[UILabel alloc]init];
    NowYueLab.font = BoldFont(16);
    NowYueLab.textColor = HexStringColor(@"#333333");
    NowYueLab.frame = CGRectMake(16, 56, LL_ScreenWidth-36-16-16, 22);
    NowYueLab.textAlignment = 1;
    [_QianDaoBGView addSubview:NowYueLab];
    
    NSDate *nowDate = [NSDate date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *comp = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitWeekday | NSCalendarUnitDay fromDate:nowDate];
    NowYueLab.text = [NSString stringWithFormat:@"%ld年%ld月",(long)[comp year],(long)[comp month]];
    
    NSArray *arrayDayNumber = [[NSArray alloc]initWithObjects:Localized(@"日",nil), Localized(@"一",nil), Localized(@"二",nil), Localized(@"三",nil), Localized(@"四",nil), Localized(@"五",nil), Localized(@"六",nil), nil];
    NSInteger SPACE = (LL_ScreenWidth-78-203)/6.0;
    NSInteger SIDE = 29;
    for (int i = 0; i < 7; i++) {
        NSInteger x = 21 + (SIDE + SPACE) * i;
        UILabel *lbNum = [[UILabel alloc]init];
        lbNum.font = BoldFont(16);
        lbNum.textColor = HexStringColor(@"#333333");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            lbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.85];
        }
        lbNum.frame = CGRectMake(x, 92, SIDE, SIDE);
        lbNum.textAlignment = NSTextAlignmentCenter;
        lbNum.text = [arrayDayNumber objectAtIndex:i];
        [_QianDaoBGView addSubview:lbNum];
    }
    
    self.QianDaoView = [[UIView alloc]init];
    self.QianDaoView.frame =CGRectMake(0, 92+SIDE+9, LL_ScreenWidth-36, (SIDE+self.OneBtnHeight)*1);
    self.QianDaoView.backgroundColor = [UIColor clearColor];
    self.QianDaoView.layer.masksToBounds = YES;
    [_QianDaoBGView addSubview:self.QianDaoView];
    
    self.CloseQianView = [[UIView alloc]init];
    self.CloseQianView.frame =CGRectMake(0, 92+SIDE+9, LL_ScreenWidth-36, (SIDE+self.OneBtnHeight)*1);
    self.CloseQianView.backgroundColor = [UIColor clearColor];
    self.CloseQianView.layer.masksToBounds = YES;
    [_QianDaoBGView addSubview:self.CloseQianView];
    
    _ZKRLLab = [[UILabel alloc]init];
    _ZKRLLab.text = Localized(@"展开日历", nil);
    _ZKRLLab.font = kFont(12);
    _ZKRLLab.textColor = HexStringColor(@"#8C8D8F");
    _ZKRLLab.frame = CGRectMake(0, 92+SIDE+9+SIDE+self.OneBtnHeight+4, LL_ScreenWidth-36, 17);
    _ZKRLLab.textAlignment = 1;
    [_QianDaoBGView addSubview:_ZKRLLab];
    
    [self.ZKRLLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.QianDaoBGView.mas_bottom).offset(-22);
        make.left.equalTo(self.QianDaoBGView);
        make.width.equalTo(LL_ScreenWidth-36);
        make.height.equalTo(17);
    }];
    
    _ZKImgView = [[UIImageView alloc]init];
    _ZKImgView.image = [UIImage imageNamed:@"MySignIn_icon_OpenMore"];
    [_QianDaoBGView addSubview:_ZKImgView];
    
    [self.ZKImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.QianDaoBGView.mas_bottom).offset(-12);
        make.centerX.equalTo(self.QianDaoBGView);
        make.width.equalTo(10);
        make.height.equalTo(10);
    }];
    
    UIButton * OpenBtn = [[UIButton alloc]init];
    OpenBtn.selected = NO;
    [OpenBtn addTarget:self action:@selector(ClickOpenMore:) forControlEvents:UIControlEventTouchUpInside];
    [_QianDaoBGView addSubview:OpenBtn];
    
    [OpenBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.QianDaoBGView.mas_bottom).offset(-10);
        make.centerX.equalTo(self.QianDaoBGView);
        make.width.equalTo(60);
        make.height.equalTo(30);
    }];
    
    
    self.TabHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, self.HeadHeight);
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        self.QianDaoBGView.frame = CGRectMake(18, self.HeadHeight-16-286, LL_ScreenWidth-36, 276);
    }
    self.QianDaoBGView.frame = CGRectMake(18, self.HeadHeight-16-246, LL_ScreenWidth-36, 246);
    self.QianDaoView.frame = CGRectMake(0, 92+SIDE+9, LL_ScreenWidth, (SIDE+self.OneBtnHeight)*5);
    self.CloseQianView.frame = CGRectMake(0, 92+SIDE+9, LL_ScreenWidth, (SIDE+self.OneBtnHeight)*1);
    self.QianDaoView.hidden = YES;
    self.CloseQianView.hidden = NO;
       
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_TabbarSafeBottomMargin) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F9F9F9");
    [self.view addSubview:self.MainTableView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        _TabHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
        BGImg.image = [UIImage imageNamed:@"MySignIn_img_HeadBg_Dark"];
        _QianDaoBGView.layer.backgroundColor = [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:1.0].CGColor;
        _QianDaoBGView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.11].CGColor;
        _LXQDLab.textColor = HexStringColor(@"#FFFFFF");
        _BQKLab.textColor = HexStringColor(@"#FFFFFF");
        NowYueLab.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.85];
        _ZKRLLab.textColor = HexStringColor(@"#8C8D8F");
        _ZKImgView.image = [UIImage imageNamed:@"MySignIn_icon_OpenMore_Dark"];
    }
    self.MainTableView.tableHeaderView = _TabHeadView;

    self.MainTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MainTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MainTableView.mj_footer resetNoMoreData];
        }
        [self loadData];
    }];

    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    [self.MainTableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeCollectionsTableViewCell class])];
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)ClickNavLeftBtn{
    MyHelpCenterViewController *protocolVc = [[MyHelpCenterViewController alloc] init];
    protocolVc.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:protocolVc animated:YES];
}

- (void)ClickOpenMore:(UIButton *)btn{
    if (btn.selected == YES) {
        btn.selected = NO;
        _ZKRLLab.text = Localized(@"展开日历", nil);
        _ZKImgView.image = [UIImage imageNamed:@"MySignIn_icon_OpenMore"];
        self.TabHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, self.HeadHeight);
        if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
            self.QianDaoBGView.frame = CGRectMake(18, self.HeadHeight-16-286, LL_ScreenWidth-36, 276);
        }
        self.QianDaoBGView.frame = CGRectMake(18, self.HeadHeight-16-246, LL_ScreenWidth-36, 246);
        self.QianDaoView.hidden = YES;
        self.CloseQianView.hidden = NO;
        [self.MainTableView reloadData];
    }else{
        btn.selected = YES;
        _ZKRLLab.text = Localized(@"收起日历", nil);
        _ZKImgView.image = [UIImage imageNamed:@"MySignIn_icon_CloseMore"];
        if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
            self.TabHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, self.HeadHeight+(29+self.OneBtnHeight)*4);
            self.QianDaoBGView.frame = CGRectMake(18, self.HeadHeight-16-(29+self.OneBtnHeight)*4, LL_ScreenWidth-36, 246+(29+self.OneBtnHeight)*4);
        }
        self.TabHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, self.HeadHeight+(29+self.OneBtnHeight)*4+6);
        self.QianDaoBGView.frame = CGRectMake(18, self.HeadHeight-16-(29+self.OneBtnHeight)*4+6, LL_ScreenWidth-36, 246+(29+self.OneBtnHeight)*4);
        self.QianDaoView.hidden = NO;
        self.CloseQianView.hidden = YES;
        [self.MainTableView reloadData];
    }
}

- (void)loadData{
    [self.QianDaoView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview) withObject:nil];
    [self.CloseQianView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview) withObject:nil];
    [HttpTools MeExtracountWithParams:@{} success:^(id  _Nonnull json) {
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSString *newStr = [NSString stringWithFormat:@"补签卡：%@张",resDic[@"count"]];
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:newStr];
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(newStr.length-[NSString stringWithFormat:@"%@张",resDic[@"count"]].length,[NSString stringWithFormat:@"%@",resDic[@"count"]].length)];
            self.BQKLab.attributedText = Availatt;
//            self.BQKLab.text = [NSString stringWithFormat:@"补签卡：%@张",resDic[@"count"]];
            self.BQKNumberStr = [NSString stringWithFormat:@"%@",resDic[@"count"]];
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
    }];
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools MeSignindayWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
            [dateFormatter setDateFormat:@"yyyy-MM-dd"];
            [dateFormatter setLocale:[NSLocale currentLocale]];
            
            NSMutableArray * SignTimeIntArr = [[NSMutableArray alloc]init];
            
            NSArray * SignArr = resDic[@"signin"];
            for (int i = 0; i<SignArr.count; i++) {
                NSString * SignStr = [NSString stringWithFormat:@"%@",SignArr[i]];
                NSDate *date = [dateFormatter dateFromString:SignStr];
                NSTimeInterval interval = [date timeIntervalSince1970];
                [SignTimeIntArr addObject:[NSString stringWithFormat:@"%f",interval]];
            }
            
            NSDate *nowDate = [NSDate date];
            NSCalendar *calendar = [NSCalendar currentCalendar];
            NSDateComponents *comp = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitWeekday | NSCalendarUnitDay fromDate:nowDate];
            // 获取今天是周几
            NSInteger weekDay = [comp weekday];
            // 获取今天是几号
//            NSInteger day = [comp day];
            
            NSInteger Fist = 4*7+6;
            if (weekDay == 0) {//星期天
                Fist = 4*7+6;
            }else{
                Fist = 4*7+weekDay-1;
            }
            
            NSInteger SPACE = (LL_ScreenWidth-78-203)/6.0;
            NSInteger SIDE = 29;
              
            self.RLViewArr = [[NSMutableArray alloc]init];
            self.RLBtnArr = [[NSMutableArray alloc]init];
            self.RLTimeArr = [[NSMutableArray alloc]init];
            
            self.CLViewArr = [[NSMutableArray alloc]init];
            self.CLBtnArr = [[NSMutableArray alloc]init];
            self.CLTimeArr = [[NSMutableArray alloc]init];
            for (int K = 0 ; K <35; K++) {
                int m = K/7;
                int n = K%7;
                NSInteger x = 21 + (SIDE + SPACE) * n;
                
                NSDictionary * TimeDic = [self getNDay:(0-Fist+K)];
                
                if (Fist-K>30) {//开头
                    UIImageView * QDBGView = [[UIImageView alloc]init];
                    QDBGView.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m, SIDE, SIDE);
                    QDBGView.image = [UIImage imageNamed:@"MySignIn_icon_WDSJBtnBG"];
                    [self.QianDaoView addSubview:QDBGView];
                    
                    UILabel *lbNum = [[UILabel alloc]init];
                    lbNum.font = kFont(14);
                    lbNum.textColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.65];
                    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                        lbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.78];
                    }
                    lbNum.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m+SIDE, SIDE, self.OneBtnHeight);
                    lbNum.textAlignment = 1;
                    lbNum.text = [NSString stringWithFormat:@"%d",[TimeDic[@"Day"] intValue]];
                    [self.QianDaoView addSubview:lbNum];
                }else if(Fist-K>0) {
                    NSString * TStr = [NSString stringWithFormat:@"%@-%@-%@",TimeDic[@"Year"],TimeDic[@"Month"],TimeDic[@"Day"]];
                    
                    NSDate *hhhadate = [dateFormatter dateFromString:TStr];
                    NSTimeInterval hhinterval = [hhhadate timeIntervalSince1970];
                    
                    if ([SignTimeIntArr containsObject:[NSString stringWithFormat:@"%f",hhinterval]]) {
                        UIImageView * QDBGView = [[UIImageView alloc]init];
                        QDBGView.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m, SIDE, SIDE);
                        QDBGView.image = [UIImage imageNamed:@"MySignIn_icon_YJQDBtnBG"];
                        [self.QianDaoView addSubview:QDBGView];
                        
                        UILabel *lbNum = [[UILabel alloc]init];
                        lbNum.font = kFont(14);
                        lbNum.textColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.65];
                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                            lbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.78];
                        }
                        lbNum.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m+SIDE, SIDE, self.OneBtnHeight);
                        lbNum.textAlignment = 1;
                        lbNum.text = [NSString stringWithFormat:@"%d",[TimeDic[@"Day"] intValue]];
                        [self.QianDaoView addSubview:lbNum];
                    }else{
                        UIImageView * QDBGView = [[UIImageView alloc]init];
                        QDBGView.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m, SIDE, SIDE);
                        QDBGView.image = [UIImage imageNamed:@"MySignIn_icon_BQBtnBG"];
                        [self.QianDaoView addSubview:QDBGView];
                        
                        UILabel *lbNum = [[UILabel alloc]init];
                        lbNum.font = kFont(14);
                        lbNum.textColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.65];
                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                            lbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.78];
                        }
                        lbNum.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m+SIDE, SIDE, self.OneBtnHeight);
                        lbNum.textAlignment = 1;
                        lbNum.text = [NSString stringWithFormat:@"%d",[TimeDic[@"Day"] intValue]];
                        [self.QianDaoView addSubview:lbNum];
                        
                        UIButton * BQXZClickBtn = [[UIButton alloc]init];
                        BQXZClickBtn.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m, SIDE, SIDE+self.OneBtnHeight);
                        BQXZClickBtn.backgroundColor = [UIColor clearColor];
                        [BQXZClickBtn addTarget:self action:@selector(ClickRLBtn:) forControlEvents:UIControlEventTouchUpInside];
                        [self.QianDaoView addSubview:BQXZClickBtn];
                        
                        [self.RLTimeArr addObject:TimeDic];
                        [self.RLViewArr addObject:QDBGView];
                        [self.RLBtnArr addObject:BQXZClickBtn];
                    }
                    
                    if (K > 27) {
                        if ([SignTimeIntArr containsObject:[NSString stringWithFormat:@"%f",hhinterval]]) {
                            UIImageView * CView = [[UIImageView alloc]init];
                            CView.frame = CGRectMake(x, 0, SIDE, SIDE);
                            CView.image = [UIImage imageNamed:@"MySignIn_icon_YJQDBtnBG"];
                            [self.CloseQianView addSubview:CView];
                            
                            UILabel *CbNum = [[UILabel alloc]init];
                            CbNum.font = kFont(14);
                            CbNum.textColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.65];
                            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                                CbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.78];
                            }
                            CbNum.frame = CGRectMake(x, 0+SIDE, SIDE, self.OneBtnHeight);
                            CbNum.textAlignment = 1;
                            CbNum.text = [NSString stringWithFormat:@"%d",[TimeDic[@"Day"] intValue]];
                            [self.CloseQianView addSubview:CbNum];
                        }else{
                            UIImageView * CView = [[UIImageView alloc]init];
                            CView.frame = CGRectMake(x, 0, SIDE, SIDE);
                            CView.image = [UIImage imageNamed:@"MySignIn_icon_BQBtnBG"];
                            [self.CloseQianView addSubview:CView];
                            
                            UILabel *CbNum = [[UILabel alloc]init];
                            CbNum.font = kFont(14);
                            CbNum.textColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.65];
                            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                                CbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.78];
                            }
                            CbNum.frame = CGRectMake(x, 0+SIDE, SIDE, self.OneBtnHeight);
                            CbNum.textAlignment = 1;
                            CbNum.text = [NSString stringWithFormat:@"%d",[TimeDic[@"Day"] intValue]];
                            [self.CloseQianView addSubview:CbNum];
                            
                            UIButton * CBtn = [[UIButton alloc]init];
                            CBtn.frame = CGRectMake(x, 0, SIDE, SIDE+self.OneBtnHeight);
                            CBtn.backgroundColor = [UIColor clearColor];
                            [CBtn addTarget:self action:@selector(ClickCLBtn:) forControlEvents:UIControlEventTouchUpInside];
                            [self.CloseQianView addSubview:CBtn];
                            
                            [self.CLTimeArr addObject:TimeDic];
                            [self.CLViewArr addObject:CView];
                            [self.CLBtnArr addObject:CBtn];
                        }
                    }
                }else if((Fist-K)==0){//今天
                    UIImageView * QDBGView = [[UIImageView alloc]init];
                    QDBGView.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m, SIDE, SIDE);
                    QDBGView.image = [UIImage imageNamed:@"MySignIn_icon_YJQDBtnBG"];
                    [self.QianDaoView addSubview:QDBGView];
                    
                    UILabel *lbNum = [[UILabel alloc]init];
                    lbNum.font = BoldFont(14);
                    lbNum.textColor = HexStringColor(@"#FF544C");
                    lbNum.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m+SIDE, SIDE, self.OneBtnHeight);
                    lbNum.textAlignment = 1;
                    lbNum.text = Localized(@"今日", nil);
                    [self.QianDaoView addSubview:lbNum];
                    
                    UIImageView * CView = [[UIImageView alloc]init];
                    CView.frame = CGRectMake(x, 0, SIDE, SIDE);
                    CView.image = [UIImage imageNamed:@"MySignIn_icon_YJQDBtnBG"];
                    [self.CloseQianView addSubview:CView];
                    
                    UILabel *CbNum = [[UILabel alloc]init];
                    CbNum.font = BoldFont(14);
                    CbNum.textColor = HexStringColor(@"#FF544C");
                    CbNum.frame = CGRectMake(x, 0+SIDE, SIDE, self.OneBtnHeight);
                    CbNum.textAlignment = 1;
                    CbNum.text = Localized(@"今日", nil);
                    [self.CloseQianView addSubview:CbNum];
                }else{//今天之后
                    UIImageView * QDBGView = [[UIImageView alloc]init];
                    QDBGView.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m, SIDE, SIDE);
                    QDBGView.image = [UIImage imageNamed:@"MySignIn_icon_WDSJBtnBG"];
                    [self.QianDaoView addSubview:QDBGView];
                    
                    UILabel *lbNum = [[UILabel alloc]init];
                    lbNum.font = kFont(14);
                    lbNum.textColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.65];
                    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                        lbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.25];
                    }
                    lbNum.frame = CGRectMake(x, 0+(SIDE+self.OneBtnHeight)*m+SIDE, SIDE, self.OneBtnHeight);
                    lbNum.textAlignment = 1;
                    lbNum.text = [NSString stringWithFormat:@"%d",[TimeDic[@"Day"] intValue]];
                    [self.QianDaoView addSubview:lbNum];
                    
                    UIImageView * CView = [[UIImageView alloc]init];
                    CView.frame = CGRectMake(x, 0, SIDE, SIDE);
                    CView.image = [UIImage imageNamed:@"MySignIn_icon_WDSJBtnBG"];
                    [self.CloseQianView addSubview:CView];
                    
                    UILabel *CbNum = [[UILabel alloc]init];
                    CbNum.font = kFont(14);
                    CbNum.textColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.65];
                    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                        CbNum.textColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.25];
                    }
                    CbNum.frame = CGRectMake(x, 0+SIDE, SIDE, self.OneBtnHeight);
                    CbNum.textAlignment = 1;
                    CbNum.text = [NSString stringWithFormat:@"%d",[TimeDic[@"Day"] intValue]];
                    [self.CloseQianView addSubview:CbNum];
                }
            }
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
    }];
    
    // 请求分类推荐
    [HttpTools RecommendSigninWithParams:@{} success:^(id  _Nonnull json) {
        BookListModel *cats = json;
        if (cats.success) {
            self.MainDataArr = [[NSMutableArray alloc]initWithArray:cats.books];
            [self.MainTableView reloadData];
        }
    } failure:^(NSError * _Nonnull error) {

    }];
    
}
- (void)ClickCLBtn:(UIButton *)Btn{
    NSInteger Addindex = [self.RLBtnArr indexOfObject:Btn];
    self.SeleInx = Addindex;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    if (self.RLTimeArr.count>self.SeleInx) {
        NSDictionary * Tdic = self.RLTimeArr[self.SeleInx];
        [HttpTools MeSigninextraWithParams:@{@"year":[NSString stringWithFormat:@"%d",[Tdic[@"Year"] intValue]],
                                             @"month":[NSString stringWithFormat:@"%d",[Tdic[@"Month"] intValue]],
                                             @"day":[NSString stringWithFormat:@"%d",[Tdic[@"Day"] intValue]]
                                           } success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                [MBProgressHUD an_showMessage:Localized(@"补签成功", nil) toView:self.view];
                [self loadData];
                [self findUserFinance];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
        }];
    }
}
- (void)ClickRLBtn:(UIButton *)Btn{
    if (self.SeleInx == 99) {
        if ([self.RLBtnArr containsObject:Btn]) {
            NSInteger Addindex = [self.RLBtnArr indexOfObject:Btn];
            self.SeleInx = Addindex;
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
            if (self.RLTimeArr.count>self.SeleInx) {
                NSDictionary * Tdic = self.RLTimeArr[self.SeleInx];
                [HttpTools MeSigninextraWithParams:@{@"year":[NSString stringWithFormat:@"%d",[Tdic[@"Year"] intValue]],
                                                     @"month":[NSString stringWithFormat:@"%d",[Tdic[@"Month"] intValue]],
                                                     @"day":[NSString stringWithFormat:@"%d",[Tdic[@"Day"] intValue]]
                                                   } success:^(id  _Nonnull json) {
                    [MBProgressHUD an_hideHudForView:nil];
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        [MBProgressHUD an_showMessage:Localized(@"补签成功", nil) toView:self.view];
                        [self loadData];
                        [self findUserFinance];
                    }else {
                        [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_hideHudForView:nil];
                }];
            }
        }
    }else{
        if ([self.RLBtnArr containsObject:Btn]) {
            NSInteger Addindex = [self.RLBtnArr indexOfObject:Btn];
            if (self.SeleInx == Addindex) {
                self.SeleInx = 99;
            }else{
                self.SeleInx = Addindex;
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
                if (self.RLTimeArr.count>self.SeleInx) {
                    NSDictionary * Tdic = self.RLTimeArr[self.SeleInx];
                    [HttpTools MeSigninextraWithParams:@{@"year":[NSString stringWithFormat:@"%d",[Tdic[@"Year"] intValue]],
                                                         @"month":[NSString stringWithFormat:@"%d",[Tdic[@"Month"] intValue]],
                                                         @"day":[NSString stringWithFormat:@"%d",[Tdic[@"Day"] intValue]]
                                                       } success:^(id  _Nonnull json) {
                        [MBProgressHUD an_hideHudForView:nil];
                        NSDictionary * resDic = json;
                        if ([resDic[@"st"] intValue]==200) {
                            [MBProgressHUD an_showMessage:Localized(@"补签成功", nil) toView:self.view];
                            [self loadData];
                            [self findUserFinance];
                        }else {
                            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                        }
                    } failure:^(NSError * _Nonnull error) {
                        [MBProgressHUD an_hideHudForView:nil];
                    }];
                }
            }
        }
    }
}

- (void)ClickGM{
    if (self.SeleInx != 99) {
//        if ([self.BQKNumberStr intValue]>0) {
            
            
            
//        }else{
//            [MBProgressHUD an_showMessage:Localized(@"补签卡不足", nil) toView:self.view];
//        }
    }else{
        [MBProgressHUD an_showMessage:Localized(@"请选择要补签的日期", nil) toView:self.view];
    }
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    HomeCollectionsTableViewCell *collectionsCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeCollectionsTableViewCell class])];
    collectionsCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
    collectionsCell.collectionView.scrollEnabled = NO;
    collectionsCell.dataArray = self.MainDataArr;
    collectionsCell.selectionStyle = UITableViewCellSelectionStyleNone;
    collectionsCell.hotShowed = NO;
    return collectionsCell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat rowHeight = 0;
    CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
    rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +18);
    return rowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 67-16;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    HomeSectionHeaderView *sectionHeaderView = [HomeSectionHeaderView loadFromXIB];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 67-16);
    sectionHeaderView.LeftImgView.hidden = YES;
    [sectionHeaderView hidHeadLineView];
    sectionHeaderView.titleLabel.text = NSLocalizedStringForKey(@"好评佳作", nil);
    sectionHeaderView.RightJTBtn.hidden = YES;
    sectionHeaderView.clickMoreBlock = ^(NSString * _Nonnull title) {
    };
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
}

-(NSArray *)adddDataOnViews
{
    NSDate *nowDate = [NSDate date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *comp = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitWeekday | NSCalendarUnitDay fromDate:nowDate];
    // 获取今天是周几
    NSInteger weekDay = [comp weekday];
    // 获取几天是几号
    NSInteger day = [comp day];
    // 计算当前日期和本周的星期一和星期天相差天数
    long firstDiff,lastDiff;
    // weekDay = 1;
    if (weekDay == 1)
    {
        firstDiff = -6;
        lastDiff = 0;
    }
    else
    {
        firstDiff = [calendar firstWeekday] - weekDay + 1;
        lastDiff = 8 - weekDay;
    }
    // NSLog(@"firstDiff: %ld lastDiff: %ld",firstDiff,lastDiff);
    // 在当前日期(去掉时分秒)基础上加上差的天
    NSDateComponents *firstDayComp = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:nowDate];
    [firstDayComp setDay:day + firstDiff];
    NSDate *firstDayOfWeek = [calendar dateFromComponents:firstDayComp];
    NSDateComponents *lastDayComp = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:nowDate];
    [lastDayComp setDay:day + lastDiff];
    NSDate *lastDayOfWeek = [calendar dateFromComponents:lastDayComp];
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"dd"];
    NSString *firstDay = [formatter stringFromDate:firstDayOfWeek];
    NSString *lastDay = [formatter stringFromDate:lastDayOfWeek];
     NSLog(@"%@=======%@",firstDay,lastDay);
    
    int firstValue = firstDay.intValue;
    int lastValue = lastDay.intValue;
    
    NSMutableArray *dateArr = [[NSMutableArray alloc]init];
    if (firstValue < lastValue) {
        
        for (int j = 0; j<7; j++) {
            NSString *obj = [NSString stringWithFormat:@"%d",firstValue+j];
            [dateArr addObject:obj];
        }
    }
    else if (firstValue > lastValue)
    {
        for (int j = 0; j < 7-lastValue; j++) {
            NSString *obj = [NSString stringWithFormat:@"%d",firstValue+j];
            [dateArr addObject:obj];
        }
        for (int z = 0; z<lastValue; z++) {

            NSString *obj = [NSString stringWithFormat:@"%d",z+1];
            [dateArr addObject:obj];
        }
    }
    return dateArr;

}
//获取前n天的日期
- (NSDictionary *)getNDay:(NSInteger)n{
    NSDate* nowDate = [NSDate date];
    NSDate* theDate;
    if(n!=0){
        NSTimeInterval  oneDay = 24*60*60*1;  //1天的长度
        theDate = [nowDate initWithTimeIntervalSinceNow: oneDay*n ];//initWithTimeIntervalSinceNow是从现在往前后推的秒数
    }else{
        theDate = nowDate;
    }
    
    NSDateFormatter *Ndate_formatter = [[NSDateFormatter alloc] init];
    [Ndate_formatter setDateFormat:@"yyyy"];
    NSString *NStr = [Ndate_formatter stringFromDate:theDate];
    
    NSDateFormatter *Ydate_formatter = [[NSDateFormatter alloc] init];
    [Ydate_formatter setDateFormat:@"MM"];
    NSString *YStr = [Ydate_formatter stringFromDate:theDate];
    
    NSDateFormatter *Rdate_formatter = [[NSDateFormatter alloc] init];
    [Rdate_formatter setDateFormat:@"dd"];
    NSString *RStr = [Rdate_formatter stringFromDate:theDate];
    
    NSDictionary * dic = @{@"Year":NStr,
                           @"Month":YStr,
                           @"Day":RStr,
    };
    return dic;
}
@end
