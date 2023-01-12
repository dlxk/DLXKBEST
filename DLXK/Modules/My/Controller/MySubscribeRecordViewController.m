//
//  MySubscribeRecordViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/26.
//

#import "MySubscribeRecordViewController.h"
#import "MySubscribeRecordTableViewCell.h"
@interface MySubscribeRecordViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;
@property (nonatomic,strong) UIView * Nodataview;
@end

@implementation MySubscribeRecordViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    [self loadRecordData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
    self.navigationItem.title = Localized(@"订阅记录", nil);
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    [self BuildUI];
    
    // Do any additional setup after loading the view.
}

- (void)BuildUI{
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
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
    self.MainTableView.rowHeight = 120;
    
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
}

- (void)loadRecordData{
    _mainTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools MeSubscribeWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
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

    [HttpTools MeSubscribeWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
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
    
    MySubscribeRecordTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[MySubscribeRecordTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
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
    [self goToBookDetailsWithID:model._id WithLastVCName:@"MySubscribeRecordViewController" WithBookType:model.zt];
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
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor whiteColor];
        [self.MainTableView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"ZDGMView_icon_NoData"];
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
            make.top.equalTo(self.Nodataview).offset(40);
            make.width.equalTo(290);
            make.height.equalTo(160);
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
