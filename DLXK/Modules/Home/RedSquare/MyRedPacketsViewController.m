//
//  MyRedPacketsViewController.m
//  DLXK
//
//  Created by dlxk on 2022/1/6.
//

#import "MyRedPacketsViewController.h"
#import "PlugARedEnvelopeViewController.h"
#import "MessageBGScrollView.h"
#import "BillRecordTableViewCell.h"
#import "MyFCRedPacketsTableViewCell.h"

#import "RedEnvelopeDetailViewController.h"
@interface MyRedPacketsViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) UIButton *HeadNavigationBackButton;

@property (nonatomic, strong) UIButton *NGZBtn;
@property (nonatomic, strong) UIButton *NXXBtn;

@property (nonatomic, strong) MessageBGScrollView *MainScrollView;

@property (nonatomic, strong) UILabel *LQNumLab;
@property (nonatomic, strong) UITableView *DynamicTableView;
@property (nonatomic, strong) NSMutableArray *DynamicDataArr;
@property (nonatomic, assign) NSInteger DynamicTablePage;

@property (nonatomic, strong) UILabel *FCNumLab;
@property (nonatomic, strong) UITableView *MessageTableView;
@property (nonatomic, strong) NSMutableArray *MessageDataArr;
@property (nonatomic, assign) NSInteger MessageTablePage;

@property (nonatomic,strong) UIView * Nodataview;
@property (nonatomic,strong) UIView * NoXXZdataview;
@end

