//
//  HomeClassificationViewController.m
//  DLXK
//
//  Created by dlxk on 2022/11/1.
//

#import "HomeClassificationViewController.h"
#import "HomeBookListTableViewCell.h"

#import "HomeRankListTableViewCell.h"
@interface HomeClassificationViewController ()

@property (nonatomic, strong) UIScrollView *HeadBtnScrollView;

@property (nonatomic, strong) NSDictionary *MainDataDic;

@property (nonatomic, strong) NSMutableDictionary *HeadRequestDic;

@property (nonatomic, strong) NSMutableDictionary *HeadBtnDic;
@end

@implementation HomeClassificationViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.view.backgroundColor = [UIColor whiteColor];
    }

    self.HeadRequestDic = [[NSMutableDictionary alloc]init];
    self.HeadBtnDic = [[NSMutableDictionary alloc]init];
    
    self.refreshed = YES;
    self.mored = YES;
    self.offset = 0;
    self.tableViewStyle = TableViewStylePlain;
    
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeBookListTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    [self.view addSubview:self.tableView];

    _HeadBtnScrollView = [[UIScrollView alloc]init];
    _HeadBtnScrollView.backgroundColor = [UIColor whiteColor];
    _HeadBtnScrollView.contentSize = CGSizeMake(LL_ScreenWidth, 135);
    _HeadBtnScrollView.contentOffset = CGPointMake(0, 0);
    _HeadBtnScrollView.frame = CGRectMake(0, 0, LL_ScreenWidth, 135);
    _HeadBtnScrollView.bounces = NO;
    //横竖两种滚轮都不显示
    self.HeadBtnScrollView.showsVerticalScrollIndicator = NO;
    self.HeadBtnScrollView.showsHorizontalScrollIndicator = NO;
    [self.view addSubview:_HeadBtnScrollView];
    
    
    UIView * linefourView = [[UIView alloc]init];
    linefourView.frame = CGRectMake(0, 135, LL_ScreenWidth, 16);
    linefourView.backgroundColor = HexStringColor(@"#F4F4F5");
    [self.view addSubview:linefourView];
    
    self.tableView.frame = CGRectMake(0, 135+16+12, screenWidth, screenHeight - NavigationHeight -4-kTabBarHeight-135-16-12);

//    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, 135+16)];
//    headerView.backgroundColor = [UIColor whiteColor];
//    self.tableView.tableHeaderView = headerView;
    
    self.tableView.rowHeight = 117.f;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadFirstData];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _HeadBtnScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
        linefourView.backgroundColor = HexStringColor(@"#111111");
    }else{
        _HeadBtnScrollView.backgroundColor = [UIColor whiteColor];
        self.tableView.backgroundColor = [UIColor whiteColor];
        linefourView.backgroundColor = HexStringColor(@"#F4F4F5");
    }
}

