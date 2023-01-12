//
//  ZYHReadBookContentViewController.m
//  DLXK
//
//  Created by dlxk on 2021/6/10.
//

#import "ZYHReadBookContentViewController.h"
#import "ZYHMenuView.h"
#import "ZYHReadPageView.h"
#import "ZYHBatteryView.h"
#import <CoreText/CoreText.h>
#import "KVOController.h"
#import "UIImage+ImageScale.h"
#import "UIImage+GIF.h"
#import "BookReadRecordDBRLMObject.h"
//@interface RDReadView : UIView
//@property (nonatomic,strong) NSAttributedString *attributeString;
//@end
//
//@implementation RDReadView
//
//-(void)setAttributeString:(NSAttributedString *)attributeString
//{
//    _attributeString = attributeString;
//    [self setNeedsDisplay];
//}
//
//-(void)drawRect:(CGRect)rect
//{
//    CTFramesetterRef frameSetter = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef) self.attributeString);
//    CGContextRef ctx = UIGraphicsGetCurrentContext();
//    CGContextSetTextMatrix(ctx, CGAffineTransformIdentity);
//    CGContextTranslateCTM(ctx, 0, self.bounds.size.height);
//    CGContextScaleCTM(ctx, 1.0, -1.0);
//    CGPathRef pathRef = CGPathCreateWithRect(self.bounds, NULL);
//    CTFrameRef frameRef = CTFramesetterCreateFrame(frameSetter, CFRangeMake(0, 0), pathRef, NULL);
//    CTFrameDraw(frameRef, ctx);
//
//    CFRelease(frameRef);
//    CGPathRelease(pathRef);
//    CFRelease(frameSetter);
//}
//
//@end


@interface RDReadProxy : NSProxy
@property (nonatomic, weak) id obj;
@end

@implementation RDReadProxy
- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
    NSMethodSignature *sig;
    sig = [self.obj methodSignatureForSelector:aSelector];
    return sig;
}

- (void)forwardInvocation:(NSInvocation *)invocation {
    [invocation invokeWithTarget:self.obj];
}
@end

@interface ZYHReadBookContentViewController ()<LSYReadViewControllerDelegate>
@property (nonatomic,strong) UIImageView *backImageView;
@property (nonatomic,strong) UILabel *charpterLabel;
@property (nonatomic,strong) UIButton *TopLeftBackBtn;

@property (nonatomic,strong) UIImageView *TopRightImageView;
@property (nonatomic,strong) UILabel *PLNumberLabel;
@property (nonatomic,strong) UIButton *TopRightBackBtn;

@property (nonatomic,strong) ZYHReadPageView *readView;

@property (nonatomic,strong) UILabel *progressLabel;
@property (nonatomic,strong) UILabel *PageAndAllPageLabel;

//@property (nonatomic,strong) ZYHBatteryView *battery;//电池
//@property (nonatomic,strong) UILabel *timeLabel;
@property (nonatomic,strong) UIImageView *backgroundImageView;
@property (nonatomic,strong) UIImageView *coverBackgroundImageVIew;


@property (nonatomic, strong) RDReadProxy *proxy;
@property (nonatomic, strong) NSTimer *timer;

@property (nonatomic, assign) BOOL is12Hour;

@property (nonatomic,assign) NSInteger page;//page 当前页数
@property (nonatomic,assign) NSInteger charpterIndex;//chaprterIndex 当前章节数

@property (nonatomic,strong) NSAttributedString *content;//content 内容
@property (nonatomic,strong) NSString *charpter;//charpter 章节名称
@property (nonatomic,assign) NSInteger totalPage;//totalPage 章节总页数
@property (nonatomic,assign) NSInteger totalCharpter;//totalCharpter 总章节数

@property (nonatomic,strong) UIView *SubscribeView;//订阅
@property (nonatomic,strong) UIView *SubBGView;
@property(nonatomic,strong)UILabel *myBalanceLabel;
@property(nonatomic,strong)UIButton *gotoChargeBtn;
@property(nonatomic,strong)UIButton *buyCurrentChapterBtn;
@property (nonatomic,strong) UILabel *PLDYLab;
@property(nonatomic,strong)UIButton *buyBatchChapterBtn;
@property (nonatomic,strong) UILabel *BuyproLabel;
@property (nonatomic,strong) UILabel *BuypagLabel;
@property (nonatomic,strong) UIButton *autoBuyCheckBtn;
@property (nonatomic,strong) UIImageView *autoImgV;
@property (nonatomic,strong) UILabel *autoLabel;

@property (nonatomic,strong) UIView *AuthorHasSomethingToSayView;//带标题和折角的作者有话说
@property(nonatomic,strong)UIImageView *SayViewLeftImgView;
@property(nonatomic,strong)UIImageView *SayViewRightImgView;
@property(nonatomic,strong)UIImageView *AuthorHeadImgView;
@property(nonatomic,strong)UILabel *AuthorNameLabel;
@property(nonatomic,strong)UILabel *AuthorSayFirstPageLabel;
@property(nonatomic,strong) UIView *AFLineView;
@property(nonatomic,strong) UILabel *AHSTSFirstBZPLLabel;//
@property(nonatomic,strong) UILabel *AHSTSFirstBZPLNumberLabel;
@property(nonatomic,strong) UIImageView *AHSTSFirstBZPLRightImgV;
@property(nonatomic,strong) UIButton *AHSTSFirstBZPLRightBtn;

@property (nonatomic,strong) UIView *AuthorHasSomethingToSayContentView;//正文作者有话说
@property(nonatomic,strong) UILabel *AuthorSayLastPageLabel;
@property(nonatomic,strong) UIView *ALLineView;
@property(nonatomic,strong) UILabel *AHSTSBZPLLabel;//
@property(nonatomic,strong) UILabel *AHSTSBZPLNumberLabel;
@property(nonatomic,strong) UIImageView *AHSTSBZPLRightImgV;
@property(nonatomic,strong) UIButton *AHSTSBZPLRightBtn;

@property (nonatomic,strong) UIView *ThisChapterReviewsView;//本章评论
@property(nonatomic,strong) UILabel *ThisChapterBZPLLAb;
@property(nonatomic,strong) UILabel *ReviewsNumberLabel;
@property(nonatomic,strong) UIButton *ThisChapterBZPLRightBtn;

@property (nonatomic,copy) NSArray *HuiHuaMsgArr;

@property (nonatomic,strong) NSMutableArray *HuiHuaDMArr;
@property (nonatomic,strong) NSMutableArray *HuiHuaDBtnArr;

@property (nonatomic, strong) UIView *PopTanChuView;
@property (nonatomic, strong) UIImageView *PopTanChuJTImgView;
@property (nonatomic,copy) NSString *PopTanChuDid;
@end

@implementation ZYHReadBookContentViewController

- (instancetype)init {
    self = [super init];
    if (self){
        self.proxy = [RDReadProxy alloc];
        self.proxy.obj = self;
//        self.is12Hour = [self is12HourFormat];
//        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didChangeBatteryLevel:) name:UIDeviceBatteryLevelDidChangeNotification object:nil];
//        self.timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self.proxy selector:@selector(setTimer) userInfo:nil repeats:YES];

    }
    return self;
}

- (void)setCharpterModel:(BookChapterDetailsModel *)charpterModel{
    _charpterModel = charpterModel;
    if (_charpterModel.isvip == YES) {
        [self.backgroundImageView addSubview:self.SubscribeView];
        self.SubscribeView.frame = CGRectMake(0, LL_ScreenHeight-215, LL_ScreenWidth, 215);
        self.SubscribeView.hidden = NO;
        self.progressLabel.hidden = YES;
        self.PageAndAllPageLabel.hidden = YES;
        self.AuthorHasSomethingToSayView.hidden = YES;
        self.AuthorHasSomethingToSayContentView.hidden = YES;
        self.ThisChapterReviewsView.hidden = YES;
        [self refreshView];
        if (self.content.length>60) {
            NSAttributedString * Mecot = [self.content attributedSubstringFromRange:NSMakeRange(0, 60)];
            NSAttributedString * MWMecot = [self.content attributedSubstringFromRange:NSMakeRange(self.content.length-3, 3)];
            NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:Mecot];
            [attributeString appendAttributedString:MWMecot];
            self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
            self.readView.attributeString = attributeString;
            self.content = attributeString.copy;
        }
    }else{
        self.SubscribeView.hidden = YES;
        if ([_charpterModel.type isEqualToString:@"1"]) {
            self.ThisChapterReviewsView.hidden = YES;
        }
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.HuiHuaDBtnArr = [[NSMutableArray alloc]init];
    self.HuiHuaDMArr = [[NSMutableArray alloc]init];

    [self.view addSubview:self.backgroundImageView];
    
    [self.backgroundImageView addSubview:self.backImageView];
    [self.backgroundImageView addSubview:self.charpterLabel];
    
//    [self.backgroundImageView addSubview:self.TopRightImageView];
//    [self.backgroundImageView addSubview:self.PLNumberLabel];
    
    [self.backgroundImageView addSubview:self.progressLabel];
    [self.backgroundImageView addSubview:self.PageAndAllPageLabel];
    
    [self.backgroundImageView addSubview:self.readView];
    [self.backgroundImageView addSubview:self.coverBackgroundImageVIew];
    
    [self.backgroundImageView addSubview:self.TopLeftBackBtn];
    
    self.backgroundImageView.userInteractionEnabled = YES;
    
    [self.backgroundImageView addSubview:self.SubscribeView];
    self.SubscribeView.hidden = YES;
    
//    [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
//    self.ThisChapterBZPLRightBtn.frame = CGRectMake(0, 0, 1, 1);

    //主题背景
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"theme" options:NSKeyValueObservingOptionNew block:^(ZYHReadBookContentViewController *  _Nullable observer, ZYHReadConfigManager *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;
        observer.coverBackgroundImageVIew.image = object.backgroundImg;
        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:observer.content];
        [attributeString addAttribute:NSForegroundColorAttributeName value:object.fontColor range:NSMakeRange(0, attributeString.length)];
        observer.readView.attributeString = attributeString;
        observer.content = attributeString.copy;
        observer.progressLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PLNumberLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PageAndAllPageLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        
        observer.buyCurrentChapterBtn.backgroundColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
        observer.buyBatchChapterBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor.CGColor;

        observer.PLDYLab.textColor =[ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
        observer.autoLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.BuyproLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.BuypagLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            observer.SubBGView.alpha = 0.35;
            observer.SubBGView.backgroundColor = HexStringColor(@"#3A3A3A");
        }else{
            observer.SubBGView.alpha = 0.7;
            observer.SubBGView.backgroundColor = [UIColor whiteColor];
        }
        
//        NSMutableAttributedString *charpterContent = [[NSMutableAttributedString alloc] initWithAttributedString:observer.charpterContent];
//        [charpterContent addAttribute:NSForegroundColorAttributeName value:object.fontColor range:NSMakeRange(0, charpterContent.length)];
//        observer.charpterContent = charpterContent.copy;
        
        if (observer.SayViewRightImgView.ZH_top != 0) {
            [observer ShowZZYHSBGFrameWithY:observer.SayViewLeftImgView.ZH_top];
        }
        [observer StartHuiHuaDuanPing];
        [observer refreshView];
    }];
    //OpenDarkstyle
    [self.KVOController observe:[ZYHReadConfigManager sharedInstance] keyPath:@"OpenDarkstyle" options:NSKeyValueObservingOptionNew block:^(ZYHReadBookContentViewController *  _Nullable observer, ZYHReadConfigManager *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        observer.backgroundImageView.image = object.backgroundImg;
        observer.coverBackgroundImageVIew.image = object.backgroundImg;
        
        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:observer.content];
        [attributeString addAttribute:NSForegroundColorAttributeName value:object.fontColor range:NSMakeRange(0, attributeString.length)];
        observer.readView.attributeString = attributeString;
        
        [observer setCharpter:observer.charpter BookMessageModel:observer.SonBookMessageModel page:observer.page totalPage:observer.totalPage charpterIndex:observer.charpterIndex totalCharpter:observer.totalCharpter charpterDic:observer.charpterDic BookChapterModel:observer.charpterModel];
                
        observer.content = attributeString.copy;
        observer.progressLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.charpterLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PLNumberLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.PageAndAllPageLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            observer.AuthorNameLabel.textColor = UIColorFromRGB(0xFFFFFF);
            observer.AuthorSayFirstPageLabel.textColor = UIColorFromRGB(0xFFFFFF);
            observer.AHSTSFirstBZPLLabel.textColor = HexStringColor(@"#FFFFFF");
            observer.AHSTSFirstBZPLNumberLabel.textColor = HexStringColor(@"#888888");
            observer.AuthorSayLastPageLabel.textColor = HexStringColor(@"#FFFFFF");
            observer.AHSTSBZPLLabel.textColor = HexStringColor(@"#FFFFFF");
            observer.AHSTSBZPLNumberLabel.textColor = HexStringColor(@"#888888");
            observer.ThisChapterReviewsView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.03];
            observer.ThisChapterBZPLLAb.textColor = UIColorFromRGB(0xFFFFFF);
            [observer.buyCurrentChapterBtn setTitleColor:HexStringColor(@"#333333") forState:0];
        }else{
            observer.AuthorSayLastPageLabel.textColor = HexStringColor(@"#27231B");
            observer.AHSTSBZPLLabel.textColor = HexStringColor(@"#27231B");
            observer.AHSTSBZPLNumberLabel.textColor = HexStringColor(@"#888888");
            observer.AuthorNameLabel.textColor = HexStringColor(@"#27231B");
            observer.AuthorSayFirstPageLabel.textColor = HexStringColor(@"#27231B");
            observer.AHSTSFirstBZPLLabel.textColor = HexStringColor(@"#27231B");
            observer.AHSTSFirstBZPLNumberLabel.textColor = HexStringColor(@"#888888");
            observer.ThisChapterReviewsView.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.03];
            observer.ThisChapterBZPLLAb.textColor = UIColorFromRGB(0x27231B);
            [observer.buyCurrentChapterBtn setTitleColor:[UIColor whiteColor] forState:0];
        }
        
        observer.buyCurrentChapterBtn.backgroundColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
        observer.buyBatchChapterBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor.CGColor;
        observer.PLDYLab.textColor =[ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
        observer.autoLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.BuyproLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        observer.BuypagLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            observer.SubBGView.alpha = 0.35;
            observer.SubBGView.backgroundColor = HexStringColor(@"#3A3A3A");
        }else{
            observer.SubBGView.alpha = 0.7;
            observer.SubBGView.backgroundColor = [UIColor whiteColor];
        }
        
        //        NSMutableAttributedString *charpterContent = [[NSMutableAttributedString alloc] initWithAttributedString:observer.charpterContent];
        //        [charpterContent addAttribute:NSForegroundColorAttributeName value:object.fontColor range:NSMakeRange(0, charpterContent.length)];
        //        observer.charpterContent = charpterContent.copy;
        
        if (observer.SayViewRightImgView.ZH_top != 0) {
            [observer ShowZZYHSBGFrameWithY:observer.SayViewLeftImgView.ZH_top];
        }
        [observer StartHuiHuaDuanPing];
        [observer refreshView];
    }];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
    [self.view addGestureRecognizer:tap];
    
    
    ZYHPageType pageType = [ZYHReadConfigManager sharedInstance].pageType;
    if (pageType == ZYHNoneTypePage) {
        UIPanGestureRecognizer *ges = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
        [self.view addGestureRecognizer:ges];
    }
}

