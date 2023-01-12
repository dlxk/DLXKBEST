//
//  ShortReadMainViewController.m
//  DLXK
//
//  Created by dlxk on 2022/10/11.
//

#import "ShortReadMainViewController.h"
#import "ShortReadScrollTableViewCell.h"

#import "ReadViewScrollZZYHSTableViewCell.h"
#import "KVOController.h"
#import "UIImage+ImageScale.h"
#import "ZYHCharpterManager.h"
#import "ZYHReadPageView.h"

#import "BookChapterDBRLMObject.h"
#import "BookReadRecordDBRLMObject.h"
#import "BrowsingHistoryDBRLMObject.h"

#import "LSYBatchSubscribeViewController.h"
#import "RechargeViewController.h"
#import "NoLoginRechargeViewController.h"
#import "LoginViewController.h"

#import "AllCommentListViewController.h"

#import "LSYSubscribeModel.h"

#import "DPAudioRecorder.h"
#import "DPAudioPlayer.h"

#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKShareKit/FBSDKShareKit.h>
#import <TencentOpenAPI/TencentOAuth.h> //导入头文件
#import "WXApi.h"
#import "WXApiManager.h"
#import "WeiboSDK.h"
#import "QQShareManager.h"

#import "DuanPingListView.h"
#import "NewBookGiftView.h"

@interface ShortReadMainViewController ()<UITableViewDelegate,UITableViewDataSource,ShortReadScrollTableViewCellDelegate,FBSDKSharingDelegate,UITextViewDelegate,UITextFieldDelegate,LSYReadViewControllerDelegate>
@property (nonatomic,strong) UIImageView *backgroundImageView;

/// 顶部
@property (nonatomic,strong) UIImageView *backImageView;
@property (nonatomic,strong) UILabel *charpterLabel;
@property (nonatomic,strong) UIButton *TopLeftBackBtn;

@property (nonatomic,strong) UIButton *TopJRSJBtn;
@property (nonatomic,strong) UIButton *TopRightBackBtn;

/// 阅读视图
@property (nonatomic,strong)UITableView *MainTableView;
//private var tableView:DZMTableView!

/// 当前阅读章节ID列表(只会存放本次阅读的列表 分多少组)
@property (nonatomic, strong) NSMutableArray *TableListArr;
//private var chapterIDs:[NSNumber] = []

/// 当前正在加载的章节（每一组里面的数据）
@property (nonatomic, strong) NSMutableArray *loadChapterIDsArr;
//private var loadChapterIDs:[NSNumber] = []

/// 当前阅读的章节列表,通过已有的章节ID列表,来获取章节模型。
@property (nonatomic, strong) NSMutableArray *TablechapterModelsListArr;
//private var chapterModels:[String:DZMReadChapterModel] = [:]

@property (nonatomic, strong) NSMutableArray *VipChapterIDsArr;

@property (nonatomic, strong) NSMutableDictionary *PLNumDic;

@property (nonatomic, strong) NSMutableDictionary *DuanPingNumDic;

/// 记录滚动坐标
@property (nonatomic,assign)CGPoint scrollPoint;
//private var scrollPoint:CGPoint!

/// 是否为向上滚动
@property (nonatomic,assign)BOOL isScrollUp;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIButton *DarkBGBtn;
@property (nonatomic, strong) UIButton *CleanBGBtn;

@property (nonatomic, strong) UIView *RightMoreView;

@property (nonatomic, strong) UIView *ShortReadSetView;

@property (nonatomic,strong) UIButton *increaseFont;
@property (nonatomic,strong) UIButton *decreaseFont;
@property (nonatomic,strong) UILabel *fontLab;
/** 快速加减定时器*/
@property (nonatomic, strong) NSTimer *ReadFonttimer;

@property(nonatomic, strong)UIButton *OHJJBtn;
@property(nonatomic, strong)UIButton *THJJBtn;
@property(nonatomic, strong)UIButton *ThreeHJJBtn;

@property (nonatomic,strong) UIView *theme1;
@property (nonatomic,strong) UIView *theme2;
@property (nonatomic,strong) UIView *theme3;
@property (nonatomic,strong) UIView *theme4;
@property (nonatomic,strong) UIView *theme5;
@property (nonatomic,strong) UIView *theme6;

@property (nonatomic, strong) UIView *bottomView;
@property (nonatomic, strong) UITextField *NametextF;
@property (nonatomic, strong) UIButton *composeButton;

@property (nonatomic, strong) UIView *SendDuanPingView;
@property (nonatomic, strong) UITextView * DuanPingtextView;
@property (nonatomic, strong) UILabel * DuanPingPlaceholderLabel;
@property (nonatomic, strong) UILabel *DuanPingNumberLab;
@property (nonatomic, strong) UILabel *DuanPingYuanWenLab;

@property (nonatomic, strong) UIView *DuanLuoPeiYinView;
@property (nonatomic, strong) UILabel *PeiYinYuanWenLab;
@property (nonatomic, strong) UILabel *PeiYinTimeLab;
@property (nonatomic, strong) UILabel *ZCLab;
@property (nonatomic, strong) UIView *LZZView;
@property (nonatomic, strong) NSTimer *LYtimer;
@property (nonatomic, assign) CGFloat LuYinTime;                              //录制时间
@property (nonatomic, strong) NSData * LYWJData;

@property (nonatomic, strong) UIView *PeiYinLeftBtnView;
@property (nonatomic, strong) UIView *PeiYinRightBtnView;
@property (nonatomic, strong) UIImageView *PeiYinRightPlayImgView;
@property (nonatomic, strong) UIButton *PeiYinBtn;

@property (nonatomic ,strong) UIView *FXView;
@property (nonatomic ,strong) UIView *FXToFriendView;

@property (nonatomic, strong) DuanPingListView *DPListView;

@property (nonatomic,copy) NSDictionary *DuanMessageDic;
@end

@implementation ShortReadMainViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    [UserDefaults setBool:YES forKey:KBookArchive];
    [UserDefaults synchronize];
    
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
}

-(void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    [UserDefaults setBool:NO forKey:KBookArchive];
    [UserDefaults synchronize];
    
    if (@available(iOS 13.0, *)) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;
    } else {
        // Fallback on earlier versions
    }//黑色
    
    BrowsingHistoryDBRLMObject * OldHis = [BrowsingHistoryDBRLMObject BookcaseHistoryMessageWithHistoryID:self.BookID];
    if (OldHis != nil) {
        if (OldHis.bookid.length>0) {
            [OldHis updateBrowsingHistory:^{
                OldHis.BookName = self.BookMessageModel.title;
                OldHis.bookCover = self.BookMessageModel.cover;
                OldHis.author = self.BookMessageModel.author;
                OldHis.endTime = [[NSDate date] timeIntervalSince1970];
            }];
        }else{
            [BrowsingHistoryDBRLMObject removeBrowsingHistory:OldHis];
        }
    }else{
        BrowsingHistoryDBRLMObject * NewHis= [[BrowsingHistoryDBRLMObject alloc]init];
        NewHis.bookid = self.BookMessageModel._id;
        NewHis.BookName = self.BookMessageModel.title;
        NewHis.bookCover = self.BookMessageModel.cover;
        NewHis.author = self.BookMessageModel.author;
        NewHis.endTime = [[NSDate date] timeIntervalSince1970];
        if (NewHis.bookid.length>0) {
            [NewHis joinToBrowsingHistory];
        }
    }
}


- (void)viewDidLoad {
    [super viewDidLoad];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#252727");
    }else{
        self.view.backgroundColor = [UIColor whiteColor];
    }
    
    BookDBRLMObject * BookDBRJ = [BookDBRLMObject bookMessageWithBookID:self.BookID];
    if (BookDBRJ != nil) {//书存在
        BookModel *model = [[BookModel alloc] init];
        [model configWithBookRLMObj:BookDBRJ];
        self.BookMessageModel = model;
    }else{
        self.BookMessageModel = [[BookModel alloc] init];
    }
    
    self.charpterLabel.text = self.BookMessageModel.title;
    
    [HttpTools getBookDetailsWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.BookID]} success:^(id  _Nonnull json) {
        BookModel *model = json;
        if (model.success) {
            self.BookMessageModel = model;
            self.charpterLabel.text = self.BookMessageModel.title;
        }
    } failure:^(NSError * _Nonnull error) {

    }];
    
    [self BuildUI];
    
    //获取所有章节记录
    //判断需不需要更新章节信息
    [self p_updateChapter];
}

- (void)UpdateTBColor{
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_night"];
        [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_night"] forState:UIControlStateNormal];
        [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_night"] forState:UIControlStateNormal];
        [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_night"] forState:UIControlStateSelected];
    }else{
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHWhiteTheme) {
            _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack"];
            [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ"] forState:UIControlStateSelected];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBrownTheme) {
            _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Yellow"];
            [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Yellow"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Yellow"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Yellow"] forState:UIControlStateSelected];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHYellowTheme) {
            _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Yellow"];
            [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Yellow"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Yellow"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Yellow"] forState:UIControlStateSelected];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBlueTheme) {
            _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Blue"];
            [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Blue"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Blue"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Blue"] forState:UIControlStateSelected];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHGreenTheme) {
            _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Green"];
            [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Green"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Green"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Green"] forState:UIControlStateSelected];
        }else {
            _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Purple"];
            [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Purple"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Purple"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Purple"] forState:UIControlStateSelected];
        }
    }
}

-(void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    
    self.backImageView.frame = CGRectMake(18, LL_StatusBarHeight+13, 18,18);
    self.charpterLabel.frame = CGRectMake(36, LL_StatusBarHeight, self.view.ZH_width-36-21,44);
    self.TopLeftBackBtn.frame = CGRectMake(0, LL_StatusBarHeight, self.view.ZH_width/2.0,44);
    
    self.TopJRSJBtn.frame = CGRectMake(LL_ScreenWidth-11-38-38, LL_StatusBarHeight, 38,44);
    self.TopRightBackBtn.frame = CGRectMake(LL_ScreenWidth-11-38, LL_StatusBarHeight, 38,44);
    
    self.MainTableView.scrollsToTop = NO;
    self.MainTableView.frame = CGRectMake(0, LL_StatusBarHeight+44, self.view.ZH_width, self.view.ZH_height-44-44-LL_StatusBarHeight);

    self.backgroundImageView.frame = self.view.bounds;
}

- (void)BuildUI{
    [self.view addSubview:self.backgroundImageView];
    
    [self.backgroundImageView addSubview:self.backImageView];
    [self.backgroundImageView addSubview:self.charpterLabel];
    [self.backgroundImageView addSubview:self.TopLeftBackBtn];
    
    [self.backgroundImageView addSubview:self.TopJRSJBtn];
    [self.backgroundImageView addSubview:self.TopRightBackBtn];
    
    self.backgroundImageView.userInteractionEnabled = YES;
    
    //字体
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"fontSize" options:NSKeyValueObservingOptionNew block:^(ShortReadMainViewController*  observer, ZYHReadConfigManager  * object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        [observer initSteup];
        [observer.MainTableView reloadData];

    }];
    
    //间距
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"lineSpace" options:NSKeyValueObservingOptionNew block:^(ShortReadMainViewController*  observer, ZYHReadConfigManager  * object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        [observer initSteup];
        [observer.MainTableView reloadData];

    }];
    //主题背景
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"theme" options:NSKeyValueObservingOptionNew block:^(ShortReadMainViewController *  _Nullable observer, ZYHReadConfigManager *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;

       
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        [observer UpdateTBColor];
        [observer.MainTableView reloadData];

    }];
    //OpenDarkstyle
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"OpenDarkstyle" options:NSKeyValueObservingOptionNew block:^(ShortReadMainViewController *  _Nullable observer, ZYHReadConfigManager *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;

       
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        [observer UpdateTBColor];
        [observer.MainTableView reloadData];

    }];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
    [self.view addGestureRecognizer:tap];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, self.view.ZH_height-44-44-LL_StatusBarHeight-LL_TabbarSafeBottomMargin) style:UITableViewStyleGrouped];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor clearColor];
    self.MainTableView.bounces = NO;
    self.MainTableView.showsVerticalScrollIndicator = NO;
    //增加下面三句（高度预算），解决scrollToRowAtIndexPath 滚动到指定位置偏差不准确问题
    _MainTableView.estimatedRowHeight = 0;
//    _MainTableView.estimatedSectionFooterHeight = 0;
//    _MainTableView.estimatedSectionHeaderHeight = 0;
    [self.view addSubview:self.MainTableView];
    
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
}

-(void)tap:(UITapGestureRecognizer *)tap
{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"ViewCloseSelected" object:nil];
}

- (void)p_updateChapter{
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
    [[AFNetworkReachabilityManager sharedManager] setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status) {
        switch (status) {
            case -1:
                NSLog(@"未知网络");
                break;
            case 0:
                NSLog(@"网络不可达");
                break;
            case 1:
            {
                NSLog(@"GPRS网络");
                //发通知，
            }
                break;
            case 2:
            {
                NSLog(@"wifi网络");
                //发通知
            }
                break;
            default:
                break;
        }
        if (status == AFNetworkReachabilityStatusReachableViaWWAN || status == AFNetworkReachabilityStatusReachableViaWiFi) {
            NSLog(@"有网");
            [self p_updateChapterYWXYB];
        }else{
            NSLog(@"没网");
            RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
            if (results.count == 0) {
                self.charpterDBs = [[NSMutableArray alloc]init];
                self.charpterIDsArr = [[NSMutableArray alloc]init];
                [self initSteup];
            }else{
                NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                for (int i = 0; i<results.count; i++) {
                    BookChapterDBRLMObject *bookChapterRLMObj = results[i];
                    BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
                    [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
                    [MutArr addObject:model];
                    [MutIDArr addObject:model.chapterid];
                }
                self.charpterDBs = MutArr;
                self.charpterIDsArr = MutIDArr;
                
                [self initSteup];
            }
        }
    }];
}

- (void)p_updateChapterYWXYB{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
    if (bookRLMObj.needupDate) {
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"BookReadView 判断%@需要更新章节目录 即将进行网络请求",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.BookID]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BookChapterListModel *model = json;
            if (model.success) {
                BookDBRLMObject *NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
                if (model.chapters != nil) {
                    self.charpterDBs = model.chapters;
                    [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
                    NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                    NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                    for (int i = 0; i<model.chapters.count; i++) {
                        BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                        BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                        
                        bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                        bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.BookID];
                        bookRLMModel.author = [NSString stringWithFormat:@"%@",NBRLMObj.author];
                        bookRLMModel.chaptersName = chapterDetailsModel.title;
                        bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                        bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                        bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                        bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                        bookRLMModel.price = [chapterDetailsModel.price intValue];
                        bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                        bookRLMModel.type = chapterDetailsModel.type;
                        [bookRLMModel joinChapterMessage];
                        
                        [MutArr addObject:chapterDetailsModel];
                        [MutIDArr addObject:chapterDetailsModel.chapterid];
                    }
                    self.charpterDBs = MutArr;
                    self.charpterIDsArr = MutIDArr;
                    
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.lastSubscribe = model.lastSubscribe;
                        NBRLMObj.needupDate = NO;
                    }];
                    NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
                    NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
                    
                    NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                    NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                    [LogDic setValue:[NSString stringWithFormat:@"BookReadView 更新章节目录完毕 将%@需要更新设置为No",NBRLMObj.bookName] forKey:NowtimeStr];
                    
                    NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
                    [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    [HttpTools LogGatherWithParams];
                }else{
                    self.charpterDBs = [[NSMutableArray alloc]init];
                    self.charpterIDsArr = [[NSMutableArray alloc]init];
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
                [self initSteup];
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
                [self gotoTopLeftBack];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [self gotoTopLeftBack];
        }];
    }else{
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"BookReadView 判断%@需要不更新章节目录 读取数据库",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
        if (results.count == 0) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.BookID]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                BookChapterListModel *model = json;
                if (model.success) {
                    BookDBRLMObject *NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
                    self.charpterDBs = model.chapters;
                    if (model.chapters != nil) {
                        [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
                        NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                        NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                        for (int i = 0; i<model.chapters.count; i++) {
                            BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                            BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                            
                            bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                            bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.BookID];
                            bookRLMModel.author = [NSString stringWithFormat:@"%@",NBRLMObj.author];
                            bookRLMModel.chaptersName = chapterDetailsModel.title;
                            bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                            bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                            bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                            bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                            bookRLMModel.price = [chapterDetailsModel.price intValue];
                            bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                            bookRLMModel.type = chapterDetailsModel.type;
                            [bookRLMModel joinChapterMessage];
                            
                            [MutArr addObject:chapterDetailsModel];
                            [MutIDArr addObject:chapterDetailsModel.chapterid];
                        }
                        self.charpterDBs = MutArr;
                        self.charpterIDsArr = MutIDArr;
                        
                        [NBRLMObj updateBookMessage:^{
                            NBRLMObj.lastSubscribe = model.lastSubscribe;
                            NBRLMObj.needupDate = NO;
                        }];
                    }else{
                        self.charpterDBs = [[NSMutableArray alloc]init];
                        self.charpterIDsArr = [[NSMutableArray alloc]init];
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
                    
                    [self initSteup];
                } else {
                    [MBProgressHUD an_showMessage:model.msg toView:self.view];
                    [self gotoTopLeftBack];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [self gotoTopLeftBack];
            }];
            return;
        }
        NSMutableArray * MutArr = [[NSMutableArray alloc]init];
        NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
        for (int i = 0; i<results.count; i++) {
            BookChapterDBRLMObject *bookChapterRLMObj = results[i];
            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
            [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
            [MutArr addObject:model];
            [MutIDArr addObject:model.chapterid];
        }
        self.charpterDBs = MutArr;
        self.charpterIDsArr = MutIDArr;
        
        [self initSteup];
    }
}

