//
//  DynamicChooseFriendViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/16.
//

#import "DynamicChooseFriendViewController.h"
#import "MyAttentionTableViewCell.h"
#import "UserListModel.h"
@interface DynamicChooseFriendViewController ()<UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) NSInteger page;
@property (nonatomic, strong) NSMutableArray *dataMArray;



@end

@implementation DynamicChooseFriendViewController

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
    self.navigationItem.title = Localized(@"@好友", nil);
    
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
    MyAttentionTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([MyAttentionTableViewCell class])];
//    cell.TitleType = _TitleType;
    cell.model = self.dataMArray[indexPath.row];
//    @weakify(self);
//    cell.updateListBlock = ^{
//        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
//        [weak_self loadNewData];
//    };
    cell.CellLineView.hidden = YES;
    cell.relationButton.hidden = YES;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    OtherUserModel *model = self.dataMArray[indexPath.row];
    NSDictionary * MsgDic = @{@"Uid":model._id,
                              @"UserName":model.nick
    };
    if (self.selectBlock)
    {
        self.selectBlock(MsgDic);
    }
    
    [self.navigationController popViewControllerAnimated:YES];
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
        [_tableView registerNib:[UINib nibWithNibName:NSStringFromClass([MyAttentionTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([MyAttentionTableViewCell class])];
        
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