- (void)UpdetaDuanDic:(NSDictionary *)Dic{
    self.DuanMegDic = Dic;
    [self StartHuiHuaDuanPing];
}

- (void)StartHuiHuaDuanPing{
    if ([ZYHReadConfigManager sharedInstance].OpenDuanPing == YES) {
        return;
    }
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        return;
    }
    if (self.HuiHuaDBtnArr.count>0) {
        //画过了
        for (int i = 0; i<self.HuiHuaDBtnArr.count; i++) {
            UIButton * btn = self.HuiHuaDBtnArr[i];
            [btn removeFromSuperview];
        }
        self.HuiHuaDBtnArr = [[NSMutableArray alloc]init];
        self.HuiHuaDMArr = [[NSMutableArray alloc]init];
    }else{
//        if (([[NSString stringWithFormat:@"%@",self.DuanMegDic[@"Cid"]] isEqualToString:[NSString stringWithFormat:@"%@",self.charpterModel.chapterid]])) {
            
//        }
        self.HuiHuaDBtnArr = [[NSMutableArray alloc]init];
        self.HuiHuaDMArr = [[NSMutableArray alloc]init];
    }
    
    if (self.HuiHuaMsgArr.count>0) {
        NSArray * DataArr = self.DuanMegDic[@"DataArr"];
        for (int i= 0; i<self.HuiHuaMsgArr.count; i++) {
            NSDictionary * hhdic = self.HuiHuaMsgArr[i];
            NSString * hhdid = [NSString stringWithFormat:@"%@",hhdic[@"DuanId"]];
            NSMutableDictionary * Ndic = [[NSMutableDictionary alloc]initWithDictionary:hhdic];
            [DataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
                NSString * comment = [NSString stringWithFormat:@"%@",obj[@"comment"]];
                NSString * voice = [NSString stringWithFormat:@"%@",obj[@"voice"]];
                if ([hhdid isEqualToString:did]) {
                    if ([comment intValue]+[voice intValue]>0) {
                        [Ndic setValue:comment forKey:@"comment"];
                        [Ndic setValue:voice forKey:@"voice"];
                        [self.HuiHuaDMArr addObject:Ndic];
                    }
                    *stop = YES;
                }
            }];
        }
        [self HuiHuaDuanPingWithArr];
    }
}
//DuanContent = "\U201c\U7830\Uff01\U201d";
//DuanEndFXSucces = Yes;
//DuanEndWidth = "64.200000";
//DuanEndY = "580.200000";
//DuanId = 1;
//DuanRangeLength = 4;
//DuanStartRange = 10;
//comment = 1;
//voice = 0;
- (void)HuiHuaDuanPingWithArr{
    for (int i= 0; i<self.HuiHuaDMArr.count; i++) {
        NSDictionary * hhdic = self.HuiHuaDMArr[i];
        UIButton * Btn = [[UIButton alloc]init];
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHWhiteTheme) {
            [Btn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLQP_White"] forState:UIControlStateNormal];
            [Btn setTitleColor:HexStringColor(@"#D5D2D2") forState:UIControlStateNormal];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBrownTheme) {
            [Btn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLQP_Yellow"] forState:UIControlStateNormal];
            [Btn setTitleColor:HexStringColor(@"#E4CC9B") forState:UIControlStateNormal];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHYellowTheme) {
            [Btn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLQP_Yellow"] forState:UIControlStateNormal];
            [Btn setTitleColor:HexStringColor(@"#E4CC9B") forState:UIControlStateNormal];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHBlueTheme) {
            [Btn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLQP_Blue"] forState:UIControlStateNormal];
            [Btn setTitleColor:HexStringColor(@"#A4C09E") forState:UIControlStateNormal];
        }else if ([ZYHReadConfigManager sharedInstance].theme == ZYHGreenTheme) {
            [Btn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLQP_Green"] forState:UIControlStateNormal];
            [Btn setTitleColor:HexStringColor(@"#AFBECF") forState:UIControlStateNormal];
        }else {
            [Btn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLQP_Red"] forState:UIControlStateNormal];
            [Btn setTitleColor:HexStringColor(@"#D4B9BB") forState:UIControlStateNormal];
        }
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [Btn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLQP_Night"] forState:UIControlStateNormal];
            [Btn setTitleColor:HexStringColor(@"#4D4D4D") forState:UIControlStateNormal];
        }
        
        if ([[NSString stringWithFormat:@"%@",hhdic[@"DuanEndFXSucces"]] isEqualToString:@"Yes"]) {
            Btn.frame = CGRectMake(21+[hhdic[@"DuanEndWidth"] doubleValue]+[hhdic[@"DuanEndX"] doubleValue], LL_ScreenHeight-44-[hhdic[@"DuanEndY"] doubleValue]-18-([hhdic[@"DuanEndHeight"] doubleValue]-18)/2.0, 20, 18);
            NSString * comment = [NSString stringWithFormat:@"%@",hhdic[@"comment"]];
            NSString * voice = [NSString stringWithFormat:@"%@",hhdic[@"voice"]];
            [Btn setTitle:[NSString stringWithFormat:@"%d",[comment intValue]+[voice intValue]] forState:UIControlStateNormal];
            Btn.titleLabel.font = [UIFont systemFontOfSize:8];
            Btn.tag = i;
            [Btn addTarget:self action:@selector(ClickDuanPingList:) forControlEvents:UIControlEventTouchUpInside];
            [self.backgroundImageView addSubview:Btn];
            [self.HuiHuaDBtnArr addObject:Btn];
        }
    }
}

- (void)ClickDuanPingList:(UIButton *)Btn{//打开评论列表
    if (self.HuiHuaDMArr.count>Btn.tag) {
        NSDictionary * hhdic = self.HuiHuaDMArr[Btn.tag];
        if ([self.LSYdelegate respondsToSelector:@selector(readViewClickOpenPLLBBtnWithDuanMessDic:)]) {
            [self.LSYdelegate readViewClickOpenPLLBBtnWithDuanMessDic:hhdic];
        }
    }
    
}
#pragma mark - LSYdelegateDelegate
-(void)readViewBackNewMessArr:(NSArray *)MesArr{
    self.HuiHuaMsgArr = MesArr;
    [self StartHuiHuaDuanPing];
}

- (void)ClickPLBtn{//评论
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }
    NSArray * DuanBodyArr = _charpterDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if ([self.LSYdelegate respondsToSelector:@selector(readViewClickPLBtnWithDuanMessDic:)]) {
                [self.LSYdelegate readViewClickPLBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)ClickPYBtn{//配音
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }
    NSArray * DuanBodyArr = _charpterDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if ([self.LSYdelegate respondsToSelector:@selector(readViewClickPYBtnWithDuanMessDic:)]) {
                [self.LSYdelegate readViewClickPYBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)ClickFXBtn{//分享
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }
    NSArray * DuanBodyArr = _charpterDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if ([self.LSYdelegate respondsToSelector:@selector(readViewClickFXBtnWithDuanMessDic:)]) {
                [self.LSYdelegate readViewClickFXBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)ClickDSBtn{//打赏
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }
    NSArray * DuanBodyArr = _charpterDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if ([self.LSYdelegate respondsToSelector:@selector(readViewClickDSBtnWithDuanMessDic:)]) {
                [self.LSYdelegate readViewClickDSBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)readViewShowWithCGRectMake:(CGRect)frame WithType:(NSString *)type WithDid:(NSString *)did{
    [self.backgroundImageView addSubview:self.PopTanChuView];
    self.PopTanChuView.frame = CGRectMake(frame.origin.x+21, frame.origin.y+LL_StatusBarAndNavigationBarHeight, 235, 53);
    if ([type isEqualToString:@"1"]) {
        _PopTanChuJTImgView.frame = CGRectMake(107, 43, 21, 20);
    }else{
        _PopTanChuJTImgView.frame = CGRectMake(107, -10, 21, 20);
    }
    self.PopTanChuDid = did;
}
-(void)readViewhiddenMenu{
    [self.PopTanChuView removeFromSuperview];
};

//-(void)readViewEditeding:(ZYHReadBookContentViewController *)readView
//{
//    if ([self.LSYdelegate respondsToSelector:@selector(readViewEditeding:)]) {
//        [self.LSYdelegate readViewEditeding:self];
//    }
//}
//-(void)readViewEndEdit:(ZYHReadBookContentViewController *)readView
//{
//    if ([self.LSYdelegate respondsToSelector:@selector(readViewEndEdit:)]) {
//        [self.LSYdelegate readViewEndEdit:self];
//    }
//}

//无效果时左右滑动翻页   无效果时才会触发的点击事件
-(void)pan:(UIPanGestureRecognizer *)ges
{
    //有效滑动距离
    CGFloat distance = 10.f;
    CGPoint translation = [ges translationInView:self.view];
    if (ges.state == UIGestureRecognizerStateEnded) {
        if (translation.x>0 && translation.x>distance) {
            //像右滑动
            if ([self.delegate respondsToSelector:@selector(lastPage:)]) {
                [self.delegate lastPage:self];
            }
        }
        else if (fabs(translation.x)>distance){
            //向左滑动
            if ([self.delegate respondsToSelector:@selector(nextPage:)]) {
                [self.delegate nextPage:self];
            }
        }
    }
}



-(void)tap:(UITapGestureRecognizer *)tap
{
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }else{
        CGPoint point = [tap locationInView:self.view];
        CGFloat width = LL_ScreenWidth/4;
        if(point.x<width){
            if ([self.delegate respondsToSelector:@selector(lastPage:)]) {
                [self.delegate lastPage:self];
            }
        }
        else if (point.x>3*width){
            if ([self.delegate respondsToSelector:@selector(nextPage:)]) {
                [self.delegate nextPage:self];
            }
        }
        else{
            if ([self.delegate respondsToSelector:@selector(invokeMenu:)]) {
                [self.delegate invokeMenu:self];
            }
        }
    }
}
/// 设置内容显示
/// @param charpter 章节名称
//// @ content 内容 *old
/// @param bookMessageModel 书籍信息 *New
/// @param page 当前页数
/// @param totalPage 章节总页数
/// @param chaprterIndex 当前章节数
/// @param totalCharpter 总章节数

- (void)setCharpter:(NSString *)charpter BookMessageModel:(BookModel *)bookMessageModel page:(NSInteger)page totalPage:(NSInteger)totalPage charpterIndex:(NSInteger)chaprterIndex totalCharpter:(NSInteger)totalCharpter charpterDic:(NSDictionary *)MesDic BookChapterModel:(BookChapterDetailsModel *)bookChapterModel
{
    _charpter = charpter;
    _page = page;
    _totalPage = totalPage;
    _charpterIndex = chaprterIndex;
    _totalCharpter = totalCharpter;
    _charpterDic = MesDic;
    _SonBookMessageModel = bookMessageModel;
    _charpterModel = bookChapterModel;
    if (page == 0) {
        self.charpterLabel.text = bookMessageModel.title;
    } else {
        self.charpterLabel.text = self.charpter;
    }
    
    self.PLNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
    if (chaprterIndex > totalCharpter) {
        return;
    }
    if (chaprterIndex > self.charpterDBs.count) {
        return;
    }
    //内容 content
    //内容分页 pages
    //总页数 totalPage
    //是否有作者有话说 IsHaveZZYHS
    //最后一页的tpye 1全部放得下 2最后一页放得下作者有话说 放不下评论 3最后一页放得下部分作者有话说 4一行都放不下 直接翻页 IsAllInLastPage
    //作者有话说从哪一页开始 ZZYHSStartPage
    //内容最后一页除开内容剩余高度 SYHeight
    //内容最后一页展示的作者有话说内容 ZZFirstPageShow
    
    //剩余作者有话说内容 SYZZYHS
    //剩余作者有话说分页 SYZZYHSPagesArr
    //作者有话说最后一页展示的内容 ZZLastPageShow
    //作者有话说最后一页展示的内容的高度 SYLastPageZZHeight
    
    //最后一页只有评论 Zuihouyiyezhiyoupinlun
    
    
    
    NSArray * AllMeiYiYeDuanArray = MesDic[@"AllMeiYiYeDuanArray"];
    NSArray * CurrentYeDuanArray = [self p_getCurPageDuanArrWithPage:page pages:AllMeiYiYeDuanArray];
    
    if ([MesDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {//有作者有话说
        NSAttributedString * Mecot = MesDic[@"content"];
        NSArray * MeCPageAr = MesDic[@"pages"];
        
        NSAttributedString * MeSYZZYHS = MesDic[@"SYZZYHS"];
        NSArray * MeCSYZZYHSPagesAr = MesDic[@"SYZZYHSPagesArr"];

        if ([MesDic[@"IsAllInLastPage"] intValue] == 1) {//1全部放得下
            _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
            NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
            [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
            self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
            self.readView.MessArr = CurrentYeDuanArray;
            self.readView.attributeString = attributeString;
            if (page == MeCPageAr.count-1) {
                CGFloat SYHeight = [MesDic[@"SYHeight"] doubleValue];
                CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                
                [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayView];
                self.AuthorHasSomethingToSayView.hidden = NO;
                self.AuthorHasSomethingToSayView.frame = CGRectMake(21, LL_ScreenHeight-44-SYHeight+41, screenWidth-42, SYLastPageZZHeight+48+26+36);
                
                [self ShowZZYHSBGFrameWithY:(LL_ScreenHeight-44-SYHeight+29)];
                
                self.AuthorSayFirstPageLabel.attributedText = MesDic[@"ZZFirstPageShow"];
                [self UpdateXuXianWithAtt:self.AuthorSayFirstPageLabel.attributedText];
                self.AFLineView.hidden = NO;
                self.AHSTSFirstBZPLLabel.hidden = NO;
                self.AHSTSFirstBZPLNumberLabel.hidden = NO;
                self.AHSTSFirstBZPLRightImgV.hidden = NO;
                self.AHSTSFirstBZPLRightBtn.hidden = NO;
                
                self.AFLineView.frame = CGRectMake(0, SYLastPageZZHeight+48+25, screenWidth-42, 1);
                self.AHSTSFirstBZPLLabel.frame = CGRectMake(14, SYLastPageZZHeight+48+26, screenWidth-70, 36);
                self.AHSTSFirstBZPLNumberLabel.frame = CGRectMake(14, SYLastPageZZHeight+48+26, screenWidth-84, 36);
                self.AHSTSFirstBZPLRightImgV.frame = CGRectMake(screenWidth-42-13-16, SYLastPageZZHeight+48+26+10, 16, 16);
                self.AHSTSFirstBZPLRightBtn.frame = CGRectMake(0, SYLastPageZZHeight+48+26, screenWidth-42, 36);
                
                [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_ScreenHeight-44-SYHeight+41+SYLastPageZZHeight+48+26, screenWidth-42, 36);
            }
        }else if ([MesDic[@"IsAllInLastPage"] intValue] == 2) {//2最后一页放得下作者有话说 放不下评论
            if (page == MeCPageAr.count-1) {//显示作者有话说的那一页
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
                
                CGFloat SYHeight = [MesDic[@"SYHeight"] doubleValue];
                CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                
                [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayView];
                self.AuthorHasSomethingToSayView.hidden = NO;
                self.AuthorHasSomethingToSayView.frame = CGRectMake(21, LL_ScreenHeight-44-SYHeight+41, screenWidth-42, SYLastPageZZHeight+48+18);
                
                [self ShowZZYHSBGFrameWithY:(LL_ScreenHeight-44-SYHeight+29)];
                
                self.AuthorSayFirstPageLabel.attributedText = MesDic[@"ZZFirstPageShow"];
                [self UpdateXuXianWithAtt:self.AuthorSayFirstPageLabel.attributedText];
            }else if(page == MeCPageAr.count){//评论那一页
                _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                
                [self.backgroundImageView addSubview:self.ThisChapterReviewsView];
                self.ThisChapterReviewsView.hidden = NO;
                self.ThisChapterReviewsView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
                [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
            }else{//正常内容页
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
            }
        }else if ([MesDic[@"IsAllInLastPage"] intValue] == 3) {//3最后一页放得下部分作者有话说
            if (page == MeCPageAr.count-1) {//出现作者有话的那一页
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
                
                CGFloat SYHeight = [MesDic[@"SYHeight"] doubleValue];
                
                [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayView];
                self.AuthorHasSomethingToSayView.hidden = NO;
                self.AuthorHasSomethingToSayView.frame = CGRectMake(21, LL_ScreenHeight-44-SYHeight+41, screenWidth-42, SYHeight-41);
                [self ShowZZYHSBGFrameWithY:(LL_ScreenHeight-44-SYHeight+29)];
                self.AuthorSayFirstPageLabel.attributedText = MesDic[@"ZZFirstPageShow"];
                [self UpdateXuXianWithAtt:self.AuthorSayFirstPageLabel.attributedText];
            }else if(page > MeCPageAr.count-1){//大于内容最后一页
                if ([MesDic[@"Zuihouyiyezhiyoupinlun"] isEqualToString:@"Yes"]) {//单独一页放评论
                    if (page == MeCPageAr.count + MeCSYZZYHSPagesAr.count-1) {//作者有话说最后一页
                        _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                        self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                        self.readView.MessArr = CurrentYeDuanArray;
                        self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                        
                        CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                        
                        [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                        self.AuthorHasSomethingToSayContentView.hidden = NO;
                        self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, SYLastPageZZHeight+18+18);
                        self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count pages:MeCSYZZYHSPagesAr];
                        [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                        
                    }else if(page == MeCPageAr.count + MeCSYZZYHSPagesAr.count){//单独一页放评论
                        _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                        self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                        self.readView.MessArr = CurrentYeDuanArray;
                        self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                        [self.backgroundImageView addSubview:self.ThisChapterReviewsView];
                        self.ThisChapterReviewsView.hidden = NO;
                        self.ThisChapterReviewsView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
                        [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                        self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
                    }else{
                        _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                        self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                        self.readView.MessArr = CurrentYeDuanArray;
                        self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                        [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                        self.AuthorHasSomethingToSayContentView.hidden = NO;
                        self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-44);
                        
                        self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count pages:MeCSYZZYHSPagesAr];
                        [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                    }
                }else{
                    if (page == MeCPageAr.count + MeCSYZZYHSPagesAr.count-1) {//作者有话说最后一页 包含评论
                        self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                        self.readView.MessArr = CurrentYeDuanArray;
                        self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];

                        CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                        
                        [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                        self.AuthorHasSomethingToSayContentView.hidden = NO;
                        self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, SYLastPageZZHeight+18+26+36);
                        
                        self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count pages:MeCSYZZYHSPagesAr];
                        [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                        
                        self.ALLineView.hidden = NO;
                        self.AHSTSBZPLLabel.hidden = NO;
                        self.AHSTSBZPLNumberLabel.hidden = NO;
                        self.AHSTSBZPLRightImgV.hidden = NO;
                        self.AHSTSBZPLRightBtn.hidden = NO;
                        
                        self.ALLineView.frame = CGRectMake(0, SYLastPageZZHeight+18+25, screenWidth-42, 1);
                        self.AHSTSBZPLLabel.frame = CGRectMake(14, SYLastPageZZHeight+18+26, screenWidth-70, 36);
                        self.AHSTSBZPLNumberLabel.frame = CGRectMake(14, SYLastPageZZHeight+18+26, screenWidth-84, 36);
                        self.AHSTSBZPLRightImgV.frame = CGRectMake(screenWidth-42-13-16, SYLastPageZZHeight+18+26+10, 16, 16);
                        self.AHSTSBZPLRightBtn.frame = CGRectMake(0, SYLastPageZZHeight+18+26, screenWidth-42, 36);
                        
                        [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                        self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+SYLastPageZZHeight+18+26, screenWidth-42, 36);
                    }else{
                        _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                        self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                        self.readView.MessArr = CurrentYeDuanArray;
                        self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                        [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                        self.AuthorHasSomethingToSayContentView.hidden = NO;
                        self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-44);
                        
                        self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count pages:MeCSYZZYHSPagesAr];
                        [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                    }
                }
            }else{
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
            }
        }else{//4//一行都放不下 直接翻页
            NSAttributedString * MeZZYHSatt = MesDic[@"ZZYHSatt"];
            NSArray * MeCZZArr = MesDic[@"ZZArr"];
            if(page > MeCPageAr.count-1){//大于内容最后一页
                if (MeCZZArr.count == 1) {//作者有话说只有一页
                    if ([MesDic[@"Zuihouyiyezhiyoupinlun"] isEqualToString:@"Yes"]) {//单独一页放评论
                        if (page == MeCPageAr.count) {//作者有话说最后一页
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            
                            CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                            
                            [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayView];
                            self.AuthorHasSomethingToSayView.hidden = NO;
                            self.AuthorHasSomethingToSayView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+41, screenWidth-42, SYLastPageZZHeight+48+18);
                            
                            [self ShowZZYHSBGFrameWithY:(LL_StatusBarAndNavigationBarHeight+29)];
                            

                            self.AuthorSayFirstPageLabel.attributedText =MeZZYHSatt;
                            [self UpdateXuXianWithAtt:self.AuthorSayFirstPageLabel.attributedText];
                        }else{
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            [self.backgroundImageView addSubview:self.ThisChapterReviewsView];
                            self.ThisChapterReviewsView.hidden = NO;
                            self.ThisChapterReviewsView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
                            [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                            self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
                        }
                    }else{
                        _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                        self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                        self.readView.MessArr = CurrentYeDuanArray;
                        self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];

                        CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                        
                        [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayView];
                        self.AuthorHasSomethingToSayView.hidden = NO;
                        self.AuthorHasSomethingToSayView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+41, screenWidth-42, SYLastPageZZHeight+48+26+36);
                        
                        [self ShowZZYHSBGFrameWithY:(LL_StatusBarAndNavigationBarHeight+29)];
                        

                        self.AuthorSayFirstPageLabel.attributedText =MeZZYHSatt;
                        [self UpdateXuXianWithAtt:self.AuthorSayFirstPageLabel.attributedText];
                        self.AFLineView.hidden = NO;
                        self.AHSTSFirstBZPLLabel.hidden = NO;
                        self.AHSTSFirstBZPLNumberLabel.hidden = NO;
                        self.AHSTSFirstBZPLRightImgV.hidden = NO;
                        self.AHSTSFirstBZPLRightBtn.hidden = NO;
                        
                        self.AFLineView.frame = CGRectMake(0, SYLastPageZZHeight+48+25, screenWidth-42, 1);
                        self.AHSTSFirstBZPLLabel.frame = CGRectMake(14, SYLastPageZZHeight+48+26, screenWidth-70, 36);
                        self.AHSTSFirstBZPLNumberLabel.frame = CGRectMake(14, SYLastPageZZHeight+48+26, screenWidth-84, 36);
                        self.AHSTSFirstBZPLRightImgV.frame = CGRectMake(screenWidth-42-13-16, SYLastPageZZHeight+48+26+10, 16, 16);
                        self.AHSTSFirstBZPLRightBtn.frame = CGRectMake(0, SYLastPageZZHeight+48+26, screenWidth-42, 36);
                        
                        [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                        self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+41+SYLastPageZZHeight+48+26, screenWidth-42, 36);
                    }
                }else{//作者有话说有多页
                    if ([MesDic[@"Zuihouyiyezhiyoupinlun"] isEqualToString:@"Yes"]) {//单独一页放评论
                        if (page == MeCPageAr.count) {//作者有话说第一页
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayView];
                            self.AuthorHasSomethingToSayView.hidden = NO;
                            self.AuthorHasSomethingToSayView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+41, screenWidth-42, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-44-41);
                            
                            [self ShowZZYHSBGFrameWithY:(LL_StatusBarAndNavigationBarHeight+29)];
                            

                            self.AuthorSayFirstPageLabel.attributedText = MesDic[@"ZZFirstPageShow"];
                            [self UpdateXuXianWithAtt:self.AuthorSayFirstPageLabel.attributedText];
                        }else if(page == MeCPageAr.count + MeCSYZZYHSPagesAr.count){//作者有话说最后一页
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                            
                            [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                            self.AuthorHasSomethingToSayContentView.hidden = NO;
                            self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, SYLastPageZZHeight+18+18);
                  
                            self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count pages:MeCSYZZYHSPagesAr];
                            [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                        }else if(page == MeCPageAr.count + MeCSYZZYHSPagesAr.count+1){//放评论的那一页
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            [self.backgroundImageView addSubview:self.ThisChapterReviewsView];
                            self.ThisChapterReviewsView.hidden = NO;
                            self.ThisChapterReviewsView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
                            [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                            self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);

                        }else{
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            
                            [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                            self.AuthorHasSomethingToSayContentView.hidden = NO;
                            self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-44);
                            
                            self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count pages:MeCSYZZYHSPagesAr];
                            [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                        }
                    }else{//不是单独一页放评论
                        if (page == MeCPageAr.count) {//作者有话说第一页
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayView];
                            self.AuthorHasSomethingToSayView.hidden = NO;
                            self.AuthorHasSomethingToSayView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+41, screenWidth-42, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-44-41);
                            
                            [self ShowZZYHSBGFrameWithY:(LL_StatusBarAndNavigationBarHeight+29)];
                            

                            self.AuthorSayFirstPageLabel.attributedText = MesDic[@"ZZFirstPageShow"];
                            [self UpdateXuXianWithAtt:self.AuthorSayFirstPageLabel.attributedText];
                        }else if(page == MeCPageAr.count + MeCSYZZYHSPagesAr.count){//作者有话说最后一页和评论一起
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            CGFloat SYLastPageZZHeight = [MesDic[@"SYLastPageZZHeight"] doubleValue];
                            
                            [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                            self.AuthorHasSomethingToSayContentView.hidden = NO;
                            self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, SYLastPageZZHeight+18+26+36);
  
                            self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count pages:MeCSYZZYHSPagesAr];
                            [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                            self.ALLineView.hidden = NO;
                            self.AHSTSBZPLLabel.hidden = NO;
                            self.AHSTSBZPLNumberLabel.hidden = NO;
                            self.AHSTSBZPLRightImgV.hidden = NO;
                            self.AHSTSBZPLRightBtn.hidden = NO;
                            
                            self.ALLineView.frame = CGRectMake(0, SYLastPageZZHeight+18+25, screenWidth-42, 1);
                            self.AHSTSBZPLLabel.frame = CGRectMake(14, SYLastPageZZHeight+18+26, screenWidth-70, 36);
                            self.AHSTSBZPLNumberLabel.frame = CGRectMake(14, SYLastPageZZHeight+18+26, screenWidth-84, 36);
                            self.AHSTSBZPLRightImgV.frame = CGRectMake(screenWidth-42-13-16, SYLastPageZZHeight+18+26+10, 16, 16);
                            self.AHSTSBZPLRightBtn.frame = CGRectMake(0, SYLastPageZZHeight+18+26, screenWidth-42, 36);
                            
                            [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                            self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+SYLastPageZZHeight+18+26, screenWidth-42, 36);
                        }else{
                            _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                            self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                            self.readView.MessArr = CurrentYeDuanArray;
                            self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                            
                            [self.backgroundImageView addSubview:self.AuthorHasSomethingToSayContentView];
                            self.AuthorHasSomethingToSayContentView.hidden = NO;
                            self.AuthorHasSomethingToSayContentView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight, screenWidth-42, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-44);

                            self.AuthorSayLastPageLabel.attributedText =[self p_getCurPageContentWithContent:MeSYZZYHS page:page-MeCPageAr.count-1 pages:MeCSYZZYHSPagesAr];
                            [self UpdateContentXuXianWithAtt:self.AuthorSayLastPageLabel.attributedText];
                        }
                    }
                }
            }else{
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
            }
        }
    }else{
        //IsHaveZZYHS 为no时 IsAllInLastPage的值 1评论放的下 2评论放不下，需要翻页
        NSArray * MeCPageAr = MesDic[@"pages"];
        CGFloat SYHeight = [MesDic[@"SYHeight"] doubleValue];
        if ([MesDic[@"IsAllInLastPage"] intValue] == 1) {//1评论放的下
            if (page == MeCPageAr.count-1) {//最后一页
                NSAttributedString * Mecot = MesDic[@"content"];
                NSArray * MeCPageAr = MesDic[@"pages"];
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
                
                [self.backgroundImageView addSubview:self.ThisChapterReviewsView];
                if (_charpterModel.isvip == YES) {
                    
                }else{
                    self.ThisChapterReviewsView.hidden = NO;
                    self.ThisChapterReviewsView.frame = CGRectMake(21, LL_ScreenHeight-44-SYHeight, screenWidth-42, 36);
                    [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                    self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_ScreenHeight-44-SYHeight, screenWidth-42, 36);
                }
            }else{
                NSAttributedString * Mecot = MesDic[@"content"];
                NSArray * MeCPageAr = MesDic[@"pages"];
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
            }
        }else{
            if (page == MeCPageAr.count) {//单独显示评论那一页
                _content = [[NSMutableAttributedString  alloc] initWithString:@""];
                self.readView.frameRef = [LSYReadParser parserContent:[[NSMutableAttributedString  alloc] initWithString:@""] bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = [[NSMutableAttributedString  alloc] initWithString:@""];
                [self.backgroundImageView addSubview:self.ThisChapterReviewsView];
                self.ThisChapterReviewsView.hidden = NO;
                self.ThisChapterReviewsView.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
                
                [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
                self.ThisChapterBZPLRightBtn.frame = CGRectMake(21, LL_StatusBarAndNavigationBarHeight+24, screenWidth-42, 36);
            }else{
                NSAttributedString * Mecot = MesDic[@"content"];
                NSArray * MeCPageAr = MesDic[@"pages"];
                _content = [self p_getCurPageContentWithContent:Mecot page:page pages:MeCPageAr];
                NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:_content];
                [attributeString addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, attributeString.length)];
                self.readView.frameRef = [LSYReadParser parserContent:attributeString bouds:CGRectMake(0, 0, LL_ScreenWidth-42, LL_ScreenHeight-kRefBottomMargin-kTopMargin)];
                self.readView.MessArr = CurrentYeDuanArray;
                self.readView.attributeString = attributeString;
            }
        }
    }
    
    self.AHSTSBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
    self.AHSTSFirstBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
    
    [self.view setNeedsLayout];
    [self.view layoutIfNeeded];
    
    [self.backgroundImageView addSubview:self.ThisChapterBZPLRightBtn];
    
    CGFloat lastCharpterPercent = chaprterIndex/(CGFloat)totalCharpter;
    
    CGFloat charpterPercent = (chaprterIndex+1)/(CGFloat)totalCharpter;
    
    CGFloat pagePercent = (page+1)/(CGFloat)totalPage;
    
    CGFloat percent = (lastCharpterPercent+(charpterPercent-lastCharpterPercent)*pagePercent)*100;
    
    self.progressLabel.text = [NSString stringWithFormat:@"%.1f%%",percent];
    self.BuyproLabel.text = self.progressLabel.text;
    
    self.PageAndAllPageLabel.text = [NSString stringWithFormat:@"第%ld/%ld%@",(long)page+1,(long)totalPage,Localized(@"bookBottomYETitle", nil)];
    
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SonBookMessageModel._id]];
    if (bookRLMObj.AutoOpen == YES) {
        _autoBuyCheckBtn.selected = YES;
        _autoImgV.image = [UIImage imageNamed:@"ReadBook_icon_autoXZ"];
    }else{
        _autoBuyCheckBtn.selected = NO;
        _autoImgV.image = [UIImage imageNamed:@"ReadBook_icon_autoWXZ"];
    }
    
    BookReadRecordDBRLMObject *OldReadRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.SonBookMessageModel._id];
    if (self.charpterDBs.count>chaprterIndex) {
        BookChapterDetailsModel * NowBC = self.charpterDBs[chaprterIndex];
        if (OldReadRecordModel != nil) {
            [OldReadRecordModel updateReadRecord:^{
                OldReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.SonBookMessageModel._id];
                OldReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.title];
                OldReadRecordModel.author = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.author];
                OldReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.cover];
                OldReadRecordModel.readProgress = self.progressLabel.text;
                OldReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)chaprterIndex];
                OldReadRecordModel.lastReadChaptersID = NowBC.chapterid;
                OldReadRecordModel.lastReadChaptersName = NowBC.title;
                OldReadRecordModel.lastReadChaptersPage = [NSString stringWithFormat:@"%ld",(long)page];
                OldReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.cat];
                OldReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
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
                                      @"bid":[NSString stringWithFormat:@"%@",self.SonBookMessageModel._id],
                                      @"last":[NSString stringWithFormat:@"%@",self.LastVCName],
                                      @"cid":[NSString stringWithFormat:@"%@",NowBC.chapterid],
                                      @"page":[NSString stringWithFormat:@"%ld/%ld",(long)page+1,(long)totalPage],
                                      @"channel":@"iOS",
                                      @"lang":LangStr,
            };
            [LogArr addObject:LogDic];
            NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogArr];
            [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogChapterArr];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }else{
            BookReadRecordDBRLMObject *ReadRecordModel = [[BookReadRecordDBRLMObject alloc] init];
            ReadRecordModel.bookid = [NSString stringWithFormat:@"%@",self.SonBookMessageModel._id];
            ReadRecordModel.bookName = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.title];
            ReadRecordModel.author = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.author];
            ReadRecordModel.bookCover = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.cover];
            ReadRecordModel.readProgress = self.progressLabel.text;
            ReadRecordModel.endChapters = [NSString stringWithFormat:@"%ld",(long)chaprterIndex];
            ReadRecordModel.lastReadChaptersID = NowBC.chapterid;
            ReadRecordModel.lastReadChaptersName = NowBC.title;
            ReadRecordModel.lastReadChaptersPage = [NSString stringWithFormat:@"%ld",(long)page];
            ReadRecordModel.classPoints = [NSString stringWithFormat:@"%@",self.SonBookMessageModel.cat];
            ReadRecordModel.endTime = [[NSDate date] timeIntervalSince1970];
            ReadRecordModel.slidingDistance = [NSString stringWithFormat:@"%f",page*(LL_ScreenHeight-kTopMargin-kBottomMargin)];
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
                                      @"bid":[NSString stringWithFormat:@"%@",self.SonBookMessageModel._id],
                                      @"last":[NSString stringWithFormat:@"%@",self.LastVCName],
                                      @"cid":[NSString stringWithFormat:@"%@",NowBC.chapterid],
                                      @"page":[NSString stringWithFormat:@"%ld/%ld",(long)page+1,(long)totalPage],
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
    [self StartHuiHuaDuanPing];
}