-(void)gotoTopLeftBack{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - initSteup
-(void)initSteup{
    if (self.charpterDBs.count>0) {
        BookChapterDetailsModel *model1 = self.charpterDBs[0];
//        BookChapterDetailsModel *model2 = self.charpterDBs[self.charpterDBs.count-1];
        self.NowChapterDetailsModel = model1;
        self.Nowpage = 0;
        
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        self.TableListArr = [[NSMutableArray alloc]init];
        self.TablechapterModelsListArr = [[NSMutableArray alloc]init];
        self.loadChapterIDsArr = [[NSMutableArray alloc]init];
        self.VipChapterIDsArr = [[NSMutableArray alloc]init];
        
        for (int i = 0; i<self.charpterDBs.count; i++) {
            BookChapterDetailsModel *CDmodel = self.charpterDBs[i];
            NSString * Chapterid = [NSString stringWithFormat:@"%@",CDmodel.chapterid];
            [ZYHCharpterManager getCharpterWithBookId:self.BookID charpterId:Chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                if (success) {
                    NSDictionary * segmentationDic = [ZYHReadPageView ShortTableWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kShortLeftMargin-kShortRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            if (self.TableListArr.count>i) {
                                [self.TableListArr insertObject:Chapterid atIndex:i];
                            } else {
                                [self.TableListArr addObject:Chapterid];
                            }
                            if (self.TablechapterModelsListArr.count>i) {
                                [self.TablechapterModelsListArr insertObject:segmentationDic atIndex:i];
                            } else {
                                [self.TablechapterModelsListArr addObject:segmentationDic];
                            }
                            if (model.isvip == YES) {
                                [self.VipChapterIDsArr addObject:Chapterid];
                            }
                            if (i == self.charpterDBs.count-1) {
                                
                            }
                            NSLog(@"刷新reloadData");
                            [MBProgressHUD an_hideHudForView:nil];
                            [self.MainTableView reloadData];
                            BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookID];
                            if (!readRecordModel) {
                                //未看过
                            }else{
                                //看过
                                if (readRecordModel.slidingDistance.doubleValue >50) {
                                    CGFloat offSetHight = self.MainTableView.contentOffset.y;
                                    [self.MainTableView setContentOffset:CGPointMake(0, offSetHight+readRecordModel.slidingDistance.doubleValue-50) animated:NO];
                                }
                            }
                        });
                    }
                }else{
                    [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
                }
            }];
        }
    }
}
#pragma mark - LSYReadViewControllerDelegate
-(void)readViewClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.SendDuanPingView];
    self.SendDuanPingView.hidden = YES;
    self.SendDuanPingView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 331);
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
    [UIView animateWithDuration:0.3 animations:^{
        self.SendDuanPingView.frame = CGRectMake(0, LL_ScreenHeight-284-SAFEAREABOTTOMHEIGHT, LL_ScreenWidth, 284+SAFEAREABOTTOMHEIGHT);
        self.SendDuanPingView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}
-(void)readViewClickPYBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.DuanLuoPeiYinView];
    self.DuanLuoPeiYinView.hidden = YES;
    self.DuanLuoPeiYinView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, screenHeight-143);
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
    [UIView animateWithDuration:0.3 animations:^{
        self.DuanLuoPeiYinView.frame = CGRectMake(0, 143, LL_ScreenWidth, screenHeight-143);
        self.DuanLuoPeiYinView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}
-(void)readViewClickFXBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.FXView];
    self.FXView.hidden = YES;
    self.FXView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 331);
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
    [UIView animateWithDuration:0.3 animations:^{
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight-331, LL_ScreenWidth, 331);
        self.FXView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}


-(void)readViewClickDSBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
    RankView.bookId = self.BookID;
    RankView.cid = self.NowChapterDetailsModel.chapterid;
    RankView.did = [NSString stringWithFormat:@"%@",self.DuanMessageDic[@"id"]];
    RankView.OpenHead = @"No";
    [RankView loadFansGiftData];
}
-(void)readViewClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.DPListView];
    self.DPListView.delegate = self;
    self.DPListView.DuanMessDic = DuanMesDic;
    [UIView animateWithDuration:0.3 animations:^{
        self.DPListView.frame = CGRectMake(0, 143, screenWidth, screenHeight-143);
    } completion:^(BOOL finished) {

    }];
}
-(void)readViewClickClosePLLB{
    [self maskBtnDidClick];
}
-(void)readViewDJTXTZWithUid:(NSString *)uid{
    [self maskBtnDidClick];
//    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
//    centerVc.userId = uid;
//    [self.navigationController pushViewController:centerVc animated:YES];
}
#pragma mark - ShortReadScrollTableViewCellDelegate
-(void)ShortReadScrollClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.SendDuanPingView];
    self.SendDuanPingView.hidden = YES;
    self.SendDuanPingView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 331);
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
    [UIView animateWithDuration:0.3 animations:^{
        self.SendDuanPingView.frame = CGRectMake(0, LL_ScreenHeight-284-SAFEAREABOTTOMHEIGHT, LL_ScreenWidth, 284+SAFEAREABOTTOMHEIGHT);
        self.SendDuanPingView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}
-(void)ShortReadScrollClickPYBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.DuanLuoPeiYinView];
    self.DuanLuoPeiYinView.hidden = YES;
    self.DuanLuoPeiYinView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, screenHeight-143);
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
    [UIView animateWithDuration:0.3 animations:^{
        self.DuanLuoPeiYinView.frame = CGRectMake(0, 143, LL_ScreenWidth, screenHeight-143);
        self.DuanLuoPeiYinView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}
-(void)ShortReadScrollClickFXBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.FXView];
    self.FXView.hidden = YES;
    self.FXView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 331);
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
    [UIView animateWithDuration:0.3 animations:^{
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight-331, LL_ScreenWidth, 331);
        self.FXView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}
-(void)ShortReadScrollClickDSBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
    RankView.bookId = self.BookID;
    RankView.cid = self.NowChapterDetailsModel.chapterid;
    RankView.did = [NSString stringWithFormat:@"%@",self.DuanMessageDic[@"id"]];
    RankView.OpenHead = @"No";
    [RankView loadFansGiftData];
}
-(void)ShortReadScrollClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.DPListView];
    self.DPListView.delegate = self;
    self.DPListView.DuanMessDic = DuanMesDic;
    [UIView animateWithDuration:0.3 animations:^{
        self.DPListView.frame = CGRectMake(0, 143, screenWidth, screenHeight-143);
    } completion:^(BOOL finished) {

    }];
}

