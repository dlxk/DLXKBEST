//
//  MemberCenterViewController.m
//  DLXK
//
//  Created by dlxk on 2021/10/11.
//

#import "MemberCenterViewController.h"
#import "MyCardStockTableViewCell.h"
#import "HomeCollectionsTableViewCell.h"

#import "iCarousel.h"

#import "MySignInViewController.h"
#import "MyCardStockViewController.h"
#import "MyHelpCenterViewController.h"
#import "ZYHBezierPathView.h"
#import "MyDressUpViewController.h"
@interface MemberCenterViewController ()<UITableViewDelegate,UITableViewDataSource,iCarouselDelegate,iCarouselDataSource>

@property (nonatomic, strong) UIView *HeadNavigationView;
@property (nonatomic, strong) UIButton *HeadNavigationBackButton;
@property (nonatomic, strong) UILabel *HeadNavigationTitleLab;
@property (nonatomic, strong) UIButton *HeadNavigationRightButton;

@property (nonatomic, strong) UIView *MainTabHeadView;

@property (nonatomic, strong) UILabel *QYNumLab;


@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;

@property (nonatomic, strong) NSMutableArray *EffectDataArr;

@property (nonatomic, strong) iCarousel *filmCarousel;
@property (nonatomic, strong) NSMutableArray *filmImageNameArr;
@property (nonatomic, strong) NSMutableArray *filmNameArr;
@property (nonatomic, strong) UIView *selectView;

@property (nonatomic, strong) UILabel *UserUIDLab;

@property (nonatomic, strong) NSMutableArray *ImgVArr;
@property (nonatomic, strong) NSMutableArray *BLabArr;
@property (nonatomic, strong) NSMutableArray *KLabArr;

@end

@implementation MemberCenterViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    
    [self loadData];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.ImgVArr = [[NSMutableArray alloc]init];
    self.BLabArr = [[NSMutableArray alloc]init];
    self.KLabArr = [[NSMutableArray alloc]init];
    [self buildUI];
    
   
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


- (void)buildUI{
    self.MainTabHeadView = [[UIView alloc]init];
    self.MainTabHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 550+LL_StatusBarAndNavigationBarHeight);
    self.MainTabHeadView.backgroundColor = [UIColor whiteColor];
    
