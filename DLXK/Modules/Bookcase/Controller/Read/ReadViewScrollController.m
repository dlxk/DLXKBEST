//
//  ReadViewScrollController.m
//  DLXK
//
//  Created by dlxk on 2021/6/29.
//

#import "ReadViewScrollController.h"
#import "ReadViewScrollTableViewCell.h"
#import "ReadViewScrollZZYHSTableViewCell.h"
#import "KVOController.h"
#import "UIImage+ImageScale.h"
#import "ZYHCharpterManager.h"
#import "ZYHReadPageView.h"
#import "BookReadRecordDBRLMObject.h"

#import "LSYBatchSubscribeViewController.h"
#import "RechargeViewController.h"
#import "NoLoginRechargeViewController.h"
#import "LoginViewController.h"
#import "ChapterReviewsViewController.h"

#import "LSYSubscribeModel.h"

#import "GADTMediumTemplateView.h"
#import "GADTTemplateView.h"
@class BUNativeAd;

typedef NS_ENUM(NSUInteger, BUDPasterPlayerStyle) {
    BUDPasterPlayerStyleCustom = 0,
    BUDPasterPlayerStyleSDK = 1
};

@interface ReadViewScrollController ()<UITableViewDelegate,UITableViewDataSource,GADNativeAdLoaderDelegate, GADVideoControllerDelegate,GADNativeAdDelegate,ReadViewScrollTableViewCellDelegate>
@property (nonatomic,strong) UIImageView *backgroundImageView;
/// 顶部状态栏
@property (nonatomic,strong)UIView *topView;
//private var topView:DZMReadViewStatusTopView!
@property (nonatomic,strong) UIImageView *backImageView;
@property (nonatomic,strong) UILabel *charpterLabel;
@property (nonatomic,strong) UIButton *TopLeftBackBtn;
@property (nonatomic,strong) UIImageView *TopRightImageView;
@property (nonatomic,strong) UILabel *PLNumberLabel;
@property (nonatomic,strong) UIButton *TopRightBackBtn;

/// 阅读视图
@property (nonatomic,strong)UITableView *MainTableView;
//private var tableView:DZMTableView!

/// 底部状态栏
@property (nonatomic,strong)UIView *bottomView;
//private var bottomView:DZMReadViewStatusBottomView!
@property (nonatomic,strong) UILabel *progressLabel;
@property (nonatomic,strong) UILabel *PageAndAllPageLabel;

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
//private var isScrollUp:Bool = true
@property(nonatomic, strong) GADAdLoader *adLoader;
@property(nonatomic, strong) GADTMediumTemplateView *nativeAdView;
@property(nonatomic, strong) UIView *ADView;
@property(nonatomic, strong) GADNativeAd *NowGAD;
@property (nonatomic,assign)BOOL GGJZCG;
@end

@implementation ReadViewScrollController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self BuildUI];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
}

-(void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    
    self.backImageView.frame = CGRectMake(21, LL_StatusBarHeight+2.5, 12,12);
    self.charpterLabel.frame = CGRectMake(33, LL_StatusBarHeight, self.view.ZH_width-33-21,17);
    self.TopLeftBackBtn.frame = CGRectMake(0, LL_StatusBarHeight-20, self.view.ZH_width/2.0-21,44);
    
//    self.TopRightImageView.frame = CGRectMake(LL_ScreenWidth-20-14, LL_StatusBarHeight+15, 14,14);
//    self.PLNumberLabel.frame = CGRectMake(LL_ScreenWidth-38-90, LL_StatusBarHeight, 90,44);
//    self.TopRightBackBtn.frame = CGRectMake(LL_ScreenWidth-128, LL_StatusBarHeight, 128,44);
    
    self.progressLabel.frame = CGRectMake(20, self.view.ZH_height-44, 100, 44);
//    self.PageAndAllPageLabel.frame = CGRectMake(LL_ScreenWidth-20-100, self.view.ZH_height-44, 100, 44);
    self.MainTableView.scrollsToTop = NO;
    self.MainTableView.frame = CGRectMake(0, kTopMargin, self.view.ZH_width, self.view.ZH_height-44-kTopMargin);

    self.backgroundImageView.frame = self.view.bounds;
}

