//
//  RedEnvelopeDetailViewController.m
//  DLXK
//
//  Created by dlxk on 2022/1/13.
//

#import "RedEnvelopeDetailViewController.h"
#import "RedEnvelopeDetailTableViewCell.h"
@interface RedEnvelopeDetailViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger MessageTablePage;

@property (nonatomic, strong) UIView *LQHeadView;

@property (nonatomic, strong) UIImageView *CoverImageV;

@property (nonatomic, strong) UILabel *BookNameLab;

@property (nonatomic, strong) UIImageView *UserImageV;

@property (nonatomic, strong) UILabel *ZZNameLab;

@property (nonatomic, strong) UILabel *BookJJLab;

@property (nonatomic, strong) UILabel *huoquJELab;

@property (nonatomic, strong) UIView *GrayView;
@property (nonatomic, strong) UILabel *LQLab;

@property (nonatomic,copy) NSDictionary * HBDic;
@end

@implementation RedEnvelopeDetailViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.MainDataArr = [[NSMutableArray alloc]init];

    [self buildUI];
    [self loadData];
   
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

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)buildUI{
    _LQHeadView = [[UIView alloc]init];
    _LQHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 374+32);//420
    _LQHeadView.backgroundColor = [UIColor whiteColor];
    
    UIImageView *HeadBGImg = [[UIImageView alloc]init];
    HeadBGImg.frame = CGRectMake(0, 0, LL_ScreenWidth, 176);
    HeadBGImg.image = [UIImage imageNamed:@"RedEnvelopeDetail_icon_HeadBG"];
    [_LQHeadView addSubview:HeadBGImg];
    
    UIButton *backBtn = [[UIButton alloc]init];
    backBtn.frame = CGRectMake(5, LL_StatusBarHeight, 44, 44);
    [backBtn setImage:[UIImage imageNamed:@"MySignIn_icon_LeftBack"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [_LQHeadView addSubview:backBtn];
    
    _CoverImageV = [[UIImageView alloc]init];
//    _CoverImageV.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
//    _CoverImageV.layer.shadowOffset = CGSizeMake(0,0);
//    _CoverImageV.layer.shadowRadius = 6;
//    _CoverImageV.layer.shadowOpacity = 1;
    _CoverImageV.layer.cornerRadius = 5;
    _CoverImageV.layer.masksToBounds = YES;
    _CoverImageV.userInteractionEnabled = YES;
    [_LQHeadView addSubview:_CoverImageV];
    
    
    _BookNameLab = [[UILabel alloc]init];
    _BookNameLab.font = BoldFont(18);
    _BookNameLab.textColor = HexStringColor(@"#333333");
    _BookNameLab.textAlignment = 1;
    [_LQHeadView addSubview:_BookNameLab];
    
    _UserImageV = [[UIImageView alloc]init];
    _UserImageV.layer.cornerRadius = 12;
    _UserImageV.layer.masksToBounds = YES;
    [_LQHeadView addSubview:_UserImageV];
    
    _ZZNameLab = [[UILabel alloc]init];
    _ZZNameLab.font = kFont(14);
    _ZZNameLab.textColor = HexStringColor(@"#8E8E8E");
    [_LQHeadView addSubview:_ZZNameLab];
    
    _BookJJLab = [[UILabel alloc]init];
    _BookJJLab.font = kFont(14);
    _BookJJLab.textColor = HexStringColor(@"#8E8E8E");
    _BookJJLab.textAlignment = 1;
    [_LQHeadView addSubview:_BookJJLab];
    
    
    _huoquJELab = [[UILabel alloc]init];
    _huoquJELab.textColor = HexStringColor(@"#FF544C");
    _huoquJELab.font = kFont(14);
    _huoquJELab.textAlignment = 1;
    [_LQHeadView addSubview:_huoquJELab];
    
    self.CoverImageV.frame = CGRectMake(LL_ScreenWidth/2.0-45.5, 88, 91, 122);
    
    self.BookNameLab.frame = CGRectMake(0, 222, LL_ScreenWidth, 25);
    
    [self.ZZNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.LQHeadView).offset(16);
        make.top.equalTo(self.LQHeadView).offset(255);
        make.height.equalTo(20);
    }];
    
    [self.UserImageV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.ZZNameLab);
        make.right.equalTo(self.ZZNameLab.mas_left).offset(-8);
        make.height.equalTo(24);
        make.width.equalTo(24);
    }];

    self.BookJJLab.frame = CGRectMake(0, 283, LL_ScreenWidth, 20);
    
    self.huoquJELab.frame = CGRectMake(0, 315, LL_ScreenWidth, 47);
    
    _GrayView = [[UIView alloc]init];
    _GrayView.backgroundColor = HexStringColor(@"#F7F7F7");
    [_LQHeadView addSubview:_GrayView];
   
    
    _LQLab = [[UILabel alloc]init];
    _LQLab.frame = CGRectMake(18, 6, LL_ScreenWidth, 20);
    _LQLab.textColor = HexStringColor(@"#9B9B9B");
    _LQLab.font = kFont(14);
    [_LQHeadView addSubview:_LQLab];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.MainTableView];

    self.MainTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MainTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MainTableView.mj_footer resetNoMoreData];
        }
        [self loadData];
    }];
