//
//  BookDirectoryListViewController.m
//  DLXK
//
//  Created by dlxk on 2021/6/15.
//

#import "BookDirectoryListViewController.h"
#import "BookChapterListModel.h"
#import "CatalogsListTableViewCell.h"
#import "ZYHBookReadViewController.h"
#import "BookReadRecordDBRLMObject.h"
@interface BookDirectoryListViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UILabel *MLLab;
@property (nonatomic, strong) UILabel *ZXLab;
@property (nonatomic, strong) UIImageView *ZXDXImgView;

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, strong) NSMutableArray *AMLDataArr;

@property (nonatomic, strong) BookChapterListModel *listModel;
@property (nonatomic, assign) BOOL descSorted;
@end

@implementation BookDirectoryListViewController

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
        _MLLab.textColor = HexStringColor(@"#6B6B6B");
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX_Dark"];
        _ZXLab.textColor = HexStringColor(@"#FFFFFF");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        [self.MainTableView reloadData];
    }else{
        self.view.backgroundColor = [UIColor whiteColor];
        _MLLab.textColor = HexStringColor(@"#A3A3A3");
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX"];
        _ZXLab.textColor = HexStringColor(@"#333333");
        self.MainTableView.backgroundColor = HexStringColor(@"#F9F9F9");
        [self.MainTableView reloadData];
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = _BookMessageModel.title;
    
    self.view.backgroundColor = [UIColor whiteColor];
    
    _AMLDataArr = [[NSMutableArray alloc]init];
    
    _descSorted = NO;
    [self BuildUI];
    [self loadNewData];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    
    // Do any additional setup after loading the view.
}

