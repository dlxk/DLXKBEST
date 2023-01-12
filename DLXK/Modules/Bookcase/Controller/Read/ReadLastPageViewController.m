//
//  ReadLastPageViewController.m
//  DLXK
//
//  Created by dlxk on 2021/7/8.
//

#import "ReadLastPageViewController.h"
#import "HomeBookListTableViewCell.h"
#import "HomeSectionHeaderView.h"
#import "TabBarViewController.h"

#import "AllCommentListViewController.h"
#import "NewBookGiftView.h"
@interface ReadLastPageViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) UIButton *HeadNavigationBackButton;
@property (nonatomic, strong) UIButton *BookcaseBtn;

@property (nonatomic, strong) UIImageView *JoinBookcaseImgView;
@property (nonatomic, strong) UIImageView *QPLImgView;
@property (nonatomic, strong) UIImageView *SLWImgView;

@property (nonatomic, strong) UILabel *QSJLab;

@property (nonatomic, strong) UITableView *MainTableView;

@property (nonatomic, strong) NSMutableArray *GuessYouLikeDataArr;//猜你喜欢

@property (nonatomic, strong) UIButton *maskBtn;

@end

@implementation ReadLastPageViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
//    self.navigationItem.title = Localized(@"BookLastSWYTitle", nil);
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self BuildUI];
    [self loadNewData];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    // Do any additional setup after loading the view.
}

- (void)loadNewData {
    [HttpTools getBookDetailsRecommendBooksWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.BookMessageModel._id]} success:^(id  _Nonnull json) {
        BookListModel *model = json;
        if (model.success) {
            self.GuessYouLikeDataArr = [[NSMutableArray alloc]initWithArray:model.books];
        }
        [self.MainTableView reloadData];
    } failure:^(NSError * _Nonnull error) {
    }];
}

