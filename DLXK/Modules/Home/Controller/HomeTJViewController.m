//
//  HomeTJViewController.m
//  DLXK
//
//  Created by dlxk on 2022/11/1.
//

#import "HomeTJViewController.h"

#import "HomeSectionHeaderView.h"
#import "HomeCollectionsTableViewCell.h"
#import "HomeHotRecommendTableViewCell.h"
#import "HomeRecommendRankTableViewCell.h"
#import "HomeHotLabelsTableViewCell.h"
#import "HomeBookListTableViewCell.h"
#import "HomeFreeZoneTableViewCell.h"
#import "HomeNewExpressTableViewCell.h"
#import "HomeEndClassicTableViewCell.h"
#import "iCarousel.h"

#import "HomeRollingListModel.h"
#import "FineChooseViewController.h"
#import "EndWithListViewController.h"
#import "ShufflingView.h"
#import "HXYSATCarouselView.h"
#import "LMJScrollTextView.h"

#import "UserInformationViewController.h"
#import "BookReadRecordDBRLMObject.h"
#import "ZYHBookReadViewController.h"
#import "FreeAreaViewController.h"
#import "MemberCenterViewController.h"

#define kSectionIconName @"iconName"
#define kSectionTitle @"title"
#define kSectionRows @"rows"
#define kSectionData @"data"
#define kSectionRowHeight @"rowHeight"

#import "HomeShortBookListTableViewCell.h"
#import "RedSquareMainViewController.h"
#import "RedEnvelopeDetailViewController.h"
#import "BookDetailsViewController.h"
#import "ShortReadMainViewController.h"

#import "ZYHPageControl.h"
@interface HomeTJViewController ()<ATCarouselViewDelegate,HomeRecommendRankDelegate,iCarouselDelegate,iCarouselDataSource>

/** 公告 */
@property (nonatomic, strong) NSMutableArray *wordsArr;
@property (nonatomic,strong) HXYSATCarouselView *carousel;//公告

@property (nonatomic, strong) UILabel *BookNameLab;
@property (nonatomic, strong) UILabel *BookZZNameLab;
@property (nonatomic, strong) UILabel *BookJJLab;

@property (nonatomic, assign) int XSType;
@property (nonatomic, strong) NSMutableArray *XSArr;

@property (nonatomic, strong) iCarousel *filmCarousel;
@property (nonatomic, strong) UIButton *filmCloseBtn;
@property (nonatomic, strong) UIView *selectView;
@property (nonatomic, copy) NSString *HBType;
@property (nonatomic, strong) NSMutableArray *EffectDataArr;

@property (nonatomic, strong) UIPageControl *pageControl;

@property (nonatomic ,strong) UIView *HBGCView;

@property (nonatomic ,strong) UIView *JXYDView;
@property (nonatomic, strong) UIImageView *BookCoverImgView;
@property (nonatomic, strong) UILabel *BookJXYDNameLab;
@property (nonatomic, strong) UILabel *BookLastLookChapterLab;
@property (nonatomic, strong) BookModel *LastLookBookModel;
@end