//    self.MainTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
//        [self loadMoreData];
//    }];
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    self.MainTableView.tableHeaderView = _LQHeadView;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        _LQHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
        HeadBGImg.image = [UIImage imageNamed:@"RedEnvelopeDetail_icon_HeadBG_Dark"];
        _BookNameLab.textColor = HexStringColor(@"#FFFFFF");
        _ZZNameLab.textColor = HexStringColor(@"#8E8E8E");
        _BookJJLab.textColor = HexStringColor(@"#8E8E8E");
        _huoquJELab.textColor = HexStringColor(@"#FF544C");
        _GrayView.backgroundColor = HexStringColor(@"#282828");
        _LQLab.textColor = HexStringColor(@"#4D4D4D");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
}

- (void)OGItap{
    NSDictionary *binfo = _HBDic[@"binfo"];
    [self goToBookDetailsWithID:[NSString stringWithFormat:@"%@",binfo[@"_id"]] WithLastVCName:@"RedEnvelopeDetailViewController" WithBookType:[NSString stringWithFormat:@"%@",binfo[@"zt"]]];
}

- (void)loadData{
    _MessageTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools HongbaoDetailWithParams:@{@"hid":self.HIDStr,@"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        NSLog(@"%@",resDic);
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"draw"];
            self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
            if ([resDic[@"mine"] intValue] > 0) {//打开
                self.LQHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 406+16);
                self.GrayView.frame = CGRectMake(0, 374, LL_ScreenWidth, 32);
                self.LQLab.frame = CGRectMake(18, 374, LL_ScreenWidth, 32);
                self.huoquJELab.hidden = NO;
            }else{//领完
                self.LQHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 347+16);
                self.GrayView.frame = CGRectMake(0, 315, LL_ScreenWidth, 32);
                self.LQLab.frame = CGRectMake(18, 315, LL_ScreenWidth, 32);
                self.huoquJELab.hidden = YES;
            }
            [self.MainTableView reloadData];
            
            self.HBDic = resDic;
            UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap)];
            [self.CoverImageV addGestureRecognizer:Otap];
            
            [self.CoverImageV loadImageWithUrl:[NSString stringWithFormat:@"%@",resDic[@"binfo"][@"cover"]] placeHolder:nil];
            
            self.BookNameLab.text = [NSString stringWithFormat:@"%@",resDic[@"binfo"][@"title"]];
            
            [self.UserImageV loadImageWithUrl:[NSString stringWithFormat:@"%@",resDic[@"uinfo"][@"avatar"]] placeHolder:nil];
            
            self.ZZNameLab.text = [NSString stringWithFormat:@"%@",resDic[@"uinfo"][@"nick"]];
            
            self.BookJJLab.text = [NSString stringWithFormat:@"%@",resDic[@"slogan"]];
            
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"%@%@",resDic[@"mine"],Localized(@"rechargeXingKongBiTitle", nil)]];

            [Availatt addAttribute:NSFontAttributeName value:[UIFont fontWithName:Localized(@"DINCondensedFontName", nil) size:40] range:NSMakeRange(0,[NSString stringWithFormat:@"%@",resDic[@"mine"]].length)];
            self.huoquJELab.attributedText = Availatt;
            
            long All = 0;
            for (int i = 0; i<self.MainDataArr.count; i++) {
                NSDictionary * Dic = self.MainDataArr[i];
                All = All + [Dic[@"money"] intValue];
            }
            self.LQLab.text = [NSString stringWithFormat:@"已领取%lu/%@个，共%ld/%@星空币",(unsigned long)self.MainDataArr.count,resDic[@"num"],All,resDic[@"money"]];
            
            if (self.MainDataArr.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.MessageTablePage += 1;
                [self.MainTableView.mj_footer resetNoMoreData];
            }
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
    }];
}

- (void)loadMoreData{
    [HttpTools HongbaoDetailWithParams:@{@"hid":self.HIDStr,@"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"draw"];
            [self.MainDataArr addObjectsFromArray:DataArr];
            [self.MainTableView reloadData];
            
            if (DataArr.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.MessageTablePage += 1;
                !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
            }
        } else {
            !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
    }];
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MainDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    RedEnvelopeDetailTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[RedEnvelopeDetailTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary * Dic = self.MainDataArr[indexPath.row];
    cell.CellDic = Dic;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 72;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

}
@end