#pragma mark - UITableView
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (self.VipChapterIDsArr.count>0) {
        return 1;
    }else{
        return self.TablechapterModelsListArr.count;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.TablechapterModelsListArr.count>section) {
        if (self.VipChapterIDsArr.count>0) {
            return 1;
        }else{
            if (self.TablechapterModelsListArr.count-1 == section) {
                NSString * cellCid = self.TableListArr[section];
                if ([self.VipChapterIDsArr containsObject:cellCid]) {
                    return 1;
                }else{
                    return 2;
                }
            } else {
                return 1;
            }
        }
    }else{
        return 0;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.TablechapterModelsListArr.count>indexPath.section) {
        if (indexPath.section==0) {
            NSDictionary * CellMesDic = self.TablechapterModelsListArr[indexPath.section];
            
            NSString * cellCid = self.TableListArr[indexPath.section];
            
            if (indexPath.row == 1) {
                ReadViewScrollZZYHSTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"zzyhs"];
                if (cell==nil) {
                    cell=[[ReadViewScrollZZYHSTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"zzyhs"];
                }
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                cell.backgroundColor = [UIColor clearColor];
                cell.CellBookMessageModel = self.BookMessageModel;
                cell.CellMessageDic = CellMesDic;
                if ([CellMesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
                    NSArray * KeyArr = [self.PLNumDic allKeys];
                    if ([KeyArr containsObject:_NowChapterDetailsModel.chapterid]) {
                        NSDictionary * PLDic = [self.PLNumDic objectForKey:_NowChapterDetailsModel.chapterid];
                        cell.AHSTSFirstBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",PLDic[@"PLCount"],Localized(@"commentCountTitle", nil)];
                    }
                    cell.AHSTSFirstBZPLRightBtn.tag = indexPath.section;
                    [cell.AHSTSFirstBZPLRightBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
                }else{
                    NSArray * KeyArr = [self.PLNumDic allKeys];
                    if ([KeyArr containsObject:_NowChapterDetailsModel.chapterid]) {
                        NSDictionary * PLDic = [self.PLNumDic objectForKey:_NowChapterDetailsModel.chapterid];
                        cell.ReviewsNumberLabel.text = [NSString stringWithFormat:@"%@%@",PLDic[@"PLCount"],Localized(@"commentCountTitle", nil)];
                    }
                    cell.ThisChapterBZPLRightBtn.tag = indexPath.section;
                    [cell.ThisChapterBZPLRightBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
                }
                return cell;
            }else{
                ShortReadScrollTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"Shorthahha"];
                if (cell==nil) {
                    cell=[[ShortReadScrollTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Shorthahha"];
                }
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                cell.backgroundColor = [UIColor clearColor];
                cell.ISOpenTop = 1;
                if (self.VipChapterIDsArr.count>0) {
                    cell.ISLock = 1;
                    BookChapterDetailsModel * SFBC = self.charpterDBs[self.charpterDBs.count-1];
                    cell.CellBYDYLab.text = [NSString stringWithFormat:@"%@星空币解锁后续精彩内容",SFBC.price];
                } else {
                    cell.ISLock = 0;
                }
                if ([self.VipChapterIDsArr containsObject:cellCid]) {
                    cell.ISVip = 1;
                }else{
                    cell.ISVip = 0;
                }
                cell.delegate = self;
                NSInteger Addindex = [self.charpterIDsArr indexOfObject:cellCid];
                BookChapterDetailsModel * NowBC = self.charpterDBs[Addindex];
                
                cell.CellChapterDetailsModel = NowBC;
                cell.CellBookMessageModel = self.BookMessageModel;
                cell.CellMessageDic = CellMesDic;
                NSArray * KeyArr = [self.DuanPingNumDic allKeys];
                if ([KeyArr containsObject:cellCid]) {
                    NSDictionary * PLDic = [self.DuanPingNumDic objectForKey:cellCid];
                    cell.DuanMegDic = PLDic;
                }
                
                return cell;
            }
        }else{
            NSDictionary * CellMesDic = self.TablechapterModelsListArr[indexPath.section];

            NSString * cellCid = self.TableListArr[indexPath.section];
            if (indexPath.row == 1) {
                ReadViewScrollZZYHSTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"zzyhs"];
                if (cell==nil) {
                    cell=[[ReadViewScrollZZYHSTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"zzyhs"];
                }
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                cell.backgroundColor = [UIColor clearColor];
                cell.CellBookMessageModel = self.BookMessageModel;
                cell.CellMessageDic = CellMesDic;
                if ([CellMesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
                    NSArray * KeyArr = [self.PLNumDic allKeys];
                    if ([KeyArr containsObject:_NowChapterDetailsModel.chapterid]) {
                        NSDictionary * PLDic = [self.PLNumDic objectForKey:_NowChapterDetailsModel.chapterid];
                        cell.AHSTSFirstBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",PLDic[@"PLCount"],Localized(@"commentCountTitle", nil)];
                    }
                    cell.AHSTSFirstBZPLRightBtn.tag = indexPath.section;
                    [cell.AHSTSFirstBZPLRightBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
                }else{
                    NSArray * KeyArr = [self.PLNumDic allKeys];
                    if ([KeyArr containsObject:_NowChapterDetailsModel.chapterid]) {
                        NSDictionary * PLDic = [self.PLNumDic objectForKey:_NowChapterDetailsModel.chapterid];
                        cell.ReviewsNumberLabel.text = [NSString stringWithFormat:@"%@%@",PLDic[@"PLCount"],Localized(@"commentCountTitle", nil)];
                    }
                    cell.ThisChapterBZPLRightBtn.tag = indexPath.section;
                    [cell.ThisChapterBZPLRightBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
                }
                return cell;
            }else{
                ShortReadScrollTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
                if (cell==nil) {
                    cell=[[ShortReadScrollTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
                }
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                cell.backgroundColor = [UIColor clearColor];
                cell.ISOpenTop = 0;
                if (self.VipChapterIDsArr.count>0) {
                    cell.ISLock = 1;
                    BookChapterDetailsModel * SFBC = self.charpterDBs[self.charpterDBs.count-1];
                    cell.CellBYDYLab.text = [NSString stringWithFormat:@"%@星空币解锁后续精彩内容备份",SFBC.price];
                } else {
                    cell.ISLock = 0;
                }
                if ([self.VipChapterIDsArr containsObject:cellCid]) {
                    cell.ISVip = 1;
                }else{
                    cell.ISVip = 0;
                }
                cell.delegate = self;
                NSInteger Addindex = [self.charpterIDsArr indexOfObject:cellCid];
                BookChapterDetailsModel * NowBC = self.charpterDBs[Addindex];
                
                cell.CellChapterDetailsModel = NowBC;
                cell.CellBookMessageModel = self.BookMessageModel;
                cell.CellMessageDic = CellMesDic;
                NSArray * KeyArr = [self.DuanPingNumDic allKeys];
                if ([KeyArr containsObject:cellCid]) {
                    NSDictionary * PLDic = [self.DuanPingNumDic objectForKey:cellCid];
                    cell.DuanMegDic = PLDic;
                }
                return cell;
            }
        }
    }else{
        ShortReadScrollTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[ShortReadScrollTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        return cell;
    }
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString * cellCid = self.TableListArr[indexPath.section];
    if ([self.VipChapterIDsArr containsObject:cellCid]) {
        return LL_ScreenHeight-44-44-LL_StatusBarHeight-LL_TabbarSafeBottomMargin;
    }else{
//        return UITableViewAutomaticDimension;
        NSDictionary * CellMesDic = self.TablechapterModelsListArr[indexPath.section];
        int aa = 0;
        if (self.VipChapterIDsArr.count>0) {
            aa = 40;
        }
        int bb = 0;
        CGRect SizeLabDrect = [[NSString stringWithFormat:@"%@",_BookMessageModel.remark] boundingRectWithSize:CGSizeMake(LL_ScreenWidth-36, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:BoldFont(28)} context:nil];
        bb = SizeLabDrect.size.height;
        if (indexPath.section == 0) {
            if (indexPath.row == 0) {
                return [CellMesDic[@"H1"] doubleValue]+160-aa-40+bb;
            }else{
                if ([CellMesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
                    return [CellMesDic[@"ZZHeight"] doubleValue]+78+80;
                }else{
                    return 72;
                }
            }
        } else {
            if (indexPath.row == 0) {
                return [CellMesDic[@"H1"] doubleValue]-aa;
            }else{
                if ([CellMesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
                    return [CellMesDic[@"ZZHeight"] doubleValue]+78+80;
                }else{
                    return 72;
                }
            }
        }
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0;
}
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.backgroundColor = [UIColor clearColor];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    return sectionHeaderView;
}
- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section{
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.backgroundColor = [UIColor clearColor];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    return sectionHeaderView;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section{
    
}

/// 书籍首页将要出现
- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
    
}
/// 书籍首页消失
- (void)tableView:(UITableView *)tableView didEndDisplayingCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{\
    
}

// 开始拖拽
- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    _isScrollUp = true;
    _scrollPoint = CGPointMake(0.0f, 0.0f);
}
// 结束拖拽
- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    // 更新阅读记录
    [self updateReadRecord:_isScrollUp];
}
// 开始减速
- (void)scrollViewWillBeginDecelerating:(UIScrollView *)scrollView{

}
// 结束减速
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    // 更新阅读记录
    [self updateReadRecord:_isScrollUp];
}
// 正在滚动
- (void)scrollViewDidScroll:(UIScrollView *)scrollView{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"ViewCloseSelected" object:nil];
    if ([scrollView isEqual: self.MainTableView]) {
        CGPoint point = [scrollView.panGestureRecognizer translationInView:scrollView];
        if (point.y<_scrollPoint.y) {// 上滚
            _isScrollUp = true;
        }else if (point.y>_scrollPoint.y) {// 下滚
            _isScrollUp = false;
        }else {
            
        }
        _scrollPoint = point;
    }
}
/// 更新阅读记录(滚动模式) isRollingUp:是否为往上滚动
- (void)updateReadRecord:(BOOL)isRollingUp{
     NSArray * indexPaths = self.MainTableView.indexPathsForVisibleRows;
    
    if (indexPaths != nil) {
        CGFloat offSetHight = self.MainTableView.contentOffset.y;
        
        CGFloat YJHGDHight = 0;//已经滑过去的高度；
        
        NSInteger indexSec = 0;
        CGFloat YDJLHight = 0;//阅读记录高度；
        for (int i = 0; i<self.TablechapterModelsListArr.count; i++) {
            NSDictionary * CMesDic = self.TablechapterModelsListArr[i];
            CGFloat CHight = [CMesDic[@"H1"] doubleValue];
            if ([CMesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
                CHight = CHight + [CMesDic[@"ZZHeight"] doubleValue]+78+80;
            }else{
                CHight = CHight + 72;
            }
            
            if (offSetHight>=YJHGDHight&&offSetHight<YJHGDHight+CHight) {
                indexSec = i;
                YDJLHight = offSetHight-YJHGDHight;
                break;
            } else {
                YJHGDHight = YJHGDHight + CHight;
            }
        }
        
        NSIndexPath * indexPath = isRollingUp ? [indexPaths lastObject]:[indexPaths firstObject];
        
        NSDictionary * CellMesDic = self.TablechapterModelsListArr[indexPath.section];
        NSString * chapterID = [NSString stringWithFormat:@"%@",self.TableListArr[indexPath.section]];
        
        NSInteger totalPage = [CellMesDic[@"CelltotalPage"] integerValue];
        NSInteger index = [self.charpterIDsArr indexOfObject:chapterID];
        
        CGFloat lastCharpterPercent = index/(CGFloat)self.charpterIDsArr.count;
        CGFloat charpterPercent = (index+1)/(CGFloat)self.charpterIDsArr.count;
        CGFloat pagePercent = (indexPath.row+1)/(CGFloat)totalPage;
        CGFloat percent = (lastCharpterPercent+(charpterPercent-lastCharpterPercent)*pagePercent)*100;
        
        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
        
        self.NowChapterDetailsModel = NowBC;
        [self GetRightLabText];
        [self PostDuanPingShuLiang];
        
        BookReadRecordDBRLMObject *OldReadRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
        if (OldReadRecordModel != nil) {
            [OldReadRecordModel updateReadRecord:^{
                OldReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.BookMessageModel._id];
                OldReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.BookMessageModel.title];
                OldReadRecordModel.author = [NSString stringWithFormat:@"%@",self.BookMessageModel.author];
                OldReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.BookMessageModel.cover];
                OldReadRecordModel.readProgress = [NSString stringWithFormat:@"%.1f%%",percent];
                OldReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)index];
                OldReadRecordModel.lastReadChaptersID = chapterID;
                OldReadRecordModel.lastReadChaptersName = NowBC.title;
                OldReadRecordModel.lastReadChaptersPage = [NSString stringWithFormat:@"%ld",(long)indexPath.row];
                OldReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.BookMessageModel.cat];
                OldReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
                OldReadRecordModel.slidingDistance = [NSString stringWithFormat:@"%f",YDJLHight];
            }];
            
            NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogChapterArr];
            NSMutableArray * LogArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
            NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
            NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
            NSString *LangStr = @"2";
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                LangStr = @"2";
            }else{
                LangStr = @"1";
            }
            NSString *token = [UserDefaults objectForKey:kTokenKey];
            NSString *uidStr = @"NotLoggedIn";
            if (token.length > 0) {
                uidStr = [NSString stringWithFormat:@"%@", [UserModel sharedUserModel].uid];
            } else {
                uidStr = @"NotLoggedIn";
            }
            //IDFV
            NSString * idfv = UIDevice.currentDevice.identifierForVendor.UUIDString;
            NSDictionary * LogDic = @{@"timestamp":NowtimeStr,
                                      @"uid":uidStr,
                                      @"deviceid":idfv,
                                      @"bid":[NSString stringWithFormat:@"%@",self.BookMessageModel._id],
                                      @"last":[NSString stringWithFormat:@"%@",self.LastVCName],
                                      @"cid":chapterID,
                                      @"page":[NSString stringWithFormat:@"%ld/%ld",(long)indexPath.row+1,(long)totalPage],
                                      @"channel":@"iOS",
                                      @"lang":LangStr,
            };
            [LogArr addObject:LogDic];
            NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogArr];
            [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogChapterArr];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }else{
            BookReadRecordDBRLMObject *ReadRecordModel = [[BookReadRecordDBRLMObject alloc] init];
            ReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.BookMessageModel._id];
            ReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.BookMessageModel.title];
            ReadRecordModel.author = [NSString stringWithFormat:@"%@",self.BookMessageModel.author];
            ReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.BookMessageModel.cover];
            ReadRecordModel.readProgress = [NSString stringWithFormat:@"%.1f%%",percent];
            ReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)index];
            ReadRecordModel.lastReadChaptersID = chapterID;
            ReadRecordModel.lastReadChaptersName = NowBC.title;
            ReadRecordModel.lastReadChaptersPage = [NSString stringWithFormat:@"%ld",(long)indexPath.row];
            ReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.BookMessageModel.cat];
            ReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
            ReadRecordModel.slidingDistance = [NSString stringWithFormat:@"%f",YDJLHight];
            [ReadRecordModel joinToReadRecord];
            
            NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogChapterArr];
            NSMutableArray * LogArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
            NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
            NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
            NSString *LangStr = @"2";
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                LangStr = @"2";
            }else{
                LangStr = @"1";
            }
            NSString *token = [UserDefaults objectForKey:kTokenKey];
            NSString *uidStr = @"NotLoggedIn";
            if (token.length > 0) {
                uidStr = [NSString stringWithFormat:@"%@", [UserModel sharedUserModel].uid];
            } else {
                uidStr = @"NotLoggedIn";
            }
            //IDFV
            NSString * idfv = UIDevice.currentDevice.identifierForVendor.UUIDString;
            NSDictionary * LogDic = @{@"timestamp":NowtimeStr,
                                      @"uid":uidStr,
                                      @"deviceid":idfv,
                                      @"bid":[NSString stringWithFormat:@"%@",self.BookMessageModel._id],
                                      @"last":[NSString stringWithFormat:@"%@",self.LastVCName],
                                      @"cid":chapterID,
                                      @"page":[NSString stringWithFormat:@"%ld/%ld",(NSInteger)indexPath.row+1,(NSInteger)totalPage],
                                      @"channel":@"iOS",
                                      @"lang":LangStr,
            };
            [LogArr addObject:LogDic];
            NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogArr];
            [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogChapterArr];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }else{
        CGFloat offSetHight = self.MainTableView.contentOffset.y;
        
        CGFloat YJHGDHight = 0;//已经滑过去的高度；
        
        NSInteger indexSec = 0;
        CGFloat YDJLHight = 0;//阅读记录高度；
        for (int i = 0; i<self.TablechapterModelsListArr.count; i++) {
            NSDictionary * CMesDic = self.TablechapterModelsListArr[i];
            CGFloat CHight = [CMesDic[@"H1"] doubleValue];
            if ([CMesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
                CHight = CHight + [CMesDic[@"ZZHeight"] doubleValue]+78+80;
            }else{
                CHight = CHight + 72;
            }
            
            if (offSetHight>=YJHGDHight&&offSetHight<YJHGDHight+CHight) {
                indexSec = i;
                YDJLHight = offSetHight-YJHGDHight;
                break;
            } else {
                YJHGDHight = YJHGDHight + CHight;
            }
        }
        
        NSDictionary * CellMesDic = self.TablechapterModelsListArr[indexSec];
        NSString * chapterID = [NSString stringWithFormat:@"%@",self.TableListArr[indexSec]];
        
        NSInteger totalPage = [CellMesDic[@"CelltotalPage"] integerValue];
        NSInteger index = [self.charpterIDsArr indexOfObject:chapterID];
        
        CGFloat lastCharpterPercent = index/(CGFloat)self.charpterIDsArr.count;
        CGFloat charpterPercent = (index+1)/(CGFloat)self.charpterIDsArr.count;
        CGFloat pagePercent = (indexSec+1)/(CGFloat)totalPage;
        CGFloat percent = (lastCharpterPercent+(charpterPercent-lastCharpterPercent)*pagePercent)*100;
          
        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
        
        self.NowChapterDetailsModel = NowBC;
        [self GetRightLabText];
        [self PostDuanPingShuLiang];
        
        BookReadRecordDBRLMObject *OldReadRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
        if (OldReadRecordModel != nil) {
            [OldReadRecordModel updateReadRecord:^{
                OldReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.BookMessageModel._id];
                OldReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.BookMessageModel.title];
                OldReadRecordModel.author = [NSString stringWithFormat:@"%@",self.BookMessageModel.author];
                OldReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.BookMessageModel.cover];
                OldReadRecordModel.readProgress = [NSString stringWithFormat:@"%.1f%%",percent];
                OldReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)index];
                OldReadRecordModel.lastReadChaptersID = chapterID;
                OldReadRecordModel.lastReadChaptersName = NowBC.title;
                OldReadRecordModel.lastReadChaptersPage = [NSString stringWithFormat:@"%ld",(long)indexSec];
                OldReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.BookMessageModel.cat];
                OldReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
                OldReadRecordModel.slidingDistance = [NSString stringWithFormat:@"%f",YDJLHight];
            }];
            
            NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogChapterArr];
            NSMutableArray * LogArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
            NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
            NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
            NSString *LangStr = @"2";
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                LangStr = @"2";
            }else{
                LangStr = @"1";
            }
            NSString *token = [UserDefaults objectForKey:kTokenKey];
            NSString *uidStr = @"NotLoggedIn";
            if (token.length > 0) {
                uidStr = [NSString stringWithFormat:@"%@", [UserModel sharedUserModel].uid];
            } else {
                uidStr = @"NotLoggedIn";
            }
            //IDFV
            NSString * idfv = UIDevice.currentDevice.identifierForVendor.UUIDString;
            NSDictionary * LogDic = @{@"timestamp":NowtimeStr,
                                      @"uid":uidStr,
                                      @"deviceid":idfv,
                                      @"bid":[NSString stringWithFormat:@"%@",self.BookMessageModel._id],
                                      @"last":[NSString stringWithFormat:@"%@",self.LastVCName],
                                      @"cid":chapterID,
                                      @"page":[NSString stringWithFormat:@"%ld/%ld",(long)indexSec+1,(long)totalPage],
                                      @"channel":@"iOS",
                                      @"lang":LangStr,
            };
            [LogArr addObject:LogDic];
            NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogArr];
            [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogChapterArr];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }else{
            BookReadRecordDBRLMObject *ReadRecordModel = [[BookReadRecordDBRLMObject alloc] init];
            ReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.BookMessageModel._id];
            ReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.BookMessageModel.title];
            ReadRecordModel.author = [NSString stringWithFormat:@"%@",self.BookMessageModel.author];
            ReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.BookMessageModel.cover];
            ReadRecordModel.readProgress = [NSString stringWithFormat:@"%.1f%%",percent];
            ReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)index];
            ReadRecordModel.lastReadChaptersID = chapterID;
            ReadRecordModel.lastReadChaptersName = NowBC.title;
            ReadRecordModel.lastReadChaptersPage = [NSString stringWithFormat:@"%ld",(long)indexSec];
            ReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.BookMessageModel.cat];
            ReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
            ReadRecordModel.slidingDistance = [NSString stringWithFormat:@"%f",YDJLHight];
            [ReadRecordModel joinToReadRecord];
            
            NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogChapterArr];
            NSMutableArray * LogArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
            NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
            NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
            NSString *LangStr = @"2";
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                LangStr = @"2";
            }else{
                LangStr = @"1";
            }
            NSString *token = [UserDefaults objectForKey:kTokenKey];
            NSString *uidStr = @"NotLoggedIn";
            if (token.length > 0) {
                uidStr = [NSString stringWithFormat:@"%@", [UserModel sharedUserModel].uid];
            } else {
                uidStr = @"NotLoggedIn";
            }
            //IDFV
            NSString * idfv = UIDevice.currentDevice.identifierForVendor.UUIDString;
            NSDictionary * LogDic = @{@"timestamp":NowtimeStr,
                                      @"uid":uidStr,
                                      @"deviceid":idfv,
                                      @"bid":[NSString stringWithFormat:@"%@",self.BookMessageModel._id],
                                      @"last":[NSString stringWithFormat:@"%@",self.LastVCName],
                                      @"cid":chapterID,
                                      @"page":[NSString stringWithFormat:@"%ld/%ld",(NSInteger)indexSec+1,(NSInteger)totalPage],
                                      @"channel":@"iOS",
                                      @"lang":LangStr,
            };
            [LogArr addObject:LogDic];
            NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogArr];
            [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogChapterArr];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
    [self SHUJiTongJi];
}

- (void)SHUJiTongJi{
    NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogChapterArr];
    NSMutableArray * LogArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
    if (LogArr.count>20) {
        NSError *error = nil;
        NSData *jsonData = [NSJSONSerialization dataWithJSONObject:LogArr options:NSJSONWritingPrettyPrinted error:&error];
        NSString *jsonString = @"";
        if (!jsonData) {
            NSLog(@"%@",error);
        }else{
            jsonString = [[NSString alloc]initWithData:jsonData encoding:NSUTF8StringEncoding];
        }
        NSDictionary * params = @{@"content":jsonString};
        AFHTTPSessionManager *manager = [AFHTTPSessionManager manager];
        AFSecurityPolicy *securityPolicy =  [AFSecurityPolicy policyWithPinningMode:AFSSLPinningModeNone];
        securityPolicy.allowInvalidCertificates = YES;
        securityPolicy.validatesDomainName = NO;
        [manager.requestSerializer setTimeoutInterval:5.0];
        manager.requestSerializer = [AFHTTPRequestSerializer serializer];
        manager.responseSerializer = [AFJSONResponseSerializer serializer];
        manager.responseSerializer.acceptableContentTypes = [NSSet setWithObjects:@"application/json", @"text/json", @"text/javascript", @"text/plain", @"text/html",nil];
        [manager.requestSerializer setValue:@"gzip" forHTTPHeaderField:@"Content-Encoding"];
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        NSString *url = nil;
        if (token.length > 0) {
            url = [NSString stringWithFormat:@"https://atj.dlxk.com/log/chapter/?token=%@", token];
        } else {
            url = @"https://atj.dlxk.com/log/chapter/";
        }

        [manager POST:url parameters:params headers:nil constructingBodyWithBlock:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
            NSMutableArray * NewDic = [[NSMutableArray alloc]init];
            NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
            [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogChapterArr];
            [[NSUserDefaults standardUserDefaults] synchronize];
        } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {

        }];
    }
}


/// 刷新阅读进度显示
- (void)reloadProgress{

}


