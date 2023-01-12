//
//  ListenBookChooseDownloadViewController.m
//  DLXK
//
//  Created by dlxk on 2022/7/8.
//

#import "ListenBookChooseDownloadViewController.h"

#import "BatchChapterTableViewCell.h"
#import "BatchChapterHeaderTableViewCell.h"
#import "MemberCenterViewController.h"
#import "ListenMyDownloadViewController.h"

#import "RechargeViewController.h"
#import "LSYSubscribeModel.h"

#import "BookDBRLMObject.h"
#import "BookReadRecordDBRLMObject.h"
#import "ChooseYHJView.h"

@interface ListenBookChooseDownloadViewController ()<UITableViewDelegate,UITableViewDataSource,ChooseYHJViewDelegate,GKDownloadManagerDelegate>{
    NSString *_ids;
}

@property(nonatomic,strong)UITableView *myTableView;
@property(nonatomic,strong)UIButton *rightBtn;

@property(nonatomic,strong)UILabel *selectedChapters;
@property(nonatomic,strong)UILabel *priceLabel;
@property(nonatomic,strong)UILabel *myBalanceLabel;

@property(nonatomic,strong)UIButton *gotoChargeBtn;
@property(nonatomic,strong)UIButton *buyBatchChapterBtn;
@property(nonatomic,strong)UILabel *downloadLabel;

@property(nonatomic,strong)NSMutableArray *expansionList;
@property(nonatomic,strong)NSMutableArray *SelectZTList;
@property(nonatomic,strong)NSMutableArray *SelectList;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, strong) BookChapterListModel *listModel;

@property (nonatomic,strong) UILabel * YHJLab;
@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) ChooseYHJView *SureView;
@property (nonatomic,copy) NSString * YHJId;
@property (nonatomic,copy) NSString * YHJZKStr;

@property(nonatomic,strong)UILabel *downloadNumberLabel;

@end

@implementation ListenBookChooseDownloadViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    KDownloadManager.delegate = self;
    [GKWYMusicTool hidePlayBtn];
    
    [self loadNewData];
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];

    [GKWYMusicTool hidePlayBtn];
}

- (void)dealloc {
    KDownloadManager.delegate = nil;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
}


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    //bookPLDYTitle
    
    [GKWYMusicTool hidePlayBtn];
    
    self.navigationItem.title = Localized(@"downloadTitle", nil);
    self.view.backgroundColor = UIColor.whiteColor;
    self.YHJId = @"WXZ";
    self.YHJZKStr = @"";
    [self setupUI];
//    [self initData];
    if (@available(iOS 15.0, *)) {
        _myTableView.sectionHeaderTopPadding = 0;
    }
    [_myTableView reloadData];
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(0, 0, 50, 44);
    [btn setTitle:@"全选" forState:0];
    [btn setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateSelected];
    [btn.titleLabel setFont: kFont(18)];
    [btn setTitleColor:UIColorFromRGB(0x212121) forState:0];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#191919");
        _myTableView.backgroundColor = HexStringColor(@"#191919");
        [btn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    }
    [btn addTarget:self action:@selector(rightBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    _rightBtn = btn;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:_rightBtn];
}

