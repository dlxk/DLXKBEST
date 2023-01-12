//
//  MyAutomaticPurchaseViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/26.
//

#import "MyAutomaticPurchaseViewController.h"
#import "MyAutomaticPurchaseTableViewCell.h"
@interface MyAutomaticPurchaseViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;
@property (nonatomic,strong) UIView * Nodataview;
@end

@implementation MyAutomaticPurchaseViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    [self loadRecordData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
    self.navigationItem.title = Localized(@"自动购买", nil);
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    [self BuildUI];
    
    // Do any additional setup after loading the view.
}

- (void)BuildUI{
    UIView *headView = [[UIView alloc]init];
    headView.frame = CGRectMake(0, 0, LL_ScreenWidth, 30);
    headView.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:headView];
    
    UILabel * TipsLab = [[UILabel alloc]initWithFrame:CGRectMake(16, 0, LL_ScreenWidth-32, 30)];
    TipsLab.text = Localized(@"阅读时遇到VIP章节不再提示，自动为您订阅。点击按钮可取消", nil);
    TipsLab.textColor = HexStringColor(@"#9C9C9C");
    TipsLab.font = kFont(10);
    [self.view addSubview:TipsLab];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        headView.backgroundColor = HexStringColor(@"#F7F7F7");
        TipsLab.textColor = HexStringColor(@"#9C9C9C");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    [self.view addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    _MainTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MainTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MainTableView.mj_footer resetNoMoreData];
        }
        [self loadRecordData];
    }];
    _MainTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [self loadMoreData];
    }];
//    MJRefreshAutoNormalFooter *Mainfooter = [[MJRefreshAutoNormalFooter alloc] init];
//    Mainfooter.triggerAutomaticallyRefreshPercent = -20;
//    [Mainfooter setRefreshingBlock:^{
//        [self loadMoreData];
//    }];
//    _MainTableView.mj_footer = Mainfooter;
    self.MainTableView.rowHeight = 90;
    
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
}

- (void)loadRecordData{
    _mainTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools MeAutosubWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        BookListModel *model = json;
        if (model.success) {
            [self.MainDataArr removeAllObjects];
            [self.MainDataArr addObjectsFromArray:model.books];
            [self.MainTableView reloadData];
            
            if (model.books.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.mainTablePage += 1;
                [self.MainTableView.mj_footer resetNoMoreData];
            }
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
        if (self.MainDataArr.count == 0) {
            [self showNoDataView];
            self.Nodataview.hidden = NO;
            [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
        } else {
            [self.Nodataview removeFromSuperview];
            self.Nodataview = nil;
            if (!self.Nodataview.hidden) {
                self.Nodataview.hidden = YES;
            }
            [self.MainTableView.mj_footer resetNoMoreData];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
    }];
}

- (void)loadMoreData {

    [HttpTools MeAutosubWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
        BookListModel *model = json;
        if (model.success) {
            [self.MainDataArr addObjectsFromArray:model.books];
            [self.MainTableView reloadData];
            
            if (model.books.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.mainTablePage += 1;
                !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
            }
        } else {
            !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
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
    
    MyAutomaticPurchaseTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[MyAutomaticPurchaseTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    BookModel *model = self.MainDataArr[indexPath.row];
    cell.model = model;
    
    return cell;
}

//- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
//    return 134;
//}

//- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
//    return 0;
//}
//
//- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
//    UIView *sectionHeaderView = [[UIView alloc]init];
//    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
//    return sectionHeaderView;
//}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    BookModel *model = self.MainDataArr[indexPath.row];
    [self goToBookDetailsWithID:model._id WithLastVCName:@"MyAutomaticPurchaseViewController" WithBookType:model.zt];
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [NSMutableArray array];
    }
    return _MainDataArr;
}

// 显示无数据提示
- (void)showNoDataView
{
    if (!_Nodataview) {
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, 162, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor whiteColor];
        [self.MainTableView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"ListenTable_icon_ND"];
        [self.Nodataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.Nodataview addSubview:lab];
        
        lab.text = Localized(@"暂无数据", nil);
        lab.textColor = HexStringColor(@"#9C9C9C");
        lab.font = kFont(18);
        lab.textAlignment = NSTextAlignmentCenter;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _Nodataview.backgroundColor = [UIColor clearColor];
            lab.textColor = HexStringColor(@"#626262");
        }
        
        [nodataimg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(self.Nodataview).offset(0);
            make.width.equalTo(281);
            make.height.equalTo(181);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(nodataimg.bottom).offset(16);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(45);
        }];
    }
}
@end