- (void)GetRightLabText{
    NSArray * KeyArr = [self.PLNumDic allKeys];
    
    if ([KeyArr containsObject:_NowChapterDetailsModel.chapterid]) {
        NSDictionary * PLDic = [self.PLNumDic objectForKey:_NowChapterDetailsModel.chapterid];
        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
        if ([PLDic[@"Time"] longLongValue]+180>time) {
            
        }else{
            NSString * ResId = [NSString stringWithFormat:@"%@",_NowChapterDetailsModel.chapterid];
            [HttpTools getCommentCountInChapterWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_BookMessageModel._id],@"chapterid":ResId} success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    
                    NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
                    NSDictionary * NewDic = @{@"Time":[NSString stringWithFormat:@"%f",time],
                                              @"PLCount":[NSString stringWithFormat:@"%@",resDic[@"count"]],
                    };
                    [self.PLNumDic setObject:NewDic forKey:ResId];
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                
            }];
        }
    }else{
        NSString * ResId = [NSString stringWithFormat:@"%@",_NowChapterDetailsModel.chapterid];
        [HttpTools getCommentCountInChapterWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_BookMessageModel._id],@"chapterid":ResId} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                
                NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
                NSDictionary * NewDic = @{@"Time":[NSString stringWithFormat:@"%f",time],
                                          @"PLCount":[NSString stringWithFormat:@"%@",resDic[@"count"]],
                };
                [self.PLNumDic setObject:NewDic forKey:ResId];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            
        }];
    }
}
#pragma mark - 清除缓存并请求段评数量
- (void)ReloadAndPostDuanPingShuLiang{
    self.DuanPingNumDic = [[NSMutableDictionary alloc]init];
    [self PostDuanPingShuLiang];
}
#pragma mark - 请求段评数量
- (void)PostDuanPingShuLiang{
    NSArray * KeyArr = [self.DuanPingNumDic allKeys];
    if ([KeyArr containsObject:_NowChapterDetailsModel.chapterid]) {
        NSDictionary * PLDic = [self.DuanPingNumDic objectForKey:_NowChapterDetailsModel.chapterid];
        NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
        if ([PLDic[@"Time"] longLongValue]+180>time) {

        }else{
            NSString * ResId = [NSString stringWithFormat:@"%@",_NowChapterDetailsModel.chapterid];
            [HttpTools PostBriefQuantityWithParams:@{@"cid":ResId} success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    NSArray * DataArr = resDic[@"data"];
                    NSDictionary *DuanQQDic = @{@"SFDuanQQG":@"Yes",
                                                @"Cid":ResId,
                                                @"DataArr":DataArr,
                                                @"Time":[NSString stringWithFormat:@"%f",time],
                    };
                    [self.DuanPingNumDic setObject:DuanQQDic forKey:ResId];
                    [self.MainTableView reloadData];
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"st"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                
            }];
        }
    }else{
        NSString * ResId = [NSString stringWithFormat:@"%@",_NowChapterDetailsModel.chapterid];
        [HttpTools PostBriefQuantityWithParams:@{@"cid":ResId} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
                NSDictionary *DuanQQDic = @{@"SFDuanQQG":@"Yes",
                                            @"Cid":ResId,
                                            @"DataArr":DataArr,
                                            @"Time":[NSString stringWithFormat:@"%f",time],
                };
                [self.DuanPingNumDic setObject:DuanQQDic forKey:ResId];
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"st"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            
        }];
    }
}

-(UIImageView *)backgroundImageView
{
    if (!_backgroundImageView) {
        _backgroundImageView = [[UIImageView alloc] initWithImage:[ZYHReadConfigManager sharedInstance].backgroundImg];
    }
    return _backgroundImageView;
}

- (UIImageView *)backImageView{
    if (!_backImageView){
        _backImageView = [[UIImageView alloc] init];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_night"];
        }else{
            if ([ZYHReadConfigManager sharedInstance].theme == ZYHWhiteTheme) {
                _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack"];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBrownTheme) {
                _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Yellow"];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHYellowTheme) {
                _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Yellow"];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBlueTheme) {
                _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Blue"];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHGreenTheme) {
                _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Green"];
            }else {
                _backImageView.image = [UIImage imageNamed:@"ShortRead_icon_LeftBack_Purple"];
            }
        }
    }
    return _backImageView;
}

- (UILabel *)charpterLabel {
    if (!_charpterLabel){
        _charpterLabel = [[UILabel alloc] init];
        _charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        _charpterLabel.font = kFont(18);
    }
    return _charpterLabel;
}

- (UIButton *)TopLeftBackBtn{
    if (!_TopLeftBackBtn){
        _TopLeftBackBtn = [[UIButton alloc] init];
        _TopLeftBackBtn.backgroundColor = [UIColor clearColor];
        [_TopLeftBackBtn addTarget:self action:@selector(gotoTopLeftBack) forControlEvents:UIControlEventTouchUpInside];
    }
    return _TopLeftBackBtn;
}

- (UIButton *)TopJRSJBtn{
    if (!_TopJRSJBtn){
        _TopJRSJBtn = [[UIButton alloc] init];
        _TopJRSJBtn.backgroundColor = [UIColor clearColor];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_night"] forState:UIControlStateNormal];
            [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_night"] forState:UIControlStateSelected];
        }else{
            if ([ZYHReadConfigManager sharedInstance].theme == ZYHWhiteTheme) {
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ"] forState:UIControlStateNormal];
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ"] forState:UIControlStateSelected];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBrownTheme) {
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Yellow"] forState:UIControlStateNormal];
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Yellow"] forState:UIControlStateSelected];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHYellowTheme) {
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Yellow"] forState:UIControlStateNormal];
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Yellow"] forState:UIControlStateSelected];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBlueTheme) {
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Blue"] forState:UIControlStateNormal];
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Blue"] forState:UIControlStateSelected];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHGreenTheme) {
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Green"] forState:UIControlStateNormal];
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Green"] forState:UIControlStateSelected];
            }else {
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_WJRSJ_Purple"] forState:UIControlStateNormal];
                [_TopJRSJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_JRSJ_Purple"] forState:UIControlStateSelected];
            }
        }
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:_BookID];
        if (bookRLMObj != nil) {
            if (bookRLMObj.joinbookcase) {
                _TopJRSJBtn.selected = YES;
            }else{
                _TopJRSJBtn.selected = NO;
            }
        }else{
            _TopJRSJBtn.selected = NO;
        }
        [_TopJRSJBtn addTarget:self action:@selector(ClickJRSJBtn:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _TopJRSJBtn;
}

- (void)ClickJRSJBtn:(UIButton *)sender{
    if (sender.selected) {
        
    }else{
        // 加入书架
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:_BookID];
        if (bookRLMObj != nil) {
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.addTime = [[NSDate date] timeIntervalSince1970];
                bookRLMObj.joinbookcase = YES;
            }];
        }else{
            BookDBRLMObject *bookRLMModel = [[BookDBRLMObject alloc] init];
            [bookRLMModel configWithBookModel:self.BookMessageModel];
            bookRLMModel.addTime = [[NSDate date] timeIntervalSince1970];
            [bookRLMModel joinToBookshelf];
        }
        
        [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":_BookID} Success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                //有红包图标的话弹列表
            }else {
            }
        } failure:^(NSError * _Nonnull error) {
        }];
    
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"bookJoinToBookshelfTitle", nil) toView:nil];
        sender.selected = !sender.selected;
    }
}

- (UIButton *)TopRightBackBtn{
    if (!_TopRightBackBtn){
        _TopRightBackBtn = [[UIButton alloc] init];
        _TopRightBackBtn.backgroundColor = [UIColor clearColor];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_night"] forState:UIControlStateNormal];
        }else{
            if ([ZYHReadConfigManager sharedInstance].theme == ZYHWhiteTheme) {
                [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore"] forState:UIControlStateNormal];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBrownTheme) {
                [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Yellow"] forState:UIControlStateNormal];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHYellowTheme) {
                [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Yellow"] forState:UIControlStateNormal];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBlueTheme) {
                [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Blue"] forState:UIControlStateNormal];
            }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHGreenTheme) {
                [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Green"] forState:UIControlStateNormal];
            }else {
                [_TopRightBackBtn setImage:[UIImage imageNamed:@"ShortRead_icon_RightMore_Purple"] forState:UIControlStateNormal];
            }
        }
        
        [_TopRightBackBtn addTarget:self action:@selector(ClickTopMoreBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _TopRightBackBtn;
}

- (void)ClickTopMoreBtn{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.RightMoreView];
    [UIView animateWithDuration:0.3 animations:^{
        self.RightMoreView.frame = CGRectMake(0, screenHeight-206, screenWidth, 206);
    } completion:^(BOOL finished) {

    }];
}

- (void)ClickTopRightBackBtn{
    AllCommentListViewController *listVc = [[AllCommentListViewController alloc] initWithID:_BookID];
    [self.navigationController pushViewController:listVc animated:YES];
}

#pragma mark - 初始化数据方法
- (void)CSHFF:(NSString *)Type{
    [ZYHCharpterManager getCharpterWithBookId:self.BookMessageModel._id charpterId:self.NowChapterDetailsModel.chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
        if (success) {
            self.NowChapterDetailsModel = model;
            NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel.title);
            if (model.isvip == YES) {
                NSDictionary * segmentationDic = [ZYHReadPageView ShortTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kShortLeftMargin-kShortRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    self.TableListArr = [[NSMutableArray alloc]init];
                    [self.TableListArr addObject:self.NowChapterDetailsModel.chapterid];
                    
                    self.TablechapterModelsListArr = [[NSMutableArray alloc]init];
                    [self.TablechapterModelsListArr addObject:segmentationDic];
                    
                    self.loadChapterIDsArr = [[NSMutableArray alloc]init];
                    
                    self.VipChapterIDsArr = [[NSMutableArray alloc]init];
                    [self.VipChapterIDsArr addObject:self.NowChapterDetailsModel.chapterid];
                    self.PLNumDic = [[NSMutableDictionary alloc]init];
                    self.IsSYZCSH = 2;
                    self.IsXYZCSH = 2;
                    self.IsSYZZJZYCCSH = 1;
                    NSLog(@"CSHFF No刷新reloadData");
                    [self.MainTableView reloadData];
                }
            }else{
                NSDictionary * segmentationDic = [ZYHReadPageView ShortTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kShortLeftMargin-kShortRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    self.TableListArr = [[NSMutableArray alloc]init];
                    [self.TableListArr addObject:self.NowChapterDetailsModel.chapterid];
                    
                    self.TablechapterModelsListArr = [[NSMutableArray alloc]init];
                    [self.TablechapterModelsListArr addObject:segmentationDic];
                    
                    self.loadChapterIDsArr = [[NSMutableArray alloc]init];
                    self.VipChapterIDsArr = [[NSMutableArray alloc]init];
                    self.PLNumDic = [[NSMutableDictionary alloc]init];
                    self.IsSYZCSH = 2;
                    self.IsXYZCSH = 2;
                    self.IsSYZZJZYCCSH = 1;
                    NSLog(@"CSHFF No刷新reloadData");
                    [self.MainTableView reloadData];
                }
            }
        }else{
            [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
        }
    }];
    [self GetRightLabText];
    [self PostDuanPingShuLiang];
}

- (void)GoChange{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        NoLoginRechargeViewController *rechargeVc = [[NoLoginRechargeViewController alloc] init];
        [self.navigationController pushViewController:rechargeVc animated:YES];
    }else{
        RechargeViewController *rechargeVc = [[RechargeViewController alloc] init];
        [self.navigationController pushViewController:rechargeVc animated:YES];
    }
    
}

- (void)buyBatchChapterClick{
   
}

- (NSString *)GetIapReceipt
{
    NSString *receiptString = nil;
    NSURL *rereceiptURL = [[NSBundle mainBundle] appStoreReceiptURL];
    if ([[NSFileManager defaultManager] fileExistsAtPath:[rereceiptURL path]]) {
        NSData *receiptData = [NSData dataWithContentsOfURL:rereceiptURL];
        receiptString = [receiptData base64EncodedStringWithOptions:0];
    }
    if (receiptString) {
        
    }
    return receiptString;
}

- (void)ShortReadScrollTableViewCellWithBtnTag:(NSInteger)tag WithAuto:(NSString *)Auto{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"您还未解锁章节，暂时无法阅读", nil) preferredStyle:UIAlertControllerStyleAlert];

        UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"立即解锁" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            NSMutableDictionary *params = [[NSMutableDictionary alloc]init];
            [params setValue:self.BookID forKey:@"_id"];
            NSString * SChapterid = self.TableListArr[self.TableListArr.count-1];
            NSInteger index = [self.charpterIDsArr indexOfObject:SChapterid];
            BookChapterDetailsModel *model1 = self.charpterDBs[index];
            [params setValue:[NSString stringWithFormat:@"%@",model1.chapterid] forKey:@"chapterid"];
            [params setValue:[self GetIapReceipt] forKey:@"receipt"];//凭证
            [params setValue:@"1" forKey:@"brief"];
            self.NowChapterDetailsModel = model1;
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
            [HttpTools bookSubscribeWithUrl:@"subscribe/receipt/" withParams:params Success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:nil];
                LSYSubscribeModel *model = [LSYSubscribeModel mj_objectWithKeyValues:json];
                if (model.success) {
                    NSDictionary * Dic = json;
                    NSString *content = [NSString dictionaryToJSONString:Dic];
//                    NSString *content = model.body;
                    //文件地址
                    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
                    NSFileManager *fileManager = [NSFileManager defaultManager];
                    
                    //bookid chapterid time时间戳
                    NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%@.txt",[NSString stringWithFormat:@"%@",self.BookMessageModel._id],[NSString stringWithFormat:@"%@",model1.chapterid],model.timestamp]];
                    NSLog(@"filePath: %@",filePath);
                    NSString *dirPath = [filePath stringByDeletingLastPathComponent];
                    BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                    //判断文件夹是否存在
                    if (isDirExist) {
        //                NSLog(@"文件夹存在");
                    }else{
                        NSLog(@"文件夹不存在");
                        NSError *createrror;
                        BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&createrror];
                        if (createrror) {
                            NSLog(@"creat File Failed:%@",[createrror localizedDescription]);
                        }
                        if (iscreatSuccess) {
                            NSLog(@"创建目录成功");
                        }else{
                            NSLog(@"创建目录失败");
                        }
                    }
                    BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                    if (iscreateSuccess) {
                        NSLog(@"create success");
                    }else{
                        NSLog(@"create fail");
                    }
                    BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                    if (isSuccess) {
                        NSLog(@"write success");
                    } else {
                        NSLog(@"write fail");
                    }
                    BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookMessageModel._id] AndChapterID:[NSString stringWithFormat:@"%@",model1.chapterid]];
                    [ChapterDBModel updateChapterMessage:^{
                        ChapterDBModel.isUnlock = @"1";
                        ChapterDBModel.upTimestamp = model.timestamp.longLongValue;
                    }];
                    [self findUserFinance];
                    [self CXQQML];
                }else{
                    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"余额不足", nil) preferredStyle:UIAlertControllerStyleAlert];

                    UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
                    }];
                    [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

                    UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"去充值", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
                        NoLoginRechargeViewController *rechargeVc = [[NoLoginRechargeViewController alloc] init];
                        [self.navigationController pushViewController:rechargeVc animated:YES];
                    }];
                    [alertController addAction:cancel];
                    [alertController addAction:ok];

                    [self presentViewController:alertController animated:YES completion:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:nil];
            }];
        }];
        [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

        UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"PopTipqudengluTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [self presentLoginPage];
        }];
        
        [alertController addAction:cancel];
        [alertController addAction:ok];

        [self presentViewController:alertController animated:YES completion:nil];
    }else{
        NSMutableDictionary *params = [NSMutableDictionary dictionaryWithCapacity:0];
        [params setValue:self.BookMessageModel._id forKey:@"_id"];
        [params setValue:@"1" forKey:@"brief"];
        [params setValue:Auto forKey:@"auto"];
        NSString * SChapterid = self.TableListArr[self.TableListArr.count-1];
        NSInteger index = [self.charpterIDsArr indexOfObject:SChapterid];
        BookChapterDetailsModel *model1 = self.charpterDBs[index];
        [params setValue:[NSString stringWithFormat:@"%@",model1.chapterid] forKey:@"chapterid"];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools bookSubscribeWithUrl:@"book/subscribe/" withParams:params Success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            LSYSubscribeModel *model = [LSYSubscribeModel mj_objectWithKeyValues:json];
            if (model.success) {
                [self findUserFinance];
                [self CXQQML];
                
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
        }];
    }
}

- (void)CXQQML{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.BookID]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        BookChapterListModel *model = json;
        if (model.success) {
            BookDBRLMObject *NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
            self.charpterDBs = model.chapters;
            if (model.chapters != nil) {
                [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.BookID]];
                NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                for (int i = 0; i<model.chapters.count; i++) {
                    BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                    BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                    
                    bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                    bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.BookID];
                    bookRLMModel.author = [NSString stringWithFormat:@"%@",NBRLMObj.author];
                    bookRLMModel.chaptersName = chapterDetailsModel.title;
                    bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                    bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                    bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                    bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                    bookRLMModel.price = [chapterDetailsModel.price intValue];
                    bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                    bookRLMModel.type = chapterDetailsModel.type;
                    [bookRLMModel joinChapterMessage];
                    
                    [MutArr addObject:chapterDetailsModel];
                    [MutIDArr addObject:chapterDetailsModel.chapterid];
                }
                self.charpterDBs = MutArr;
                self.charpterIDsArr = MutIDArr;
                
                [NBRLMObj updateBookMessage:^{
                    NBRLMObj.lastSubscribe = model.lastSubscribe;
                    NBRLMObj.needupDate = NO;
                }];
            }else{
                self.charpterDBs = [[NSMutableArray alloc]init];
                self.charpterIDsArr = [[NSMutableArray alloc]init];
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
            
            [self initSteup];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
            [self gotoTopLeftBack];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [self gotoTopLeftBack];
    }];
}
-(void)btnClick:(UIButton *)sender{
    
}