- (void)rightBtnClick:(UIButton *)sender{
    [sender setSelected: !sender.isSelected];
    
    if (sender.isSelected == NO) {
        _SelectList = [[NSMutableArray alloc]init];
        _SelectZTList = [[NSMutableArray alloc]init];
        [self refreshPrice];
        [_buyBatchChapterBtn setEnabled:NO];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#5B5B5B");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    }else{
        _SelectList = [[NSMutableArray alloc]init];
        _SelectZTList = [[NSMutableArray alloc]init];
        for (int XX = 0; XX<self.MainDataArr.count; XX++) {
            [_SelectZTList addObject:[NSString stringWithFormat:@"%d",XX]];
            NSArray * SecArr = self.MainDataArr[XX];
            for (int i = 0; i<SecArr.count; i++) {
                BookChapterDetailsModel *model = SecArr[i];
                [_SelectList addObject:model];
            }
        }

        [self refreshPrice];
        [_buyBatchChapterBtn setEnabled:YES];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#FF544C");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    }
    
    [_myTableView reloadData];
}


- (void)loadNewData {
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
    if (bookRLMObj.needupDate) {
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"LSYBatchSubScribe 判断%@需要更新章节目录 即将进行网络请求",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",_BookMessageModel._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BookChapterListModel *model = json;
            if (model.success) {
                self.listModel = model;
                BookDBRLMObject * NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
                if (model.chapters != nil) {
                    self.MainDataArr = [[NSMutableArray alloc]init];
                    self.SelectZTList = [[NSMutableArray alloc]init];
                    self.SelectList = [[NSMutableArray alloc]init];
                    self.expansionList = [[NSMutableArray alloc]init];
                    
                    self.chapters = model.chapters;
                    NSUInteger sections = ceil(self.chapters.count/10.0);
                    for (int index = 0; index < sections; index++) {
                        if (index==sections-1) {
                            NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                            NSUInteger ALL = self.chapters.count - 10*index ;
                            for (int i = 0; i<ALL; i++) {
                                [SeArr addObject:self.chapters[i+index*10]];
                            }
                            [self.MainDataArr addObject:SeArr];
                        }else{
                            NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                            for (int i = 0; i<10; i++) {
                                [SeArr addObject:self.chapters[i+index*10]];
                            }
                            [self.MainDataArr addObject:SeArr];
                        }
                    }
                    
                    BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
                    if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
                        //未看过
                        self.rightBtn.selected = NO;
                        [self rightBtnClick:self.rightBtn];
                        [self.myTableView reloadData];
                    }else{
                        //看过
                        //获取阅读记录的章节id
                        if (!readRecordModel.lastReadChaptersID) {
                            //为空
                            self.rightBtn.selected = NO;
                            [self rightBtnClick:self.rightBtn];
                            [self.myTableView reloadData];
                        }else{
                            int aa  = 0;
                            int XZide  = 0;
                            for (int i = 0; i<model.chapters.count; i++) {
                                BookChapterDetailsModel *EVEModel = model.chapters[i];
                                if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                                    aa = 1;
                                    XZide = i/10;
                                    [self.expansionList addObject:[NSString stringWithFormat:@"%d",i/10]];
                                }
                                if (aa == 1) {
                                    if ([self.SelectZTList containsObject:[NSString stringWithFormat:@"%d",i/10]]) {
                                        
                                    }else{
                                        [self.SelectZTList addObject:[NSString stringWithFormat:@"%d",i/10]];
                                    }
                                    if ([self.SelectZTList containsObject:[NSString stringWithFormat:@"%d",XZide]]) {
                                        [self.SelectZTList removeObject:[NSString stringWithFormat:@"%d",XZide]];
                                    }
                                    [self.SelectList addObject:EVEModel];
                                }
                            }
                            [self.myTableView reloadData];
                            [self.myTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:XZide] animated:YES
                                  scrollPosition:UITableViewScrollPositionMiddle];
                        }
                    }

                    [self refreshPrice];
                    [self.myTableView reloadData];
                    
                    [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
                    for (BookChapterDetailsModel *chapterDetailsModel in model.chapters) {
                        BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                        
                        bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                        bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.BookMessageModel._id];
                        bookRLMModel.author = [NSString stringWithFormat:@"%@",self.BookMessageModel.author];
                        bookRLMModel.chaptersName = chapterDetailsModel.title;
                        bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                        bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                        bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                        bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                        bookRLMModel.price = [chapterDetailsModel.price intValue];
                        bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                        bookRLMModel.type = chapterDetailsModel.type;
                        [bookRLMModel joinChapterMessage];
                    }
                    NSLog(@"更新章节目录完毕");
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.lastSubscribe = model.lastSubscribe;
                        NBRLMObj.needupDate = NO;
                    }];
                }

                if ([model.ZJauto intValue] == 0) {
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.AutoOpen = NO;
                    }];
                }else{
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.AutoOpen = YES;
                    }];
                }
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
        }];
    }else{
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"LSYBatchSubScribe 判断%@需要不更新章节目录 读取数据库",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
        if (results.count == 0) {
            {
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",_BookMessageModel._id]} success:^(id  _Nonnull json) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    BookChapterListModel *model = json;
                    if (model.success) {
                        self.listModel = model;
                        BookDBRLMObject * NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
                        if (model.chapters != nil) {
                            self.MainDataArr = [[NSMutableArray alloc]init];
                            self.SelectZTList = [[NSMutableArray alloc]init];
                            self.SelectList = [[NSMutableArray alloc]init];
                            self.expansionList = [[NSMutableArray alloc]init];
                            
                            self.chapters = model.chapters;
                            NSUInteger sections = ceil(self.chapters.count/10.0);
                            for (int index = 0; index < sections; index++) {
                                if (index==sections-1) {
                                    NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                                    NSUInteger ALL = self.chapters.count - 10*index ;
                                    for (int i = 0; i<ALL; i++) {
                                        [SeArr addObject:self.chapters[i+index*10]];
                                    }
                                    [self.MainDataArr addObject:SeArr];
                                }else{
                                    NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                                    for (int i = 0; i<10; i++) {
                                        [SeArr addObject:self.chapters[i+index*10]];
                                    }
                                    [self.MainDataArr addObject:SeArr];
                                }
                            }
                            
                            BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
                            if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
                                //未看过
                                self.rightBtn.selected = NO;
                                [self rightBtnClick:self.rightBtn];
                                [self.myTableView reloadData];
                            }else{
                                //看过
                                //获取阅读记录的章节id
                                if (!readRecordModel.lastReadChaptersID) {
                                    //为空
                                    self.rightBtn.selected = NO;
                                    [self rightBtnClick:self.rightBtn];
                                    [self.myTableView reloadData];
                                }else{
                                    int aa  = 0;
                                    int XZide  = 0;
                                    for (int i = 0; i<model.chapters.count; i++) {
                                        BookChapterDetailsModel *EVEModel = model.chapters[i];
                                        if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                                            aa = 1;
                                            XZide = i/10;
                                            [self.expansionList addObject:[NSString stringWithFormat:@"%d",i/10]];
                                        }
                                        if (aa == 1) {
                                            if ([self.SelectZTList containsObject:[NSString stringWithFormat:@"%d",i/10]]) {
                                                
                                            }else{
                                                [self.SelectZTList addObject:[NSString stringWithFormat:@"%d",i/10]];
                                            }
                                            if ([self.SelectZTList containsObject:[NSString stringWithFormat:@"%d",XZide]]) {
                                                [self.SelectZTList removeObject:[NSString stringWithFormat:@"%d",XZide]];
                                            }
                                            [self.SelectList addObject:EVEModel];
                                        }
                                    }
                                    [self.myTableView reloadData];
                                    [self.myTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:XZide] animated:YES
                                          scrollPosition:UITableViewScrollPositionMiddle];
                                }
                            }
                            
                            [self refreshPrice];
                            [self.myTableView reloadData];
                            [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
                            for (BookChapterDetailsModel *chapterDetailsModel in model.chapters) {
                                BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                                
                                bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                                bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.BookMessageModel._id];
                                bookRLMModel.author = [NSString stringWithFormat:@"%@",self.BookMessageModel.author];
                                bookRLMModel.chaptersName = chapterDetailsModel.title;
                                bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                                bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                                bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                                bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                                bookRLMModel.price = [chapterDetailsModel.price intValue];
                                bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                                bookRLMModel.type = chapterDetailsModel.type;
                                [bookRLMModel joinChapterMessage];
                            }
                            NSLog(@"更新章节目录完毕");
                            [NBRLMObj updateBookMessage:^{
                                NBRLMObj.lastSubscribe = model.lastSubscribe;
                                NBRLMObj.needupDate = NO;
                            }];
                        }
                        
                        if ([model.ZJauto intValue] == 0) {
                            [NBRLMObj updateBookMessage:^{
                                NBRLMObj.AutoOpen = NO;
                            }];
                        }else{
                            [NBRLMObj updateBookMessage:^{
                                NBRLMObj.AutoOpen = YES;
                            }];
                        }
                    } else {
                        [MBProgressHUD an_showMessage:model.msg toView:self.view];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_hideHudForView:self.view];
                }];
            }
            return;
        }
        
        NSMutableArray * hahaarr = [[NSMutableArray alloc]init];
        for (BookChapterDBRLMObject *bookChapterRLMObj in results) {
            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
            [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
            [hahaarr addObject:model];
        }
        _chapters = hahaarr;
        
        self.MainDataArr = [[NSMutableArray alloc]init];
        self.SelectZTList = [[NSMutableArray alloc]init];
        self.SelectList = [[NSMutableArray alloc]init];
        self.expansionList = [[NSMutableArray alloc]init];
        
        NSUInteger sections = ceil(self.chapters.count/10.0);
        for (int index = 0; index < sections; index++) {
            if (index==sections-1) {
                NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                NSUInteger ALL = self.chapters.count - 10*index ;
                for (int i = 0; i<ALL; i++) {
                    [SeArr addObject:self.chapters[i+index*10]];
                }
                [self.MainDataArr addObject:SeArr];
            }else{
                NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                for (int i = 0; i<10; i++) {
                    [SeArr addObject:self.chapters[i+index*10]];
                }
                [self.MainDataArr addObject:SeArr];
            }
        }
        
        BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
        if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
            //未看过
            self.rightBtn.selected = NO;
            [self rightBtnClick:self.rightBtn];
            [self.myTableView reloadData];
        }else{
            //看过
            //获取阅读记录的章节id
            if (!readRecordModel.lastReadChaptersID) {
                //为空
                self.rightBtn.selected = NO;
                [self rightBtnClick:self.rightBtn];
                [self.myTableView reloadData];
            }else{
                int aa  = 0;
                int XZide  = 0;
                for (int i = 0; i<self.chapters.count; i++) {
                    BookChapterDetailsModel *EVEModel = self.chapters[i];
                    if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                        aa = 1;
                        XZide = i/10;
                        [self.expansionList addObject:[NSString stringWithFormat:@"%d",i/10]];
                    }
                    if (aa == 1) {
                        if ([self.SelectZTList containsObject:[NSString stringWithFormat:@"%d",i/10]]) {
                            
                        }else{
                            [self.SelectZTList addObject:[NSString stringWithFormat:@"%d",i/10]];
                        }
                        if ([self.SelectZTList containsObject:[NSString stringWithFormat:@"%d",XZide]]) {
                            [self.SelectZTList removeObject:[NSString stringWithFormat:@"%d",XZide]];
                        }
                        [self.SelectList addObject:EVEModel];
                    }
                }
                [self.myTableView reloadData];
                [self.myTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:XZide] animated:YES
                      scrollPosition:UITableViewScrollPositionMiddle];
            }
        }
        [self refreshPrice];
        [self.myTableView reloadData];
    }
}

