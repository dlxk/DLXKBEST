//
//  ZYHBookReadViewController.m
//  DLXK
//
//  Created by dlxk on 2021/6/10.
//

#import "ZYHBookReadViewController.h"
#import "DZMCoverController.h"
#import "ReadViewScrollController.h"
#import "ReaderMoreSettingTableViewController.h"
#import "ReadBottomMoreSettingViewController.h"
#import "UserInformationViewController.h"
#import "ReadFirstPageViewController.h"
#import "ZYHReadBookContentViewController.h"
#import "ReadLastPageViewController.h"
#import "BookChapterListModel.h"

#import "BUDExpressFeedViewController.h"

#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKShareKit/FBSDKShareKit.h>
#import <TencentOpenAPI/TencentOAuth.h> //导入头文件
#import "WXApi.h"
#import "WXApiManager.h"
#import "WeiboSDK.h"
#import "QQShareManager.h"

#import "DuanPingListView.h"

//#import "UINavigationController+FDFullscreenPopGesture.h"
#import "ZYHReadPageView.h"
#import "ZYHCharpterManager.h"
#import "ZYHMenuView.h"
#import "CatalogView.h"
#import "ZYHReadDownloadView.h"
#import "KVOController.h"
#import "NewBookGiftView.h"
#import "ZYHReadChooseFontView.h"

#import "BookChapterDBRLMObject.h"
#import "BookReadRecordDBRLMObject.h"
#import "BrowsingHistoryDBRLMObject.h"

#import "BookDetailsViewController.h"
#import "LSYBatchSubscribeViewController.h"
#import "BulkSubscriptionViewController.h"
#import "RechargeViewController.h"
#import "NoLoginRechargeViewController.h"
#import "LoginViewController.h"
#import "ChapterReviewsViewController.h"

#import "LSYSubscribeModel.h"
//#import "RDReadParser.h"    ZYHReadPageView
//#import "RDReadController.h"    ZYHReadBookContentViewController
//#import "RDCharpterDataManager.h" BookChapterDBRLMObject
//#import "RDReadRecordManager.h"
//#import "RDCharpterManager.h"   ZYHCharpterManager
//#import "RDMenuView.h"        ZYHMenuView
//#import "RDReadCatalogCell.h"
//#import "RDReadCatalogView.h"
//#import "RDReadProgressView.h"
//#import "RDReadConfigManager.h"  ZYHReadConfigManager
//#import "RDReadSetView.h"
//#import "RDDownloadController.h"
//#import "RDHistoryRecordManager.h"
//#import "RDCacheModel.h"
//#import "RDForceUpdateApi.h"
//#import "RDCheckApi.h"
//#import "RDCharpterApi.h"

#import "ZHPageViewController.h"

#import "DPAudioRecorder.h"
#import "DPAudioPlayer.h"

#import <AppTrackingTransparency/AppTrackingTransparency.h>

@import GoogleMobileAds;


@implementation UIPageViewController (EnlargeTapRegion)
-(BOOL) gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch{
    if ([gestureRecognizer isKindOfClass:[UITapGestureRecognizer class]]) {
        return NO;
    }
    return YES;
}
@end


@interface RDReadPageView : UIView
@property (nonatomic,strong) UIView *brightnessView;
@end

@implementation RDReadPageView
-(void)addSubview:(UIView *)view
{
    if (view != self.brightnessView && self.brightnessView) {
        NSInteger index = [self.subviews indexOfObject:self.brightnessView];
        if (index != NSNotFound) {
            [self insertSubview:view atIndex:index];
        }
        else{
            [super addSubview:view];
        }
    }
    else{
        [super addSubview:view];
    }
}
@end

#define kAdPages 10
@interface ZYHBookReadViewController ()<ZYHReadBookContentControllerDelegate,LSYReadViewControllerDelegate,ZYHMenuViewDelegate,ZYHCatalogViewDelegate,ReadFirstPageViewControllerDelegate,UIPageViewControllerDelegate,UIPageViewControllerDataSource,DZMCoverControllerDelegate,UIGestureRecognizerDelegate,UITextFieldDelegate,ReadViewScrollControllerDelegate,BUDExpressFeedViewControllerDelegate,FBSDKSharingDelegate,UITextViewDelegate,GADNativeAdLoaderDelegate>

@property (nonatomic,strong) ZHPageViewController *pageViewController;

@property (nonatomic,strong) DZMCoverController *coverController;

@property (nonatomic,strong) ReadViewScrollController *scrollController;

//简短的章节信息，不包含内容
@property (nonatomic,copy) NSArray <BookChapterDetailsModel *>*charpterDBs;
//章节id数组，排序和上面那个数组一样，通过取下标的方法定位章节位置
@property (nonatomic,copy) NSArray *charpterIDsArr;

@property (nonatomic,strong) UIView *brightnessView;

@property (nonatomic,strong) ZYHMenuView *menuView;
//侧边栏背景
@property (nonatomic,strong) CatalogView * catalogView;
//用户翻到第几页，用来记录展示广告的页数
@property (nonatomic,assign) NSInteger userPages;
//当前阅读的章节
@property (nonatomic,strong) BookChapterDetailsModel * NowChapterDetailsModel;
//当前阅读的进度 章里面的页数
@property (nonatomic,assign) NSInteger Nowpage;

@property (nonatomic,copy) NSString *IsFMView;
@property (nonatomic,copy) NSString *IsKWView;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIButton *DarkBGBtn;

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
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) CGFloat LuYinTime;                              //录制时间
@property (nonatomic, strong) NSData * LYWJData;

@property (nonatomic, strong) UIView *PeiYinLeftBtnView;
@property (nonatomic, strong) UIView *PeiYinRightBtnView;
@property (nonatomic, strong) UIImageView *PeiYinRightPlayImgView;
@property (nonatomic, strong) UIButton *PeiYinBtn;

@property (nonatomic ,strong) UIView *FXView;
@property (nonatomic ,strong) UIView *FXToFriendView;

@property (nonatomic, strong) DuanPingListView *DPListView;

@property (nonatomic, strong) ZYHReadDownloadView *ReadDownloadView;

@property (nonatomic, strong) ZYHReadChooseFontView *ChooseFontView;

@property (nonatomic,copy) NSString *CharpterCommentCount;    //章节评论数量

@property (nonatomic,assign) int bottomHeight;

@property (nonatomic,copy) NSDictionary *DuanQQDic;

@property (nonatomic,copy) NSDictionary *DuanMessageDic;

@property(nonatomic, strong) GADAdLoader *adLoader;
@property(nonatomic, strong) GADNativeAd *NownativeAd;
@property(nonatomic, strong) GADRewardedAd *NowrewardedAd;
@end

@implementation ZYHBookReadViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"RemoveHBPopView" object:nil];
    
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
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = YES;
    }

    [super viewWillDisappear:animated];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"RemoveHBPopView" object:nil];
    [UserDefaults setBool:NO forKey:KBookArchive];
    [UserDefaults synchronize];
    
    if (@available(iOS 13.0, *)) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;
    } else {
        // Fallback on earlier versions
    }//黑色
    
    BrowsingHistoryDBRLMObject * OldHis = [BrowsingHistoryDBRLMObject BookcaseHistoryMessageWithHistoryID:self.bookDetaModel._id];
    if (OldHis != nil) {
        if (OldHis.bookid.length>0) {
            [OldHis updateBrowsingHistory:^{
                OldHis.BookName = self.bookDetaModel.title;
                OldHis.bookCover = self.bookDetaModel.cover;
                OldHis.author = self.bookDetaModel.author;
                OldHis.endTime = [[NSDate date] timeIntervalSince1970];
            }];
        }else{
            [BrowsingHistoryDBRLMObject removeBrowsingHistory:OldHis];
        }
    }else{
        BrowsingHistoryDBRLMObject * NewHis= [[BrowsingHistoryDBRLMObject alloc]init];
        NewHis.bookid = self.bookDetaModel._id;
        NewHis.BookName = self.bookDetaModel.title;
        NewHis.bookCover = self.bookDetaModel.cover;
        NewHis.author = self.bookDetaModel.author;
        NewHis.endTime = [[NSDate date] timeIntervalSince1970];
        if (NewHis.bookid.length>0) {
            [NewHis joinToBrowsingHistory];
        }
    }
}

-(void)loadView
{
    UIView *view = [[RDReadPageView alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.view = view;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#252727");
    }else{
        self.view.backgroundColor = [UIColor whiteColor];
    }
    self.DuanQQDic = @{@"SFDuanQQG":@"No",@"Cid":@"0"};
        
    self.bottomHeight = kBottomMargin;
    self.userPages = 0;
    self.LuYinTime = 0;
    self.IsFMView = @"No";
    self.IsKWView = @"No";
    self.CharpterCommentCount = @"0";
    self.charpterDBs = @[];
    self.charpterIDsArr = @[];

    [self addChildViewController:self.pageViewController];
    
    //获取所有章节记录
    //判断需不需要更新章节信息
    [self p_updateChapter];
    
//    RDReadPageView *view = (RDReadPageView *)self.view;
//    view.brightnessView = self.brightnessView;
//    [self.view addSubview:self.brightnessView];
    
    [self.view addSubview:self.menuView];
    [self.view addSubview:self.catalogView];
   
    //字体
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"fontSize" options:NSKeyValueObservingOptionNew block:^(ZYHBookReadViewController*  observer, ZYHReadConfigManager  * object, NSDictionary<NSString *,id> * _Nonnull change) {
        
        ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
        if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:observer.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];

                [observer.pageViewController setViewControllers:@[[observer p_creatReadController:observer.NowChapterDetailsModel.title content:nil page:[observer p_safePage:observer.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[observer p_getCurCharpter] totalCharpter:observer.charpterDBs.count charpterModel:observer.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
            }
        }else if (pageType == ZYHCoverPage) {//覆盖
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:observer.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];

                [observer.coverController setController:[observer p_creatReadController:observer.NowChapterDetailsModel.title content:nil page:[observer p_safePage:observer.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[observer p_getCurCharpter] totalCharpter:observer.charpterDBs.count charpterModel:observer.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]];
            }
        }else{
            observer.scrollController.BookMessageModel = observer.bookDetaModel;
            observer.scrollController.charpterIDsArr = observer.charpterIDsArr;
            observer.scrollController.charpterDBs = observer.charpterDBs;
            observer.scrollController.Nowpage = observer.Nowpage;
            observer.scrollController.NowChapterDetailsModel = observer.NowChapterDetailsModel;
            [observer.scrollController CSHFF:@"No"];
        }
        
    }];
    
    //间距
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"lineSpace" options:NSKeyValueObservingOptionNew block:^(ZYHBookReadViewController*  observer, ZYHReadConfigManager  * object, NSDictionary<NSString *,id> * _Nonnull change) {
        ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
        if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:observer.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                [observer.pageViewController setViewControllers:@[[observer p_creatReadController:observer.NowChapterDetailsModel.title content:nil page:[observer p_safePage:observer.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[observer p_getCurCharpter] totalCharpter:observer.charpterDBs.count charpterModel:observer.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
            }
        }else if (pageType == ZYHCoverPage) {//覆盖
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:observer.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                [observer.coverController setController:[observer p_creatReadController:observer.NowChapterDetailsModel.title content:nil page:[observer p_safePage:observer.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[observer p_getCurCharpter] totalCharpter:observer.charpterDBs.count charpterModel:observer.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]];
            }
        }else{
            observer.scrollController.BookMessageModel = observer.bookDetaModel;
            observer.scrollController.charpterIDsArr = observer.charpterIDsArr;
            observer.scrollController.charpterDBs = observer.charpterDBs;
            observer.scrollController.Nowpage = observer.Nowpage;
            observer.scrollController.NowChapterDetailsModel = observer.NowChapterDetailsModel;
            [observer.scrollController CSHFF:@"No"];
        }
        
    }];
    
    //字体
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"fontName" options:NSKeyValueObservingOptionNew block:^(ZYHBookReadViewController*  observer, ZYHReadConfigManager  * object, NSDictionary<NSString *,id> * _Nonnull change) {
        ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
        if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:observer.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                [observer.pageViewController setViewControllers:@[[observer p_creatReadController:observer.NowChapterDetailsModel.title content:nil page:[observer p_safePage:observer.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[observer p_getCurCharpter] totalCharpter:observer.charpterDBs.count charpterModel:observer.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
            }
        }else if (pageType == ZYHCoverPage) {//覆盖
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:observer.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                [observer.coverController setController:[observer p_creatReadController:observer.NowChapterDetailsModel.title content:nil page:[observer p_safePage:observer.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[observer p_getCurCharpter] totalCharpter:observer.charpterDBs.count charpterModel:observer.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]];
            }
        }else{
            observer.scrollController.BookMessageModel = observer.bookDetaModel;
            observer.scrollController.charpterIDsArr = observer.charpterIDsArr;
            observer.scrollController.charpterDBs = observer.charpterDBs;
            observer.scrollController.Nowpage = observer.Nowpage;
            observer.scrollController.NowChapterDetailsModel = observer.NowChapterDetailsModel;
            [observer.scrollController CSHFF:@"No"];
        }
        
    }];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(changePageStyle:) name:@"ChangePageStyle" object:nil];

    [self UpdateADRes];
    
    if ([self.bookDetaModel.isfree intValue] == 1) {
        [self requestIDFA];
    }
}

- (void)requestIDFA {
    if (@available(iOS 14, *)) {
        UIApplication * application = [UIApplication sharedApplication];
        if (application.applicationState == UIApplicationStateActive) {
            if (@available(iOS 14, *)) {
                ATTrackingManagerAuthorizationStatus status = [ATTrackingManager trackingAuthorizationStatus];
                if (status == ATTrackingManagerAuthorizationStatusNotDetermined) {
                    [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
                        // Tracking authorization completed. Start loading ads here.
                    }];
                } else {

                }
            } else {
                // Fallback on earlier versions
            }
        } else {
            [self performSelector:@selector(requestIDFA) withObject:nil afterDelay:0.5f];
        }
    } else {
        // Fallback on earlier versions
    }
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
            RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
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
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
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
        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.bookDetaModel._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BookChapterListModel *model = json;
            if (model.success) {
                BookDBRLMObject *NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                if (model.chapters != nil) {
                    self.charpterDBs = model.chapters;
                    [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                    NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                    NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                    for (int i = 0; i<model.chapters.count; i++) {
                        BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                        BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                        
                        bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                        bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.bookDetaModel._id];
                        bookRLMModel.author = [NSString stringWithFormat:@"%@",self.bookDetaModel.author];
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
        RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
        if (results.count == 0) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.bookDetaModel._id]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                BookChapterListModel *model = json;
                if (model.success) {
                    BookDBRLMObject *NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                    self.charpterDBs = model.chapters;
                    if (model.chapters != nil) {
                        [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                        NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                        NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                        for (int i = 0; i<model.chapters.count; i++) {
                            BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                            BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                            
                            bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                            bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.bookDetaModel._id];
                            bookRLMModel.author = [NSString stringWithFormat:@"%@",self.bookDetaModel.author];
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

#pragma mark - 加载第一次的view setViewControllers
-(void)initSteup{
    //加载第一次的view setViewControllers
    
    if ([self.ISZhiDingZhangJie isEqualToString:@"Yes"]) {
        self.NowChapterDetailsModel = self.bookChapterDetail;
        self.Nowpage = 0;
        
        [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:self.NowChapterDetailsModel.chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                self.NowChapterDetailsModel = model;
                self.Nowpage = 0;
//                self.ISZhiDingZhangJie = @"No";
                NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel);
                NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    NSAttributedString * content = segmentationDic[@"content"];
                    NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                    //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self.pageViewController setViewControllers:@[[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                    });
                    
                }
                //默认加载上一章或下一章的数据
                [self p_downloads];
                [self changePageStyle:nil];
            }else{
                [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
                [self gotoTopLeftBack];
            }
        }];
    }else{
        BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.bookDetaModel._id];
        if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
            //未看过
            self.IsFMView = @"Yes";
            ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
            ReadFirstPageController.BookMessageModel = self.bookDetaModel;
            ReadFirstPageController.delegate = self;
            ReadFirstPageController.mirror = NO;
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.pageViewController setViewControllers:@[ReadFirstPageController] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
            });
            
            
            NSMutableArray *charpters = [NSMutableArray array];
            if (self.charpterDBs.count>1) {
                BookChapterDetailsModel *model1 = self.charpterDBs[0];
                BookChapterDetailsModel *model2 = self.charpterDBs[1];
                [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
                self.NowChapterDetailsModel = model1;
                self.Nowpage = 0;
            }
            [ZYHCharpterManager slientDownWithBookId:self.bookDetaModel._id charpterIds:charpters.copy];
            
            [self changePageStyle:nil];
        }else{
            //看过
            //获取阅读记录的章节id
//            NSString * JLZJID = @"";
            if (!readRecordModel.lastReadChaptersID) {
                ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.delegate = self;
                ReadFirstPageController.mirror = NO;
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.pageViewController setViewControllers:@[ReadFirstPageController] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                });
                
                
                NSMutableArray *charpters = [NSMutableArray array];
                if (self.charpterDBs.count>1) {
                    BookChapterDetailsModel *model1 = self.charpterDBs[0];
                    BookChapterDetailsModel *model2 = self.charpterDBs[1];
                    [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
                    self.NowChapterDetailsModel = model1;
                    self.Nowpage = 0;
                }
                [ZYHCharpterManager slientDownWithBookId:self.bookDetaModel._id charpterIds:charpters.copy];
                
                [self changePageStyle:nil];
            }else{
                if ([self.charpterIDsArr containsObject:readRecordModel.lastReadChaptersID]) {
                    [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:readRecordModel.lastReadChaptersID complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                        if (success) {
                            self.NowChapterDetailsModel = model;
                            self.Nowpage = [readRecordModel.lastReadChaptersPage integerValue];
                            NSLog(@"根据阅读记录获取到的章节信息%@",self.NowChapterDetailsModel.title);
                            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                            if ([segmentationDic[@"Code"] intValue] == 200) {
                                NSAttributedString * content = segmentationDic[@"content"];
                                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                                //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                                });
                                
                            }
                            //默认加载上一章或下一章的数据
                            [self p_downloads];
                            
                            [self changePageStyle:nil];
                        }else{
                            [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
                            [self gotoTopLeftBack];
                        }
                    }];
                }else{
                    ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                    ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                    ReadFirstPageController.delegate = self;
                    ReadFirstPageController.mirror = NO;
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self.pageViewController setViewControllers:@[ReadFirstPageController] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                    });
                    
                    
                    NSMutableArray *charpters = [NSMutableArray array];
                    if (self.charpterDBs.count>1) {
                        BookChapterDetailsModel *model1 = self.charpterDBs[0];
                        BookChapterDetailsModel *model2 = self.charpterDBs[1];
                        [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
                        self.NowChapterDetailsModel = model1;
                        self.Nowpage = 0;
                    }
                    [ZYHCharpterManager slientDownWithBookId:self.bookDetaModel._id charpterIds:charpters.copy];
                    
                    [self changePageStyle:nil];
                }
            }
        }
    }
    
    
}