#pragma mark 查询我的余额
-(void)findUserFinance{
    [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
    } failure:^(NSError * _Nonnull error) {
    }];
}

- (NSMutableArray *)TableListArr {
    if (!_TableListArr) {
        _TableListArr = [[NSMutableArray alloc]init];
    }
    return _TableListArr;
}

- (NSMutableArray *)TablechapterModelsListArr {
    if (!_TablechapterModelsListArr) {
        _TablechapterModelsListArr = [[NSMutableArray alloc]init];
    }
    return _TablechapterModelsListArr;
}

- (NSMutableArray *)loadChapterIDsArr {
    if (!_loadChapterIDsArr) {
        _loadChapterIDsArr = [[NSMutableArray alloc]init];
    }
    return _loadChapterIDsArr;
}

- (NSMutableArray *)VipChapterIDsArr {
    if (!_VipChapterIDsArr) {
        _VipChapterIDsArr = [[NSMutableArray alloc]init];
    }
    return _VipChapterIDsArr;
}

- (NSMutableDictionary *)PLNumDic {
    if (!_PLNumDic) {
        _PLNumDic = [[NSMutableDictionary alloc]init];
    }
    return _PLNumDic;
}

- (NSMutableDictionary *)DuanPingNumDic {
    if (!_DuanPingNumDic) {
        _DuanPingNumDic = [[NSMutableDictionary alloc]init];
    }
    return _DuanPingNumDic;
}

- (void)dealloc
{
    [self cleanTimer];
}

#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    [UIView animateWithDuration:0.3 animations:^{
        self.bottomView.frame = CGRectMake(0, screenHeight, screenWidth, 49+SAFEAREABOTTOMHEIGHT);
        self.RightMoreView.frame = CGRectMake(0, screenHeight, screenWidth, 206);
        self.DPListView.frame = CGRectMake(0, screenHeight, screenWidth, screenHeight-143);
        self.SendDuanPingView.frame = CGRectMake(0, screenHeight, screenWidth, 284+SAFEAREABOTTOMHEIGHT);
        self.DuanLuoPeiYinView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, screenHeight-143);
    } completion:^(BOOL finished) {
        self.bottomView = nil;
        self.RightMoreView = nil;
        self.DPListView = nil;
        self.SendDuanPingView = nil;
        self.DuanLuoPeiYinView = nil;
        [self.maskBtn removeFromSuperview];
    }];
    [self stopTimer];
}

- (void)DarkBtnDidClick {
    [UIView animateWithDuration:0.3 animations:^{
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
        self.SendDuanPingView.frame = CGRectMake(0, screenHeight, screenWidth, 284+SAFEAREABOTTOMHEIGHT);
        self.ShortReadSetView.frame = CGRectMake(0, screenHeight, screenWidth, 206);
    } completion:^(BOOL finished) {
        self.SendDuanPingView = nil;
        self.ShortReadSetView = nil;
        self.FXView = nil;
        [self.DarkBGBtn removeFromSuperview];
    }];
}

#pragma mark 弹窗
- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.backgroundColor = UIColorFromRGBALPHA(0x000000,0.5);
        _maskBtn.alpha = 1;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}

- (UIButton *)DarkBGBtn {
    if (_DarkBGBtn == nil) {
        _DarkBGBtn = [[UIButton alloc] init];
        _DarkBGBtn.backgroundColor = UIColorFromRGBALPHA(0x000000,0.5);
        _DarkBGBtn.alpha = 1;
        _DarkBGBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_DarkBGBtn addTarget:self action:@selector(DarkBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _DarkBGBtn;
}

- (UIButton *)CleanBGBtn {
    if (_CleanBGBtn == nil) {
        _CleanBGBtn = [[UIButton alloc] init];
        _CleanBGBtn.backgroundColor = [UIColor clearColor];
        _CleanBGBtn.alpha = 1;
        _CleanBGBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_CleanBGBtn addTarget:self action:@selector(DarkBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _CleanBGBtn;
}


#pragma mark 打开右上更多
- (UIView *)RightMoreView{
    if (_RightMoreView == nil) {
        _RightMoreView = [[UIView alloc]init];
        _RightMoreView.backgroundColor = [UIColor whiteColor];
        _RightMoreView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 206);
        [_RightMoreView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 124, LL_ScreenWidth, 1);
        [_RightMoreView addSubview:HeadWView];
        
        UIButton* CloseBtn = [[UIButton alloc] init];
        [CloseBtn setTitle:Localized(@"取消", nil) forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        CloseBtn.frame = CGRectMake(0, 133, LL_ScreenWidth, 25+20);
        [CloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_RightMoreView addSubview:CloseBtn];
        
        NSArray *imgnamearr1 = @[@"ShortRead_icon_MoreYJ",@"ShortRead_icon_MoreLW",@"ShortRead_icon_MoreFX",@"ShortRead_icon_MoreSZ"];

        NSArray *labelnamearr1 = @[Localized(@"夜间", nil),Localized(@"送礼", nil),Localized(@"分享", nil),Localized(@"设置", nil)];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            [CloseBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateNormal];
            imgnamearr1 = @[@"ShortRead_icon_MoreRJ_night",@"ShortRead_icon_MoreLW_night",@"ShortRead_icon_MoreFX_night",@"ShortRead_icon_MoreSZ_night"];
            labelnamearr1 = @[Localized(@"日间", nil),Localized(@"送礼", nil),Localized(@"分享", nil),Localized(@"设置", nil)];
        }else{
            [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
            imgnamearr1 = @[@"ShortRead_icon_MoreYJ",@"ShortRead_icon_MoreLW",@"ShortRead_icon_MoreFX",@"ShortRead_icon_MoreSZ"];
            labelnamearr1 = @[Localized(@"夜间", nil),Localized(@"送礼", nil),Localized(@"分享", nil),Localized(@"设置", nil)];
        }
        
        for (int i = 0; i<imgnamearr1.count; i++) {
            UIView * GNView = [[UIView alloc]init];
            GNView.frame = CGRectMake(i*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 25, LL_ScaleWidth(95.5), 95);
            GNView.backgroundColor = [UIColor clearColor];
            [_RightMoreView addSubview:GNView];
            if (i>3) {
                GNView.frame = CGRectMake((i-4)*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 148, LL_ScaleWidth(95.5), 95);
            }
            
            UIImageView * GNImgV = [[UIImageView alloc]init];
            GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
            [GNView addSubview:GNImgV];
            [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(10);
                make.centerX.equalTo(GNView);
                make.height.equalTo(44);
                make.width.equalTo(44);
            }];
            
            UILabel * CYGNLab = [[UILabel alloc]init];
            CYGNLab.frame = CGRectMake(0, 64, LL_ScaleWidth(95.5), 17);
            CYGNLab.text = labelnamearr1[i];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                CYGNLab.textColor = HexStringColor(@"#909393");
            }else{
                CYGNLab.textColor = HexStringColor(@"#212121");
            }
            CYGNLab.font = kFont(12);
            CYGNLab.textAlignment = 1;
            [GNView addSubview:CYGNLab];

            UIButton * ClickGNBtn = [[UIButton alloc]init];
            ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(95.5), 95);
            ClickGNBtn.tag = i;
            [ClickGNBtn addTarget:self action:@selector(ClickMoreXZ:) forControlEvents:UIControlEventTouchUpInside];
            [GNView addSubview:ClickGNBtn];
        }
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _RightMoreView.backgroundColor = HexStringColor(@"#252727");
            HeadWView.backgroundColor = HexStringColor(@"#303030");
        }else{
            _RightMoreView.backgroundColor = [UIColor whiteColor];
            HeadWView.backgroundColor = HexStringColor(@"#F1F1F1");
        }
    }
    return _RightMoreView;
}

#pragma mark 右上更多
- (void)ClickMoreXZ:(UIButton *)Btn{
    [self maskBtnDidClick];
    if (Btn.tag == 0) {
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == NO) {
            if (@available(iOS 13.0, *)) {
                [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;//白色
            } else {
                // Fallback on earlier versions
            }
            [ZYHReadConfigManager sharedInstance].OpenDarkstyle = YES;
            NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
            if (ReadConfigData != nil) {
                NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
                [NewDic setValue:@"YES" forKey:@"OpenDarkstyle"];
                NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
                [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
                [[NSUserDefaults standardUserDefaults] synchronize];
            }
        }else{
            if (@available(iOS 13.0, *)) {
                [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;//黑色
            } else {
                // Fallback on earlier versions
            }
            [ZYHReadConfigManager sharedInstance].OpenDarkstyle = NO;
            NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
            if (ReadConfigData != nil) {
                NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
                [NewDic setValue:@"No" forKey:@"OpenDarkstyle"];
                NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
                [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
                [[NSUserDefaults standardUserDefaults] synchronize];
            }
        }
//        [[NSNotificationCenter defaultCenter] postNotificationName:@"ChangeAppDark" object:nil];
    }else if (Btn.tag == 1) {
        NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
        RankView.bookId = self.BookID;
        RankView.cid = self.NowChapterDetailsModel.chapterid;
        RankView.did = @"";
        RankView.OpenHead = @"No";
        [RankView loadFansGiftData];
    }else if (Btn.tag == 2) {
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.DarkBGBtn];
        [keyWin addSubview:self.FXView];
        self.FXView.hidden = YES;
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 331);
        self.DarkBGBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
        [UIView animateWithDuration:0.3 animations:^{
            self.FXView.frame = CGRectMake(0, LL_ScreenHeight-331, LL_ScreenWidth, 331);
            self.FXView.hidden = NO;
        } completion:^(BOOL finished) {
        }];
    }else if (Btn.tag == 3) {
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.DarkBGBtn];
        [keyWin addSubview:self.ShortReadSetView];
        self.ShortReadSetView.hidden = YES;
        self.ShortReadSetView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 206);
        self.DarkBGBtn.backgroundColor = [UIColor clearColor];
        [UIView animateWithDuration:0.3 animations:^{
            self.ShortReadSetView.frame = CGRectMake(0, LL_ScreenHeight-206, LL_ScreenWidth, 206);
            self.ShortReadSetView.hidden = NO;
        } completion:^(BOOL finished) {
        }];
    }else {
        
    }
}