- (void)GetRightLabText{
    [HttpTools getCommentCountInChapterWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_SonBookMessageModel._id],@"chapterid":[NSString stringWithFormat:@"%@",_charpterModel.chapterid]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            self.CharpterCommentCount = [NSString stringWithFormat:@"%@",resDic[@"count"]];
            self.ReviewsNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
            self.AHSTSBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
            self.AHSTSFirstBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"st"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        
    }];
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

#pragma mark - 根据当前颜色和传入坐标
-(void)ShowZZYHSBGFrameWithY:(NSInteger)y
{
    [self.backgroundImageView addSubview:self.SayViewLeftImgView];
    [self.backgroundImageView addSubview:self.SayViewRightImgView];
    self.SayViewLeftImgView.hidden = NO;
    self.SayViewRightImgView.hidden = NO;
    self.SayViewLeftImgView.frame = CGRectMake(LL_ScreenWidth/2.0-50, y, 100, 24);
    self.SayViewRightImgView.frame = CGRectMake(LL_ScreenWidth-21-29, y+12, 29, 29);
    
    if ([ZYHReadConfigManager sharedInstance].theme == ZYHBrownTheme) {
        UIImage * AllLevelImg = [ZYHReadConfigManager sharedInstance].backgroundImg;
        UIImageView * AllImgV = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, 720, 1172)];
        AllImgV.image = AllLevelImg;
        
