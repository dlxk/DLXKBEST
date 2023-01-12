//
//  DynamicChooseTopicViewController.m
//  DLXK
//
//  Created by dlxk on 2022/6/23.
//

#import "DynamicChooseTopicViewController.h"
#import "DynamicChooseTopicTableViewCell.h"
@interface DynamicChooseTopicViewController ()<UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) NSInteger page;
@property (nonatomic, strong) NSMutableArray *dataMArray;

@end

@implementation DynamicChooseTopicViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];

    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadNewData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = Localized(@"话题", nil);

    [self.view addSubview:self.tableView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
}

- (void)loadNewData {
    [HttpTools DynamicFlowTopicWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [self.dataMArray removeAllObjects];
            NSArray * tArr = resDic[@"data"];
            [self.dataMArray addObjectsFromArray:tArr];
            [self.tableView reloadData];
        } else {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"获取话题列表失败", nil) toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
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

    DynamicChooseTopicTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[DynamicChooseTopicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary *dic = self.dataMArray[indexPath.row];
    cell.CellDic = dic;
    
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *MsgDic = self.dataMArray[indexPath.row];
    if (self.clickSelectTopicBlock)
    {
        self.clickSelectTopicBlock(MsgDic);
    }
    
    [self.navigationController popViewControllerAnimated:YES];
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 8, screenWidth, screenHeight - NavigationHeight - SAFEAREABOTTOMHEIGHT-8) style:UITableViewStylePlain];
        _tableView.showsHorizontalScrollIndicator = NO;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.rowHeight = 65;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        if (@available(iOS 15.0, *)) {
            _tableView.sectionHeaderTopPadding = 0;
        }
        _tableView.mj_header = [RefreshHeader headerWithRefreshingTarget:self refreshingAction:@selector(loadNewData)];
        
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