- (void)BuildUI{
    [self.view addSubview:self.backgroundImageView];
    [self.backgroundImageView addSubview:self.backImageView];
    [self.backgroundImageView addSubview:self.charpterLabel];
    
//    [self.backgroundImageView addSubview:self.TopRightImageView];
//    [self.backgroundImageView addSubview:self.PLNumberLabel];
    
    [self.backgroundImageView addSubview:self.progressLabel];
//    [self.backgroundImageView addSubview:self.PageAndAllPageLabel];
    
    [self.backgroundImageView addSubview:self.TopLeftBackBtn];
//    [self.backgroundImageView addSubview:self.TopRightBackBtn];
    
    self.backgroundImageView.userInteractionEnabled = YES;
    
    NSString *myBlueColor = @"#FF544C";
    NSDictionary *styles = @{
        GADTNativeTemplateStyleKeyCallToActionFont : [UIFont systemFontOfSize:14.0],
        GADTNativeTemplateStyleKeyCallToActionFontColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyCallToActionBackgroundColor :
            [GADTTemplateView colorFromHexString:myBlueColor],
        GADTNativeTemplateStyleKeySecondaryFont : [UIFont systemFontOfSize:12.0],
        GADTNativeTemplateStyleKeySecondaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeySecondaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyPrimaryFont : [UIFont systemFontOfSize:16],
        GADTNativeTemplateStyleKeyPrimaryFontColor : HexStringColor(@"#212121"),
        GADTNativeTemplateStyleKeyPrimaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyTertiaryFont : [UIFont systemFontOfSize:12],
        GADTNativeTemplateStyleKeyTertiaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeyTertiaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyMainBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyCornerRadius : [NSNumber numberWithFloat:22.0],
    };
    
    NSDictionary *Darkstyles = @{
        GADTNativeTemplateStyleKeyCallToActionFont : [UIFont systemFontOfSize:14.0],
        GADTNativeTemplateStyleKeyCallToActionFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeyCallToActionBackgroundColor :
            [GADTTemplateView colorFromHexString:myBlueColor],
        GADTNativeTemplateStyleKeySecondaryFont : [UIFont systemFontOfSize:12.0],
        GADTNativeTemplateStyleKeySecondaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeySecondaryBackgroundColor : HexStringColor(@"#212121"),
        GADTNativeTemplateStyleKeyPrimaryFont : [UIFont systemFontOfSize:16],
        GADTNativeTemplateStyleKeyPrimaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeyPrimaryBackgroundColor : HexStringColor(@"#212121"),
        GADTNativeTemplateStyleKeyTertiaryFont : [UIFont systemFontOfSize:12],
        GADTNativeTemplateStyleKeyTertiaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeyTertiaryBackgroundColor : HexStringColor(@"#212121"),
        GADTNativeTemplateStyleKeyMainBackgroundColor : HexStringColor(@"#212121"),
        GADTNativeTemplateStyleKeyCornerRadius : [NSNumber numberWithFloat:22.0],
    };


    //主题背景
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"theme" options:NSKeyValueObservingOptionNew block:^(ReadViewScrollController *  _Nullable observer, ZYHReadConfigManager *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;

        observer.progressLabel.textColor = object.samllCharpterColor;
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PLNumberLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PageAndAllPageLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.nativeAdView.styles = Darkstyles;

            [self.nativeAdView addHorizontalConstraintsToSuperviewWidth];
            [self.nativeAdView addVerticalCenterConstraintToSuperview];
            [self.nativeAdView ChangeDarkStyle];
        }else{
            self.nativeAdView.styles = styles;
            
            [self.nativeAdView addHorizontalConstraintsToSuperviewWidth];
            [self.nativeAdView addVerticalCenterConstraintToSuperview];
            [self.nativeAdView ChangeWhiteStyle];
        }
        [self.MainTableView reloadData];

    }];
    //OpenDarkstyle
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"OpenDarkstyle" options:NSKeyValueObservingOptionNew block:^(ReadViewScrollController *  _Nullable observer, ZYHReadConfigManager *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;

        observer.progressLabel.textColor = object.samllCharpterColor;
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PLNumberLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PageAndAllPageLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.nativeAdView.styles = Darkstyles;

            [self.nativeAdView addHorizontalConstraintsToSuperviewWidth];
            [self.nativeAdView addVerticalCenterConstraintToSuperview];
            [self.nativeAdView ChangeDarkStyle];
        }else{
            self.nativeAdView.styles = styles;
            
            [self.nativeAdView addHorizontalConstraintsToSuperviewWidth];
            [self.nativeAdView addVerticalCenterConstraintToSuperview];
            [self.nativeAdView ChangeWhiteStyle];
        }
        [self.MainTableView reloadData];
    }];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
    [self.view addGestureRecognizer:tap];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, self.view.ZH_height-44-kTopMargin) style:UITableViewStyleGrouped];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor clearColor];
    self.MainTableView.bounces = NO;
    self.MainTableView.showsVerticalScrollIndicator = NO;
    //增加下面三句（高度预算），解决scrollToRowAtIndexPath 滚动到指定位置偏差不准确问题
    _MainTableView.estimatedRowHeight = 0;
    _MainTableView.estimatedSectionFooterHeight = 0;
    _MainTableView.estimatedSectionHeaderHeight = 0;
    [self.view addSubview:self.MainTableView];
    
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
}

-(void)tap:(UITapGestureRecognizer *)tap
{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"ViewCloseSelected" object:nil];
    if ([self.delegate respondsToSelector:@selector(invokeReadViewScrollMenu:)]) {
        [self.delegate invokeReadViewScrollMenu:self];
    }
}
#pragma mark - ReadViewScrollTableViewCellDelegate
-(void)readScrollClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    if ([self.delegate respondsToSelector:@selector(SCVClickPLBtnWithDuanMessDic:)]) {
        [self.delegate SCVClickPLBtnWithDuanMessDic:DuanMesDic];
    }
}
-(void)readScrollClickPYBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    if ([self.delegate respondsToSelector:@selector(SCVClickPYBtnWithDuanMessDic:)]) {
        [self.delegate SCVClickPYBtnWithDuanMessDic:DuanMesDic];
    }
}
-(void)readScrollClickFXBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    if ([self.delegate respondsToSelector:@selector(SCVClickFXBtnWithDuanMessDic:)]) {
        [self.delegate SCVClickFXBtnWithDuanMessDic:DuanMesDic];
    }
}
-(void)readScrollClickDSBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    if ([self.delegate respondsToSelector:@selector(SCVClickDSBtnWithDuanMessDic:)]) {
        [self.delegate SCVClickDSBtnWithDuanMessDic:DuanMesDic];
    }
}
-(void)readScrollClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic{
    if ([self.delegate respondsToSelector:@selector(SCVClickOpenPLLBBtnWithDuanMessDic:)]) {
        [self.delegate SCVClickOpenPLLBBtnWithDuanMessDic:DuanMesDic];
    }
}