//        double frameX = (LL_ScreenWidth/2.0-50)/720.0*LL_ScreenWidth;
//        double frameRX = (LL_ScreenWidth-21-29)/720.0*LL_ScreenWidth;
//        double frameY = (y)/1172.0*LL_ScreenHeight;
//        double frameRY = (y+12)/1172.0*LL_ScreenHeight;
//        double frameW = 100/720.0*LL_ScreenWidth;
//        double frameH = 24/1172.0*LL_ScreenHeight;
//        double frameRW = 29/720.0*LL_ScreenWidth;
//        double frameRH = 29/1172.0*LL_ScreenHeight;
        
        double frameX = (LL_ScreenWidth/2.0-50)/(double)LL_ScreenWidth*720;
        double frameRX = (LL_ScreenWidth-21-29)/(double)LL_ScreenWidth*720;
        double frameY = (y)/(double)LL_ScreenHeight*1172;
        double frameRY = (y+12)/(double)LL_ScreenHeight*1172;
        double frameW = 100.0/(double)LL_ScreenWidth*720;
        double frameH = 24.0/(double)LL_ScreenHeight*1172;
        double frameRW = 29.0/(double)LL_ScreenWidth*720;
        double frameRH = 29.0/(double)LL_ScreenHeight*1172;
    
        CGImageRef imageRef=CGImageCreateWithImageInRect([AllLevelImg CGImage],CGRectMake(frameX, frameY, frameW, frameH));
        UIImage * cutImage = [[UIImage alloc]initWithCGImage:imageRef];
        self.SayViewLeftImgView.image = cutImage;
        
        CGImageRef RightRef=CGImageCreateWithImageInRect([AllLevelImg CGImage],CGRectMake(frameRX , frameRY , frameRW , frameRH ));
        UIImage * RightImage = [[UIImage alloc]initWithCGImage:RightRef];
        self.SayViewRightImgView.image = RightImage;
    }else{
        self.SayViewLeftImgView.image = [[ZYHReadConfigManager sharedInstance].toolColor createImage];
        self.SayViewRightImgView.image = [[ZYHReadConfigManager sharedInstance].toolColor createImage];
    }
}