//    UIImageView * img = [[UIImageView alloc]init];
//    img.frame = CGRectMake(0, 0, 302, 328);
//    img.image = [UIImage imageNamed:@"Vip_img_HeadBg"];
//    [self.MainTabHeadView addSubview:img];
    
    UIImageView * HeadUserImgView = [[UIImageView alloc]init];
    HeadUserImgView.frame = CGRectMake(18, LL_StatusBarAndNavigationBarHeight+16, 44, 44);
    HeadUserImgView.layer.cornerRadius = 22;
    HeadUserImgView.layer.masksToBounds = YES;
    [HeadUserImgView loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
    [self.MainTabHeadView addSubview:HeadUserImgView];
    
    UILabel *UserNameLab = [[UILabel alloc]initWithFrame:CGRectMake(82, 108, LL_ScreenWidth-124, 45)];
    UserNameLab.font = BoldFont(18);
    UserNameLab.textColor = HexStringColor(@"#333333");
    UserNameLab.text = [UserModel sharedUserModel].nick;
    [self.MainTabHeadView addSubview:UserNameLab];
    
    [UserNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.MainTabHeadView).offset(LL_StatusBarAndNavigationBarHeight+16);
        make.left.equalTo(self.MainTabHeadView).offset(72);
        make.height.equalTo(44);
    }];

    UIImageView * VipLVView = [[UIImageView alloc]init];
    VipLVView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",[UserModel sharedUserModel].vip]];
    [self.MainTabHeadView addSubview:VipLVView];
    [VipLVView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(UserNameLab);
        make.left.equalTo(UserNameLab.mas_right).offset(6);
        make.width.equalTo(20);
        make.height.equalTo(20);
    }];
    
    UIButton * LQFLBtn = [[UIButton alloc]init];
    LQFLBtn.frame = CGRectMake(LL_ScreenWidth-18-103, LL_StatusBarAndNavigationBarHeight+23, 103, 30);
    LQFLBtn.layer.cornerRadius = 15;
    LQFLBtn.layer.masksToBounds = YES;
    LQFLBtn.layer.borderWidth = 1;
    LQFLBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    [LQFLBtn setTitle:Localized(@"领取每月福利", nil) forState:UIControlStateNormal];
    [LQFLBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    LQFLBtn.titleLabel.font = kFont(14);
    [self.MainTabHeadView addSubview:LQFLBtn];
    [LQFLBtn addTarget:self action:@selector(ClickLQFL) forControlEvents:UIControlEventTouchUpInside];
    
    UILabel *hyqyLab = [[UILabel alloc]initWithFrame:CGRectMake(18, 282, LL_ScreenWidth-124, 45)];
    hyqyLab.font = BoldFont(18);
    hyqyLab.textColor = HexStringColor(@"#222222");
    hyqyLab.text = Localized(@"会员权益", nil);
    [self.MainTabHeadView addSubview:hyqyLab];
    
    [hyqyLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.MainTabHeadView).offset(272+LL_StatusBarAndNavigationBarHeight);
        make.left.equalTo(self.MainTabHeadView).offset(18);
        make.height.equalTo(45);
    }];
    
    self.QYNumLab = [[UILabel alloc]initWithFrame:CGRectMake(16, 108, LL_ScreenWidth-124, 45)];
    self.QYNumLab.font = kFont(14);
    self.QYNumLab.textColor = HexStringColor(@"#9C9C9C");
    [self.MainTabHeadView addSubview:self.QYNumLab];
    
    [self.QYNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.MainTabHeadView).offset(272+LL_StatusBarAndNavigationBarHeight);
        make.left.equalTo(hyqyLab.mas_right).offset(6);
        make.height.equalTo(45);
    }];
    
    UILabel *kjbLab = [[UILabel alloc]initWithFrame:CGRectMake(LL_ScreenWidth-200-34, 276+LL_StatusBarAndNavigationBarHeight, 200, 37)];
    kjbLab.font = kFont(12);
    kjbLab.textColor = HexStringColor(@"#7E7E7E");
    kjbLab.text = Localized(@"卡券包", nil);
    kjbLab.textAlignment = 2;
    [self.MainTabHeadView addSubview:kjbLab];
    
    UIImageView * KJBRView = [[UIImageView alloc]init];
    KJBRView.frame =CGRectMake(LL_ScreenWidth-18-12, 289+LL_StatusBarAndNavigationBarHeight, 12, 12);
    KJBRView.image = [UIImage imageNamed:@"Vip_icon_KJBRight"];
    [self.MainTabHeadView addSubview:KJBRView];
    
    UIButton * GoKJBBtn = [[UIButton alloc]init];
    GoKJBBtn.frame =CGRectMake(LL_ScreenWidth-200-34, 276+LL_StatusBarAndNavigationBarHeight, 234, 37);
    [GoKJBBtn addTarget:self action:@selector(ClickGoKJB) forControlEvents:UIControlEventTouchUpInside];
    [self.MainTabHeadView addSubview:GoKJBBtn];
        
    for (int i = 0; i<4; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*(LL_ScreenWidth/4.0-6.5)+13, 330+LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth/4.0-6.5, 108);
        [self.MainTabHeadView addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView).offset(0);
            make.centerX.equalTo(GNView);
            make.height.equalTo(46);
            make.width.equalTo(46);
        }];
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 52, LL_ScreenWidth/4.0-6.5, 21);
        CYGNLab.textColor = HexStringColor(@"#212121");
        CYGNLab.font = BoldFont(15);
        CYGNLab.textAlignment = 1;
        [GNView addSubview:CYGNLab];
        
        UILabel * hhhLab = [[UILabel alloc]init];
        hhhLab.frame = CGRectMake(0, 75, LL_ScreenWidth/4.0-6.5, 17);
        hhhLab.textColor = HexStringColor(@"#999999");
        hhhLab.font = kFont(12);
        hhhLab.textAlignment = 1;
        [GNView addSubview:hhhLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            CYGNLab.textColor = HexStringColor(@"#FFFFFF");
            hhhLab.textColor = HexStringColor(@"#636262");
        }
        
        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScreenWidth/4.0-6.5, 108);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickHY:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
        
        [self.ImgVArr addObject:GNImgV];
        [self.BLabArr addObject:CYGNLab];
        [self.KLabArr addObject:hhhLab];
    }
    
    for (int i = 0; i<4; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*(LL_ScreenWidth/4.0-6.5)+13, 442+LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth/4.0-6.5, 108);
        [self.MainTabHeadView addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView).offset(0);
            make.centerX.equalTo(GNView);
            make.height.equalTo(46);
            make.width.equalTo(46);
        }];
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 52, LL_ScreenWidth/4.0-6.5, 21);
        CYGNLab.textColor = HexStringColor(@"#212121");
        CYGNLab.font = BoldFont(15);
        CYGNLab.textAlignment = 1;
        [GNView addSubview:CYGNLab];
        
        UILabel * hhhLab = [[UILabel alloc]init];
        hhhLab.frame = CGRectMake(0, 75, LL_ScreenWidth/4.0-6.5, 17);
        hhhLab.textColor = HexStringColor(@"#999999");
        hhhLab.font = kFont(12);
        hhhLab.textAlignment = 1;
        [GNView addSubview:hhhLab];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            CYGNLab.textColor = HexStringColor(@"#FFFFFF");
            hhhLab.textColor = HexStringColor(@"#636262");
        }
        
        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScreenWidth/4.0-6.5, 108);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickGN:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
        
        [self.ImgVArr addObject:GNImgV];
        [self.BLabArr addObject:CYGNLab];
        [self.KLabArr addObject:hhhLab];
    }
    