@implementation MyRedPacketsViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    
    if (self.MainScrollView.contentOffset.x == 0) {
        [self loadUserInformationData];
    }else{
        [self loadRecordData];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
//    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    _HeadNavigationBackButton = [[UIButton alloc]init];
    _HeadNavigationBackButton.frame = CGRectMake(9, LL_StatusBarHeight, 44, 44);
    [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [_HeadNavigationBackButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_HeadNavigationBackButton];
    
    self.NGZBtn = [[UIButton alloc]init];
    self.NGZBtn.frame = CGRectMake(LL_ScaleWidth(83), LL_StatusBarHeight, LL_ScaleWidth(124), 44);
    self.NGZBtn.titleLabel.font = BoldFont(18);
    [self.NGZBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
    [self.NGZBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateSelected];
    [self.NGZBtn setTitle:Localized(@"已领取", nil) forState:UIControlStateNormal];
    [self.NGZBtn addTarget:self action:@selector(ClickGZBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NGZBtn];
    self.NGZBtn.selected = YES;
    
    self.NXXBtn = [[UIButton alloc]init];
    self.NXXBtn.frame = CGRectMake(LL_ScaleWidth(207), LL_StatusBarHeight, LL_ScaleWidth(124), 44);
    self.NXXBtn.titleLabel.font = kFont(18);
    [self.NXXBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
    [self.NXXBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateSelected];
    [self.NXXBtn setTitle:Localized(@"已发出", nil) forState:UIControlStateNormal];
    [self.NXXBtn addTarget:self action:@selector(ClickXXBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NXXBtn];
    self.NXXBtn.selected = NO;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#6E6E6E") forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        [self.NXXBtn setTitleColor:HexStringColor(@"#6E6E6E") forState:UIControlStateNormal];
        [self.NXXBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
    }
    [self buildUI];
    // Do any additional setup after loading the view.
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)ClickGZBtn{
    self.NGZBtn.titleLabel.font = BoldFont(18);
    self.NXXBtn.titleLabel.font = kFont(18);
    self.NGZBtn.selected = YES;
    self.NXXBtn.selected = NO;
    [self.MainScrollView setContentOffset:CGPointMake(0, 0) animated:YES];
    [self loadUserInformationData];
}

- (void)ClickXXBtn{
    self.NGZBtn.titleLabel.font = kFont(18);
    self.NXXBtn.titleLabel.font = BoldFont(18);
    self.NGZBtn.selected = NO;
    self.NXXBtn.selected = YES;
    [self.MainScrollView setContentOffset:CGPointMake(LL_ScreenWidth, 0) animated:YES];
    [self loadRecordData];
}

- (void)buildUI{
    self.MainScrollView = [[MessageBGScrollView alloc] initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin-14-50-18)];
    self.MainScrollView.showsHorizontalScrollIndicator = NO;
    self.MainScrollView.bounces = NO;
    self.MainScrollView.pagingEnabled = YES;
    self.MainScrollView.contentSize = CGSizeMake(LL_ScreenWidth * 2, 0);
    self.MainScrollView.delegate = self;
    [self.view addSubview:self.MainScrollView];
    
    UIView *LQHeadView = [[UIView alloc]init];
    LQHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 50);
    LQHeadView.backgroundColor = [UIColor whiteColor];
    
    UIView * LQGView = [[UIView alloc]init];
    LQGView.frame = CGRectMake(18, 49, LL_ScreenWidth-36, 1);
    LQGView.backgroundColor = HexStringColor(@"#F7F7F7");
    [LQHeadView addSubview:LQGView];
    
    _LQNumLab = [[UILabel alloc]init];
    _LQNumLab.frame = CGRectMake(18, 0, LL_ScreenWidth-36, 49);
    _LQNumLab.textColor = HexStringColor(@"#333333");
    _LQNumLab.font = BoldFont(14);
    [LQHeadView addSubview:_LQNumLab];

    self.DynamicTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin-14-50-18) style:UITableViewStylePlain];
    self.DynamicTableView.delegate = self;
    self.DynamicTableView.dataSource = self;
    self.DynamicTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.DynamicTableView.backgroundColor = [UIColor whiteColor];
    if (@available(iOS 15.0, *)) {
        _DynamicTableView.sectionHeaderTopPadding = 0;
    }
    [self.MainScrollView addSubview:self.DynamicTableView];
    self.DynamicTableView.tableHeaderView = LQHeadView;
    self.DynamicTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.DynamicTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.DynamicTableView.mj_footer resetNoMoreData];
        }
        [self loadUserInformationData];
    }];
    self.DynamicTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [self loadMoreUserInformationData];
    }];

    if (@available(iOS 11.0, *)) {
        self.DynamicTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }

    // 1.调整(iOS7以上)表格分隔线边距
    if ([self.DynamicTableView respondsToSelector:@selector(setSeparatorInset:)]) {
        self.DynamicTableView.separatorInset = UIEdgeInsetsZero;
    }
    // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
    if ([self.DynamicTableView respondsToSelector:@selector(setLayoutMargins:)]) {
        self.DynamicTableView.layoutMargins = UIEdgeInsetsZero;
    }
    
    UIView *MessageTableHeadView = [[UIView alloc]init];
    MessageTableHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 50);
    MessageTableHeadView.backgroundColor = [UIColor whiteColor];
    
    UIView * GrayView = [[UIView alloc]init];
    GrayView.frame = CGRectMake(18, 49, LL_ScreenWidth-36, 1);
    GrayView.backgroundColor = HexStringColor(@"#F7F7F7");
    [MessageTableHeadView addSubview:GrayView];
    
    _FCNumLab = [[UILabel alloc]init];
    _FCNumLab.frame = CGRectMake(18, 0, LL_ScreenWidth-36, 49);
    _FCNumLab.textColor = HexStringColor(@"#333333");
    _FCNumLab.font = BoldFont(14);
    [MessageTableHeadView addSubview:_FCNumLab];
    
    self.MessageTableView = [[UITableView alloc]initWithFrame:CGRectMake(LL_ScreenWidth, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin-14-50-18) style:UITableViewStylePlain];
    self.MessageTableView.delegate = self;
    self.MessageTableView.dataSource = self;
    self.MessageTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MessageTableView.backgroundColor = [UIColor whiteColor];
    [self.MainScrollView addSubview:self.MessageTableView];
    if (@available(iOS 15.0, *)) {
        _MessageTableView.sectionHeaderTopPadding = 0;
    }
    self.MessageTableView.rowHeight = 70;