#pragma mark 打开阅读设置
- (UIView *)ShortReadSetView{
    if (_ShortReadSetView == nil) {
        _ShortReadSetView = [[UIView alloc]init];
        _ShortReadSetView.backgroundColor = [UIColor whiteColor];
        _ShortReadSetView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 206);
        
        UILabel * ZHLab = [[UILabel alloc]init];
        ZHLab.frame = CGRectMake(18, 34, 100, 17);
        ZHLab.font = kFont(12);
        ZHLab.textColor = HexStringColor(@"#333333");
        ZHLab.text = Localized(@"字号", nil);
        [_ShortReadSetView addSubview:ZHLab];
        
        UILabel * HJJLab = [[UILabel alloc]init];
        HJJLab.frame = CGRectMake(18, 86, 100, 17);
        HJJLab.font = kFont(12);
        HJJLab.textColor = HexStringColor(@"#333333");
        HJJLab.text = Localized(@"ReadSetHJJTitle", nil);
        [_ShortReadSetView addSubview:HJJLab];
        
        UILabel * BGLab = [[UILabel alloc]init];
        BGLab.frame = CGRectMake(18, 138, 100, 17);
        BGLab.font = kFont(12);
        BGLab.textColor = HexStringColor(@"#333333");
        BGLab.text = Localized(@"背景", nil);
        [_ShortReadSetView addSubview:BGLab];
        
        [_ShortReadSetView addSubview:self.fontLab];
        [_ShortReadSetView addSubview:self.increaseFont];
        [_ShortReadSetView addSubview:self.decreaseFont];
        
        _decreaseFont.frame = CGRectMake(75, 28, 62, 29);
        _fontLab.frame = CGRectMake(75+62, 28, 31, 29);
        _increaseFont.frame = CGRectMake(168, 28, 62, 29);
        
        _OHJJBtn = [[UIButton alloc]init];
        [_OHJJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_hjj"] forState:UIControlStateNormal];
        _OHJJBtn.layer.cornerRadius = 10;
        _OHJJBtn.layer.borderWidth = 1;
        _OHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        _OHJJBtn.frame = CGRectMake(75, 85, 43, 20);
        [_ShortReadSetView addSubview:_OHJJBtn];
        [_OHJJBtn addTarget:self action:@selector(ClickOHJJBtn) forControlEvents:UIControlEventTouchUpInside];
        
        _THJJBtn = [[UIButton alloc]init];
        [_THJJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_hjjThree"] forState:UIControlStateNormal];
        _THJJBtn.layer.cornerRadius = 10;
        _THJJBtn.layer.borderWidth = 1;
        _THJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        _THJJBtn.frame = CGRectMake(124, 85, 43, 20);
        [_ShortReadSetView addSubview:_THJJBtn];
        [_THJJBtn addTarget:self action:@selector(ClickTHJJBtn) forControlEvents:UIControlEventTouchUpInside];
        
        _ThreeHJJBtn = [[UIButton alloc]init];
        [_ThreeHJJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_hjjTwo"] forState:UIControlStateNormal];
        _ThreeHJJBtn.layer.cornerRadius = 10;
        _ThreeHJJBtn.layer.borderWidth = 1;
        _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        _ThreeHJJBtn.frame = CGRectMake(173, 85, 43, 20);
        [_ShortReadSetView addSubview:_ThreeHJJBtn];
        [_ThreeHJJBtn addTarget:self action:@selector(ClickThreeHJJBtn) forControlEvents:UIControlEventTouchUpInside];
        
        if ([ZYHReadConfigManager sharedInstance].lineSpace == 1) {
            _OHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
            _THJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        }else if ([ZYHReadConfigManager sharedInstance].lineSpace == 0.5) {
            _OHJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _THJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
            _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        }else {
            _OHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
            _THJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
            _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        }
        
        [_ShortReadSetView addSubview:self.theme1];
//        [_ShortReadSetView addSubview:self.theme2];
        [_ShortReadSetView addSubview:self.theme3];
        [_ShortReadSetView addSubview:self.theme4];
        [_ShortReadSetView addSubview:self.theme5];
        [_ShortReadSetView addSubview:self.theme6];
        CGFloat spacing = 14;
        _theme1.frame = CGRectMake(75, 129, 36, 36);
//        _theme2.frame = CGRectMake(DistanceFromLeftGuiden(_theme1)+spacing, 129, 36, 36);
        _theme3.frame = CGRectMake(DistanceFromLeftGuiden(_theme1)+spacing, 129, 36, 36);
        _theme4.frame = CGRectMake(DistanceFromLeftGuiden(_theme3)+spacing, 129, 36, 36);
        _theme5.frame = CGRectMake(DistanceFromLeftGuiden(_theme4)+spacing, 129, 36, 36);
        _theme6.frame = CGRectMake(DistanceFromLeftGuiden(_theme5)+spacing, 129, 36, 36);
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _ShortReadSetView.backgroundColor = HexStringColor(@"#252727");
            
            ZHLab.textColor = HexStringColor(@"#909393");
            HJJLab.textColor = HexStringColor(@"#909393");
            BGLab.textColor = HexStringColor(@"#909393");
            
            self.increaseFont.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_FontZJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.increaseFont.imageView setTintColor:HexStringColor(@"#909393")];
            self.decreaseFont.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_FontJS"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.decreaseFont.imageView setTintColor:HexStringColor(@"#909393")];
            
            [_increaseFont setImage:[[UIImage imageNamed:@"ShortRead_icon_FontZJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            _increaseFont.tintColor = HexStringColor(@"#909393");
            [_decreaseFont setImage:[[UIImage imageNamed:@"ShortRead_icon_FontJS"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            _decreaseFont.tintColor = HexStringColor(@"#909393");
            
            _increaseFont.backgroundColor = HexStringColor(@"#3A3B3C");
            _decreaseFont.backgroundColor = HexStringColor(@"#3A3B3C");
        }else{
            _ShortReadSetView.backgroundColor = [UIColor whiteColor];
            ZHLab.textColor = HexStringColor(@"#333333");
            HJJLab.textColor = HexStringColor(@"#333333");
            BGLab.textColor = HexStringColor(@"#333333");
            
            self.increaseFont.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_FontZJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.increaseFont.imageView setTintColor:HexStringColor(@"#333333")];
            self.decreaseFont.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_FontJS"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.decreaseFont.imageView setTintColor:HexStringColor(@"#333333")];
            
            [_increaseFont setImage:[[UIImage imageNamed:@"ShortRead_icon_FontZJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            _increaseFont.tintColor = HexStringColor(@"#333333");
            [_decreaseFont setImage:[[UIImage imageNamed:@"ShortRead_icon_FontJS"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            _decreaseFont.tintColor = HexStringColor(@"#333333");
            
            _increaseFont.backgroundColor = HexStringColor(@"#F4F4F4");
            _decreaseFont.backgroundColor = HexStringColor(@"#F4F4F4");
        }
    }
    return _ShortReadSetView;
}

- (void)ClickOHJJBtn{
    _OHJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _THJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
    _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;

    [ZYHReadConfigManager sharedInstance].lineSpace = 0.5;
    NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
    if (ReadConfigData != nil) {
        NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
        [NewDic setValue:[NSString stringWithFormat:@"%f",[ZYHReadConfigManager sharedInstance].lineSpace] forKey:@"lineSpace"];
        NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
        [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (void)ClickTHJJBtn{
    _OHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
    _THJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
    
    [ZYHReadConfigManager sharedInstance].lineSpace = 1;
    NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
    if (ReadConfigData != nil) {
        NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
        [NewDic setValue:[NSString stringWithFormat:@"%f",[ZYHReadConfigManager sharedInstance].lineSpace] forKey:@"lineSpace"];
        NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
        [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (void)ClickThreeHJJBtn{
    _OHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
    _THJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
    _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    
    [ZYHReadConfigManager sharedInstance].lineSpace = 1.5;
    NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
    if (ReadConfigData != nil) {
        NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
        [NewDic setValue:[NSString stringWithFormat:@"%f",[ZYHReadConfigManager sharedInstance].lineSpace] forKey:@"lineSpace"];
        NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
        [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

-(UIView *)theme1
{
    if (!_theme1) {
        _theme1 = [[UIView alloc] init];
        _theme1.backgroundColor = HexStringColor(@"#F7F7F7");
        _theme1.layer.cornerRadius  = 18;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHWhiteTheme) {
            _theme1.layer.borderColor = HexStringColor(@"FF7469").CGColor;
            _theme1.layer.borderWidth = 2;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme1.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme1.layer.borderWidth = 0;
//            }
        }else{
            _theme1.layer.borderColor = HexStringColor(@"F0F0F0").CGColor;
            _theme1.layer.borderWidth = 0;
        }
        _theme1.clipsToBounds = YES;
        [_theme1 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme1;
}
-(UIView *)theme2
{
    if (!_theme2) {
        _theme2 = [[UIView alloc] init];
        _theme2.backgroundColor = UIColorFromRGB(0xE8E3D0);
        _theme2.layer.cornerRadius  = 18;
        _theme2.clipsToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHBrownTheme) {
            _theme2.layer.borderColor = HexStringColor(@"FF7469").CGColor;
            _theme2.layer.borderWidth = 2;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme1.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme1.layer.borderWidth = 0;
//            }
        }else{
            _theme2.layer.borderColor = HexStringColor(@"F0F0F0").CGColor;
            _theme2.layer.borderWidth = 0;
        }
        [_theme2 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme2;
}

-(UIView *)theme3
{
    if (!_theme3) {
        _theme3 = [[UIView alloc] init];
        _theme3.backgroundColor = UIColorFromRGB(0xFFFCEA);
        _theme3.layer.cornerRadius  = 18;
        _theme3.clipsToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHYellowTheme) {
            _theme3.layer.borderColor = HexStringColor(@"FF7469").CGColor;
            _theme3.layer.borderWidth = 2;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme1.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme1.layer.borderWidth = 0;
//            }
        }else{
            _theme3.layer.borderColor = HexStringColor(@"F0F0F0").CGColor;
            _theme3.layer.borderWidth = 0;
        }
        [_theme3 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme3;
}

-(UIView *)theme4
{
    if (!_theme4) {
        _theme4 = [[UIView alloc] init];
        _theme4.backgroundColor = UIColorFromRGB(0xE8F2FF);
        _theme4.layer.cornerRadius  = 18;
        _theme4.clipsToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHBlueTheme) {
            _theme4.layer.borderColor = HexStringColor(@"FF7469").CGColor;
            _theme4.layer.borderWidth = 2;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme1.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme1.layer.borderWidth = 0;
//            }
        }else{
            _theme4.layer.borderColor = HexStringColor(@"F0F0F0").CGColor;
            _theme4.layer.borderWidth = 0;
        }
        [_theme4 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme4;
}

-(UIView *)theme5
{
    if (!_theme5) {
        _theme5 = [[UIView alloc] init];
        _theme5.backgroundColor = UIColorFromRGB(0xCFDFCC);
        _theme5.layer.cornerRadius  = 18;
        _theme5.clipsToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHGreenTheme) {
            _theme5.layer.borderColor = HexStringColor(@"FF7469").CGColor;
            _theme5.layer.borderWidth = 2;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme1.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme1.layer.borderWidth = 0;
//            }
        }else{
            _theme5.layer.borderColor = HexStringColor(@"F0F0F0").CGColor;
            _theme5.layer.borderWidth = 0;
        }
        [_theme5 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme5;
}

-(UIView *)theme6
{
    if (!_theme6) {
        _theme6 = [[UIView alloc] init];
        _theme6.layer.cornerRadius  = 18;
        _theme6.clipsToBounds = YES;
        _theme6.backgroundColor = UIColorFromRGB(0xFEF1F8);
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHPurpleTheme) {
            _theme6.layer.borderColor = HexStringColor(@"FF7469").CGColor;
            _theme6.layer.borderWidth = 2;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme1.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme1.layer.borderWidth = 0;
//            }
        }else{
            _theme6.layer.borderColor = HexStringColor(@"F0F0F0").CGColor;
            _theme6.layer.borderWidth = 0;
        }
        [_theme6 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme6;
}

-(void)changeTheme:(UITapGestureRecognizer *)tap
{
    if (tap.view == self.theme1) {
        [ZYHReadConfigManager sharedInstance].theme = ZYHWhiteTheme;
    }else if (tap.view == self.theme2) {
        [ZYHReadConfigManager sharedInstance].theme = ZYHBrownTheme;
    }else if (tap.view == self.theme3) {
        [ZYHReadConfigManager sharedInstance].theme = ZYHYellowTheme;
    }else if (tap.view == self.theme4) {
        [ZYHReadConfigManager sharedInstance].theme = ZYHBlueTheme;
    }else if (tap.view == self.theme5) {
        [ZYHReadConfigManager sharedInstance].theme = ZYHGreenTheme;
    }else {
        [ZYHReadConfigManager sharedInstance].theme = ZYHPurpleTheme;
    }
    
    NSMutableArray *tempMArray = [NSMutableArray array];
    [tempMArray addObject:self.theme1];
    [tempMArray addObject:self.theme2];
    [tempMArray addObject:self.theme3];
    [tempMArray addObject:self.theme4];
    [tempMArray addObject:self.theme5];
    [tempMArray addObject:self.theme6];
    for (UIView *view in tempMArray) {
        if (tap.view == view) {
            view.layer.borderColor = HexStringColor(@"FF7469").CGColor;
            view.layer.borderWidth = 2;
        } else {
            view.layer.borderColor = HexStringColor(@"F0F0F0").CGColor;
            view.layer.borderWidth = 0;
        }
    }
    [self DarkBtnDidClick];
    NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
    [ZYHReadConfigManager sharedInstance].OpenDarkstyle = NO;
    if (ReadConfigData != nil) {
        NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
        [NewDic setValue:@"No" forKey:@"OpenDarkstyle"];
        NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
        [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    if (ReadConfigData != nil) {
        NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
        if (tap.view == self.theme1) {
            [NewDic setValue:@"1" forKey:@"theme"];
        }else if (tap.view == self.theme2) {
            [NewDic setValue:@"2" forKey:@"theme"];
        }else if (tap.view == self.theme3) {
            [NewDic setValue:@"3" forKey:@"theme"];
        }else if (tap.view == self.theme4) {
            [NewDic setValue:@"4" forKey:@"theme"];
        }else if (tap.view == self.theme5) {
            [NewDic setValue:@"5" forKey:@"theme"];
        }else {
            [NewDic setValue:@"6" forKey:@"theme"];
        }
        NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
        [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    if (@available(iOS 13.0, *)) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;//黑色
    } else {
        // Fallback on earlier versions
    }
    
}

-(UIButton *)increaseFont
{
    if (!_increaseFont) {
        _increaseFont = [UIButton buttonWithType:UIButtonTypeCustom];
        [_increaseFont setImage:[UIImage imageNamed:@"ShortRead_icon_FontZJ"] forState:UIControlStateNormal];
        _increaseFont.layer.cornerRadius = 14.5;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _increaseFont.backgroundColor = HexStringColor(@"#3A3B3C");
        }else{
            _increaseFont.backgroundColor = HexStringColor(@"#F4F4F4");
        }
//        [_increaseFont addTarget:self action:@selector(changeFont:) forControlEvents:UIControlEventTouchUpInside];
        [_increaseFont addTarget:self action:@selector(touchDown:) forControlEvents:UIControlEventTouchDown];
        [_increaseFont addTarget:self action:@selector(touchUp:) forControlEvents:UIControlEventTouchUpOutside|UIControlEventTouchUpInside|UIControlEventTouchCancel];
    }
    return _increaseFont;
}
-(UIButton *)decreaseFont
{
    if (!_decreaseFont) {
        _decreaseFont = [UIButton buttonWithType:UIButtonTypeCustom];
        [_decreaseFont setImage:[UIImage imageNamed:@"ShortRead_icon_FontJS"] forState:UIControlStateNormal];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _decreaseFont.backgroundColor = HexStringColor(@"#3A3B3C");
        }else{
            _decreaseFont.backgroundColor = HexStringColor(@"#F4F4F4");
        }
        _decreaseFont.layer.cornerRadius = 14.5;
//        [_decreaseFont addTarget:self action:@selector(changeFont:) forControlEvents:UIControlEventTouchUpInside];
        [_decreaseFont addTarget:self action:@selector(touchDown:) forControlEvents:UIControlEventTouchDown];
        [_decreaseFont addTarget:self action:@selector(touchUp:) forControlEvents:UIControlEventTouchUpOutside|UIControlEventTouchUpInside|UIControlEventTouchCancel];
    }
    return _decreaseFont;
}
#pragma mark - 加减按钮点击响应
//单击逐次加减,长按连续加减
- (void)touchDown:(UIButton *)sender{
    if (sender == _increaseFont) {
        _ReadFonttimer = [NSTimer scheduledTimerWithTimeInterval:0.15 target:self selector:@selector(increaseFF) userInfo:nil repeats:YES];
    } else {
        _ReadFonttimer = [NSTimer scheduledTimerWithTimeInterval:0.15 target:self selector:@selector(decreaseFF) userInfo:nil repeats:YES];
    }
    [_ReadFonttimer fire];
}

- (void)increaseFF{
    if (floor([ZYHReadConfigManager sharedInstance].fontSize) == floor(kConfigMaxFontSize)) {
        return;
    }
    [ZYHReadConfigManager sharedInstance].fontSize++;
    _fontLab.text = [NSString stringWithFormat:@"%d",(int)[ZYHReadConfigManager sharedInstance].fontSize];
}
- (void)decreaseFF{
    if (floor([ZYHReadConfigManager sharedInstance].fontSize) == floor(kConfigMinFontSize)){
        return;
    }
    [ZYHReadConfigManager sharedInstance].fontSize--;
    _fontLab.text = [NSString stringWithFormat:@"%d",(int)[ZYHReadConfigManager sharedInstance].fontSize];
}

- (void)touchUp:(UIButton *)sender
{
    [self cleanTimer];
    NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
    if (ReadConfigData != nil) {
        NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
        [NewDic setValue:[NSString stringWithFormat:@"%f",[ZYHReadConfigManager sharedInstance].fontSize] forKey:@"fontSize"];
        NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
        [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (void)cleanTimer
{
    if (_ReadFonttimer.isValid)
    {
        [_ReadFonttimer invalidate];
        _ReadFonttimer = nil;
    }
}

-(UILabel *)fontLab
{
    if (!_fontLab) {
        _fontLab = [[UILabel alloc] init];
        _fontLab.font = kFont(12);
        _fontLab.textAlignment = 1;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _fontLab.textColor = HexStringColor(@"#909393");
        }else{
            _fontLab.textColor = HexStringColor(@"#333333");
        }
        
        _fontLab.text = [NSString stringWithFormat:@"%d",(int)[ZYHReadConfigManager sharedInstance].fontSize];
    }
    return _fontLab;
}

- (DuanPingListView *)DPListView {
    if (_DPListView == nil) {
        _DPListView = [[DuanPingListView alloc]initWithFrame:CGRectMake(0, screenHeight, screenWidth, screenHeight-143)];
        _DPListView.backgroundColor = [UIColor clearColor];
    }
    return _DPListView;
}

#pragma mark - 发送段评
- (UIView *)SendDuanPingView {
    if (!_SendDuanPingView) {
        _SendDuanPingView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, 284+SAFEAREABOTTOMHEIGHT)];
        _SendDuanPingView.backgroundColor = [UIColor whiteColor];
        [_SendDuanPingView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        UILabel * FXZLab = [[UILabel alloc]init];
        FXZLab.frame = CGRectMake(21, 14, 200, 25);
        FXZLab.text = Localized(@"取消", nil);
        FXZLab.font = kFont(18);
        [_SendDuanPingView addSubview:FXZLab];
        
        UILabel * FBZLab = [[UILabel alloc]init];
        FBZLab.frame = CGRectMake(LL_ScreenWidth-21-200, 14, 200, 25);
        FBZLab.textAlignment = 2;
        FBZLab.text = Localized(@"发表", nil);
        FBZLab.font = kFont(18);
        [_SendDuanPingView addSubview:FBZLab];
        
        UIButton * LeftCloseBtn = [[UIButton alloc]init];
        LeftCloseBtn.frame = CGRectMake(11, 9, 100, 35);
        [LeftCloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_SendDuanPingView addSubview:LeftCloseBtn];
        
        UIButton * RightFBBtn = [[UIButton alloc]init];
        RightFBBtn.frame = CGRectMake(LL_ScreenWidth-21-100, 9, 100, 35);
        [RightFBBtn addTarget:self action:@selector(ClickSendDP) forControlEvents:UIControlEventTouchUpInside];
        [_SendDuanPingView addSubview:RightFBBtn];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 57, LL_ScreenWidth, 1);
        [_SendDuanPingView addSubview:HeadWView];
        
        self.DuanPingtextView = [[UITextView alloc] initWithFrame:CGRectMake(19, 58+18, LL_ScreenWidth-38, 85)];
        self.DuanPingtextView.backgroundColor = [UIColor clearColor];
        //字体
        self.DuanPingtextView.font = kFont(18);
        //允许编辑
        self.DuanPingtextView.editable = YES;
        //用户交互     ///////若想有滚动条 不能交互 上为No，下为Yes
        self.DuanPingtextView.userInteractionEnabled = YES; ///d
        self.DuanPingtextView.delegate = self;
        [_SendDuanPingView addSubview:self.DuanPingtextView];
        
        self.DuanPingPlaceholderLabel = [[UILabel alloc]init];
        self.DuanPingPlaceholderLabel.text = Localized(@"说说你的想法吧～",nil);
        self.DuanPingPlaceholderLabel.frame = CGRectMake(23+2, 58+18+7, LL_ScreenWidth-42-4, 25);
        self.DuanPingPlaceholderLabel.numberOfLines = 0;
        self.DuanPingPlaceholderLabel.font = kFont(18);
        [_SendDuanPingView addSubview:self.DuanPingPlaceholderLabel];
        
        self.DuanPingNumberLab = [[UILabel alloc]init];
        self.DuanPingNumberLab.text = @"0/150";
        self.DuanPingNumberLab.frame = CGRectMake(21, 164, LL_ScreenWidth-42, 20);
        self.DuanPingNumberLab.textAlignment = 2;
        self.DuanPingNumberLab.font = kFont(14);
        [_SendDuanPingView addSubview:self.DuanPingNumberLab];
        
        UIView * YWBGView = [[UIView alloc]init];
        YWBGView.frame = CGRectMake(21, 195, LL_ScreenWidth-42, 67);
        [_SendDuanPingView addSubview:YWBGView];
        
        self.DuanPingYuanWenLab = [[UILabel alloc]init];
        self.DuanPingYuanWenLab.text = [NSString stringWithFormat:@"%@",self.DuanMessageDic[@"content"]];
        self.DuanPingYuanWenLab.font = kFont(14);
        self.DuanPingYuanWenLab.numberOfLines = 0;
        [YWBGView addSubview:self.DuanPingYuanWenLab];
        
        [self.DuanPingYuanWenLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(YWBGView).offset(13);
            make.left.equalTo(YWBGView).offset(22);
            make.width.equalTo(LL_ScreenWidth-86);
            make.height.lessThanOrEqualTo(@(41));
        }];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            FXZLab.textColor = HexStringColor(@"#909393");
            FBZLab.textColor = HexStringColor(@"#909393");
            HeadWView.backgroundColor = HexStringColor(@"#303030");
            YWBGView.backgroundColor = HexStringColor(@"#303030");
            _SendDuanPingView.backgroundColor = HexStringColor(@"#252727");
            self.DuanPingtextView.textColor = HexStringColor(@"#909393");
            self.DuanPingPlaceholderLabel.textColor = HexStringColor(@"#575757");
            self.DuanPingYuanWenLab.textColor = HexStringColor(@"#909393");
            self.DuanPingtextView.keyboardAppearance = UIKeyboardAppearanceDark;
        }else{
            FXZLab.textColor = HexStringColor(@"#909393");
            FBZLab.textColor = HexStringColor(@"#FF544C");
            HeadWView.backgroundColor = HexStringColor(@"#F1F1F1");
            YWBGView.backgroundColor = HexStringColor(@"#F5F5F5");
            _SendDuanPingView.backgroundColor = [UIColor whiteColor];
            self.DuanPingtextView.textColor = HexStringColor(@"#222222");
            self.DuanPingPlaceholderLabel.textColor = HexStringColor(@"#CCCCCC");
            self.DuanPingNumberLab.textColor = HexStringColor(@"#909393");
            self.DuanPingYuanWenLab.textColor = HexStringColor(@"#8C8C8C");
            self.DuanPingtextView.keyboardAppearance = UIKeyboardAppearanceLight;
        }
    }
    return _SendDuanPingView;
}

-(void)textViewDidChange:(UITextView *)textView
{
    if (textView.text.length == 0) {
        self.DuanPingPlaceholderLabel.text = Localized(@"说说你的想法吧～",nil);
        self.DuanPingNumberLab.text = @"0/150";
    }else{
        self.DuanPingPlaceholderLabel.text = @"";
        self.DuanPingNumberLab.text = [NSString stringWithFormat:@"%lu/150",(unsigned long)textView.text.length];
    }
}

- (void)ClickSendDP{
    [self.DuanPingtextView endEditing:YES];
    if (_DuanPingtextView.text.length==0) {
        return;
    }
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools PostBriefSendcommentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",_BookID],@"cid":[NSString stringWithFormat:@"%@",self.NowChapterDetailsModel.chapterid],@"did":[NSString stringWithFormat:@"%@",self.DuanMessageDic[@"id"]],@"content": _DuanPingtextView.text} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
        if (model.success) {
            [self maskBtnDidClick];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@成功", NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil)] toView:self.view];
            [self PostDuanPingShuLiang];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}
#pragma mark - 配音页面
- (UIView *)DuanLuoPeiYinView {
    if (!_DuanLuoPeiYinView) {
        _DuanLuoPeiYinView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, screenHeight-143)];
        _DuanLuoPeiYinView.backgroundColor = [UIColor whiteColor];
        [_DuanLuoPeiYinView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        UILabel * FXZLab = [[UILabel alloc]init];
        FXZLab.frame = CGRectMake(0, 14, screenWidth, 25);
        FXZLab.text = Localized(@"段落配音", nil);
        FXZLab.font = kFont(18);
        FXZLab.textAlignment = 1;
        [_DuanLuoPeiYinView addSubview:FXZLab];
        
        UIButton * LeftCloseBtn = [[UIButton alloc]init];
        LeftCloseBtn.frame = CGRectMake(21, 17, 24, 24);
        [LeftCloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_DuanLuoPeiYinView addSubview:LeftCloseBtn];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 57, LL_ScreenWidth, 1);
        [_DuanLuoPeiYinView addSubview:HeadWView];
        
        self.PeiYinYuanWenLab = [[UILabel alloc]init];
        self.PeiYinYuanWenLab.text = [NSString stringWithFormat:@"%@",self.DuanMessageDic[@"content"]];
        self.PeiYinYuanWenLab.font = kFont(18);
        self.PeiYinYuanWenLab.numberOfLines = 0;
        [_DuanLuoPeiYinView addSubview:self.PeiYinYuanWenLab];
        
        [self.PeiYinYuanWenLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_DuanLuoPeiYinView).offset(58+16);
            make.left.equalTo(_DuanLuoPeiYinView).offset(21);
            make.width.equalTo(LL_ScreenWidth-42);
            make.height.lessThanOrEqualTo(screenHeight-143-74-129-LL_TabbarSafeBottomMargin-50);
        }];
        
        self.PeiYinTimeLab = [[UILabel alloc]init];
        self.PeiYinTimeLab.textAlignment = 1;
        self.PeiYinTimeLab.text = @"00:00";
        self.PeiYinTimeLab.font = BoldFont(36);
        self.PeiYinTimeLab.frame = CGRectMake(21, screenHeight-143-129-LL_TabbarSafeBottomMargin-50, LL_ScreenWidth-42, 50);
        [_DuanLuoPeiYinView addSubview:self.PeiYinTimeLab];
        
        _ZCLab = [[UILabel alloc]init];
        _ZCLab.frame = CGRectMake(0, screenHeight-143-129-LL_TabbarSafeBottomMargin+4, LL_ScreenWidth, 17);
        _ZCLab.text = Localized(@"最长2分钟", nil);
        _ZCLab.font = kFont(12);
        _ZCLab.textAlignment = 1;
        [_DuanLuoPeiYinView addSubview:_ZCLab];
        
        _LZZView = [[UIView alloc]init];
        _LZZView.frame = CGRectMake(0, screenHeight-143-129-LL_TabbarSafeBottomMargin+4, LL_ScreenWidth, 17);
        [_DuanLuoPeiYinView addSubview:_LZZView];
        _LZZView.hidden = YES;
        
        UILabel *LZZLab = [[UILabel alloc]init];
        LZZLab.frame = CGRectMake(7, screenHeight-143-129-LL_TabbarSafeBottomMargin+4, LL_ScreenWidth, 17);
        LZZLab.text = Localized(@"录制中", nil);
        LZZLab.font = kFont(12);
        LZZLab.textAlignment = 1;
        [_LZZView addSubview:LZZLab];
        [LZZLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.LZZView);
            make.centerX.equalTo(self.LZZView).offset(7);
            make.height.equalTo(17);
        }];
        UIView * RedView = [[UIView alloc]init];
        RedView.backgroundColor = HexStringColor(@"#FF544C");
        RedView.layer.cornerRadius = 4;
        [_LZZView addSubview:RedView];
        [RedView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.LZZView);
            make.right.equalTo(LZZLab.mas_left).offset(-6);
            make.width.equalTo(8);
            make.height.equalTo(8);
        }];
        
        _PeiYinLeftBtnView = [[UIView alloc]init];
        _PeiYinLeftBtnView.frame = CGRectMake(0, screenHeight-143-108-LL_TabbarSafeBottomMargin-49, 96, 49);
        _PeiYinLeftBtnView.backgroundColor = [UIColor clearColor];
        [_DuanLuoPeiYinView addSubview:_PeiYinLeftBtnView];
        
        UIImageView * LiMV = [[UIImageView alloc]init];
        LiMV.frame = CGRectMake(37, 0, 22, 22);
        [_PeiYinLeftBtnView addSubview:LiMV];
        
        UILabel * CLLab = [[UILabel alloc]init];
        CLLab.frame = CGRectMake(0, 32, 96, 17);
        CLLab.text = Localized(@"重录", nil);
        CLLab.font = kFont(12);
        CLLab.textAlignment = 1;
        [_PeiYinLeftBtnView addSubview:CLLab];
        
        UIButton * CLBtn = [[UIButton alloc]init];
        CLBtn.frame = CGRectMake(0, 0, 96, 49);
        [CLBtn addTarget:self action:@selector(ClickCL) forControlEvents:UIControlEventTouchUpInside];
        [_PeiYinLeftBtnView addSubview:CLBtn];
        
        _PeiYinRightBtnView = [[UIView alloc]init];
        _PeiYinRightBtnView.frame = CGRectMake(LL_ScreenWidth-96, screenHeight-143-108-LL_TabbarSafeBottomMargin-49, 96, 49);
        _PeiYinRightBtnView.backgroundColor = [UIColor clearColor];
        [_DuanLuoPeiYinView addSubview:_PeiYinRightBtnView];
        
        _PeiYinRightPlayImgView = [[UIImageView alloc]init];
        _PeiYinRightPlayImgView.frame = CGRectMake(37, 0, 22, 22);
        [_PeiYinRightBtnView addSubview:_PeiYinRightPlayImgView];
        
        UILabel * STLab = [[UILabel alloc]init];
        STLab.frame = CGRectMake(0, 32, 96, 17);
        STLab.text = Localized(@"试听", nil);
        STLab.font = kFont(12);
        STLab.textAlignment = 1;
        [_PeiYinRightBtnView addSubview:STLab];
        
        UIButton * STBtn = [[UIButton alloc]init];
        STBtn.frame = CGRectMake(0, 0, 96, 49);
        [STBtn addTarget:self action:@selector(ClickSTBtn:) forControlEvents:UIControlEventTouchUpInside];
        STBtn.selected = NO;
        [_PeiYinRightBtnView addSubview:STBtn];
        
        _PeiYinLeftBtnView.hidden = YES;
        _PeiYinRightBtnView.hidden = YES;
        
        _PeiYinBtn = [[UIButton alloc]init];
        [_PeiYinBtn setTitle:Localized(@"点击配音", nil) forState:UIControlStateNormal];
        [_PeiYinBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        _PeiYinBtn.titleLabel.font = BoldFont(18);
        _PeiYinBtn.backgroundColor = HexStringColor(@"#FF544C");
        _PeiYinBtn.layer.cornerRadius = 20;
        _PeiYinBtn.layer.masksToBounds = YES;
        _PeiYinBtn.frame = CGRectMake(35, screenHeight-143-30-LL_TabbarSafeBottomMargin-40, LL_ScreenWidth-70, 40);
        _PeiYinBtn.selected = NO;
        [_PeiYinBtn addTarget:self action:@selector(ClickPYBtn:) forControlEvents:UIControlEventTouchUpInside];
        [_DuanLuoPeiYinView addSubview:_PeiYinBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _DuanLuoPeiYinView.backgroundColor = HexStringColor(@"#252727");
            FXZLab.textColor = HexStringColor(@"#909393");
            [LeftCloseBtn setImage:[UIImage imageNamed:@"DuanPing_icon_XLJT_Night"] forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#303030");
            self.PeiYinYuanWenLab.textColor = HexStringColor(@"#909393");
            self.PeiYinTimeLab.textColor = HexStringColor(@"#909393");
            _ZCLab.textColor = HexStringColor(@"#909393");
            LiMV.image = [UIImage imageNamed:@"DuanPing_icon_PYCH_Night"];
            _PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYBF_Night"];
            CLLab.textColor = HexStringColor(@"#909393");
            STLab.textColor = HexStringColor(@"#909393");
        }else{
            _DuanLuoPeiYinView.backgroundColor = [UIColor whiteColor];
            FXZLab.textColor = HexStringColor(@"#333333");
            [LeftCloseBtn setImage:[UIImage imageNamed:@"DuanPing_icon_XLJT"] forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#F1F1F1");
            self.PeiYinYuanWenLab.textColor = HexStringColor(@"#333333");
            self.PeiYinTimeLab.textColor = HexStringColor(@"#333333");
            _ZCLab.textColor = HexStringColor(@"#909393");
            LiMV.image = [UIImage imageNamed:@"DuanPing_icon_PYCH"];
            _PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYBF"];
            CLLab.textColor = HexStringColor(@"#333333");
            STLab.textColor = HexStringColor(@"#333333");
        }
        
        __weak typeof(self) weakSelf = self;
        //录音完成回调
        [DPAudioRecorder sharedInstance].audioRecorderFinishRecording = ^(NSData *data, NSUInteger audioTimeLength) {
            [weakSelf stopTimer];
            weakSelf.LYWJData = data;
        };
        
        //录音开始回调
        [DPAudioRecorder sharedInstance].audioStartRecording = ^(BOOL isRecording) {
            [weakSelf startTimer];
        };
        
        //录音失败回调
        [DPAudioRecorder sharedInstance].audioRecordingFail = ^(NSString *reason) {
            
        };
        
    }
    return _DuanLuoPeiYinView;
}

- (void)ClickPYBtn:(UIButton *)Btn{
    if (Btn.selected == NO) {
        //开始录音
        [[DPAudioRecorder sharedInstance] startRecording];
//        [_PeiYinBtn setTitle:Localized(@"点击配音", nil) forState:UIControlStateNormal];
        [_PeiYinBtn setTitle:@"" forState:UIControlStateNormal];
        [_PeiYinBtn setImage:[UIImage imageNamed:@"DuanPing_icon_PYBtn_Stop"] forState:UIControlStateNormal];
        _PeiYinBtn.selected = YES;
        _LZZView.hidden = NO;
        _ZCLab.hidden = YES;
    }else{
        if (self.PeiYinLeftBtnView.hidden == YES) {
            [[DPAudioRecorder sharedInstance] stopRecording];
            [_PeiYinBtn setTitle:Localized(@"发布", nil) forState:UIControlStateNormal];
            [_PeiYinBtn setImage:nil forState:UIControlStateNormal];
            _PeiYinBtn.selected = YES;
            _PeiYinLeftBtnView.hidden = NO;
            _PeiYinRightBtnView.hidden = NO;
            _LZZView.hidden = YES;
            _ZCLab.hidden = NO;
        }else{
            [self maskBtnDidClick];
            [self FSPYWJ];
        }
    }
}

- (void)ClickCL{
    [[DPAudioRecorder sharedInstance] startRecording];
    [_PeiYinBtn setTitle:@"" forState:UIControlStateNormal];
    [_PeiYinBtn setImage:[UIImage imageNamed:@"DuanPing_icon_PYBtn_Stop"] forState:UIControlStateNormal];
    _PeiYinBtn.selected = YES;
    
    _PeiYinLeftBtnView.hidden = YES;
    _PeiYinRightBtnView.hidden = YES;
}

- (void)ClickSTBtn:(UIButton *)Btn{
    if (Btn.selected == NO) {
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYZT_Night"];
        }else{
            _PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYZT"];
        }
        [[DPAudioPlayer sharedInstance] startPlayWithData:self.LYWJData];
        Btn.selected = YES;
        [DPAudioPlayer sharedInstance].playComplete = ^{
            NSLog(@"播放完成");
            Btn.selected = NO;
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                self.PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYBF_Night"];
            }else{
                self.PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYBF"];
            }
        };
    }else{
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYBF_Night"];
        }else{
            _PeiYinRightPlayImgView.image = [UIImage imageNamed:@"DuanPing_icon_PYBF"];
        }
        [[DPAudioPlayer sharedInstance] stopPlaying];
        Btn.selected = NO;
    }
}

- (void)FSPYWJ{
    if (!self.LYWJData) {
        return;
    }
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:self.LYWJData forKey:@"voice"];
    [params setObject:[NSString stringWithFormat:@"%f", self.LuYinTime] forKey:@"len"];
    [params setObject:[NSString stringWithFormat:@"%@",self.BookID] forKey:@"bid"];
    [params setObject:[NSString stringWithFormat:@"%@",self.NowChapterDetailsModel.chapterid] forKey:@"cid"];
    [params setObject:[NSString stringWithFormat:@"%@",self.DuanMessageDic[@"id"]] forKey:@"did"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools PostBriefSendvoiceWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@成功", NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil)] toView:self.view];
            [self PostDuanPingShuLiang];
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}


#pragma mark 计时器相关
- (NSTimer *)LYtimer{
    if (!_LYtimer){
        _LYtimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(fire:) userInfo:nil repeats:YES];
    }
    return _LYtimer;
}

- (void)fire:(NSTimer *)timer{
    self.LuYinTime += 1;
    if(_LuYinTime >= 120){
        [self stopTimer];
    }
    if(_LuYinTime < 10){
        self.PeiYinTimeLab.text = [NSString stringWithFormat:@"0:0%.0f",_LuYinTime];
    }else if(_LuYinTime < 60){
        self.PeiYinTimeLab.text = [NSString stringWithFormat:@"0:%.0f",_LuYinTime];
    }else {
        self.PeiYinTimeLab.text = [NSString stringWithFormat:@"%d:%d",(int)_LuYinTime/60,(int)_LuYinTime%60];
    }
    
}

- (void)startTimer{
    [self.LYtimer invalidate];
    self.LYtimer = nil;
    self.LuYinTime = 0;
    [self.LYtimer fire];
}

- (void)stopTimer{
    [self.LYtimer invalidate];
    self.LYtimer = nil;
}


- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, 49+SAFEAREABOTTOMHEIGHT)];
        _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
        _bottomView.layer.shadowOffset = CGSizeMake(0,-3);
        _bottomView.layer.shadowRadius = 12;
        _bottomView.layer.shadowOpacity = 1;
        
        UIView * TexBgview = [[UIView alloc]init];
        TexBgview.frame = CGRectMake(16, 8, LL_ScreenWidth-16-92, 34);
        TexBgview.layer.cornerRadius = 17;
        TexBgview.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        TexBgview.layer.borderWidth = 1;
        TexBgview.layer.masksToBounds = YES;
        [_bottomView addSubview:TexBgview];
        
        _NametextF = [[UITextField alloc]init];
        _NametextF.textColor = HexStringColor(@"#212121");
        _NametextF.font = kFont(14);
        _NametextF.placeholder = Localized(@"addCommentTitle", nil);
        _NametextF.userInteractionEnabled = YES;
        _NametextF.frame = CGRectMake(24, 0, LL_ScreenWidth-16-92-24-17, 34);
        _NametextF.delegate = self;
        
        [TexBgview addSubview:_NametextF];
        
        UIButton *composeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        composeButton.frame = CGRectMake(CGRectGetMaxX(TexBgview.frame) + 24, 11, 52, 28);
        composeButton.backgroundColor = UIColorFromRGB(0xFF7C76);
        composeButton.layer.masksToBounds = YES;
        composeButton.layer.cornerRadius = 4;
        composeButton.titleLabel.font = kFont(14);
        [composeButton setTitle:NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil) forState:UIControlStateNormal];
        [composeButton addTarget:self action:@selector(clickCompose) forControlEvents:UIControlEventTouchUpInside];
        composeButton.enabled = NO;
        [_bottomView addSubview:composeButton];
        _composeButton = composeButton;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _bottomView.backgroundColor = HexStringColor(@"#252727");
            self.NametextF.textColor = HexStringColor(@"#909393");
            self.NametextF.keyboardAppearance = UIKeyboardAppearanceDark;
        }else{
            _bottomView.backgroundColor = [UIColor whiteColor];
            self.NametextF.textColor = HexStringColor(@"#222222");
            self.NametextF.keyboardAppearance = UIKeyboardAppearanceLight;
        }
    }
    return _bottomView;
}

- (void)clickCompose {
    [self.view endEditing:YES];
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools addCommentWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_BookID], @"content": _NametextF.text,@"chapterid":[NSString stringWithFormat:@"%@",self.NowChapterDetailsModel.chapterid]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        BaseModel *model = json;
        if (model.success) {
            self.NametextF.text = @"";
            [self maskBtnDidClick];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@成功", NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil)] toView:nil];
            
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

- (void)keyboardWillShow:(NSNotification *)notification {
    CGRect keyboardFrame = [[notification.userInfo valueForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
        CGRect frame = self.bottomView.frame;
        frame.origin.y = screenHeight - keyboardFrame.size.height - frame.size.height;
        self.bottomView.frame = frame;
        
        CGRect Sendframe = self.SendDuanPingView.frame;
        Sendframe.origin.y = screenHeight - keyboardFrame.size.height - Sendframe.size.height;
        self.SendDuanPingView.frame = Sendframe;
    }];
}

- (void)keyboardWillHide:(NSNotification *)notification {
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
        CGRect frame = self.bottomView.frame;
        frame.origin.y = screenHeight - frame.size.height;
        self.bottomView.frame = frame;
        
        CGRect Sendframe = self.SendDuanPingView.frame;
        Sendframe.origin.y = screenHeight - Sendframe.size.height;
        self.SendDuanPingView.frame = Sendframe;
    }];
}

#pragma mark -
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    //string就是此时输入的那个字符
    //得到输入框的内容
    if (textField == self.NametextF) {
        NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        if (toBeString.length>0) {
            _composeButton.enabled = YES;
        }else{
            _composeButton.enabled = NO;
        }
    }
    
    return YES;
}

- (UIView *)FXView{
    if (_FXView == nil) {
        _FXView = [[UIView alloc]init];
        _FXView.backgroundColor = [UIColor whiteColor];
        _FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
        [_FXView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        UILabel * FXZLab = [[UILabel alloc]init];
        FXZLab.frame = CGRectMake(28, 18, 200, 20);
        
        FXZLab.text = Localized(@"分享至", nil);
        FXZLab.font = kFont(14);
        [_FXView addSubview:FXZLab];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 248, LL_ScreenWidth, 1);
        [_FXView addSubview:HeadWView];
        
        UIButton* CloseBtn = [[UIButton alloc] init];
        [CloseBtn setTitle:Localized(@"取消", nil) forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        CloseBtn.frame = CGRectMake(0, 248, LL_ScreenWidth, 36+25);
        [CloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_FXView addSubview:CloseBtn];
        //,@"BookCase_FXicon_Line"
        NSArray *imgnamearr1 = @[@"BookCase_FXicon_QQ",@"BookCase_FXicon_WX",@"BookCase_FXicon_PYQ",@"BookCase_FXicon_WB",@"BookCase_FXicon_FB",@"BookCase_FXicon_LJ"];
        //,Localized(@"LINE", nil)
        NSArray *labelnamearr1 = @[Localized(@"QQ", nil),Localized(@"微信", nil),Localized(@"朋友圈", nil),Localized(@"微博", nil),Localized(@"Facebook", nil),Localized(@"复制链接", nil)];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            imgnamearr1 = @[@"DuanPing_icon_FXQQ",@"DuanPing_icon_FXWX",@"DuanPing_icon_FXPYQ",@"DuanPing_icon_FXWB",@"DuanPing_icon_FXFacebook",@"DuanPing_icon_FXWebLJ"];
            FXZLab.textColor = HexStringColor(@"#909393");
            [CloseBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#303030");
            _FXView.backgroundColor = HexStringColor(@"#252727");
        }else{
            imgnamearr1 = @[@"BookCase_FXicon_QQ",@"BookCase_FXicon_WX",@"BookCase_FXicon_PYQ",@"BookCase_FXicon_WB",@"BookCase_FXicon_FB",@"BookCase_FXicon_LJ"];
            FXZLab.textColor = HexStringColor(@"#212121");
            [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#F7F7F7");
            _FXView.backgroundColor = [UIColor whiteColor];
        }
        
        for (int i = 0; i<imgnamearr1.count; i++) {
            UIView * GNView = [[UIView alloc]init];
            GNView.frame = CGRectMake(i*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 50, LL_ScaleWidth(95.5), 95);
            [_FXView addSubview:GNView];
            if (i>3) {
                GNView.frame = CGRectMake((i-4)*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 148, LL_ScaleWidth(95.5), 95);
            }
            
            UIImageView * GNImgV = [[UIImageView alloc]init];
            GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
            [GNView addSubview:GNImgV];
            [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(10);
                make.centerX.equalTo(GNView);
                make.height.equalTo(44);
                make.width.equalTo(44);
            }];
            
            UILabel * CYGNLab = [[UILabel alloc]init];
            CYGNLab.frame = CGRectMake(0, 65, LL_ScaleWidth(95.5), 20);
            CYGNLab.text = labelnamearr1[i];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                CYGNLab.textColor = HexStringColor(@"#909393");
            }else{
                CYGNLab.textColor = HexStringColor(@"#212121");
            }
            CYGNLab.font = kFont(12);
            CYGNLab.textAlignment = 1;
            [GNView addSubview:CYGNLab];

            UIButton * ClickGNBtn = [[UIButton alloc]init];
            ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(95.5), 95);
            ClickGNBtn.tag = i;
            [ClickGNBtn addTarget:self action:@selector(ClickFX:) forControlEvents:UIControlEventTouchUpInside];
            [GNView addSubview:ClickGNBtn];
        }
    }
    return _FXView;
}

#pragma mark 分享
- (void)ClickFX:(UIButton *)Btn{
    [self maskBtnDidClick];
    if (Btn.tag == 0) {//qq
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/?d=%@",self.BookID,self.DuanMessageDic[@"content"]];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/?d=%@",self.BookID,self.DuanMessageDic[@"content"]];
        }
        utf8String = AFPercentEscapedStringFromString(utf8String);
        NSString *title = self.BookMessageModel.title;
        NSString *description = self.BookMessageModel.shortIntro;
        NSData *previewImageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.BookMessageModel.cover]]]],1);
        QQApiNewsObject *newsObj = [QQApiNewsObject
                                        objectWithURL:[NSURL URLWithString:utf8String]
                                        title:title
                                        description:description
                                        previewImageData:previewImageData];
        SendMessageToQQReq *req = [SendMessageToQQReq reqWithContent:newsObj];
        //将内容分享到qq
        [QQShareManager handleQQShareWith:req];
    }else if (Btn.tag == 1) {//wx
        if ([WXApi isWXAppInstalled] && [WXApi isWXAppSupportApi]) {
            //message是多媒体分享(链接/网页/图片/音乐各种)
            //text是分享文本,两者只能选其一
            SendMessageToWXReq *req = [[SendMessageToWXReq alloc] init];
            WXMediaMessage *message = [WXMediaMessage message];
            message.title = self.BookMessageModel.title;
            message.description = self.BookMessageModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.BookMessageModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.BookMessageModel._id]);
                ext.extInfo = self.BookMessageModel.title;
            }else{
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.BookMessageModel._id]);
                ext.extInfo = self.BookMessageModel.title;
            }
            message.mediaObject = ext;
            //默认是Session分享给朋友,Timeline是朋友圈,Favorite是收藏
            req.scene = WXSceneSession;
            [WXApi sendReq:req completion:^(BOOL success) {
            }];
          } else {
              [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
          }
    }else if (Btn.tag == 2) {//pyq
        if ([WXApi isWXAppInstalled] && [WXApi isWXAppSupportApi]) {
            //message是多媒体分享(链接/网页/图片/音乐各种)
            //text是分享文本,两者只能选其一
            SendMessageToWXReq *req = [[SendMessageToWXReq alloc] init];
            WXMediaMessage *message = [WXMediaMessage message];
            message.title = self.BookMessageModel.title;
            message.description = self.BookMessageModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.BookMessageModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
//                ext.url = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.BookMessageModel._id]);
                ext.extInfo = self.BookMessageModel.title;
            }else{
//                ext.url = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.BookMessageModel._id]);
                ext.extInfo = self.BookMessageModel.title;
            }
            message.mediaObject = ext;
            //默认是Session分享给朋友,Timeline是朋友圈,Favorite是收藏
            req.scene = WXSceneTimeline;
            [WXApi sendReq:req completion:^(BOOL success) {
            }];
          } else {
              [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
          }
    }else if (Btn.tag == 3) {//wb
//        WBAuthorizeRequest *request = [WBAuthorizeRequest request];
//        request.redirectURI = @"http://";
//        request.scope = @"all";
//        request.userInfo = @{@"SSO_From": @"SendMessageToWeiboViewController",
//                                 @"Other_Info_1": [NSNumber numberWithInt:123],
//                                 @"Other_Info_2": @[@"obj1", @"obj2"],
//                                 @"Other_Info_3": @{@"key1": @"obj1", @"key2": @"obj2"}};
//        [WeiboSDK sendRequest:request completion:^(BOOL success) {
//        }];
        if (![WeiboSDK isWeiboAppInstalled]) {
            [MBProgressHUD an_showMessage:Localized(@"未安装微博", nil) toView:self.view];
        }else {
            WBMessageObject *message = [WBMessageObject message];
            NSString *utf8String;
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.BookMessageModel._id];
            }else{
                utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.BookMessageModel._id];
            }
            utf8String = AFPercentEscapedStringFromString(utf8String);