@implementation HomeTJViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    if ([UserDefaults boolForKey:KBookArchive]==YES) {//之前看的书没关闭
        RLMResults *results = [BookReadRecordDBRLMObject allReadRecord];
        if (results.count == 0) {
            
        }else{
            BookReadRecordDBRLMObject * bookRLMObjmodel = [results firstObject];
            [HttpTools getBookDetailsWithParams:@{@"id":[NSString stringWithFormat:@"%@",bookRLMObjmodel.bookid]} success:^(id  _Nonnull json) {
                BookModel *model = json;
                if (model.success) {
                    self.LastLookBookModel = model;
                    [self.view addSubview:self.JXYDView];
                    [self.BookCoverImgView loadImageWithUrl:model.cover placeHolder:nil];
                    self.BookJXYDNameLab.text = [NSString stringWithFormat:@"%@",model.title];
                    self.BookLastLookChapterLab.text = [NSString stringWithFormat:@"上次阅读到第%d章",bookRLMObjmodel.endChapters.intValue+1];
                }
            } failure:^(NSError * _Nonnull error) {

            }];
        }
    } else {
        [self maskBtnDidClick];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)PushHomeOpenHB:(NSNotification *)noti{
    NSDictionary *tranStr = noti.object;
    RedEnvelopeDetailViewController * VC = [[RedEnvelopeDetailViewController alloc]init];
    VC.HIDStr = [NSString stringWithFormat:@"%@",tranStr[@"bid"]];
    [self.navigationController pushViewController:VC animated:YES];
}
- (void)PushHomeOpenUserInfo:(NSNotification *)noti{
    NSDictionary *tranStr = noti.object;
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",tranStr[@"bid"]];
    [self.navigationController pushViewController:centerVc animated:YES];
}
- (void)PushHomeOpenBookDetails:(NSNotification *)noti{
    [self maskBtnDidClick];
    NSDictionary *tranStr = noti.object;
    BookDetailsViewController *detailsVc = [[BookDetailsViewController alloc] initWithID:[NSString stringWithFormat:@"%@",tranStr[@"bid"]]];
    detailsVc.LastVCName = @"HomeViewControllerNSNotification";
    [self.navigationController pushViewController:detailsVc animated:YES];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.view.backgroundColor = [UIColor whiteColor];
    }
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(PushHomeOpenHB:) name:@"PushHomeOpenHB" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(PushHomeOpenUserInfo:) name:@"PushHomeOpenUserInfo" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(PushHomeOpenBookDetails:) name:@"PushHomeOpenBookDetails" object:nil];
    
    self.XSArr = [[NSMutableArray alloc]init];
    self.XSType = 0;
    
    self.refreshed = YES;
    self.mored = NO;
    self.offset = kTabBarHeight;
    self.tableViewStyle = TableViewStyleGrouped;
    
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeHotRecommendTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeHotRecommendTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeCollectionsTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeRecommendRankTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeRecommendRankTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeBookListTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeHotLabelsTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeHotLabelsTableViewCell class])];
    
    [self.view addSubview:self.tableView];
    
    self.tableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight - kTabBarHeight-4);
    
    if (@available(iOS 11.0, *)) {
        self.tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }

    [self buildUI];
    [self addSectionsData];
    
    NSData *HomeAnnouncementData = [UserDefaults objectForKey:kAppHomeAnnouncementData];
    HomeRollingListModel *HomeRolls = [HomeRollingListModel mj_objectWithKeyValues:[NSKeyedUnarchiver unarchiveObjectWithData:HomeAnnouncementData]];
    if (HomeRolls.success) {
        NSMutableArray *bannersMArray = [[NSMutableArray alloc]init];
        for (HomeRollingModel *model in HomeRolls.roll) {
            [bannersMArray addObject:model];
        }
        self.wordsArr = [[NSMutableArray alloc]initWithArray:bannersMArray];
    }
    
    NSString *HomeTJPHJsonStr = [UserDefaults objectForKey:kAppHomeTJPHData];
    if (HomeTJPHJsonStr.length > 0) {
        BookListModel *TJPHmodel = [BookListModel mj_objectWithKeyValues:HomeTJPHJsonStr.mj_JSONObject];
        NSInteger rows = 0;
        CGFloat rowHeight = 0;
        if (TJPHmodel.books.count > 0) {
            rows = 1;
            rowHeight = 228.0;
        }
        [self setSectionDataWithIndex:4 rows:rows datas:TJPHmodel.books height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:@""];
        [self.tableView reloadData];
    }
    
    NSData *ALLdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppHomeALLData];
    NSMutableDictionary * HomeALLDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:ALLdata]];
    NSArray *HomeALLKeyArr = [HomeALLDic allKeys];
    if (HomeALLKeyArr.count > 0) {
        NSDictionary * Dic = HomeALLDic[@"data"];
  
        // 请求分类推荐
        NSInteger rows = 0;
        CGFloat rowHeight = 0;
        CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
        rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
        
        NSDictionary * RecommendDic = Dic[@"recommend"];
        NSArray * daArr = RecommendDic[@"list"];
        self.EffectDataArr = [[NSMutableArray alloc]initWithArray:daArr];
        [self.filmCarousel reloadData];
        
        NSDictionary * SortDic = Dic[@"sort"];
        NSArray * SortArr = SortDic[@"list"];//@"376"
        [self setSectionDataWithIndex:0 rows:1 datas:SortArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",SortDic[@"title"]]];
        // 请求经典完结
        NSDictionary * GrandfinaleDic = Dic[@"grandfinale"];
        NSArray * GrandArr = GrandfinaleDic[@"list"];
        [self setSectionDataWithIndex:1 rows:1 datas:GrandArr height:[NSString stringWithFormat:@"%f", 213-99+LL_Scale375Width(99)] Title:[NSString stringWithFormat:@"%@",GrandfinaleDic[@"title"]]];
        // 请求精选短篇
        NSDictionary *DPDic = Dic[@"short"];
        BookListModel *JXDPs = [BookListModel mj_objectWithKeyValues:DPDic];
        [self setSectionDataWithIndex:2 rows:JXDPs.list.count datas:JXDPs.list height:@"117" Title:JXDPs.title];
        // 请求暑期畅读
        NSArray * AllTagsArr = Dic[@"freetag"][@"list"];
        if (AllTagsArr.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
        }
        [self setSectionDataWithIndex:3 rows:rows datas:AllTagsArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",Dic[@"freetag"][@"title"]]];
        // 请求最新上架
        NSDictionary * ChargeDic = Dic[@"charge"];
        BookListModel *ends = [BookListModel mj_objectWithKeyValues:ChargeDic];
        if (ends.list.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75));
        }
        [self setSectionDataWithIndex:5 rows:rows datas:ends.list height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:ends.title];
        // 请求新书速递
        NSDictionary * XSSDDic = Dic[@"rnew"];
        BookListModel *XSSD = [BookListModel mj_objectWithKeyValues:XSSDDic];
        self.XSType = 0;
        self.XSArr = [[NSMutableArray alloc]initWithArray:XSSD.list];
        [self setSectionDataWithIndex:6 rows:rows datas:XSSD.list height:[NSString stringWithFormat:@"%f", 154-126+LL_Scale375Width(126)] Title:XSSD.title];
        // 请求热门标签
        NSArray * hotTagsArr = Dic[@"tag"][@"list"];
        if (hotTagsArr.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
        }
        [self setSectionDataWithIndex:7 rows:rows datas:hotTagsArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",Dic[@"tag"][@"title"]]];
        // 请求好评佳作
        NSDictionary * HPJZDic = Dic[@"praise"];
        BookListModel *HPJZ = [BookListModel mj_objectWithKeyValues:HPJZDic];
        if (HPJZ.list.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0);
        }
        [self setSectionDataWithIndex:8 rows:1 datas:HPJZ.list height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:HPJZ.title];
        //猜你喜欢
        NSDictionary * CNXHDic = Dic[@"ulike"];
        BookListModel *cnxhs = [BookListModel mj_objectWithKeyValues:CNXHDic];
        [self setSectionDataWithIndex:9 rows:cnxhs.list.count datas:cnxhs.list height:@"117" Title:cnxhs.title];
        
        [self.tableView reloadData];
    }else{
        NSError *error;
        NSString *textFieldContents;
        NSString *userLangDesc = nil;
        NSString *userLanguage = [UserDefaults valueForKey:@"UserLanguageKey"];
        if (userLanguage) {
            if ([userLanguage isEqualToString:@"zh-HK"]) {
                textFieldContents = [NSString stringWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"HomeJson_hk" ofType:@"txt"] encoding:NSUTF8StringEncoding error:&error];
            } else {
                textFieldContents = [NSString stringWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"HomeJson_cn" ofType:@"txt"] encoding:NSUTF8StringEncoding error:&error];
            }
        } else {
            NSArray *Languages = [UserDefaults valueForKey:@"AppleLanguages"];
            if (Languages.count>0) {
                userLangDesc = Languages.firstObject;
            }
            if ([userLangDesc containsString:@"zh-Hans"]) {
                textFieldContents = [NSString stringWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"HomeJson_cn" ofType:@"txt"] encoding:NSUTF8StringEncoding error:&error];
            } else if ([userLangDesc containsString:@"zh-HK"]) {
                textFieldContents = [NSString stringWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"HomeJson_hk" ofType:@"txt"] encoding:NSUTF8StringEncoding error:&error];
            } else{
                textFieldContents = [NSString stringWithContentsOfFile:[[NSBundle mainBundle] pathForResource:@"HomeJson_cn" ofType:@"txt"] encoding:NSUTF8StringEncoding error:&error];
            }
        }
        NSData *jsonData = [textFieldContents dataUsingEncoding:NSUTF8StringEncoding];
        NSError *err;
        NSDictionary *HomeALLDic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
        NSLog(@"%@",HomeALLDic);
        
        NSDictionary * Dic = HomeALLDic[@"data"];
  
        // 请求分类推荐
        NSInteger rows = 0;
        CGFloat rowHeight = 0;
        CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
        rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
        
        NSDictionary * RecommendDic = Dic[@"recommend"];
        NSArray * daArr = RecommendDic[@"list"];
        self.EffectDataArr = [[NSMutableArray alloc]initWithArray:daArr];
        [self.filmCarousel reloadData];
        
        NSDictionary * SortDic = Dic[@"sort"];
        NSArray * SortArr = SortDic[@"list"];//@"376"
        [self setSectionDataWithIndex:0 rows:1 datas:SortArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",SortDic[@"title"]]];
        // 请求经典完结
        NSDictionary * GrandfinaleDic = Dic[@"grandfinale"];
        NSArray * GrandArr = GrandfinaleDic[@"list"];
        [self setSectionDataWithIndex:1 rows:1 datas:GrandArr height:[NSString stringWithFormat:@"%f", 213-99+LL_Scale375Width(99)] Title:[NSString stringWithFormat:@"%@",GrandfinaleDic[@"title"]]];
        // 请求精选短篇
        NSDictionary *DPDic = Dic[@"short"];
        BookListModel *JXDPs = [BookListModel mj_objectWithKeyValues:DPDic];
        [self setSectionDataWithIndex:2 rows:JXDPs.list.count datas:JXDPs.list height:@"117" Title:JXDPs.title];
        // 请求暑期畅读
        NSArray * AllTagsArr = Dic[@"freetag"][@"list"];
        if (AllTagsArr.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
        }
        [self setSectionDataWithIndex:3 rows:rows datas:AllTagsArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",Dic[@"freetag"][@"title"]]];
        // 请求最新上架
        NSDictionary * ChargeDic = Dic[@"charge"];
        BookListModel *ends = [BookListModel mj_objectWithKeyValues:ChargeDic];
        if (ends.list.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75));
        }
        [self setSectionDataWithIndex:5 rows:rows datas:ends.list height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:ends.title];
        // 请求新书速递
        NSDictionary * XSSDDic = Dic[@"rnew"];
        BookListModel *XSSD = [BookListModel mj_objectWithKeyValues:XSSDDic];
        self.XSType = 0;
        self.XSArr = [[NSMutableArray alloc]initWithArray:XSSD.list];
        [self setSectionDataWithIndex:6 rows:rows datas:XSSD.list height:[NSString stringWithFormat:@"%f", 154-126+LL_Scale375Width(126)] Title:XSSD.title];
        // 请求热门标签
        NSArray * hotTagsArr = Dic[@"tag"][@"list"];
        if (hotTagsArr.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
        }
        [self setSectionDataWithIndex:7 rows:rows datas:hotTagsArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",Dic[@"tag"][@"title"]]];
        // 请求好评佳作
        NSDictionary * HPJZDic = Dic[@"praise"];
        BookListModel *HPJZ = [BookListModel mj_objectWithKeyValues:HPJZDic];
        if (HPJZ.list.count > 0) {
            rows = 1;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0);
        }
        [self setSectionDataWithIndex:8 rows:1 datas:HPJZ.list height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:HPJZ.title];
        //猜你喜欢
        NSDictionary * CNXHDic = Dic[@"ulike"];
        BookListModel *cnxhs = [BookListModel mj_objectWithKeyValues:CNXHDic];
        [self setSectionDataWithIndex:9 rows:cnxhs.list.count datas:cnxhs.list height:@"117" Title:cnxhs.title];
        
        [self.tableView reloadData];
    }
    
    [self loadNewData];
}