#pragma mark - UITableView
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.TablechapterModelsListArr.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.TablechapterModelsListArr.count>section) {
        NSString * cellCid = self.TableListArr[section];
        if ([self.VipChapterIDsArr containsObject:cellCid]) {
            return 1;
        }else{
            return 2;
        }
    }else{
        return 0;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.TablechapterModelsListArr.count>indexPath.section) {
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
            ReadViewScrollTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
            if (cell==nil) {
                cell=[[ReadViewScrollTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.backgroundColor = [UIColor clearColor];
            if ([self.VipChapterIDsArr containsObject:cellCid]) {
                cell.ISVip = 1;
            }else{
                cell.ISVip = 0;
            }
            cell.delegate = self;
            cell.CellBookMessageModel = self.BookMessageModel;
            cell.CellMessageDic = CellMesDic;
            NSArray * KeyArr = [self.DuanPingNumDic allKeys];
            if ([KeyArr containsObject:cellCid]) {
                NSDictionary * PLDic = [self.DuanPingNumDic objectForKey:cellCid];
                cell.DuanMegDic = PLDic;
            }

            NSInteger Addindex = [self.charpterIDsArr indexOfObject:cellCid];
            BookChapterDetailsModel * NowBC = self.charpterDBs[Addindex];
            [cell.buyCurrentChapterBtn setTitle:[NSString stringWithFormat:@"订阅本章（%@星空币）",NowBC.price] forState:0];
            
            cell.gotoChargeBtn.tag = indexPath.section;
            cell.buyCurrentChapterBtn.tag = indexPath.section;
            cell.buyBatchChapterBtn.tag = indexPath.section;
            [cell.gotoChargeBtn addTarget:self action:@selector(GoChange) forControlEvents:UIControlEventTouchUpInside];
//            [cell.buyCurrentChapterBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];//订阅本章
            [cell.buyBatchChapterBtn addTarget:self action:@selector(buyBatchChapterClick) forControlEvents:UIControlEventTouchUpInside];//批量订阅
            return cell;
        }
    }else{
        ReadViewScrollTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[ReadViewScrollTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        return cell;
    }
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString * cellCid = self.TableListArr[indexPath.section];
    if ([self.VipChapterIDsArr containsObject:cellCid]) {
        return LL_ScreenHeight-44-kTopMargin;
    }else{
//        return UITableViewAutomaticDimension;
        NSDictionary * CellMesDic = self.TablechapterModelsListArr[indexPath.section];
        if (indexPath.row == 0) {
            return [CellMesDic[@"H1"] doubleValue];
        }else{
            if ([CellMesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
                return [CellMesDic[@"ZZHeight"] doubleValue]+78+80;
            }else{
                return 72;
            }
        }
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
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
    if ([self.BookMessageModel.isfree intValue] == 1&&ADTimeISCS == YES) {
        return LL_ScreenHeight-103-101-LL_StatusBarHeight;
    }else{
        return 0;
    }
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
    if ([self.BookMessageModel.isfree intValue] == 1) {
        sectionHeaderView.frame = CGRectMake(0, 0, LL_ScreenWidth-32, LL_ScreenHeight-103-101-LL_StatusBarHeight);
        GADTMediumTemplateView *templateView = [[GADTMediumTemplateView alloc] initWithFrame:CGRectMake(0, 0, LL_ScreenWidth-32, LL_ScreenHeight-103-101-LL_StatusBarHeight)];
        _nativeAdView = templateView;

        self.ADView = [[UIView alloc]init];
        self.ADView.frame = CGRectMake(16, 0, LL_ScreenWidth-32, LL_ScreenHeight-103-101-LL_StatusBarHeight);
        [sectionHeaderView addSubview:self.ADView];
        self.ADView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.08].CGColor;
        self.ADView.layer.shadowOffset = CGSizeMake(0,0);
        self.ADView.layer.shadowRadius = 10;
        self.ADView.layer.shadowOpacity = 1;
        self.ADView.layer.cornerRadius = 6;
        self.ADView.layer.masksToBounds = YES;
        [self.ADView addSubview:templateView];
        
        NSString *myBlueColor = @"#FF544C";
        NSDictionary *styles = @{
            GADTNativeTemplateStyleKeyCallToActionFont : [UIFont systemFontOfSize:14.0],
            GADTNativeTemplateStyleKeyCallToActionFontColor : UIColor.whiteColor,
            GADTNativeTemplateStyleKeyCallToActionBackgroundColor :
                [GADTTemplateView colorFromHexString:myBlueColor],
            GADTNativeTemplateStyleKeySecondaryFont : [UIFont systemFontOfSize:12.0],
            GADTNativeTemplateStyleKeySecondaryFontColor : HexStringColor(@"#9C9C9C"),
            GADTNativeTemplateStyleKeySecondaryBackgroundColor : UIColor.whiteColor,
            GADTNativeTemplateStyleKeyPrimaryFont : [UIFont systemFontOfSize:16],
            GADTNativeTemplateStyleKeyPrimaryFontColor : HexStringColor(@"#212121"),
            GADTNativeTemplateStyleKeyPrimaryBackgroundColor : UIColor.whiteColor,
            GADTNativeTemplateStyleKeyTertiaryFont : [UIFont systemFontOfSize:12],
            GADTNativeTemplateStyleKeyTertiaryFontColor : HexStringColor(@"#9C9C9C"),
            GADTNativeTemplateStyleKeyTertiaryBackgroundColor : UIColor.whiteColor,
            GADTNativeTemplateStyleKeyMainBackgroundColor : UIColor.whiteColor,
            GADTNativeTemplateStyleKeyCornerRadius : [NSNumber numberWithFloat:22.0],
        };
        
        NSDictionary *Darkstyles = @{
            GADTNativeTemplateStyleKeyCallToActionFont : [UIFont systemFontOfSize:14.0],
            GADTNativeTemplateStyleKeyCallToActionFontColor : [UIColor whiteColor],
            GADTNativeTemplateStyleKeyCallToActionBackgroundColor :
                [GADTTemplateView colorFromHexString:myBlueColor],
            GADTNativeTemplateStyleKeySecondaryFont : [UIFont systemFontOfSize:12.0],
            GADTNativeTemplateStyleKeySecondaryFontColor : HexStringColor(@"#9C9C9C"),
            GADTNativeTemplateStyleKeySecondaryBackgroundColor : HexStringColor(@"#212121"),
            GADTNativeTemplateStyleKeyPrimaryFont : [UIFont systemFontOfSize:16],
            GADTNativeTemplateStyleKeyPrimaryFontColor : HexStringColor(@"#9C9C9C"),
            GADTNativeTemplateStyleKeyPrimaryBackgroundColor : HexStringColor(@"#212121"),
            GADTNativeTemplateStyleKeyTertiaryFont : [UIFont systemFontOfSize:12],
            GADTNativeTemplateStyleKeyTertiaryFontColor : HexStringColor(@"#9C9C9C"),
            GADTNativeTemplateStyleKeyTertiaryBackgroundColor : HexStringColor(@"#212121"),
            GADTNativeTemplateStyleKeyMainBackgroundColor : HexStringColor(@"#212121"),
            GADTNativeTemplateStyleKeyCornerRadius : [NSNumber numberWithFloat:22.0],
        };
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.nativeAdView.styles = Darkstyles;

            [self.nativeAdView addHorizontalConstraintsToSuperviewWidth];
            [self.nativeAdView addVerticalCenterConstraintToSuperview];
            [self.nativeAdView ChangeDarkStyle];
        }else{
            self.nativeAdView.styles = styles;
            
            [self.nativeAdView addHorizontalConstraintsToSuperviewWidth];
            [self.nativeAdView addVerticalCenterConstraintToSuperview];
            [self.nativeAdView ChangeWhiteStyle];
        }
        if (_GGJZCG == YES) {
            _NowGAD.delegate = self;
            _nativeAdView.nativeAd = _NowGAD;
            [_nativeAdView ChangeHeight];
            [_nativeAdView addHorizontalConstraintsToSuperviewWidth];
            [_nativeAdView addVerticalCenterConstraintToSuperview];
        }
    }else{
        sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    }
//    [self.view addSubview:currentAdView];
    
    return sectionHeaderView;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
//    NSLog(@"didSelectRowAtIndexPath");
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section{
    if (self.TableListArr.count>section) {
        NSString * SChapterid = self.TableListArr[section];
        NSInteger index = [self.charpterIDsArr indexOfObject:SChapterid];
        if (index == 0) {
            //封面 第一页
            if (self.charpterDBs.count>1) {
                BookChapterDetailsModel *model1 = self.charpterDBs[1];
                // 预加载下一章
                [self preloadingNext:model1.chapterid];
            }
        }else if (index == self.charpterDBs.count-1){
            //最后一页 最后一章
            if (self.charpterDBs.count>1) {
                BookChapterDetailsModel *model2 = self.charpterDBs[index-1];
                // 预加载上一章
//                NSInteger NowMindex = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
//                if (NowMindex-index<4) {
                    [self preloadingPrevious:model2.chapterid];
//                }
            }
        }else{
            //中间页
            BookChapterDetailsModel *model1 = self.charpterDBs[index-1];
            BookChapterDetailsModel *model2 = self.charpterDBs[index+1];
            // 预加载上一章
//            NSInteger NowMindex = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
//            if (NowMindex-index<4) {
                [self preloadingPrevious:model1.chapterid];
//            }
            // 预加载下一章
            [self preloadingNext:model2.chapterid];
        }
    }
    if (self.TableListArr.count>0) {
        NSString * FRChapterid = self.TableListArr[0];
        
        NSString * LAChapterid = self.TableListArr[self.TableListArr.count-1];
        
        NSMutableArray *charpters = [NSMutableArray array];
        NSInteger FRindex = [self.charpterIDsArr indexOfObject:FRChapterid];
        if (FRindex == 0) {
            //第一章
        }else if (FRindex == self.charpterDBs.count-1){
            //最后一章
        }else{
            //中间章
            BookChapterDetailsModel *model1 = self.charpterDBs[FRindex-1];
            [charpters addObject:model1.chapterid];
        }
        
        NSInteger LAindex = [self.charpterIDsArr indexOfObject:LAChapterid];
        if (LAindex == 0) {
            //第一章
        }else if (LAindex == self.charpterDBs.count-1){
            //最后一章
        }else{
            //中间章
            BookChapterDetailsModel *model2 = self.charpterDBs[LAindex+1];
            [charpters addObject:model2.chapterid];
        }
        [ZYHCharpterManager slientDownWithBookId:self.BookMessageModel._id charpterIds:charpters.copy];
    }
}

/// 书籍首页将要出现
- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
//    CGFloat CeHight = cell.frame.size.height;
    if (self.TableListArr.count>indexPath.section) {
        NSString * SChapterid = self.TableListArr[indexPath.section];
        NSInteger index = [self.charpterIDsArr indexOfObject:SChapterid];
        if (index == 0) {
            //封面 第一页
            if (self.charpterDBs.count>1) {
                BookChapterDetailsModel *model1 = self.charpterDBs[1];
                // 预加载下一章
                [self preloadingNext:model1.chapterid];
            }
        }else if (index == self.charpterDBs.count-1){
            //最后一页 最后一章
            if (self.charpterDBs.count>1) {
                BookChapterDetailsModel *model2 = self.charpterDBs[index-1];
                // 预加载上一章
                if (self.IsSYZZJZYCCSH == 1) {
                    [self preloadingPrevious:model2.chapterid];
                    self.IsSYZZJZYCCSH = 0;
                }else{
                    NSInteger NowMindex = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
                    if (NowMindex-index<4) {

                    }
                }
            }
        }else{
            //中间页
            BookChapterDetailsModel *model1 = self.charpterDBs[index-1];
            BookChapterDetailsModel *model2 = self.charpterDBs[index+1];
            // 预加载上一章
            if (self.IsSYZZJZYCCSH == 1) {
                [self preloadingPrevious:model1.chapterid];
                self.IsSYZZJZYCCSH = 0;
            }else{
                NSInteger NowMindex = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
//                NSInteger NowTableindex = [self.TableListArr indexOfObject:self.NowChapterDetailsModel.chapterid];
                if (NowMindex==index+1) {
                    [self preloadingPrevious:model1.chapterid];
//                    if (0<=index-2||index-2<=self.charpterDBs.count-1) {
//                        BookChapterDetailsModel *model3 = self.charpterDBs[index-2];
//
//                    }
                }
            }
            // 预加载下一章
            [self preloadingNext:model2.chapterid];
        }
    }
    if (self.TableListArr.count>0) {
        NSString * FRChapterid = self.TableListArr[0];
        
        NSString * LAChapterid = self.TableListArr[self.TableListArr.count-1];
        
        NSMutableArray *charpters = [NSMutableArray array];
        NSInteger FRindex = [self.charpterIDsArr indexOfObject:FRChapterid];
        if (FRindex == 0) {
            //第一章
        }else if (FRindex == self.charpterDBs.count-1){
            //最后一章
        }else{
            //中间章
            BookChapterDetailsModel *model1 = self.charpterDBs[FRindex-1];
            [charpters addObject:model1.chapterid];
        }
        
        NSInteger LAindex = [self.charpterIDsArr indexOfObject:LAChapterid];
        if (LAindex == 0) {
            //第一章
        }else if (LAindex == self.charpterDBs.count-1){
            //最后一章
        }else{
            //中间章
            BookChapterDetailsModel *model2 = self.charpterDBs[LAindex+1];
            [charpters addObject:model2.chapterid];
        }
        [ZYHCharpterManager slientDownWithBookId:self.BookMessageModel._id charpterIds:charpters.copy];
    }
}
/// 书籍首页消失
- (void)tableView:(UITableView *)tableView didEndDisplayingCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
//    if (indexPath.row != 0) {
//        return;
//    }else{
//        if (self.TableListArr.count>indexPath.section) {
//            NSString * SChapterid = self.TableListArr[indexPath.section];
//
//            NSInteger index = [self.charpterIDsArr indexOfObject:SChapterid];
//
//        }
//    }
//    if indexPath.row != 0 { return }
//
//    let chapterID = chapterIDs[indexPath.section]
//
//    let chapterModel = GetChapterModel(chapterID: chapterID)
//
//    let pageModel = chapterModel!.pageModels[indexPath.row]
//
//    if pageModel.isHomePage {
//
//        topView?.isHidden = false
//
//        bottomView?.isHidden = false
//    }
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
        
        self.progressLabel.text = [NSString stringWithFormat:@"%.1f%%",percent];
        self.PageAndAllPageLabel.text = [NSString stringWithFormat:@"第%ld/%ld%@",(long)indexPath.row+1,(long)totalPage,Localized(@"bookBottomYETitle", nil)];
        
        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
        self.charpterLabel.text = NowBC.title;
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
                OldReadRecordModel.readProgress = self.progressLabel.text;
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
            ReadRecordModel.readProgress = self.progressLabel.text;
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
        
        self.progressLabel.text = [NSString stringWithFormat:@"%.1f%%",percent];
        self.PageAndAllPageLabel.text = [NSString stringWithFormat:@"第%ld/%ld%@",(long)indexSec+1,(long)totalPage,Localized(@"bookBottomYETitle", nil)];
        
        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
        self.charpterLabel.text = NowBC.title;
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
                OldReadRecordModel.readProgress = self.progressLabel.text;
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
            ReadRecordModel.readProgress = self.progressLabel.text;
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
            self.PLNumberLabel.text = [NSString stringWithFormat:@"%@%@",PLDic[@"PLCount"],Localized(@"commentCountTitle", nil)];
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
                    self.PLNumberLabel.text = [NSString stringWithFormat:@"%@%@",resDic[@"count"],Localized(@"commentCountTitle", nil)];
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
                self.PLNumberLabel.text = [NSString stringWithFormat:@"%@%@",resDic[@"count"],Localized(@"commentCountTitle", nil)];;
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
        _backImageView.image = [UIImage imageNamed:@"DuanPing_icon_LeftTopBack"];
    }
    return _backImageView;
}