//    [self.MessageTableView setEditing:YES animated:YES];
    if (@available(iOS 11.0, *)) {
        self.MessageTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    self.MessageTableView.tableHeaderView = MessageTableHeadView;
    self.MessageTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MessageTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MessageTableView.mj_footer resetNoMoreData];
        }
        [self loadRecordData];
    }];
    self.MessageTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [self loadMoreRecordData];
    }];
    
    UIButton * FHBBtn = [[UIButton alloc]initWithFrame:CGRectMake(16, LL_ScreenHeight-LL_TabbarSafeBottomMargin-14-50, LL_ScreenWidth-32, 50)];
    [FHBBtn setTitle:Localized(@"发红包", nil) forState:UIControlStateNormal];
    [FHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    FHBBtn.titleLabel.font = kFont(18);
    FHBBtn.backgroundColor = HexStringColor(@"#FF544C");
    FHBBtn.layer.cornerRadius = 25;
    FHBBtn.layer.masksToBounds = YES;
    [FHBBtn addTarget:self action:@selector(ClickFHB) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:FHBBtn];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.MainScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
        LQHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
        LQGView.backgroundColor = HexStringColor(@"#313131");
        _LQNumLab.textColor = HexStringColor(@"#FFFFFF");
        self.DynamicTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        
        MessageTableHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
        GrayView.backgroundColor = HexStringColor(@"#313131");
        _FCNumLab.textColor = HexStringColor(@"#FFFFFF");
        self.MessageTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
}

- (void)ClickFHB{
    PlugARedEnvelopeViewController *VC = [[PlugARedEnvelopeViewController alloc]init];
    VC.BookNameStr = @"空";
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView == self.MainScrollView) {
        CGFloat offSetW = scrollView.contentOffset.x;
        if (offSetW == 0) {
            self.NGZBtn.titleLabel.font = BoldFont(18);
            self.NXXBtn.titleLabel.font = kFont(18);
            self.NGZBtn.selected = YES;
            self.NXXBtn.selected = NO;
            [self loadUserInformationData];
        }else{
            self.NGZBtn.titleLabel.font = kFont(18);
            self.NXXBtn.titleLabel.font = BoldFont(18);
            self.NGZBtn.selected = NO;
            self.NXXBtn.selected = YES;
            [self loadRecordData];
        }
    }
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([cell respondsToSelector:@selector(setLayoutMargins:)]) {
        [cell setLayoutMargins:UIEdgeInsetsZero];
    }
}

- (void)loadUserInformationData{
    _DynamicTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools HongbaoMineWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_DynamicTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.DynamicTableView.mj_header isRefreshing]) {
            [self.DynamicTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        NSLog(@"%@",resDic);
        if ([resDic[@"st"] intValue]==200) {
            self.LQNumLab.text = [NSString stringWithFormat:@"领取了%@个红包，共%@星空币",resDic[@"count"],resDic[@"sum"]];
            NSArray * DataArr = resDic[@"data"];
            self.DynamicDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
            [self.DynamicTableView reloadData];
            
            if (DataArr.count == 0) {
                [self showNoDataView];
                self.Nodataview.hidden = NO;
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                [self.Nodataview removeFromSuperview];
                self.Nodataview = nil;
                self.DynamicTablePage += 1;
                [self.DynamicTableView.mj_footer resetNoMoreData];
                if (!self.Nodataview.hidden) {
                    self.Nodataview.hidden = YES;
                }
            }
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.DynamicTableView.mj_header isRefreshing]) {
            [self.DynamicTableView.mj_header endRefreshing];
        }
    }];
}

- (void)loadMoreUserInformationData {
    [HttpTools HongbaoMineWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_DynamicTablePage]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"data"];
            [self.DynamicDataArr addObjectsFromArray:DataArr];
            [self.DynamicTableView reloadData];
            
            if (DataArr.count == 0) {
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.DynamicTablePage += 1;
                !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
            }
        } else {
            !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
    }];
}

- (void)loadRecordData{
    _MessageTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools HongbaoSendoutWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        NSLog(@"%@",resDic);
        if ([resDic[@"st"] intValue]==200) {
            self.FCNumLab.text = [NSString stringWithFormat:@"发出了%@个红包，共%@星空币",resDic[@"count"],resDic[@"sum"]];
            NSArray * DataArr = resDic[@"data"];
            self.MessageDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
            [self.MessageTableView reloadData];
            if (self.MessageDataArr.count == 0) {
                [self showXZZNoDataView];
                self.NoXXZdataview.hidden = NO;
                [self.MessageTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                [self.NoXXZdataview removeFromSuperview];
                self.NoXXZdataview = nil;
                self.MessageTablePage += 1;
                [self.MessageTableView.mj_footer resetNoMoreData];
                if (!self.NoXXZdataview.hidden) {
                    self.NoXXZdataview.hidden = YES;
                }
            }
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
    }];
}