-(void)p_downloads{
    NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
    if (index>self.charpterIDsArr.count) {
        return;
    }
    NSMutableArray *charpters = [NSMutableArray array];
    if (index == 0) {
        //封面 第一章
        if (self.charpterDBs.count>2) {
            BookChapterDetailsModel *model1 = self.charpterDBs[1];
            BookChapterDetailsModel *model2 = self.charpterDBs[2];
            [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
        }
    }
    else if (index == self.charpterDBs.count-1){
        //最后一章
        if (self.charpterDBs.count>2) {
            BookChapterDetailsModel *model1 = self.charpterDBs[index-1];
            BookChapterDetailsModel *model2 = self.charpterDBs[index];
            [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
        }
    }else{
        //中间章
        BookChapterDetailsModel *model1 = self.charpterDBs[index-1];
        BookChapterDetailsModel *model2 = self.charpterDBs[index+1];
        [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
    }
    [ZYHCharpterManager slientDownWithBookId:self.bookDetaModel._id charpterIds:charpters.copy];
}
#pragma mark - saveRecord
-(void)p_saveRecord
{
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
        if ([self.pageViewController.viewControllers.firstObject isKindOfClass:[ReadFirstPageViewController class]]) { 
            
        }else{
            NSString * charpterId = self.NowChapterDetailsModel.chapterid;
            
            ZYHReadBookContentViewController *readController = self.pageViewController.viewControllers.firstObject;
            self.NowChapterDetailsModel = readController.charpterModel;
            self.Nowpage = readController.page;
            [self GetRightLabText];
            if (![self.NowChapterDetailsModel.chapterid isEqualToString:charpterId]  && self.Nowpage == 0) {
                //新的一章
                [self UpdateADRes];
                [self p_downloads];
            }
        }
    }else if (pageType == ZYHCoverPage) {//覆盖
        if ([_coverController.currentController isKindOfClass:[ReadFirstPageViewController class]]) {
            
        }else{
            NSString * charpterId = self.NowChapterDetailsModel.chapterid;
            ZYHReadBookContentViewController *readController = (ZYHReadBookContentViewController *)self.coverController.currentController;
            self.NowChapterDetailsModel = readController.charpterModel;
            self.Nowpage = readController.page;
            [self GetRightLabText];
            NSLog(@"%@",self.NowChapterDetailsModel.chapterid);
            if (self.NowChapterDetailsModel.chapterid) {
                if (![self.NowChapterDetailsModel.chapterid isEqualToString:charpterId]  && self.Nowpage == 0) {
                    //新的一章
                    [self UpdateADRes];
                    [self p_downloads];
                }
            }
        }
    }else{
        
    }
}

-(ZYHReadBookContentViewController *)p_creatReadController:(NSString *)charpter content:(NSAttributedString *)content page:(NSInteger)page totalPage:(NSInteger)totalPage charpterIndex:(NSInteger)index totalCharpter:(NSInteger)total charpterModel:(BookChapterDetailsModel *)charpterModel charpterContent:(NSAttributedString *)charpterContent pages:(NSArray *)pages charpterDic:(NSDictionary *)MesDic
{
    return [self p_creatReadController:charpter content:content page:page totalPage:totalPage charpterIndex:index totalCharpter:total charpterModel:charpterModel charpterContent:charpterContent pages:pages mirror:NO charpterDic:MesDic];
}

-(ZYHReadBookContentViewController *)p_creatReadController:(NSString *)charpter content:(NSAttributedString *)content page:(NSInteger)page totalPage:(NSInteger)totalPage charpterIndex:(NSInteger)index totalCharpter:(NSInteger)total charpterModel:(BookChapterDetailsModel *)charpterModel charpterContent:(NSAttributedString *)charpterContent pages:(NSArray *)pages mirror:(BOOL)mirror charpterDic:(NSDictionary *)MesDic
{
    ZYHReadBookContentViewController *readController = [[ZYHReadBookContentViewController alloc] init];
    readController.LastVCName = self.LastVCName;
    readController.mirror = mirror;
    readController.charpterDBs = self.charpterDBs;
    readController.CharpterCommentCount = self.CharpterCommentCount;
    if ([[NSString stringWithFormat:@"%@",self.DuanQQDic[@"SFDuanQQG"]] isEqualToString:@"No"]) {
        [self PostDuanPingShuLiang];
    }else{
        if ([[NSString stringWithFormat:@"%@",self.DuanQQDic[@"Cid"]] isEqualToString:[NSString stringWithFormat:@"%@",charpterModel.chapterid]]) {
            readController.DuanMegDic = self.DuanQQDic;
        }else{
            [self PostDuanPingShuLiang];
        }
    }
    [readController setCharpter:charpter BookMessageModel:self.bookDetaModel page:page totalPage:totalPage charpterIndex:index totalCharpter:total charpterDic:MesDic BookChapterModel:charpterModel];
//    [readController setCharpter:charpter content:content page:page totalPage:totalPage charpterIndex:index totalCharpter:total charpterDic:MesDic];
//    readController.charpterContent = charpterContent;
//    readController.pages = pages;
    readController.charpterModel = charpterModel;
    readController.charpterName = charpterModel.title;
    readController.charpterDic = MesDic;
    readController.delegate = self;
    readController.LSYdelegate = self;
    return readController;
}
//#pragma mark - LSYdelegateDelegate
//-(void)readViewEndEdit:(ZYHReadBookContentViewController *)readView
//{
//    for (UIGestureRecognizer *ges in self.pageViewController.view.gestureRecognizers) {
//        if ([ges isKindOfClass:[UIPanGestureRecognizer class]]) {
//            ges.enabled = YES;
//            break;
//        }
//    }
//}
//-(void)readViewEditeding:(ZYHReadBookContentViewController *)readView
//{
//    for (UIGestureRecognizer *ges in self.pageViewController.view.gestureRecognizers) {
//        if ([ges isKindOfClass:[UIPanGestureRecognizer class]]) {
//            ges.enabled = NO;
//            break;
//        }
//    }
//}


-(NSInteger)p_safePage:(NSInteger)page totalPages:(NSInteger)pages
{
    if (page<0) {
        page = 0;
    }
    if (page>= pages) {
        page = pages-1;
    }
    return page;
}

//当前章节索引
-(NSInteger)p_getCurCharpter
{
    return [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
}

#pragma mark - UIPageViewContrillerDelegate 翻页动画结束之后
- (void)pageViewController:(UIPageViewController *)pageViewController didFinishAnimating:(BOOL)finished previousViewControllers:(NSArray *)previousViewControllers transitionCompleted:(BOOL)completed
{
    if (completed && finished) {
        [self p_saveRecord];
    }
}

#pragma mark - UIPageViewControllerDataSource
//向前翻页 viewController是当前显示的VC
- (nullable UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerBeforeViewController:(UIViewController *)viewController
{
    NSLog(@"UIPageViewControllerDataSource  BeforeViewController viewControllerAfterViewController");
    if ([viewController isKindOfClass:[ReadFirstPageViewController class]]){
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {//是仿真翻页
            ReadFirstPageViewController *currentController = (ReadFirstPageViewController *)viewController;
            if (!currentController.mirror) {
                ZYHReadBookContentViewController *mirrorController = (ZYHReadBookContentViewController *)[self p_afterOrBeforeWithViewController:viewController before:YES mirror:YES];
                return mirrorController;
            }else{
                ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.mirror = NO;
                ReadFirstPageController.delegate = self;
                return ReadFirstPageController;
            }
        }else{
            return [self p_afterOrBeforeWithViewController:viewController before:YES];
        }
    }else if ([viewController isKindOfClass:[BUDExpressFeedViewController class]]){
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {//是仿真翻页
            BUDExpressFeedViewController *currentController = (BUDExpressFeedViewController *)viewController;
            if (!currentController.mirror) {
                ZYHReadBookContentViewController *mirrorController = (ZYHReadBookContentViewController *)[self p_afterOrBeforeWithViewController:viewController before:YES mirror:YES];
                return mirrorController;
            }else{
                BookChapterDetailsModel *charpterModel = currentController.charpterModel;   //当前章节信息
                BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                vc.delegate = self;
                vc.mirror = NO;
                vc.charpterDBs = self.charpterDBs;
                [vc setCharpter:currentController.charpter BookMessageModel:self.bookDetaModel page:currentController.page totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                vc.charpterModel = charpterModel;
                vc.charpterName = charpterModel.title;
                vc.charpterDic = currentController.charpterDic;
                vc.rewardedAd = self.NowrewardedAd;
                vc.NownativeAd = self.NownativeAd;
                return vc;
            }
        }else{
            return [self p_afterOrBeforeWithViewController:viewController before:YES];
        }
    }else{
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {//是仿真翻页
            ZYHReadBookContentViewController *currentController = (ZYHReadBookContentViewController *)viewController;
            if (!currentController.mirror) {
                ZYHReadBookContentViewController *mirrorController = (ZYHReadBookContentViewController *)[self p_afterOrBeforeWithViewController:viewController before:YES mirror:YES];
                return mirrorController;
            }else{
                return [self p_creatReadController:currentController.charpter content:currentController.content page:currentController.page totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:currentController.totalCharpter charpterModel:currentController.charpterModel charpterContent:currentController.charpterContent pages:nil mirror:NO charpterDic:currentController.charpterDic];
            }
        }else{
            return [self p_afterOrBeforeWithViewController:viewController before:YES];
        }
    }
}

//向后翻页
- (nullable UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerAfterViewController:(UIViewController *)viewController
{
    NSLog(@"UIPageViewControllerDataSource  AfterViewController viewControllerAfterViewController");
    if ([viewController isKindOfClass:[ReadFirstPageViewController class]]){
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {//是仿真翻页 仿真翻页会执行两次
            ReadFirstPageViewController *currentController = (ReadFirstPageViewController *)viewController;
            if (!currentController.mirror) {
                ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.mirror = YES;
                ReadFirstPageController.delegate = self;
                return ReadFirstPageController;
            }else{
                return [self p_afterOrBeforeWithViewController:viewController before:NO];
            }
        }else{
            return [self p_afterOrBeforeWithViewController:viewController before:NO];
        }
    }else if ([viewController isKindOfClass:[BUDExpressFeedViewController class]]){
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {//是仿真翻页 仿真翻页会执行两次
            BUDExpressFeedViewController *currentController = (BUDExpressFeedViewController *)viewController;
            if (!currentController.mirror) {

                BookChapterDetailsModel *charpterModel = currentController.charpterModel;   //当前章节信息
                
                BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                vc.delegate = self;
                vc.mirror = YES;
                vc.charpterDBs = self.charpterDBs;
                if (currentController.page == 4||currentController.page == 5) {
                    [vc setCharpter:currentController.charpter BookMessageModel:self.bookDetaModel page:5 totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                }else if (currentController.page == 9||currentController.page == 10) {
                    [vc setCharpter:currentController.charpter BookMessageModel:self.bookDetaModel page:10 totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                }else if (currentController.page == 14||currentController.page == 15) {
                    [vc setCharpter:currentController.charpter BookMessageModel:self.bookDetaModel page:15 totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                }else {
                    [vc setCharpter:currentController.charpter BookMessageModel:self.bookDetaModel page:20 totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                }
                vc.charpterModel = charpterModel;
                vc.charpterName = charpterModel.title;
                vc.charpterDic = currentController.charpterDic;
                vc.rewardedAd = self.NowrewardedAd;
                vc.NownativeAd = self.NownativeAd;
                return vc;
            }else{
                return [self p_afterOrBeforeWithViewController:viewController before:NO];
            }
        }else{
            return [self p_afterOrBeforeWithViewController:viewController before:NO];
        }
    }else{
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {//是仿真翻页
            ZYHReadBookContentViewController *currentController = (ZYHReadBookContentViewController *)viewController;
            if (!currentController.mirror) {
                return [self p_creatReadController:currentController.charpter content:currentController.content page:currentController.page totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:currentController.totalCharpter charpterModel:currentController.charpterModel charpterContent:currentController.charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
            }else{
                return [self p_afterOrBeforeWithViewController:viewController before:NO];
            }
        }else{
            return [self p_afterOrBeforeWithViewController:viewController before:NO];
        }
    }
}

/// 返回前一个或者后一个控制器
/// @param controller 当前控制区内
/// @param before 是否是前一个控制器
-(UIViewController *)p_afterOrBeforeWithViewController:(UIViewController *)controller before:(BOOL)before
{
    return [self p_afterOrBeforeWithViewController:controller before:before mirror:NO];
}

//before为YES是向前翻 NO是向后翻  mirror为YES是仿真 NO是滑动或者无
-(UIViewController *)p_afterOrBeforeWithViewController:(UIViewController *)controller before:(BOOL)before mirror:(BOOL)mirror{
    NSLog(@"这是通过代理触发的翻方法");
    if ([controller isKindOfClass:[BUDExpressFeedViewController class]]){
        BUDExpressFeedViewController *currentController = (BUDExpressFeedViewController *)controller;
        NSInteger charpter = currentController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = currentController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = currentController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [currentController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        
        if (before) {
            //before为YES是向前翻
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:currentController.page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:mirror charpterDic:currentController.charpterDic];
            return readController;
        }else{//向后翻
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:currentController.page totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:mirror charpterDic:currentController.charpterDic];
            return readController;
        }
    }else if ([controller isKindOfClass:[ReadFirstPageViewController class]]){
        if (before) {
            //before为YES是向前翻 现在是封面页，第一页，不用做任何处理
            return nil;
        }else{//向后翻 去第一章第一页
            if (self.charpterDBs.count == 0) {
                //数据数组为空，不用做任何处理
                return nil;
            }else{
                UIPageViewControllerNavigationDirection direction;
                direction = UIPageViewControllerNavigationDirectionForward;
                
                NSString * charpterId = self.charpterDBs[0].chapterid;
            
                __block ZYHReadBookContentViewController * readController;
                [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                    if (success) {
                        self.NowChapterDetailsModel = model;
                        self.Nowpage = 0;
                        NSLog(@"加载第一章第一页");
                        NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                        if ([segmentationDic[@"Code"] intValue] == 200) {
                            NSAttributedString * content = segmentationDic[@"content"];
                            NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                            //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                            readController = [self p_creatReadController:model.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:mirror charpterDic:segmentationDic];
                        }
                        //默认加载上一章或下一章的数据
                        [self p_downloads];
                    }else{
                        [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
                    }
                }];
                return readController;
            }
        }
    }else{
        ZYHReadBookContentViewController *currentController = (ZYHReadBookContentViewController *)controller;
        NSInteger page = currentController.page;   //当前页数
        NSInteger charpter = currentController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = currentController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = currentController.charpterContent;    //当前章节内容
//        NSArray *pages = currentController.pages;       //分页信息数组
        NSInteger currenttotalPage = [currentController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        
        UIPageViewControllerNavigationDirection direction;
        if (before) {
            direction = UIPageViewControllerNavigationDirectionReverse;
        }else{
            direction = UIPageViewControllerNavigationDirectionForward;
        }
        
        BOOL animate =YES;
        
        if (before) {
            if (page == 0 && charpter == 0) {
                self.IsFMView = @"Yes";
                self.IsKWView = @"No";
               //第一章，第一页，向前翻页去书籍简介页面
                ReadFirstPageViewController * ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.mirror = mirror;
                ReadFirstPageController.delegate = self;
                return ReadFirstPageController;
            }
        }else{
            if (page == currenttotalPage-1 && charpter == self.charpterDBs.count-1) {
                self.IsFMView = @"No";
                self.IsKWView = @"Yes";
                //现在是最后一张最后一页，不用做任何处理
                [self gotoLastPageVC];
                return nil;
            }
        }
        if ((before && (page == 0)) || (!before && (page == currenttotalPage-1) )) {
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            //上一章的数据 或者下一章的数据
            NSString * charpterId;
            if (before) {
                charpterId = self.charpterDBs[charpter-1].chapterid;
            }else{
                charpterId = self.charpterDBs[charpter+1].chapterid;
            }
            BookChapterDetailsModel * WJJM = [BookChapterDetailsModel getDBCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId];
            if (WJJM.body.count == 0) {
                
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
                
                [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                    if (success) {
                        NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                        if ([segmentationDic[@"Code"] intValue] == 200) {
                            NSAttributedString * content = segmentationDic[@"content"];
                            NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                            if ([ZYHReadConfigManager sharedInstance].pageType == ZYHRealTypePage) {
                                if (before) {
                                    //上一章
                                    ZYHReadBookContentViewController * readController = [self p_creatReadController:model.title content:nil page:totalPage-1 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil charpterDic:segmentationDic];
                                    
                                    ZYHReadBookContentViewController * mirror_readController = [self p_creatReadController:model.title content:nil page:totalPage-1 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:YES charpterDic:segmentationDic];
                                    
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                                        [MBProgressHUD an_hideHudForView:nil];
                                    });
                                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                                        
                                    });
                                }else{
                                    //下一章
                                    ZYHReadBookContentViewController * mirror_readController = [self p_creatReadController:model.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:YES charpterDic:segmentationDic];
                                    //后一页
                                    ZYHReadBookContentViewController * readController = [self p_creatReadController:model.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil charpterDic:segmentationDic];
                                    
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                                        [MBProgressHUD an_hideHudForView:nil];
                                    });
//                                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//
//                                        [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
//                                        [MBProgressHUD an_hideHudForView:nil];
//                                    });
                                }
                                [self p_saveRecord];
                            }else{
                                ZYHReadBookContentViewController * readController = [self p_creatReadController:model.title content:nil page:before?totalPage-1:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil charpterDic:segmentationDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController] direction:direction animated:animate completion:nil];
                                    [MBProgressHUD an_hideHudForView:nil];
                                });
//                                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                                    [self.pageViewController setViewControllers:@[readController] direction:direction animated:animate completion:nil];
//                                    [MBProgressHUD an_hideHudForView:nil];
//                                });
                            }
                        }
                    }else{
                        [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
                    }
                }];
                return nil;
            }else{
                __block ZYHReadBookContentViewController * NextreadController = nil;
                [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                    if (success) {
                        NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                        if ([segmentationDic[@"Code"] intValue] == 200) {
                            NSAttributedString * content = segmentationDic[@"content"];
                            NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                            NextreadController = [self p_creatReadController:model.title content:nil page:before?totalPage-1:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:mirror charpterDic:segmentationDic];
                        }
                    }else{
                        [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
                    }
                }];
                return NextreadController;
            }
        }
        else{//章节内翻页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            BOOL ADTimeISCS = NO;
            NSString *ReadTimeData = [UserDefaults objectForKey:kAppADVideoTime];
            if (ReadTimeData.length > 0) {
                NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                if (([NowtimeStr longLongValue]-[ReadTimeData longLongValue])>1800) {
                    ADTimeISCS = YES;
                }else{
                    ADTimeISCS = NO;
                }
            }else{
                ADTimeISCS = YES;
            }
            if ([self.bookDetaModel.isfree intValue] == 1&&ADTimeISCS == YES) {
                if ((before && (page == 5)) || (!before && (page == 4)) || (before && (page == 10)) || (!before && (page == 9)) || (before && (page == 15)) || (!before && (page == 14)) || (before && (page == 20)) || (!before && (page == 19))) {
                    BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                    vc.delegate = self;
                    vc.mirror = mirror;
                    vc.charpterDBs = self.charpterDBs;
                    if (currentController.page == 4||currentController.page == 5) {
                        [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                    }else if (currentController.page == 9||currentController.page == 10) {
                        [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:10 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                    }else if (currentController.page == 14||currentController.page == 15) {
                        [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:15 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                    }else {
                        [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:20 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                    }
                    vc.charpterModel = charpterModel;
                    vc.charpterName = charpterModel.title;
                    vc.charpterDic = currentController.charpterDic;
                    vc.rewardedAd = self.NowrewardedAd;
                    vc.NownativeAd = self.NownativeAd;
                    return vc;
                }else{
                    ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:before?page-1:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:mirror charpterDic:currentController.charpterDic];
                    return readController;
                }
            }else{
                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:before?page-1:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:mirror charpterDic:currentController.charpterDic];
                return readController;
            }
            
        }
    }
}

/// @param before 这是通过手势触发的方法
-(void)p_setAfterOrBeforeViewControllerWithBefore:(BOOL)before
{
    [self p_setAfterOrBeforeViewControllerWithBefore:before mirror:NO];
}

//before为YES是向前翻 NO是向后翻
-(void)p_setAfterOrBeforeViewControllerWithBefore:(BOOL)before mirror:(BOOL)mirror
{
    NSLog(@"这是通过手势触发的翻方法");
    if ([_pageViewController.viewControllers.firstObject isKindOfClass:[BUDExpressFeedViewController class]]){
        BUDExpressFeedViewController *currentController = (BUDExpressFeedViewController *)_pageViewController.viewControllers.firstObject;
        NSInteger charpter = currentController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = currentController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = currentController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [currentController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        UIPageViewControllerNavigationDirection direction;
        if (before) {
            direction = UIPageViewControllerNavigationDirectionReverse;
        }else{
            direction = UIPageViewControllerNavigationDirectionForward;
        }
        
        BOOL animate =YES;
        if (mirror) {
            if (before) {
                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:currentController.page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                ZYHReadBookContentViewController *mirror_readController = [self p_creatReadController:charpterModel.title content:nil page:currentController.page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                });
                
            }
            else{
                ZYHReadBookContentViewController * mirror_readController = [self p_creatReadController:currentController.charpter content:nil page:currentController.page-1 totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:currentController.totalCharpter charpterModel:currentController.charpterModel charpterContent:currentController.charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:currentController.page totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                });
                
            }
        }else{
            ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:before?currentController.page-1:currentController.page totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.pageViewController setViewControllers:@[readController] direction:direction animated:animate completion:nil];
            });
            
        }
    }else if ([_pageViewController.viewControllers.firstObject isKindOfClass:[ReadFirstPageViewController class]]){
        if (before) {
            //before为YES是向前翻 现在是封面页，第一页，不用做任何处理
            return;
        }else{//向后翻 去第一章第一页
            if (self.charpterDBs.count == 0) {
                //数据库为空，不用做任何处理
                return;
            }else{
                UIPageViewControllerNavigationDirection direction;
                direction = UIPageViewControllerNavigationDirectionForward;
                
                BOOL animate =YES;
                
                NSString * charpterId = self.charpterDBs[0].chapterid;
                
                [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                    if (success) {
                        self.NowChapterDetailsModel = model;
                        self.Nowpage = 0;
                        NSLog(@"第一章第一页%@",self.NowChapterDetailsModel);
                        NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                        if ([segmentationDic[@"Code"] intValue] == 200) {
                            NSAttributedString * content = segmentationDic[@"content"];
                            NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                            //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                            //章节内翻页
                            if (mirror) {
                                if (before) {
                                    return;
                                }else{
                                    //当前页
                                    ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                                    ReadFirstPageController.delegate = self;
                                    ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                                    ReadFirstPageController.mirror = YES;
                                    //后一页
                                    ZYHReadBookContentViewController *readController = [self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic];
                                    dispatch_async(dispatch_get_main_queue(), ^{
                                        [self.pageViewController setViewControllers:@[readController,ReadFirstPageController] direction:direction animated:animate completion:nil];
                                    });
                                    
                                }
                            }
                            else{
                                ZYHReadBookContentViewController *readController = [self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:before?totalPage-1:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController] direction:direction animated:animate completion:nil];
                                });
                                
                            }
                        }
                        //默认加载上一章或下一章的数据
                        [self p_downloads];
                    }else{
                        [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
                    }
                }];
                
                
                
            }
        }
    }else{
        ZYHReadBookContentViewController *currentController = (ZYHReadBookContentViewController *)_pageViewController.viewControllers.firstObject;
        NSInteger page = currentController.page;   //当前页数
        NSInteger charpter = currentController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = currentController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = currentController.charpterContent;    //当前章节内容
//        NSArray *pages = currentController.pages;       //分页信息数组
        NSInteger currenttotalPage = [currentController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        
        UIPageViewControllerNavigationDirection direction;
        if (before) {
            direction = UIPageViewControllerNavigationDirectionReverse;
        }
        else{
            direction = UIPageViewControllerNavigationDirectionForward;
        }
        
        BOOL animate =YES;
        //before为YES是向前翻 NO是向后翻
        if (before) {
            if (page == 0 && charpter == 0) {
               //第一章，第一页，不用做任何处理
//                return;
                self.IsFMView = @"Yes";
                self.IsKWView = @"No";
                NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    NSAttributedString * content = segmentationDic[@"content"];
                    NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                    //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                    if (mirror) {
                        //前一页
                        ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                        ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                        ReadFirstPageController.mirror = NO;
                        ReadFirstPageController.delegate = self;
                        //当前页
                        ZYHReadBookContentViewController *readController = [self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil mirror:YES charpterDic:segmentationDic];
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self.pageViewController setViewControllers:@[ReadFirstPageController,readController] direction:direction animated:animate completion:nil];
                        });
                    }
                    else{
                        ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                        ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                        ReadFirstPageController.mirror = NO;
                        ReadFirstPageController.delegate = self;
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self.pageViewController setViewControllers:@[ReadFirstPageController] direction:direction animated:animate completion:nil];
                        });
                    }
                }
                return;
            }
        }
        else{
            if (page == currenttotalPage-1 && charpter == self.charpterDBs.count-1) {
                //最后一张最后一页，不用做任何处理
                self.IsFMView = @"No";
                self.IsKWView = @"Yes";
                [self gotoLastPageVC];
                return;
            }
        }
        if ((before && (page == 0)) || (!before && (page == currenttotalPage-1) )) {
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            //上一章的数据 或者下一章的数据
            NSString * charpterId;
            if (before) {
                charpterId = self.charpterDBs[charpter-1].chapterid;
            }
            else{
                charpterId = self.charpterDBs[charpter+1].chapterid;
            }
            
            [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success,BookChapterDetailsModel * _Nonnull model) {
                if (success) {
                    //需要重新分页
                    __block ZYHReadBookContentViewController *readController = nil;
                    NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        NSAttributedString * content = segmentationDic[@"content"];
                        NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                        if (mirror) {
                            if (before) {//上一章
                                ZYHReadBookContentViewController * readController = [self p_creatReadController:model.title content:nil page:totalPage-1 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil charpterDic:segmentationDic];
                                ZYHReadBookContentViewController * mirror_readController = [self p_creatReadController:model.title content:nil page:totalPage-1 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:YES charpterDic:segmentationDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                                });
                                
                            }else{//下一章
                                ZYHReadBookContentViewController * mirror_readController = [self p_creatReadController:currentController.charpter content:nil page:currentController.page totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:currentController.totalCharpter charpterModel:currentController.charpterModel charpterContent:currentController.charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
                                //后一页
                                ZYHReadBookContentViewController * readController = [self p_creatReadController:model.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil charpterDic:segmentationDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                                });
                                
                            }
                        }else{
                            readController = [self p_creatReadController:model.title content:nil page:before?totalPage-1:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil charpterDic:segmentationDic];
                            dispatch_async(dispatch_get_main_queue(), ^{
                                [self.pageViewController setViewControllers:@[readController] direction:direction animated:animate completion:nil];
                            });
                            
                        }
        
                    }
                }else{
                    [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
                }
            }];
        }else{
            //章节内翻页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            BOOL ADTimeISCS = NO;
            NSString *ReadTimeData = [UserDefaults objectForKey:kAppADVideoTime];
            if (ReadTimeData.length > 0) {
                NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                if (([NowtimeStr longLongValue]-[ReadTimeData longLongValue])>1800) {
                    ADTimeISCS = YES;
                }else{
                    ADTimeISCS = NO;
                }
            }else{
                ADTimeISCS = YES;
            }
            if ([self.bookDetaModel.isfree intValue] == 1&&ADTimeISCS == YES) {
                if ((before && (page == 5)) || (!before && (page == 4)) || (before && (page == 10)) || (!before && (page == 9))|| (before && (page == 15)) || (!before && (page == 14))|| (before && (page == 20)) || (!before && (page == 19))) {
                    if (mirror) {
                        if (before) {
                            BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                            vc.delegate = self;
                            vc.mirror = NO;
                            vc.charpterDBs = self.charpterDBs;
                            [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            vc.charpterModel = charpterModel;
                            vc.charpterName = charpterModel.title;
                            vc.charpterDic = currentController.charpterDic;
                            vc.rewardedAd = self.NowrewardedAd;
                            vc.NownativeAd = self.NownativeAd;
                            
                            BUDExpressFeedViewController *BV = [BUDExpressFeedViewController new];
                            BV.delegate = self;
                            BV.mirror = YES;
                            BV.charpterDBs = self.charpterDBs;
                            [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            BV.charpterModel = charpterModel;
                            BV.charpterName = charpterModel.title;
                            BV.charpterDic = currentController.charpterDic;
                            BV.rewardedAd = self.NowrewardedAd;
                            BV.NownativeAd = self.NownativeAd;
                            
                            if (currentController.page == 4||currentController.page == 5) {
                                [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            }else if (currentController.page == 9||currentController.page == 10) {
                                [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:10 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:10 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            }else if (currentController.page == 14||currentController.page == 15) {
                                [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:15 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:15 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            }else {
                                [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:20 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:20 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            }
                            
                            dispatch_async(dispatch_get_main_queue(), ^{
                                [self.pageViewController setViewControllers:@[vc,BV] direction:direction animated:animate completion:nil];
                            });
                            
                        }
                        else{
                            BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                            vc.delegate = self;
                            vc.mirror = NO;
                            vc.charpterDBs = self.charpterDBs;
                            [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            vc.charpterModel = charpterModel;
                            vc.charpterName = charpterModel.title;
                            vc.charpterDic = currentController.charpterDic;
                            vc.rewardedAd = self.NowrewardedAd;
                            vc.NownativeAd = self.NownativeAd;
                            
                            BUDExpressFeedViewController *BV = [BUDExpressFeedViewController new];
                            BV.delegate = self;
                            BV.mirror = YES;
                            BV.charpterDBs = self.charpterDBs;
                            [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                            BV.charpterModel = charpterModel;
                            BV.charpterName = charpterModel.title;
                            BV.charpterDic = currentController.charpterDic;
                            BV.rewardedAd = self.NowrewardedAd;
                            BV.NownativeAd = self.NownativeAd;
                            
                            if (currentController.page == 4||currentController.page == 5) {
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController,BV] direction:direction animated:animate completion:nil];
                                });
                                
                            }else if (currentController.page == 9||currentController.page == 10) {
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:10 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:10 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController,BV] direction:direction animated:animate completion:nil];
                                });
                                
                            }else if (currentController.page == 14||currentController.page == 15) {
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:15 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:15 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController,BV] direction:direction animated:animate completion:nil];
                                });
                                
                            }else {
                                [BV setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:20 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:20 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                                dispatch_async(dispatch_get_main_queue(), ^{
                                    [self.pageViewController setViewControllers:@[readController,BV] direction:direction animated:animate completion:nil];
                                });
                                
                            }
                        }
                    }else{
                        BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                        vc.delegate = self;
                        vc.mirror = NO;
                        vc.charpterDBs = self.charpterDBs;
                        if (currentController.page == 4||currentController.page == 5) {
                            [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:5 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                        }else if (currentController.page == 9||currentController.page == 10) {
                            [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:10 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                        }else if (currentController.page == 14||currentController.page == 15) {
                            [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:15 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                        }else {
                            [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:20 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:currentController.charpterDic];
                        }
                        vc.charpterModel = charpterModel;
                        vc.charpterName = charpterModel.title;
                        vc.charpterDic = currentController.charpterDic;
                        vc.rewardedAd = self.NowrewardedAd;
                        vc.NownativeAd = self.NownativeAd;
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self.pageViewController setViewControllers:@[vc] direction:direction animated:animate completion:nil];
                        });
                        
                    }
                }else{
                    if (mirror) {
                        if (before) {
                            ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                            ZYHReadBookContentViewController *mirror_readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
                            dispatch_async(dispatch_get_main_queue(), ^{
                                [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                            });
                            
                        }
                        else{
                            ZYHReadBookContentViewController * mirror_readController = [self p_creatReadController:currentController.charpter content:nil page:currentController.page totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:currentController.totalCharpter charpterModel:currentController.charpterModel charpterContent:currentController.charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
                            ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                            dispatch_async(dispatch_get_main_queue(), ^{
                                [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                            });
                            
                        }
                    }else{
                        ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:before?page-1:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self.pageViewController setViewControllers:@[readController] direction:direction animated:animate completion:nil];
                        });
                        
                    }
                }
            }else{
                if (mirror) {
                    if (before) {
                        ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                        ZYHReadBookContentViewController *mirror_readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                        });
                        
                    }
                    else{
                        ZYHReadBookContentViewController * mirror_readController = [self p_creatReadController:currentController.charpter content:nil page:currentController.page totalPage:currentController.totalPage charpterIndex:currentController.charpterIndex totalCharpter:currentController.totalCharpter charpterModel:currentController.charpterModel charpterContent:currentController.charpterContent pages:nil mirror:YES charpterDic:currentController.charpterDic];
                        ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterIDsArr.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self.pageViewController setViewControllers:@[readController,mirror_readController] direction:direction animated:animate completion:nil];
                        });
                        
                    }
                }else{
                    ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:before?page-1:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil charpterDic:currentController.charpterDic];
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self.pageViewController setViewControllers:@[readController] direction:direction animated:animate completion:nil];
                    });
                    
                }
            }
        }
    }
}

