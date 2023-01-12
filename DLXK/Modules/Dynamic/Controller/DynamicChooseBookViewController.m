//
//  DynamicChooseBookViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/16.
//

#import "DynamicChooseBookViewController.h"
#import "DynamicChooseBookTableViewCell.h"
@interface DynamicChooseBookViewController ()<UITableViewDataSource, UITableViewDelegate>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, assign) NSInteger page;
@property (nonatomic, strong) NSMutableArray *dataMArray;

@property (nonatomic, strong) NSMutableArray *DownloadTableAry;//下载

@property (nonatomic, strong) UILabel *YXJBSLab;
@property (nonatomic, strong) UIButton *WCBtn;
@end

@implementation DynamicChooseBookViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];

    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadNewData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = Localized(@"书架", nil);
    self.DownloadTableAry = [[NSMutableArray alloc]initWithArray:self.ChooseBookArr];
    
    [self.view addSubview:self.tableView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    if ([self.ChooseBookType isEqualToString:@"DX"]) {
        self.tableView.frame = CGRectMake(0, 12, screenWidth, screenHeight - NavigationHeight - SAFEAREABOTTOMHEIGHT-12-50);
        
        self.YXJBSLab = [[UILabel alloc]init];
        self.YXJBSLab.textColor = HexStringColor(@"#333333");
        self.YXJBSLab.frame = CGRectMake(18, LL_ScreenHeight-42-LL_TabbarSafeBottomMargin- NavigationHeight, LL_ScreenWidth, 42);
        self.YXJBSLab.font = kFont(16);
        [self.view addSubview:self.YXJBSLab];
        
        self.WCBtn = [[UIButton alloc]init];
        [self.WCBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        self.WCBtn.backgroundColor = HexStringColor(@"#FF544C");
        self.WCBtn.titleLabel.font = kFont(16);
        [self.WCBtn setTitle:Localized(@"完成", nil) forState:UIControlStateNormal];
        self.WCBtn.frame = CGRectMake(LL_ScreenWidth-18-90, LL_ScreenHeight-42-LL_TabbarSafeBottomMargin+5- NavigationHeight, 90, 32);
        [self.WCBtn addTarget:self action:@selector(ClickWCBtn) forControlEvents:UIControlEventTouchUpInside];
        self.WCBtn.layer.cornerRadius = 16;
        self.WCBtn.layer.masksToBounds = YES;
        [self.view addSubview:self.WCBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.YXJBSLab.textColor = HexStringColor(@"#FFFFFF");
        }
        
        self.YXJBSLab.text = [NSString stringWithFormat:@"已选择%lu本书", (unsigned long)self.DownloadTableAry.count];
        if (self.DownloadTableAry.count>0) {
            self.YXJBSLab.textColor = HexStringColor(@"#333333");
            [self.WCBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.WCBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.WCBtn.alpha = 1;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                self.YXJBSLab.textColor = HexStringColor(@"#FFFFFF");
            }
        } else {
            self.YXJBSLab.textColor = HexStringColor(@"#BEBEBE");
            [self.WCBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.WCBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.WCBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                self.YXJBSLab.textColor = HexStringColor(@"#626262");
                [self.WCBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.WCBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.WCBtn.alpha = 1;
            }
        }
    }
}

- (void)loadNewData {
    [self.dataMArray removeAllObjects];
    
    RLMResults *results = [BookDBRLMObject allBookCaseModels];
    if (results.count == 0) {
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        return;
    }
    for (BookDBRLMObject *bookRLMObj in results) {
        BookModel *model = [[BookModel alloc] init];
        [model configWithBookRLMObj:bookRLMObj];
        [self.dataMArray addObject:model];
    }
    [MBProgressHUD an_hideHudForView:self.view];
    [self.tableView reloadData];
    !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataMArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {

    DynamicChooseBookTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[DynamicChooseBookTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    BookModel *model = self.dataMArray[indexPath.row];
    cell.model = model;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    if ([self.ChooseBookType isEqualToString:@"One"]) {
        cell.RightChooseImage.hidden = YES;
    } else {
        cell.RightChooseImage.hidden = NO;
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        if ([self.DownloadTableAry containsObject:model]) {
            cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_pre"];
        }else{
            cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_Dark"];
        }
    }else{
        if ([self.DownloadTableAry containsObject:model]) {
            cell.RightChooseImage.image = [UIImage imageNamed:@"ReadingRecord_icon_xz_pre"];
        }else{
            cell.RightChooseImage.image = [UIImage imageNamed:@"ReadingRecord_icon_xz"];
        }
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.ChooseBookType isEqualToString:@"One"]) {
        BookModel *model = self.dataMArray[indexPath.row];
        NSDictionary * MsgDic = @{@"BookId":[NSString stringWithFormat:@"%@",model._id],
                                  @"BookName":[NSString stringWithFormat:@"%@",model.title],
                                  @"BookCover":[NSString stringWithFormat:@"%@",model.cover],
                                  @"BookRemark":[NSString stringWithFormat:@"%@",model.remark],
        };
        if (self.clickSelectBookBlock)
        {
            self.clickSelectBookBlock(MsgDic);
        }
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        BookModel *model = self.dataMArray[indexPath.row];
        if ([self.DownloadTableAry containsObject:model]) {
            [self.DownloadTableAry removeObject:model];
        }else{
            [self.DownloadTableAry addObject:model];
        }
        self.YXJBSLab.text = [NSString stringWithFormat:@"已选择%lu本书", (unsigned long)self.DownloadTableAry.count];
        if (self.DownloadTableAry.count>0) {
            self.YXJBSLab.textColor = HexStringColor(@"#333333");
            [self.WCBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.WCBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.WCBtn.alpha = 1;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                self.YXJBSLab.textColor = HexStringColor(@"#FFFFFF");
            }
        } else {
            self.YXJBSLab.textColor = HexStringColor(@"#BEBEBE");
            [self.WCBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            self.WCBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.WCBtn.alpha = 0.4;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                self.YXJBSLab.textColor = HexStringColor(@"#626262");
                [self.WCBtn setTitleColor:[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.54] forState:UIControlStateNormal];
                self.WCBtn.backgroundColor =  [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.2000];
                self.WCBtn.alpha = 1;
            }
        }
        [self.tableView reloadData];
    }
}

- (void)ClickWCBtn{
    if (self.DownloadTableAry.count>0) {
        NSArray * arr = self.DownloadTableAry;
        if (self.clickDXBookBlock)
        {
            self.clickDXBookBlock(arr);
        }
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 12, screenWidth, screenHeight - NavigationHeight - SAFEAREABOTTOMHEIGHT-12) style:UITableViewStylePlain];
        _tableView.showsHorizontalScrollIndicator = NO;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.rowHeight = 90;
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