- (void)addSectionsData {
    [self.dataMArray removeAllObjects];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_FLTJ", kSectionTitle:NSLocalizedStringForKey(@"分类推荐", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_JDWJ", kSectionTitle:NSLocalizedStringForKey(@"经典完结", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_HYMF", kSectionTitle:NSLocalizedStringForKey(@"精选短篇", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_SQCD", kSectionTitle:NSLocalizedStringForKey(@"暑期畅读", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_TJPH", kSectionTitle:NSLocalizedStringForKey(@"tuiJianPaiHang", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_ZXSJ", kSectionTitle:NSLocalizedStringForKey(@"最新上架", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_XSSD", kSectionTitle:NSLocalizedStringForKey(@"xinShuSuDi", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
//    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_JXTJ", kSectionTitle:NSLocalizedStringForKey(@"huoReTuiJian", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];

//    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_HYMF", kSectionTitle:NSLocalizedStringForKey(@"会员免费", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_RMBQ", kSectionTitle:NSLocalizedStringForKey(@"热门标签", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_HPJZ", kSectionTitle:NSLocalizedStringForKey(@"好评佳作", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_CNXH", kSectionTitle:NSLocalizedStringForKey(@"caiNiXiHuan", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
}

- (void)setSectionDataWithIndex:(NSInteger)index rows:(NSInteger)rows datas:(NSArray *)datas height:(NSString *)height Title:(NSString *)leftname{
    if (index >= self.dataMArray.count) return;
    NSDictionary *sectionDict = self.dataMArray[index];
    NSMutableDictionary *mDict = sectionDict.mutableCopy;
    if (leftname.length > 0) {
        mDict[kSectionTitle] = leftname;
    }
    mDict[kSectionRows] = @(rows);
    mDict[kSectionData] = datas;
    mDict[kSectionRowHeight] = height;
    [self.dataMArray replaceObjectAtIndex:index withObject:mDict];
}


- (void)buildUI{
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, 346-160+LL_Scale375Width(160))];
    headerView.backgroundColor = [UIColor whiteColor];
    
    UIView *BGVW = [[UIView alloc] init];
    BGVW.frame = CGRectMake(18,18,screenWidth-36,291-160+LL_Scale375Width(160));
    [headerView addSubview:BGVW];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        // gradient
        CAGradientLayer *gl = [CAGradientLayer layer];
        gl.frame = CGRectMake(0,0,screenWidth-36,291-160+LL_Scale375Width(160));
        gl.startPoint = CGPointMake(0.5, 0);
        gl.endPoint = CGPointMake(0.5, 1);
        gl.colors = @[(__bridge id)[UIColor colorWithRed:255/255.0 green:252/255.0 blue:243/255.0 alpha:1.0].CGColor, (__bridge id)[UIColor colorWithRed:129/255.0 green:109/255.0 blue:91/255.0 alpha:1.0].CGColor];;
        gl.locations = @[@(0), @(1.0f)];
        [BGVW.layer addSublayer:gl];
    }else{
        // gradient
        CAGradientLayer *gl = [CAGradientLayer layer];
        gl.frame = CGRectMake(0,0,screenWidth-36,291-160+LL_Scale375Width(160));
        gl.startPoint = CGPointMake(0.5, 0);
        gl.endPoint = CGPointMake(0.5, 1);
        gl.colors = @[(__bridge id)[UIColor colorWithRed:255/255.0 green:252/255.0 blue:243/255.0 alpha:1.0].CGColor, (__bridge id)[UIColor colorWithRed:255/255.0 green:243/255.0 blue:225/255.0 alpha:1.0].CGColor];
        gl.locations = @[@(0), @(1.0f)];
        [BGVW.layer addSublayer:gl];
    }
    
    
    BGVW.layer.cornerRadius = 8;
    BGVW.layer.masksToBounds = YES;
    
    UIImageView * headBgView = [[UIImageView alloc]init];
    headBgView.frame = CGRectMake(0, 0, LL_ScreenWidth-36, 76);
//    CGFloat Top = 25;
//    CGFloat Bottom = 25;
//    CGFloat Left = 25;
//    CGFloat Right = 25;
//    UIEdgeInsets insets = UIEdgeInsetsMake(Top, Left, Bottom, Right);
//    UIImage * img = [UIImage imageNamed:@"Home_icon_TJHead"];
//    img = [img resizableImageWithCapInsets:insets resizingMode:UIImageResizingModeStretch];
    headBgView.contentMode = UIViewContentModeScaleAspectFill;
    headBgView.image = [UIImage imageNamed:@"Home_icon_TJHead"];
    headBgView.userInteractionEnabled = YES;
    headBgView.layer.masksToBounds = YES;
    [BGVW addSubview:headBgView];
    
    self.BookNameLab = [[UILabel alloc]init];
    _BookNameLab.font = BoldFont(20);
    _BookNameLab.textColor = HexStringColor(@"#4B2E14");
    [BGVW addSubview:_BookNameLab];
    
    UIView * LineView = [[UIView alloc]init];
    LineView.backgroundColor = HexStringColor(@"#C7A689");
    [BGVW addSubview:LineView];
    
    _BookZZNameLab = [[UILabel alloc]init];
    _BookZZNameLab.font = kFont(12);
    _BookZZNameLab.textColor = HexStringColor(@"#9D7959");
    [BGVW addSubview:_BookZZNameLab];
    
    _BookJJLab = [[UILabel alloc]init];
    _BookJJLab.font = kFont(12);
    _BookJJLab.textColor = HexStringColor(@"#A67752");
    _BookJJLab.frame = CGRectMake(12, 44, LL_ScreenWidth-36-90-12, 18);
    [BGVW addSubview:_BookJJLab];
    
    UILabel * CKGDLab = [[UILabel alloc]init];
    CKGDLab.font = kFont(12);
    CKGDLab.textColor = HexStringColor(@"#A67752");
    CKGDLab.text = Localized(@"查看更多", nil);
    CKGDLab.textAlignment = 2;
    CKGDLab.frame = CGRectMake(LL_ScreenWidth-36-90, 44, 90-28, 18);
    [BGVW addSubview:CKGDLab];
    
    UIImageView * Rightimg = [[UIImageView alloc]init];
    Rightimg.image = [UIImage imageNamed:@"Home_icon_TJHeadRight"];
    Rightimg.frame = CGRectMake(LL_ScreenWidth-36-12-12, 46, 12, 12);
    [BGVW addSubview:Rightimg];
    
    [_BookNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(BGVW).offset(12);
        make.left.equalTo(BGVW).offset(12);
        make.height.equalTo(28);
    }];
    
    [LineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(BGVW).offset(17);
        make.left.equalTo(_BookNameLab.mas_right).offset(6);
        make.width.equalTo(1);
        make.height.equalTo(18);
    }];
    
    [_BookZZNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(BGVW).offset(18);
        make.left.equalTo(_BookNameLab.mas_right).offset(13);
        make.height.equalTo(17);
    }];
    
    UIButton * HeadClickBtn = [[UIButton alloc]init];
    HeadClickBtn.frame = CGRectMake(0, 0, LL_ScreenWidth-36, 76);
    [HeadClickBtn addTarget:self action:@selector(ClickHead) forControlEvents:UIControlEventTouchUpInside];
    [BGVW addSubview:HeadClickBtn];
    
    [BGVW addSubview:self.filmCarousel];
    
    self.pageControl = [[UIPageControl alloc] init];
    self.pageControl.frame = CGRectMake(0, 280-160+LL_Scale375Width(160), LL_ScreenWidth-36, 4);
    self.pageControl.currentPageIndicatorTintColor = HexStringColor(@"#FF544C");
    self.pageControl.pageIndicatorTintColor = HexStringColor(@"#FFFFFF");
    [BGVW addSubview:self.pageControl];
    
    self.pageControl.transform=CGAffineTransformScale(CGAffineTransformIdentity, 0.5, 0.5);
    
    //公告
    self.carousel = [[HXYSATCarouselView alloc] initWithFrame:CGRectMake(18, 18 + 291-160+LL_Scale375Width(160), screenWidth - 36, 37)];
    self.carousel.delegate = self;
    self.carousel.currentPageColor = [UIColor clearColor];
    self.carousel.pageColor = [UIColor colorWithRed:1 green:1 blue:1 alpha:0.35];
    if (self.wordsArr.count>0) {
        self.carousel.images = @[];
        self.carousel.announcement = self.wordsArr;
    }