- (void)BuildUI{
    UIView * headView = [[UIView alloc]init];
    headView.frame = CGRectMake(0, 0, LL_ScreenWidth, 177+53+LL_StatusBarAndNavigationBarHeight);
    headView.backgroundColor = HexStringColor(@"#F7F7F7");
    
    _HeadNavigationBackButton = [[UIButton alloc]init];
    _HeadNavigationBackButton.frame = CGRectMake(5, LL_StatusBarHeight, 44, 44);
    [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [_HeadNavigationBackButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [headView addSubview:_HeadNavigationBackButton];
    
    UILabel * HeadLab = [[UILabel alloc]init];
    HeadLab.frame = CGRectMake(0, 3+LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, 33);
    HeadLab.textColor = HexStringColor(@"#333333");
    HeadLab.font = BoldFont(24);
    HeadLab.textAlignment = 1;
    [headView addSubview:HeadLab];
    
    UILabel * boHeadLab = [[UILabel alloc]init];
    boHeadLab.frame = CGRectMake(0, 40+LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, 20);
    boHeadLab.textColor = HexStringColor(@"#949494");
    boHeadLab.font = kFont(14);
    boHeadLab.textAlignment = 1;
    [headView addSubview:boHeadLab];
    
    UIView * ZJBGView = [[UIView alloc]init];
    ZJBGView.frame = CGRectMake(18, 87+LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth-36, 67);
    ZJBGView.backgroundColor = HexStringColor(@"#FFFFFF");
    ZJBGView.layer.cornerRadius = 12;
    ZJBGView.layer.masksToBounds = YES;
    [headView addSubview:ZJBGView];
    
    _JoinBookcaseImgView = [[UIImageView alloc]init];
    _JoinBookcaseImgView.frame = CGRectMake(27+LL_ScreenWidth/6.0-15-11, 12, 22, 22);
    _JoinBookcaseImgView.image = [[UIImage imageNamed:@"ReadLastPage_Icon_SJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_JoinBookcaseImgView setTintColor:HexStringColor(@"#333333")];
    [ZJBGView addSubview:_JoinBookcaseImgView];
    
    _QPLImgView = [[UIImageView alloc]init];
    _QPLImgView.frame = CGRectMake(27+LL_ScreenWidth/6.0-15-11+LL_ScreenWidth/3.0-30, 12, 22, 22);
    _QPLImgView.image = [[UIImage imageNamed:@"ReadLastPage_Icon_PL"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_QPLImgView setTintColor:HexStringColor(@"#333333")];
    [ZJBGView addSubview:_QPLImgView];
    
    _SLWImgView = [[UIImageView alloc]init];
    _SLWImgView.frame = CGRectMake(27+LL_ScreenWidth/6.0-15-11+LL_ScreenWidth/3.0-30+LL_ScreenWidth/3.0-30, 12, 22, 22);
    _SLWImgView.image = [[UIImage imageNamed:@"Top_Icon_Gift"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_SLWImgView setTintColor:HexStringColor(@"#333333")];
    [ZJBGView addSubview:_SLWImgView];
    
    _QSJLab = [[UILabel alloc]init];
    _QSJLab.frame = CGRectMake(27, 38, LL_ScreenWidth/3.0-30, 20);
    _QSJLab.textColor = HexStringColor(@"#989898");
    _QSJLab.font = kFont(14);
    _QSJLab.textAlignment = 1;
    _QSJLab.text = Localized(@"加书架", nil);
    [ZJBGView addSubview:_QSJLab];
    
    UILabel * QPLLab = [[UILabel alloc]init];
    QPLLab.frame = CGRectMake(27+LL_ScreenWidth/3.0-30, 38, LL_ScreenWidth/3.0-30, 20);
    QPLLab.textColor = HexStringColor(@"#989898");
    QPLLab.font = kFont(14);
    QPLLab.textAlignment = 1;
    QPLLab.text = Localized(@"去评论", nil);
    [ZJBGView addSubview:QPLLab];
    
    UILabel * SLWLab = [[UILabel alloc]init];
    SLWLab.frame = CGRectMake(27+LL_ScreenWidth/3.0-30+LL_ScreenWidth/3.0-30, 38, LL_ScreenWidth/3.0-30, 20);
    SLWLab.textColor = HexStringColor(@"#989898");
    SLWLab.font = kFont(14);
    SLWLab.textAlignment = 1;
    SLWLab.text = Localized(@"送礼物", nil);
    [ZJBGView addSubview:SLWLab];
    
    UIButton * JoinSJBtn = [[UIButton alloc]init];
    JoinSJBtn.frame = CGRectMake(27, 0, LL_ScreenWidth/3.0-30, 67);
    [JoinSJBtn addTarget:self action:@selector(ClickJoinSJBtn) forControlEvents:UIControlEventTouchUpInside];
    [ZJBGView addSubview:JoinSJBtn];
    
    UIButton * QPLBtn = [[UIButton alloc]init];
    QPLBtn.frame = CGRectMake(27+LL_ScreenWidth/3.0-30, 0, LL_ScreenWidth/3.0-30, 67);
    [QPLBtn addTarget:self action:@selector(ClickQPLBtn) forControlEvents:UIControlEventTouchUpInside];
    [ZJBGView addSubview:QPLBtn];
    
    UIButton * SLWBtn = [[UIButton alloc]init];
    SLWBtn.frame = CGRectMake(27+LL_ScreenWidth/3.0-30+LL_ScreenWidth/3.0-30, 0, LL_ScreenWidth/3.0-30, 67);
    [SLWBtn addTarget:self action:@selector(ClickSLWBtn) forControlEvents:UIControlEventTouchUpInside];
    [ZJBGView addSubview:SLWBtn];
    
    //    _BookcaseBtn = [[UIButton alloc]init];
    //    _BookcaseBtn.frame = CGRectMake(57, 100, LL_ScreenWidth-114, 44);
    //    _BookcaseBtn.titleLabel.font = BoldFont(18);
    //    _BookcaseBtn.layer.cornerRadius = 22;
    //    _BookcaseBtn.layer.masksToBounds = YES;
    //    [_BookcaseBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    //    [_BookcaseBtn addTarget:self action:@selector(ClickSureBtn) forControlEvents:UIControlEventTouchUpInside];
    //    [_BookcaseBtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFF9393),UIColorFromRGB(0xFF5C5C)] gradientType:GradientTypeTopToBottom imgSize:CGSizeMake(screenWidth - 114, 44)] forState:UIControlStateNormal];
    //    [headView addSubview:_BookcaseBtn];
    
    
    
    if ([_BookMessageModel.zt isEqualToString:@"连载中"]||[_BookMessageModel.zt isEqualToString:@"連載中"]) {
        HeadLab.text = Localized(@"ReadLastPageHeadWWDXTitle", nil);
    }else if ([_BookMessageModel.zt isEqualToString:@"已完结"]||[_BookMessageModel.zt isEqualToString:@"已完結"]) {
        HeadLab.text = [NSString stringWithFormat:@"%@", Localized(@"wanJie", nil)];
    }else{
        HeadLab.text = Localized(@"ReadLastPageHeadYWJTitle", nil);
    }
    
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.BookMessageModel._id];
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
            [_BookcaseBtn setTitle:Localized(@"ReadLastPageHeadQSJTitle", nil) forState:UIControlStateNormal];
            boHeadLab.text = Localized(@"ReadLastPageHeadQSJKKTitle", nil);
            _QSJLab.text = Localized(@"已加书架", nil);
            _QSJLab.textColor = HexStringColor(@"#C9C9C9");
            _JoinBookcaseImgView.image = [UIImage imageNamed:@"ReadLastPage_Icon_YJJRSJ"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _QSJLab.textColor = HexStringColor(@"#414141");
                _JoinBookcaseImgView.image = [UIImage imageNamed:@"ReadLastPage_Icon_YJJRSJ_Dark"];
            }
            
        }else{
            [_BookcaseBtn setTitle:Localized(@"bookJoinBookcase", nil) forState:UIControlStateNormal];
            boHeadLab.text = Localized(@"ReadLastPageHeadJRSJTitle", nil);
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _QSJLab.textColor = HexStringColor(@"#888888");
                _JoinBookcaseImgView.image = [[UIImage imageNamed:@"ReadLastPage_Icon_SJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
                [_JoinBookcaseImgView setTintColor:HexStringColor(@"#FFFFFF")];
            }
        }
    }else{
        [_BookcaseBtn setTitle:Localized(@"bookJoinBookcase", nil) forState:UIControlStateNormal];
        boHeadLab.text = Localized(@"ReadLastPageHeadJRSJTitle", nil);
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _QSJLab.textColor = HexStringColor(@"#888888");
            _JoinBookcaseImgView.image = [[UIImage imageNamed:@"ReadLastPage_Icon_SJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [_JoinBookcaseImgView setTintColor:HexStringColor(@"#FFFFFF")];
        }
    }
    
    boHeadLab.userInteractionEnabled = YES;
    UITapGestureRecognizer *Htap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ZKItap)];
    [boHeadLab addGestureRecognizer:Htap];
    
    UIView * CNXHView = [[UIView alloc]init];
    CNXHView.frame = CGRectMake(0, 177+LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, 53);
    CNXHView.backgroundColor = HexStringColor(@"#FFFFFF");
    [CNXHView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:18];
    [headView addSubview:CNXHView];
    
    UILabel * CNXHLab = [[UILabel alloc]init];
    CNXHLab.text = Localized(@"caiNiXiHuan", nil);
    CNXHLab.textColor = HexStringColor(@"#333333");
    CNXHLab.font = BoldFont(20);
    CNXHLab.frame = CGRectMake(18, 177+12+LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, 28);
    [headView addSubview:CNXHLab];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_TabbarSafeBottomMargin-49) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F9F9F9");
    [self.view addSubview:self.MainTableView];
    self.MainTableView.tableHeaderView = headView;
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    [self.MainTableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeBookListTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        headView.backgroundColor = HexStringColor(@"#111111");
        [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        CNXHView.backgroundColor = HexStringColor(@"#1F1F1F");
        HeadLab.textColor = HexStringColor(@"#FFFFFF");
        boHeadLab.textColor = HexStringColor(@"#949494");
        CNXHLab.textColor = HexStringColor(@"#FFFFFF");
        ZJBGView.backgroundColor = HexStringColor(@"#1F1F1F");
        

        _QPLImgView.image = [[UIImage imageNamed:@"ReadLastPage_Icon_PL"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        [_QPLImgView setTintColor:HexStringColor(@"#FFFFFF")];
        _SLWImgView.image = [[UIImage imageNamed:@"Top_Icon_Gift"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        [_SLWImgView setTintColor:HexStringColor(@"#FFFFFF")];
        
        
        QPLLab.textColor = HexStringColor(@"#888888");
        SLWLab.textColor = HexStringColor(@"#888888");
    }
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)ZKItap{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.BookMessageModel._id];
    
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
            TabBarViewController * NewTab = [[TabBarViewController alloc] init];
            NewTab.selectedIndex = 1;
            [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
            [(NavigationViewController *)(self.navigationController) UpdateColor];
        }
    }
}

- (void)ClickJoinSJBtn{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.BookMessageModel._id];
    
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
//            TabBarViewController * NewTab = [[TabBarViewController alloc] init];
//            NewTab.selectedIndex = 1;
//            [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
//            [(NavigationViewController *)(self.navigationController) UpdateColor];
        }else{
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.addTime = [[NSDate date] timeIntervalSince1970];
                bookRLMObj.joinbookcase = YES;
            }];
            _QSJLab.text = Localized(@"已加书架", nil);
            _QSJLab.textColor = HexStringColor(@"#C9C9C9");
            _JoinBookcaseImgView.image = [UIImage imageNamed:@"ReadLastPage_Icon_YJJRSJ"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _QSJLab.textColor = HexStringColor(@"#414141");
                _JoinBookcaseImgView.image = [UIImage imageNamed:@"ReadLastPage_Icon_YJJRSJ_Dark"];
            }
            [_BookcaseBtn setTitle:Localized(@"已加书架", nil) forState:UIControlStateNormal];
            [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.BookMessageModel._id]} Success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    
                }else {
                }
            } failure:^(NSError * _Nonnull error) {
            }];
        }
    }
}

