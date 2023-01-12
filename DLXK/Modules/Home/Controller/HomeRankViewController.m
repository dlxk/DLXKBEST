//
//  HomeRankViewController.m
//  DLXK
//
//  Created by dlxk on 2022/11/3.
//

#import "HomeRankViewController.h"

#import "HomeRankLittleTableViewCell.h"
@interface HomeRankViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UIScrollView *HeadBtnScrollView;
@property (nonatomic, assign) long HeadTitlenum;

@property (nonatomic, strong) UIScrollView *LeftBtnScrollView;
@property (nonatomic, assign) long LeftTitlenum;
@property (nonatomic, strong) UIView *LeftBtnSelectView;

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger MessageTablePage;

@property (nonatomic, strong) NSDictionary *MainDataDic;

@property (nonatomic, strong) NSMutableDictionary *HeadRequestDic;
@property (nonatomic, strong) NSMutableDictionary *AllRequestDic;
@end

@implementation HomeRankViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.view.backgroundColor = [UIColor whiteColor];
    }
    self.MainDataArr = [[NSMutableArray alloc]init];
    self.HeadRequestDic = [[NSMutableDictionary alloc]init];
    self.AllRequestDic = [[NSMutableDictionary alloc]init];
    
    [self.HeadRequestDic setValue:@"1" forKey:@"page"];
    [self.AllRequestDic setValue:@"1" forKey:@"page"];
    
    [self buildUI];
    [self loadFirstData];
    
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
    
    _HeadBtnScrollView = [[UIScrollView alloc]init];
    _HeadBtnScrollView.backgroundColor = [UIColor whiteColor];
    _HeadBtnScrollView.contentSize = CGSizeMake(LL_ScreenWidth*3, 30+12);
    _HeadBtnScrollView.contentOffset = CGPointMake(0, 0);
    _HeadBtnScrollView.frame = CGRectMake(0, 0, LL_ScreenWidth, 30+12);
    _HeadBtnScrollView.bounces = NO;
    //横竖两种滚轮都不显示
    self.HeadBtnScrollView.showsVerticalScrollIndicator = NO;
    self.HeadBtnScrollView.showsHorizontalScrollIndicator = NO;
    [self.view addSubview:_HeadBtnScrollView];
    
    _LeftBtnScrollView = [[UIScrollView alloc]init];
    _LeftBtnScrollView.backgroundColor = HexStringColor(@"#F5F5F5");
    _LeftBtnScrollView.contentSize = CGSizeMake(85, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-kTabBarHeight-4-52);
    _LeftBtnScrollView.contentOffset = CGPointMake(0, 0);
    _LeftBtnScrollView.frame = CGRectMake(0, 52, 85, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-kTabBarHeight-4-52);
    _LeftBtnScrollView.bounces = NO;
    //横竖两种滚轮都不显示
    self.LeftBtnScrollView.showsVerticalScrollIndicator = NO;
    self.LeftBtnScrollView.showsHorizontalScrollIndicator = NO;
    [self.view addSubview:_LeftBtnScrollView];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(85, 52, LL_ScreenWidth-85, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-kTabBarHeight-4-52) style:UITableViewStylePlain];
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
    self.MainTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [self loadMoreData];
    }];
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        _LeftBtnScrollView.backgroundColor = HexStringColor(@"#111111");
        _HeadBtnScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.MainTableView.backgroundColor = [UIColor whiteColor];
        _LeftBtnScrollView.backgroundColor = HexStringColor(@"#F5F5F5");
        _HeadBtnScrollView.backgroundColor = [UIColor whiteColor];
    }
}