//    self.carousel.backgroundColor = [UIColor colorWithRed:184/255.0 green:122/255.0 blue:122/255.0 alpha:0.06];
//    self.carousel.layer.cornerRadius = 16;
    [headerView addSubview:self.carousel];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
        headerView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.carousel.backgroundColor = HexStringColor(@"#1F1F1F");
        headBgView.image = [UIImage imageNamed:@"Home_icon_TJHead_Dark"];
        _BookNameLab.textColor = HexStringColor(@"#412B16");
        LineView.backgroundColor = HexStringColor(@"#5F452E");
        _BookZZNameLab.textColor = HexStringColor(@"#502E13");
        _BookJJLab.textColor = HexStringColor(@"#41220A");
        CKGDLab.textColor = HexStringColor(@"#41220A");
        Rightimg.image = [UIImage imageNamed:@"Home_icon_TJHeadRight_Dark"];
    }else{
        self.tableView.backgroundColor = [UIColor whiteColor];
        headerView.backgroundColor = [UIColor whiteColor];
        headBgView.image = [UIImage imageNamed:@"Home_icon_TJHead"];
        _BookNameLab.textColor = HexStringColor(@"#4B2E14");
        LineView.backgroundColor = HexStringColor(@"#C7A689");
        _BookZZNameLab.textColor = HexStringColor(@"#9D7959");
        _BookJJLab.textColor = HexStringColor(@"#A67752");
        CKGDLab.textColor = HexStringColor(@"#A67752");
        Rightimg.image = [UIImage imageNamed:@"Home_icon_TJHeadRight"];
    }
    self.tableView.tableHeaderView = headerView;
    
    [self.view addSubview:self.HBGCView];
    
    
}

- (void)ClickHead{
    if (self.EffectDataArr.count>_filmCarousel.currentItemIndex) {
        NSDictionary * NowLDic = self.EffectDataArr[_filmCarousel.currentItemIndex];
        [self goToBookDetailsWithID:[NSString stringWithFormat:@"%@",NowLDic[@"_id"]] WithLastVCName:@"HomeViewController" WithBookType:[NSString stringWithFormat:@"%@",NowLDic[@"zt"]]];
    }
}
#pragma mark - UITableView

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataMArray.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSDictionary *dict = self.dataMArray[section];
    return [dict[kSectionRows] integerValue];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *dict = self.dataMArray[indexPath.section];

//    HomeHotRecommendTableViewCell *HotRecommendCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeHotRecommendTableViewCell class])];
    
    HomeHotLabelsTableViewCell *HotLabelCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeHotLabelsTableViewCell class])];
    if (indexPath.section == 0) {//[sectionTitle isEqualToString:NSLocalizedStringForKey(@"分类推荐", nil)]
        HotLabelCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        HotLabelCell.collectionView.scrollEnabled = NO;
        HotLabelCell.dataArray = dict[kSectionData];
        HotLabelCell.selectionStyle = UITableViewCellSelectionStyleNone;
        HotLabelCell.hotShowed = NO;
        return HotLabelCell;
    }
    
    HomeEndClassicTableViewCell *EndClassiccell=[tableView dequeueReusableCellWithIdentifier:@"HomeEndClassic"];
    if (EndClassiccell==nil) {
        EndClassiccell=[[HomeEndClassicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"HomeEndClassic"];
    }
    EndClassiccell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (indexPath.section == 1) {//[sectionTitle isEqualToString:NSLocalizedStringForKey(@"经典完结", nil)]
        EndClassiccell.CellType = @"Wanjie";
        EndClassiccell.ALLArray = dict[kSectionData];
        return EndClassiccell;
    }
    
    HomeShortBookListTableViewCell *JXDPCell=[tableView dequeueReusableCellWithIdentifier:@"JXDP"];
    if (JXDPCell==nil) {
        JXDPCell=[[HomeShortBookListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"JXDP"];
    }
    JXDPCell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (indexPath.section == 2) {//精选短篇
//        HomeBookListTableViewCell *JXDPCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
        JXDPCell.model = dict[kSectionData][indexPath.row];
        JXDPCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return JXDPCell;
    }
    
    if (indexPath.section == 3) {//暑期畅读
        HotLabelCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        HotLabelCell.collectionView.scrollEnabled = NO;
        HotLabelCell.dataArray = dict[kSectionData];
        HotLabelCell.selectionStyle = UITableViewCellSelectionStyleNone;
        HotLabelCell.hotShowed = NO;
        return HotLabelCell;
    }
    HomeRecommendRankTableViewCell *RecommendRankCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeRecommendRankTableViewCell class])];
    if (indexPath.section == 4) {//[sectionTitle isEqualToString:NSLocalizedStringForKey(@"tuiJianPaiHang", nil)]
        RecommendRankCell.dataArray = dict[kSectionData];
        RecommendRankCell.delegate = self;
        RecommendRankCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return RecommendRankCell;
    }
    HomeCollectionsTableViewCell *collectionsCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeCollectionsTableViewCell class])];
    if (indexPath.section == 5) {//[sectionTitle isEqualToString:NSLocalizedStringForKey(@"最新上架", nil)]
        collectionsCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        collectionsCell.collectionView.scrollEnabled = NO;
        collectionsCell.dataArray = dict[kSectionData];
        collectionsCell.selectionStyle = UITableViewCellSelectionStyleNone;
        collectionsCell.hotShowed = NO;
        return collectionsCell;
    }
    HomeNewExpressTableViewCell *NewExpresscell=[tableView dequeueReusableCellWithIdentifier:@"NewExpress"];
    if (NewExpresscell==nil) {
        NewExpresscell=[[HomeNewExpressTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"NewExpress"];
    }
    NewExpresscell.selectionStyle = UITableViewCellSelectionStyleNone;
    if (indexPath.section == 6) {//[sectionTitle isEqualToString:NSLocalizedStringForKey(@"xinShuSuDi", nil)]
        NewExpresscell.collectionView.scrollEnabled = NO;
        NewExpresscell.dataArray = dict[kSectionData];
        return NewExpresscell;
    }
//    HomeHotLabelsTableViewCell *HotLabelCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeHotLabelsTableViewCell class])];
    if (indexPath.section == 7) {//[sectionTitle isEqualToString:NSLocalizedStringForKey(@"热门标签", nil)]
        HotLabelCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        HotLabelCell.collectionView.scrollEnabled = NO;
        HotLabelCell.dataArray = dict[kSectionData];
        HotLabelCell.selectionStyle = UITableViewCellSelectionStyleNone;
        HotLabelCell.hotShowed = NO;
        return HotLabelCell;
    }
    if (indexPath.section == 8) {//[sectionTitle isEqualToString:NSLocalizedStringForKey(@"好评佳作", nil)]
        collectionsCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        collectionsCell.collectionView.scrollEnabled = NO;
        collectionsCell.dataArray = dict[kSectionData];
        collectionsCell.selectionStyle = UITableViewCellSelectionStyleNone;
        collectionsCell.hotShowed = NO;
        return collectionsCell;
    }
    
    HomeBookListTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    cell.model = dict[kSectionData][indexPath.row];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *dict = self.dataMArray[indexPath.section];
    return [dict[kSectionRowHeight] floatValue];
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 67;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    NSDictionary *dict = self.dataMArray[section];
    HomeSectionHeaderView *sectionHeaderView = [HomeSectionHeaderView loadFromXIB];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 63);
    sectionHeaderView.titleLabel.text = dict[kSectionTitle];
    
    sectionHeaderView.LeftImgView.hidden = YES;
    
    if (section == 3) {
        sectionHeaderView.SecondFGView.hidden = NO;
        sectionHeaderView.SecondLab.text = Localized(@"永久免费阅读", nil);
    }else{
        sectionHeaderView.SecondFGView.hidden = YES;
        sectionHeaderView.SecondLab.text = @"";
    }