//            message.text = self.SelectModel.title;
            message.text = utf8String;
            WBImageObject *imageObject = [WBImageObject object];
            imageObject.imageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.BookMessageModel.cover]]]], 1.0);
            message.imageObject = imageObject;
            
            WBSendMessageToWeiboRequest *request = [WBSendMessageToWeiboRequest requestWithMessage:message];
            [WeiboSDK sendRequest:request completion:^(BOOL success) {
            }];
        }
    }else if (Btn.tag == 4) {//fb
        FBSDKShareLinkContent *content = [[FBSDKShareLinkContent alloc] init];
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.BookMessageModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.BookMessageModel._id];
        }
        utf8String = AFPercentEscapedStringFromString(utf8String);
        content.contentURL = [NSURL URLWithString:utf8String];
//        content.imageURL = [NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.SelectModel.cover]];
//        content.contentDescription = self.SelectModel.shortIntro;
//        content.contentTitle = self.SelectModel.title;

        
//        FBSDKShareDialog *dialog = [[FBSDKShareDialog alloc] initWithViewController:self content:content delegate:self];
        FBSDKShareDialog *dialog = [FBSDKShareDialog dialogWithViewController:self withContent:content delegate:self];
        dialog.shareContent = content;
        dialog.fromViewController = self;
        dialog.delegate = self;
        dialog.mode = FBSDKShareDialogModeNative;
        [dialog show];
    }else if (Btn.tag == 5) {//lj
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.BookMessageModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.BookMessageModel._id];
        }
        utf8String = AFPercentEscapedStringFromString(utf8String);
        NSArray *items = @[utf8String];
        [self mq_share:items target:self];
    }else if (Btn.tag == 6) {
        
    }else {
        
    }
}