- (void)UpdateChanerList{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",_BookMessageModel._id]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        BookChapterListModel *model = json;
        if (model.success) {
            self.listModel = model;
            if (model.chapters != nil) {
                self.MainDataArr = [[NSMutableArray alloc]init];
                self.SelectZTList = [[NSMutableArray alloc]init];
                self.SelectList = [[NSMutableArray alloc]init];
                self.expansionList = [[NSMutableArray alloc]init];
                
                self.chapters = model.chapters;
                NSUInteger sections = ceil(self.chapters.count/10.0);
                for (int index = 0; index < sections; index++) {
                    if (index==sections-1) {
                        NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                        NSUInteger ALL = self.chapters.count - 10*index ;
                        for (int i = 0; i<ALL; i++) {
                            [SeArr addObject:self.chapters[i+index*10]];
                        }
                        [self.MainDataArr addObject:SeArr];
                    }else{
                        NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                        for (int i = 0; i<10; i++) {
                            [SeArr addObject:self.chapters[i+index*10]];
                        }
                        [self.MainDataArr addObject:SeArr];
                    }
                }
                
                [self.myTableView reloadData];
                [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
                
                for (BookChapterDetailsModel *chapterDetailsModel in model.chapters) {
                    BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                    
                    bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                    bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.BookMessageModel._id];
                    bookRLMModel.author = [NSString stringWithFormat:@"%@",self.BookMessageModel.author];
                    bookRLMModel.chaptersName = chapterDetailsModel.title;
                    bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                    bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                    bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                    bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                    bookRLMModel.price = [chapterDetailsModel.price intValue];
                    bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                    bookRLMModel.type = chapterDetailsModel.type;
                    [bookRLMModel joinChapterMessage];
                }
            }
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

- (void)initData{
    [self loadNewData];
}

- (void)setupUI{
    
    _myTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, screenHeight - NavigationHeight - 211) style:UITableViewStylePlain];
    _myTableView.delegate = self;
    _myTableView.dataSource = self;
    _myTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _myTableView.tableFooterView = [UIView new];
    _myTableView.backgroundColor = HexStringColor(@"#F8F8F8");
    [self.view addSubview:_myTableView];
    
    {
        
        UIView *bottomView = [[UIView alloc] init];
        bottomView.frame = CGRectMake(0,screenHeight - NavigationHeight - 211,screenWidth,211);
        bottomView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.15].CGColor;
        bottomView.layer.shadowOffset = CGSizeMake(0,2);
        bottomView.layer.shadowOpacity = 1;
        bottomView.layer.shadowRadius = 14;
        [self.view addSubview:bottomView];

        _selectedChapters = [[UILabel alloc] init];
        _selectedChapters.frame = CGRectMake(18,16,screenWidth - 100,20);
        _selectedChapters.font = kFont(14);
        _selectedChapters.textColor = HexStringColor(@"#333333");
        _selectedChapters.text = [NSString stringWithFormat:@"%@: 0%@",Localized(@"选中", nil),Localized(@"个章节", nil)];
        [bottomView addSubview:_selectedChapters];
        
        _priceLabel = [[UILabel alloc] init];
        _priceLabel.frame = CGRectMake(18,44,screenWidth - 100,20);
        _priceLabel.font = kFont(14);
        _priceLabel.textColor = HexStringColor(@"#333333");
        _priceLabel.text = @"总计：0星空币";//[NSString stringWithFormat:@"总计 %@ 星空币",[UserModel sharedUserModel].money];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:@"总计：0星空币"];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4,1)];
        _priceLabel.attributedText = Availatt;
        [bottomView addSubview:_priceLabel];
        
        _downloadLabel = [[UILabel alloc] init];
        _downloadLabel.frame = CGRectMake(18,66,screenWidth,20);
        _downloadLabel.text = [NSString stringWithFormat:@"(全部订阅享受%@折优惠！)",[UserModel sharedUserModel].discount];
        _downloadLabel.textAlignment = 0;
        _downloadLabel.font = kFont(14);
        _downloadLabel.textColor = HexStringColor(@"#FF544C");
        [bottomView addSubview:_downloadLabel];
        
        _YHJLab = [[UILabel alloc]init];
        _YHJLab.text = Localized(@"不使用订阅券",nil);
        _YHJLab.font = kFont(14);
        _YHJLab.textColor = HexStringColor(@"#333333");
        _YHJLab.textAlignment = 2;
        [bottomView addSubview:_YHJLab];
        [self.YHJLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(bottomView).offset(-38);
            make.top.equalTo(bottomView).offset(44);
            make.height.equalTo(20);
        }];
        
        UIImageView * BRimgView = [[UIImageView alloc]init];
        BRimgView.image = [UIImage imageNamed:@"DingYue_icon_Right20"];
        [bottomView addSubview:BRimgView];
        [BRimgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(_YHJLab.mas_right).offset(2);
            make.top.equalTo(_YHJLab).offset(1);
            make.width.equalTo(18);
            make.height.equalTo(18);
        }];
        
        UIButton * OpenYHJBtn = [[UIButton alloc]init];
        OpenYHJBtn.frame = CGRectMake(screenWidth-200, 44, 200, 20);
        [OpenYHJBtn addTarget:self action:@selector(ClickOpenYHJ) forControlEvents:UIControlEventTouchUpInside];
        [bottomView addSubview:OpenYHJBtn];

        _myBalanceLabel = [[UILabel alloc] init];
        _myBalanceLabel.frame = CGRectMake(18,94,screenWidth - 150,20);
        _myBalanceLabel.font = kFont(14);
        _myBalanceLabel.textColor = HexStringColor(@"#333333");
        _myBalanceLabel.text = @"余额: 0星空币";
        _myBalanceLabel.text = [NSString stringWithFormat:@"余额: %@星空币",[UserModel sharedUserModel].money];
        [bottomView addSubview:_myBalanceLabel];
        
        _gotoChargeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _gotoChargeBtn.frame = CGRectMake(screenWidth - 18 - 60, 84, 60, 40);
        [_gotoChargeBtn setTitle:Localized(@"去充值", nil) forState:0];
        [_gotoChargeBtn setTitleColor:UIColorFromRGB(0xFF544C) forState:0];
        _gotoChargeBtn.titleLabel.font = kFont(14);
        _gotoChargeBtn.tag = 0;
        [_gotoChargeBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        _gotoChargeBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
        [bottomView addSubview:_gotoChargeBtn];
        
        UIView *XZLBBGView = [[UIView alloc]init];
        XZLBBGView.frame = CGRectMake(18, 143, screenWidth-18-198-18-7, 34);
        XZLBBGView.backgroundColor = [UIColor whiteColor];
        [bottomView addSubview:XZLBBGView];
        
        UILabel * XZLBLab = [[UILabel alloc]init];
        XZLBLab.frame = CGRectMake(18, 143, screenWidth-18-198-18-7, 34);
        XZLBLab.text = Localized(@"下载列表", nil);
        XZLBLab.font = BoldFont(16);
        XZLBLab.textColor = HexStringColor(@"#333333");
        XZLBLab.textAlignment = 1;
        [bottomView addSubview:XZLBLab];
        [XZLBLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(XZLBBGView);
            make.top.equalTo(XZLBBGView);
            make.height.equalTo(34);
        }];
        
        _downloadNumberLabel = [[UILabel alloc]init];
        _downloadNumberLabel.backgroundColor = HexStringColor(@"#FF544C");
        _downloadNumberLabel.textColor = [UIColor whiteColor];
        _downloadNumberLabel.layer.cornerRadius = 7.5;
        _downloadNumberLabel.layer.masksToBounds = YES;
        _downloadNumberLabel.font = kFont(12);
        [bottomView addSubview:_downloadNumberLabel];
        [_downloadNumberLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(XZLBLab.mas_right).offset(-5);
            make.top.equalTo(XZLBLab).offset(1);
            make.width.equalTo(22);
            make.height.equalTo(15);
        }];
        
        _downloadNumberLabel.hidden = YES;
        
        UIButton * ClickXZZXBtn = [[UIButton alloc]init];
        ClickXZZXBtn.frame = CGRectMake(18, 143, screenWidth-18-198-18-7, 34);
        ClickXZZXBtn.backgroundColor = [UIColor clearColor];
        [ClickXZZXBtn addTarget:self action:@selector(GoDowloadCenterClick) forControlEvents:UIControlEventTouchUpInside];
        [bottomView addSubview:ClickXZZXBtn];
        
        _buyBatchChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _buyBatchChapterBtn.frame = CGRectMake(screenWidth-18-198, 143, 198, 34);
        _buyBatchChapterBtn.layer.cornerRadius = 17;
        _buyBatchChapterBtn.clipsToBounds = YES;
        [_buyBatchChapterBtn setEnabled:NO];
        _buyBatchChapterBtn.backgroundColor = UIColorFromRGB(0xCCCCCC);
        [_buyBatchChapterBtn setTitleColor:UIColor.whiteColor forState:0];
        [_buyBatchChapterBtn setTitle:@"订阅并下载音频" forState:0];
        _buyBatchChapterBtn.titleLabel.font = BoldFont(18);
        _buyBatchChapterBtn.tag = 2;
        [_buyBatchChapterBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [bottomView addSubview:_buyBatchChapterBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            bottomView.layer.backgroundColor = [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:1.0].CGColor;
            bottomView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.1500].CGColor;
            _selectedChapters.textColor = HexStringColor(@"#FFFFFF");
            _priceLabel.textColor = HexStringColor(@"#FFFFFF");
            _YHJLab.textColor = HexStringColor(@"#FFFFFF");
            _myBalanceLabel.textColor = HexStringColor(@"#FFFFFF");
            XZLBBGView.backgroundColor = HexStringColor(@"#1F1F1F");
            XZLBLab.textColor = HexStringColor(@"#FFFFFF");
            _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#5B5B5B");
            [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
        }
    }

}