//    [sectionHeaderView hidHeadLineView];
    
    if (section == 0 || section == 2 || section == 4 || section == 5 || section == 7 || section == 8 || section == 9 || section == 1 || section == 6) {
        sectionHeaderView.RightJTBtn.hidden = YES;
        sectionHeaderView.RightTitleLab.hidden = YES;
    }else{
        sectionHeaderView.RightJTBtn.hidden = NO;
        sectionHeaderView.RightTitleLab.hidden = NO;
        sectionHeaderView.RightTitleLab.text = Localized(@"查看更多", nil);
        [sectionHeaderView.RightJTBtn setImage:[UIImage imageNamed:@"Home_icon_RightMore12"] forState:UIControlStateNormal];
        if (section == 6) {
//            sectionHeaderView.RightTitleLab.text = Localized(@"换一换", nil);
//            [sectionHeaderView.RightJTBtn setImage:[UIImage imageNamed:@"Home_icon_JCGX"] forState:UIControlStateNormal];
        }
    }
    
    
    sectionHeaderView.clickMoreBlock = ^(NSString * _Nonnull title) {
        if (section == 0) {//@"分类推荐"
//            EndWithListViewController *categoriesVc = [[EndWithListViewController alloc] init];
//            categoriesVc.NATitleType = @"分类";
//            [self.navigationController pushViewController:categoriesVc animated:YES];
        }else if (section == 1) {//@"经典完结"
//            EndWithListViewController *moreVc = [[EndWithListViewController alloc] init];
//            moreVc.NATitleType = @"完结";
//            [self.navigationController pushViewController:moreVc animated:YES];
        }else if (section == 2) {//短篇
            
        }else if (section == 3) {//暑期畅读
            FreeAreaViewController *moreVc = [[FreeAreaViewController alloc] init];
            [self.navigationController pushViewController:moreVc animated:YES];
        }else if (section == 4) {//@"tuiJianPaiHang"
            
        }else if (section == 5) {//@"最新上架"
            //JXTJ
//                FineChooseViewController *moreVc = [[FineChooseViewController alloc] init];
//                [self.navigationController pushViewController:moreVc animated:YES];
        }else if (section == 6) {//@"xinShuSuDi"
            if (self.XSType == 0) {
                NSMutableArray * Arr = [[NSMutableArray alloc]init];
                if (self.XSArr.count>4) {
                    for (int i = 0; i<4; i++) {
                        BookModel *model = self.XSArr[i];
                        [Arr addObject:model];
                    }
                    [self setSectionDataWithIndex:5 rows:1 datas:Arr height:@"154" Title:@""];
                }
                self.XSType = 1;
            }else if (self.XSType == 1) {
                NSMutableArray * Arr = [[NSMutableArray alloc]init];
                if (self.XSArr.count>7) {
                    for (int i = 0; i<4; i++) {
                        BookModel *model = self.XSArr[i+4];
                        [Arr addObject:model];
                    }
                    [self setSectionDataWithIndex:5 rows:1 datas:Arr height:@"154" Title:@""];
                }
                self.XSType = 2;
            }else {
                NSMutableArray * Arr = [[NSMutableArray alloc]init];
                if (self.XSArr.count>11) {
                    for (int i = 0; i<4; i++) {
                        BookModel *model = self.XSArr[i+8];
                        [Arr addObject:model];
                    }
                    [self setSectionDataWithIndex:5 rows:1 datas:Arr height:@"154" Title:@""];
                }
                self.XSType = 0;
            }
            [self.tableView reloadData];
        }else if (section == 7) {//@"热门标签"
            
        }else if (section == 8) {//@"好评佳作"
            
        }else if (section == 9) {//@"caiNiXiHuan"
            
        }
    };
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 9||indexPath.section == 2) {
        NSDictionary *dict = self.dataMArray[indexPath.section];
        BookModel *model = dict[kSectionData][indexPath.row];
        [self goToBookDetailsWithID:model._id WithLastVCName:@"HomeViewController" WithBookType:model.zt];
    }
}

#pragma mark - HomeRecommendRankDelegate
- (void)SelectedBtnType:(NSString *)BtnType{
    if ([BtnType isEqualToString:@"LWB"]) {
        [HttpTools getRankGiftWithSuccess:^(id  _Nonnull json) {
            BookListModel *ends = json;
            if (ends.success) {
                NSInteger rows = 0;
                CGFloat rowHeight = 0;
                if (ends.books.count > 0) {
                    rows = 1;
                    rowHeight = 228.0;
                }
                [self setSectionDataWithIndex:4 rows:rows datas:ends.books height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:@""];
                // 刷新数据
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.tableView reloadData];
                    !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
                });
            }
        } failure:^(NSError * _Nonnull error) {

        }];
    }else if ([BtnType isEqualToString:@"DYB"]) {
        [HttpTools getRankSubscribeWithSuccess:^(id  _Nonnull json) {
            BookListModel *ends = json;
            if (ends.success) {
                NSInteger rows = 0;
                CGFloat rowHeight = 0;
                if (ends.books.count > 0) {
                    rows = 1;
                    rowHeight = 228.0;
                }
                [self setSectionDataWithIndex:4 rows:rows datas:ends.books height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:@""];
                // 刷新数据
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.tableView reloadData];
                    !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
                });
            }
        } failure:^(NSError * _Nonnull error) {

        }];
    }else if ([BtnType isEqualToString:@"TJB"]) {
        [HttpTools getRankRecommendWithSuccess:^(id  _Nonnull json) {
            BookListModel *ends = json;
            if (ends.success) {
                NSInteger rows = 0;
                CGFloat rowHeight = 0;
                if (ends.books.count > 0) {
                    rows = 1;
                    rowHeight = 228.0;
                }
                [self setSectionDataWithIndex:4 rows:rows datas:ends.books height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:@""];
                // 刷新数据
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.tableView reloadData];
                    !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
                });
            }
        } failure:^(NSError * _Nonnull error) {

        }];
    }else if ([BtnType isEqualToString:@"QGB"]) {
        [HttpTools getRankUpdateWithSuccess:^(id  _Nonnull json) {
            BookListModel *ends = json;
            if (ends.success) {
                NSInteger rows = 0;
                CGFloat rowHeight = 0;
                if (ends.books.count > 0) {
                    rows = 1;
                    rowHeight = 228.0;
                }
                [self setSectionDataWithIndex:4 rows:rows datas:ends.books height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:@""];
                // 刷新数据
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.tableView reloadData];
                    !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
                });
            }
        } failure:^(NSError * _Nonnull error) {

        }];
    }else {
        
    }
}

#pragma mark - ATCarouselViewDelegate
- (void)carouselView:(HXYSATCarouselView *)carouselView indexOfClickedannouncementBtn:(NSUInteger)index{
    if (self.wordsArr.count>index) {
        HomeRollingModel * model = self.wordsArr[index];
        [self goToBookDetailsWithID:model.bid WithLastVCName:@"HomeViewController" WithBookType:@""];
    }
}

- (void)carouselView:(HXYSATCarouselView *)carouselView indexOfClickedYHMBtn:(NSUInteger)index{
    if (self.wordsArr.count>index) {
        HomeRollingModel * model = self.wordsArr[index];
        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
        centerVc.userId = model.uid;
        [self.navigationController pushViewController:centerVc animated:YES];
    }
}

