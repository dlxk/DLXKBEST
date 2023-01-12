//
//  NewFocusOnViewController.m
//  DLXK
//
//  Created by dlxk on 2021/11/1.
//

#import "NewFocusOnViewController.h"
#import "NewFocusOnBoTableViewCell.h"
#import "NewFocusOnTopTableViewCell.h"
#import "UserListModel.h"
#import "MessageBGScrollView.h"
@interface NewFocusOnViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UIButton *HeadNavigationBackButton;

@property (nonatomic, strong) UIButton *NGZBtn;
@property (nonatomic, strong) UIButton *NXXBtn;
@property (nonatomic, strong) UIView *HeadLineView;

@property (nonatomic, strong) MessageBGScrollView *MainScrollView;

@property (nonatomic, strong) UITableView *DynamicTableView;
@property (nonatomic, strong) NSMutableArray *InteractDataArr;
@property (nonatomic, assign) NSInteger DynamicTablePage;


@property (nonatomic, strong) UITableView *MessageTableView;
@property (nonatomic, strong) NSMutableArray *ReadDataArr;
@property (nonatomic, assign) NSInteger MessageTablePage;

@property (nonatomic,strong) UIView * Nodataview;
@property (nonatomic,strong) UIView * NoXXZdataview;

@property (nonatomic, copy) NSString * YGDSJStr;
@end

@implementation NewFocusOnViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
//    [self.navigationController setNavigationBarHidden:YES animated:animated];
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
    self.NGZBtn.frame = CGRectMake(LL_ScreenWidth/2.0-LL_ScaleWidth(96), LL_StatusBarHeight, LL_ScaleWidth(96), 44);
    self.NGZBtn.titleLabel.font = BoldFont(18);
    [self.NGZBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
    [self.NGZBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateSelected];
    [self.NGZBtn setTitle:Localized(@"新增关注", nil) forState:UIControlStateNormal];
    [self.NGZBtn addTarget:self action:@selector(ClickGZBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NGZBtn];
    self.NGZBtn.selected = YES;
    
    self.NXXBtn = [[UIButton alloc]init];
    self.NXXBtn.frame = CGRectMake(LL_ScreenWidth/2.0, LL_StatusBarHeight, LL_ScaleWidth(96), 44);
    self.NXXBtn.titleLabel.font = kFont(18);
    [self.NXXBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
    [self.NXXBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateSelected];
    [self.NXXBtn setTitle:Localized(@"推荐关注", nil) forState:UIControlStateNormal];
    [self.NXXBtn addTarget:self action:@selector(ClickXXBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NXXBtn];
    self.NXXBtn.selected = NO;
    
    self.HeadLineView = [[UIView alloc]init];
    self.HeadLineView.backgroundColor = HexStringColor(@"#FF544C");
    self.HeadLineView.layer.cornerRadius = 2;
    self.HeadLineView.layer.masksToBounds = YES;
    [self.view addSubview:self.HeadLineView];
    [self.HeadLineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.NGZBtn);
        make.centerX.equalTo(self.NGZBtn);
        make.width.equalTo(22);
        make.height.equalTo(4);
    }];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#6E6E6E") forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        [self.NXXBtn setTitleColor:HexStringColor(@"#6E6E6E") forState:UIControlStateNormal];
        [self.NXXBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
    }

    self.InteractDataArr = [[NSMutableArray alloc]init];
    self.ReadDataArr = [[NSMutableArray alloc]init];
    self.YGDSJStr = @"Yes";
    [self BuildUI];
    
    [self loadUserInformationData:@"Yes"];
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
    [self loadUserInformationData:@"No"];
    [self.HeadLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.NGZBtn);
        make.centerX.equalTo(self.NGZBtn);
        make.width.equalTo(22);
        make.height.equalTo(4);
    }];
}

- (void)ClickXXBtn{
    self.NGZBtn.titleLabel.font = kFont(18);
    self.NXXBtn.titleLabel.font = BoldFont(18);
    self.NGZBtn.selected = NO;
    self.NXXBtn.selected = YES;
    [self.MainScrollView setContentOffset:CGPointMake(LL_ScreenWidth, 0) animated:YES];
    [self loadRecordData];
    [self.HeadLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.NXXBtn);
        make.centerX.equalTo(self.NXXBtn);
        make.width.equalTo(22);
        make.height.equalTo(4);
    }];
}

