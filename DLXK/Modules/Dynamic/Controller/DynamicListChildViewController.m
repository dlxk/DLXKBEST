//
//  DynamicListChildViewController.m
//  DLXK
//
//  Created by dlxk on 2022/6/16.
//

#import "DynamicListChildViewController.h"

#import "DynamicTableViewCell.h"
#import "DynamicDetailsViewController.h"
#import "ReleaseTheDynamicViewController.h"

#define WEAKSELF typeof(self) __weak weakSelf = self
#define STRONGSELF typeof(weakSelf) __strong strongSelf = weakSelf
@interface DynamicListChildViewController ()<UITableViewDelegate,UITableViewDataSource,DynamicTableViewCellDelegate>

@property (nonatomic, strong) UITableView *DynamicTableView;
@property (nonatomic, strong) NSMutableArray *DynamicDataArr;
@property (nonatomic, strong) NSMutableArray *DynamicDicDataArr;
@property (nonatomic, assign) NSInteger DynamicTablePage;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIView *bottomView;

@property (nonatomic, strong) DynamicModel *SelectModel;
@property (nonatomic, copy) NSDictionary *SelectDic;

@end

@implementation DynamicListChildViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.DynamicDicDataArr = [[NSMutableArray alloc]init];
    
    [self buildUI];

    [self loadUserInformationData];
    // Do any additional setup after loading the view.
}

- (void)buildUI{
    self.DynamicTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight - kTabBarHeight-1) style:UITableViewStylePlain];
    self.DynamicTableView.delegate = self;
    self.DynamicTableView.dataSource = self;
    self.DynamicTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.DynamicTableView.backgroundColor = HexStringColor(@"#F9F9F9");
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.DynamicTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    if (@available(iOS 15.0, *)) {
        _DynamicTableView.sectionHeaderTopPadding = 0;
    }
    [self.view addSubview:self.DynamicTableView];

    _DynamicTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.DynamicTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.DynamicTableView.mj_footer resetNoMoreData];
        }
        [self loadUserInformationData];
    }];
    _DynamicTableView.mj_footer = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
        [self loadMoreData];
    }];