//    UIView * LineView = [[UIView alloc]init];
//    LineView.frame = CGRectMake(0, 687, LL_ScreenWidth, 8);
//    LineView.backgroundColor = HexStringColor(@"#F5F5F5");
//    [self.MainTabHeadView addSubview:LineView];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor whiteColor];
    self.MainTableView.tableHeaderView = self.MainTabHeadView;
    [self.view addSubview:self.MainTableView];
    [self.MainTableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeCollectionsTableViewCell class])];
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
    
    self.HeadNavigationView = [[UIView alloc]init];
    self.HeadNavigationView.frame =CGRectMake(0, 0, LL_ScreenWidth, LL_StatusBarAndNavigationBarHeight);
    self.HeadNavigationView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:self.HeadNavigationView];
    
    _HeadNavigationTitleLab = [[UILabel alloc]init];
    _HeadNavigationTitleLab.font = BoldFont(20);
    _HeadNavigationTitleLab.textColor = HexStringColor(@"#262626");
    _HeadNavigationTitleLab.textAlignment = 1;
    _HeadNavigationTitleLab.frame = CGRectMake(0, LL_StatusBarHeight, LL_ScreenWidth, 44);
    _HeadNavigationTitleLab.text = Localized(@"会员中心", nil);
    [self.HeadNavigationView addSubview:_HeadNavigationTitleLab];
    
    _HeadNavigationBackButton = [[UIButton alloc]init];
    _HeadNavigationBackButton.frame = CGRectMake(9, LL_StatusBarHeight, 44, 44);
    [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [_HeadNavigationBackButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadNavigationView addSubview:_HeadNavigationBackButton];
    
    _HeadNavigationRightButton = [[UIButton alloc]init];
    _HeadNavigationRightButton.frame = CGRectMake(LL_ScreenWidth-86, LL_StatusBarHeight, 70, 44);
    self.HeadNavigationRightButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    [_HeadNavigationRightButton setTitle:Localized(@"等级说明", nil) forState:UIControlStateNormal];
    _HeadNavigationRightButton.titleLabel.font = kFont(14);
    [_HeadNavigationRightButton setTitleColor:HexStringColor(@"#5C5C5C") forState:UIControlStateNormal];
    [_HeadNavigationRightButton addTarget:self action:@selector(ClickDJSM) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadNavigationView addSubview:_HeadNavigationRightButton];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.MainTabHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
        UserNameLab.textColor = HexStringColor(@"#FFFFFF");
        hyqyLab.textColor = HexStringColor(@"#FFFFFF");
        self.QYNumLab.textColor = HexStringColor(@"#B7B6B6");
        kjbLab.textColor = HexStringColor(@"#707070");
        KJBRView.image = [UIImage imageNamed:@"Vip_icon_KJBRight_Dark"];
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        [_HeadNavigationRightButton setTitleColor:HexStringColor(@"#8E8E8E") forState:UIControlStateNormal];
        [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"BookDetail_icon_TopLeftBack"] forState:UIControlStateNormal];
    }
    [self UpdateDarkColor];
}

- (void)UpdateDarkColor{
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.HeadNavigationTitleLab.textColor = HexStringColor(@"#FFFFFF");
        CGFloat offSetHight = self.MainTableView.contentOffset.y;
        if (offSetHight>LL_StatusBarAndNavigationBarHeight) {
            if (offSetHight>LL_StatusBarAndNavigationBarHeight+50) {
                self.HeadNavigationView.backgroundColor =  [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:1.0];
            }else{
                self.HeadNavigationView.backgroundColor =  [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:(offSetHight-LL_StatusBarAndNavigationBarHeight)/50.0];
            }
        }else{
            self.HeadNavigationView.backgroundColor = [UIColor clearColor];
        }
    }else{
        _HeadNavigationTitleLab.textColor = HexStringColor(@"262626");
        CGFloat offSetHight = self.MainTableView.contentOffset.y;
        if (offSetHight>LL_StatusBarAndNavigationBarHeight) {
            if (offSetHight>LL_StatusBarAndNavigationBarHeight+50) {
                self.HeadNavigationView.backgroundColor =  [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0];
            }else{
                self.HeadNavigationView.backgroundColor =  [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:(offSetHight-LL_StatusBarAndNavigationBarHeight)/50.0];
            }
        }else{
            self.HeadNavigationView.backgroundColor = [UIColor clearColor];
        }
    }
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)ClickDJSM{
    MyHelpCenterViewController *VC = [[MyHelpCenterViewController alloc]init];
    VC.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)ClickLQFL{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools POSTCouponReissueWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:Localized(@"领取成功", nil) toView:nil];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
    }];
}