- (void)BuildUI{
    self.MainScrollView = [[MessageBGScrollView alloc] initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin)];
    self.MainScrollView.showsHorizontalScrollIndicator = NO;
    self.MainScrollView.bounces = NO;
    self.MainScrollView.pagingEnabled = YES;
    self.MainScrollView.contentSize = CGSizeMake(LL_ScreenWidth * 2, 0);
    self.MainScrollView.delegate = self;
    [self.view addSubview:self.MainScrollView];
    
    self.DynamicTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 17, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin-17) style:UITableViewStylePlain];
    self.DynamicTableView.delegate = self;
    self.DynamicTableView.dataSource = self;
    self.DynamicTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.DynamicTableView.backgroundColor = [UIColor whiteColor];
    if (@available(iOS 15.0, *)) {
        _DynamicTableView.sectionHeaderTopPadding = 0;
    }
    [self.MainScrollView addSubview:self.DynamicTableView];
    self.DynamicTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.DynamicTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.DynamicTableView.mj_footer resetNoMoreData];
        }
        [self loadUserInformationData:@"No"];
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
    
    self.MessageTableView = [[UITableView alloc]initWithFrame:CGRectMake(LL_ScreenWidth, 17, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin-17) style:UITableViewStylePlain];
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
    self.MessageTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MessageTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MessageTableView.mj_footer resetNoMoreData];
        }
        [self loadRecordData];
    }];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.MainScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.DynamicTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MessageTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView == self.MainScrollView) {
        CGFloat offSetW = scrollView.contentOffset.x;
        if (offSetW == 0) {
            self.NGZBtn.titleLabel.font = BoldFont(18);
            self.NXXBtn.titleLabel.font = kFont(18);
            self.NGZBtn.selected = YES;
            self.NXXBtn.selected = NO;
            [self loadUserInformationData:@"No"];
            [self.HeadLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.NGZBtn);
                make.centerX.equalTo(self.NGZBtn);
                make.width.equalTo(22);
                make.height.equalTo(4);
            }];
        }else{
            self.NGZBtn.titleLabel.font = kFont(18);
            self.NXXBtn.titleLabel.font = BoldFont(18);
            self.NGZBtn.selected = NO;
            self.NXXBtn.selected = YES;
            [self loadRecordData];
            [self.HeadLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.NXXBtn);
                make.centerX.equalTo(self.NXXBtn);
                make.width.equalTo(22);
                make.height.equalTo(4);
            }];
        }
    }
}