#pragma mark - 根据内容和分页数组，获取对应分页文本内容
-(NSArray *)p_getCurPageDuanArrWithPage:(NSInteger)page pages:(NSArray *)pages
{
    if (page>=pages.count) {
        NSArray * MeiYeDuanArr = pages[pages.count-1];
        return MeiYeDuanArr;
    }else{
        NSArray * MeiYeDuanArr = pages[page];
        return MeiYeDuanArr;
    }
}

#pragma mark - 根据内容和分页数组，获取对应分页文本内容
-(NSAttributedString *)p_getCurPageContentWithContent:(NSAttributedString *)conetnt page:(NSInteger)page pages:(NSArray *)pages
{
    if (page>=pages.count) {
        return [self p_subGetCurPageContentWithContent:conetnt page:pages.count-1 pages:pages];
    }else{
        return [self p_subGetCurPageContentWithContent:conetnt page:page pages:pages];
    }
}

-(NSAttributedString *)p_subGetCurPageContentWithContent:(NSAttributedString *)conetnt page:(NSInteger)page pages:(NSArray *)pages
{
    if (page<0) {
        NSAttributedString * Mecot = [[NSMutableAttributedString alloc] initWithString:@""];
        return Mecot;
    }
    if (pages.count<=page) {
        NSAttributedString * Mecot = [[NSMutableAttributedString alloc] initWithString:@""];;
        return Mecot;
    }
    NSInteger index = page;
    NSInteger loc = [pages[index] integerValue];
    NSInteger len = 0;
    if (index<pages.count-1) {
        len = [pages[index+1] integerValue] - loc;
    }else{
        len = conetnt.length - loc;
    }
    return [conetnt attributedSubstringFromRange:NSMakeRange(loc, len)];
}

-(void)viewDidLayoutSubviews
{
    [super viewDidLayoutSubviews];
    self.backImageView.frame = CGRectMake(21, LL_StatusBarHeight+2.5, 12,12);//16
    self.charpterLabel.frame = CGRectMake(33, LL_StatusBarHeight, LL_ScreenWidth-33-21,17);
    self.TopLeftBackBtn.frame = CGRectMake(0, LL_StatusBarHeight-20, LL_ScreenWidth/2.0-21,44);
//    self.TopLeftBackBtn.frame = CGRectMake(LL_ScreenWidth-128, LL_StatusBarHeight, 128,44);
    
//    self.TopRightImageView.frame = CGRectMake(LL_ScreenWidth-20-14, LL_StatusBarHeight+15, 14,14);
//    self.PLNumberLabel.frame = CGRectMake(LL_ScreenWidth-38-90, LL_StatusBarHeight, 90,44);
//    self.TopRightBackBtn.frame = CGRectMake(LL_ScreenWidth-128, LL_StatusBarHeight, 128,44);
    
    self.progressLabel.frame = CGRectMake(20, LL_ScreenHeight-44, 100, 44);
    self.PageAndAllPageLabel.frame = CGRectMake(LL_ScreenWidth-20-100, LL_ScreenHeight-44, 100, 44);
    
    self.readView.frame = CGRectMake(21, kTopMargin, LL_ScreenWidth-42, LL_ScreenHeight-kBottomMargin-kTopMargin);
    
    self.backgroundImageView.frame = self.view.bounds;
    self.coverBackgroundImageVIew.frame = self.view.bounds;
    
    self.SubscribeView.frame = CGRectMake(0, LL_ScreenHeight-215, LL_ScreenWidth, 215);
    
    if (self.isMirror) {
        CGAffineTransform transform = CGAffineTransformIdentity;
        transform = CGAffineTransformScale(transform, -1, 1);
        self.backgroundImageView.transform = transform;
        self.coverBackgroundImageVIew.alpha = 0.9;
    }
}