//    MJRefreshAutoNormalFooter *footer = [[MJRefreshAutoNormalFooter alloc] init];
//    footer.triggerAutomaticallyRefreshPercent = -20;
//    [footer setRefreshingBlock:^{
//        [self loadMoreData];
//    }];
//    _DynamicTableView.mj_footer = footer;

    if (@available(iOS 11.0, *)) {
        self.DynamicTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    [self.DynamicTableView registerNib:[UINib nibWithNibName:NSStringFromClass([DynamicTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([DynamicTableViewCell class])];

    // 1.调整(iOS7以上)表格分隔线边距
    if ([self.DynamicTableView respondsToSelector:@selector(setSeparatorInset:)]) {
        self.DynamicTableView.separatorInset = UIEdgeInsetsZero;
    }
    // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
    if ([self.DynamicTableView respondsToSelector:@selector(setLayoutMargins:)]) {
        self.DynamicTableView.layoutMargins = UIEdgeInsetsZero;
    }
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([cell respondsToSelector:@selector(setLayoutMargins:)]) {
        [cell setLayoutMargins:UIEdgeInsetsZero];
    }
}

- (void)loadUserInformationData{
    
    if ([self.DynamicType isEqualToString:@"0"]) {
        [[NSNotificationCenter defaultCenter] postNotificationName:@"DynamicMainUpdate" object:nil];
    }
    _DynamicTablePage = 1;
    //获取动态
    [HttpTools DynamicFlowV2WithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_DynamicTablePage],@"tid":self.DynamicType} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.DynamicTableView.mj_header isRefreshing]) {
            [self.DynamicTableView.mj_header endRefreshing];
        }
        DynamicListModel *model = [DynamicListModel mj_objectWithKeyValues:json];
        if (model.success) {
            self.DynamicDataArr = [[NSMutableArray alloc]init];
            self.DynamicDicDataArr = [[NSMutableArray alloc]init];
            
            NSArray * flowArr = json[@"flow"];
            for (int i = 0; i<flowArr.count; i++) {
                NSDictionary * dic = flowArr[i];
                DynamicModel * DyM = [DynamicModel mj_objectWithKeyValues:dic];
                
                //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"  92=72+14+6
                if (DyM.type == 0) {
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        
                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }else if (DyM.type == 1) {
                    
                }else if (DyM.type == 2) {
                    
                }else if (DyM.type == 5) {
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSTextCheckingResult *Uidch = UidMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                                NSDictionary * TD =@{@"UserId":UidStr,
                                                     @"UserName":NameStr,
                                                     @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                                [TiHuanArr addObject:TD];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }else if (DyM.type == 6){
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSTextCheckingResult *Uidch = UidMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                                NSDictionary * TD =@{@"UserId":UidStr,
                                                     @"UserName":NameStr,
                                                     @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                                [TiHuanArr addObject:TD];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }else{
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSTextCheckingResult *Uidch = UidMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                                NSDictionary * TD =@{@"UserId":UidStr,
                                                     @"UserName":NameStr,
                                                     @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                                [TiHuanArr addObject:TD];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }
                
                [self.DynamicDicDataArr addObject:dic];
                [self.DynamicDataArr addObject:DyM];
            }
            
            [self.DynamicTableView reloadData];
            if (model.flow.count>0) {
                self.DynamicTablePage += 1;
            }else{
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            }
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        if ([self.DynamicTableView.mj_header isRefreshing]) {
            [self.DynamicTableView.mj_header endRefreshing];
        }
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

- (void)loadMoreData {
    //获取动态
    [HttpTools DynamicFlowV2WithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_DynamicTablePage],@"tid":self.DynamicType} success:^(id  _Nonnull json) {
        DynamicListModel *model = [DynamicListModel mj_objectWithKeyValues:json];
        if (model.success) {

            NSArray * flowArr = json[@"flow"];
            for (int i = 0; i<flowArr.count; i++) {
                NSDictionary * dic = flowArr[i];
                DynamicModel * DyM = [DynamicModel mj_objectWithKeyValues:dic];
                
                //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"  92=72+14+6
                if (DyM.type == 0) {
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSTextCheckingResult *Uidch = UidMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                                NSDictionary * TD =@{@"UserId":UidStr,
                                                     @"UserName":NameStr,
                                                     @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                                [TiHuanArr addObject:TD];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }else if (DyM.type == 1) {
                    
                }else if (DyM.type == 2) {
                    
                }else if (DyM.type == 5) {
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSTextCheckingResult *Uidch = UidMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                                NSDictionary * TD =@{@"UserId":UidStr,
                                                     @"UserName":NameStr,
                                                     @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                                [TiHuanArr addObject:TD];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }else if (DyM.type == 6){
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSTextCheckingResult *Uidch = UidMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                                NSDictionary * TD =@{@"UserId":UidStr,
                                                     @"UserName":NameStr,
                                                     @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                                [TiHuanArr addObject:TD];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }else{
                    UILabel * SizeLab = [[UILabel alloc]init];
                    SizeLab.font = kFont(16);
                    SizeLab.numberOfLines = 0;
                    SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
                    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
                    paragraphStyle.lineSpacing = 8;
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",dic[@"content"]];
                    if (ShowC.length > 0) {
                        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        NSString *TiHuanWanStr = ShowC;
                        NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSTextCheckingResult *Uidch = UidMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                                NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                                NSDictionary * TD =@{@"UserId":UidStr,
                                                     @"UserName":NameStr,
                                                     @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                                [TiHuanArr addObject:TD];
                            }
                        }
                        NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                        NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                        for (NSTextCheckingResult *match in TopicMas)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            
                            NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                            NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                            
                            NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                            if (NameMa.count > 0&&UidMa.count > 0) {
                                NSTextCheckingResult *Namech = NameMa[0];
                                NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                            }
                        }
                        
                        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                        SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                        SizeLab.attributedText = Fatt;
                        [SizeLab sizeToFit];
                        DyM.ZDYcontentH = SizeLab.ZH_size.height;

                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }else{
                            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                        }
                        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                        DyM.cinfo.contentAttributedStr = Fatt;
                    } else {
                        DyM.ZDYcontentH = 22;
                    }
                }
                
                [self.DynamicDicDataArr addObject:dic];
                [self.DynamicDataArr addObject:DyM];
            }
            
            [self.DynamicTableView reloadData];
            
            if (model.flow.count == 0) {
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.DynamicTablePage += 1;
                !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
            }
        } else {
            !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
    }];
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.DynamicDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    DynamicTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([DynamicTableViewCell class])];
    DynamicModel *model = self.DynamicDataArr[indexPath.row];
    cell.RightBtnType = @"KBR";
    NSDictionary *dic = self.DynamicDicDataArr[indexPath.row];
    cell.CellDYDic = dic;
    cell.model = model;
    cell.delegate = self;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"  92=72+14+6
    DynamicModel *model = self.DynamicDataArr[indexPath.row];
    NSDictionary *dic = self.DynamicDicDataArr[indexPath.row];
    if (model.type == 0) {
        return 92+model.ZDYcontentH+41;
    }else if (model.type == 1) {
        return 92+model.cinfo.contentH+89+41;
    }else if (model.type == 2) {
        return 210+41;
    }else if (model.type == 5) {
        NSArray * PicArr = dic[@"cinfo"];
        CGFloat rowHeight = 0;
        if (PicArr.count>3) {
            rowHeight = (LL_ScreenWidth/3.0-20)*2+14;
        }else{
            rowHeight = (LL_ScreenWidth/3.0-20);
        }
        return 92+model.ZDYcontentH+41+rowHeight;
    }else if (model.type == 6){//89=75+14
        NSArray * binfo6Arr = dic[@"binfo6"];
        if (binfo6Arr.count==1) {
            return 92+model.ZDYcontentH+89+41;
        } else {//89=75+14 多本就是158=144+14
            return 92+model.ZDYcontentH+158+41;
        }
    }else{
        NSDictionary *Cindit = dic[@"cinfo"];
        if ([Cindit[@"type"] intValue] == 0) {
            return 92+model.ZDYcontentH+41;
        }else if ([Cindit[@"type"] intValue] == 5){//转发的图片
            NSArray * PicArr = Cindit[@"cinfo"];
            CGFloat rowHeight = 0;
            if (PicArr.count>3) {
                rowHeight = (LL_ScreenWidth/3.0-20)*2+14;
            }else{
                rowHeight = (LL_ScreenWidth/3.0-20);
            }
            return 92+model.ZDYcontentH+41+rowHeight;
        }else{
            return 92+model.ZDYcontentH+89+41;
        }
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    DynamicDetailsViewController *listVc = [[DynamicDetailsViewController alloc] init];
    DynamicModel *model = self.DynamicDataArr[indexPath.row];
    NSDictionary *dic = self.DynamicDicDataArr[indexPath.row];
    listVc.SelectModel = model;
    listVc.SelectDic = dic;
    [self.navigationController pushViewController:listVc animated:YES];
}

- (void)CellClickBtnType:(NSString *)BtnType WithCellmodel:(DynamicModel *)model WithCellDic:(NSDictionary *)dic{
    self.SelectModel = model;
    if ([BtnType isEqualToString:@"SC"]) {
        
    }else if ([BtnType isEqualToString:@"JB"]) {
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.bottomView];

        [UIView animateWithDuration:0.3 animations:^{
            self.bottomView.frame = CGRectMake(0, screenHeight -205, screenWidth, 226);
        } completion:^(BOOL finished) {
            
        }];
    }else if ([BtnType isEqualToString:@"PL"]) {
        DynamicDetailsViewController *listVc = [[DynamicDetailsViewController alloc] init];
        listVc.SelectModel = model;
        listVc.SelectDic = dic;
        [self.navigationController pushViewController:listVc animated:YES];
    }else if ([BtnType isEqualToString:@"FX"]) {
        ReleaseTheDynamicViewController *VC = [[ReleaseTheDynamicViewController alloc]init];
        VC.ZFJRStr = @"Yes";
        VC.SelectModel = model;
        VC.SelectDic = dic;
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }else{
        
    }
}

- (NSMutableArray *)DynamicDataArr {
    if (!_DynamicDataArr) {
        _DynamicDataArr = [NSMutableArray array];
    }
    return _DynamicDataArr;
}

#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    [UIView animateWithDuration:0.3 animations:^{
        self.bottomView.frame = CGRectMake(0, screenHeight, screenWidth, 205);

    } completion:^(BOOL finished) {
        [self.maskBtn removeFromSuperview];
    }];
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

#pragma mark -

- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, 205)];
        _bottomView.backgroundColor = [UIColor whiteColor];
        _bottomView.layer.cornerRadius = 12;
        _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
        _bottomView.layer.shadowOffset = CGSizeMake(0,-3);
        _bottomView.layer.shadowRadius = 12;
        _bottomView.layer.shadowOpacity = 1;
        
        UIImageView * PBimgV = [[UIImageView alloc]init];
        PBimgV.frame = CGRectMake(18, 18, 25, 25);
        PBimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewPB"];
        [_bottomView addSubview:PBimgV];
        
        UILabel *PBLab = [[UILabel alloc]init];
        PBLab.frame = CGRectMake(61, 18, 300, 25);
        PBLab.textColor = HexStringColor(@"#212121");
        PBLab.font = kFont(18);
        PBLab.text = Localized(@"屏蔽", nil);
        [_bottomView addSubview:PBLab];
        
        UIView * PBLview = [[UIView alloc]init];
        PBLview.frame = CGRectMake(0, 61, LL_ScreenWidth, 1);
        PBLview.backgroundColor = HexStringColor(@"#F7F7F7");
        [_bottomView addSubview:PBLview];
        
        UIImageView * TSimgV = [[UIImageView alloc]init];
        TSimgV.frame = CGRectMake(18, 79, 25, 25);
        TSimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewTS"];
        [_bottomView addSubview:TSimgV];
        
        UILabel *TSLab = [[UILabel alloc]init];
        TSLab.frame = CGRectMake(61, 79, 300, 25);
        TSLab.textColor = HexStringColor(@"#212121");
        TSLab.font = kFont(18);
        TSLab.text = Localized(@"投诉", nil);
        [_bottomView addSubview:TSLab];
        
        UIView * TSLview = [[UIView alloc]init];
        TSLview.frame = CGRectMake(0, 122, LL_ScreenWidth, 1);
        TSLview.backgroundColor = HexStringColor(@"#F7F7F7");
        [_bottomView addSubview:TSLview];
        
        UIButton *PBBtn = [[UIButton alloc]init];
        PBBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, 61);
        [PBBtn addTarget:self action:@selector(ClickPB) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:PBBtn];
        
        UIButton *TSBtn = [[UIButton alloc]init];
        TSBtn.frame = CGRectMake(0, 61, LL_ScreenWidth, 61);
        [TSBtn addTarget:self action:@selector(ClickTS) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:TSBtn];
        
        UIButton *CloseBtn = [[UIButton alloc]init];
        CloseBtn.frame = CGRectMake(18, 130, LL_ScreenWidth-36, 45);
        [CloseBtn setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateNormal];
        [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        CloseBtn.layer.cornerRadius = 22.5;
        CloseBtn.layer.masksToBounds = YES;
        [CloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:CloseBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _bottomView.backgroundColor = HexStringColor(@"#1F1F1F");
            _bottomView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.0300].CGColor;
            PBLview.backgroundColor = [UIColor clearColor];
            TSLview.backgroundColor = [UIColor clearColor];
            PBLab.textColor = HexStringColor(@"#FFFFFF");
            TSLab.textColor = HexStringColor(@"#FFFFFF");
            CloseBtn.backgroundColor = HexStringColor(@"#2E2F30");
            [CloseBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            TSimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewTS_night"];
            PBimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewPB_night"];
            PBimgV.frame = CGRectMake(18, 18+4.5, 16, 16);
            TSimgV.frame = CGRectMake(18, 79+4.5, 16, 16);
            PBLab.frame = CGRectMake(18+8+16, 18, 300, 25);
            TSLab.frame = CGRectMake(18+8+16, 79, 300, 25);
        }else{
            _bottomView.backgroundColor = [UIColor whiteColor];
            _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
            PBLview.backgroundColor = HexStringColor(@"#F7F7F7");
            TSLview.backgroundColor = HexStringColor(@"#F7F7F7");
            PBLab.textColor = HexStringColor(@"#212121");
            TSLab.textColor = HexStringColor(@"#212121");
            CloseBtn.backgroundColor = [UIColor clearColor];
            [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
            TSimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewTS"];
            PBimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewPB"];
            PBimgV.frame = CGRectMake(18, 18, 25, 25);
            TSimgV.frame = CGRectMake(18, 79, 25, 25);
        }
    }
    return _bottomView;
}