#pragma mark - loadNewData
- (void)loadNewData{
    dispatch_group_t group = dispatch_group_create();
    // 请求banner
    dispatch_group_enter(group);
    [HttpTools PostRecommendALLWithSuccess:@{} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSDictionary * Dic = resDic[@"data"];
            
            NSData *Alldata = [NSKeyedArchiver archivedDataWithRootObject:resDic];
            [[NSUserDefaults standardUserDefaults] setObject:Alldata forKey:kAppHomeALLData];
            [[NSUserDefaults standardUserDefaults] synchronize];
            // 请求分类推荐
            NSInteger rows = 0;
            CGFloat rowHeight = 0;
            CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
            rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
            
            NSDictionary * SortDic = Dic[@"sort"];
            NSArray * SortArr = SortDic[@"list"];//@"376"
            [self setSectionDataWithIndex:0 rows:1 datas:SortArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",SortDic[@"title"]]];
            // 请求经典完结
            NSDictionary * GrandfinaleDic = Dic[@"grandfinale"];
            NSArray * GrandArr = GrandfinaleDic[@"list"];
            [self setSectionDataWithIndex:1 rows:1 datas:GrandArr height:[NSString stringWithFormat:@"%f", 213-99+LL_Scale375Width(99)] Title:[NSString stringWithFormat:@"%@",GrandfinaleDic[@"title"]]];
            // 请求精选短篇
            NSDictionary *DPDic = Dic[@"short"];
            BookListModel *JXDPs = [BookListModel mj_objectWithKeyValues:DPDic];
            [self setSectionDataWithIndex:2 rows:JXDPs.list.count datas:JXDPs.list height:@"117" Title:JXDPs.title];
            // 请求暑期畅读
            NSArray * AllTagsArr = Dic[@"freetag"][@"list"];
            if (AllTagsArr.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
            }
            [self setSectionDataWithIndex:3 rows:rows datas:AllTagsArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",Dic[@"freetag"][@"title"]]];
            [self.tableView reloadData];
//            // 请求精选推荐   4是推荐排行，单独请求
            NSDictionary * RecommendDic = Dic[@"recommend"];
            NSArray * daArr = RecommendDic[@"list"];
            self.EffectDataArr = [[NSMutableArray alloc]initWithArray:daArr];
            [self.filmCarousel reloadData];
//            BookListModel *goods = [BookListModel mj_objectWithKeyValues:RecommendDic];
//            if (goods.list.count > 0) {
//                rows = 1;
//                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
//                rowHeight = floor(((width-17) * 96.0/72.0 + 75)+138+16);
//            }
//            [self setSectionDataWithIndex:4 rows:rows datas:goods.list height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:goods.title];
            
            // 请求最新上架
            NSDictionary * ChargeDic = Dic[@"charge"];
            BookListModel *ends = [BookListModel mj_objectWithKeyValues:ChargeDic];
            if (ends.list.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75));
            }
            [self setSectionDataWithIndex:5 rows:rows datas:ends.list height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:ends.title];
            // 请求新书速递
            NSDictionary * XSSDDic = Dic[@"rnew"];
            BookListModel *XSSD = [BookListModel mj_objectWithKeyValues:XSSDDic];
            self.XSType = 0;
            self.XSArr = [[NSMutableArray alloc]initWithArray:XSSD.list];
            [self setSectionDataWithIndex:6 rows:rows datas:XSSD.list height:[NSString stringWithFormat:@"%f", 154-126+LL_Scale375Width(126)] Title:XSSD.title];
            
            // 请求热门标签
            NSArray * hotTagsArr = Dic[@"tag"][@"list"];
            if (hotTagsArr.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0 +44);
            }
            [self setSectionDataWithIndex:7 rows:rows datas:hotTagsArr height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:[NSString stringWithFormat:@"%@",Dic[@"tag"][@"title"]]];
            // 请求好评佳作
            NSDictionary * HPJZDic = Dic[@"praise"];
            BookListModel *HPJZ = [BookListModel mj_objectWithKeyValues:HPJZDic];
            if (HPJZ.list.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75)*2.0);
            }
            [self setSectionDataWithIndex:8 rows:1 datas:HPJZ.list height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:HPJZ.title];
            //猜你喜欢
            NSDictionary * CNXHDic = Dic[@"ulike"];
            BookListModel *cnxhs = [BookListModel mj_objectWithKeyValues:CNXHDic];
            [self setSectionDataWithIndex:9 rows:cnxhs.list.count datas:cnxhs.list height:@"117" Title:cnxhs.title];
            
            [self.tableView reloadData];
            !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 请求首页滚动动态
    dispatch_group_enter(group);
    [HttpTools getBroadcastWithSuccess:^(id  _Nonnull json) {
        HomeRollingListModel *HomeRolls = json;
        if (HomeRolls.success) {
            NSMutableArray *bannersMArray = [[NSMutableArray alloc]init];
            for (HomeRollingModel *model in HomeRolls.roll) {
                [bannersMArray addObject:model];
            }
            self.wordsArr = [[NSMutableArray alloc]initWithArray:bannersMArray];
            if (self.wordsArr.count>0) {
                self.carousel.images = @[];
                self.carousel.announcement = self.wordsArr;
            }
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 请求推荐排行
    dispatch_group_enter(group);
    [HttpTools getRankGiftWithSuccess:^(id  _Nonnull json) {
        BookListModel *ends = json;
        if (ends.success) {
            [UserDefaults setObject:ends.mj_JSONString forKey:kAppHomeTJPHData];
            [UserDefaults synchronize];
            NSInteger rows = 0;
            CGFloat rowHeight = 0;
            if (ends.books.count > 0) {
                rows = 1;
                rowHeight = 228.0;
            }
            [self setSectionDataWithIndex:4 rows:rows datas:ends.books height:[NSString stringWithFormat:@"%.2f", rowHeight] Title:@""];
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 刷新数据
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        [self.tableView reloadData];
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
    });
}

#pragma mark - iCarouselDataSource
-(NSInteger)numberOfItemsInCarousel:(iCarousel *)carousel{
    return self.EffectDataArr.count;
}

//-(UIView *)carousel:(iCarousel *)carousel viewForItemAtIndex:(NSInteger)index reusingView:(UIView *)view{
//    if (view == nil) {
//        view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 120, 160)];
//        view.backgroundColor = HexStringColor(@"#FFF3E1");
//
//        UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 120, 160)];
//        imageView.tag = 1000+index;
//        imageView.userInteractionEnabled = YES;
//        imageView.layer.cornerRadius = 6.5;
//        imageView.layer.masksToBounds = YES;
//        [view addSubview:imageView];
//        UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap:)];
//        [imageView addGestureRecognizer:Otap];
//
//        NSDictionary *LVDic;
//        if (self.EffectDataArr.count>index) {
//            LVDic = self.EffectDataArr[index];
//            [imageView loadImageWithUrl:[NSString stringWithFormat:@"%@",LVDic[@"cover"]] placeHolder:nil];
//        }
//    }
//    return view;
//}
-(UIView *)carousel:(iCarousel *)carousel viewForItemAtIndex:(NSInteger)index reusingView:(UIView *)view{
    if (view == nil) {
        view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, LL_Scale375Width(120), LL_Scale375Width(160))];
        view.backgroundColor = [UIColor clearColor];

        UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, LL_Scale375Width(120), LL_Scale375Width(160))];
        imageView.tag = 1000+index;
        imageView.userInteractionEnabled = YES;
        imageView.layer.cornerRadius = 6.5;
        imageView.layer.masksToBounds = YES;
        [view addSubview:imageView];
        UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap:)];
        [imageView addGestureRecognizer:Otap];

        NSDictionary *LVDic;
        if (self.EffectDataArr.count>index) {
            LVDic = self.EffectDataArr[index];
            [imageView loadImageWithUrl:[NSString stringWithFormat:@"%@",LVDic[@"cover"]] placeHolder:nil];
        }
    }
    return view;
}

//-(UIView *)carousel:(iCarousel *)carousel viewForItemAtIndex:(NSInteger)index reusingView:(UIView *)view{
//    if (view == nil) {
//        view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, LL_ScreenWidth-36, 160)];
//        view.backgroundColor = HexStringColor(@"#FFF3E1");
//
//        UIImageView * AImg = [[UIImageView alloc] initWithFrame:CGRectMake(-LL_Scale375Width(63), LL_Scale375Width(32), LL_Scale375Width(72), LL_Scale375Width(96))];
//        [view addSubview:AImg];
//
//        UIImageView * BImg = [[UIImageView alloc] initWithFrame:CGRectMake(LL_Scale375Width(17), LL_Scale375Width(23.5), LL_Scale375Width(85), LL_Scale375Width(113))];
//        [view addSubview:BImg];
//
//        UIImageView * CImg = [[UIImageView alloc] initWithFrame:CGRectMake(LL_Scale375Width(110), LL_Scale375Width(0), LL_Scale375Width(120), LL_Scale375Width(160))];
//        [view addSubview:CImg];
//
//        UIImageView * DImg = [[UIImageView alloc] initWithFrame:CGRectMake(LL_Scale375Width(238), LL_Scale375Width(23.5), LL_Scale375Width(85), LL_Scale375Width(113))];
//        [view addSubview:DImg];
//
//        UIImageView * EImg = [[UIImageView alloc] initWithFrame:CGRectMake(LL_Scale375Width(331), LL_Scale375Width(32), LL_Scale375Width(72), LL_Scale375Width(96))];
//        [view addSubview:EImg];
//
//        if (self.EffectDataArr.count>4) {
//            NSDictionary * ADic;
//            NSDictionary * BDic;
//            NSDictionary * CDic;
//            NSDictionary * DDic;
//            NSDictionary * EDic;
//            if (index == 0) {
//                ADic = self.EffectDataArr[self.EffectDataArr.count-2];
//                BDic = self.EffectDataArr[self.EffectDataArr.count-1];
//                CDic = self.EffectDataArr[0];
//                DDic = self.EffectDataArr[1];
//                EDic = self.EffectDataArr[2];
//            } else if (index == 1) {
//                ADic = self.EffectDataArr[self.EffectDataArr.count-1];
//                BDic = self.EffectDataArr[0];
//                CDic = self.EffectDataArr[1];
//                DDic = self.EffectDataArr[2];
//                EDic = self.EffectDataArr[3];
//            } else if (index == self.EffectDataArr.count-1) {
//                ADic = self.EffectDataArr[self.EffectDataArr.count-3];
//                BDic = self.EffectDataArr[self.EffectDataArr.count-2];
//                CDic = self.EffectDataArr[self.EffectDataArr.count-1];
//                DDic = self.EffectDataArr[0];
//                EDic = self.EffectDataArr[1];
//            } else if (index == self.EffectDataArr.count-2) {
//                ADic = self.EffectDataArr[self.EffectDataArr.count-4];
//                BDic = self.EffectDataArr[self.EffectDataArr.count-3];
//                CDic = self.EffectDataArr[self.EffectDataArr.count-2];
//                DDic = self.EffectDataArr[self.EffectDataArr.count-1];
//                EDic = self.EffectDataArr[0];
//            } else{
//                ADic = self.EffectDataArr[index-2];
//                BDic = self.EffectDataArr[index-1];
//                CDic = self.EffectDataArr[index];
//                DDic = self.EffectDataArr[index+1];
//                EDic = self.EffectDataArr[index+2];
//            }
//
//            [AImg loadImageWithUrl:[NSString stringWithFormat:@"%@",ADic[@"cover"]] placeHolder:nil];
//            [BImg loadImageWithUrl:[NSString stringWithFormat:@"%@",BDic[@"cover"]] placeHolder:nil];
//            [CImg loadImageWithUrl:[NSString stringWithFormat:@"%@",CDic[@"cover"]] placeHolder:nil];
//            [DImg loadImageWithUrl:[NSString stringWithFormat:@"%@",DDic[@"cover"]] placeHolder:nil];
//            [EImg loadImageWithUrl:[NSString stringWithFormat:@"%@",EDic[@"cover"]] placeHolder:nil];
//        }
//    }
//    return view;
//}

