//
//  BookcaseRecommendedViewController.m
//  DLXK
//
//  Created by dlxk on 2021/9/27.
//

#import "BookcaseRecommendedViewController.h"
#import "BookcaseRecommendedTableViewCell.h"
@interface BookcaseRecommendedViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;

@property (nonatomic, strong) UIButton *NARightBtn;
@end

@implementation BookcaseRecommendedViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [(NavigationViewController *)(self.navigationController) UpdateColor];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        if (@available(iOS 13.0, *)) {
            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;//白色
        } else {
            // Fallback on earlier versions
        }
    }else{
        if (@available(iOS 13.0, *)) {
            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;//黑色
        } else {
            // Fallback on earlier versions
        }
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MainTableView.backgroundColor = HexStringColor(@"#151515");
        [self.MainTableView reloadData];
    }else{
        self.view.backgroundColor = HexStringColor(@"#F5F5F5");
        self.MainTableView.backgroundColor = HexStringColor(@"#F5F5F5");
        [self.MainTableView reloadData];
    }
    [self loadRecordData];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.navigationItem.title = Localized(@"每日推荐", nil);
    self.view.backgroundColor = HexStringColor(@"#F5F5F5");
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.NARightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.NARightBtn setTitle:Localized(@"一键加入书架", nil) forState:UIControlStateNormal];
    [self.NARightBtn setTitle:Localized(@"一键加入书架", nil) forState:UIControlStateSelected];
    self.NARightBtn.titleLabel.font = kFont(14);
    [self.NARightBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    self.NARightBtn.selected = NO;
    CGRect namerect = [Localized(@"ReadingRecordbianji", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(14)} context:nil];
    self.NARightBtn.frame = CGRectMake(LL_ScreenWidth-namerect.size.width-16, LL_StatusBarHeight+6, namerect.size.width, 32);
    [self.NARightBtn addTarget:self action:@selector(PrepaidphonerecordsBtn) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]initWithCustomView:self.NARightBtn];
    
    [self BuildUI];
    
    // Do any additional setup after loading the view.
}

- (void)PrepaidphonerecordsBtn{
    for (int i = 0; i<self.RecommendedArr.count; i++) {
        NSDictionary *Dic = self.RecommendedArr[i];
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",Dic[@"_id"]]];
        if (bookRLMObj != nil) {
            if (bookRLMObj.joinbookcase) {
                
            }else{
                [self JRSJWithBookId:[NSString stringWithFormat:@"%@",Dic[@"_id"]]];
            }
        }else{
            [self JRSJWithBookId:[NSString stringWithFormat:@"%@",Dic[@"_id"]]];
        }
    }
    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"一键加入书架成功", nil) toView:nil];
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)JRSJWithBookId:(NSString *)ID{
    // 加入书架
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:ID];
    if (bookRLMObj != nil) {
        [bookRLMObj updateBookMessage:^{
            bookRLMObj.addTime = [[NSDate date] timeIntervalSince1970];
            bookRLMObj.joinbookcase = YES;
        }];
        [self.MainTableView reloadData];
    }else{
        [HttpTools getBookDetailsWithParams:@{@"id":ID} success:^(id  _Nonnull json) {
            BookModel *model = json;
            if (model.success) {
                BookDBRLMObject *bookRLMModel = [[BookDBRLMObject alloc] init];
                [bookRLMModel configWithBookModel:model];
                bookRLMModel.addTime = [[NSDate date] timeIntervalSince1970];
                [bookRLMModel joinToBookshelf];
                [self.MainTableView reloadData];
            }
        } failure:^(NSError * _Nonnull error) {

        }];
    }
    
    [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":ID} Success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            
        }else {
            
        }
    } failure:^(NSError * _Nonnull error) {

    }];
}


- (void)BuildUI{
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F5F5F5");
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
    self.MainTableView.rowHeight = 419;
    
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.MainTableView.backgroundColor = HexStringColor(@"#151515");
    }
}

- (void)loadRecordData{
    if (self.RecommendedArr.count>0) {
        [self.MainTableView reloadData];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
    }else{
        [HttpTools BookshelfRelevancelWithParams:@{} success:^(id  _Nonnull json) {
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            NSLog(@"%@",resDic);
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                self.RecommendedArr = DataArr;
                [self.MainTableView reloadData];
                
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
        }];
    }
}
#pragma mark -
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.RecommendedArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    BookcaseRecommendedTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[BookcaseRecommendedTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary *Dic = self.RecommendedArr[indexPath.row];
    cell.CellDic = Dic;
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [NSMutableArray array];
    }
    return _MainDataArr;
}
@end
