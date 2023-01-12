//
//  MyVCCommentsViewController.m
//  DLXK
//
//  Created by dlxk on 2021/11/4.
//

#import "MyVCCommentsViewController.h"
#import "ATYuanDynamicTableViewCell.h"
#import "ATForwardingDynamicTableViewCell.h"
#import "BookDetailsAddCommentView.h"
#import "DynamicDetailsViewController.h"
#import "CommentDetailsViewController.h"
#import "CommentListModel.h"
@interface MyVCCommentsViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;

@property (nonatomic, strong) UIButton *NVLeftBtn;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIView *POPPLPXView;
@property (nonatomic, strong) UIButton *TJStyleBtn;
@property (nonatomic, strong) UIButton *RDStyleBtn;
@property (nonatomic, strong) UIButton *SJStyleBtn;
@property (nonatomic, assign) NSInteger PXStyleType;
@end

@implementation MyVCCommentsViewController
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:YES];
    [self loadRecordData];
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
    [self BuildUI];
    // Do any additional setup after loading the view.
}

- (void)ClickNavLeftBtn:(UIButton *)Btn{
    [self maskBtnDidClick];
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    self.maskBtn.backgroundColor = [UIColor clearColor];
    [keyWin addSubview:self.POPPLPXView];
    self.POPPLPXView.frame = CGRectMake(self.NVLeftBtn.ZH_left-5, LL_StatusBarAndNavigationBarHeight-24, 138, 143);
    
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)BuildUI{
    UIButton *backButton = [[UIButton alloc]init];
    backButton.frame = CGRectMake(16, LL_StatusBarHeight+2, 40, 40);
    [backButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [backButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateHighlighted];
    [backButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:backButton];
    
    UIView * linefourView = [[UIView alloc]init];
    linefourView.frame = CGRectMake(0, 43+LL_StatusBarHeight, LL_ScreenWidth, 1);
    linefourView.backgroundColor = HexStringColor(@"#F5F5F5");
    [self.view addSubview:linefourView];
    
    _NVLeftBtn = [[UIButton alloc]init];
    _NVLeftBtn.frame = CGRectMake(12, LL_StatusBarHeight, 44, 44);
    [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_close"] forState:UIControlStateNormal];
    [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_open"] forState:UIControlStateSelected];
    [_NVLeftBtn setTitle:Localized(@"我的评论", nil) forState:UIControlStateNormal];
    [_NVLeftBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
    _NVLeftBtn.titleLabel.font = BoldFont(18);
    [_NVLeftBtn addTarget:self action:@selector(ClickNavLeftBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_NVLeftBtn];
    CGRect goodrect = [Localized(@"我的评论", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:BoldFont(18)} context:nil];
    [_NVLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(LL_StatusBarHeight);
        make.centerX.equalTo(self.view);
        make.width.equalTo(goodrect.size.width + 22);
        make.height.equalTo(44);
    }];
    _NVLeftBtn.titleEdgeInsets = UIEdgeInsetsMake(0, -_NVLeftBtn.imageView.frame.size.width - _NVLeftBtn.frame.size.width + _NVLeftBtn.titleLabel.intrinsicContentSize.width, 0, 0);
    _NVLeftBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 0, -_NVLeftBtn.titleLabel.frame.size.width - _NVLeftBtn.frame.size.width + _NVLeftBtn.imageView.frame.size.width);
    
    self.PXStyleType = 1;
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor whiteColor];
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
    self.MainTableView.rowHeight = 70;
//    [self.MainTableView setEditing:YES animated:YES];
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        [backButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        [backButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateHighlighted];
        [_NVLeftBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_close_Dark"] forState:UIControlStateNormal];
        [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_open_Dark"] forState:UIControlStateSelected];
        linefourView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
}

- (void)loadRecordData{
    _mainTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    if (self.PXStyleType == 1) {
        [HttpTools POSTMeCommentWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                self.MainDataArr = [[NSMutableArray alloc]init];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else if (self.PXStyleType == 2) {
        [HttpTools POSTMeCommentWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage],@"type":@"good"} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                self.MainDataArr = [[NSMutableArray alloc]init];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else if (self.PXStyleType == 3) {
        [HttpTools POSTMeReplyWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                self.MainDataArr = [[NSMutableArray alloc]init];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
}

- (void)loadMoreData {
    if (self.PXStyleType == 1) {
        [HttpTools POSTMeCommentWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_footer isRefreshing]) {
                [self.MainTableView.mj_footer endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    for (int i = 0; i<DataArr.count; i++) {
                        NSDictionary * typeDic = DataArr[i];
                        [self.MainDataArr addObject:typeDic];
                    }
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_footer isRefreshing]) {
                [self.MainTableView.mj_footer endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else if (self.PXStyleType == 2) {
        [HttpTools POSTMeCommentWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage],@"type":@"good"} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_footer isRefreshing]) {
                [self.MainTableView.mj_footer endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    for (int i = 0; i<DataArr.count; i++) {
                        NSDictionary * typeDic = DataArr[i];
                        [self.MainDataArr addObject:typeDic];
                    }
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_footer isRefreshing]) {
                [self.MainTableView.mj_footer endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else if (self.PXStyleType == 3) {
        [HttpTools POSTMeReplyWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_footer isRefreshing]) {
                [self.MainTableView.mj_footer endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    for (int i = 0; i<DataArr.count; i++) {
                        NSDictionary * typeDic = DataArr[i];
                        [self.MainDataArr addObject:typeDic];
                    }
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_footer isRefreshing]) {
                [self.MainTableView.mj_footer endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MainDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *Dic = self.MainDataArr[indexPath.row];
    NSDictionary *detail = Dic[@"detail"];
    if ([detail[@"type"] intValue] == 7) {
        ATForwardingDynamicTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"zf"];
        if (cell==nil) {
            cell=[[ATForwardingDynamicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"zf"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        if (self.PXStyleType == 3) {
            cell.CellType = @"我的回复";
        }else{
            cell.CellType = @"我的评论";
        }
        cell.TaskDic = Dic;
        cell.RightHuiFuBtn.tag = indexPath.row;
        cell.RightHuiFuBtn.userInteractionEnabled = NO;
//        [cell.RightHuiFuBtn addTarget:self action:@selector(ClickRightBtn:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }else{
        ATYuanDynamicTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[ATYuanDynamicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        if (self.PXStyleType == 3) {
            cell.CellType = @"我的回复";
        }else{
            cell.CellType = @"我的评论";
        }
        cell.TaskDic = Dic;
        cell.RightHuiFuBtn.tag = indexPath.row;
        cell.RightHuiFuBtn.userInteractionEnabled = NO;
//        [cell.RightHuiFuBtn addTarget:self action:@selector(ClickRightBtn:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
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
    NSDictionary *TaskDic = self.MainDataArr[indexPath.row];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools POSTCommentDetailWithParams:@{@"_id":[NSString stringWithFormat:@"%@",TaskDic[@"binfo"][@"_id"]],@"cid":[NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"_id"]]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            CommentModel *model = [CommentModel mj_objectWithKeyValues:json];
            CommentDetailsViewController *detailsVc = [[CommentDetailsViewController alloc] initWithModel:model];
            [self.navigationController pushViewController:detailsVc animated:YES];
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
    }];
}

- (void)ClickRightBtn:(UIButton *)Btn{
    NSDictionary *TaskDic = self.MainDataArr[Btn.tag];
    if ([TaskDic[@"type"] isEqualToString:@"comment"]) {
        @weakify(self);
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [weak_self presentPopupWindowLoginPage];
            return;
        }
        
        UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
        coverView.backgroundColor = UIColorFromRGB(0x222222);
        coverView.alpha = 0.1;
        [self.view addSubview:coverView];
        
        BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
        addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
        addCommentView.ID = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"id"]];
        addCommentView.PLType = @"3";
        @weakify(addCommentView);
        @weakify(coverView);
        addCommentView.clickCancelBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
        };
        addCommentView.clickAddSuccessBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
            
            [weak_self loadRecordData];
        };
        [self.view addSubview:addCommentView];
    }else{
        @weakify(self);
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [weak_self presentPopupWindowLoginPage];
            return;
        }
        
        UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
        coverView.backgroundColor = UIColorFromRGB(0x222222);
        coverView.alpha = 0.1;
        [self.view addSubview:coverView];
        
        BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
        addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
        addCommentView.ID = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"id"]];
        addCommentView.PLType = @"4";
        @weakify(addCommentView);
        @weakify(coverView);
        addCommentView.clickCancelBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
        };
        addCommentView.clickAddSuccessBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
            
            [weak_self loadRecordData];
        };
        [self.view addSubview:addCommentView];
    }
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [NSMutableArray array];
    }
    return _MainDataArr;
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


- (UIView *)POPPLPXView {
    if (_POPPLPXView == nil) {
        _POPPLPXView = [[UIView alloc] initWithFrame:CGRectMake(LL_ScreenWidth-8-114, screenHeight, 138, 143)];
        _POPPLPXView.backgroundColor = [UIColor clearColor];
        //150 164
        UIImageView * BGimageV = [[UIImageView alloc]init];
        BGimageV.frame = CGRectMake(0, 0, 138, 143);
        BGimageV.image = [UIImage imageNamed:@"WDPL_icon_HeadPopBG"];
        [_POPPLPXView addSubview:BGimageV];
        
        UIButton *btn = [[UIButton alloc]init];
        [btn setTitle:[NSString stringWithFormat:@"%@",Localized(@"我的评论", nil)] forState:UIControlStateNormal];
        [btn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        [btn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        btn.frame = CGRectMake(22, 31, 94, 28);
        btn.titleLabel.font = kFont(14);
        btn.tag = 1;
        [btn addTarget:self action:@selector(ChangePXStyle:) forControlEvents:UIControlEventTouchUpInside];
        btn.selected = YES;
        [_POPPLPXView addSubview:btn];
        
        UIButton *btn2 = [[UIButton alloc]init];
        [btn2 setTitle:[NSString stringWithFormat:@"%@",Localized(@"加精评论", nil)] forState:UIControlStateNormal];
        [btn2 setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        [btn2 setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        btn2.frame = CGRectMake(22, 59, 94, 28);
        btn2.titleLabel.font = kFont(14);
        btn2.tag = 2;
        [btn2 addTarget:self action:@selector(ChangePXStyle:) forControlEvents:UIControlEventTouchUpInside];
        [_POPPLPXView addSubview:btn2];
        
        UIButton *btn3 = [[UIButton alloc]init];
        [btn3 setTitle:[NSString stringWithFormat:@"%@",Localized(@"我的回复", nil)] forState:UIControlStateNormal];
        [btn3 setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        [btn3 setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        btn3.frame = CGRectMake(22, 87, 94, 28);
        btn3.titleLabel.font = kFont(14);
        btn3.tag = 3;
        [btn3 addTarget:self action:@selector(ChangePXStyle:) forControlEvents:UIControlEventTouchUpInside];
        [_POPPLPXView addSubview:btn3];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            BGimageV.image = [UIImage imageNamed:@"WDPL_icon_HeadPopBG_Dark"];
            [btn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [btn2 setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [btn3 setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        }
        
        self.TJStyleBtn = btn;
        self.RDStyleBtn = btn2;
        self.SJStyleBtn = btn3;
    }
    return _POPPLPXView;
}

- (void)ChangePXStyle:(UIButton *)Btn{
    [self maskBtnDidClick];
    if (Btn.tag == 1) {
        self.TJStyleBtn.selected = YES;
        self.RDStyleBtn.selected = NO;
        self.SJStyleBtn.selected = NO;
        [_NVLeftBtn setTitle:Localized(@"我的评论", nil) forState:UIControlStateNormal];
        _PXStyleType = 1;
        [self loadRecordData];
    }else if (Btn.tag == 2) {
        self.TJStyleBtn.selected = NO;
        self.RDStyleBtn.selected = YES;
        self.SJStyleBtn.selected = NO;
        [_NVLeftBtn setTitle:Localized(@"加精评论", nil) forState:UIControlStateNormal];
        _PXStyleType = 2;
        [self loadRecordData];
    }else if (Btn.tag == 3) {
        self.TJStyleBtn.selected = NO;
        self.RDStyleBtn.selected = NO;
        self.SJStyleBtn.selected = YES;
        [_NVLeftBtn setTitle:Localized(@"我的回复", nil) forState:UIControlStateNormal];
        _PXStyleType = 3;
        [self loadRecordData];
    }else {
        
    }
}

- (void)maskBtnDidClick {
    [self.maskBtn removeFromSuperview];
    [self.POPPLPXView removeFromSuperview];
}
@end
