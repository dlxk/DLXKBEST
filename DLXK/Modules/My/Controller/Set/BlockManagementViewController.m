//
//  BlockManagementViewController.m
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import "BlockManagementViewController.h"
#import "BlockManagementTableViewCell.h"
#import "UserListModel.h"
#import "UserInformationViewController.h"
@interface BlockManagementViewController ()<UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) NSInteger page;
@property (nonatomic, strong) NSMutableArray *dataMArray;
@end

@implementation BlockManagementViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
    self.navigationItem.title = Localized(@"屏蔽管理", nil);
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadNewData];
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    [self.view addSubview:self.tableView];
}

- (void)loadNewData {
    _page = 1;
    [HttpTools DynamicFlowBlacklistWithParams:@{@"page":@(_page)} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        UserListModel *model = json;
        if (model.success) {
            [self.dataMArray removeAllObjects];
            [self.dataMArray addObjectsFromArray:model.data];
            [self.tableView reloadData];
            
            if (model.data.count > 0) {
                [self.tableView.mj_footer resetNoMoreData];
            } else {
                [self.tableView.mj_footer endRefreshingWithNoMoreData];
            }
        } else {
            !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)loadMoreData {
    _page ++;
    [HttpTools DynamicFlowBlacklistWithParams:@{@"page":@(_page)} success:^(id  _Nonnull json) {
        UserListModel *model = json;
        if (model.success) {
            [self.dataMArray addObjectsFromArray:model.data];
            [self.tableView reloadData];
            
            if (model.data.count > 0) {
                !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
            } else {
                [self.tableView.mj_footer endRefreshingWithNoMoreData];
            }
        } else {
            !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataMArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    BlockManagementTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[BlockManagementTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.model = self.dataMArray[indexPath.row];
    @weakify(self);
    cell.updateListBlock = ^{
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [weak_self loadNewData];
    };
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    OtherUserModel *model = self.dataMArray[indexPath.row];
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = model._id;
    [self.navigationController pushViewController:centerVc animated:YES];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, screenHeight - NavigationHeight - SAFEAREABOTTOMHEIGHT) style:UITableViewStylePlain];
        _tableView.showsHorizontalScrollIndicator = NO;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.rowHeight = 81;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.layer.masksToBounds = YES;
        _tableView.layer.cornerRadius = 12.f;
        if (@available(iOS 15.0, *)) {
            _tableView.sectionHeaderTopPadding = 0;
        }
        _tableView.mj_header = [RefreshHeader headerWithRefreshingTarget:self refreshingAction:@selector(loadNewData)];
        _tableView.mj_footer = [RefreshFooter footerWithRefreshingTarget:self refreshingAction:@selector(loadMoreData)];
        
        _tableView.dataSource = self;
        _tableView.delegate = self;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _tableView.backgroundColor = HexStringColor(@"#1F1F1F");
        }
    }
    return _tableView;
}

- (NSMutableArray *)dataMArray {
    if (!_dataMArray) {
        _dataMArray = [NSMutableArray array];
    }
    return _dataMArray;
}

@end