- (void)loadFirstData{
    self.page = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getBookCategoryListWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)self.page]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        self.MainDataDic = resDic;
        NSLog(@"%@",resDic);
        if ([resDic[@"st"] intValue]==200) {
            NSDictionary * menuDic = resDic[@"menu"];
            
            for (UIView *view in self.HeadBtnScrollView.subviews) {
                [view removeFromSuperview];
            }

            double Typewidth = 8;
            double TypeHeight = 0;
            NSArray * MkeyArr = [menuDic allKeys];
            for (int i = 0; i<MkeyArr.count; i++) {
                NSString * keyStr = MkeyArr[i];
                NSArray * DYGA = [menuDic objectForKey:keyStr];
                Typewidth = 8;
                TypeHeight = 8+30*i;
                NSMutableArray * BtnArr = [[NSMutableArray alloc]init];
                for (int j = 0; j<DYGA.count; j++) {
                    NSDictionary * FD = DYGA[j];
                    NSString * ShowNameStr = [NSString stringWithFormat:@"%@",FD[@"flags"]];
                    if (j == 0) {
                        [self.HeadRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];
                    }
                    UIButton *titlebtn = [[UIButton alloc]init];
                    [titlebtn setTitle:ShowNameStr forState:UIControlStateNormal];
                    CGRect TypeBtnDrect = [ShowNameStr boundingRectWithSize:CGSizeMake(MAXFLOAT, 45) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(14)} context:nil];
                    titlebtn.frame = CGRectMake(Typewidth , TypeHeight, TypeBtnDrect.size.width + 20, 30);
                    Typewidth = Typewidth + TypeBtnDrect.size.width + 20;
                    
                    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                        if (j==0) {
                            [titlebtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
                        }else{
                            [titlebtn setTitleColor:HexStringColor(@"#999999") forState:UIControlStateNormal];
                        }
                    }else{
                        if (j==0) {
                            [titlebtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
                        }else{
                            [titlebtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
                        }
                    }
                    titlebtn.titleLabel.font = kFont(14);
                    titlebtn.tag = 10000*i+j;
                    [titlebtn addTarget:self action:@selector(Headchange:) forControlEvents:(UIControlEventTouchUpInside)];
                    [self.HeadBtnScrollView addSubview:titlebtn];
                    [BtnArr addObject:titlebtn];
                }
                [self.HeadBtnDic setObject:BtnArr forKey:keyStr];
            }

            BookListModel *model = [BookListModel mj_objectWithKeyValues:json];
            self.dataMArray = [[NSMutableArray alloc]initWithArray:model.books];
            [self.tableView reloadData];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

- (void) Headchange:(UIButton*)btn{
    long i = btn.tag/10000;
    int j = btn.tag%10000;
    
    NSDictionary * menuDic = self.MainDataDic[@"menu"];
    NSArray * MkeyArr = [menuDic allKeys];
    NSString * keyStr = MkeyArr[i];
    NSArray * DYGA = [menuDic objectForKey:keyStr];
    NSDictionary * FD = DYGA[j];
    
    NSArray * BtnArr = [self.HeadBtnDic objectForKey:keyStr];
    for (int i = 0; i<BtnArr.count; i++) {
        UIButton *find_btn = BtnArr[i];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [find_btn setTitleColor:HexStringColor(@"#999999") forState:UIControlStateNormal];
        }else{
            [find_btn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        }
    }
    
    [btn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    
    [self.HeadRequestDic setValue:[NSString stringWithFormat:@"%@",FD[@"param"]] forKey:keyStr];

    [self loadNewData];
}


- (void)loadNewData {
    [super loadNewData];
    [self.HeadRequestDic setValue:[NSString stringWithFormat:@"%ld",(long)self.page] forKey:@"page"];
    [HttpTools getBookCategoryListWithParams:self.HeadRequestDic success:^(id  _Nonnull json) {
        BookListModel *model = [BookListModel mj_objectWithKeyValues:json];
        if (model.success) {
            [self.dataMArray removeAllObjects];
            [self.dataMArray addObjectsFromArray:model.books];
            [self.tableView reloadData];
            
            if (model.books.count == 0) {
                [self.tableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                [self.tableView.mj_footer resetNoMoreData];
            }
            !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
            [MBProgressHUD an_hideHudForView:self.view];
        } else {
            !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

- (void)loadMoreData {
    [super loadMoreData];
    [self.HeadRequestDic setValue:[NSString stringWithFormat:@"%ld",(long)self.page] forKey:@"page"];
    [HttpTools getBookCategoryListWithParams:self.HeadRequestDic success:^(id  _Nonnull json) {
        BookListModel *model = [BookListModel mj_objectWithKeyValues:json];
        if (model.success) {
            [self.dataMArray addObjectsFromArray:model.books];
            [self.tableView reloadData];
            
            if (model.books.count == 0) {
                [self.tableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
            }
        } else {
            !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataMArray.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 117.f;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    HomeBookListTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    cell.model = self.dataMArray[indexPath.row];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    BookModel *model = self.dataMArray[indexPath.row];
    [self goToBookDetailsWithID:model._id WithLastVCName:@"EndWithListChildViewController" WithBookType:model.zt];
}

- (UIView *)listView
{
    return self.view;
}


@end