-(void)reload{
    
//    ZYHReadBookContentViewController *currentController = (ZYHReadBookContentViewController *)_pageViewController.viewControllers.firstObject;
//    NSInteger charpter = currentController.charpterIndex; //当前章节
//    NSAttributedString *charpterContent = currentController.charpterContent;    //当前章节内容
//    NSArray *pages = currentController.pages;       //分页信息数组
//    [self.pageViewController setViewControllers:@[[self p_creatReadController:self.bookDetail.charpterModel.name content:[self p_getCurPageContentWithContent:charpterContent page:self.bookDetail.page pages:pages] page:[self p_safePage:self.bookDetail.page totalPages:pages.count] totalPage:pages.count charpterIndex:charpter totalCharpter:self.charpters.count charpterModel:self.bookDetail.charpterModel charpterContent:charpterContent pages:pages]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
}

#pragma mark - init
-(ZYHMenuView *)menuView
{
    if (!_menuView) {
        _menuView = [[ZYHMenuView alloc] init];
        _menuView.hidden = YES;
        _menuView.delegate = self;
    }
    return _menuView;
}

-(CatalogView *)catalogView
{
    if (!_catalogView) {
        _catalogView = [[CatalogView alloc] init];
        _catalogView.backgroundColor = UIColorFromRGBALPHA(0x000000,0.45);
        _catalogView.hidden = YES;
        _catalogView.delegate = self;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hiddenCatalog)];