- (void)ClickGoKJB{
    MyCardStockViewController *VC = [[MyCardStockViewController alloc]init];
    VC.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)ClickHY:(UIButton *)Btn{
    if (Btn.tag == 1) {//免费书库
        MyHelpCenterViewController *VC = [[MyHelpCenterViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }else if (Btn.tag == 2){//装扮
        MyDressUpViewController *VC = [[MyDressUpViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }else if (Btn.tag == 3){//折扣
        MyHelpCenterViewController *VC = [[MyHelpCenterViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES]; 
    }else{
        MyHelpCenterViewController *VC = [[MyHelpCenterViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }
}




- (void)ClickGN:(UIButton *)Btn{
    if (Btn.tag == 0||Btn.tag == 1) {//签到
        MySignInViewController *VC = [[MySignInViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }else{//卡包劵
        MyCardStockViewController *VC = [[MyCardStockViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    [self UpdateDarkColor];
}

- (void)loadData{
    // 请求Vip
    [HttpTools POSTVipFreeEndWithParams:@{@"vip":[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].vip]} success:^(id  _Nonnull json) {
        BookListModel *cats = json;
        if (cats.success) {
            self.MainDataArr = [[NSMutableArray alloc]initWithArray:cats.books];
            dispatch_async(dispatch_get_main_queue(), ^{
                //回调或者说是通知主线程刷新，
                [self.MainTableView reloadData];
            });
            [self ClickGM];
        }
    } failure:^(NSError * _Nonnull error) {
            
    }];

}

- (void)ClickGM{
    [HttpTools POSTVIPWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * dataArr = resDic[@"effect"];
            self.EffectDataArr = [[NSMutableArray alloc]initWithArray:dataArr];
            [self.MainTabHeadView addSubview:self.filmCarousel];
            [self.filmCarousel scrollToItemAtIndex:[UserModel sharedUserModel].vip.intValue animated:NO];
            
            if (self.EffectDataArr.count>[UserModel sharedUserModel].vip.intValue) {
                NSDictionary * NowLDic = self.EffectDataArr[[UserModel sharedUserModel].vip.intValue];
                NSArray * rightsArr = NowLDic[@"rights"];
                int num = 0;
                for (int i = 0; i<self.KLabArr.count; i++) {
                    UIImageView * IMV = self.ImgVArr[i];
                    UILabel * BLAV = self.BLabArr[i];
                    UILabel * KLAV = self.KLabArr[i];
                    if (rightsArr.count>i) {
                        NSDictionary * RDic = rightsArr[i];
                        IMV.image = [UIImage imageNamed:[NSString stringWithFormat:@"%@",RDic[@"icon"]]];
                        BLAV.text = [NSString stringWithFormat:@"%@",RDic[@"name"]];
                        KLAV.text = [NSString stringWithFormat:@"%@",RDic[@"subtitle"]];
                        
                        num = num + [RDic[@"iseffect"] intValue];
                    }
                }
                self.QYNumLab.text = [NSString stringWithFormat:@"%d/%lu",num,(unsigned long)rightsArr.count];
            }
            
            dispatch_async(dispatch_get_main_queue(), ^{
                //回调或者说是通知主线程刷新，
                [self.MainTableView reloadData];
            });
            
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
    }];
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
    CGFloat H = (self.MainDataArr.count-1)/4 + 1;
    rowHeight = floor(((width-17) * 96.0/72.0 + 75)*H +18);
    return rowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (self.MainDataArr.count>0) {
        return 69;
    } else {
        return 0;
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView * sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 69);
    sectionHeaderView.backgroundColor = [UIColor whiteColor];
    
    UIView * LineView = [[UIView alloc]init];
    LineView.frame = CGRectMake(0, 0, LL_ScreenWidth, 8);
    LineView.backgroundColor = HexStringColor(@"#F4F4F5");
    [sectionHeaderView addSubview:LineView];
    
    if (section == 0) {
        UILabel * LeftTitleLab = [[UILabel alloc]init];
        LeftTitleLab.frame = CGRectMake(18, 28, LL_ScreenWidth-36, 28);
        LeftTitleLab.font = BoldFont(20);
        LeftTitleLab.text = Localized(@"会员免费", nil);
        LeftTitleLab.textColor = HexStringColor(@"#212121");
        [sectionHeaderView addSubview:LeftTitleLab];
        
        UILabel * RightTitleLab = [[UILabel alloc]init];
        RightTitleLab.frame = CGRectMake(18, 28, LL_ScreenWidth-36, 28);
        RightTitleLab.font = kFont(12);
        RightTitleLab.text = Localized(@"会员免费畅读", nil);
        RightTitleLab.textColor = HexStringColor(@"#7E7E7E");
        RightTitleLab.textAlignment = 2;
        [sectionHeaderView addSubview:RightTitleLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            sectionHeaderView.backgroundColor = HexStringColor(@"#1F1F1F");
            LineView.backgroundColor = HexStringColor(@"#111111");
            LeftTitleLab.textColor = HexStringColor(@"#FFFFFF");
            RightTitleLab.textColor = HexStringColor(@"#707070");
        }
    }else{
        UILabel * LeftTitleLab = [[UILabel alloc]init];
        LeftTitleLab.frame = CGRectMake(16, 8, LL_ScreenWidth-32, 45);
        LeftTitleLab.font = BoldFont(18);
        LeftTitleLab.text = Localized(@"精品书库", nil);
        LeftTitleLab.textColor = HexStringColor(@"#212121");
        [sectionHeaderView addSubview:LeftTitleLab];
        
        UILabel * RightTitleLab = [[UILabel alloc]init];
        RightTitleLab.frame = CGRectMake(16, 11, LL_ScreenWidth-32, 40);
        RightTitleLab.font = kFont(14);
        RightTitleLab.text = Localized(@"精品连载免费读", nil);
        RightTitleLab.textColor = HexStringColor(@"#3C3C3C");
        RightTitleLab.textAlignment = 2;
        [sectionHeaderView addSubview:RightTitleLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            sectionHeaderView.backgroundColor = HexStringColor(@"#1F1F1F");
            LineView.backgroundColor = HexStringColor(@"#111111");
            LeftTitleLab.textColor = HexStringColor(@"#FFFFFF");
            RightTitleLab.textColor = HexStringColor(@"#707070");
        }
    }
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
}

#pragma mark - iCarouselDataSource
-(NSInteger)numberOfItemsInCarousel:(iCarousel *)carousel{
    return self.filmImageNameArr.count;
}

-(UIView *)carousel:(iCarousel *)carousel viewForItemAtIndex:(NSInteger)index reusingView:(UIView *)view{
    
    UIImage *image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:index]];
    if (view == nil) {
        view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, 178)];
        view.backgroundColor = [UIColor clearColor];
        
        
        
        UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(20, 0, LL_ScreenWidth-40, 178)];
        imageView.tag = 1000+index;
        [view addSubview:imageView];
        
        UIView *HHBGView = [[UIImageView alloc] initWithFrame:CGRectMake(20, 0, LL_ScreenWidth-40, 178)];
        HHBGView.tag = 1000+index;
        [view addSubview:HHBGView];
        
        UILabel * VBLab = [[UILabel alloc]init];
        VBLab.font = BoldFont(24);
        VBLab.frame = CGRectMake(12, 23, 100, 33);
        [imageView addSubview:VBLab];
        
        UILabel * DQDJLab = [[UILabel alloc]init];
        DQDJLab.font = kFont(14);
        DQDJLab.frame = CGRectMake(0, 10, LL_ScreenWidth-40-10, 20);
        DQDJLab.textAlignment = 2;
        [imageView addSubview:DQDJLab];
        
        UILabel * XFLab = [[UILabel alloc]init];
        XFLab.font = kFont(14);
        XFLab.frame = CGRectMake(12, 74, LL_ScreenWidth-22, 20);
        [imageView addSubview:XFLab];
        
        UILabel * CZZLab = [[UILabel alloc]init];
        CZZLab.font = BoldFont(14);
        CZZLab.frame = CGRectMake(12, 149, LL_ScreenWidth-22, 20);
        [imageView addSubview:CZZLab];
        
        NSDictionary *LVDic;
        if (index==0) {
            UIImageView *imageView2 = [[UIImageView alloc] initWithFrame:CGRectMake(LL_ScreenWidth-8, 9, 342, 160)];
            imageView2.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:1]];
            [view addSubview:imageView2];
            
            if (self.EffectDataArr.count>0) {
                LVDic = self.EffectDataArr[0];
            }
            VBLab.textColor = HexStringColor(@"#FFFFFF");
            DQDJLab.textColor = HexStringColor(@"#FFFFFF");
            VBLab.text = @"VIP0";
            XFLab.textColor = HexStringColor(@"#FFFFFF");
            CZZLab.textColor = HexStringColor(@"#FFFFFF");
        }
        if (index==1) {
            UIImageView *imageView2 = [[UIImageView alloc] initWithFrame:CGRectMake(-334, 9, 342, 160)];
            imageView2.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:0]];
            [view addSubview:imageView2];
            
            UIImageView *imageView3 = [[UIImageView alloc] initWithFrame:CGRectMake(LL_ScreenWidth-8, 9, 342, 160)];
            imageView3.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:2]];
            [view addSubview:imageView3];
            
            UIImageView *VIPTBIMG = [[UIImageView alloc] initWithFrame:CGRectMake(3, 3, 74, 74)];
            VIPTBIMG.image = [UIImage imageNamed:@"Vip_icon_MemberLV1"];
            [imageView addSubview:VIPTBIMG];
            VBLab.frame = CGRectMake(80, 23, 100, 33);
            if (self.EffectDataArr.count>1) {
                LVDic = self.EffectDataArr[1];
            }
            VBLab.textColor = HexStringColor(@"#FFFFFF");
            DQDJLab.textColor = HexStringColor(@"#FFFFFF");
            VBLab.text = @"VIP1";
            XFLab.textColor = HexStringColor(@"#FFFFFF");
            CZZLab.textColor = HexStringColor(@"#FFFFFF");
        }
        if (index==2) {
            UIImageView *imageView2 = [[UIImageView alloc] initWithFrame:CGRectMake(-334, 9, 342, 160)];
            imageView2.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:1]];
            [view addSubview:imageView2];
            
            UIImageView *imageView3 = [[UIImageView alloc] initWithFrame:CGRectMake(LL_ScreenWidth-8, 9, 342, 160)];
            imageView3.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:3]];
            [view addSubview:imageView3];
            UIImageView *VIPTBIMG = [[UIImageView alloc] initWithFrame:CGRectMake(3, 3, 74, 74)];
            VIPTBIMG.image = [UIImage imageNamed:@"Vip_icon_MemberLV2"];
            [imageView addSubview:VIPTBIMG];
            VBLab.frame = CGRectMake(80, 23, 100, 33);
            if (self.EffectDataArr.count>2) {
                LVDic = self.EffectDataArr[2];
            }
            VBLab.textColor = HexStringColor(@"#FFFFFF");
            DQDJLab.textColor = HexStringColor(@"#FFFFFF");
            VBLab.text = @"VIP2";
            XFLab.textColor = HexStringColor(@"#FFFFFF");
            CZZLab.textColor = HexStringColor(@"#FFFFFF");
        }
        if (index==3) {
            UIImageView *imageView2 = [[UIImageView alloc] initWithFrame:CGRectMake(-334, 9, 342, 160)];
            imageView2.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:2]];
            [view addSubview:imageView2];
            
            UIImageView *imageView3 = [[UIImageView alloc] initWithFrame:CGRectMake(LL_ScreenWidth-8, 9, 342, 160)];
            imageView3.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:4]];
            [view addSubview:imageView3];
            UIImageView *VIPTBIMG = [[UIImageView alloc] initWithFrame:CGRectMake(3, 3, 74, 74)];
            VIPTBIMG.image = [UIImage imageNamed:@"Vip_icon_MemberLV3"];
            [imageView addSubview:VIPTBIMG];
            VBLab.frame = CGRectMake(80, 23, 100, 33);
            if (self.EffectDataArr.count>3) {
                LVDic = self.EffectDataArr[3];
            }
            VBLab.textColor = HexStringColor(@"#FFFFFF");
            DQDJLab.textColor = HexStringColor(@"#FFFFFF");
            VBLab.text = @"VIP3";
            XFLab.textColor = HexStringColor(@"#FFFFFF");
            CZZLab.textColor = HexStringColor(@"#FFFFFF");
        }
        if (index==4) {
            UIImageView *imageView2 = [[UIImageView alloc] initWithFrame:CGRectMake(-334, 9, 342, 160)];
            imageView2.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:3]];
            [view addSubview:imageView2];
            
            UIImageView *imageView3 = [[UIImageView alloc] initWithFrame:CGRectMake(LL_ScreenWidth-8, 9, 342, 160)];
            imageView3.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:5]];
            [view addSubview:imageView3];
            UIImageView *VIPTBIMG = [[UIImageView alloc] initWithFrame:CGRectMake(3, 3, 74, 74)];
            VIPTBIMG.image = [UIImage imageNamed:@"Vip_icon_MemberLV4"];
            [imageView addSubview:VIPTBIMG];
            VBLab.frame = CGRectMake(80, 23, 100, 33);
            if (self.EffectDataArr.count>4) {
                LVDic = self.EffectDataArr[4];
            }
            VBLab.textColor = HexStringColor(@"#FFFFFF");
            DQDJLab.textColor = HexStringColor(@"#FFFFFF");
            VBLab.text = @"VIP4";
            XFLab.textColor = HexStringColor(@"#FFFFFF");
            CZZLab.textColor = HexStringColor(@"#FFFFFF");
        }
        if (index==5) {
            UIImageView *imageView2 = [[UIImageView alloc] initWithFrame:CGRectMake(-334, 9, 342, 160)];
            imageView2.image = [UIImage imageNamed:[self.filmImageNameArr objectAtIndex:4]];
            [view addSubview:imageView2];
            UIImageView *VIPTBIMG = [[UIImageView alloc] initWithFrame:CGRectMake(3, 3, 74, 74)];
            VIPTBIMG.image = [UIImage imageNamed:@"Vip_icon_MemberLV5"];
            [imageView addSubview:VIPTBIMG];
            VBLab.frame = CGRectMake(80, 23, 100, 33);
            if (self.EffectDataArr.count>5) {
                LVDic = self.EffectDataArr[5];
            }
            VBLab.textColor = HexStringColor(@"#FFFFFF");
            DQDJLab.textColor = HexStringColor(@"#FFFFFF");
            VBLab.text = @"VIP5";
            XFLab.textColor = HexStringColor(@"#FFFFFF");
            CZZLab.textColor = HexStringColor(@"#FFFFFF");
        }
        
        if ([[UserModel sharedUserModel].vip intValue]>[LVDic[@"level"] intValue]) {
            XFLab.text = Localized(@"消费升级会员享受8大权益", nil);
            CZZLab.text = Localized(@"当前高于该等级", nil);
            DQDJLab.text = @"";
        }else if ([[UserModel sharedUserModel].vip intValue]==[LVDic[@"level"] intValue]) {
            DQDJLab.text = Localized(@"当前等级", nil);
            if (index==5) {
                XFLab.text = Localized(@"您已享受会员所有权益啦", nil);
                CZZLab.text = Localized(@"祝您玩得开心～", nil);
            }else{
                CZZLab.frame = CGRectMake(12, 149, LL_ScreenWidth-22, 20);
                XFLab.text = Localized(@"消费升级会员享受8大权益", nil);
                CZZLab.text = [NSString stringWithFormat:@"升级到VIP%d需%@成长值",[LVDic[@"level"] intValue]+1,LVDic[@"nextexp"]];
                
                UILabel * JDLab = [[UILabel alloc]init];
                JDLab.font = kFont(12);
                JDLab.frame = CGRectMake(0, 119, LL_ScreenWidth-40-55, 17);
                JDLab.textAlignment = 2;
                [imageView addSubview:JDLab];

                NSDictionary *NowLDic;
                if (index==0) {
                    if (self.EffectDataArr.count>1) {
                        NowLDic = self.EffectDataArr[0];
                    }
//                    JDTImgV.image = [UIImage imageNamed:@"VIP_BGImgV_0"];
//                    SowImgV.backgroundColor = HexStringColor(@"#F5F5F5");
//                    SowImgV.frame = CGRectMake(22, 132, (LL_ScreenWidth-194)*([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue]), 6);
                    JDLab.text = [NSString stringWithFormat:@"%@/%@",[UserModel sharedUserModel].vipexp,NowLDic[@"nextexp"]];
                    JDLab.textColor = HexStringColor(@"#FFFFFF");
//                    UPImgV.image = [UIImage imageNamed:@"Vip_icon_UPUPUP"];
                    //(20, 0, LL_ScreenWidth-40, 178)
                    ZYHBezierPathView  * BSEView = [[ZYHBezierPathView alloc]initWithBGColor:HexStringColor(@"#B0B0B0") AndStartColor:HexStringColor(@"#ABACAD") AndJD:([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue])];
                    BSEView.frame = CGRectMake(18, 129-42-15, LL_ScreenWidth-36, 12+42);
                    [HHBGView addSubview:BSEView];
                }else if (index==1) {
                    if (self.EffectDataArr.count>2) {
                        NowLDic = self.EffectDataArr[1];
                    }
//                    JDTImgV.image = [UIImage imageNamed:@"VIP_BGImgV_1"];
//                    SowImgV.backgroundColor = HexStringColor(@"#E3F0FF");
//                    SowImgV.frame = CGRectMake(22, 132, (LL_ScreenWidth-194)*([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue]), 6);
                    JDLab.text = [NSString stringWithFormat:@"%@/%@",[UserModel sharedUserModel].vipexp,NowLDic[@"nextexp"]];
                    JDLab.textColor = HexStringColor(@"#FFFFFF");
//                    UPImgV.image = [UIImage imageNamed:@"Vip_icon_UPUPUP1"];
                    ZYHBezierPathView  * BSEView = [[ZYHBezierPathView alloc]initWithBGColor:HexStringColor(@"#6C7DAB") AndStartColor:HexStringColor(@"#6A7EB8") AndJD:([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue])];
                    BSEView.frame = CGRectMake(18, 129-42-15, LL_ScreenWidth-36, 12+42);
                    [HHBGView addSubview:BSEView];
                }else if (index==2) {
                    if (self.EffectDataArr.count>3) {
                        NowLDic = self.EffectDataArr[2];
                    }
//                    JDTImgV.image = [UIImage imageNamed:@"VIP_BGImgV_2"];
//                    SowImgV.backgroundColor = HexStringColor(@"#E3F0FF");
//                    SowImgV.frame = CGRectMake(22, 132, (LL_ScreenWidth-194)*([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue]), 6);
                    JDLab.text = [NSString stringWithFormat:@"%@/%@",[UserModel sharedUserModel].vipexp,NowLDic[@"nextexp"]];
                    JDLab.textColor = HexStringColor(@"#FFFFFF");
//                    UPImgV.image = [UIImage imageNamed:@"Vip_icon_UPUPUP2"];
                    ZYHBezierPathView  * BSEView = [[ZYHBezierPathView alloc]initWithBGColor:HexStringColor(@"#5989C9") AndStartColor:HexStringColor(@"#4D89DB") AndJD:([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue])];
                    BSEView.frame = CGRectMake(18, 129-42-15, LL_ScreenWidth-36, 12+42);
                    [HHBGView addSubview:BSEView];
                }else if (index==3) {
                    if (self.EffectDataArr.count>4) {
                        NowLDic = self.EffectDataArr[3];
                    }
//                    JDTImgV.image = [UIImage imageNamed:@"VIP_BGImgV_3"];
//                    SowImgV.backgroundColor = HexStringColor(@"#FFF0F4");
//                    SowImgV.frame = CGRectMake(22, 132, (LL_ScreenWidth-194)*([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue]), 6);
                    JDLab.text = [NSString stringWithFormat:@"%@/%@",[UserModel sharedUserModel].vipexp,NowLDic[@"nextexp"]];
                    JDLab.textColor = HexStringColor(@"#FFFFFF");
//                    UPImgV.image = [UIImage imageNamed:@"Vip_icon_UPUPUP3"];
                    ZYHBezierPathView  * BSEView = [[ZYHBezierPathView alloc]initWithBGColor:HexStringColor(@"#E77BA3") AndStartColor:HexStringColor(@"#E9517F") AndJD:([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue])];
                    BSEView.frame = CGRectMake(18, 129-42-15, LL_ScreenWidth-36, 12+42);
                    [HHBGView addSubview:BSEView];
                }else if (index==4) {
                    if (self.EffectDataArr.count>5) {
                        NowLDic = self.EffectDataArr[4];
                    }
//                    JDTImgV.image = [UIImage imageNamed:@"VIP_BGImgV_4"];
//                    SowImgV.backgroundColor = HexStringColor(@"#FDEAFF");
//                    SowImgV.frame = CGRectMake(22, 132, (LL_ScreenWidth-194)*([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue]), 6);
                    JDLab.text = [NSString stringWithFormat:@"%@/%@",[UserModel sharedUserModel].vipexp,NowLDic[@"nextexp"]];
                    JDLab.textColor = HexStringColor(@"#FFFFFF");
//                    UPImgV.image = [UIImage imageNamed:@"Vip_icon_UPUPUP4"];
                    ZYHBezierPathView  * BSEView = [[ZYHBezierPathView alloc]initWithBGColor:HexStringColor(@"#A06EEE") AndStartColor:HexStringColor(@"#BA93F9") AndJD:([UserModel sharedUserModel].vipexp.floatValue/[NowLDic[@"nextexp"] floatValue])];
                    BSEView.frame = CGRectMake(18, 129-42-15, LL_ScreenWidth-36, 12+42);
                    [HHBGView addSubview:BSEView];
                }
            }
        }else{
            DQDJLab.text = @"";
            XFLab.text = Localized(@"消费升级会员享受8大权益", nil);
            NSDictionary *LastLDic;
            if (index==1) {
                if (self.EffectDataArr.count>1) {
                    LastLDic = self.EffectDataArr[0];
                }
                CZZLab.text = [NSString stringWithFormat:@"成长值达到%@可升级",LastLDic[@"nextexp"]];
            }else if (index==2) {
                if (self.EffectDataArr.count>2) {
                    LastLDic = self.EffectDataArr[1];
                }
                CZZLab.text = [NSString stringWithFormat:@"成长值达到%@可升级",LastLDic[@"nextexp"]];
            }else if (index==3) {
                if (self.EffectDataArr.count>3) {
                    LastLDic = self.EffectDataArr[2];
                }
                CZZLab.text = [NSString stringWithFormat:@"成长值达到%@可升级",LastLDic[@"nextexp"]];
            }else if (index==4) {
                if (self.EffectDataArr.count>4) {
                    LastLDic = self.EffectDataArr[3];
                }
                CZZLab.text = [NSString stringWithFormat:@"成长值达到%@可升级",LastLDic[@"nextexp"]];
            }else if (index==5) {
                if (self.EffectDataArr.count>5) {
                    LastLDic = self.EffectDataArr[4];
                }
                CZZLab.text = [NSString stringWithFormat:@"成长值达到%@可升级",LastLDic[@"nextexp"]];
            }
            
        }
    }
    UIImageView *imageView = [view viewWithTag:1000+index];
    imageView.image = image;
    
    return view;
}