- (void)BuildUI{
    _MLLab = [[UILabel alloc] init];
    _MLLab.font = kFont(14);
    _MLLab.textColor = HexStringColor(@"#A3A3A3");
    _MLLab.frame = CGRectMake(18, 20, screenWidth - 16 - 76, 25);
    [self.view addSubview:_MLLab];
    
    _ZXDXImgView = [[UIImageView alloc]init];
    _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX"];
    _ZXDXImgView.frame = CGRectMake(screenWidth-36, 24, 18, 18);
    [self.view addSubview:_ZXDXImgView];
    
    _ZXLab = [[UILabel alloc] init];
    _ZXLab.font = kFont(14);
    _ZXLab.textColor = HexStringColor(@"#333333");
    _ZXLab.frame = CGRectMake(screenWidth-138, 23, 100, 20);
    _ZXLab.textAlignment = 2;
    _ZXLab.text = Localized(@"MLdaoxuTitle", nil);
    [self.view addSubview:_ZXLab];
    
    UIButton * ClickBtn = [[UIButton alloc]init];
    ClickBtn.frame = CGRectMake(screenWidth-76 , 0, 76, 57);
    [ClickBtn addTarget:self action:@selector(clickSort) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:ClickBtn];
    
    UIView * LineView = [[UIView alloc]init];
    LineView.frame = CGRectMake(0, 57, screenWidth, 1);
    LineView.backgroundColor = HexStringColor(@"#F5F5F5");
    [self.view addSubview:LineView];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 58, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight - 58) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F9F9F9");
    [self.view addSubview:self.MainTableView];

    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    

    [self.MainTableView registerNib:[UINib nibWithNibName:NSStringFromClass([CatalogsListTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([CatalogsListTableViewCell class])];

    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        _MLLab.textColor = HexStringColor(@"#6B6B6B");
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX_Dark"];
        _ZXLab.textColor = HexStringColor(@"#FFFFFF");
        LineView.backgroundColor = HexStringColor(@"#313131");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }

}

- (void)loadNewData {
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
    if (bookRLMObj.needupDate) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        NSLog(@"更新章节目录");
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"BookDirectoryList 判断%@需要更新章节目录 即将进行网络请求",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",_BookMessageModel._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BookChapterListModel *model = json;
            if (model.success) {
                self.listModel = model;
                BookDBRLMObject * NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id]];
                if (model.chapters != nil) {
                    [self.MainDataArr removeAllObjects];
                    
                    NSMutableArray * AllMArr = [[NSMutableArray alloc]initWithArray:model.chapters];
                    _AMLDataArr = [[NSMutableArray alloc]initWithArray:model.chapters];
                    while (AllMArr.count>0) {
                        NSMutableArray * MLAr = [[NSMutableArray alloc]initWithArray:AllMArr];
                        NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                        NSString * ZJM = @"";
                        for (int i = 0; i<MLAr.count; i++) {
                            BookChapterDetailsModel *EVEModel = MLAr[i];
                            if ([EVEModel.type isEqualToString:@"1"]) {
                                if (i != 0) {
                                    break;
                                }else{
                                    ZJM = EVEModel.title;
                                    [AllMArr removeObject:EVEModel];
                                }
                            }else{
                                [SeArr addObject:EVEModel];
                                [AllMArr removeObject:EVEModel];
                            }
                        }
                        NSDictionary * dic = @{@"Title":ZJM,@"data":SeArr};
                        [self.MainDataArr addObject:dic];
                    }
                    [self.MainTableView reloadData];
                    
                    
                    BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
                    if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
                        //未看过
                    }else{
                        //看过
                        //获取阅读记录的章节id
                        if (!readRecordModel.lastReadChaptersID) {
                            //为空
                        }else{
                            int aa  = 0;
                            int XZide  = 0;
                            for (int i = 0; i<self.MainDataArr.count; i++) {
                                NSDictionary *Maindic = self.MainDataArr[i];
                                NSArray * SecArr = Maindic[@"data"];
                                for (int index = 0; index < SecArr.count; index++) {
                                    BookChapterDetailsModel *EVEModel = SecArr[index];
                                    if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                                        aa = i;
                                        XZide = index;
                                        [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:XZide inSection:i]
                                        animated:YES
                                          scrollPosition:UITableViewScrollPositionMiddle];
                                    }
                                }
                            }
                        }
                    }
                    
                    
                    
                    NSString *costStr = [NSString stringWithFormat:@"%@%lu章",Localized(@"MLNumTitle", nil), (unsigned long)model.chapters.count];
                    NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
                    [costMAttributedStr addAttribute:NSFontAttributeName value:BoldFont(18) range:NSMakeRange(0, 2)];
                    
                    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                        [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, 2)];
                    }else{
                        [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x333333) range:NSMakeRange(0, 2)];
                    }
                    self.MLLab.attributedText = costMAttributedStr;
                    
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
                    NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
                    NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
                    
                    NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                    NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                    [LogDic setValue:[NSString stringWithFormat:@"BookDirectoryList 更新章节目录完毕 将%@需要更新设置为No",bookRLMObj.bookName] forKey:NowtimeStr];
                    
                    NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
                    [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    [HttpTools LogGatherWithParams];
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
        [LogDic setValue:[NSString stringWithFormat:@"BookDirectoryList 判断%@需要不更新章节目录 读取数据库",bookRLMObj.bookName] forKey:NowtimeStr];
        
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
                        
                        if (model.chapters != nil) {
                            [self.MainDataArr removeAllObjects];
                            
                            NSMutableArray * AllMArr = [[NSMutableArray alloc]initWithArray:model.chapters];
                            _AMLDataArr = [[NSMutableArray alloc]initWithArray:model.chapters];
                            while (AllMArr.count>0) {
                                NSMutableArray * MLAr = [[NSMutableArray alloc]initWithArray:AllMArr];
                                NSMutableArray * SeArr = [[NSMutableArray alloc]init];
                                NSString * ZJM = @"";
                                for (int i = 0; i<MLAr.count; i++) {
                                    BookChapterDetailsModel *EVEModel = MLAr[i];
                                    if ([EVEModel.type isEqualToString:@"1"]) {
                                        if (i != 0) {
                                            break;
                                        }else{
                                            ZJM = EVEModel.title;
                                            [AllMArr removeObject:EVEModel];
                                        }
                                    }else{
                                        [SeArr addObject:EVEModel];
                                        [AllMArr removeObject:EVEModel];
                                    }
                                }
                                NSDictionary * dic = @{@"Title":ZJM,@"data":SeArr};
                                [self.MainDataArr addObject:dic];
                            }
                            [self.MainTableView reloadData];
                            
                            
                            BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
                            if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
                                //未看过
                            }else{
                                //看过
                                //获取阅读记录的章节id
                                if (!readRecordModel.lastReadChaptersID) {
                                    //为空
                                }else{
                                    int aa  = 0;
                                    int XZide  = 0;
                                    for (int i = 0; i<self.MainDataArr.count; i++) {
                                        NSDictionary *Maindic = self.MainDataArr[i];
                                        NSArray * SecArr = Maindic[@"data"];
                                        for (int index = 0; index < SecArr.count; index++) {
                                            BookChapterDetailsModel *EVEModel = SecArr[index];
                                            if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                                                aa = i;
                                                XZide = index;
                                                [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:XZide inSection:i]
                                                animated:YES
                                                  scrollPosition:UITableViewScrollPositionMiddle];
                                            }
                                        }
                                    }
                                }
                            }