//        tap.cancelsTouchesInView = NO;
        tap.delegate = self;
        [_catalogView addGestureRecognizer:tap];
//        [_catalogView addGestureRecognizer:({
//            UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hiddenCatalog)];
//            tap;
//        })];
    }
    return _catalogView;
}

-(UIPageViewController *)pageViewController
{
    if (!_pageViewController) {
        ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
        UIPageViewControllerTransitionStyle style;
        switch (pageType) {
            case ZYHRealTypePage:
                style = UIPageViewControllerTransitionStylePageCurl;
                break;
            default:
                style = UIPageViewControllerTransitionStyleScroll;
                break;
        }
        _pageViewController = [[ZHPageViewController alloc] initWithTransitionStyle:style navigationOrientation:UIPageViewControllerNavigationOrientationHorizontal options:nil];
        _pageViewController.delegate = self;
        if (pageType != ZYHNoneTypePage) {
            _pageViewController.dataSource = self;
            _pageViewController.doubleSided = (style == UIPageViewControllerTransitionStylePageCurl);
        }
        
//        [self.view addSubview:_pageViewController.view];
    }
    return _pageViewController;
}

-(UIView *)brightnessView
{
    if (!_brightnessView) {
        _brightnessView = [[UIView alloc] initWithFrame:[UIScreen mainScreen].bounds];
        _brightnessView.backgroundColor = [UIColor blackColor];
        _brightnessView.alpha = kConfigMaxBrightnessValue - [ZYHReadConfigManager sharedInstance].brightness;
        _brightnessView.userInteractionEnabled = NO;
    }
    return _brightnessView;
}

- (ZYHReadDownloadView *)ReadDownloadView {
    if (_ReadDownloadView == nil) {
        _ReadDownloadView = [[ZYHReadDownloadView alloc]initWithFrame:CGRectMake(0, screenHeight, screenWidth, 408)];
        _ReadDownloadView.backgroundColor = [UIColor clearColor];
    }
    return _ReadDownloadView;
}

- (DuanPingListView *)DPListView {
    if (_DPListView == nil) {
        _DPListView = [[DuanPingListView alloc]initWithFrame:CGRectMake(0, screenHeight, screenWidth, screenHeight-143)];
        _DPListView.backgroundColor = [UIColor clearColor];
    }
    return _DPListView;
}

- (ZYHReadChooseFontView *)ChooseFontView {
    if (_ChooseFontView == nil) {
        _ChooseFontView = [[ZYHReadChooseFontView alloc]initWithFrame:CGRectMake(0, 0, screenWidth, screenHeight)];
        _ChooseFontView.backgroundColor = [UIColor clearColor];
    }
    return _ChooseFontView;
}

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
    [HttpTools PostBriefSendcommentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",_bookDetaModel._id],@"cid":[NSString stringWithFormat:@"%@",self.NowChapterDetailsModel.chapterid],@"did":[NSString stringWithFormat:@"%@",self.DuanMessageDic[@"id"]],@"content": _DuanPingtextView.text} success:^(id  _Nonnull json) {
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
    [params setObject:[NSString stringWithFormat:@"%@",self.bookDetaModel._id] forKey:@"bid"];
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
- (NSTimer *)timer{
    if (!_timer){
        _timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(fire:) userInfo:nil repeats:YES];
    }
    return _timer;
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
    [self.timer invalidate];
    self.timer = nil;
    self.LuYinTime = 0;
    [self.timer fire];
}

- (void)stopTimer{
    [self.timer invalidate];
    self.timer = nil;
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
    [HttpTools addCommentWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_bookDetaModel._id], @"content": _NametextF.text,@"chapterid":[NSString stringWithFormat:@"%@",self.NowChapterDetailsModel.chapterid]} success:^(id  _Nonnull json) {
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

#pragma mark - ReadFirstPageViewControllerDelegate

- (void)ReadFirstPagenextPage{//首页点击下一页
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {
            [self p_setAfterOrBeforeViewControllerWithBefore:NO mirror:YES];
        }else{
            [self p_setAfterOrBeforeViewControllerWithBefore:NO];
        }
    }else{
        NSString * charpterId = self.charpterDBs[0].chapterid;
        [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                self.NowChapterDetailsModel = model;
                self.Nowpage = 0;
                NSLog(@"第一章第一页%@",self.NowChapterDetailsModel);
                NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    NSAttributedString * content = segmentationDic[@"content"];
                    NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                    //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                    [self.coverController setController:[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic] animated:YES isAbove:NO];
                    
                }
                //默认加载上一章或下一章的数据
                [self p_downloads];
            }else{
                [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
            }
        }];
    }
    [self p_saveRecord];
}