- (void)btnClick:(UIButton *)sender{
    switch (sender.tag) {
        case 0:
        {
            RechargeViewController *rechargeVc = [[RechargeViewController alloc] init];
            [self.navigationController pushViewController:rechargeVc animated:YES];
        }
            break;
        case 2:
        {//订阅并下载
            [self gotoBatchSubscribe];
        }
            break;
        case 3:
        {//订阅并下载
            [sender setSelected: !sender.isSelected];
            if (sender.isSelected) {
                _downloadLabel.textColor = UIColorFromRGB(0x5194EF);
            }else{
                _downloadLabel.textColor = UIColorFromRGB(0x9a9a9a);
            }
        }
            break;
        default:
            break;
    }
}

- (void)refreshPrice{
    
    NSInteger totalPrice = 0;
    NSMutableArray *chaptersss = [[NSMutableArray alloc]init];
    for (int index = 0; index < _SelectList.count; index++) {
        BookChapterDetailsModel *chapterDetailsModel = _SelectList[index];
        if (chapterDetailsModel.isvip) {
            totalPrice += chapterDetailsModel.price.integerValue;
            [chaptersss addObject:chapterDetailsModel.chapterid];
        }
    }
    
    _priceLabel.text = [NSString stringWithFormat:@"总计：%ld星空币",(long)totalPrice];

    if (self.MainDataArr.count == self.SelectZTList.count||_rightBtn.selected) {
        NSInteger DAZEPrice = totalPrice*[[UserModel sharedUserModel].discount intValue]/100.0;
        
        if (![self.YHJId isEqualToString:@"WXZ"]) {
            DAZEPrice = totalPrice*[self.YHJZKStr intValue]/100.0;
        }else{
            DAZEPrice = totalPrice*[[UserModel sharedUserModel].discount intValue]/100.0;
        }
        
        NSString * ShowStr = [NSString stringWithFormat:@"总计：%ld星空币 %ld",(long)DAZEPrice,(long)totalPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
        
        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];
        
        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
        [Availatt addAttribute:NSStrikethroughColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
        
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];
        
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
        
        _priceLabel.attributedText = Availatt;
    }else{
        if (![self.YHJId isEqualToString:@"WXZ"]) {
            NSInteger DAZEPrice = totalPrice*[self.YHJZKStr intValue]/100.0;
            NSString * ShowStr = [NSString stringWithFormat:@"总计：%ld星空币 %ld",(long)DAZEPrice,(long)totalPrice];
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
            
            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];
            //设置删除线和删除线颜色 NSStrikethroughColorAttributeName
            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            [Availatt addAttribute:NSStrikethroughColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];
            
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            
            _priceLabel.attributedText = Availatt;
        }else{
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"总计：%ld 星空币",(long)totalPrice]];
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            _priceLabel.attributedText = Availatt;
        }
    }

    _selectedChapters.text = [NSString stringWithFormat:@"选中: %lu个章节",(unsigned long)chaptersss.count];;

    _ids = [chaptersss componentsJoinedByString:@","];
    
    if (_SelectList.count > 0) {
        [_buyBatchChapterBtn setEnabled:YES];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#FF544C");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
        if (totalPrice>0) {
            [_buyBatchChapterBtn setTitle:@"订阅并下载音频" forState:0];
        }else{
            [_buyBatchChapterBtn setTitle:@"下载音频" forState:0];
        }
    }else{
        [_buyBatchChapterBtn setEnabled:NO];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#5B5B5B");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    }
}
//获取整个组的总价
-(NSInteger)getSumPriceForTenChapter:(int)section{
    NSUInteger sections = ceil(_chapters.count/10.0);
    NSInteger totalPrice = 0;
    if (section < (sections - 1)) {
        for (int indexy = section * 10; indexy < (section + 1) * 10; indexy++) {
            BookChapterDetailsModel *model = self.chapters[indexy];
            if (model.isvip) {
                totalPrice += model.price.integerValue;
            }
        }
    }else{
        for (int indexy = section * 10; indexy < (section * 10 + (_chapters.count%10)); indexy++) {
            BookChapterDetailsModel *model = self.chapters[indexy];
            if (model.isvip) {
                totalPrice += model.price.integerValue;
            }
        }
    }
    return totalPrice;
}