#pragma mark -- 点击红包
-(void)OGItap:(UITapGestureRecognizer*)tapOne
{
    if (self.EffectDataArr.count>tapOne.view.tag-1000) {
        NSDictionary * NowLDic = self.EffectDataArr[tapOne.view.tag-1000];
        [self goToBookDetailsWithID:[NSString stringWithFormat:@"%@",NowLDic[@"_id"]] WithLastVCName:@"HomeViewController" WithBookType:[NSString stringWithFormat:@"%@",NowLDic[@"zt"]]];
    }
}

#pragma mark - iCarouselDelegate
- (void)carouselDidEndScrollingAnimation:(iCarousel *)carousel{
    NSLog(@"___1 %lu",carousel.currentItemIndex);
    UIView *view = carousel.currentItemView;
//    view.backgroundColor = [UIColor whiteColor];
    self.selectView = view;
}

- (void)carouselDidScroll:(iCarousel *)carousel{
    NSLog(@"___2 %lu",carousel.currentItemIndex);
    if (self.selectView != carousel.currentItemView) {
        self.selectView.backgroundColor = [UIColor clearColor];
//        UIView *view = carousel.currentItemView;
//        view.backgroundColor = [UIColor whiteColor];
    }
    
}

- (void)carouselCurrentItemIndexDidChange:(iCarousel *)carousel{
    NSLog(@"___3 %lu",carousel.currentItemIndex);
    self.selectView = carousel.currentItemView;
    if (self.EffectDataArr.count>carousel.currentItemIndex) {
        NSDictionary * NowLDic = self.EffectDataArr[carousel.currentItemIndex];
        
        self.pageControl.numberOfPages = self.EffectDataArr.count;
        self.pageControl.currentPage = carousel.currentItemIndex;
       
        self.BookNameLab.text = [NSString stringWithFormat:@"%@",NowLDic[@"title"]];
        self.BookZZNameLab.text = [NSString stringWithFormat:@"%@",NowLDic[@"author"]];
        self.BookJJLab.text = [NSString stringWithFormat:@"%@",NowLDic[@"shortIntro"]];
    }
    
//    for (int i = 0; i<self.EffectDataArr.count; i++) {
//        UIView *XHView = [_filmCarousel itemViewAtIndex:i];
//        XHView.hidden = YES;
//
//        UIView *DQV = [_filmCarousel itemViewAtIndex:_filmCarousel.currentItemIndex];
//        if (_filmCarousel.currentItemIndex == 0) {
//            UIView *SYGview = [_filmCarousel itemViewAtIndex:self.EffectDataArr.count-1];
//            UIView *XYGview = [_filmCarousel itemViewAtIndex:_filmCarousel.currentItemIndex+1];
//            DQV.hidden = NO;
//            SYGview.hidden = NO;
//            XYGview.hidden = NO;
//        } else  if (_filmCarousel.currentItemIndex == self.EffectDataArr.count-1) {
//            UIView *SYGview = [_filmCarousel itemViewAtIndex:_filmCarousel.currentItemIndex-1];
//            UIView *XYGview = [_filmCarousel itemViewAtIndex:0];
//            DQV.hidden = NO;
//            SYGview.hidden = NO;
//            XYGview.hidden = NO;
//        } else{
//            UIView *SYGview = [_filmCarousel itemViewAtIndex:_filmCarousel.currentItemIndex-1];
//            UIView *XYGview = [_filmCarousel itemViewAtIndex:_filmCarousel.currentItemIndex+1];
//            DQV.hidden = NO;
//            SYGview.hidden = NO;
//            XYGview.hidden = NO;
//        }
//    }
}
//{
//    "_id" = 3358;
//    author = "\U9614\U884c";
//    cat = "\U53e4\U8a00";
//    cover = "https://img.dlxk.com/3/0/3358.jpg";
//    followerCount = 17823;
//    hcover = "https://img.dlxk.com/3/0/3358-h.jpg";
//    isfree = 0;
//    isvip = 1;
//    lastchapter = "\U7b2c\U56db\U5341\U4e03\U7ae0 \U4ef7\U503c\U4e0d\U83f2";
//    length = 0;
//    posted = "2022.09.18";
//    shortIntro = "\U6211\U8d1f\U8d23\U9a8c\U5c38\U7834\U6848\Uff0c\U4f60\U8d1f\U8d23\U4e0a\U69bb\U5c31\U8303\Uff01";
//    size = "10.3\U4e07";
//    tag = "\U60ac\U7591\U63a8\U7406,\U5148\U5a5a\U540e\U7231,\U56e2\U5ba0,\U5f3a\U5f3a\U8054\U5408";
//    timestamp = 1667923165;
//    title = "\U503e\U57ce\U5973\U4ef5\U4f5c";
//    updated = "\U6628\U5929 23:59";
//    zt = "\U8fde\U8f7d\U4e2d";
//}

-(CATransform3D)carousel:(iCarousel *)carousel itemTransformForOffset:(CGFloat)offset baseTransform:(CATransform3D)transform{
    static CGFloat max_sacle = 1.0f;
    static CGFloat min_scale = 85.0/120.0f;
    static CGFloat GJ_scale = 0.6f;
    if (offset <= 1 && offset >= -1) {
        float tempScale = offset < 0 ? 1+offset : 1-offset;
        float slope = (max_sacle - min_scale) / 1;

        CGFloat scale = min_scale + slope*tempScale;
        NSLog(@"offset:%f itemWidth:%f scale:%f",offset,self.filmCarousel.itemWidth,scale);
        transform = CATransform3DScale(transform, scale, scale, 1);
    }else{
        float tempScale = offset < 1 ? 2+offset : 2-offset;
        float slope = (min_scale - GJ_scale) / 1;

        CGFloat scale = GJ_scale + slope*tempScale;
        transform = CATransform3DScale(transform, scale, scale, 1);
        NSLog(@"offset:%f itemWidth:%f",offset,self.filmCarousel.itemWidth);
    }
    
    if (offset <= 1 && offset>0) {
//        CGFloat clampedOffset = offset < 0.5 ? offset/2.0 : offset;
//        double clampedOffset = pow(offset, 2);
        return CATransform3DTranslate(transform, offset * self.filmCarousel.itemWidth * 1.33, 0.0, 0.0);
    }else if (offset >= -1 && offset<0) {
//        CGFloat clampedOffset = offset > -0.5 ? offset/2.0 : offset;
//        double clampedOffset = 0-pow(offset, 2);
        return CATransform3DTranslate(transform, offset * self.filmCarousel.itemWidth * 1.33, 0.0, 0.0);
    }else if (offset < -1) {
        return CATransform3DTranslate(transform, offset * self.filmCarousel.itemWidth * (1.41-0.08*(2+offset)), 0.0, 0.0);
    }else if (offset > 1) {
        return CATransform3DTranslate(transform, offset * self.filmCarousel.itemWidth * (1.41-0.08*(2-offset)), 0.0, 0.0);
    }
    
    return CATransform3DTranslate(transform, offset * self.filmCarousel.itemWidth * 1.33, 0.0, 0.0);

}