- (void)ReadFirstPageClickLeftBackBtn{
    [self gotoTopLeftBack];
}

- (void)GoMainTabbar{
    self.pageViewController.view.userInteractionEnabled = YES;
}

#pragma mark - 内容页的点击事件和代理 ZYHReadBookContentControllerDelegate

-(void)nextPage:(ZYHReadBookContentViewController *)controller
{
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {
            [self p_setAfterOrBeforeViewControllerWithBefore:NO mirror:YES];
        }else{
            self.pageViewController.view.userInteractionEnabled = NO;
            [self performSelector:@selector(GoMainTabbar) withObject:nil afterDelay:0.5];
            [self p_setAfterOrBeforeViewControllerWithBefore:NO];
        }
    }else{//覆盖
        [self clickNext];
    }
    [self p_saveRecord];
}

-(void)lastPage:(ZYHReadBookContentViewController *)controller
{
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl){
            [self p_setAfterOrBeforeViewControllerWithBefore:YES mirror:YES];
        }
        else{
            self.pageViewController.view.userInteractionEnabled = NO;
            [self performSelector:@selector(GoMainTabbar) withObject:nil afterDelay:0.5];
            [self p_setAfterOrBeforeViewControllerWithBefore:YES];
        }
    }else{//覆盖
        [self clickLast];
    }
    [self p_saveRecord];
}
//触发了点击屏幕中间方法
-(void)invokeMenu:(ZYHReadBookContentViewController *)controller
{
    if (self.menuView.hidden == NO) {
//        [self.menuView dismiss];
        [self.menuView hiddenAnimation:YES];
    }else{
        [self.menuView showAnimation:YES];
        self.menuView.NowReadbookDetaModel = self.bookDetaModel;
        self.menuView.charpterIDsArr = self.charpterIDsArr;
        self.menuView.charpterDBs = self.charpterDBs;
        self.menuView.Nowpage = self.Nowpage;
        self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
        
//        self.menuView = [[ZYHMenuView alloc] init];
//        self.menuView.delegate = self;
//        self.menuView.charpterDBs = self.charpterDBs;
//        self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
//        self.menuView.Nowpage = self.Nowpage;
//        [self.menuView showInView:self.view];
    }
}

-(void)ClickLeftBackBtn{
    [self gotoTopLeftBack];
}

-(void)ClickRightPLBtn{
    ChapterReviewsViewController *CRVc = [[ChapterReviewsViewController alloc] init];
    CRVc.BookMessageModel = self.bookDetaModel;
    if (self.NowChapterDetailsModel.chapterid != nil) {
        CRVc.LookCharpterPLID = self.NowChapterDetailsModel.chapterid;
    }else{
        CRVc.LookCharpterPLID = @"";
    }
    [self.navigationController pushViewController:CRVc animated:YES];
}

#pragma mark - LSYReadViewControllerDelegate
-(void)readViewClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    [UIView animateWithDuration:0.3 animations:^{
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
        self.bottomView.frame = CGRectMake(0, screenHeight, screenWidth, 49+SAFEAREABOTTOMHEIGHT);
        self.ReadDownloadView.frame = CGRectMake(0, screenHeight, screenWidth, 408);
        self.DPListView.frame = CGRectMake(0, screenHeight, screenWidth, screenHeight-143);
        self.DuanLuoPeiYinView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, screenHeight-143);
    } completion:^(BOOL finished) {
        self.FXView = nil;
        self.bottomView = nil;
        self.ReadDownloadView = nil;
        self.DPListView = nil;
        self.DuanLuoPeiYinView = nil;
        [self.maskBtn removeFromSuperview];
    }];
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.DarkBGBtn];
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
    RankView.bookId = self.bookDetaModel._id;
    RankView.cid = self.NowChapterDetailsModel.chapterid;
    RankView.did = [NSString stringWithFormat:@"%@",self.DuanMessageDic[@"id"]];
    RankView.OpenHead = @"No";
    [RankView loadFansGiftData];
}
-(void)readViewClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [self.maskBtn addSubview:self.DPListView];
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
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = uid;
    [self.navigationController pushViewController:centerVc animated:YES];
}
#pragma mark - 请求段评数量
- (void)PostDuanPingShuLiang{
    [HttpTools PostBriefQuantityWithParams:@{@"cid":[NSString stringWithFormat:@"%@",_NowChapterDetailsModel.chapterid]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"data"];
            self.DuanQQDic = @{@"SFDuanQQG":@"Yes",
                               @"Cid":[NSString stringWithFormat:@"%@",self.NowChapterDetailsModel.chapterid],
                               @"DataArr":DataArr
            };
            ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
            if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
                if ([self.pageViewController.viewControllers.firstObject isKindOfClass:[ZYHReadBookContentViewController class]]) {
                    ZYHReadBookContentViewController *readController = self.pageViewController.viewControllers.firstObject;
                    [readController UpdetaDuanDic:self.DuanQQDic];
                }
            }else if (pageType == ZYHCoverPage) {//覆盖
                if ([self.coverController.currentController isKindOfClass:[ZYHReadBookContentViewController class]]) {
                    ZYHReadBookContentViewController *readController = (ZYHReadBookContentViewController *)self.coverController.currentController;
                    [readController UpdetaDuanDic:self.DuanQQDic];
                }
            }else{
                [self.scrollController ReloadAndPostDuanPingShuLiang];
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"st"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

#pragma mark - ReadViewScrollControllerDelegate

- (void)invokeReadViewScrollMenu:(ReadViewScrollController *)controller{
    if (self.menuView.hidden == NO) {
        [self.menuView hiddenAnimation:YES];
    }else{
        [self.menuView showAnimation:YES];
        self.menuView.NowReadbookDetaModel = self.bookDetaModel;
        self.menuView.charpterIDsArr = self.charpterIDsArr;
        self.menuView.charpterDBs = self.charpterDBs;
        self.menuView.Nowpage = self.Nowpage;
        self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
    }
}

- (void)ScrollbuyBatchChapterClick{
    BulkSubscriptionViewController *vc = [[BulkSubscriptionViewController alloc] init];
    vc.BookMessageModel = self.bookDetaModel;
    vc.NowChapterDetailsModel = self.NowChapterDetailsModel;
    vc.delegate = self;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)ScrollClickBackBtn{
    [self gotoTopLeftBack];
}

-(void)SCVClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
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
-(void)SCVClickPYBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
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
-(void)SCVClickFXBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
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
-(void)SCVClickDSBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
    RankView.bookId = self.bookDetaModel._id;
    RankView.cid = self.NowChapterDetailsModel.chapterid;
    RankView.did = [NSString stringWithFormat:@"%@",self.DuanMessageDic[@"id"]];
    RankView.OpenHead = @"No";
    [RankView loadFansGiftData];
}
-(void)SCVClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    self.DuanMessageDic = DuanMesDic;
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [self.maskBtn addSubview:self.DPListView];
    self.DPListView.delegate = self;
    self.DPListView.DuanMessDic = DuanMesDic;
    [UIView animateWithDuration:0.3 animations:^{
        self.DPListView.frame = CGRectMake(0, 143, screenWidth, screenHeight-143);
    } completion:^(BOOL finished) {

    }];
}
//充值
- (void)lsySubscribeViewGotoCharge{
    [self maskBtnDidClick];
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        NoLoginRechargeViewController *rechargeVc = [[NoLoginRechargeViewController alloc] init];
        [self.navigationController pushViewController:rechargeVc animated:YES];
    }else{
        RechargeViewController *rechargeVc = [[RechargeViewController alloc] init];
        [self.navigationController pushViewController:rechargeVc animated:YES];
    }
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


//订阅本章
- (void)lsySubscribeViewSubcribeCurrentChapter:(BookChapterDetailsModel *)CurrentChapter WithAuto:(NSString *)Auto{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"您还未解锁章节，暂时无法阅读", nil) preferredStyle:UIAlertControllerStyleAlert];

        UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"立即解锁" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            NSMutableDictionary *params = [[NSMutableDictionary alloc]init];
            [params setValue:self.bookDetaModel._id forKey:@"_id"];
            [params setValue:CurrentChapter.chapterid forKey:@"chapterid"];
            [params setValue:[self GetIapReceipt] forKey:@"receipt"];//凭证
            [params setValue:@"1" forKey:@"brief"];
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
            [HttpTools bookSubscribeWithUrl:@"subscribe/receipt/" withParams:params Success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:nil];
                LSYSubscribeModel *model = [LSYSubscribeModel mj_objectWithKeyValues:json];
                if (model.success) {
//                    NSString *content = model.body;
                    NSDictionary * Dic = json;
                    NSString *content = [NSString dictionaryToJSONString:Dic];
                    //文件地址
                    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
                    NSFileManager *fileManager = [NSFileManager defaultManager];
                    //bookid chapterid time时间戳
                    NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%@.txt",[NSString stringWithFormat:@"%@",self.bookDetaModel._id],[NSString stringWithFormat:@"%@",CurrentChapter.chapterid],model.timestamp]];
                    NSLog(@"filePath: %@",filePath);
                    NSString *dirPath = [filePath stringByDeletingLastPathComponent];
                    BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                    //判断文件夹是否存在
                    if (isDirExist) {
                    }else{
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
                    BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id] AndChapterID:[NSString stringWithFormat:@"%@",CurrentChapter.chapterid]];
                    [ChapterDBModel updateChapterMessage:^{
                        ChapterDBModel.isUnlock = @"1";
                        ChapterDBModel.upTimestamp = model.timestamp.longLongValue;
                    }];
                    [self findUserFinance];
                    [self p_updateChapter];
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
        NSMutableDictionary *params = [[NSMutableDictionary alloc]init];
        [params setValue:self.bookDetaModel._id forKey:@"_id"];
        [params setValue:CurrentChapter.chapterid forKey:@"chapterid"];
        [params setValue:@"1" forKey:@"brief"];
        [params setValue:Auto forKey:@"auto"];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools bookSubscribeWithUrl:@"book/subscribe/" withParams:params Success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            LSYSubscribeModel *model = [LSYSubscribeModel mj_objectWithKeyValues:json];
            if (model.success) {
                
                BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                if ([Auto isEqualToString:@"1"]) {
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = YES;
                        bookRLMObj.needupDate = YES;
                    }];
                }else{
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = NO;
                        bookRLMObj.needupDate = YES;
                    }];
                }
                [self findUserFinance];
                [self p_updateChapter];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
        }];
    }
}//订阅本章

#pragma mark 查询我的余额
-(void)findUserFinance{
    [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
    } failure:^(NSError * _Nonnull error) {
    }];
}

- (void)lsySubscribeViewSubcribeBatchChapter{
    [self maskBtnDidClick];
    BulkSubscriptionViewController *vc = [[BulkSubscriptionViewController alloc] init];
    vc.BookMessageModel = self.bookDetaModel;
    vc.NowChapterDetailsModel = self.NowChapterDetailsModel;
    vc.delegate = self;
    [self.navigationController pushViewController:vc animated:YES];
}//批量订阅

- (void)lsySubscribeViewSubcribeBatchChapterSuccess{
    {
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"BookReadView 判断%@需要更新章节目录 即将进行网络请求",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.bookDetaModel._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BookChapterListModel *model = json;
            if (model.success) {
                BookDBRLMObject *NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                if (model.chapters != nil) {
                    self.charpterDBs = model.chapters;
                    [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                    NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                    NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                    for (int i = 0; i<model.chapters.count; i++) {
                        BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                        BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                        
                        bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                        bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.bookDetaModel._id];
                        bookRLMModel.author = [NSString stringWithFormat:@"%@",self.bookDetaModel.author];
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
    }
}//批量订阅成功

#pragma mark - Delegate

//返回
-(void)backAction
{
    [self.navigationController popViewControllerAnimated:YES];
}

//刷新当前章节
-(void)reloadAction
{
//    [self invokeMenu:_pageViewController.viewControllers.firstObject];
//    [self showLoading:@"正在刷新章节..." cancel:nil];
//    RDForceUpdateApi *api = [[RDForceUpdateApi alloc] init];
//    api.bookId = self.bookDetail.bookId;
//    api.charpters = @[@(self.bookDetail.charpterModel.charpterId)];
//    [api startWithCompletionBlock:^(RDBaseApi * _Nonnull request, NSString * _Nonnull error) {
//        [self hideLoading];
//        if (!error) {
//            RDCharpterModel *model = api.charptersContent.firstObject;
//            if (model.content.length == 0) {
//                [self showText:@"内容不存在"];
//                return;
//            }
//            [self showText:@"刷新成功"];
//            [RDCharpterDataManager insertObjectsWithCharpters:api.charptersContent];
//
//            self.bookDetail.charpterModel = model;
//            self.bookDetail.page = 0;
//            [RDReadRecordManager insertOrReplaceModel:self.bookDetail];
//
//            [ZYHReadPageView paginateWithContent:self.bookDetail.charpterModel.content charpter:self.bookDetail.charpterModel.name bounds:CGRectMake(0, 0, ScreenWidth-kLeftMargin-kRightMargin, ScreenHeight-kTopMargin-self.bottomHeight) complete:^(NSDictionary *segmentationDic) {
//                [self.pageViewController setViewControllers:@[[self p_creatReadController:self.bookDetail.charpterModel.name content:[self p_getCurPageContentWithContent:content page:[self p_safePage:self.bookDetail.page totalPages:pages.count] pages:pages] page:[self p_safePage:self.bookDetail.page totalPages:pages.count] totalPage:pages.count charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpters.count charpterModel:self.bookDetail.charpterModel charpterContent:content pages:pages]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
//            }];
//
//        }
//        else{
//            [self showText:error];
//        }
//    }];
    
}


-(void)cancelShowMenu:(ZYHMenuView *)menu
{
    [self invokeMenu:self.pageViewController.viewControllers.firstObject];
}

-(void)dealloc
{
//    [RDCacheModel sharedInstance].book = nil;
//    [[RDCacheModel sharedInstance] archive];

}

#pragma mark 打开菜单栏
- (void)ClickMoreBtn:(UIButton *)Btn{
    
}
#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    [UIView animateWithDuration:0.3 animations:^{
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
        self.bottomView.frame = CGRectMake(0, screenHeight, screenWidth, 49+SAFEAREABOTTOMHEIGHT);
        self.ReadDownloadView.frame = CGRectMake(0, screenHeight, screenWidth, 408);
        self.DPListView.frame = CGRectMake(0, screenHeight, screenWidth, screenHeight-143);
        self.SendDuanPingView.frame = CGRectMake(0, screenHeight, screenWidth, 284+SAFEAREABOTTOMHEIGHT);
        self.DuanLuoPeiYinView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, screenHeight-143);
    } completion:^(BOOL finished) {
        self.FXView = nil;
        self.bottomView = nil;
        self.ReadDownloadView = nil;
        self.DPListView = nil;
        self.SendDuanPingView = nil;
        self.DuanLuoPeiYinView = nil;
        [self.maskBtn removeFromSuperview];
        [self.DarkBGBtn removeFromSuperview];
    }];
    [self stopTimer];
}