- (void)GoDowloadCenterClick{
    [self maskBtnDidClick];
    ListenMyDownloadViewController *vc = [[ListenMyDownloadViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

//- (void)DowClick{
//    NSArray * NewArr = self.DownloadTableAry;
//    for (int i = 0; i<NewArr.count; i++) {
//        BookChapterDetailsModel * TabMod = NewArr[i];
//        NSString * NewT = [NSString stringWithFormat:@"%@ %@",self.bookDetaModel.title,TabMod.title];
//        [GKWYMusicTool downloadMusicWithCharpterId:TabMod.chapterid AndBookid:self.bookDetaModel._id AndPer:self.currentPerId AndTitle:NewT];
//    }
//    self.DownloadTableAry = [[NSMutableArray alloc]init];
//    [_PopDowloadBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
//    _PopDowloadBtn.backgroundColor = HexStringColor(@"#F2F2F2");
//    [_PopDowloadBtn setTitle:Localized(@"下载", nil) forState:UIControlStateNormal];
//    [self.MainTableView reloadData];
//}


#pragma mark -批量订阅并下载
-(void)gotoBatchSubscribe{
    NSMutableArray *chaptersss = [[NSMutableArray alloc]init];
    for (int index = 0; index < _SelectList.count; index++) {
        BookChapterDetailsModel *chapterDetailsModel = _SelectList[index];
        [chaptersss addObject:chapterDetailsModel.chapterid];
    }
    if (chaptersss.count == 0) {
        return;
    }
    if (_ids.length == 0) {
        for (int index = 0; index < self.SelectList.count; index++) {
            BookChapterDetailsModel *chapterDetailsModel = self.SelectList[index];
            NSString * NewT = [NSString stringWithFormat:@"%@ %@",self.BookMessageModel.title,chapterDetailsModel.title];
            [GKWYMusicTool downloadMusicWithCharpterId:chapterDetailsModel.chapterid AndBookid:self.BookMessageModel._id AndPer:self.currentPerId AndTitle:NewT];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.myTableView reloadData];
            });
        }
    }else{
        NSMutableDictionary *params = [NSMutableDictionary dictionaryWithCapacity:0];
        [params setValue:_BookMessageModel._id forKey:@"_id"];
        [params setValue:_ids forKey:@"cids"];

        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools bookBatchSubscribeWithUrl:@"subscribe/batch/" withParams:params Success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            LSYSubscribeModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:model.result toView:nil];
                for (int index = 0; index < self.SelectList.count; index++) {
                    BookChapterDetailsModel *chapterDetailsModel = self.SelectList[index];
                    BookChapterDBRLMObject *bookRLMModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:self.BookMessageModel._id AndChapterID:chapterDetailsModel.chapterid];
                    
                    [bookRLMModel updateChapterMessage:^{
                        bookRLMModel.isUnlock = @"1";
                    }];
                    
                    NSString * NewT = [NSString stringWithFormat:@"%@ %@",self.BookMessageModel.title,chapterDetailsModel.title];
                    [GKWYMusicTool downloadMusicWithCharpterId:chapterDetailsModel.chapterid AndBookid:self.BookMessageModel._id AndPer:self.currentPerId AndTitle:NewT];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self.myTableView reloadData];
                    });
                }
                
            }else{
                [MBProgressHUD an_showMessage:model.msg toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
        }];
    }
}

