//
//  CreateNewSessionViewController.m
//  DLXK
//
//  Created by dlxk on 2022/6/14.
//

#import "CreateNewSessionViewController.h"
#import "CreateNewSessionTableViewCell.h"
#import "UserListModel.h"
#import "NewMessageDetailViewController.h"
@interface CreateNewSessionViewController ()<UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) NSInteger page;
@property (nonatomic, strong) NSMutableArray *dataMArray;

@end

@implementation CreateNewSessionViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];

    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadNewData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = Localized(@"发消息", nil);
    
    [self.view addSubview:self.tableView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
}

- (void)loadNewData {
    _page = 1;
    [HttpTools getFollowListWithParams:@{@"page":@(_page), @"_id":[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].uid]} success:^(id  _Nonnull json) {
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
    [HttpTools getFollowListWithParams:@{@"page":@(_page), @"_id":[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].uid]} success:^(id  _Nonnull json) {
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
    CreateNewSessionTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[CreateNewSessionTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.model = self.dataMArray[indexPath.row];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    OtherUserModel *model = self.dataMArray[indexPath.row];
    NewMessageDetailViewController *centerVc = [[NewMessageDetailViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",model._id];
    centerVc.userName = [NSString stringWithFormat:@"%@",model.nick];
    [self.navigationController pushViewController:centerVc animated:YES];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 6, screenWidth, screenHeight - NavigationHeight - SAFEAREABOTTOMHEIGHT-6) style:UITableViewStylePlain];
        _tableView.showsHorizontalScrollIndicator = NO;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.rowHeight = 66;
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