- (void)DarkBtnDidClick {
    [UIView animateWithDuration:0.3 animations:^{
        self.SendDuanPingView.frame = CGRectMake(0, screenHeight, screenWidth, 284+SAFEAREABOTTOMHEIGHT);
    } completion:^(BOOL finished) {
        self.SendDuanPingView = nil;
        [self.DarkBGBtn removeFromSuperview];
    }];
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
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/?d=%@",self.bookDetaModel._id,self.DuanMessageDic[@"content"]];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/?d=%@",self.bookDetaModel._id,self.DuanMessageDic[@"content"]];
        }
        utf8String = AFPercentEscapedStringFromString(utf8String);
        NSString *title = self.bookDetaModel.title;
        NSString *description = self.bookDetaModel.shortIntro;
        NSData *previewImageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]],1);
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
            message.title = self.bookDetaModel.title;
            message.description = self.bookDetaModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id]);
                ext.extInfo = self.bookDetaModel.title;
            }else{
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id]);
                ext.extInfo = self.bookDetaModel.title;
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
            message.title = self.bookDetaModel.title;
            message.description = self.bookDetaModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
//                ext.url = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id]);
                ext.extInfo = self.bookDetaModel.title;
            }else{
//                ext.url = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.url = AFPercentEscapedStringFromString([NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id]);
                ext.extInfo = self.bookDetaModel.title;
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
                utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
            }else{
                utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
            }
            utf8String = AFPercentEscapedStringFromString(utf8String);
//            message.text = self.SelectModel.title;
            message.text = utf8String;
            WBImageObject *imageObject = [WBImageObject object];
            imageObject.imageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]], 1.0);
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
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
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
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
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

#pragma mark -  UIGestureRecognizer Delegate
//解决TabView与Tap手势冲突
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
{
    if ([NSStringFromClass([touch.view class]) isEqualToString:@"UITableViewCellContentView"]) {
        return NO;
    }
    return  YES;
}

-(void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    //CGFloat SafeBottomSpacing = ((AppDelegate.getStatusHeight > 20) ? 0 : 0);
    
    _menuView.frame = self.view.frame;
    _catalogView.frame = CGRectMake(-ViewSize(self.view).width, 0, 2*ViewSize(self.view).width, ViewSize(self.view).height);
}

#pragma mark - Privite Method
-(void)catalogShowState:(BOOL)show
{
    if (show) {
        self.catalogView.list = _charpterDBs;
        [self.catalogView updateColor];
        _catalogView.chapter = [self p_getCurCharpter];
        self.catalogView.NowbookID = self.bookDetaModel._id;
        self.catalogView.bookNameLabel.text = self.bookDetaModel.title;
        self.catalogView.catalogCountLabel.text = [NSString stringWithFormat:@"共%lu章",(unsigned long)_charpterDBs.count];
        [self.catalogView.tableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:[self p_getCurCharpter] inSection:0]
        animated:YES
          scrollPosition:UITableViewScrollPositionMiddle];
    }
    
    show?({
        _catalogView.hidden = !show;
        [UIView animateWithDuration:0.3 animations:^{
            self.catalogView.frame = CGRectMake(0, 0,2*ViewSize(self.view).width, ViewSize(self.view).height);
            
        } completion:^(BOOL finished) {
//            [_catalogView insertSubview:[[UIImageView alloc] initWithImage:[self blurredSnapshot]] atIndex:0];
        }];
    }):({
//        if ([_catalogView.subviews.firstObject isKindOfClass:[UIImageView class]]) {
//            [_catalogView.subviews.firstObject removeFromSuperview];
//        }
        [UIView animateWithDuration:0.3 animations:^{
             self.catalogView.frame = CGRectMake(-ViewSize(self.view).width, 0, 2*ViewSize(self.view).width, ViewSize(self.view).height);
        } completion:^(BOOL finished) {
            self.catalogView.hidden = !show;
            
        }];
    });
}
-(void)hiddenCatalog
{
    [self catalogShowState:NO];
}

- (void)ZYHCatalogmenuViewJumpChapter:(NSUInteger)chapter page:(NSUInteger)page{
    [self menuViewJumpChapter:chapter page:page];
}

#pragma mark - Menu View Delegate
-(void)menuViewDidHidden:(ZYHMenuView *)menu
{

}

-(void)menuViewDidAppear:(ZYHMenuView *)menu
{
    
}

-(void)menuViewInvokeCatalog:(ZYHBottomMenuView *)bottomMenu
{
    [_menuView hiddenAnimation:NO];
    [self catalogShowState:YES];
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
        
    }else if (pageType == ZYHCoverPage) {//覆盖
        
    }else{
        
    }
}

-(void)menuViewJumpChapter:(NSUInteger)chapter page:(NSUInteger)page
{
    //chapter 要跳转的章节的下标
    if (0<=chapter&&chapter<self.charpterIDsArr.count) {
        
        NSString * chapterJumpid = self.charpterIDsArr[chapter];
        
        ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
        if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
            [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:chapterJumpid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                if (success) {
                    self.NowChapterDetailsModel = model;
                    self.Nowpage = 0;
                    NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel);
                    NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        self.Nowpage = 0;
                        NSAttributedString * content = segmentationDic[@"content"];
                        NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                        //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                        
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self.pageViewController setViewControllers:@[[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:0 totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                        });
                        
                        self.menuView.NowReadbookDetaModel = self.bookDetaModel;
                        self.menuView.charpterIDsArr = self.charpterIDsArr;
                        self.menuView.charpterDBs = self.charpterDBs;
                        self.menuView.Nowpage = self.Nowpage;
                        self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
                    }
                    //默认加载上一章或下一章的数据
                    [self p_downloads];
                }else{
                    [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
                }
            }];
        }else if (pageType == ZYHCoverPage) {//覆盖
            [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:chapterJumpid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                if (success) {
                    self.NowChapterDetailsModel = model;
                    self.Nowpage = 0;
                    NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel);
                    NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        self.Nowpage = 0;
                        NSAttributedString * content = segmentationDic[@"content"];
                        NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                        //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                        [self.coverController setController:[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]];
                        
                        self.menuView.NowReadbookDetaModel = self.bookDetaModel;
                        self.menuView.charpterIDsArr = self.charpterIDsArr;
                        self.menuView.charpterDBs = self.charpterDBs;
                        self.menuView.Nowpage = self.Nowpage;
                        self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
                    }
                    //默认加载上一章或下一章的数据
                    [self p_downloads];
                }else{
                    [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
                }
            }];
        }else {//滚动
            [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:chapterJumpid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                if (success) {
                    self.NowChapterDetailsModel = model;
                    self.Nowpage = 0;
                    NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel);
                    NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        self.Nowpage = 0;
                        self.scrollController.BookMessageModel = self.bookDetaModel;
                        self.scrollController.charpterIDsArr = self.charpterIDsArr;
                        self.scrollController.charpterDBs = self.charpterDBs;
                        self.scrollController.Nowpage = self.Nowpage;
                        self.scrollController.NowChapterDetailsModel = self.NowChapterDetailsModel;
                        [self.scrollController CSHFF:@"No"];
                        
                        self.menuView.NowReadbookDetaModel = self.bookDetaModel;
                        self.menuView.charpterIDsArr = self.charpterIDsArr;
                        self.menuView.charpterDBs = self.charpterDBs;
                        self.menuView.Nowpage = self.Nowpage;
                        self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
                        
                        
                        
                        NSString * chapterID = self.NowChapterDetailsModel.chapterid;
                        NSInteger index = [self.charpterIDsArr indexOfObject:chapterID];
                        CGFloat lastCharpterPercent = (index/(CGFloat)self.charpterIDsArr.count)*100;
                        
                        BookReadRecordDBRLMObject *OldReadRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.bookDetaModel._id];
                        if (OldReadRecordModel != nil) {
                            [OldReadRecordModel updateReadRecord:^{
                                OldReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.bookDetaModel._id];
                                OldReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.bookDetaModel.title];
                                OldReadRecordModel.author = [NSString stringWithFormat:@"%@",self.bookDetaModel.author];
                                OldReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.bookDetaModel.cover];
                                OldReadRecordModel.readProgress = [NSString stringWithFormat:@"%.1f%%",lastCharpterPercent];
                                OldReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)index];
                                OldReadRecordModel.lastReadChaptersID = self.NowChapterDetailsModel.chapterid;
                                OldReadRecordModel.lastReadChaptersName = self.NowChapterDetailsModel.title;
                                OldReadRecordModel.lastReadChaptersPage = @"0";
                                OldReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.bookDetaModel.cat];
                                OldReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
                                OldReadRecordModel.slidingDistance = @"0";
                            }];
                        }else{
                            BookReadRecordDBRLMObject *ReadRecordModel = [[BookReadRecordDBRLMObject alloc] init];
                            ReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.bookDetaModel._id];
                            ReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.bookDetaModel.title];
                            ReadRecordModel.author = [NSString stringWithFormat:@"%@",self.bookDetaModel.author];
                            ReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.bookDetaModel.cover];
                            ReadRecordModel.readProgress = [NSString stringWithFormat:@"%.1f%%",lastCharpterPercent];
                            ReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)index];
                            ReadRecordModel.lastReadChaptersID = self.NowChapterDetailsModel.chapterid;
                            ReadRecordModel.lastReadChaptersName = self.NowChapterDetailsModel.title;
                            ReadRecordModel.lastReadChaptersPage = @"0";
                            ReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.bookDetaModel.cat];
                            ReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
                            ReadRecordModel.slidingDistance = @"0";
                            [ReadRecordModel joinToReadRecord];
                        }
                    }
                    //默认加载上一章或下一章的数据
                    [self p_downloads];
                }else{
                    [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
                }
            }];
        }
    }
}
-(void)gotoSetting{
    
}

- (void)gotoMoreSetting{
    ReadBottomMoreSettingViewController *vc = [ReadBottomMoreSettingViewController new];
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)gotoReadFontView{
    [self.ChooseFontView updateColor];
    [self.view addSubview:self.ChooseFontView];
}

-(void)gotoCache{
//    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
//    [keyWin addSubview:self.maskBtn];
//    [self.maskBtn addSubview:self.ReadDownloadView];
//    self.ReadDownloadView.delegate = self;
//    self.ReadDownloadView.chapter = [self p_getCurCharpter];
//    self.ReadDownloadView.NowReadbookDetaModel = self.bookDetaModel;
//    self.ReadDownloadView.list = _charpterDBs;
//    [UIView animateWithDuration:0.3 animations:^{
//        self.ReadDownloadView.frame = CGRectMake(0, screenHeight-388, screenWidth, 408);
//    } completion:^(BOOL finished) {
//
//    }];
    [self maskBtnDidClick];
    LSYBatchSubscribeViewController *vc = [[LSYBatchSubscribeViewController alloc] init];
    vc.BookMessageModel = self.bookDetaModel;
    vc.delegate = self;
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)gotoTopLeftBack{
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)gotoGiftView{
    NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
    RankView.bookId = self.bookDetaModel._id;
    RankView.cid = self.NowChapterDetailsModel.chapterid;
    RankView.did = @"";
    RankView.OpenHead = @"No";
    [RankView loadFansGiftData];
}

-(void)gotoPLView{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentPopupWindowLoginPage];
        return;
    }
    
    ChapterReviewsViewController *CRVc = [[ChapterReviewsViewController alloc] init];
    CRVc.BookMessageModel = self.bookDetaModel;
    if (self.NowChapterDetailsModel.chapterid != nil) {
        CRVc.LookCharpterPLID = self.NowChapterDetailsModel.chapterid;
    }else{
        CRVc.LookCharpterPLID = @"";
    }
    [self.navigationController pushViewController:CRVc animated:YES];
    
//    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
//    [keyWin addSubview:self.maskBtn];
//    [self.maskBtn addSubview:self.bottomView];
//
//    [UIView animateWithDuration:0.3 animations:^{
//        self.bottomView.frame = CGRectMake(0, screenHeight -49 - SAFEAREABOTTOMHEIGHT, screenWidth, 49+SAFEAREABOTTOMHEIGHT);
//    } completion:^(BOOL finished) {
//
//    }];
}

-(void)gotoTopZPXQ{
    [self goToBookDetailsWithID:self.bookDetaModel._id WithLastVCName:@"ZYHBookReadViewController" WithBookType:self.bookDetaModel.zt];
}