- (void)ClickPB{
    [self maskBtnDidClick];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools DynamicFlowAddblacklistWithParams:@{@"did":[NSString stringWithFormat:@"%ld",(long)self.SelectModel.uinfo._id]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:nil];
            
            if ([self.DynamicDataArr containsObject:self.SelectModel]) {
                [self.DynamicDicDataArr removeObjectAtIndex:[self.DynamicDataArr indexOfObject:self.SelectModel]];
                [self.DynamicDataArr removeObject:self.SelectModel];
                
                [self.DynamicTableView reloadData];
            }else{
                [self loadUserInformationData];
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
    }];
}

- (void)ClickTS{
    [self maskBtnDidClick];
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"是否投诉此条动态", nil) preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        
    }];
    [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

    UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools DynamicFlowAddblacklistWithParams:@{@"did":[NSString stringWithFormat:@"%ld",(long)self.SelectModel.uinfo._id]} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:Localized(@"投诉成功，感谢您的反馈", nil) toView:nil];
                if ([self.DynamicDataArr containsObject:self.SelectModel]) {
                    [self.DynamicDicDataArr removeObjectAtIndex:[self.DynamicDataArr indexOfObject:self.SelectModel]];
                    [self.DynamicDataArr removeObject:self.SelectModel];
                    [self.DynamicTableView reloadData];
                }else{
                    [self loadUserInformationData];
                }
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }];
    [alertController addAction:ok];
    [alertController addAction:cancel];
    [self presentViewController:alertController animated:YES completion:nil];
}


- (UIView *)listView
{
    return self.view;
}

@end