#pragma mark - FaceBook Share Delegate
- (void)sharer:(id<FBSDKSharing>)sharer didCompleteWithResults:(NSDictionary *)results {
    NSString *postId = results[@"postId"];
    FBSDKShareDialog *dialog = (FBSDKShareDialog *)sharer;
    if (dialog.mode == FBSDKShareDialogModeBrowser && (postId == nil || [postId isEqualToString:@""])) {
        // 如果使用webview分享的，但postId是空的，
        // 这种情况是用户点击了『完成』按钮，并没有真的分享
        NSLog(@"Cancel");
    } else {
        NSLog(@"Success");
    }
    
}

- (void)sharer:(id<FBSDKSharing>)sharer didFailWithError:(NSError *)error {
    FBSDKShareDialog *dialog = (FBSDKShareDialog *)sharer;
    if (error == nil && dialog.mode == FBSDKShareDialogModeNative) {
        // 如果使用原生登录失败，但error为空，那是因为用户没有安装Facebook app
        // 重设dialog的mode，再次弹出对话框
        dialog.mode = FBSDKShareDialogModeBrowser;
        [dialog show];
    } else {
        NSLog(@"Failure");
    }
}

- (void)sharerDidCancel:(id<FBSDKSharing>)sharer {
    NSLog(@"Cancel");
}

-(void)mq_share:(NSArray *)items target:(id)target{
    if (items.count == 0 || target == nil) {
        return;
    }
    UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];
    if (@available(iOS 11.0, *)) {//UIActivityTypeMarkupAsPDF是在iOS 11.0 之后才有的
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail,UIActivityTypeOpenInIBooks,UIActivityTypeMarkupAsPDF];
    } else if (@available(iOS 9.0, *)) {//UIActivityTypeOpenInIBooks是在iOS 9.0 之后才有的
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail,UIActivityTypeOpenInIBooks];
    }else {
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail];
    }
    activityVC.completionWithItemsHandler = ^(UIActivityType  _Nullable activityType, BOOL completed, NSArray * _Nullable returnedItems, NSError * _Nullable activityError) {
        if (completed) {
            //            MQLog(@">>>>>success");
        }else {
            //            MQLog(@">>>>>faild");
        }
    };
    //这儿一定要做iPhone与iPad的判断，因为这儿只有iPhone可以present，iPad需pop，所以这儿actVC.popoverPresentationController.sourceView = self.view;在iPad下必须有，不然iPad会crash，self.view你可以换成任何view，你可以理解为弹出的窗需要找个依托。
    //    UIViewController *vc = target;
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        activityVC.popoverPresentationController.sourceView = self.view;
        [self presentViewController:activityVC animated:YES completion:nil];
    } else {
        [self presentViewController:activityVC animated:YES completion:nil];
    }
}



- (UIView *)FXToFriendView{
    if (_FXToFriendView == nil) {
        _FXToFriendView = [[UIView alloc]init];
        _FXToFriendView.backgroundColor = [UIColor clearColor];
        _FXToFriendView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight);
    }
    return _FXToFriendView;
}

@end