#pragma mark - iCarouselDelegate
- (void)carouselDidEndScrollingAnimation:(iCarousel *)carousel{
    NSLog(@"___1 %lu",carousel.currentItemIndex);
    UIView *view = carousel.currentItemView;
    view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.selectView = view;
}

- (void)carouselDidScroll:(iCarousel *)carousel{
    NSLog(@"___2 %lu",carousel.currentItemIndex);
    if (self.selectView != carousel.currentItemView) {
        self.selectView.backgroundColor = [UIColor clearColor];
        UIView *view = carousel.currentItemView;
        view.backgroundColor = [UIColor whiteColor];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            view.backgroundColor = HexStringColor(@"#1F1F1F");
        }
    }
    
}

- (void)carouselCurrentItemIndexDidChange:(iCarousel *)carousel{
    NSLog(@"___3 %lu",carousel.currentItemIndex);
    self.selectView = carousel.currentItemView;
    if (self.EffectDataArr.count>carousel.currentItemIndex) {
        NSDictionary * NowLDic = self.EffectDataArr[carousel.currentItemIndex];
        NSArray * rightsArr = NowLDic[@"rights"];
        int num = 0;
        for (int i = 0; i<self.KLabArr.count; i++) {
            UIImageView * IMV = self.ImgVArr[i];
            UILabel * BLAV = self.BLabArr[i];
            UILabel * KLAV = self.KLabArr[i];
            if (rightsArr.count>i) {
                NSDictionary * RDic = rightsArr[i];
                IMV.image = [UIImage imageNamed:[NSString stringWithFormat:@"%@",RDic[@"icon"]]];
                BLAV.text = [NSString stringWithFormat:@"%@",RDic[@"name"]];
                KLAV.text = [NSString stringWithFormat:@"%@",RDic[@"subtitle"]];
                
                num = num + [RDic[@"iseffect"] intValue];
            }
        }
        self.QYNumLab.text = [NSString stringWithFormat:@"%d/%lu",num,(unsigned long)rightsArr.count];
    }
}

