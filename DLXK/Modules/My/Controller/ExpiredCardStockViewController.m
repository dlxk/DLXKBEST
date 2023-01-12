//
//  ExpiredCardStockViewController.m
//  DLXK
//
//  Created by dlxk on 2021/10/14.
//

#import "ExpiredCardStockViewController.h"
#import "MyCardStockTableViewCell.h"
@interface ExpiredCardStockViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;

@property (nonatomic, strong) NSMutableArray *RechargeArr;
@end

@implementation ExpiredCardStockViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.navigationItem.title = Localized(@"使用/过期", nil);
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

- (void)buildUI{
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 6, LL_ScreenWidth, LL_ScreenHeight-LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight-6) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.MainTableView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.MainTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MainTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MainTableView.mj_footer resetNoMoreData];
        }
        [self loadData];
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
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
}

- (void)PrepaidphonerecordsBtn{
    ExpiredCardStockViewController *VC = [[ExpiredCardStockViewController alloc]init];
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)loadData{
    _mainTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools POSTCouponInvalidWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [self.MainDataArr removeAllObjects];
            NSArray * dataArr = resDic[@"data"];
            for (int i = 0; i<dataArr.count; i++) {
                NSDictionary * typeDic = dataArr[i];
                NSString *typeStr = [NSString stringWithFormat:@"%@",typeDic[@"type"]];
                if ([typeStr isEqualToString:@"subscribe"]||[typeStr isEqualToString:@"recharge"]) {
                    [self.MainDataArr addObject:typeDic];
                }
            }
            [self.MainTableView reloadData];
            
            if (self.MainDataArr.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.mainTablePage += 1;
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

- (void)loadMoreData {

    [HttpTools POSTCouponInvalidWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * dataArr = resDic[@"data"];
            if (dataArr.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            }else{
                for (int i = 0; i<dataArr.count; i++) {
                    NSDictionary * typeDic = dataArr[i];
                    NSString *typeStr = [NSString stringWithFormat:@"%@",typeDic[@"type"]];
                    if ([typeStr isEqualToString:@"subscribe"]||[typeStr isEqualToString:@"recharge"]) {
                        [self.MainDataArr addObject:typeDic];
                    }
                }
                [self.MainTableView reloadData];
                if (dataArr.count == 0) {
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                } else {
                    self.mainTablePage += 1;
                    !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
                }
            }
        } else {
            !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
    }];
}


- (void)ClickGM{
    
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MainDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MyCardStockTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[MyCardStockTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary * Dic = self.MainDataArr[indexPath.row];
    cell.CellType = @"GQ";
    cell.CellDic = Dic;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 110;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
}


@end