- (void)loadFirstData{
    _MessageTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getBookRankListWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        self.MainDataDic = resDic;
        NSLog(@"%@",resDic);
        if ([resDic[@"st"] intValue]==200) {
            NSDictionary * menuDic = resDic[@"menu"];
            
            for (UIView *view in self.HeadBtnScrollView.subviews) {
                [view removeFromSuperview];
            }
            for (UIView *view in self.LeftBtnScrollView.subviews) {
                [view removeFromSuperview];
            }
            
            double Typewidth = 18;
            double TypeHeight = 0;
            NSArray * MkeyArr = [menuDic allKeys];
            for (int i = 0; i<MkeyArr.count; i++) {
                NSString * keyStr = MkeyArr[i];
                NSArray * DYGA = [menuDic objectForKey:keyStr];
                for (int j = 0; j<DYGA.count; j++) {
                    NSDictionary * FD = DYGA[j];
                    NSString * ShowNameStr = [NSString stringWithFormat:@"%@",FD[@"flags"]];
                    if (j == 0 &&i == 0) {
                        [self.HeadRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];
                        [self.AllRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];
                    }
                    if (j == 0 &&i == 1) {
                        [self.AllRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];
                    }
                    if (i == 0) {
                        UIButton *titlebtn = [[UIButton alloc]init];
                        [titlebtn setTitle:ShowNameStr forState:UIControlStateNormal];
                        CGRect TypeBtnDrect = [ShowNameStr boundingRectWithSize:CGSizeMake(MAXFLOAT, 45) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
                        titlebtn.frame = CGRectMake(Typewidth , 6, TypeBtnDrect.size.width + 36, 30);
                        titlebtn.layer.cornerRadius = 15;
                        titlebtn.layer.masksToBounds = YES;
                        Typewidth = Typewidth + TypeBtnDrect.size.width + 36 + 12;
                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            if (j==0) {
                                [titlebtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[[UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.1200] createImage] forState:UIControlStateNormal];
                                self.HeadTitlenum = 100000000;
                            }else{
                                [titlebtn setTitleColor:HexStringColor(@"#7A7A7A") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[HexStringColor(@"#2E2E2E") createImage] forState:UIControlStateNormal];
                            }
                        }else{
                            if (j==0) {
                                [titlebtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[[UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.1200] createImage] forState:UIControlStateNormal];
                                self.HeadTitlenum = 100000000;
                            }else{
                                [titlebtn setTitleColor:HexStringColor(@"#ADADAD") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[[UIColor colorWithRed:248/255.0 green:248/255.0 blue:248/255.0 alpha:1.0] createImage] forState:UIControlStateNormal];
                            }
                        }
                        
                        titlebtn.titleLabel.font = kFont(16);
                        titlebtn.tag = 100000000+j;
                        [titlebtn addTarget:self action:@selector(Headchange:) forControlEvents:(UIControlEventTouchUpInside)];
                        [self.HeadBtnScrollView addSubview:titlebtn];
                    } else {
                        UIButton *titlebtn = [[UIButton alloc]init];
                        [titlebtn setTitle:ShowNameStr forState:UIControlStateNormal];
                        titlebtn.frame = CGRectMake(0 , TypeHeight, 85, 46);
                        TypeHeight = TypeHeight + 46;
                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            if (j==0&&i==1) {
                                [titlebtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[HexStringColor(@"#1F1F1F") createImage] forState:UIControlStateNormal];
                                self.LeftTitlenum = 10000;
                            }else{
                                [titlebtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[HexStringColor(@"#111111") createImage] forState:UIControlStateNormal];
                            }
                        }else{
                            if (j==0&&i==1) {
                                [titlebtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[HexStringColor(@"#FFFFFF") createImage] forState:UIControlStateNormal];
                                self.LeftTitlenum = 10000;
                            }else{
                                [titlebtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
                                [titlebtn setBackgroundImage:[HexStringColor(@"#F5F5F5") createImage] forState:UIControlStateNormal];
                            }
                        }
                        
                        titlebtn.titleLabel.font = kFont(16);
                        titlebtn.tag = 10000*i+j;
                        [titlebtn addTarget:self action:@selector(Leftchange:) forControlEvents:(UIControlEventTouchUpInside)];
                        [self.LeftBtnScrollView addSubview:titlebtn];
                        
                        if (i == MkeyArr.count-1) {
                            //最后一个
                        } else {
                            if (j==DYGA.count-1) {
                                TypeHeight = TypeHeight + 17;
                                UIView * FGXView = [[UIView alloc]init];
                                FGXView.frame = CGRectMake(18.5, TypeHeight-9, 48, 1);
                                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                                    FGXView.backgroundColor = HexStringColor(@"#313131");
                                }else{
                                    FGXView.backgroundColor = HexStringColor(@"#E2E2E2");
                                }
                                
                                [self.LeftBtnScrollView addSubview:FGXView];
                            }
                        }
                    }
                }
            }
            if (Typewidth>LL_ScreenWidth) {
                self.HeadBtnScrollView.contentSize = CGSizeMake(Typewidth+30, 30+12);
            }
            if (TypeHeight>LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-kTabBarHeight-4-52) {
                self.LeftBtnScrollView.contentSize = CGSizeMake(85, TypeHeight+20);
            }
            
            self.LeftBtnSelectView = [[UIView alloc]init];
            self.LeftBtnSelectView.frame = CGRectMake(0, 15, 2, 16);
            self.LeftBtnSelectView.backgroundColor = HexStringColor(@"#FF544C");
            [self.LeftBtnScrollView addSubview:self.LeftBtnSelectView];
            BookListModel *model = [BookListModel mj_objectWithKeyValues:json];
            self.MainDataArr = [[NSMutableArray alloc]initWithArray:model.books];
            [self.MainTableView reloadData];
            if (self.MainDataArr.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.MessageTablePage += 1;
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

- (void) Headchange:(UIButton*)btn{
    if (self.HeadTitlenum == btn.tag) {
        
    }else{
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            UIButton *find_btn = (UIButton *)[self.HeadBtnScrollView viewWithTag:self.HeadTitlenum];
            [find_btn setTitleColor:HexStringColor(@"#7A7A7A") forState:UIControlStateNormal];
            [find_btn setBackgroundImage:[HexStringColor(@"#2E2E2E") createImage] forState:UIControlStateNormal];
            self.HeadTitlenum = btn.tag;
            [btn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
            [btn setBackgroundImage:[[UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.1200] createImage] forState:UIControlStateNormal];
        }else{
            UIButton *find_btn = (UIButton *)[self.HeadBtnScrollView viewWithTag:self.HeadTitlenum];
            [find_btn setTitleColor:HexStringColor(@"#ADADAD") forState:UIControlStateNormal];
            [find_btn setBackgroundImage:[[UIColor colorWithRed:248/255.0 green:248/255.0 blue:248/255.0 alpha:1.0] createImage] forState:UIControlStateNormal];
            self.HeadTitlenum = btn.tag;
            [btn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
            [btn setBackgroundImage:[[UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.1200] createImage] forState:UIControlStateNormal];
        }
        
        
        NSDictionary * menuDic = self.MainDataDic[@"menu"];
        NSArray * MkeyArr = [menuDic allKeys];
        NSString * keyStr = MkeyArr[0];
        NSArray * DYGA = [menuDic objectForKey:keyStr];
        NSDictionary * FD = DYGA[self.HeadTitlenum-100000000];
        [self.HeadRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];
        [self.AllRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];
        [self loadData];
    }
}


- (void) Leftchange:(UIButton*)btn{
    if (self.LeftTitlenum == btn.tag) {
        
    }else{
        
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            UIButton *find_btn = (UIButton *)[self.LeftBtnScrollView viewWithTag:self.LeftTitlenum];
            [find_btn setBackgroundImage:[HexStringColor(@"#111111") createImage] forState:UIControlStateNormal];
            self.LeftTitlenum = btn.tag;
            [btn setBackgroundImage:[HexStringColor(@"#1F1F1F") createImage] forState:UIControlStateNormal];
            self.LeftBtnSelectView.frame = CGRectMake(0, btn.frame.origin.y+15, 2, 16);
        }else{
            UIButton *find_btn = (UIButton *)[self.LeftBtnScrollView viewWithTag:self.LeftTitlenum];
            [find_btn setBackgroundImage:[HexStringColor(@"#F5F5F5") createImage] forState:UIControlStateNormal];
            self.LeftTitlenum = btn.tag;
            [btn setBackgroundImage:[HexStringColor(@"#FFFFFF") createImage] forState:UIControlStateNormal];
            self.LeftBtnSelectView.frame = CGRectMake(0, btn.frame.origin.y+15, 2, 16);
        }
        
        
        
        NSDictionary * menuDic = self.MainDataDic[@"menu"];
        NSArray * MkeyArr = [menuDic allKeys];
        
        long i = self.LeftTitlenum/10000;
        int j = self.LeftTitlenum%10000;
        
        NSString * keyStr = MkeyArr[i];
        NSArray * DYGA = [menuDic objectForKey:keyStr];
        NSDictionary * FD = DYGA[j];
        self.AllRequestDic = [[NSMutableDictionary alloc]initWithDictionary:self.HeadRequestDic];
        [self.AllRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];
        
        [self loadData];
    }
}


- (void)loadData{
    _MessageTablePage = 1;
    [self.AllRequestDic setValue:[NSString stringWithFormat:@"%ld",(long)_MessageTablePage] forKey:@"page"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getBookRankListWithParams:self.AllRequestDic success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        NSLog(@"%@",resDic);
        if ([resDic[@"st"] intValue]==200) {
            BookListModel *model = [BookListModel mj_objectWithKeyValues:json];
            self.MainDataArr = [[NSMutableArray alloc]initWithArray:model.books];
            [self.MainTableView reloadData];
            if (self.MainDataArr.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.MessageTablePage += 1;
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

- (void)loadMoreData{
    [self.AllRequestDic setValue:[NSString stringWithFormat:@"%ld",(long)_MessageTablePage] forKey:@"page"];
    [HttpTools getBookRankListWithParams:self.AllRequestDic success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            BookListModel *model = [BookListModel mj_objectWithKeyValues:json];
            [self.MainDataArr addObjectsFromArray:model.books];
            [self.MainTableView reloadData];
            
            if (model.books.count == 0) {
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.MessageTablePage += 1;
                !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
            }
        } else {
            !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
    }];
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MainDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    HomeRankLittleTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[HomeRankLittleTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.model = self.MainDataArr[indexPath.row];
    cell.BookPMLab.text = [NSString stringWithFormat:@"%ld",indexPath.row+1];
    if (indexPath.row == 0) {
        cell.BookPMLab.textColor = HexStringColor(@"#F44242");
    } else if (indexPath.row == 1) {
        cell.BookPMLab.textColor = HexStringColor(@"#F49742");
    } else if (indexPath.row == 2) {
        cell.BookPMLab.textColor = HexStringColor(@"#DFBD6E");
    } else{
        cell.BookPMLab.textColor = HexStringColor(@"#333333");
    }
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 83;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    BookModel *model = self.MainDataArr[indexPath.row];
    [self goToBookDetailsWithID:model._id WithLastVCName:@"HomeRankViewController" WithBookType:model.zt];
}

- (UIView *)listView
{
    return self.view;
}


@end
