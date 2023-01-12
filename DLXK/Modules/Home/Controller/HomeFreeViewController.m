//
//  HomeFreeViewController.m
//  DLXK
//
//  Created by dlxk on 2022/11/1.
//

#import "HomeFreeViewController.h"
#import "HomeSectionHeaderView.h"

#import "HomeHotRecommendTableViewCell.h"
#import "HomeCollectionsTableViewCell.h"
#import "HomeBookListTableViewCell.h"

#import "FineChooseViewController.h"
#import "EndWithListViewController.h"

#import "ShufflingView.h"

#import "UserInformationViewController.h"


#define kSectionIconName @"iconName"
#define kSectionTitle @"title"
#define kSectionRows @"rows"
#define kSectionData @"data"
#define kSectionRowHeight @"rowHeight"

#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <AdSupport/AdSupport.h>
#import <CoreTelephony/CTCellularData.h>
@interface HomeFreeViewController ()<ShufflingViewDelegate>

/** 轮播banner数据 */
@property (nonatomic, strong) BookListModel *banners;
@property (nonatomic, strong) NSMutableArray *bannerArr;
@property (nonatomic,strong) ShufflingView *ShufView;//轮播图

@end

@implementation HomeFreeViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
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

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.navigationItem.title = Localized(@"mianFei", nil);
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.view.backgroundColor = [UIColor whiteColor];
    }
    
    [self requestIDFA];
    
    self.refreshed = YES;
    self.mored = NO;
    self.offset = 0;
    self.tableViewStyle = TableViewStyleGrouped;
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeCollectionsTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:@"123"];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:@"gy123"];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:@"xz123"];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeCollectionsTableViewCell class]) bundle:nil] forCellReuseIdentifier:@"ca123"];
    
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeBookListTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    [self.view addSubview:self.tableView];
    
    self.tableView.frame = CGRectMake(0, 0, screenWidth, screenHeight - NavigationHeight - self.offset-4-kTabBarHeight);
    
    if (@available(iOS 11.0, *)) {
        self.tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    [self setTableHeaderView];
    [self addSectionsData];
    [self loadNewData];
}