- (UILabel *)charpterLabel {
    if (!_charpterLabel){
        _charpterLabel = [[UILabel alloc] init];
        _charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        _charpterLabel.font = kFont(12);
    }
    return _charpterLabel;
}

- (UIButton *)TopLeftBackBtn{
    if (!_TopLeftBackBtn){
        _TopLeftBackBtn = [[UIButton alloc] init];
        _TopLeftBackBtn.backgroundColor = [UIColor clearColor];
        [_TopLeftBackBtn addTarget:self action:@selector(ClickTopLeftBackBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _TopLeftBackBtn;
}

- (void)ClickTopLeftBackBtn{
    if ([self.delegate respondsToSelector:@selector(ScrollClickBackBtn)]) {
        [self.delegate ScrollClickBackBtn];
    }
}

- (UIImageView *)TopRightImageView{
    if (!_TopRightImageView){
        _TopRightImageView = [[UIImageView alloc] init];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _TopRightImageView.image = [UIImage imageNamed:@"zwy_btn_xyz_dark"];
        }else{
            _TopRightImageView.image = [UIImage imageNamed:@"zwy_btn_xyz"];
        }
    }
    return _TopRightImageView;
}

- (UILabel *)PLNumberLabel {
    if (!_PLNumberLabel){
        _PLNumberLabel = [[UILabel alloc] init];
        _PLNumberLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        _PLNumberLabel.font = kFont(12);
        _PLNumberLabel.textAlignment = 2;
    }
    return _PLNumberLabel;
}

- (UIButton *)TopRightBackBtn{
    if (!_TopRightBackBtn){
        _TopRightBackBtn = [[UIButton alloc] init];
        _TopRightBackBtn.backgroundColor = [UIColor clearColor];
        [_TopRightBackBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _TopRightBackBtn;
}


- (void)ClickTopRightBackBtn{
    ChapterReviewsViewController *CRVc = [[ChapterReviewsViewController alloc] init];
    CRVc.BookMessageModel = self.BookMessageModel;
    if (self.NowChapterDetailsModel.chapterid != nil) {
        CRVc.LookCharpterPLID = self.NowChapterDetailsModel.chapterid;
    }else{
        CRVc.LookCharpterPLID = @"";
    }
    [self.navigationController pushViewController:CRVc animated:YES];
}

- (UILabel *)progressLabel {
    if (!_progressLabel){
        _progressLabel = [[UILabel alloc] init];
        _progressLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        _progressLabel.font = kFont(12);
        _progressLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _progressLabel;
}

- (UILabel *)PageAndAllPageLabel {
    if (!_PageAndAllPageLabel){
        _PageAndAllPageLabel = [[UILabel alloc] init];
        _PageAndAllPageLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        _PageAndAllPageLabel.font = kFont(12);
        _PageAndAllPageLabel.textAlignment = NSTextAlignmentRight;
    }
    return _PageAndAllPageLabel;
}
#pragma mark - 初始化数据方法
- (void)CSHFF:(NSString *)Type{
    self.charpterLabel.text = self.BookMessageModel.title;
    if ([Type isEqualToString:@"Yes"]) {
        BookChapterDetailsModel *model1 = self.charpterDBs[0];
        [ZYHCharpterManager getCharpterWithBookId:self.BookMessageModel._id charpterId:model1.chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                self.NowChapterDetailsModel = model;
                self.Nowpage = 0;
                NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel);
                if (model.isvip == YES) {
                    NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        self.TableListArr = [[NSMutableArray alloc]init];
                        [self.TableListArr addObject:self.NowChapterDetailsModel.chapterid];

                        self.TablechapterModelsListArr = [[NSMutableArray alloc]init];
                        [self.TablechapterModelsListArr addObject:segmentationDic];

                        self.loadChapterIDsArr = [[NSMutableArray alloc]init];
                        self.VipChapterIDsArr = [[NSMutableArray alloc]init];
                        [self.VipChapterIDsArr addObject:self.NowChapterDetailsModel.chapterid];
                        self.PLNumDic = [[NSMutableDictionary alloc]init];
                        self.IsSYZCSH = 1;
                        NSLog(@"CSHFF Yes刷新reloadData");
                        [self.MainTableView reloadData];
                    }
                }else{
                    NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        self.TableListArr = [[NSMutableArray alloc]init];
                        [self.TableListArr addObject:self.NowChapterDetailsModel.chapterid];

                        self.TablechapterModelsListArr = [[NSMutableArray alloc]init];
                        [self.TablechapterModelsListArr addObject:segmentationDic];

                        self.loadChapterIDsArr = [[NSMutableArray alloc]init];
                        self.VipChapterIDsArr = [[NSMutableArray alloc]init];
                        self.PLNumDic = [[NSMutableDictionary alloc]init];
                        self.IsSYZCSH = 1;
                        NSLog(@"CSHFF Yes刷新reloadData");
                        [self.MainTableView reloadData];
                    }
                }
            }else{
                [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
            }
        }];
    }else if ([Type isEqualToString:@"DYC"]){
        [ZYHCharpterManager getCharpterWithBookId:self.BookMessageModel._id charpterId:self.NowChapterDetailsModel.chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                self.NowChapterDetailsModel = model;
                NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel.title);
                if (model.isvip == YES) {
                    NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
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

                        NSInteger totalPage = [segmentationDic[@"CelltotalPage"] integerValue];
                        NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
                        CGFloat lastCharpterPercent = index/(CGFloat)self.charpterIDsArr.count;
                        CGFloat charpterPercent = (index+1)/(CGFloat)self.charpterIDsArr.count;
                        CGFloat pagePercent = (self.Nowpage+1)/(CGFloat)totalPage;
                        CGFloat percent = (lastCharpterPercent+(charpterPercent-lastCharpterPercent)*pagePercent)*100;
                        
                        self.progressLabel.text = [NSString stringWithFormat:@"%.1f%%",percent];
                        self.PageAndAllPageLabel.text = [NSString stringWithFormat:@"第%ld/%ld%@",(long)self.Nowpage+1,(long)totalPage,Localized(@"bookBottomYETitle", nil)];
                        
                        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
                        self.charpterLabel.text = NowBC.title;
                        
                    }
                }else{
                    NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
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

                        NSInteger totalPage = [segmentationDic[@"CelltotalPage"] integerValue];
                        NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
                        CGFloat lastCharpterPercent = index/(CGFloat)self.charpterIDsArr.count;
                        CGFloat charpterPercent = (index+1)/(CGFloat)self.charpterIDsArr.count;
                        CGFloat pagePercent = (self.Nowpage+1)/(CGFloat)totalPage;
                        CGFloat percent = (lastCharpterPercent+(charpterPercent-lastCharpterPercent)*pagePercent)*100;
                        
                        self.progressLabel.text = [NSString stringWithFormat:@"%.1f%%",percent];
                        self.PageAndAllPageLabel.text = [NSString stringWithFormat:@"第%ld/%ld%@",(long)self.Nowpage+1,(long)totalPage,Localized(@"bookBottomYETitle", nil)];
                        
                        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
                        self.charpterLabel.text = NowBC.title;
                    }
                }
            }else{
                [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
            }
        }];
    }else{
        [ZYHCharpterManager getCharpterWithBookId:self.BookMessageModel._id charpterId:self.NowChapterDetailsModel.chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                self.NowChapterDetailsModel = model;
                NSLog(@"根据制定的章节%@",self.NowChapterDetailsModel.title);
                if (model.isvip == YES) {
                    NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        self.TableListArr = [[NSMutableArray alloc]init];
                        [self.TableListArr addObject:self.NowChapterDetailsModel.chapterid];
                        
                        self.TablechapterModelsListArr = [[NSMutableArray alloc]init];
                        [self.TablechapterModelsListArr addObject:segmentationDic];
                        
                        self.loadChapterIDsArr = [[NSMutableArray alloc]init];
                        
                        self.VipChapterIDsArr = [[NSMutableArray alloc]init];
                        [self.VipChapterIDsArr addObject:self.NowChapterDetailsModel.chapterid];
                        self.PLNumDic = [[NSMutableDictionary alloc]init];
                        self.IsSYZCSH = 1;
                        self.IsXYZCSH = 1;
                        self.IsSYZZJZYCCSH = 1;
                        NSLog(@"CSHFF No刷新reloadData");
                        [self.MainTableView reloadData];

                        NSInteger totalPage = [segmentationDic[@"CelltotalPage"] integerValue];
                        NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
                        CGFloat lastCharpterPercent = index/(CGFloat)self.charpterIDsArr.count;
                        CGFloat charpterPercent = (index+1)/(CGFloat)self.charpterIDsArr.count;
                        CGFloat pagePercent = (self.Nowpage+1)/(CGFloat)totalPage;
                        CGFloat percent = (lastCharpterPercent+(charpterPercent-lastCharpterPercent)*pagePercent)*100;
                        
                        self.progressLabel.text = [NSString stringWithFormat:@"%.1f%%",percent];
                        self.PageAndAllPageLabel.text = [NSString stringWithFormat:@"第%ld/%ld%@",(long)self.Nowpage+1,(long)totalPage,Localized(@"bookBottomYETitle", nil)];
                        
                        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
                        self.charpterLabel.text = NowBC.title;
                        
                    }
                }else{
                    NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:self.NowChapterDetailsModel bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                    if ([segmentationDic[@"Code"] intValue] == 200) {
                        self.TableListArr = [[NSMutableArray alloc]init];
                        [self.TableListArr addObject:self.NowChapterDetailsModel.chapterid];
                        
                        self.TablechapterModelsListArr = [[NSMutableArray alloc]init];
                        [self.TablechapterModelsListArr addObject:segmentationDic];
                        
                        self.loadChapterIDsArr = [[NSMutableArray alloc]init];
                        self.VipChapterIDsArr = [[NSMutableArray alloc]init];
                        self.PLNumDic = [[NSMutableDictionary alloc]init];
                        self.IsSYZCSH = 1;
                        self.IsXYZCSH = 1;
                        self.IsSYZZJZYCCSH = 1;
                        NSLog(@"CSHFF No刷新reloadData");
                        [self.MainTableView reloadData];

                        NSInteger totalPage = [segmentationDic[@"CelltotalPage"] integerValue];
                        NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
                        CGFloat lastCharpterPercent = index/(CGFloat)self.charpterIDsArr.count;
                        CGFloat charpterPercent = (index+1)/(CGFloat)self.charpterIDsArr.count;
                        CGFloat pagePercent = (self.Nowpage+1)/(CGFloat)totalPage;
                        CGFloat percent = (lastCharpterPercent+(charpterPercent-lastCharpterPercent)*pagePercent)*100;
                        
                        self.progressLabel.text = [NSString stringWithFormat:@"%.1f%%",percent];
                        self.PageAndAllPageLabel.text = [NSString stringWithFormat:@"第%ld/%ld%@",(long)self.Nowpage+1,(long)totalPage,Localized(@"bookBottomYETitle", nil)];
                        
                        BookChapterDetailsModel * NowBC = self.charpterDBs[index];
                        self.charpterLabel.text = NowBC.title;
                    }
                }
            }else{
                [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
            }
        }];
    }
    [self GetRightLabText];
    [self PostDuanPingShuLiang];
    if ([self.BookMessageModel.isfree intValue] == 1) {
        [self changeVideoAd];
    }
}

