//
//  MyCardStockViewController.m
//  DLXK
//
//  Created by dlxk on 2021/10/11.
//

#import "MyCardStockViewController.h"
#import "MyCardStockTableViewCell.h"
#import "ExpiredCardStockViewController.h"
@interface MyCardStockViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;

@property (nonatomic, strong) NSMutableArray *RechargeArr;

@property (nonatomic,strong) UIView * Nodataview;
@end

@implementation MyCardStockViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.navigationItem.title = Localized(@"我的卡券", nil);
    self.MainDataArr = [[NSMutableArray alloc]init];
    self.RechargeArr = [[NSMutableArray alloc]init];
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
    UIButton *NARightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [NARightBtn setTitle:Localized(@"使用/过期", nil) forState:UIControlStateNormal];
    NARightBtn.titleLabel.font = kFont(16);
    [NARightBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        [NARightBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    }
    
    CGRect namerect = [Localized(@"使用/过期", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
    NARightBtn.frame = CGRectMake(LL_ScreenWidth-namerect.size.width-15-21, LL_StatusBarHeight+6, namerect.size.width+21, 32);
    
    [NARightBtn addTarget:self action:@selector(PrepaidphonerecordsBtn) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]initWithCustomView:NARightBtn];
    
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
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools POSTCouponAllWithParams:@{} success:^(id  _Nonnull json) {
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
    cell.CellType = @"WSY";
    NSDictionary * Dic = self.MainDataArr[indexPath.row];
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

// 显示无数据提示
- (void)showNoDataView
{
    if (!_Nodataview) {
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, 150, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor whiteColor];
        [self.MainTableView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"YHJView_icon_NoData"];
        [self.Nodataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.Nodataview addSubview:lab];
        
        lab.text = Localized(@"暂无储值加送", nil);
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
            make.height.equalTo(158);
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