-(void)gotoTopWDSJ{
    TabBarViewController * NewTab = [[TabBarViewController alloc] init];
    NewTab.selectedIndex = 1;
    [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
    [(NavigationViewController *)(self.navigationController) UpdateColor];
}

-(void)gotoListen{
    [kWYPlayerVC playWithBookModel:self.bookDetaModel andBookChapterDetailsModel:self.NowChapterDetailsModel];
//    UIViewController *vc = [GKWYMusicTool visibleViewController];
//    [vc.navigationController.childViewControllers enumerateObjectsUsingBlock:^(__kindof UIViewController * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        if ([obj isKindOfClass:[ListenBookMainViewController class]]) {
//            [obj removeFromParentViewController];
//        }
//    }];
//    if(![self.navigationController.topViewController isKindOfClass:[ListenBookMainViewController class]]) {
//        [self.navigationController pushViewController:kWYPlayerVC animated:YES];
//    }
    NavigationViewController *nav = [[NavigationViewController alloc] initWithRootViewController:kWYPlayerVC];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [[GKWYMusicTool visibleViewController] presentViewController:nav animated:YES completion:nil];
}

-(void)gotoTopTSZJ{
    
}

-(void)gotoLastPageVC{
    ReadLastPageViewController *detailsVc = [[ReadLastPageViewController alloc] init];
    detailsVc.BookMessageModel = self.bookDetaModel;
    [self.navigationController pushViewController:detailsVc animated:YES];
}
#pragma mark - 改变翻页模式 changePageStyle
-(void)changePageStyle:(NSNotification *)no{
//    [_menuView hiddenAnimation:NO];
    [self GetRightLabText];
    [_menuView refreshBlackView];
    [_catalogView updateColor];
    if (_pageViewController != nil) {
        [_pageViewController.view removeFromSuperview];
        [_pageViewController removeFromParentViewController];
        _pageViewController = nil;
    }
    if (_coverController != nil) {
        [_coverController.view removeFromSuperview];
        [_coverController removeFromParentViewController];
        _coverController = nil;
    }
    if (_scrollController != nil) {
        [_scrollController.view removeFromSuperview];
        [_scrollController removeFromParentViewController];
        _scrollController = nil;
    }
//    if (_menuView != nil) {
//        [_menuView removeFromSuperview];
//        _menuView = nil;
//    }
//    if (_catalogView != nil) {
//        [_catalogView removeFromSuperview];
//        _catalogView = nil;
//    }
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {

        [self addChildViewController:self.pageViewController];
        [self.view insertSubview:_pageViewController.view atIndex:0];
        [self.view addSubview:self.menuView];
        [self.view addSubview:self.catalogView];
        if ([self.bookDetaModel.isfree intValue] == 1) {
//            self.ADView.hidden = NO;
//            self.bottomHeight = kBottomMargin+70;
//            [self.view insertSubview:self.ADView atIndex:0];
//            self.pageViewController.view.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-70);
            self.pageViewController.view.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        }else{
//            [self.ADView removeFromSuperview];
            self.pageViewController.view.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        }
        
        if ([self.ISZhiDingZhangJie isEqualToString:@"Yes"]) {
            self.ISZhiDingZhangJie  = @"No";
            //看过
            self.Nowpage = 0;
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.pageViewController setViewControllers:@[[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                });
                
                self.menuView.NowReadbookDetaModel = self.bookDetaModel;
                self.menuView.charpterIDsArr = self.charpterIDsArr;
                self.menuView.charpterDBs = self.charpterDBs;
                self.menuView.Nowpage = self.Nowpage;
                self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
            }
        }else{
            BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.bookDetaModel._id];
            if (!readRecordModel) {
                //未看过
                ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.delegate = self;
                ReadFirstPageController.mirror = NO;
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.pageViewController setViewControllers:@[ReadFirstPageController] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                });
                
                NSMutableArray *charpters = [NSMutableArray array];
                if (self.charpterDBs.count>1) {
                    BookChapterDetailsModel *model1 = self.charpterDBs[0];
                    BookChapterDetailsModel *model2 = self.charpterDBs[1];
                    [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
                }
                [ZYHCharpterManager slientDownWithBookId:self.bookDetaModel._id charpterIds:charpters.copy];
            }else{
                //看过
                self.Nowpage = [readRecordModel.lastReadChaptersPage integerValue];
                NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    NSAttributedString * content = segmentationDic[@"content"];
                    NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                    //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [self.pageViewController setViewControllers:@[[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]] direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
                    });
                    
                    self.menuView.NowReadbookDetaModel = self.bookDetaModel;
                    self.menuView.charpterIDsArr = self.charpterIDsArr;
                    self.menuView.charpterDBs = self.charpterDBs;
                    self.menuView.Nowpage = self.Nowpage;
                    self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
                }
            }
        }
    }else if (pageType == ZYHCoverPage) {//覆盖
        _coverController = [[DZMCoverController alloc] init];
        _coverController.delegate = self;
        if ([self.bookDetaModel.isfree intValue] == 1) {
//            self.ADView.hidden = NO;
//            self.bottomHeight = kBottomMargin+70;
            [self.view insertSubview:_coverController.view atIndex:0];
//            [self.view insertSubview:self.ADView atIndex:0];
            _coverController.view.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        }else{
//            [self.ADView removeFromSuperview];
            [self.view insertSubview:_coverController.view atIndex:0];
            _coverController.view.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        }
        _coverController.view.backgroundColor = [UIColor clearColor];
        
        [self.view addSubview:self.menuView];
        [self.view addSubview:self.catalogView];
        if ([self.ISZhiDingZhangJie isEqualToString:@"Yes"]) {
            self.ISZhiDingZhangJie  = @"No";
            
            self.Nowpage = 0;
            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
            if ([segmentationDic[@"Code"] intValue] == 200) {
                NSAttributedString * content = segmentationDic[@"content"];
                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                [self.coverController setController:[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]];
                self.menuView.NowReadbookDetaModel = self.bookDetaModel;
                self.menuView.charpterIDsArr = self.charpterIDsArr;
                self.menuView.charpterDBs = self.charpterDBs;
                self.menuView.Nowpage = self.Nowpage;
                self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
            }
        }else{
            BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.bookDetaModel._id];
            if (!readRecordModel) {
                //未看过
                ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.delegate = self;
                ReadFirstPageController.mirror = NO;
                [_coverController setController:ReadFirstPageController];
                
                NSMutableArray *charpters = [NSMutableArray array];
                if (self.charpterDBs.count>1) {
                    BookChapterDetailsModel *model1 = self.charpterDBs[0];
                    BookChapterDetailsModel *model2 = self.charpterDBs[1];
                    [charpters addObjectsFromArray:@[model1.chapterid,model2.chapterid]];
                }
                [ZYHCharpterManager slientDownWithBookId:self.bookDetaModel._id charpterIds:charpters.copy];
            }else{
                //看过
                self.Nowpage = [readRecordModel.lastReadChaptersPage integerValue];
                NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    NSAttributedString * content = segmentationDic[@"content"];
                    NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                    //根据标题和内容转成富文本然后分页 总富文本content 总页数pages
                    [self.coverController setController:[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic]];
                    self.menuView.NowReadbookDetaModel = self.bookDetaModel;
                    self.menuView.charpterIDsArr = self.charpterIDsArr;
                    self.menuView.charpterDBs = self.charpterDBs;
                    self.menuView.Nowpage = self.Nowpage;
                    self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
                }
            }
        }
        
        
    }else {//滚动
        _scrollController = [[ReadViewScrollController alloc] init];
        
        [self.view insertSubview:_scrollController.view atIndex:0];
//        [self.view insertSubview:self.ADView atIndex:0];
        if ([self.bookDetaModel.isfree intValue] == 1) {
//            self.ADView.hidden = NO;
//            self.bottomHeight = kBottomMargin+70;
            _scrollController.view.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
            [self.view insertSubview:_scrollController.view atIndex:0];
        }else{
//            [self.ADView removeFromSuperview];
            _scrollController.view.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
            [self.view insertSubview:_scrollController.view atIndex:0];
        }
        _scrollController.view.backgroundColor = [UIColor clearColor];
        _scrollController.delegate = self;
        _scrollController.LastVCName = self.LastVCName;
        [self addChildViewController:_scrollController];
        [self.view addSubview:self.menuView];
        [self.view addSubview:self.catalogView];
        if ([self.IsFMView isEqualToString:@"Yes"]) {
            self.scrollController.BookMessageModel = self.bookDetaModel;
            self.scrollController.charpterIDsArr = self.charpterIDsArr;
            self.scrollController.charpterDBs = self.charpterDBs;
            self.scrollController.Nowpage = self.Nowpage;
            self.scrollController.NowChapterDetailsModel = self.NowChapterDetailsModel;
            [self.scrollController CSHFF:@"Yes"];
        }else{
            self.scrollController.BookMessageModel = self.bookDetaModel;
            self.scrollController.charpterIDsArr = self.charpterIDsArr;
            self.scrollController.charpterDBs = self.charpterDBs;
            self.scrollController.Nowpage = self.Nowpage;
            self.scrollController.NowChapterDetailsModel = self.NowChapterDetailsModel;
            [self.scrollController CSHFF:@"DYC"];
        }
    }
}

- (void)GetRightLabText{
    [HttpTools getCommentCountInChapterWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_bookDetaModel._id],@"chapterid":[NSString stringWithFormat:@"%@",_NowChapterDetailsModel.chapterid]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            self.CharpterCommentCount = [NSString stringWithFormat:@"%@",resDic[@"count"]];
            
            ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
            if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
                if ([self.pageViewController.viewControllers.firstObject isKindOfClass:[ZYHReadBookContentViewController class]]) {
                    ZYHReadBookContentViewController *readController = self.pageViewController.viewControllers.firstObject;
                    [readController UpdetaRightCount:self.CharpterCommentCount];
                }
            }else{
                if ([self.coverController.currentController isKindOfClass:[ZYHReadBookContentViewController class]]) {
                    ZYHReadBookContentViewController *readController = (ZYHReadBookContentViewController *)self.coverController.currentController;
                    [readController UpdetaRightCount:self.CharpterCommentCount];
                }
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"st"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

#pragma mark - DZMCoverControllerDelegate

// 切换结果
- (void)coverController:(DZMCoverController *)coverController currentController:(UIViewController *)currentController finish:(BOOL)isFinish
{
//    if (!isFinish) { // 切换失败
//
//        TempViewController *vc = (TempViewController *)currentController;
//
//        self.number = vc.textLabel.text.intValue;
//    }
    [self p_saveRecord];
}

// 滑动触发到上一个控制器
- (UIViewController *)coverController:(DZMCoverController *)coverController getAboveControllerWithCurrentController:(UIViewController *)currentController
{
    if ([currentController isKindOfClass:[ReadFirstPageViewController class]]){
        return nil;
    }else if ([currentController isKindOfClass:[BUDExpressFeedViewController class]]){
        BUDExpressFeedViewController *ReadBookController = (BUDExpressFeedViewController *)currentController;
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        self.IsFMView = @"No";
        self.IsKWView = @"No";
        ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:ReadBookController.page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
        return readController;
    }else{
        ZYHReadBookContentViewController *ReadBookController = (ZYHReadBookContentViewController *)currentController;
        
        NSInteger page = ReadBookController.page;   //当前页数
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数

        if (page == 0) {//在某一章的第一页
            if (charpter == 0) {//在第一章的第一页
                ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.delegate = self;
                ReadFirstPageController.mirror = NO;
                return ReadFirstPageController;
            }else{
                self.IsFMView = @"No";
                self.IsKWView = @"No";
                NSString * charpterId = self.charpterDBs[charpter-1].chapterid;
                BookChapterDetailsModel * WJJM = [BookChapterDetailsModel getDBCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId];
                if (WJJM.body.count == 0) {
                    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
                    [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                        if (success) {
                            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                            if ([segmentationDic[@"Code"] intValue] == 200) {
                                NSAttributedString * content = segmentationDic[@"content"];
                                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                                
                                ZYHReadBookContentViewController * FGNextreadController = [self p_creatReadController:model.title content:nil page:totalPage-1 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:NO charpterDic:segmentationDic];
                                
                                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                                    
                                    [self.coverController setController:FGNextreadController animated:YES isAbove:YES];
                                    [MBProgressHUD an_hideHudForView:nil];
                                });
                            }
                        }
                    }];
                    
                    return nil;
                }else{
                    __block ZYHReadBookContentViewController * NextreadController;
                    [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                        if (success) {
                            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                            if ([segmentationDic[@"Code"] intValue] == 200) {
                                NSAttributedString * content = segmentationDic[@"content"];
                                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                                
                                NextreadController = [self p_creatReadController:model.title content:nil page:totalPage-1 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:NO charpterDic:segmentationDic];
                                
                                [self.coverController setController:NextreadController animated:YES isAbove:YES];
                                
                            }
                        }
                    }];
                    return NextreadController;
                }
            }
        }else{//章节内翻页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            BOOL ADTimeISCS = NO;
            NSString *ReadTimeData = [UserDefaults objectForKey:kAppADVideoTime];
            if (ReadTimeData.length > 0) {
                NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                if (([NowtimeStr longLongValue]-[ReadTimeData longLongValue])>1800) {
                    ADTimeISCS = YES;
                }else{
                    ADTimeISCS = NO;
                }
            }else{
                ADTimeISCS = YES;
            }
            if ([self.bookDetaModel.isfree intValue] == 1&&ADTimeISCS == YES) {
                if (page == 5 ||page == 10 ||page == 15 ||page == 20) {
                    BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                    vc.delegate = self;
                    vc.mirror = NO;
                    vc.charpterDBs = self.charpterDBs;
                    [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:page totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:ReadBookController.charpterDic];
                    vc.charpterModel = charpterModel;
                    vc.charpterName = charpterModel.title;
                    vc.charpterDic = ReadBookController.charpterDic;
                    vc.rewardedAd = self.NowrewardedAd;
                    vc.NownativeAd = self.NownativeAd;
                    return vc;
                }else{
                    ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                    return readController;
                }
            }else{
                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                return readController;
            }
        }
    }
}

// 滑动触发到下一个控制器
- (UIViewController *)coverController:(DZMCoverController *)coverController getBelowControllerWithCurrentController:(UIViewController *)currentController
{
    if ([currentController isKindOfClass:[ReadFirstPageViewController class]]){
        if (self.charpterDBs.count == 0) {
            //数据数组为空，不用做任何处理
            return nil;
        }else{
            NSString * charpterId = self.charpterDBs[0].chapterid;
            __block ZYHReadBookContentViewController * NextreadController;
            [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                if (success) {
                    self.NowChapterDetailsModel = model;
                    self.Nowpage = 0;
                    NSLog(@"第一章第一页%@",self.NowChapterDetailsModel);
                    NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        NSAttributedString * content = segmentationDic[@"content"];
                        NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                        //根据标题和内容转成富文本然后分页 总富文本content 总页数pages

//                        [self.coverController setController:[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic] animated:YES isAbove:NO];
                        
                        NextreadController = [self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic];
                        
                    }
                }else{
                    [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
                }
            }];
            return NextreadController;
        }
    }else if ([currentController isKindOfClass:[BUDExpressFeedViewController class]]){
        BUDExpressFeedViewController *ReadBookController = (BUDExpressFeedViewController *)currentController;
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        self.IsFMView = @"No";
        self.IsKWView = @"No";
        ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:ReadBookController.page totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
        return readController;
    }else{
        ZYHReadBookContentViewController *ReadBookController = (ZYHReadBookContentViewController *)currentController;
        
        NSInteger page = ReadBookController.page;   //当前页数
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数

        if (page == ReadBookController.totalPage-1 && charpter == self.charpterDBs.count-1) {
            //当前在最后一章最后一页
            [self gotoLastPageVC];
            return nil;
        }
        if (page == ReadBookController.totalPage-1) {//在某一章的最后一页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            if (self.charpterDBs.count>charpter+1) {
                NSString * charpterId = self.charpterDBs[charpter+1].chapterid;
                BookChapterDetailsModel * WJJM = [BookChapterDetailsModel getDBCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId];
                if (WJJM.body.count == 0) {
                    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
                    [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                        if (success) {
                            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                            if ([segmentationDic[@"Code"] intValue] == 200) {
                                NSAttributedString * content = segmentationDic[@"content"];
                                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                                
                                ZYHReadBookContentViewController * FGNextreadController = [self p_creatReadController:model.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:NO charpterDic:segmentationDic];
                                
                                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                                    
                                    [self.coverController setController:FGNextreadController animated:YES isAbove:NO];
                                    [MBProgressHUD an_hideHudForView:nil];
                                });
                                
                            }
                        }
                    }];
                    return nil;
                }else{
                    __block ZYHReadBookContentViewController * NextreadController;
                    [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                        if (success) {
                            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                            if ([segmentationDic[@"Code"] intValue] == 200) {
                                NSAttributedString * content = segmentationDic[@"content"];
                                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                                
                                NextreadController = [self p_creatReadController:model.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:NO charpterDic:segmentationDic];
                            }
                        }
                    }];
                    return NextreadController;
                }
            }else{
                return nil;
            }
        }else{//章节内翻页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            BOOL ADTimeISCS = NO;
            NSString *ReadTimeData = [UserDefaults objectForKey:kAppADVideoTime];
            if (ReadTimeData.length > 0) {
                NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                if (([NowtimeStr longLongValue]-[ReadTimeData longLongValue])>1800) {
                    ADTimeISCS = YES;
                }else{
                    ADTimeISCS = NO;
                }
            }else{
                ADTimeISCS = YES;
            }
            if ([self.bookDetaModel.isfree intValue] == 1&&ADTimeISCS == YES) {
                if (page == 4||page == 9||page == 14||page == 19) {
                    BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                    vc.delegate = self;
                    vc.mirror = NO;
                    vc.charpterDBs = self.charpterDBs;
                    [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:ReadBookController.charpterDic];
                    vc.charpterModel = charpterModel;
                    vc.charpterName = charpterModel.title;
                    vc.charpterDic = ReadBookController.charpterDic;
                    vc.rewardedAd = self.NowrewardedAd;
                    vc.NownativeAd = self.NownativeAd;
                    return vc;
                }else{
                    ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                    return readController;
                }
            }else{
                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                return readController;
            }
        }
    }
}