// 预加载上一章
- (void)preloadingPrevious:(NSString *)Chapterid{
    if ([self.TableListArr containsObject:Chapterid]||[self.loadChapterIDsArr containsObject:Chapterid]) {
        
    }else{
        [self.loadChapterIDsArr addObject:Chapterid];
        [ZYHCharpterManager getCharpterWithBookId:self.BookMessageModel._id charpterId:Chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    [self.TableListArr insertObject:Chapterid atIndex:0];
                    [self.TablechapterModelsListArr insertObject:segmentationDic atIndex:0];
                    [self.loadChapterIDsArr removeObject:Chapterid];
                    if (model.isvip == YES) {
                        [self.VipChapterIDsArr addObject:Chapterid];
                    }
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSLog(@"上一章刷新reloadData");
                        [self.MainTableView reloadData];
                        if (self.TableListArr.count>1) {
                            NSLog(@"指定跳转刷新reloadData");
                            NSInteger NowTableindex = [self.TableListArr indexOfObject:self.NowChapterDetailsModel.chapterid];
                            [self.MainTableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:NowTableindex] atScrollPosition:UITableViewScrollPositionTop animated:NO];
                            if (self.IsSYZCSH == 2) {
                                self.IsSYZCSH = 0;
                                
                                BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.BookMessageModel._id];
                                if (!readRecordModel) {
                                    //未看过
                                }else{
                                    //看过
                                    if (readRecordModel.slidingDistance.doubleValue >50) {
                                        CGFloat offSetHight = self.MainTableView.contentOffset.y;
                                        [self.MainTableView setContentOffset:CGPointMake(0, offSetHight+readRecordModel.slidingDistance.doubleValue-50) animated:NO];
                                    } else {
                                        
                                    }
                                }
                            }
                            
                            
//                            if (self.IsSYZCSH == 1) {
//                                NSInteger NowTableindex = [self.TableListArr indexOfObject:self.NowChapterDetailsModel.chapterid];
//                                [self.MainTableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:NowTableindex] atScrollPosition:UITableViewScrollPositionTop animated:NO];
//                                self.IsSYZCSH = 0;
//                            }else{
//                                NSInteger NowTableindex = [self.TableListArr indexOfObject:self.NowChapterDetailsModel.chapterid];
//                                [self.MainTableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:NowTableindex] atScrollPosition:UITableViewScrollPositionTop animated:NO];
//                            }
                        }
                    });
                    
                }
            }else{
                [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
            }
        }];
    }
}
// 预加载下一章
- (void)preloadingNext:(NSString *)Chapterid{
    if ([self.TableListArr containsObject:Chapterid]||[self.loadChapterIDsArr containsObject:Chapterid]) {
        
    }else{
        [self.loadChapterIDsArr addObject:Chapterid];
        [ZYHCharpterManager getCharpterWithBookId:self.BookMessageModel._id charpterId:Chapterid complete:^(BOOL success, BookChapterDetailsModel * _Nonnull model) {
            if (success) {
                NSDictionary * segmentationDic = [ZYHReadPageView ScrollTableWithModel:model bounds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, LL_ScreenHeight-kTopMargin-kBottomMargin)];
                if ([segmentationDic[@"Code"] intValue] == 200) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
                        [self.TableListArr addObject:Chapterid];
                        [self.TablechapterModelsListArr addObject:segmentationDic];
                        [self.loadChapterIDsArr removeObject:Chapterid];
                        if (model.isvip == YES) {
                            [self.VipChapterIDsArr addObject:Chapterid];
                        }
                        NSLog(@"下一章刷新reloadData");
                        [self.MainTableView reloadData];
                        
//                        NSInteger NowMindex = [self.TableListArr indexOfObject:self.NowChapterDetailsModel.chapterid];
//                        if (self.TableListArr.count>NowMindex) {
//                            if (self.IsXYZCSH == 1) {
//                                [self.MainTableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:NowMindex] atScrollPosition:UITableViewScrollPositionTop animated:NO];
//                                self.IsXYZCSH = 0;
//                            }else{
//
//                            }
//                        }
                    });
                }
            }else{
                [MBProgressHUD an_showMessage:@"打开书籍失败" toView:self.view];
            }
        }];
    }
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
    if ([self.delegate respondsToSelector:@selector(ScrollbuyBatchChapterClick)]) {
        [self.delegate ScrollbuyBatchChapterClick];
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

- (void)ReadViewScrollTableViewCellWithBtnTag:(NSInteger)tag WithAuto:(NSString *)Auto{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"您还未解锁章节，暂时无法阅读", nil) preferredStyle:UIAlertControllerStyleAlert];

        UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"立即解锁" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            NSMutableDictionary *params = [[NSMutableDictionary alloc]init];
            [params setValue:self.BookMessageModel._id forKey:@"_id"];
            NSString * SChapterid = self.TableListArr[tag];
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
                    [self CSHFF:@"No"];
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
        NSString * SChapterid = self.TableListArr[tag];
        NSInteger index = [self.charpterIDsArr indexOfObject:SChapterid];
        BookChapterDetailsModel *model1 = self.charpterDBs[index];
        [params setValue:[NSString stringWithFormat:@"%@",model1.chapterid] forKey:@"chapterid"];
        self.NowChapterDetailsModel = model1;
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools bookSubscribeWithUrl:@"book/subscribe/" withParams:params Success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            LSYSubscribeModel *model = [LSYSubscribeModel mj_objectWithKeyValues:json];
            if (model.success) {
                [self findUserFinance];
                [self CSHFF:@"No"];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
        }];
    }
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