- (void)ClickTopLeftBackBtn{
    if ([self.delegate respondsToSelector:@selector(ClickLeftBackBtn)]) {
        [self.delegate ClickLeftBackBtn];
    }
}

- (void)ClickTopRightBackBtn{
    if ([self.delegate respondsToSelector:@selector(ClickRightPLBtn)]) {
        [self.delegate ClickRightPLBtn];
    }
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
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            _charpterLabel.font = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:12];
        }else{
            _charpterLabel.font = kFont(12);
        }
    }
    return _charpterLabel;
}

- (UIButton *)TopLeftBackBtn{
    if (!_TopLeftBackBtn){
        _TopLeftBackBtn = [[UIButton alloc] init];
        _TopLeftBackBtn.backgroundColor = [UIColor clearColor];
        [_TopLeftBackBtn addTarget:self action:@selector(ClickTopLeftBackBtn) forControlEvents:UIControlEventTouchUpInside];
    }//ClickTopLeftBackBtn
    return _TopLeftBackBtn;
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
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            _PLNumberLabel.font = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:12];
        }else{
            _PLNumberLabel.font = kFont(12);
        }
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

//- (ZYHBatteryView *)battery {
//    if (!_battery){
//        _battery = [[ZYHBatteryView alloc] initWithFrame:CGRectMake(0, 0, 22, 11)];
//        _battery.batteryColor = [ZYHReadConfigManager sharedInstance].toolColor;
//        [self setBatteryLevel];
//
//    }
//    return _battery;
//}

- (UILabel *)progressLabel {
    if (!_progressLabel){
        _progressLabel = [[UILabel alloc] init];
        _progressLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            _progressLabel.font = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:12];
        }else{
            _progressLabel.font = kFont(12);
        }
        _progressLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _progressLabel;
}

- (UILabel *)PageAndAllPageLabel {
    if (!_PageAndAllPageLabel){
        _PageAndAllPageLabel = [[UILabel alloc] init];
        _PageAndAllPageLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            _PageAndAllPageLabel.font = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:12];
        }else{
            _PageAndAllPageLabel.font = kFont(12);
        }
        _PageAndAllPageLabel.textAlignment = NSTextAlignmentRight;
    }
    return _PageAndAllPageLabel;
}

//- (UILabel *)timeLabel {
//    if (!_timeLabel){
//        _timeLabel = [[UILabel alloc] init];
//        _timeLabel.textColor = [ZYHReadConfigManager sharedInstance].toolColor;
//        _timeLabel.font = kFont(12);
//        [self setTimer];
//    }
//    return _timeLabel;
//}

-(ZYHReadPageView *)readView
{
    if (!_readView) {
        _readView = [[ZYHReadPageView alloc] init];
        _readView.backgroundColor = [UIColor clearColor];
        _readView.delegate = self;
    }
    return _readView;
}

-(UIImageView *)backgroundImageView
{
    if (!_backgroundImageView) {
        _backgroundImageView = [[UIImageView alloc] initWithImage:[ZYHReadConfigManager sharedInstance].backgroundImg];
        _backgroundImageView.userInteractionEnabled = YES;
    }
    return _backgroundImageView;
}
-(UIImageView *)coverBackgroundImageVIew
{
    if (!_coverBackgroundImageVIew) {
        _coverBackgroundImageVIew = [[UIImageView alloc] initWithImage:[ZYHReadConfigManager sharedInstance].backgroundImg];
        _coverBackgroundImageVIew.alpha = 0;
    }
    return _coverBackgroundImageVIew;
}

- (UIView *)SubscribeView{
    if (!_SubscribeView) {
        _SubscribeView = [[UIView alloc] init];
        _SubscribeView.backgroundColor = [UIColor clearColor];
        
        _SubBGView = [[UIView alloc]init];
        _SubBGView.frame = CGRectMake(0,0,screenWidth,215);
        [_SubBGView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:18];
        [_SubscribeView addSubview:_SubBGView];
        
        _myBalanceLabel = [[UILabel alloc] init];
        _myBalanceLabel.frame = CGRectMake(21,16,screenWidth - 150,20);
        _myBalanceLabel.font = [UIFont systemFontOfSize:14];
        [_SubscribeView addSubview:_myBalanceLabel];
        
        [_myBalanceLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_SubscribeView).offset(16);
            make.left.equalTo(_SubscribeView).offset(21);
            make.height.equalTo(20);
        }];
        
        _gotoChargeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _gotoChargeBtn.frame = CGRectMake(screenWidth - 48 - 55, 0, 55, 20);
        [_gotoChargeBtn setTitle:Localized(@"去充值", nil) forState:0];
        [_gotoChargeBtn setTitleColor:UIColorFromRGB(0xFF544C) forState:0];
        _gotoChargeBtn.titleLabel.font = [UIFont systemFontOfSize:14];
        _gotoChargeBtn.tag = 0;
        [_gotoChargeBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [_SubscribeView addSubview:_gotoChargeBtn];
        
        [_gotoChargeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_SubscribeView).offset(16);
            make.left.equalTo(_myBalanceLabel.mas_right).offset(8);
            make.height.equalTo(20);
        }];
        
        _autoImgV = [[UIImageView alloc]init];
        _autoImgV.frame = CGRectMake(21, 45, 12, 12);
        [_SubscribeView addSubview:_autoImgV];
        
        
        _autoLabel = [[UILabel alloc] init];
        _autoLabel.frame = CGRectMake(37,42,screenWidth - 37,18);
        _autoLabel.font = [UIFont systemFontOfSize:13];
        _autoLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        _autoLabel.text = Localized(@"自动购买下一章", nil);
        [_SubscribeView addSubview:_autoLabel];
        
        _autoBuyCheckBtn = [[UIButton alloc]init];
        _autoBuyCheckBtn.frame = CGRectMake(21,42,100,18);
        [_autoBuyCheckBtn addTarget:self action:@selector(ClickOpenZDDY) forControlEvents:UIControlEventTouchUpInside];
        [_SubscribeView addSubview:_autoBuyCheckBtn];
        
        _buyCurrentChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _buyCurrentChapterBtn.frame = CGRectMake(21, 81, screenWidth - 42, 38);
        _buyCurrentChapterBtn.layer.cornerRadius = 19;
        _buyCurrentChapterBtn.clipsToBounds = YES;
        [_buyCurrentChapterBtn setTitleColor:UIColor.whiteColor forState:0];
        [_buyCurrentChapterBtn setTitle:@"订阅本章（0星空币）" forState:0];
        _buyCurrentChapterBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        _buyCurrentChapterBtn.tag = 1;
        [_buyCurrentChapterBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [_SubscribeView addSubview:_buyCurrentChapterBtn];
        
        _PLDYLab = [[UILabel alloc]init];
        _PLDYLab.text = Localized(@"bookPLDYTitle", nil);
        _PLDYLab.font = [UIFont systemFontOfSize:16];
        _PLDYLab.textAlignment = 1;
        _PLDYLab.textColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
        [_SubscribeView addSubview:_PLDYLab];
        CGRect goodrect = [Localized(@"bookPLDYTitle", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 38) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:16]} context:nil];
        [self.PLDYLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.SubscribeView).offset(131);
            make.centerX.equalTo(self.SubscribeView);
            make.width.equalTo(goodrect.size.width+4);
            make.height.equalTo(38);
        }];
        
        UIView * ZHEBGView = [[UIView alloc]init];
//        [ZHEBGView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight| UIRectCornerBottomRight radius:6];
        ZHEBGView.backgroundColor = HexStringColor(@"#FF544C");
        [_SubscribeView addSubview:ZHEBGView];
        [ZHEBGView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.PLDYLab).offset(5);
            make.left.equalTo(self.PLDYLab.mas_right);
            make.width.equalTo(21);
            make.height.equalTo(15);
        }];
        UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 21, 15)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(6, 6)];
        CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
        maskLayer.frame = CGRectMake(0, 0, 21, 15);
        maskLayer.path = maskPath.CGPath;
        ZHEBGView.layer.mask = maskLayer;
        
        UILabel *jwulab = [[UILabel alloc]init];
        jwulab.text = Localized(@"95折", nil);
        jwulab.textColor = [UIColor whiteColor];
        jwulab.font = kFont(8);
        jwulab.textAlignment = 1;
        jwulab.frame = CGRectMake(0, 0, 21, 15);
        [ZHEBGView addSubview:jwulab];
        
        _buyBatchChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _buyBatchChapterBtn.frame = CGRectMake(21, 131, screenWidth - 42, 38);
        _buyBatchChapterBtn.layer.cornerRadius = 19;
        _buyBatchChapterBtn.clipsToBounds = YES;
        _buyBatchChapterBtn.layer.borderWidth = 1;
        _buyBatchChapterBtn.tag = 2;
        [_buyBatchChapterBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [_SubscribeView addSubview:_buyBatchChapterBtn];
        _buyBatchChapterBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor.CGColor;
        
        _BuyproLabel = [[UILabel alloc] init];
        _BuyproLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            _BuyproLabel.font = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:12];
        }else{
            _BuyproLabel.font = kFont(12);
        }
        _BuyproLabel.textAlignment = NSTextAlignmentLeft;
        
        _BuypagLabel = [[UILabel alloc] init];
        _BuypagLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            _BuypagLabel.font = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:12];
        }else{
            _BuypagLabel.font = kFont(12);
        }
        _BuypagLabel.textAlignment = NSTextAlignmentRight;
        _BuypagLabel.text = @"第1/1页";
        
        _BuyproLabel.frame = CGRectMake(21, 181, screenWidth - 42, 17);
        _BuypagLabel.frame = CGRectMake(21, 181, screenWidth - 42, 17);
        
        [_SubscribeView addSubview:_BuyproLabel];
        [_SubscribeView addSubview:_BuypagLabel];

        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            _buyBatchChapterBtn.hidden = YES;
            _PLDYLab.hidden = YES;
            ZHEBGView.hidden = YES;
        }
        
        _buyCurrentChapterBtn.backgroundColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _SubBGView.alpha = 0.35;
            _SubBGView.backgroundColor = HexStringColor(@"#3A3A3A");
            _myBalanceLabel.textColor = HexStringColor(@"#9699A0");
        }else{
            _SubBGView.alpha = 0.7;
            _SubBGView.backgroundColor = [UIColor whiteColor];
            _myBalanceLabel.textColor = HexStringColor(@"#27231B");
        }
    }
    return _SubscribeView;
}

- (void)refreshView{
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _myBalanceLabel.textColor = HexStringColor(@"#9699A0");
    }else{
        _myBalanceLabel.textColor = HexStringColor(@"#27231B");
    }
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length > 0) {
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"余额：%@星空币",[UserModel sharedUserModel].money]];
        NSString * ToStr = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].money];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,ToStr.length)];
        _myBalanceLabel.attributedText = Availatt;
    }
    
    [_buyCurrentChapterBtn setTitle:[NSString stringWithFormat:@"订阅本章（%@星空币）",_charpterModel.price] forState:0];
}