//                            [self.MainDataArr addObjectsFromArray:model.chapters];
//                            [self.MainTableView reloadData];
//                            BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
//                            if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
//                                //未看过
//                            }else{
//                                //看过
//                                //获取阅读记录的章节id
//                                if (!readRecordModel.lastReadChaptersID) {
//                                    //为空
//                                }else{
//                                    for (int i = 0; i<self.MainDataArr.count; i++) {
//                                        BookChapterDetailsModel *EVEModel = self.MainDataArr[i];
//                                        if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
//                                            [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:i inSection:0]
//                                            animated:YES
//                                              scrollPosition:UITableViewScrollPositionMiddle];
//                                        }
//                                    }
//                                }
//                            }
                            
                            NSString *costStr = [NSString stringWithFormat:@"%@%lu章",Localized(@"MLNumTitle", nil), (unsigned long)model.chapters.count];
                            NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
                            [costMAttributedStr addAttribute:NSFontAttributeName value:BoldFont(18) range:NSMakeRange(0, 2)];
                            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                                [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, 2)];
                            }else{
                                [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x333333) range:NSMakeRange(0, 2)];
                            }
                            self.MLLab.attributedText = costMAttributedStr;
                            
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

                        if ([model.ZJauto intValue] == 0) {
                            [bookRLMObj updateBookMessage:^{
                                bookRLMObj.AutoOpen = NO;
                            }];
                        }else{
                            [bookRLMObj updateBookMessage:^{
                                bookRLMObj.AutoOpen = YES;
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
        
        [self.MainDataArr removeAllObjects];
//        for (BookChapterDBRLMObject *bookChapterRLMObj in results) {
//            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
//            [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
//            [self.MainDataArr addObject:model];
//        }
//        [self.MainTableView reloadData];
        NSMutableArray * AllMArr = [[NSMutableArray alloc]init];
        for (BookChapterDBRLMObject *bookChapterRLMObj in results) {
            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
            [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
            [AllMArr addObject:model];
        }
        _AMLDataArr = [[NSMutableArray alloc]initWithArray:AllMArr];
        NSString *costStr = [NSString stringWithFormat:@"%@%lu章",Localized(@"MLNumTitle", nil), (unsigned long)AllMArr.count];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSFontAttributeName value:BoldFont(18) range:NSMakeRange(0, 2)];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, 2)];
        }else{
            [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x333333) range:NSMakeRange(0, 2)];
        }
        self.MLLab.attributedText = costMAttributedStr;
        
        while (AllMArr.count>0) {
            NSMutableArray * MLAr = [[NSMutableArray alloc]initWithArray:AllMArr];
            NSMutableArray * SeArr = [[NSMutableArray alloc]init];
            NSString * ZJM = @"";
            for (int i = 0; i<MLAr.count; i++) {
                BookChapterDetailsModel *EVEModel = MLAr[i];
                if ([EVEModel.type isEqualToString:@"1"]) {
                    if (i != 0) {
                        break;
                    }else{
                        ZJM = EVEModel.title;
                        [AllMArr removeObject:EVEModel];
                    }
                }else{
                    [SeArr addObject:EVEModel];
                    [AllMArr removeObject:EVEModel];
                }
            }
            NSDictionary * dic = @{@"Title":ZJM,@"data":SeArr};
            [self.MainDataArr addObject:dic];
        }
        [self.MainTableView reloadData];
        
        
        BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
        if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
            //未看过
        }else{
            //看过
            //获取阅读记录的章节id
            if (!readRecordModel.lastReadChaptersID) {
                //为空
            }else{
                int aa  = 0;
                int XZide  = 0;
                for (int i = 0; i<self.MainDataArr.count; i++) {
                    NSDictionary *Maindic = self.MainDataArr[i];
                    NSArray * SecArr = Maindic[@"data"];
                    for (int index = 0; index < SecArr.count; index++) {
                        BookChapterDetailsModel *EVEModel = SecArr[index];
                        if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                            aa = i;
                            XZide = index;
                            [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:XZide inSection:i]
                            animated:YES
                              scrollPosition:UITableViewScrollPositionMiddle];
                        }
                    }
                }
            }
        }
//        BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
//        if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
//            //未看过
//        }else{
//            //看过
//            //获取阅读记录的章节id
//            if (!readRecordModel.lastReadChaptersID) {
//                //为空
//            }else{
//                for (int i = 0; i<self.MainDataArr.count; i++) {
//                    BookChapterDetailsModel *EVEModel = self.MainDataArr[i];
//                    if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
//                        [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:i inSection:0]
//                        animated:YES
//                          scrollPosition:UITableViewScrollPositionMiddle];
//                    }
//                }
//            }
//        }
    }
}