-(CATransform3D)carousel:(iCarousel *)carousel itemTransformForOffset:(CGFloat)offset baseTransform:(CATransform3D)transform{
    static CGFloat max_sacle = 1.0f;
    static CGFloat min_scale = 0.8f;
    if (offset <= 1 && offset >= -1) {
        float tempScale = offset < 0 ? 1+offset : 1-offset;
        float slope = (max_sacle - min_scale) / 1;
        
        CGFloat scale = min_scale + slope*tempScale;
        transform = CATransform3DScale(transform, scale, scale, 1);
    }else{
        transform = CATransform3DScale(transform, min_scale, min_scale, 1);
    }
    
    return CATransform3DTranslate(transform, offset * self.filmCarousel.itemWidth * 1.4, 0.0, 0.0);
}

- (CGFloat)carousel:(iCarousel *)carousel valueForOption:(iCarouselOption)option withDefault:(CGFloat)value{
//    if (value > 4) {
//        return 4;
//    }
//    if (value < 0) {
//        return 0;
//    }
    return value;
}

#pragma mark - LazyLoad
-(iCarousel *)filmCarousel{
    if (_filmCarousel == nil) {
        _filmCarousel = [[iCarousel alloc] initWithFrame:CGRectMake(0, 78+LL_StatusBarAndNavigationBarHeight, self.view.frame.size.width, 178)];
        _filmCarousel.delegate = self;
        _filmCarousel.dataSource = self;
        _filmCarousel.backgroundColor = [UIColor whiteColor];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _filmCarousel.backgroundColor = HexStringColor(@"#1F1F1F");
        }
        _filmCarousel.bounces = NO;
        _filmCarousel.pagingEnabled = YES;
        _filmCarousel.type = iCarouselTypeRotary;
    }
    return _filmCarousel;
}

- (NSMutableArray *)filmImageNameArr{
    if (!_filmImageNameArr) {
        _filmImageNameArr = [NSMutableArray array];
        for (int i = 0; i< 6; i++) {
            [_filmImageNameArr addObject:[NSString stringWithFormat:@"Vip_BG_%d",i]];
        }
    }
    return _filmImageNameArr;
}

- (NSMutableArray *)filmNameArr{
    if (!_filmNameArr) {
        _filmNameArr = [NSMutableArray array];
        for (int i = 0; i< 6; i++) {
            [_filmNameArr addObject:[NSString stringWithFormat:@"film %d",i]];
        }
    }
    return _filmNameArr;
}

@end