- (void)changeVideoAd{
    NSString *myBlueColor = @"#FF544C";
    NSDictionary *styles = @{
        GADTNativeTemplateStyleKeyCallToActionFont : [UIFont systemFontOfSize:14.0],
        GADTNativeTemplateStyleKeyCallToActionFontColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyCallToActionBackgroundColor :
            [GADTTemplateView colorFromHexString:myBlueColor],
        GADTNativeTemplateStyleKeySecondaryFont : [UIFont systemFontOfSize:12.0],
        GADTNativeTemplateStyleKeySecondaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeySecondaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyPrimaryFont : [UIFont systemFontOfSize:16],
        GADTNativeTemplateStyleKeyPrimaryFontColor : HexStringColor(@"#212121"),
        GADTNativeTemplateStyleKeyPrimaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyTertiaryFont : [UIFont systemFontOfSize:12],
        GADTNativeTemplateStyleKeyTertiaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeyTertiaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyMainBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyCornerRadius : [NSNumber numberWithFloat:4.0],
    };

    _nativeAdView.styles = styles;

    [_nativeAdView addHorizontalConstraintsToSuperviewWidth];
    [_nativeAdView addVerticalCenterConstraintToSuperview];

    GADMultipleAdsAdLoaderOptions *multipleAdsOptions =
          [[GADMultipleAdsAdLoaderOptions alloc] init];
    multipleAdsOptions.numberOfAds = 5;

    self.adLoader = [[GADAdLoader alloc] initWithAdUnitID:@"ca-app-pub-2684829581045710/9702337534"
              rootViewController:self
                         adTypes:@[GADAdLoaderAdTypeNative]
                         options:@[multipleAdsOptions]];
    self.adLoader.delegate = self;
    [self.adLoader loadRequest:[GADRequest request]];
}