// 点击上一页
- (void)clickLast
{
    if ([_coverController.currentController isKindOfClass:[ReadFirstPageViewController class]]){
        
    }else if ([_coverController.currentController isKindOfClass:[BUDExpressFeedViewController class]]){
        BUDExpressFeedViewController *ReadBookController = (BUDExpressFeedViewController *)_coverController.currentController;
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        self.IsFMView = @"No";
        self.IsKWView = @"No";
        ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:ReadBookController.page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
        [self.coverController setController:readController animated:YES isAbove:YES];
    }else{
        ZYHReadBookContentViewController *ReadBookController = (ZYHReadBookContentViewController *)_coverController.currentController;
        
        NSInteger page = ReadBookController.page;   //当前页数
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数

        if (page == ReadBookController.totalPage-1 && charpter == self.charpterDBs.count-1) {
            //当前在最后一章最后一页
        }
        if (page == 0) {//在某一章的第一页
            if (charpter == 0) {//在第一章的第一页
                ReadFirstPageViewController *ReadFirstPageController = [[ReadFirstPageViewController alloc] init];
                ReadFirstPageController.BookMessageModel = self.bookDetaModel;
                ReadFirstPageController.delegate = self;
                ReadFirstPageController.mirror = NO;
                [self.coverController setController:ReadFirstPageController animated:YES isAbove:YES];
            }else{
                self.IsFMView = @"No";
                self.IsKWView = @"No";
                if (charpter>0) {
                    NSString * charpterId = self.charpterDBs[charpter-1].chapterid;
                    __block ZYHReadBookContentViewController * NextreadController;
                    [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                        if (success) {
                            self.NowChapterDetailsModel = model;
                            self.Nowpage = 0;
                            NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                            if ([segmentationDic[@"Code"] intValue] == 200) {
                                NSAttributedString * content = segmentationDic[@"content"];
                                NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                                
                                NextreadController = [self p_creatReadController:model.title content:nil page:totalPage-1 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:NO charpterDic:segmentationDic];
                                
                                [self.coverController setController:NextreadController animated:YES isAbove:YES];
                            }
                        }
                    }];
                }
            }
        }else{//章节内翻页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            BOOL ADTimeISCS = NO;
            NSString *ReadTimeData = [UserDefaults objectForKey:kAppADVideoTime];
            if (ReadTimeData.length > 0) {
                NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                if (([NowtimeStr longLongValue]-[ReadTimeData longLongValue])>1800) {
                    ADTimeISCS = YES;
                }else{
                    ADTimeISCS = NO;
                }
            }else{
                ADTimeISCS = YES;
            }
            if ([self.bookDetaModel.isfree intValue] == 1&&ADTimeISCS == YES) {
                if (page == 5||page == 10||page == 15||page == 20) {
                    BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                    vc.delegate = self;
                    vc.mirror = NO;
                    vc.charpterDBs = self.charpterDBs;
                    [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:page totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:ReadBookController.charpterDic];
                    vc.charpterModel = charpterModel;
                    vc.charpterName = charpterModel.title;
                    vc.charpterDic = ReadBookController.charpterDic;
                    vc.rewardedAd = self.NowrewardedAd;
                    vc.NownativeAd = self.NownativeAd;
                    [self.coverController setController:vc animated:YES isAbove:YES];
                }else{
                    ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                    [self.coverController setController:readController animated:YES isAbove:YES];
                }
            }else{
                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page-1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                [self.coverController setController:readController animated:YES isAbove:YES];
            }
        }
    }
}

// 点击下一页
- (void)clickNext
{
    if ([_coverController.currentController isKindOfClass:[ReadFirstPageViewController class]]){
        NSString * charpterId = self.charpterDBs[0].chapterid;
        [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                self.NowChapterDetailsModel = model;
                self.Nowpage = 0;
                NSLog(@"第一章第一页%@",self.NowChapterDetailsModel);
                NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    NSAttributedString * content = segmentationDic[@"content"];
                    NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                    //根据标题和内容转成富文本然后分页 总富文本content 总页数pages

                    [self.coverController setController:[self p_creatReadController:self.NowChapterDetailsModel.title content:nil page:[self p_safePage:self.Nowpage totalPages:totalPage] totalPage:totalPage charpterIndex:[self p_getCurCharpter] totalCharpter:self.charpterDBs.count charpterModel:self.NowChapterDetailsModel charpterContent:content pages:nil charpterDic:segmentationDic] animated:YES isAbove:NO];
                    
                }
            }else{
                [MBProgressHUD an_showMessage:@"加载书籍内容失败" toView:self.view];
            }
        }];
    }else if ([_coverController.currentController isKindOfClass:[BUDExpressFeedViewController class]]){
        BUDExpressFeedViewController *ReadBookController = (BUDExpressFeedViewController *)_coverController.currentController;
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        self.IsFMView = @"No";
        self.IsKWView = @"No";
        ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:ReadBookController.page totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
        [self.coverController setController:readController animated:YES isAbove:NO];
    }else{
        ZYHReadBookContentViewController *ReadBookController = (ZYHReadBookContentViewController *)_coverController.currentController;
        
        NSInteger page = ReadBookController.page;   //当前页数
        NSInteger charpter = ReadBookController.charpterIndex; //当前章节
        BookChapterDetailsModel *charpterModel = ReadBookController.charpterModel;   //当前章节信息
        NSAttributedString *charpterContent = ReadBookController.charpterContent;    //当前章节内容
        NSInteger currenttotalPage = [ReadBookController.charpterDic[@"totalPage"] integerValue];//当前章节分页总页数
        if (page == ReadBookController.totalPage-1 && charpter == self.charpterDBs.count-1) {
            //当前在最后一章最后一页
            [self gotoLastPageVC];
        }
        if (page == ReadBookController.totalPage-1) {//在某一章的最后一页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            if (self.charpterDBs.count>charpter+1) {
                NSString * charpterId = self.charpterDBs[charpter+1].chapterid;
                __block ZYHReadBookContentViewController * NextreadController;
                [ZYHCharpterManager getCharpterWithBookId:self.bookDetaModel._id charpterId:charpterId complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
                    if (success) {
                        self.NowChapterDetailsModel = model;
                        self.Nowpage = 0;
                        NSDictionary * segmentationDic = [ZYHReadPageView paginateWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-self.bottomHeight)];
                        if ([segmentationDic[@"Code"] intValue] == 200) {
                            NSAttributedString * content = segmentationDic[@"content"];
                            NSInteger totalPage = [segmentationDic[@"totalPage"] integerValue];
                            
                            NextreadController = [self p_creatReadController:model.title content:nil page:0 totalPage:totalPage charpterIndex:[self.charpterIDsArr indexOfObject:model.chapterid] totalCharpter:self.charpterIDsArr.count charpterModel:model charpterContent:content pages:nil mirror:NO charpterDic:segmentationDic];
                            
                            [self.coverController setController:NextreadController animated:YES isAbove:NO];
                        }
                    }
                }];
            }
        }else{//章节内翻页
            self.IsFMView = @"No";
            self.IsKWView = @"No";
            BOOL ADTimeISCS = NO;
            NSString *ReadTimeData = [UserDefaults objectForKey:kAppADVideoTime];
            if (ReadTimeData.length > 0) {
                NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                if (([NowtimeStr longLongValue]-[ReadTimeData longLongValue])>1800) {
                    ADTimeISCS = YES;
                }else{
                    ADTimeISCS = NO;
                }
            }else{
                ADTimeISCS = YES;
            }
            if ([self.bookDetaModel.isfree intValue] == 1&&ADTimeISCS == YES) {
                if (page == 4||page == 9||page == 14||page == 19) {
                    BUDExpressFeedViewController *vc = [BUDExpressFeedViewController new];
                    vc.delegate = self;
                    vc.mirror = NO;
                    vc.charpterDBs = self.charpterDBs;
                    [vc setCharpter:charpterModel.title BookMessageModel:self.bookDetaModel page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterDic:ReadBookController.charpterDic];
                    vc.charpterModel = charpterModel;
                    vc.charpterName = charpterModel.title;
                    vc.charpterDic = ReadBookController.charpterDic;
                    vc.rewardedAd = self.NowrewardedAd;
                    vc.NownativeAd = self.NownativeAd;
                    [self.coverController setController:vc animated:YES isAbove:NO];
                }else{
                    ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                    [self.coverController setController:readController animated:YES isAbove:NO];
                }
            }else{
                ZYHReadBookContentViewController *readController = [self p_creatReadController:charpterModel.title content:nil page:page+1 totalPage:currenttotalPage charpterIndex:charpter totalCharpter:self.charpterDBs.count charpterModel:charpterModel charpterContent:charpterContent pages:nil mirror:NO charpterDic:ReadBookController.charpterDic];
                [self.coverController setController:readController animated:YES isAbove:NO];
            }
        }
    }
}


#pragma mark - 原生广告加载后发送给代理的消息

#pragma mark - 内容页的点击事件和代理 ZYHReadBookContentControllerDelegate

-(void)ExpressFeednext:(BUDExpressFeedViewController *)controller
{
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl) {
            [self p_setAfterOrBeforeViewControllerWithBefore:NO mirror:YES];
        }else{
            self.pageViewController.view.userInteractionEnabled = NO;
            [self performSelector:@selector(GoMainTabbar) withObject:nil afterDelay:0.5];
            [self p_setAfterOrBeforeViewControllerWithBefore:NO];
        }
    }else{//覆盖
        [self clickNext];
    }
    [self p_saveRecord];
}

-(void)ExpressFeedlast:(BUDExpressFeedViewController *)controller
{
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHRealTypePage||pageType == ZYHSliderPage) {
        if (self.pageViewController.transitionStyle == UIPageViewControllerTransitionStylePageCurl){
            [self p_setAfterOrBeforeViewControllerWithBefore:YES mirror:YES];
        }
        else{
            self.pageViewController.view.userInteractionEnabled = NO;
            [self performSelector:@selector(GoMainTabbar) withObject:nil afterDelay:0.5];
            [self p_setAfterOrBeforeViewControllerWithBefore:YES];
        }
    }else{//覆盖
        [self clickLast];
    }
    [self p_saveRecord];
}
//触发了点击屏幕中间方法
-(void)ExpressFeedinvoke:(BUDExpressFeedViewController *)controller
{
    if (self.menuView.hidden == NO) {
//        [self.menuView dismiss];
        [self.menuView hiddenAnimation:YES];
    }else{
        [self.menuView showAnimation:YES];
        self.menuView.NowReadbookDetaModel = self.bookDetaModel;
        self.menuView.charpterIDsArr = self.charpterIDsArr;
        self.menuView.charpterDBs = self.charpterDBs;
        self.menuView.Nowpage = self.Nowpage;
        self.menuView.NowChapterDetailsModel = self.NowChapterDetailsModel;
    }
}

- (void)UpdateADRes{
    GADMultipleAdsAdLoaderOptions *multipleAdsOptions =
          [[GADMultipleAdsAdLoaderOptions alloc] init];
    multipleAdsOptions.numberOfAds = 1;
    self.adLoader = [[GADAdLoader alloc] initWithAdUnitID:@"ca-app-pub-2684829581045710/9702337534"
              rootViewController:self
                         adTypes:@[GADAdLoaderAdTypeNative]
                         options:@[multipleAdsOptions]];
    self.adLoader.delegate = self;
    [self.adLoader loadRequest:[GADRequest request]];
    
    GADRequest *request = [GADRequest request];
    [GADRewardedAd
         loadWithAdUnitID:@"ca-app-pub-2684829581045710/3380547395"
                  request:request
        completionHandler:^(GADRewardedAd *ad, NSError *error) {
          if (error) {
            NSLog(@"Rewarded ad failed to load with error: %@", [error localizedDescription]);
            return;
          }
          self.NowrewardedAd = ad;
    }];
}

- (void)adLoader:(GADAdLoader *)adLoader
    didReceiveNativeAd:(GADNativeAd *)nativeAd {
    NSLog(@"请求广告成功");
    self.NownativeAd = nativeAd;
}

//广告加载程序已完成广告加载，针对该请求不会报告任何其他广告或错误。
- (void)adLoaderDidFinishLoading:(GADAdLoader *) adLoader {
    NSLog(@"已完成广告加载");
}

//无法加载广告时 尽量不要尝试使用 adLoader:didFailToReceiveAdWithError: 代理方法加载新广告。如果您实在是必须使用 adLoader:didFailToReceiveAdWithError: 加载广告，请限制广告加载的重试次数，以免在网络连接受限等情况下连续发生广告请求失败。
- (void)adLoader:(GADAdLoader *)adLoader didFailToReceiveAdWithError:(NSError *)error{
    NSLog(@"无法加载广告%@",error);
}

@end