- (CGFloat)carousel:(iCarousel *)carousel valueForOption:(iCarouselOption)option withDefault:(CGFloat)value{
    switch (option)
        {
            case iCarouselOptionShowBackfaces:
            {
                return NO;
            }
//            case iCarouselOptionSpacing:
//            {
//                return 1.3;
//            }
            case iCarouselOptionCount:
            {
                return 5;
            }
//            //循环滑动效果
            case iCarouselOptionWrap:
            {
                return YES;
            }
            default:
                break;
        }
    return value;
}

#pragma mark - LazyLoad
-(iCarousel *)filmCarousel{
    if (_filmCarousel == nil) {
        _filmCarousel = [[iCarousel alloc] initWithFrame:CGRectMake(0, 99, LL_ScreenWidth-36, LL_Scale375Width(160))];
        _filmCarousel.delegate = self;
        _filmCarousel.dataSource = self;
        _filmCarousel.backgroundColor = [UIColor clearColor];
        _filmCarousel.bounces = NO;
        _filmCarousel.pagingEnabled = YES;
        _filmCarousel.type = iCarouselTypeCustom;
    }
    return _filmCarousel;
}

- (UIView *)JXYDView {
    if (_JXYDView == nil) {
        _JXYDView = [[UIView alloc]init];
        _JXYDView.frame = CGRectMake(16, LL_ScreenHeight - kTabBarHeight -88-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth-32, 70);
        _JXYDView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _JXYDView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.15].CGColor;
        _JXYDView.layer.shadowOffset = CGSizeMake(0,0);
        _JXYDView.layer.shadowRadius = 12;
        _JXYDView.layer.shadowOpacity = 1;
        _JXYDView.layer.cornerRadius = 6;
        
        _BookCoverImgView = [[UIImageView alloc]init];
        _BookCoverImgView.frame = CGRectMake(12,8,40,54);
        [_JXYDView addSubview:_BookCoverImgView];
        
        _BookJXYDNameLab = [[UILabel alloc]init];
        _BookJXYDNameLab.font = BoldFont(15);
        _BookJXYDNameLab.textColor = HexStringColor(@"#212121");
        _BookJXYDNameLab.numberOfLines = 0;
        _BookJXYDNameLab.frame = CGRectMake(64,13,LL_ScreenWidth-208,21);
        [_JXYDView addSubview:_BookJXYDNameLab];
        
        _BookLastLookChapterLab = [[UILabel alloc]init];
        _BookLastLookChapterLab.font = kFont(13);
        _BookLastLookChapterLab.textColor = HexStringColor(@"#212121");
        _BookLastLookChapterLab.numberOfLines = 0;
        _BookLastLookChapterLab.frame = CGRectMake(64,39,LL_ScreenWidth-208,18);
        [_JXYDView addSubview:_BookLastLookChapterLab];
        
        UIView *BtnBgView = [[UIView alloc] init];
        BtnBgView.frame = CGRectMake(LL_ScreenWidth-32-78-34,20,78,30);
        BtnBgView.alpha = 1.0;
        [_JXYDView addSubview:BtnBgView];
        CAGradientLayer *gl = [CAGradientLayer layer];
        gl.frame = CGRectMake(0,0,78,30);
        gl.startPoint = CGPointMake(0.5, 0);
        gl.endPoint = CGPointMake(0.5, 1);
        gl.colors = @[(__bridge id)[UIColor colorWithRed:255/255.0 green:147/255.0 blue:147/255.0 alpha:1.0].CGColor,(__bridge id)[UIColor colorWithRed:255/255.0 green:92/255.0 blue:92/255.0 alpha:1.0].CGColor];
        gl.locations = @[@(0),@(1.0f)];
        [BtnBgView.layer addSublayer:gl];
        BtnBgView.layer.cornerRadius = 15;
        BtnBgView.layer.masksToBounds = YES;
        
        UIButton *btn = [[UIButton alloc]init];
        [btn setTitle:[NSString stringWithFormat:@"%@",Localized(@"继续阅读", nil)] forState:UIControlStateNormal];
        [btn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        btn.frame = CGRectMake(LL_ScreenWidth-32-78-34,20,78,30);
        btn.titleLabel.font = kFont(13);
        [btn addTarget:self action:@selector(ClickJXYD) forControlEvents:UIControlEventTouchUpInside];
        [_JXYDView addSubview:btn];
        
        UIButton *btn4 = [[UIButton alloc]init];
        [btn4 setImage:[UIImage imageNamed:@"Home_icon_JXYDClose"] forState:UIControlStateNormal];
        btn4.frame = CGRectMake(LL_ScreenWidth-32-34, 18, 34, 34);
        [btn4 addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_JXYDView addSubview:btn4];

    }
    return _JXYDView;
}

- (void)ClickJXYD{
    if ([self.LastLookBookModel.zt isEqualToString:@"短篇"]) {
        ShortReadMainViewController * ShortVC= [[ShortReadMainViewController alloc] init];
        ShortVC.BookID = self.LastLookBookModel._id;
        ShortVC.LastVCName = @"HomeViewControllerJXYD";
        [self.navigationController pushViewController:ShortVC animated:YES];
    }else{
        ZYHBookReadViewController *PageVc = [[ZYHBookReadViewController alloc] init];
        PageVc.ISZhiDingZhangJie = @"No";
        PageVc.bookDetaModel = self.LastLookBookModel;
        PageVc.LastVCName = @"HomeViewControllerJXYD";
        [self.navigationController pushViewController:PageVc animated:YES];
    }
}
    

#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    [UserDefaults setBool:NO forKey:KBookArchive];
    [UserDefaults synchronize];
    [self.JXYDView removeFromSuperview];
}


- (UIView *)HBGCView {
    if (_HBGCView == nil) {
        _HBGCView = [[UIView alloc]init];
        _HBGCView.frame = CGRectMake(LL_ScreenWidth-74-16,LL_ScreenHeight - kTabBarHeight -38-42-LL_StatusBarAndNavigationBarHeight-2,74,42+38);
        _HBGCView.backgroundColor = [UIColor clearColor];
        
        UIImageView *HBGCIM = [[UIImageView alloc]init];
        HBGCIM.frame = CGRectMake(0, 0, 74, 42);
        HBGCIM.image = [UIImage imageNamed:@"RedEnvelope_icon_HBGCPop"];
        [_HBGCView addSubview:HBGCIM];
        
        UIImageView *HBGCCloseIM = [[UIImageView alloc]init];
        HBGCCloseIM.frame = CGRectMake(31,9+42,12,12);
        HBGCCloseIM.image = [UIImage imageNamed:@"RedEnvelope_icon_HBGCClose"];
        [_HBGCView addSubview:HBGCCloseIM];

        UIButton *btn = [[UIButton alloc]init];
        btn.frame = CGRectMake(0, 0, 74, 42);
        [btn addTarget:self action:@selector(ClickGoHGGC) forControlEvents:UIControlEventTouchUpInside];
        [_HBGCView addSubview:btn];
        
        UIButton *btn4 = [[UIButton alloc]init];
        btn4.frame = CGRectMake(0, 42, 74, 38);
        [btn4 addTarget:self action:@selector(ClickCloseHGGC) forControlEvents:UIControlEventTouchUpInside];
        [_HBGCView addSubview:btn4];

    }
    return _HBGCView;
}

- (void)ClickGoHGGC{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentPopupWindowLoginPage];
        return;
    }
    RedSquareMainViewController *moreVc = [[RedSquareMainViewController alloc] init];
    [self.navigationController pushViewController:moreVc animated:YES];
}

- (void)ClickCloseHGGC{
    [self.HBGCView removeFromSuperview];
}

- (UIView *)listView
{
    return self.view;
}


@end