- (void)adLoader:(GADAdLoader *)adLoader
    didReceiveNativeAd:(GADNativeAd *)nativeAd {
    NSLog(@"请求广告成功");
    _GGJZCG = YES;
    _NowGAD = nativeAd;
    nativeAd.delegate = self;
    _nativeAdView.nativeAd = nativeAd;
    [_nativeAdView addHorizontalConstraintsToSuperviewWidth];
    [_nativeAdView addVerticalCenterConstraintToSuperview];

   // A native ad has loaded, and can be displayed.
}

//广告加载程序已完成广告加载，针对该请求不会报告任何其他广告或错误。
- (void)adLoaderDidFinishLoading:(GADAdLoader *) adLoader {
    NSLog(@"已完成广告加载");
  // The adLoader has finished loading ads, and a new request can be sent.
}

//无法加载广告时 尽量不要尝试使用 adLoader:didFailToReceiveAdWithError: 代理方法加载新广告。如果您实在是必须使用 adLoader:didFailToReceiveAdWithError: 加载广告，请限制广告加载的重试次数，以免在网络连接受限等情况下连续发生广告请求失败。
- (void)adLoader:(GADAdLoader *)adLoader didFailToReceiveAdWithError:(NSError *)error{
    NSLog(@"无法加载广告%@",error);
}


- (void)nativeAdDidRecordImpression:(GADNativeAd *)nativeAd {
  // The native ad was shown.
}

- (void)nativeAdDidRecordClick:(GADNativeAd *)nativeAd {
  // The native ad was clicked on.
}

- (void)nativeAdWillPresentScreen:(GADNativeAd *)nativeAd {
  // The native ad will present a full screen view.
}

- (void)nativeAdWillDismissScreen:(GADNativeAd *)nativeAd {
  // The native ad will dismiss a full screen view.
}

- (void)nativeAdDidDismissScreen:(GADNativeAd *)nativeAd {
  // The native ad did dismiss a full screen view.
}

- (void)nativeAdWillLeaveApplication:(GADNativeAd *)nativeAd {
  // The native ad will cause the application to become inactive and
  // open a new application.
}
- (void)dealloc
{

}

@end