- (void)UpdetaRightCount:(NSString *)Str{
    self.CharpterCommentCount = Str;
//    self.PLNumberLabel.text = [NSString stringWithFormat:@"%@%@",Str,Localized(@"commentCountTitle", nil)];
    _ReviewsNumberLabel.text = _PLNumberLabel.text;
    self.AHSTSBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
    self.AHSTSFirstBZPLNumberLabel.text = [NSString stringWithFormat:@"%@%@",self.CharpterCommentCount,Localized(@"commentCountTitle", nil)];
}

- (void)ClickOpenZDDY{
    if (self.autoBuyCheckBtn.selected == NO) {
        self.autoBuyCheckBtn.selected = YES;
        _autoImgV.image = [UIImage imageNamed:@"ReadBook_icon_autoXZ"];
    }else{
        self.autoBuyCheckBtn.selected = NO;
        _autoImgV.image = [UIImage imageNamed:@"ReadBook_icon_autoWXZ"];
    }
}

-(void)btnClick:(UIButton *)sender{
//    NSString *token = [UserDefaults objectForKey:kTokenKey];
//    if (token.length == 0) {
//        [self presentPopupWindowLoginPage];
//        return;
//    }
    switch (sender.tag) {
        case 0:
        {//去充值
            if (_delegate && [_delegate respondsToSelector:@selector(lsySubscribeViewGotoCharge)]) {
                [_delegate lsySubscribeViewGotoCharge];
            }
        }
            break;
        case 1:
        {//订阅本章
            if (_delegate && [_delegate respondsToSelector:@selector(lsySubscribeViewSubcribeCurrentChapter:WithAuto:)]) {
                if (self.autoBuyCheckBtn.selected == NO) {
                    [_delegate lsySubscribeViewSubcribeCurrentChapter:self.charpterModel WithAuto:@"0"];
                }else{
                    [_delegate lsySubscribeViewSubcribeCurrentChapter:self.charpterModel WithAuto:@"1"];
                }
            }
        }
            break;
        case 2:
        {//批量订阅
            if (_delegate && [_delegate respondsToSelector:@selector(lsySubscribeViewSubcribeBatchChapter)]) {
                [_delegate lsySubscribeViewSubcribeBatchChapter];
            }
        }
            break;
        case 3:
        {

        }
            break;
        case 4:
        {

        }
            break;
        case 5:
        {

        }
            break;
        default:
            break;
    }
}

-(UIImageView *)SayViewLeftImgView
{
    if (!_SayViewLeftImgView) {
        _SayViewLeftImgView = [[UIImageView alloc] init];

        UIImageView * img = [[UIImageView alloc]init];
        img.frame = CGRectMake(10,4,80,16);//中间文字背景图片
        img.image = [UIImage imageNamed:@"DuanPing_icon_PLQP_ZZYHSTitle"];
        [_SayViewLeftImgView addSubview:img];
    }
    return _SayViewLeftImgView;
}

-(UIImageView *)SayViewRightImgView
{
    if (!_SayViewRightImgView) {
        _SayViewRightImgView = [[UIImageView alloc] init];

        UIImageView * img = [[UIImageView alloc]init];
        img.frame = CGRectMake(-0.5,-0.5,30,30);//右边折角图片
        img.image = [UIImage imageNamed:@"DuanPing_icon_ZZYHSRight"];
        [_SayViewRightImgView addSubview:img];
    }
    return _SayViewRightImgView;
}

- (UIView *)AuthorHasSomethingToSayView{
    if (!_AuthorHasSomethingToSayView) {
        _AuthorHasSomethingToSayView = [[UIView alloc] init];
        _AuthorHasSomethingToSayView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
//        _AuthorHasSomethingToSayView.backgroundColor = [ZYHReadConfigManager sharedInstance].ZZYHSColor;
//        _AuthorHasSomethingToSayView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.10].CGColor;
//        _AuthorHasSomethingToSayView.layer.shadowOffset = CGSizeMake(0,0);
//        _AuthorHasSomethingToSayView.layer.shadowRadius = 10;
//        _AuthorHasSomethingToSayView.layer.shadowOpacity = 1;
        _AuthorHasSomethingToSayView.backgroundColor = [UIColor clearColor];
        _AuthorHasSomethingToSayView.layer.borderWidth = 1;
        _AuthorHasSomethingToSayView.layer.borderColor = HexStringColor(@"#C0BFBE").CGColor;
        _AuthorHasSomethingToSayView.layer.cornerRadius = 6;
        
        _AuthorHeadImgView = [[UIImageView alloc]init];
        _AuthorHeadImgView.frame = CGRectMake(14,13,24,24);
        _AuthorHeadImgView.layer.cornerRadius = 12;
        [_AuthorHasSomethingToSayView addSubview:_AuthorHeadImgView];

        _AuthorNameLabel = [[UILabel alloc] init];
        _AuthorNameLabel.frame = CGRectMake(46,17,screenWidth - 220,17);
        _AuthorNameLabel.font = [UIFont systemFontOfSize:12];
        [_AuthorHasSomethingToSayView addSubview:_AuthorNameLabel];
        
        [_AuthorHeadImgView loadAvatarImageWithUrl:_SonBookMessageModel.avatar placeHolder:@"avatar_default"];
        _AuthorNameLabel.text = _SonBookMessageModel.author;
        
        _AuthorSayFirstPageLabel = [[UILabel alloc] init];
        _AuthorSayFirstPageLabel.frame = CGRectMake(16,47,screenWidth - 72,20);
        _AuthorSayFirstPageLabel.font = [UIFont systemFontOfSize:14];
        _AuthorSayFirstPageLabel.numberOfLines = 0;
        [_AuthorHasSomethingToSayView addSubview:_AuthorSayFirstPageLabel];
        
        [self.AuthorSayFirstPageLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AuthorHasSomethingToSayView).offset(48);
            make.centerX.equalTo(self.AuthorHasSomethingToSayView);
            make.width.equalTo(LL_ScreenWidth-70);
        }];
        
        _AFLineView = [[UIView alloc]init];
        _AFLineView.backgroundColor = HexStringColor(@"#C0BFBE");
        [_AuthorHasSomethingToSayView addSubview:_AFLineView];
        
        _AHSTSFirstBZPLLabel = [[UILabel alloc]init];
        _AHSTSFirstBZPLLabel.font = [UIFont systemFontOfSize:14];
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLLabel];
        
        _AHSTSFirstBZPLNumberLabel = [[UILabel alloc]init];
        _AHSTSFirstBZPLNumberLabel.font = [UIFont systemFontOfSize:12];
        _AHSTSFirstBZPLNumberLabel.textAlignment = 2;
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLNumberLabel];
        
        _AHSTSFirstBZPLRightImgV = [[UIImageView alloc]init];
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLRightImgV];
        
        _AHSTSFirstBZPLRightBtn = [[UIButton alloc]init];
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLRightBtn];
        [_AHSTSFirstBZPLRightBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
        self.AHSTSFirstBZPLRightImgV.image = [UIImage imageNamed:@"DuanPing_icon_GDPL"];
        self.AHSTSFirstBZPLLabel.text = Localized(@"ReadBenZhangPLTitle", nil);
        self.AFLineView.hidden = YES;
        self.AHSTSFirstBZPLLabel.hidden = YES;
        self.AHSTSFirstBZPLNumberLabel.hidden = YES;
        self.AHSTSFirstBZPLRightImgV.hidden = YES;
        self.AHSTSFirstBZPLRightBtn.hidden = YES;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _AuthorNameLabel.textColor = UIColorFromRGB(0xFFFFFF);
            _AuthorSayFirstPageLabel.textColor = UIColorFromRGB(0xFFFFFF);
            _AHSTSFirstBZPLLabel.textColor = HexStringColor(@"#FFFFFF");
            _AHSTSFirstBZPLNumberLabel.textColor = HexStringColor(@"#888888");
        }else{
            _AuthorNameLabel.textColor = HexStringColor(@"#27231B");
            _AuthorSayFirstPageLabel.textColor = HexStringColor(@"#27231B");
            _AHSTSFirstBZPLLabel.textColor = HexStringColor(@"#27231B");
            _AHSTSFirstBZPLNumberLabel.textColor = HexStringColor(@"#888888");
        }
    }
    return _AuthorHasSomethingToSayView;
}

- (void)UpdateXuXianWithAtt:(NSAttributedString *)text{
    for (int i = 0; i<[self getNumberOfLinesWithText:text andLabelWidth:LL_ScreenWidth-70]; i++) {
        UIView * FirstView = [[UIView alloc]init];
        FirstView.frame = CGRectMake(0, 22+26.5*i, self.AuthorSayFirstPageLabel.ZH_width, 1);
        [self.AuthorSayFirstPageLabel addSubview:FirstView];
        [FirstView drawLineOfDashByCAShapeLayer:FirstView lineLength:3 lineSpacing:3 lineColor:HexStringColor(@"#C3C3C3") lineDirection:YES];
    }
}

- (UIView *)AuthorHasSomethingToSayContentView{
    if (!_AuthorHasSomethingToSayContentView) {
        _AuthorHasSomethingToSayContentView = [[UIView alloc] init];
        _AuthorHasSomethingToSayContentView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
//        _AuthorHasSomethingToSayContentView.backgroundColor = [ZYHReadConfigManager sharedInstance].ZZYHSColor;
//        _AuthorHasSomethingToSayContentView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.10].CGColor;
//        _AuthorHasSomethingToSayContentView.layer.shadowOffset = CGSizeMake(0,0);
//        _AuthorHasSomethingToSayContentView.layer.shadowRadius = 10;
//        _AuthorHasSomethingToSayContentView.layer.shadowOpacity = 1;
        _AuthorHasSomethingToSayContentView.backgroundColor = [UIColor clearColor];
        _AuthorHasSomethingToSayContentView.layer.borderWidth = 1;
        _AuthorHasSomethingToSayContentView.layer.borderColor = HexStringColor(@"#C0BFBE").CGColor;
        _AuthorHasSomethingToSayContentView.layer.cornerRadius = 6;
        
        _AuthorSayLastPageLabel = [[UILabel alloc] init];
        _AuthorSayLastPageLabel.frame = CGRectMake(16,18,screenWidth - 72,20);
        _AuthorSayLastPageLabel.font = [UIFont systemFontOfSize:14];
        _AuthorSayLastPageLabel.numberOfLines = 0;
        [_AuthorHasSomethingToSayContentView addSubview:_AuthorSayLastPageLabel];
        
        [_AuthorSayLastPageLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AuthorHasSomethingToSayContentView).offset(18);
            make.centerX.equalTo(self.AuthorHasSomethingToSayContentView);
            make.width.equalTo(LL_ScreenWidth-70);
        }];
        
        
        
        _ALLineView = [[UIView alloc]init];
        _ALLineView.backgroundColor = HexStringColor(@"#C0BFBE");
        [_AuthorHasSomethingToSayContentView addSubview:_ALLineView];
        
        _AHSTSBZPLLabel = [[UILabel alloc]init];
        _AHSTSBZPLLabel.font = [UIFont systemFontOfSize:14];
        [_AuthorHasSomethingToSayContentView addSubview:_AHSTSBZPLLabel];
        
        _AHSTSBZPLNumberLabel = [[UILabel alloc]init];
        _AHSTSBZPLNumberLabel.font = [UIFont systemFontOfSize:12];
        _AHSTSBZPLNumberLabel.textAlignment = 2;
        [_AuthorHasSomethingToSayContentView addSubview:_AHSTSBZPLNumberLabel];
        
        _AHSTSBZPLRightImgV = [[UIImageView alloc]init];
        [_AuthorHasSomethingToSayContentView addSubview:_AHSTSBZPLRightImgV];
        
        _AHSTSBZPLRightBtn = [[UIButton alloc]init];
        [_AuthorHasSomethingToSayContentView addSubview:_AHSTSBZPLRightBtn];
        [_AHSTSFirstBZPLRightBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
        self.AHSTSBZPLRightImgV.image = [UIImage imageNamed:@"DuanPing_icon_GDPL"];
        self.AHSTSBZPLLabel.text = Localized(@"ReadBenZhangPLTitle", nil);
        self.ALLineView.hidden = YES;
        self.AHSTSBZPLLabel.hidden = YES;
        self.AHSTSBZPLNumberLabel.hidden = YES;
        self.AHSTSBZPLRightImgV.hidden = YES;
        self.AHSTSBZPLRightBtn.hidden = YES;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _AuthorSayLastPageLabel.textColor = HexStringColor(@"#FFFFFF");
            _AHSTSBZPLLabel.textColor = HexStringColor(@"#FFFFFF");
            _AHSTSBZPLNumberLabel.textColor = HexStringColor(@"#888888");
        }else{
            _AuthorSayLastPageLabel.textColor = HexStringColor(@"#27231B");
            _AHSTSBZPLLabel.textColor = HexStringColor(@"#27231B");
            _AHSTSBZPLNumberLabel.textColor = HexStringColor(@"#888888");
        }
    }
    return _AuthorHasSomethingToSayContentView;
}