#pragma mark - GKDownloadManagerDelegate
- (void)gkDownloadManager:(GKDownloadManager *)downloadManager downloadModel:(GKDownloadModel *)downloadModel stateChanged:(GKDownloadManagerState)state {
    if ([self.BookMessageModel._id isEqualToString:downloadModel.fileBookId]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.myTableView reloadData];
        });
    }
}

- (void)gkDownloadManager:(GKDownloadManager *)downloadManager downloadModel:(GKDownloadModel *)downloadModel totalSize:(NSInteger)totalSize downloadSize:(NSInteger)downloadSize progress:(float)progress{
//    if ([self.BookMessageModel._id isEqualToString:downloadModel.fileBookId]) {
//        dispatch_async(dispatch_get_main_queue(), ^{
//            [self.myTableView reloadData];
//        });
//    }
}


#pragma mark - UITableViewdelegate & datasource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.MainDataArr.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([_expansionList containsObject:[NSString stringWithFormat:@"%ld",(long)section]]) {
        NSArray * SecArr = self.MainDataArr[section];
        return SecArr.count+1;
    }else{
        return 1;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSArray * SecArr = self.MainDataArr[indexPath.section];
    if (indexPath.row == 0) {
        BatchChapterHeaderTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([BatchChapterHeaderTableViewCell class])];
        if (!cell) {
            cell = [[BatchChapterHeaderTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass([BatchChapterHeaderTableViewCell class])];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        cell.RightSelectBtn.tag = indexPath.section;
        [cell.RightSelectBtn addTarget:self action:@selector(checkBtnClick:) forControlEvents:UIControlEventTouchUpInside];

        NSUInteger sections = ceil(_chapters.count/10.0);
        if (indexPath.section < (sections - 1)) {
            cell.titleLabel.text = [NSString stringWithFormat:@"%ld-%ld章",(unsigned long)(indexPath.section * 10 + 1),(unsigned long)(indexPath.section * 10 + 10)];
        }else{
            cell.titleLabel.text = [NSString stringWithFormat:@"%ld-%lu章",(unsigned long)(indexPath.section * 10 + 1),(unsigned long)_chapters.count];
        }

        if (_rightBtn.isSelected) {
            [cell.RightSelectBtn setSelected:YES];
        }else{
            if ([_SelectZTList containsObject:[NSString stringWithFormat:@"%ld",(long)indexPath.section]]) {
                [cell.RightSelectBtn setSelected:YES];
            }else{
                [cell.RightSelectBtn setSelected:NO];
            }
        }
        cell.currentPerId = self.currentPerId;
        cell.BookMessageModel = self.BookMessageModel;
        cell.ListenBookArr = SecArr;
        if ([_expansionList containsObject:[NSString stringWithFormat:@"%ld",(long)indexPath.section]]) {
            [cell.expansionBtn setSelected:YES];
            cell.expansionImg.image = [UIImage imageNamed:@"dyjl_icon_more"];
        }else{
            [cell.expansionBtn setSelected:NO];
            cell.expansionImg.image = [UIImage imageNamed:@"dyjl_icon_more1"];
        }
        cell.expansionBtn.tag = indexPath.section;
        [cell.expansionBtn addTarget:self action:@selector(expansionBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }else{
        BookChapterDetailsModel *model = SecArr[indexPath.row - 1];
        
        BatchChapterTableViewCell *Ocell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([BatchChapterTableViewCell class])];
        if (!Ocell) {
            Ocell = [[BatchChapterTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass([BatchChapterTableViewCell class])];
            
            Ocell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        
        Ocell.RightSelectBtn.tag = indexPath.row+indexPath.section*100000;
        [Ocell.RightSelectBtn addTarget:self action:@selector(checkOneBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        Ocell.titleLabel.text = model.title;
        if (model.isvip) {
            Ocell.priceLabel.text = [NSString stringWithFormat:@"%@星空币",model.price];
        }else{
            if ([model.price intValue] == 0) {
                Ocell.priceLabel.text = @"免费";
            }else{
                Ocell.priceLabel.text = @"已订阅";
            }
        }
        if (_rightBtn.isSelected) {
            [Ocell.RightSelectBtn setSelected:YES];
        }else{
            if ([_SelectList containsObject:model]) {
                [Ocell.RightSelectBtn setSelected:YES];
            }else{
                [Ocell.RightSelectBtn setSelected:NO];
            }
        }
        Ocell.currentPerId = self.currentPerId;
        Ocell.BookMessageModel = self.BookMessageModel;
        Ocell.ListenBookChapterModel = model;
        return Ocell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 48;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    return [UIView new];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
//    NSDictionary *dict = self.dataMArray[indexPath.section];
//    BookModel *model = dict[kSectionData][indexPath.row];
//    [self goToBookDetailsWithID:model._id];
}
#pragma mark -展开的cell右边的点击事件
- (void)checkOneBtnClick:(UIButton *)sender{
    [sender setSelected: !sender.isSelected];
    
    long Numse = sender.tag/100000;
    long NumRow = sender.tag%100000;
    
    NSArray * SecArr = self.MainDataArr[Numse];
    if (SecArr.count>NumRow-1) {
        BookChapterDetailsModel *model = SecArr[NumRow-1];
        if (sender.selected) {
            [_SelectList addObject:model];
        }else{
            [_SelectList removeObject:model];
        }
    }
    
    int aa = 0;
    for (int i = 0; i<SecArr.count; i++) {
        BookChapterDetailsModel *model = SecArr[i];
        if ([_SelectList containsObject:model]) {
            aa = aa+1;
        }
    }
    if (aa == SecArr.count) {
        [_SelectZTList addObject:[NSString stringWithFormat:@"%ld",Numse]];
    }else{
        if ([_SelectZTList containsObject:[NSString stringWithFormat:@"%ld",Numse]]) {
            [_SelectZTList removeObject:[NSString stringWithFormat:@"%ld",Numse]];
        }
    }
    
    if (self.MainDataArr.count == self.SelectZTList.count) {
        _rightBtn.selected = YES;
    }else{
        _rightBtn.selected = NO;
    }
    
    [self refreshPrice];
}

#pragma mark -组头的cell右边的点击事件
- (void)checkBtnClick:(UIButton *)sender{
    
    [sender setSelected: !sender.isSelected];
    
    NSArray * SecArr = self.MainDataArr[sender.tag];
    if ([_SelectZTList containsObject:[NSString stringWithFormat:@"%ld",(long)sender.tag]]) {
        [_SelectZTList removeObject:[NSString stringWithFormat:@"%ld",(long)sender.tag]];

        for (int i = 0; i<SecArr.count; i++) {
            BookChapterDetailsModel *model = SecArr[i];
            if ([_SelectList containsObject:model]) {
                [_SelectList removeObject:model];
            }
        }
    }else{
        [_SelectZTList addObject:[NSString stringWithFormat:@"%ld",(long)sender.tag]];
        for (int i = 0; i<SecArr.count; i++) {
            BookChapterDetailsModel *model = SecArr[i];
            [_SelectList addObject:model];
        }
    }
    
    if (self.MainDataArr.count == self.SelectZTList.count) {
        _rightBtn.selected = YES;
    }else{
        _rightBtn.selected = NO;
    }
    
    
    [self refreshPrice];

    [UIView performWithoutAnimation:^{
        [self.myTableView reloadSections:[NSIndexSet indexSetWithIndex:sender.tag] withRowAnimation:UITableViewRowAnimationNone];
    }];
}
#pragma mark -组头的cell左边展开按钮
- (void)expansionBtnClick:(UIButton *)sender{
    
    [sender setSelected: !sender.isSelected];
    if ([_expansionList containsObject:[NSString stringWithFormat:@"%ld",(long)sender.tag]]) {
        [_expansionList removeObject:[NSString stringWithFormat:@"%ld",(long)sender.tag]];
    }else{
        [_expansionList addObject:[NSString stringWithFormat:@"%ld",(long)sender.tag]];
    }
    [UIView performWithoutAnimation:^{
        [self.myTableView reloadSections:[NSIndexSet indexSetWithIndex:sender.tag] withRowAnimation:UITableViewRowAnimationNone];
    }];
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [[NSMutableArray alloc]init];
    }
    return _MainDataArr;
}

- (NSMutableArray *)SelectZTList {
    if (!_SelectZTList) {
        _SelectZTList = [[NSMutableArray alloc]init];
    }
    return _SelectZTList;
}

- (NSMutableArray *)SelectList {
    if (!_SelectList) {
        _SelectList = [[NSMutableArray alloc]init];
    }
    return _SelectList;
}


- (void)ClickOpenYHJ{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.SureView];
    [self.SureView LoadTheData];
    self.maskBtn.alpha = 0.25;

    [UIView animateWithDuration:0.3 animations:^{
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight-367, LL_ScreenWidth, 367);
    } completion:^(BOOL finished) {
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight-367, LL_ScreenWidth, 367);
    }];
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

- (ChooseYHJView *)SureView {
    if (_SureView == nil) {
        _SureView = [[ChooseYHJView alloc] initWithFrame:CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367)];
        _SureView.delegate = self;
        _SureView.YHJType = @"DYJ";
    }
    return _SureView;
}

- (void)maskBtnDidClick {
    self.maskBtn.alpha = 0;
    [UIView animateWithDuration:0.3 animations:^{
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367);
    } completion:^(BOOL finished) {
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367);
    }];
}

-(void)YHJCloseBtnClick{
    [self maskBtnDidClick];
}

-(void)YHJGoYHZXBtnClick{
    [self maskBtnDidClick];
    MemberCenterViewController *VC = [[MemberCenterViewController alloc]init];
    VC.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:VC animated:YES];
}

-(void)YHJConfirmBtnClickWithDic:(NSDictionary *)dic{
    [self maskBtnDidClick];
    if (dic == nil) {
        _YHJLab.text = Localized(@"不使用订阅券",nil);
        self.YHJId = @"WXZ";
        _downloadLabel.textColor = HexStringColor(@"#FF544C");
    }else{
        NSString *costStr = [NSString stringWithFormat:@"%@折订阅券",dic[@"discount"]];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(0, costMAttributedStr.length-4)];
        self.YHJLab.attributedText = costMAttributedStr;
        
        self.YHJId = [NSString stringWithFormat:@"%@",dic[@"id"]];
        self.YHJZKStr = [NSString stringWithFormat:@"%@",dic[@"discount"]];
        _downloadLabel.textColor = HexStringColor(@"#ABABAB");
    }
    [self refreshPrice];
}
@end