- (void)loadMoreRecordData {
    [HttpTools HongbaoSendoutWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"data"];
            [self.MessageDataArr addObjectsFromArray:DataArr];
            [self.MessageTableView reloadData];
            
            if (DataArr.count == 0) {
                [self.MessageTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.MessageTablePage += 1;
                !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
            }
        } else {
            !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.DynamicTableView) {
        return self.DynamicDataArr.count;
    }else{
        return self.MessageDataArr.count;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.DynamicTableView) {
        BillRecordTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"YXZ"];
        if (cell==nil) {
            cell=[[BillRecordTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"YXZ"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        NSDictionary *Dic = self.DynamicDataArr[indexPath.row];
        cell.CellDic = Dic;

        return cell;
    }else{
        MyFCRedPacketsTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[MyFCRedPacketsTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        NSDictionary *Dic = self.MessageDataArr[indexPath.row];
        cell.CellDic = Dic;
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.DynamicTableView) {
        return 69;
    }else{
        return 108;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.DynamicTableView) {
        NSDictionary *dic = self.DynamicDataArr[indexPath.row];
        RedEnvelopeDetailViewController * VC = [[RedEnvelopeDetailViewController alloc]init];
        VC.HIDStr = [NSString stringWithFormat:@"%@",dic[@"hid"]];
        [self.navigationController pushViewController:VC animated:YES];
    }else{
        NSDictionary *Dic = self.MessageDataArr[indexPath.row];
        RedEnvelopeDetailViewController * VC = [[RedEnvelopeDetailViewController alloc]init];
        VC.HIDStr = [NSString stringWithFormat:@"%@",Dic[@"hid"]];
        [self.navigationController pushViewController:VC animated:YES];
    }
}

- (void)tableView:(UITableView *)tableView willBeginEditingRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.MessageTableView) {
        self.MainScrollView.scrollEnabled = NO;
    }
}

- (void)tableView:(UITableView *)tableView didEndEditingRowAtIndexPath:(nullable NSIndexPath *)indexPath {
    if (tableView == self.MessageTableView) {
        self.MainScrollView.scrollEnabled = YES;
    }
}

- (NSMutableArray *)MessageDataArr {
    if (!_MessageDataArr) {
        _MessageDataArr = [NSMutableArray array];
    }
    return _MessageDataArr;
}

- (NSMutableArray *)DynamicDataArr {
    if (!_DynamicDataArr) {
        _DynamicDataArr = [NSMutableArray array];
    }
    return _DynamicDataArr;
}

// 显示无数据提示
- (void)showNoDataView
{
    if (!_Nodataview) {
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight+165, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor clearColor];
        [self.DynamicTableView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"ListenTable_icon_ND"];
        [self.Nodataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.Nodataview addSubview:lab];
        
        lab.text = Localized(@"暂无内容", nil);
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

// 显示无数据提示
- (void)showXZZNoDataView
{
    if (!_NoXXZdataview) {
        _NoXXZdataview = [[UIView alloc]initWithFrame:CGRectMake(0, 165, LL_ScreenWidth, 250)];
        _NoXXZdataview.backgroundColor = [UIColor clearColor];
        [self.MessageTableView addSubview:_NoXXZdataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"ListenTable_icon_ND"];
        [self.NoXXZdataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.NoXXZdataview addSubview:lab];
        
        lab.text = Localized(@"暂无内容", nil);
        lab.textColor = HexStringColor(@"#9C9C9C");
        lab.font = kFont(18);
        lab.textAlignment = NSTextAlignmentCenter;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _Nodataview.backgroundColor = [UIColor clearColor];
            lab.textColor = HexStringColor(@"#626262");
        }
        
        [nodataimg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.NoXXZdataview);
            make.top.equalTo(self.NoXXZdataview).offset(40);
            make.width.equalTo(290);
            make.height.equalTo(160);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.NoXXZdataview);
            make.top.equalTo(nodataimg.bottom).offset(16);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(45);
        }];
    }
}


@end
