//
//  DynamicMainViewController.m
//  DLXK
//
//  Created by dlxk on 2022/6/13.
//

#import "DynamicMainViewController.h"

#import "ReleaseTheDynamicViewController.h"

#import "JXCategoryView.h"
#import "DynamicListChildViewController.h"
@interface DynamicMainViewController ()<JXCategoryViewDelegate, JXCategoryListContainerViewDelegate>
@property (nonatomic, strong) JXCategoryTitleView *categoryView;
@property (nonatomic, strong) JXCategoryListContainerView *listContainerView;

@property (nonatomic, strong) NSMutableArray *TopDataArr;
@property (nonatomic, assign) int IsNight;
@end

@implementation DynamicMainViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [(NavigationViewController *)(self.navigationController) UpdateColor];
    [self ChangeLanguage];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

}

- (void)UpdateMainUI:(NSNotification *)noti{
    if (self.categoryView.titles.count == 1) {
        [self loadNewFlowData];
    }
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
        NewTab.selectedIndex = 2;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
    }
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.IsNight = 1;
    }else{
        self.IsNight = 0;
    }
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(UpdateMainUI:) name:@"DynamicMainUpdate" object:nil];
    self.TopDataArr = [[NSMutableArray alloc]init];
    
    [self initUI];
    
    self.TopDataArr = [[NSMutableArray alloc]init];
    NSDictionary *QBDic = @{@"id":@"0",
                            @"name":Localized(@"全部", nil),
    };
    [self.TopDataArr addObject:QBDic];
    self.categoryView.titles = @[Localized(@"全部", nil)];
    [self.categoryView reloadData];
    
    UIButton * TopRightBtn = [[UIButton alloc]init];
    [TopRightBtn setImage:[UIImage imageNamed:@"Dynamic_icon_FB"] forState:UIControlStateNormal];
    TopRightBtn.frame = CGRectMake(LL_ScreenWidth-61-12, LL_ScreenHeight-kTabBarHeight-12-61, 61, 61);
    [TopRightBtn addTarget:self action:@selector(ClickGoToRelease) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:TopRightBtn];
    
    [self loadNewFlowData];

    // Do any additional setup after loading the view.
}

- (void)loadNewFlowData{
    //获取动态新
    [HttpTools DynamicFlowV2WithParams:@{@"page":@"1",@"tid":@"0"} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * TopArr = resDic[@"topic"];
            
            self.TopDataArr = [[NSMutableArray alloc]init];
            NSMutableArray *titleArr =  [[NSMutableArray alloc]init];
            
            NSDictionary *QBDic = @{@"id":@"0",
                                    @"name":Localized(@"全部", nil),
            };
            
            [titleArr addObject:Localized(@"全部", nil)];
            [self.TopDataArr addObject:QBDic];
            
            for (int i = 0; i<TopArr.count; i++) {
                NSDictionary * Tdic = TopArr[i];
                [titleArr addObject:[NSString stringWithFormat:@"%@",Tdic[@"name"]]];
                [self.TopDataArr addObject:Tdic];
            }
            
            self.categoryView.titles = titleArr;
            [self.categoryView reloadData];
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        
    }];
}


- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];

    self.categoryView.frame = CGRectMake(4, LL_StatusBarHeight+3, self.view.bounds.size.width-4, 38);
    self.listContainerView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight, self.view.bounds.size.width, self.view.bounds.size.height - LL_StatusBarAndNavigationBarHeight -LL_TabbarSafeBottomMargin);
}

#pragma mark - JXCategoryListContainerViewDataSource
- (id<JXCategoryListContentViewDelegate>)listContainerView:(JXCategoryListContainerView *)listContainerView initListForIndex:(NSInteger)index {
    DynamicListChildViewController *listVC = [[DynamicListChildViewController alloc] init];
    if (self.TopDataArr.count>index) {
        NSDictionary * Tdic = self.TopDataArr[index];
        listVC.DynamicType = [NSString stringWithFormat:@"%@",Tdic[@"id"]];
    }else{
        listVC.DynamicType = @"0";
    }
    return listVC;
}

- (NSInteger)numberOfListsInlistContainerView:(JXCategoryListContainerView *)listContainerView {
    return self.categoryView.titles.count;
}

#pragma mark - JXCategoryViewDelegate

- (void)categoryView:(JXCategoryBaseView *)categoryView didSelectedItemAtIndex:(NSInteger)index {
    //侧滑手势处理
//    self.navigationController.interactivePopGestureRecognizer.enabled = (index == 0);
}

- (void)initUI
{
    self.listContainerView = [[JXCategoryListContainerView alloc]initWithType:JXCategoryListContainerType_CollectionView delegate:self];
    [self.view addSubview:self.listContainerView];

    self.categoryView.listContainer = self.listContainerView;
    
    JXCategoryIndicatorLineView *imgView = [[JXCategoryIndicatorLineView alloc]init];
    imgView.indicatorColor = HexStringColor(@"#FF544C");
    imgView.indicatorWidth = 10;
    imgView.indicatorHeight = 3;
    imgView.indicatorCornerRadius = 1.5;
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
        
        _categoryView.titleFont = kFont(14);
        _categoryView.titleSelectedFont = SemiboldFont(20);
        _categoryView.titles = @[@""];
        _categoryView.delegate = self;
        _categoryView.backgroundColor = [UIColor clearColor];
        _categoryView.titleColorGradientEnabled = YES;
        _categoryView.cellSpacing = 6;
        _categoryView.cellWidthIncrement = 14;
        _categoryView.averageCellSpacingEnabled = NO;
    }
    return _categoryView;
}

- (void)ClickGoToRelease{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentPopupWindowLoginPage];
    }else{
        ReleaseTheDynamicViewController *VC = [[ReleaseTheDynamicViewController alloc]init];
        VC.ZFJRStr = @"No";
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }
}

@end