- (void)ClickQPLBtn{
    AllCommentListViewController *listVc = [[AllCommentListViewController alloc] initWithID:[NSString stringWithFormat:@"%@",_BookMessageModel._id]];
    [self.navigationController pushViewController:listVc animated:YES];
}

- (void)ClickSLWBtn{
    @weakify(self);
    NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
    RankView.bookId = [NSString stringWithFormat:@"%@",_BookMessageModel._id];
    RankView.cid = @"";
    RankView.did = @"";
    RankView.OpenHead = @"No";
    [RankView loadFansGiftData];
    RankView.giveSuccessBlock = ^{

        [weak_self maskBtnDidClick];
    };
}

- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.backgroundColor = HexStringColor(@"#212121");
        _maskBtn.alpha = 0.25;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}

- (void)maskBtnDidClick {
    [self.maskBtn removeFromSuperview];
}

- (void)ClickSureBtn{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.BookMessageModel._id];
    
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
            TabBarViewController * NewTab = [[TabBarViewController alloc] init];
            NewTab.selectedIndex = 1;
            [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
            [(NavigationViewController *)(self.navigationController) UpdateColor];
        }else{
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.addTime = [[NSDate date] timeIntervalSince1970];
                bookRLMObj.joinbookcase = YES;
            }];
            [_BookcaseBtn setTitle:Localized(@"已加书架", nil) forState:UIControlStateNormal];
            [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.BookMessageModel._id]} Success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    
                }else {
                }
            } failure:^(NSError * _Nonnull error) {
            }];
        }
    }
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.GuessYouLikeDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    HomeBookListTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    cell.model = self.GuessYouLikeDataArr[indexPath.row];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 117;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
//    HomeSectionHeaderView *sectionHeaderView = [HomeSectionHeaderView loadFromXIB];
//    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 67);
//    sectionHeaderView.titleLabel.text = NSLocalizedStringForKey(@"caiNiXiHuan", nil);
//    sectionHeaderView.RightJTBtn.hidden = YES;
//    sectionHeaderView.clickMoreBlock = ^(NSString * _Nonnull title) {
//
//    };
    UIView * sectionHeaderView = [[UIView alloc]init];
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    BookModel *model = self.GuessYouLikeDataArr[indexPath.row];
    [self goToBookDetailsWithID:model._id WithLastVCName:@"ReadLastPageViewController" WithBookType:model.zt];
}
@end
