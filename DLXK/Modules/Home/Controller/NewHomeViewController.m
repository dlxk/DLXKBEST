//
//  NewHomeViewController.m
//  DLXK
//
//  Created by dlxk on 2022/10/31.
//

#import "NewHomeViewController.h"

#import "JXCategoryView.h"
#import "HomeTJViewController.h"
#import "HomeClassificationViewController.h"
#import "HomeFreeViewController.h"
#import "HomeRankViewController.h"
#import "HomeEndViewController.h"

#import <StoreKit/StoreKit.h>

#import "SJSearchVC.h"
@interface NewHomeViewController ()<JXCategoryViewDelegate, JXCategoryListContainerViewDelegate>
@property (nonatomic, strong) JXCategoryTitleView *categoryView;
@property (nonatomic, strong) JXCategoryListContainerView *listContainerView;

@property (nonatomic, strong) NSMutableArray *TopDataArr;

@property (nonatomic, assign) int IsNight;
@end

@implementation NewHomeViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [(NavigationViewController *)(self.navigationController) UpdateColor];
    [self ChangeLanguage];
    NSArray *transactions = [SKPaymentQueue defaultQueue].transactions;
    if (transactions.count > 0) {
        // 检测是否有未完成的交易
        SKPaymentTransaction *transaction = [transactions firstObject];
        if (transaction.transactionState == SKPaymentTransactionStatePurchased) {//交易完成
            NSString *receiptString = nil;
            NSURL *rereceiptURL = [[NSBundle mainBundle] appStoreReceiptURL];
            if ([[NSFileManager defaultManager] fileExistsAtPath:[rereceiptURL path]]) {
                NSData *receiptData = [NSData dataWithContentsOfURL:rereceiptURL];
                receiptString = [receiptData base64EncodedStringWithOptions:0];
            }
            if (receiptString) {
                NSMutableDictionary * RedStatedic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppStoreRechargeDic]]];
                NSArray * allKeyArr = [RedStatedic allKeys];
                if ([allKeyArr containsObject:receiptString]) {
                    [HttpTools POSTiOSpayVerifyNewWithParams:@{@"receipt_data":receiptString,@"couponid":[NSString stringWithFormat:@"%@",[RedStatedic objectForKey:receiptString]]} success:^(id  _Nonnull json) {
                        NSDictionary * DataDic = json;
                        if ([DataDic[@"st"] intValue] == 200) {
                            [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                        }
                    } failure:^(NSError * _Nonnull error) {
                    }];
                }else{
                    [HttpTools POSTiOSpayVerifyNewWithParams:@{@"receipt_data":receiptString} success:^(id  _Nonnull json) {
                        NSDictionary * DataDic = json;
                        if ([DataDic[@"st"] intValue] == 200) {
                            [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                        }
                    } failure:^(NSError * _Nonnull error) {
                    }];
                }
            }
        }
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
//    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)ChangeLanguage{
    int aa = 1;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        aa = 1;
    }else{
        aa = 0;
    }
    if (self.IsNight == aa) {
        
    } else {
        TabBarViewController * NewTab = [[TabBarViewController alloc] init];
        NewTab.selectedIndex = 0;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
    }
}
- (void)viewDidLoad {
    [super viewDidLoad];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        if (@available(iOS 13.0, *)) {
            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;//白色
        } else {
            // Fallback on earlier versions
        }
        self.IsNight = 1;
    }else{
        self.view.backgroundColor = HexStringColor(@"#FFFFFF");
        if (@available(iOS 13.0, *)) {
            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;//黑色
        } else {
            // Fallback on earlier versions
        }
        self.IsNight = 0;
    }
    
    
    [self initUI];

    self.categoryView.titles = @[Localized(@"推荐", nil),Localized(@"分类", nil),Localized(@"免费", nil),Localized(@"排行", nil),Localized(@"完结", nil)];
    [self.categoryView reloadData];
    
    UIButton * TopRightBtn = [[UIButton alloc]init];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        [TopRightBtn setImage:[UIImage imageNamed:@"NewHome_icon_TopSearch_Dark"] forState:UIControlStateNormal];
    }else{
        [TopRightBtn setImage:[UIImage imageNamed:@"NewHome_icon_TopSearch"] forState:UIControlStateNormal];
    }
    
    TopRightBtn.frame = CGRectMake(LL_ScreenWidth-38-7, LL_StatusBarHeight+4+3+3, 38, 38);
    [TopRightBtn addTarget:self action:@selector(ClickSeach) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:TopRightBtn];
    
}
- (void)ClickSeach{
    SJSearchVC *searchVc = [[SJSearchVC alloc] init];
    NavigationViewController *nav = [[NavigationViewController alloc] initWithRootViewController:searchVc];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:nav animated:NO completion:nil];
}


- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    self.categoryView.frame = CGRectMake(-15, LL_StatusBarHeight+4+5, self.view.bounds.size.width-24, 34);//32
    
    self.listContainerView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight+4, self.view.bounds.size.width, self.view.bounds.size.height - LL_StatusBarAndNavigationBarHeight -kTabBarHeight-4);
}

#pragma mark - JXCategoryListContainerViewDelegate
- (NSInteger)numberOfListsInlistContainerView:(JXCategoryListContainerView *)listContainerView {
    return self.categoryView.titles.count;
}

- (id<JXCategoryListContentViewDelegate>)listContainerView:(JXCategoryListContainerView *)listContainerView initListForIndex:(NSInteger)index {
    
    if (index == 0) {
        HomeTJViewController *listVC = [[HomeTJViewController alloc] init];
        return listVC;
    }else if (index == 1) {
        HomeClassificationViewController *listVC = [[HomeClassificationViewController alloc] init];
        return listVC;
    }else if (index == 2) {
        HomeFreeViewController *listVC = [[HomeFreeViewController alloc] init];
        return listVC;
    }else if (index == 3) {
        HomeRankViewController *listVC = [[HomeRankViewController alloc] init];
        return listVC;
    }else if (index == 4) {
        HomeEndViewController *listVC = [[HomeEndViewController alloc] init];
        return listVC;
    }else{
        HomeFreeViewController *listVC = [[HomeFreeViewController alloc] init];
        return listVC;
    }
    
}

#pragma mark - JXCategoryViewDelegate

- (void)categoryView:(JXCategoryBaseView *)categoryView didSelectedItemAtIndex:(NSInteger)index {
    //侧滑手势处理
//    self.navigationController.interactivePopGestureRecognizer.enabled = (index == 0);
}

/**
 正在滚动中的回调

 @param categoryView categoryView对象
 @param leftIndex 正在滚动中，相对位置处于左边的index
 @param rightIndex 正在滚动中，相对位置处于右边的index
 @param ratio 从左往右计算的百分比
 */
- (void)categoryView:(JXCategoryBaseView *)categoryView scrollingFromLeftIndex:(NSInteger)leftIndex toRightIndex:(NSInteger)rightIndex ratio:(CGFloat)ratio{
    
}

- (void)initUI
{
    self.listContainerView = [[JXCategoryListContainerView alloc]initWithType:JXCategoryListContainerType_CollectionView delegate:self];
    [self.view addSubview:self.listContainerView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.listContainerView.listCellBackgroundColor =  HexStringColor(@"#1F1F1F");
    }

    self.categoryView.listContainer = self.listContainerView;
    
    JXCategoryIndicatorLineView *imgView = [[JXCategoryIndicatorLineView alloc]init];
    imgView.indicatorColor = HexStringColor(@"#FF544C");
    imgView.indicatorWidth = 19;
    imgView.indicatorHeight = 4;
    imgView.indicatorCornerRadius = 2;
    imgView.verticalMargin = 1;//垂直方向偏移。
    self.categoryView.indicators = @[imgView];
    [self.view addSubview:self.categoryView];
}

- (JXCategoryTitleView *)categoryView
{
    if (!_categoryView) {
        _categoryView = [[JXCategoryTitleView alloc]init];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _categoryView.titleColor = HexStringColor(@"#999999");
            _categoryView.titleSelectedColor = HexStringColor(@"#FFFFFF");
        }else{
            _categoryView.titleColor = HexStringColor(@"#999999");
            _categoryView.titleSelectedColor = HexStringColor(@"#333333");
        }
        
        _categoryView.titleFont = BoldFont(14);
        _categoryView.titleSelectedFont = SemiboldFont(20);
        _categoryView.titles = @[@""];
        _categoryView.delegate = self;
        _categoryView.backgroundColor = [UIColor clearColor];
        _categoryView.titleColorGradientEnabled = YES;
        _categoryView.titleLabelZoomScrollGradientEnabled = YES;
        _categoryView.titleLabelZoomEnabled = YES;
        _categoryView.titleLabelZoomScale = 10.0/7.0;
//        _categoryView.cellSpacing = 6;
//        _categoryView.cellWidthIncrement = 14;
//        _categoryView.averageCellSpacingEnabled = NO;
    }
    return _categoryView;
}

@end