#pragma mark -
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.MainDataArr.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSDictionary *Maindic = self.MainDataArr[section];
    NSArray * SecArr = Maindic[@"data"];
    return SecArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    CatalogsListTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([CatalogsListTableViewCell class])];
    cell.BookID = [NSString stringWithFormat:@"%@",_BookMessageModel._id];
    NSDictionary *Maindic = self.MainDataArr[indexPath.section];
    NSArray * SecArr = Maindic[@"data"];
    if (SecArr.count>indexPath.row) {
        cell.model = SecArr[indexPath.row];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 63;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    NSDictionary *Maindic = self.MainDataArr[section];
    if ([[NSString stringWithFormat:@"%@",Maindic[@"Title"]] isEqualToString:@""]) {
        return 0;
    }else{
        return 30;
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    NSDictionary *Maindic = self.MainDataArr[section];
    if ([[NSString stringWithFormat:@"%@",Maindic[@"Title"]] isEqualToString:@""]) {
        sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    }else{
        sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 30);
        sectionHeaderView.backgroundColor = HexStringColor(@"#F7F7F7");
        
        UILabel * lab = [[UILabel alloc]init];
        lab.frame = CGRectMake(18, 0, LL_ScreenWidth-36, 30);
        lab.textColor = HexStringColor(@"#9C9C9C");
        lab.font = kFont(14);
        lab.text = [NSString stringWithFormat:@"%@",Maindic[@"Title"]];
        [sectionHeaderView addSubview:lab];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            sectionHeaderView.backgroundColor = HexStringColor(@"#2A2A2A");
            lab.textColor = HexStringColor(@"#9C9C9C");
        }
    }
    
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSDictionary *Maindic = self.MainDataArr[indexPath.section];
    NSArray * SecArr = Maindic[@"data"];
    if (SecArr.count>indexPath.row) {
        BookChapterDetailsModel * TableMo = SecArr[indexPath.row];
        ZYHBookReadViewController *PageVc = [[ZYHBookReadViewController alloc] init];
        PageVc.ISZhiDingZhangJie = @"Yes";
        PageVc.bookDetaModel = self.BookMessageModel;
        PageVc.bookChapterDetail = TableMo;
        PageVc.LastVCName = @"BookDirectoryListViewController";
        [self.navigationController pushViewController:PageVc animated:YES];
    }
    
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [[NSMutableArray alloc]init];
    }
    return _MainDataArr;
}

#pragma mark -

- (void)clickSort {
    NSArray * chapters = self.AMLDataArr;
    NSArray * sortedchapters = chapters;
    if (_descSorted) {
        _ZXLab.text = Localized(@"MLdaoxuTitle", nil);
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX"];
        [self.MainDataArr removeAllObjects];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX_Dark"];
        }
    } else {
        _ZXLab.text = Localized(@"MLzhengxuTitle", nil);
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_ZX"];
        sortedchapters = [[chapters reverseObjectEnumerator] allObjects];
        [self.MainDataArr removeAllObjects];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_ZX_Dark"];
        }
    }
    
//    [self.MainDataArr addObjectsFromArray:sortedchapters];
//    [self.MainTableView reloadData];
    
    NSMutableArray * AllMArr = [[NSMutableArray alloc]initWithArray:sortedchapters];
    while (AllMArr.count>0) {
        NSMutableArray * MLAr = [[NSMutableArray alloc]initWithArray:AllMArr];
        NSMutableArray * SeArr = [[NSMutableArray alloc]init];
        NSString * ZJM = @"";
        for (int i = 0; i<MLAr.count; i++) {
            BookChapterDetailsModel *EVEModel = MLAr[i];
            if ([EVEModel.type isEqualToString:@"1"]) {
                if (_descSorted) {
                    if (i != 0) {
                        break;
                    }else{
                        ZJM = EVEModel.title;
                        [AllMArr removeObject:EVEModel];
                    }
                } else {
                    if (i != 0) {
                        ZJM = EVEModel.title;
                        break;
                    }else{
                        [AllMArr removeObject:EVEModel];
                    }
                }
            }else{
                [SeArr addObject:EVEModel];
                [AllMArr removeObject:EVEModel];
            }
        }
        NSDictionary * dic = @{@"Title":ZJM,@"data":SeArr};
        [self.MainDataArr addObject:dic];
    }
    [self.MainTableView reloadData];
    
    _descSorted = !_descSorted;
}

@end