- (void)addSectionsData {
    [self.dataMArray removeAllObjects];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_JXWJ", kSectionTitle:NSLocalizedStringForKey(@"精选完结", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_JXXS", kSectionTitle:NSLocalizedStringForKey(@"精选新书", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_GYZC", kSectionTitle:NSLocalizedStringForKey(@"古言专场", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_XYZC", kSectionTitle:NSLocalizedStringForKey(@"现言专场", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_CAZC", kSectionTitle:NSLocalizedStringForKey(@"轻小说专场", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    [self.dataMArray addObject:@{kSectionIconName:@"Home_Textpic_CNXH", kSectionTitle:NSLocalizedStringForKey(@"caiNiXiHuan", nil),kSectionRows:@(0),kSectionData:@[],kSectionRowHeight:@(0)}];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.tableView.backgroundColor = [UIColor whiteColor];
    }
}


- (void)loadNewData {
//    [self addSectionsData];
    dispatch_group_t group = dispatch_group_create();
    // 请求banner
    dispatch_group_enter(group);
    [HttpTools getRecommendFreeBannersWithSuccess:^(id  _Nonnull json) {
        BookListModel *banners = json;
        if (banners.success) {
            NSMutableArray *bannersMArray = [[NSMutableArray alloc]init];
            for (BookModel *model in banners.books) {
                NSDictionary * modic = @{@"hcover":model.hcover,
                                         @"bookid":model._id
                };
                [bannersMArray addObject:modic];
            }
            
            self.bannerArr = [[NSMutableArray alloc]initWithArray:bannersMArray];
            if (self.bannerArr.count>0) {
                self.ShufView.images = self.bannerArr;
            }
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 请求好书推荐
    dispatch_group_enter(group);
    [HttpTools getRecommendFreeGoodWithSuccess:^(id  _Nonnull json) {
        BookListModel *goods = json;
        if (goods.success) {
            NSInteger rows = 0;
            CGFloat rowHeight = 0;
            if (goods.books.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75));
            }
            [self setSectionDataWithIndex:1 rows:rows datas:goods.books height:[NSString stringWithFormat:@"%.2f", rowHeight]];
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 请求经典完结
    dispatch_group_enter(group);
    [HttpTools getRecommendFreeEndWithSuccess:^(id  _Nonnull json) {
        BookListModel *goods = json;
        if (goods.success) {
            NSInteger rows = 0;
            CGFloat rowHeight = 0;
            if (goods.books.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75));
            }
            [self setSectionDataWithIndex:0 rows:rows datas:goods.books height:[NSString stringWithFormat:@"%.2f", rowHeight]];
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 请求分类推荐
    dispatch_group_enter(group);
    [HttpTools getRecommendFreeCatWithParams:@{@"gender":@"gy"} success:^(id  _Nonnull json) {
        BookListModel *cats = json;
        if (cats.success) {

            NSInteger rows = 0;
            CGFloat rowHeight = 0;
            if (cats.books.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75));
            }
            [self setSectionDataWithIndex:2 rows:1 datas:cats.books height:[NSString stringWithFormat:@"%.2f", rowHeight]];
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 请求分类推荐
    dispatch_group_enter(group);
    [HttpTools getRecommendFreeCatWithParams:@{@"gender":@"xy"} success:^(id  _Nonnull json) {
        BookListModel *cats = json;
        if (cats.success) {
            NSInteger rows = 0;
            CGFloat rowHeight = 0;
            if (cats.books.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75));
            }
            [self setSectionDataWithIndex:3 rows:1 datas:cats.books height:[NSString stringWithFormat:@"%.2f", rowHeight]];
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    // 请求分类推荐
    dispatch_group_enter(group);
    [HttpTools getRecommendFreeCatWithParams:@{@"gender":@"qxs"} success:^(id  _Nonnull json) {
        BookListModel *cats = json;
        if (cats.success) {
            NSInteger rows = 0;
            CGFloat rowHeight = 0;
            if (cats.books.count > 0) {
                rows = 1;
                CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
                rowHeight = floor(((width-17) * 96.0/72.0 + 75));
            }
            [self setSectionDataWithIndex:4 rows:1 datas:cats.books height:[NSString stringWithFormat:@"%.2f", rowHeight]];
            [self.tableView reloadData];
        }
        dispatch_group_leave(group);
    } failure:^(NSError * _Nonnull error) {
        dispatch_group_leave(group);
    }];
    
    //猜你喜欢
    dispatch_group_enter(group);
    [HttpTools getRecommendFreeUlikeWithSuccess:^(id  _Nonnull json) {
        BookListModel *ends = json;
        if (ends.success) {
            [self setSectionDataWithIndex:5 rows:ends.books.count datas:ends.books height:@"117.0"];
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

- (void)setSectionDataWithIndex:(NSInteger)index rows:(NSInteger)rows datas:(NSArray *)datas height:(NSString *)height {
    if (index >= self.dataMArray.count) return;
    NSDictionary *sectionDict = self.dataMArray[index];
    NSMutableDictionary *mDict = sectionDict.mutableCopy;
    if (index == 0) {
        mDict[kSectionTitle] = NSLocalizedStringForKey(@"精选完结", nil);
    }
    if (index == 1) {
        mDict[kSectionTitle] = NSLocalizedStringForKey(@"精选新书", nil);
    }
    if (index == 2) {
        mDict[kSectionTitle] = NSLocalizedStringForKey(@"古言专场", nil);
    }
    if (index == 3) {
        mDict[kSectionTitle] = NSLocalizedStringForKey(@"现言专场", nil);
    }
    if (index == 4) {
        mDict[kSectionTitle] = NSLocalizedStringForKey(@"轻小说专场", nil);
    }
    if (index == 5) {
        mDict[kSectionTitle] = NSLocalizedStringForKey(@"caiNiXiHuan", nil);
    }
    
    mDict[kSectionRows] = @(rows);
    mDict[kSectionData] = datas;
    mDict[kSectionRowHeight] = height;
    [self.dataMArray replaceObjectAtIndex:index withObject:mDict];
}

- (void)setTableHeaderView {
    CGFloat bannerH = 192;
    CGFloat headerH = 12 + bannerH +8;
    
    UIView *headerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, 1)];
    headerView.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        headerView.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        headerView.backgroundColor = [UIColor whiteColor];
    }
    //192 30
//    self.ShufView = [[ShufflingView alloc] initWithFrame:CGRectMake(16, 12, screenWidth - 32, 192)];
//    self.ShufView.delegate = self;
//    self.ShufView.currentPageColor = HexStringColor(@"#FFFFFF");
//    self.ShufView.pageColor = UIColorFromRGBALPHA(0xFFFFFF,0.3);
//    if (self.bannerArr.count>0) {
//        self.ShufView.images = self.bannerArr;
//    }
//    self.ShufView.layer.cornerRadius = 6;
//    self.ShufView.layer.masksToBounds = YES;
//    [headerView addSubview:self.ShufView];

    self.tableView.tableHeaderView = headerView;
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
    NSString *sectionTitle = dict[kSectionTitle];
    
    HomeCollectionsTableViewCell *HotRecommendCell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeCollectionsTableViewCell class])];
    if ([sectionTitle isEqualToString:NSLocalizedStringForKey(@"精选新书", nil)]) {
        HotRecommendCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        HotRecommendCell.collectionView.scrollEnabled = NO;
        HotRecommendCell.dataArray = dict[kSectionData];
        HotRecommendCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return HotRecommendCell;
    }
    HomeCollectionsTableViewCell *WJCell = [tableView dequeueReusableCellWithIdentifier:@"123"];
    if ([sectionTitle isEqualToString:NSLocalizedStringForKey(@"精选完结", nil)]) {
        WJCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        WJCell.collectionView.scrollEnabled = NO;
        WJCell.dataArray = dict[kSectionData];
        WJCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return WJCell;
    }
    HomeCollectionsTableViewCell *GYCell = [tableView dequeueReusableCellWithIdentifier:@"gy123"];
    if ([sectionTitle isEqualToString:NSLocalizedStringForKey(@"古言专场", nil)]) {
        GYCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        GYCell.collectionView.scrollEnabled = NO;
        GYCell.dataArray = dict[kSectionData];
        GYCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return GYCell;
    }
    HomeCollectionsTableViewCell *XYCell = [tableView dequeueReusableCellWithIdentifier:@"xz123"];
    if ([sectionTitle isEqualToString:NSLocalizedStringForKey(@"现言专场", nil)]) {
        XYCell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        XYCell.collectionView.scrollEnabled = NO;
        XYCell.dataArray = dict[kSectionData];
        XYCell.selectionStyle = UITableViewCellSelectionStyleNone;
        return XYCell;
    }
    HomeCollectionsTableViewCell *CACell = [tableView dequeueReusableCellWithIdentifier:@"ca123"];
    if ([sectionTitle isEqualToString:NSLocalizedStringForKey(@"轻小说专场", nil)]) {
        CACell.layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        CACell.collectionView.scrollEnabled = NO;
        CACell.dataArray = dict[kSectionData];
        CACell.selectionStyle = UITableViewCellSelectionStyleNone;
        return CACell;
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
    [sectionHeaderView hidHeadLineView];
    
    if (section == 2 || section == 3 || section == 4 ||section == 0||section == 1) {
        sectionHeaderView.RightJTBtn.hidden = NO;
        sectionHeaderView.RightTitleLab.hidden = NO;
        sectionHeaderView.RightTitleLab.text = Localized(@"查看更多", nil);
        [sectionHeaderView.RightJTBtn setImage:[UIImage imageNamed:@"Home_icon_RightMore12"] forState:UIControlStateNormal];
    }else{
        sectionHeaderView.RightJTBtn.hidden = YES;
        sectionHeaderView.RightTitleLab.hidden = YES;
    }
    
    sectionHeaderView.clickMoreBlock = ^(NSString * _Nonnull title) {
        if ([title isEqualToString:NSLocalizedStringForKey(@"精选新书", nil)]) {//精选
            FineChooseViewController *moreVc = [[FineChooseViewController alloc] init];
            [self.navigationController pushViewController:moreVc animated:YES];
        } else if ([title isEqualToString:NSLocalizedStringForKey(@"精选完结", nil)]) {
            EndWithListViewController *moreVc = [[EndWithListViewController alloc] init];
            moreVc.NATitleType = @"完结";
            [self.navigationController pushViewController:moreVc animated:YES];
        } else if ([title isEqualToString:NSLocalizedStringForKey(@"古言专场", nil)]) {
            EndWithListViewController *moreVc = [[EndWithListViewController alloc] init];
            moreVc.NATitleType = @"免费古言";
            [self.navigationController pushViewController:moreVc animated:YES];
        } else if ([title isEqualToString:NSLocalizedStringForKey(@"现言专场", nil)]) {
            EndWithListViewController *moreVc = [[EndWithListViewController alloc] init];
            moreVc.NATitleType = @"免费现言";
            [self.navigationController pushViewController:moreVc animated:YES];
        } else if ([title isEqualToString:NSLocalizedStringForKey(@"轻小说专场", nil)]) {
            EndWithListViewController *moreVc = [[EndWithListViewController alloc] init];
            moreVc.NATitleType = @"免费轻小说";
            [self.navigationController pushViewController:moreVc animated:YES];
        } else if ([title isEqualToString:NSLocalizedStringForKey(@"分类推荐", nil)]) {

        } else if ([title isEqualToString:NSLocalizedStringForKey(@"热门标签", nil)]) {
            
        } else if ([title isEqualToString:NSLocalizedStringForKey(@"好评佳作", nil)]) {
            
        } else if ([title isEqualToString:NSLocalizedStringForKey(@"caiNiXiHuan", nil)]) {
            
        }
    };
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 5) {
        NSDictionary *dict = self.dataMArray[indexPath.section];
        BookModel *model = dict[kSectionData][indexPath.row];
        [self goToBookDetailsWithID:model._id WithLastVCName:@"FreeAreaViewController" WithBookType:model.zt];
    }
}

#pragma mark - ShufflingViewDelegate
- (void)ShufflingView:(ShufflingView *)carouselView indexOfClickedImageBtn:(NSUInteger)index{
    if (self.bannerArr.count>index) {
        NSDictionary * modic = self.bannerArr[index];
        NSString *URLSTR = [NSString stringWithFormat:@"%@",modic[@"bookid"]];
        [self goToBookDetailsWithID:URLSTR WithLastVCName:@"FreeAreaViewController" WithBookType:@""];
    }
}

- (UIView *)listView
{
    return self.view;
}


@end