- (void)UpdateContentXuXianWithAtt:(NSAttributedString *)text{
    
    dispatch_async(dispatch_get_main_queue(), ^{
        for (int i = 0; i<[self getNumberOfLinesWithText:text andLabelWidth:LL_ScreenWidth-70]; i++) {
            UIView * FirstView = [[UIView alloc]init];
            FirstView.frame = CGRectMake(14, 18+22+26.5*i, LL_ScreenWidth-70, 1);
            [FirstView drawLineOfDashByCAShapeLayer:FirstView lineLength:3 lineSpacing:3 lineColor:HexStringColor(@"#C3C3C3") lineDirection:YES];
            [self.AuthorHasSomethingToSayContentView addSubview:FirstView];
        }
    });
}

//获取文本行数
- (long)getNumberOfLinesWithText:(NSAttributedString *)text andLabelWidth:(CGFloat)width {
    CTFramesetterRef framesetter = CTFramesetterCreateWithAttributedString((CFAttributedStringRef)text);
    CGMutablePathRef Path = CGPathCreateMutable();
    CGPathAddRect(Path, NULL ,CGRectMake(0 , 0 , width, INT_MAX));
    CTFrameRef frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(0, 0), Path, NULL);
    // 得到字串在frame中被自动分成了多少个行。
    CFArrayRef rows = CTFrameGetLines(frame);
    // 实际行数
    long numberOfLines = CFArrayGetCount(rows);
    CFRelease(frame);
    CGPathRelease(Path);
    CFRelease(framesetter);
    return numberOfLines;
}

- (UIView *)ThisChapterReviewsView{
    if (!_ThisChapterReviewsView) {
        _ThisChapterReviewsView = [[UIView alloc] init];
        _ThisChapterReviewsView.layer.cornerRadius = 18;
        _ThisChapterReviewsView.userInteractionEnabled = YES;
        

        _ThisChapterBZPLLAb = [[UILabel alloc] init];
        _ThisChapterBZPLLAb.frame = CGRectMake(14,0,100,36);
        _ThisChapterBZPLLAb.font = [UIFont systemFontOfSize:14];
        _ThisChapterBZPLLAb.textColor = UIColorFromRGB(0x27231B);
        _ThisChapterBZPLLAb.text = Localized(@"ReadBenZhangPLTitle", nil);
        [_ThisChapterReviewsView addSubview:_ThisChapterBZPLLAb];
        
        _ReviewsNumberLabel = [[UILabel alloc] init];
        _ReviewsNumberLabel.frame = CGRectMake(114,0,screenWidth - 42-114-28,36);
        _ReviewsNumberLabel.font = [UIFont systemFontOfSize:12];
        _ReviewsNumberLabel.textColor = UIColorFromRGB(0x888888);
        _ReviewsNumberLabel.textAlignment = 2;
        _ReviewsNumberLabel.text = _PLNumberLabel.text;
        [_ThisChapterReviewsView addSubview:_ReviewsNumberLabel];
        
        UIImageView * RightImg = [[UIImageView alloc]init];
        RightImg.frame = CGRectMake(screenWidth - 42-13-16,10,16,16);
        [_ThisChapterReviewsView addSubview:RightImg];

        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _ThisChapterReviewsView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.03];
            _ThisChapterBZPLLAb.textColor = UIColorFromRGB(0xFFFFFF);
            RightImg.image = [UIImage imageNamed:@"DuanPing_icon_GDPL"];
        }else{
            _ThisChapterReviewsView.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.03];
            _ThisChapterBZPLLAb.textColor = UIColorFromRGB(0x27231B);
            RightImg.image = [UIImage imageNamed:@"DuanPing_icon_GDPL"];
        }
        
    }
    return _ThisChapterReviewsView;
}

- (UIButton *)ThisChapterBZPLRightBtn{
    if (!_ThisChapterBZPLRightBtn){
        _ThisChapterBZPLRightBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 0, 0)];
        _ThisChapterBZPLRightBtn.backgroundColor = [UIColor clearColor];
        _ThisChapterBZPLRightBtn.userInteractionEnabled = YES;
        [_ThisChapterBZPLRightBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _ThisChapterBZPLRightBtn;
}

- (UIView *)PopTanChuView {
    if (!_PopTanChuView) {
        _PopTanChuView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 235, 53)];
        _PopTanChuView.backgroundColor = HexStringColor(@"#333333");
        _PopTanChuView.layer.cornerRadius = 6;

        _PopTanChuJTImgView = [[UIImageView alloc]init];
        _PopTanChuJTImgView.image = [UIImage imageNamed:@"DuanPing_icon_JianTou"];
        _PopTanChuJTImgView.frame = CGRectMake(107, -10, 21, 20);
        [_PopTanChuView addSubview:_PopTanChuJTImgView];
        
        UIImageView * Icon = [[UIImageView alloc]init];
        Icon.frame = CGRectMake(25, 4+5, 20, 20);
        Icon.image = [UIImage imageNamed:@"DuanPing_icon_PL"];
        [_PopTanChuView addSubview:Icon];
        
        UILabel * TLab = [[UILabel alloc]init];
        TLab.text = Localized(@"评论", nil);
        TLab.textAlignment = 1;
        TLab.frame = CGRectMake(10, 22+5, 50, 17);
        TLab.font = kFont(12);
        TLab.textColor = [UIColor whiteColor];
        [_PopTanChuView addSubview:TLab];
        
        UIButton *ClickBtn = [[UIButton alloc]init];
        ClickBtn.frame = CGRectMake(10, 0+5, 50, 43);
        [ClickBtn addTarget:self action:@selector(ClickPLBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopTanChuView addSubview:ClickBtn];
        
        UIImageView * Icon2 = [[UIImageView alloc]init];
        Icon2.frame = CGRectMake(80, 4+5, 20, 20);
        Icon2.image = [UIImage imageNamed:@"DuanPing_icon_PY"];
        [_PopTanChuView addSubview:Icon2];
        
        UILabel * TLab2 = [[UILabel alloc]init];
        TLab2.text = Localized(@"配音", nil);
        TLab2.textAlignment = 1;
        TLab2.frame = CGRectMake(65, 22+5, 50, 17);
        TLab2.font = kFont(12);
        TLab2.textColor = [UIColor whiteColor];
        [_PopTanChuView addSubview:TLab2];
        
        UIButton *ClickBtn2 = [[UIButton alloc]init];
        ClickBtn2.frame = CGRectMake(65, 0+5, 50, 43);
        [ClickBtn2 addTarget:self action:@selector(ClickPYBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopTanChuView addSubview:ClickBtn2];
        
        
        UIImageView * Icon3 = [[UIImageView alloc]init];
        Icon3.frame = CGRectMake(135, 4+5, 20, 20);
        Icon3.image = [UIImage imageNamed:@"DuanPing_icon_FX"];
        [_PopTanChuView addSubview:Icon3];
        
        UILabel * TLab3 = [[UILabel alloc]init];
        TLab3.text = Localized(@"分享", nil);
        TLab3.textAlignment = 1;
        TLab3.frame = CGRectMake(120, 22+5, 50, 17);
        TLab3.font = kFont(12);
        TLab3.textColor = [UIColor whiteColor];
        [_PopTanChuView addSubview:TLab3];
        
        UIButton *ClickBtn3 = [[UIButton alloc]init];
        ClickBtn3.frame = CGRectMake(120, 0+5, 50, 43);
        [ClickBtn3 addTarget:self action:@selector(ClickFXBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopTanChuView addSubview:ClickBtn3];
        
        UIImageView * Icon4 = [[UIImageView alloc]init];
        Icon4.frame = CGRectMake(190, 4+5, 20, 20);
        Icon4.image = [UIImage imageNamed:@"DuanPing_icon_DS"];
        [_PopTanChuView addSubview:Icon4];
        
        UILabel * TLab4 = [[UILabel alloc]init];
        TLab4.text = Localized(@"打赏", nil);
        TLab4.textAlignment = 1;
        TLab4.frame = CGRectMake(175, 22+5, 50, 17);
        TLab4.font = kFont(12);
        TLab4.textColor = [UIColor whiteColor];
        [_PopTanChuView addSubview:TLab4];
    
        UIButton *ClickBtn4 = [[UIButton alloc]init];
        ClickBtn4.frame = CGRectMake(175, 0+5, 50, 43);
        [ClickBtn4 addTarget:self action:@selector(ClickDSBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopTanChuView addSubview:ClickBtn4];
    }
    return _PopTanChuView;
}


//-(void)setTimer
//{
//    if (_is12Hour){
//        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//        dateFormatter.AMSymbol = @"上午";
//        dateFormatter.PMSymbol = @"下午";
//        [dateFormatter setDateFormat:@"aaah:mm"];
//        [dateFormatter setCalendar:[NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian]];
//        NSString *str = [dateFormatter stringFromDate:[NSDate date]];
//        self.timeLabel.text = str;
//    } else{
//        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
//        [dateFormatter setDateFormat:@"H:mm"];
//        [dateFormatter setCalendar:[NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian]];
//        NSString *str = [dateFormatter stringFromDate:[NSDate date]];
//        self.timeLabel.text = str;
//    }
//}
//
//- (BOOL)is12HourFormat{
//    NSString *formatStringForHours = [NSDateFormatter dateFormatFromTemplate:@"j" options:0 locale:[NSLocale currentLocale]];
//    NSRange containsA =[formatStringForHours rangeOfString:@"a"];
//    BOOL hasAMPM =containsA.location != NSNotFound;
//    return hasAMPM;
//}
//-(void)setBatteryLevel{
//    UIDevice *device = [UIDevice currentDevice];
//    device.batteryMonitoringEnabled = YES;
//    [self.battery setBatteryValue:(int)(device.batteryLevel*100)];
//}

//-(void)didChangeBatteryLevel:(NSNotification *)notification{
//    [self setBatteryLevel];
//}

-(void)dealloc{
    [_timer invalidate];
    _timer = nil;
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


@end