- (void)loadUserInformationData:(NSString *)SFZDT{
    _DynamicTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getFansListWithParams:@{@"page":@(_DynamicTablePage), @"_id":[NSString stringWithFormat:@"%@", [UserModel sharedUserModel].uid]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.DynamicTableView.mj_header.isRefreshing?:[self.DynamicTableView.mj_header endRefreshing];
        UserListModel *model = json;
        if (model.success) {
            self.InteractDataArr = [[NSMutableArray alloc]init];
            [self.InteractDataArr removeAllObjects];
            [self.InteractDataArr addObjectsFromArray:model.data];
            [self.DynamicTableView reloadData];
            
            if (model.data.count > 0) {
                self.DynamicTablePage += 1;
                [self.DynamicTableView.mj_footer resetNoMoreData];
            } else {
                self.YGDSJStr = @"no";
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            }
            if (model.data.count == 0) {
                if ([SFZDT isEqualToString:@"Yes"]) {
                    [self ClickXXBtn];
                }
                
                [self showNoDataView];
                self.Nodataview.hidden = NO;
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                [self.Nodataview removeFromSuperview];
                self.Nodataview = nil;
                if (!self.Nodataview.hidden) {
                    self.Nodataview.hidden = YES;
                }
                [self.DynamicTableView.mj_footer resetNoMoreData];
            }
        } else {
            !self.DynamicTableView.mj_header.isRefreshing?:[self.DynamicTableView.mj_header endRefreshing];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.DynamicTableView.mj_header.isRefreshing?:[self.DynamicTableView.mj_header endRefreshing];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
    
    
}

- (void)loadMoreUserInformationData {
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getFansListWithParams:@{@"page":@(_DynamicTablePage), @"_id":[NSString stringWithFormat:@"%@", [UserModel sharedUserModel].uid]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.DynamicTableView.mj_header.isRefreshing?:[self.DynamicTableView.mj_header endRefreshing];
        UserListModel *model = json;
        if (model.success) {
            if (model.data.count > 0) {
                [self.InteractDataArr addObjectsFromArray:model.data];
            }else{
                self.YGDSJStr = @"no";
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            }
            [self.DynamicTableView reloadData];
            if (model.data.count > 0) {
                self.DynamicTablePage += 1;
                [self.DynamicTableView.mj_footer resetNoMoreData];
            } else {
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            }
        } else {
            !self.DynamicTableView.mj_header.isRefreshing?:[self.DynamicTableView.mj_header endRefreshing];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        !self.DynamicTableView.mj_header.isRefreshing?:[self.DynamicTableView.mj_header endRefreshing];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)loadRecordData{
    _MessageTablePage = 1;
    [HttpTools POSTAttentionRecommendWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * dataarr = resDic[@"data"];
            self.ReadDataArr = [[NSMutableArray alloc]init];
            for (int i = 0; i<dataarr.count; i++) {
                NSMutableDictionary * Mdic = [[NSMutableDictionary alloc]initWithDictionary:dataarr[i]];
                [Mdic setObject:@"-1" forKey:@"Flow"];
                [self.ReadDataArr addObject:Mdic];
            }
            
            [self.MessageTableView reloadData];
        }else {
            [MBProgressHUD an_showMessage:resDic[@"msg"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
    }];
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.DynamicTableView) {
        return self.InteractDataArr.count;
    }else{
        return self.ReadDataArr.count;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.DynamicTableView) {
        NewFocusOnTopTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[NewFocusOnTopTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.model = self.InteractDataArr[indexPath.row];
        return cell;
    }else{
        NewFocusOnBoTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"bo"];
        if (cell==nil) {
            cell=[[NewFocusOnBoTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"bo"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        NSDictionary *Dic = self.ReadDataArr[indexPath.row];
        cell.TaskDic = Dic;
        cell.RightGuanZhuBtn.tag = indexPath.row;
        [cell.RightGuanZhuBtn addTarget:self action:@selector(ClickRightBtn:) forControlEvents:UIControlEventTouchUpInside];
        cell.RightCloseBtn.tag = indexPath.row;
        [cell.RightCloseBtn addTarget:self action:@selector(ClickCloseBtn:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }

}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 66;
//    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    //预设高度，宏自己的
    return 66;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}
- (nullable UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [UIView new];
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.01;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.backgroundColor = [UIColor whiteColor];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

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


- (void)ClickRightBtn:(UIButton *)Btn{
    NSDictionary *TaskDic = self.ReadDataArr[Btn.tag];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools addAttentionWithParams:@{@"_id":[NSString stringWithFormat:@"%@",TaskDic[@"_id"]]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
        if (model.success) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"已%@", NSLocalizedStringForKey(@"followTitle", nil)] toView:self.view];
            NSMutableDictionary * newDic = [[NSMutableDictionary alloc]initWithDictionary:TaskDic];
            [newDic setObject:[NSString stringWithFormat:@"%@",json[@"fans"]] forKey:@"Flow"];
            [self.ReadDataArr replaceObjectAtIndex:Btn.tag withObject:newDic];
            [self.MessageTableView reloadData];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)ClickCloseBtn:(UIButton *)Btn{
    NSDictionary *TaskDic = self.ReadDataArr[Btn.tag];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools POSTAttentionFilterWithParams:@{@"fid":[NSString stringWithFormat:@"%@",TaskDic[@"_id"]]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        BaseModel *model = json;
        if (model.success) {
            [self.ReadDataArr removeObject:TaskDic];
            [self.MessageTableView reloadData];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

// 显示无数据提示
- (void)showNoDataView
{
    if (!_Nodataview) {
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, 150, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor whiteColor];
        [self.DynamicTableView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"NewFocusOn_icon_NoData"];
        [self.Nodataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.Nodataview addSubview:lab];
        
        lab.text = Localized(@"暂无新增关注～", nil);
        lab.textColor = HexStringColor(@"#B5B6B7");
        lab.font = kFont(14);
        lab.textAlignment = NSTextAlignmentCenter;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _Nodataview.backgroundColor = [UIColor whiteColor];
            nodataimg.image = [UIImage imageNamed:@"NewFocusOn_icon_NoData_Dark"];
            lab.textColor = HexStringColor(@"#626262");
        }
        
        [nodataimg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(self.Nodataview).offset(40);
            make.width.equalTo(281);
            make.height.equalTo(181);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(nodataimg.bottom).offset(22);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(20);
        }];
    }
}
@end
