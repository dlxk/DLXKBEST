//
//  RedSquareMainViewController.m
//  DLXK
//
//  Created by dlxk on 2022/1/6.
//

#import "RedSquareMainViewController.h"
#import "PlugARedEnvelopeViewController.h"
#import "MyRedPacketsViewController.h"
#import "RedSquareMainTableViewCell.h"
#import "RedEnvelopeDetailViewController.h"
#import "BulkSubscriptionViewController.h"
#import "NewBookGiftView.h"
@interface RedSquareMainViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;

@property (nonatomic,strong) UIView * Nodataview;

@property (nonatomic, strong) UIButton *maskBtn;
@end

@implementation RedSquareMainViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = Localized(@"红包广场", nil);
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(loadData) name:@"PushHBListRefresh" object:nil];
    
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
    UIButton *NARightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [NARightBtn setTitle:Localized(@"我的红包", nil) forState:UIControlStateNormal];
    NARightBtn.titleLabel.font = kFont(16);
    [NARightBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        [NARightBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    }
    CGRect namerect = [Localized(@"我的红包", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
    NARightBtn.frame = CGRectMake(LL_ScreenWidth-namerect.size.width, LL_StatusBarHeight+6, namerect.size.width, 32);
    [NARightBtn addTarget:self action:@selector(PrepaidphonerecordsBtn) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]initWithCustomView:NARightBtn];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 12, LL_ScreenWidth, LL_ScreenHeight-LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight-12-14-45-18) style:UITableViewStylePlain];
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

    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    UIButton * FHBBtn = [[UIButton alloc]initWithFrame:CGRectMake(18, LL_ScreenHeight-LL_TabbarSafeBottomMargin-14-45-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth-36, 45)];
    [FHBBtn setTitle:Localized(@"发红包", nil) forState:UIControlStateNormal];
    [FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    FHBBtn.titleLabel.font = kFont(18);
    FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
    FHBBtn.layer.cornerRadius = 22.5;
    FHBBtn.layer.masksToBounds = YES;
    [FHBBtn addTarget:self action:@selector(ClickFHB) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:FHBBtn];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
}

- (void)ClickFHB{
    PlugARedEnvelopeViewController *VC = [[PlugARedEnvelopeViewController alloc]init];
    VC.BookNameStr = @"空";
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)PrepaidphonerecordsBtn{
    MyRedPacketsViewController *VC = [[MyRedPacketsViewController alloc]init];
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)loadData{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools HongbaoSquareWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [self.MainDataArr removeAllObjects];
            NSArray * dataArr = resDic[@"data"];
            [self.MainDataArr addObjectsFromArray:dataArr];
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
    RedSquareMainTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[RedSquareMainTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary * Dic = self.MainDataArr[indexPath.row];
    cell.CellDic = Dic;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 104;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary * Dic = self.MainDataArr[indexPath.row];
    if ([Dic[@"isdraw"] intValue] == 0) {
        if ([Dic[@"isok"] intValue] == 0) {
            if ([Dic[@"type"] intValue] == 1) {//
                [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":[NSString stringWithFormat:@"%@",Dic[@"binfo"][@"_id"]]} Success:^(id  _Nonnull json) {
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        [self LQHBWith:indexPath.row];
                    }else {
                    }
                } failure:^(NSError * _Nonnull error) {
                }];
            }else if ([Dic[@"type"] intValue] == 2) {//tjp
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
                [HttpTools voteTicketsWithParams:@{@"_id":[NSString stringWithFormat:@"%@",Dic[@"binfo"][@"_id"]], @"num":@"1"} success:^(id  _Nonnull json) {
                    [MBProgressHUD an_hideHudForView:nil];
                    BaseModel *model = json;
                    if (model.success) {
                        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"recommendSuccessTitle", nil) toView:nil];
                        [self LQHBWith:indexPath.row];
                    } else {
                        [MBProgressHUD an_showMessage:model.msg toView:nil];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_hideHudForView:nil];
                }];
            }else if ([Dic[@"type"] intValue] == 3) {
                @weakify(self);
                NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
                RankView.bookId = [NSString stringWithFormat:@"%@",Dic[@"binfo"][@"_id"]];
                RankView.cid = @"";
                RankView.did = @"";
                RankView.OpenHead = @"No";
                [RankView loadFansGiftData];
                RankView.giveSuccessBlock = ^{
                    [weak_self LQHBWith:indexPath.row];
                    [weak_self maskBtnDidClick];
                };
            }else if ([Dic[@"type"] intValue] == 4) {
                BulkSubscriptionViewController *vc = [[BulkSubscriptionViewController alloc] init];
                BookModel *model = [BookModel mj_objectWithKeyValues:Dic[@"binfo"]];
                vc.BookMessageModel = model;
                [self.navigationController pushViewController:vc animated:YES];
            }else if ([Dic[@"type"] intValue] == 5) {
                
            }
        }else{
            [self LQHBWith:indexPath.row];
        }
    }else{
        RedEnvelopeDetailViewController * VC = [[RedEnvelopeDetailViewController alloc]init];
        VC.HIDStr = [NSString stringWithFormat:@"%@",Dic[@"hid"]];
        [self.navigationController pushViewController:VC animated:YES];
    }
}

- (void)LQHBWith:(NSInteger)index{
    NSDictionary * Dic = self.MainDataArr[index];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools HongbaoDrawWithParams:@{@"hid":[NSString stringWithFormat:@"%@",Dic[@"hid"]]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSMutableDictionary * ND = [[NSMutableDictionary alloc]initWithDictionary:Dic];
            [ND setObject:@"1" forKey:@"isdraw"];
            [self.MainDataArr replaceObjectAtIndex:index withObject:ND];
            [self.MainTableView reloadData];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:nil];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
    }];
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
        
        lab.text = Localized(@"暂无红包", nil);
        lab.textColor = HexStringColor(@"#9C9C9C");
        lab.font = kFont(18);
        lab.textAlignment = NSTextAlignmentCenter;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _Nodataview.backgroundColor = [UIColor clearColor];
            nodataimg.image = [UIImage imageNamed:@"NewFocusOn_icon_NoData_Dark"];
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
@end
