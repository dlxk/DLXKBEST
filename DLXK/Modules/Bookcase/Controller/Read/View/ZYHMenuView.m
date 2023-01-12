//
//  ZYHMenuView.m
//  DLXK
//
//  Created by dlxk on 2021/6/15.
//

#import "ZYHMenuView.h"
#import "ZYHBottomMenuView.h"
#import "ZYHTopMenuView.h"
#import "AppDelegate.h"
#import "YDSlider.h"
#define AnimationDelay 0.3f
#define TopViewHeight 0//64.0f
#define BottomViewHeight (130.0f + ([AppDelegate getStatusHeight] > 20 ? 34.0 : 0))

@interface ZYHMenuView ()<ZYHMenuViewDelegate,ZYHThemeViewDelegate>

@property (nonatomic,strong) ZYHTopMenuView *topView;

@property (nonatomic,strong) ZYHBottomMenuView *bottomView;

@property (nonatomic,strong) UIView *ClickHidView;

@property (nonatomic,strong) UIView *SettingView;

@property (nonatomic,strong) UILabel *LDLab;
@property (nonatomic,strong) YDSlider *LDslider;

@property (nonatomic,strong) UILabel *ZHLab;
@property (nonatomic,strong) UILabel *fontNameLab;
@property (nonatomic,strong) UIView *FNBgView;
@property (nonatomic,strong) UIImageView *fontImgView;

@property (nonatomic,strong) UIButton *increaseFont;
@property (nonatomic,strong) UIButton *decreaseFont;
@property (nonatomic,strong) UILabel *fontLab;
/** 快速加减定时器*/
@property (nonatomic, strong) NSTimer *timer;

@property (nonatomic,strong) UILabel *HJJLab;
@property(nonatomic, strong)UIButton *OHJJBtn;
@property(nonatomic, strong)UIButton *THJJBtn;
@property(nonatomic, strong)UIButton *ThreeHJJBtn;

@property (nonatomic,strong) UILabel *BJLab;
@property (nonatomic,strong) ZYHThemeView *themeView;

@property (nonatomic,strong) UILabel *FYLab;
@property (nonatomic,strong) UIButton *FZTypeBtn;
@property (nonatomic,strong) UIButton *FGTypeBtn;
@property (nonatomic,strong) UIButton *HDTypeBtn;
@property (nonatomic,strong) UIButton *GDTypeBtn;



@property (nonatomic,strong) UIView *TopMorePopView;
@property (nonatomic,strong) UIImageView *TopMorePopBGimage;
@property (nonatomic,strong) UIButton *ZDDYBtn;//自动订阅

@property (nonatomic,strong) UIView *JRSJBGView;//加入书架背景
@property (nonatomic,strong) UIButton *JRSJBtn;//加入书架
@property (nonatomic,strong) UIView *WLineLab;
@property (nonatomic,strong) UIView *WLineLab22;
@property (nonatomic,strong) UIView *WLineLab33;

@property (nonatomic,strong) UIView *OpenListenView;//从书籍详情页进入听书
@end

@implementation ZYHMenuView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setup];
    }
    return self;
}

-(void)setup
{
    self.backgroundColor = [UIColor clearColor];
    [self addSubview:self.topView];
    [self addSubview:self.bottomView];
    [self addSubview:self.ClickHidView];
    [self addSubview:self.JRSJBGView];
    [self addSubview:self.OpenListenView];
    [self.ClickHidView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hiddenSelf)]];
    [self refreshBlackView];
}

- (void)refreshZYHTheme{
    [self refreshBlackView];
}

- (void)refreshBlackView{
    [self.topView refreshZYHTopMenuView];
    [self.bottomView refreshView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _WLineLab.backgroundColor = HexStringColor(@"#303030");
        _WLineLab22.backgroundColor = HexStringColor(@"#303030");
        _WLineLab33.backgroundColor = HexStringColor(@"#303030");
    }else{
        _WLineLab.backgroundColor = HexStringColor(@"#F5F5F5");
        _WLineLab22.backgroundColor = HexStringColor(@"#F5F5F5");
        _WLineLab33.backgroundColor = HexStringColor(@"#F5F5F5");
    }
    self.increaseFont.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_FontZJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [self.increaseFont.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
    self.decreaseFont.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_FontJS"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [self.decreaseFont.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
    
    self.OHJJBtn.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_hjj"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [self.OHJJBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor];
    self.THJJBtn.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_hjjThree"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [self.THJJBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor];
    self.ThreeHJJBtn.imageView.image = [[UIImage imageNamed:@"ShortRead_icon_hjjTwo"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [self.ThreeHJJBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor];
    
    [_increaseFont setImage:[[UIImage imageNamed:@"ShortRead_icon_FontZJ"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _increaseFont.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
    [_decreaseFont setImage:[[UIImage imageNamed:@"ShortRead_icon_FontJS"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _decreaseFont.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
    
    [_OHJJBtn setImage:[[UIImage imageNamed:@"ShortRead_icon_hjj"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _OHJJBtn.tintColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
    [_THJJBtn setImage:[[UIImage imageNamed:@"ShortRead_icon_hjjThree"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _THJJBtn.tintColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
    [_ThreeHJJBtn setImage:[[UIImage imageNamed:@"ShortRead_icon_hjjTwo"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _ThreeHJJBtn.tintColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;

    [_FZTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
    [_FZTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
    [_FGTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
    [_FGTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
    [_HDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
    [_HDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
    [_GDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
    [_GDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
    
    if ([ZYHReadConfigManager sharedInstance].lineSpace == 1) {
        _OHJJBtn.layer.borderWidth = 1;
        _THJJBtn.layer.borderWidth = 1.5;
        _ThreeHJJBtn.layer.borderWidth = 1;
        _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    }else if ([ZYHReadConfigManager sharedInstance].lineSpace == 0.5) {
        _OHJJBtn.layer.borderWidth = 1.5;
        _THJJBtn.layer.borderWidth = 1;
        _ThreeHJJBtn.layer.borderWidth = 1;
        _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    }else {
        _OHJJBtn.layer.borderWidth = 1;
        _THJJBtn.layer.borderWidth = 1;
        _ThreeHJJBtn.layer.borderWidth = 1.5;
        _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        
        if ([ZYHReadConfigManager sharedInstance].lineSpace == 1) {
            _OHJJBtn.layer.borderWidth = 1;
            _THJJBtn.layer.borderWidth = 1.5;
            _ThreeHJJBtn.layer.borderWidth = 1;
            _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _THJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        }else if ([ZYHReadConfigManager sharedInstance].lineSpace == 0.5) {
            _OHJJBtn.layer.borderWidth = 1.5;
            _THJJBtn.layer.borderWidth = 1;
            _ThreeHJJBtn.layer.borderWidth = 1;
            _OHJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        }else {
            _OHJJBtn.layer.borderWidth = 1;
            _THJJBtn.layer.borderWidth = 1;
            _ThreeHJJBtn.layer.borderWidth = 1.5;
            _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        }
        
        _topView.backgroundColor = [ZYHReadConfigManager sharedInstance].TCBGColor;
        [_topView refreshZYHTopMenuView];
        _JRSJBGView.backgroundColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        [_JRSJBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        
        _SettingView.backgroundColor = [ZYHReadConfigManager sharedInstance].TCBGColor;
        _LDLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _ZHLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _HJJLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _BJLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _FYLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        
        
        _LDslider.minimumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderLeftColor;
        _LDslider.maximumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        [_LDslider setThumbImage:[self thumbImage] forState:UIControlStateNormal];
        [_LDslider setThumbImage:[self thumbImage] forState:UIControlStateHighlighted];
        
        _fontLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _increaseFont.backgroundColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        _decreaseFont.backgroundColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        
        _FNBgView.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _fontNameLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _fontImgView.image = [[UIImage imageNamed:@"zwy_btn_FontRight"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        _fontImgView.tintColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        
        _themeView.backgroundColor = [ZYHReadConfigManager sharedInstance].TCBGColor;
        
        _FZTypeBtn.layer.borderWidth = 1;
        _FGTypeBtn.layer.borderWidth = 1;
        _HDTypeBtn.layer.borderWidth = 1;
        _GDTypeBtn.layer.borderWidth = 1;
        _FZTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _FGTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _HDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _GDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        
        if ([ZYHReadConfigManager sharedInstance].pageType == ZYHRealTypePage) {
            _FZTypeBtn.layer.borderWidth = 1.5;
            _FZTypeBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _FZTypeBtn.selected = YES;
        }else if ([ZYHReadConfigManager sharedInstance].pageType == ZYHCoverPage) {
            _FGTypeBtn.layer.borderWidth = 1.5;
            _FGTypeBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _FGTypeBtn.selected = YES;
        }else if ([ZYHReadConfigManager sharedInstance].pageType == ZYHSliderPage) {
            _HDTypeBtn.layer.borderWidth = 1.5;
            _HDTypeBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _HDTypeBtn.selected = YES;
        }else {
            _GDTypeBtn.layer.borderWidth = 1.5;
            _GDTypeBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            _GDTypeBtn.selected = YES;
        }
        

        _TopMorePopBGimage.image = [UIImage imageNamed:@"TopMoreBtn_Click_DarkBGImg"];
        
        
    }else{
        _topView.backgroundColor = [ZYHReadConfigManager sharedInstance].TCBGColor;
        [_topView refreshZYHTopMenuView];
        _JRSJBGView.backgroundColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        [_JRSJBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        
        _SettingView.backgroundColor = [ZYHReadConfigManager sharedInstance].TCBGColor;
        _LDLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _ZHLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _HJJLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _BJLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _FYLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        
        _LDslider.minimumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderLeftColor;
        _LDslider.maximumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        [_LDslider setThumbImage:[self thumbImage] forState:UIControlStateNormal];
        [_LDslider setThumbImage:[self thumbImage] forState:UIControlStateHighlighted];
        
        _fontLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _increaseFont.backgroundColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        _decreaseFont.backgroundColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        
        _FNBgView.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _fontNameLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _fontImgView.image = [[UIImage imageNamed:@"zwy_btn_FontRight"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        _fontImgView.tintColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        
        _themeView.backgroundColor = [ZYHReadConfigManager sharedInstance].TCBGColor;
        
        _FZTypeBtn.layer.borderWidth = 1;
        _FGTypeBtn.layer.borderWidth = 1;
        _HDTypeBtn.layer.borderWidth = 1;
        _GDTypeBtn.layer.borderWidth = 1;
        _FZTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _FGTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _HDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        _GDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        
        if ([ZYHReadConfigManager sharedInstance].pageType == ZYHRealTypePage) {
            _FZTypeBtn.layer.borderWidth = 1.5;
            _FZTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _FZTypeBtn.selected = YES;
        }else if ([ZYHReadConfigManager sharedInstance].pageType == ZYHCoverPage) {
            _FGTypeBtn.layer.borderWidth = 1.5;
            _FGTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _FGTypeBtn.selected = YES;
        }else if ([ZYHReadConfigManager sharedInstance].pageType == ZYHSliderPage) {
            _HDTypeBtn.layer.borderWidth = 1.5;
            _HDTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _HDTypeBtn.selected = YES;
        }else {
            _GDTypeBtn.layer.borderWidth = 1.5;
            _GDTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _GDTypeBtn.selected = YES;
        }
        
        _TopMorePopBGimage.image = [UIImage imageNamed:@"TopMoreBtn_Click_BGImg"];
    }
}


- (void)setNowChapterDetailsModel:(BookChapterDetailsModel *)NowChapterDetailsModel{
    _NowChapterDetailsModel = NowChapterDetailsModel;
    
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.NowReadbookDetaModel._id];
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
            _JRSJBGView.hidden = YES;
        }else{
            _JRSJBGView.hidden = NO;
        }
    }else{
        _JRSJBGView.hidden = NO;
    }

    self.bottomView.charpterIDsArr = self.charpterIDsArr;
    self.bottomView.charpterDBs = self.charpterDBs;
    self.bottomView.Nowpage = self.Nowpage;
    self.bottomView.NowChapterDetailsModel = self.NowChapterDetailsModel;
}

#pragma mark - ZYHBottomMenuViewDelegate

-(void)menuViewInvokeCatalog:(ZYHBottomMenuView *)bottomMenu
{
    if ([self.delegate respondsToSelector:@selector(menuViewInvokeCatalog:)]) {
        [self.delegate menuViewInvokeCatalog:bottomMenu];
    }
}

-(void)menuViewJumpChapter:(NSUInteger)chapter page:(NSUInteger)page
{
    if ([self.delegate respondsToSelector:@selector(menuViewJumpChapter:page:)]) {
        [self.delegate menuViewJumpChapter:chapter page:page];
    }
}

-(void)gotoNight{
    if ([self.delegate respondsToSelector:@selector(gotoNight)]) {
        [self.delegate gotoNight];
    }
    [self refreshBlackView];
}

-(void)gotoSetting{
    if ([self.delegate respondsToSelector:@selector(gotoSetting)]) {
        [self.delegate gotoSetting];
    }
    self.OpenListenView.hidden = YES;
    [self addSubview:self.SettingView];
    [self refreshBlackView];
    
    if ([ZYHReadConfigManager sharedInstance].fontName.length>0) {
        _fontNameLab.text = [ZYHReadConfigManager sharedInstance].LookfontName;
    }else{
        _fontNameLab.text = NSLocalizedStringForKey(@"fontDefaultTitle", nil);
    }
    [UIView animateWithDuration:AnimationDelay animations:^{
        self.bottomView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,BottomViewHeight);
    } completion:^(BOOL finished) {
        self.bottomView.isSetting = NO;
    }];
    [UIView animateWithDuration:AnimationDelay animations:^{
        self.SettingView.frame = CGRectMake(0, ViewSize(self).height-274-LL_TabbarSafeBottomMargin, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);
    } completion:^(BOOL finished) {
        self.bottomView.isSetting = NO;
    }];
}

- (void)gotoCache{
    if ([self.delegate respondsToSelector:@selector(gotoCache)]) {
        [self.delegate gotoCache];
    }
    [self.topView refreshZYHTopMenuView];
}

-(void)gotoTopLeftBack{
    if ([self.delegate respondsToSelector:@selector(gotoTopLeftBack)]) {
        [self.delegate gotoTopLeftBack];
    }
}
-(void)gotoGiftView{
    if ([self.delegate respondsToSelector:@selector(gotoGiftView)]) {
        [self.delegate gotoGiftView];
    }
    [self.topView refreshZYHTopMenuView];
}
-(void)gotoPLView{
    [self.topView refreshZYHTopMenuView];
    self.TopMorePopView.alpha = 0;
    [UIView animateWithDuration:AnimationDelay animations:^{
        self.topView.frame = CGRectMake(0, -LL_StatusBarAndNavigationBarHeight, ViewSize(self).width,LL_StatusBarAndNavigationBarHeight);
        self.bottomView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,BottomViewHeight);
        if (self.bottomView.isSetting) {
            self.SettingView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);
        }else{
            self.SettingView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);

        }
    } completion:^(BOOL finished) {
        self.hidden = YES;
        self.bottomView.isSetting = NO;
    }];
    if ([self.delegate respondsToSelector:@selector(gotoPLView)]) {
        [self.delegate gotoPLView];
    }
    [self.topView refreshZYHTopMenuView];
}


- (void)gotoMoreSetting{
    if ([self.delegate respondsToSelector:@selector(gotoMoreSetting)]) {
        [self.delegate gotoMoreSetting];
    }
    [self.topView refreshZYHTopMenuView];
}
#pragma mark 打开顶部更多
-(void)gotoTopMoreView{
    [self.topView refreshZYHTopMenuView];
    if (self.TopMorePopView.alpha == 1) {
        self.backgroundColor = [UIColor clearColor];
        [UIView animateWithDuration:0.3 animations:^{
            self.TopMorePopView.alpha = 0;
            self.TopMorePopView.transform = CGAffineTransformMakeScale(0.01, 0.01);
        } completion:^(BOOL finished) {
            self.TopMorePopView.alpha = 0.0f;
            self.TopMorePopView.transform = CGAffineTransformIdentity;
        }];
    }else{
        self.backgroundColor = UIColorFromRGBALPHA(0x000000,0.5);
        [self addSubview:self.TopMorePopView];
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]];
        if (bookRLMObj.AutoOpen == YES) {
            _ZDDYBtn.selected = YES;
            [_ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYOpen"] forState:UIControlStateNormal];
        }else{
            _ZDDYBtn.selected = NO;
            [_ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYClose"] forState:UIControlStateNormal];
        }
        _TopMorePopView.frame = CGRectMake(ViewSize(self).width-118-16, self.topView.ZH_bottom, 118,185);
        [self refreshBlackView];
        
        self.TopMorePopView.alpha = 0;
        self.TopMorePopView.transform = CGAffineTransformMakeScale(0.01, 0.01);
        [UIView animateWithDuration:0.3 animations:^{
            self.TopMorePopView.alpha = 1;
            self.TopMorePopView.transform = CGAffineTransformMakeScale(1.05, 1.05);
        } completion:^(BOOL finished) {
            [UIView animateWithDuration:0.1 animations:^{
                self.TopMorePopView.alpha = 1;
                self.TopMorePopView.transform = CGAffineTransformMakeScale(1, 1);
            } completion:^(BOOL finished) {
                
            }];
        }];
    }
}

#pragma mark -隐藏显示

-(void)hiddenSelf
{
    [self hiddenAnimation:YES];
}

-(void)showAnimation:(BOOL)animation
{
    self.hidden = NO;
    [self.topView refreshZYHTopMenuView];
    [UIView animateWithDuration:animation?AnimationDelay:0 animations:^{
        self.topView.frame = CGRectMake(0, 0, ViewSize(self).width,LL_StatusBarAndNavigationBarHeight);
        self.bottomView.frame = CGRectMake(0, ViewSize(self).height - BottomViewHeight, ViewSize(self).width,BottomViewHeight);
    } completion:^(BOOL finished) {
        self.ClickHidView.frame = CGRectMake(0, self.topView.ZH_bottom, LL_ScreenWidth,ViewSize(self).height- BottomViewHeight-self.topView.ZH_bottom);
        
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            self.topView.FDownloadBtn.hidden = YES;
            self.topView.TGiftBtn.hidden = YES;
            self.OpenListenView.hidden = YES;
        }else{
            self.topView.FDownloadBtn.hidden = NO;
            self.topView.TGiftBtn.hidden = NO;
            self.OpenListenView.hidden = NO;
        }
    }];
    if ([self.delegate respondsToSelector:@selector(menuViewDidAppear:)]) {
        [self.delegate menuViewDidAppear:self];
    }
}

-(void)hiddenAnimation:(BOOL)animation
{
    if (self.TopMorePopView.alpha == 1) {
        self.backgroundColor = [UIColor clearColor];
        [UIView animateWithDuration:0.3 animations:^{
            self.TopMorePopView.alpha = 0;
            self.TopMorePopView.transform = CGAffineTransformMakeScale(0.01, 0.01);
        } completion:^(BOOL finished) {
            self.TopMorePopView.alpha = 0.0f;
            self.TopMorePopView.transform = CGAffineTransformIdentity;
            self.TopMorePopView = nil;
        }];
    }else{
        [UIView animateWithDuration:animation?AnimationDelay:0 animations:^{
            self.topView.frame = CGRectMake(0, -LL_StatusBarAndNavigationBarHeight, ViewSize(self).width,LL_StatusBarAndNavigationBarHeight);
            self.bottomView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,BottomViewHeight);
            if (self.bottomView.isSetting) {
                self.SettingView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);
            }else{
                self.SettingView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);

            }
        } completion:^(BOOL finished) {
            self.hidden = YES;
            self.bottomView.isSetting = NO;
        }];
        if ([self.delegate respondsToSelector:@selector(menuViewDidHidden:)]) {
            [self.delegate menuViewDidHidden:self];
        }
    }
}

-(void)layoutSubviews
{
    [super layoutSubviews];
    
    if (_bottomView.isSetting) {
        _bottomView.frame = CGRectMake(0, screenHeight, screenWidth,BottomViewHeight);
    }else{
        _bottomView.frame = CGRectMake(0, ViewSize(self).height - BottomViewHeight, ViewSize(self).width,BottomViewHeight);
    }
}

#pragma mark -
-(ZYHTopMenuView *)topView
{
    if (!_topView) {
        _topView = [[ZYHTopMenuView alloc] init];
        _topView.delegate = self;
    }
    return _topView;
}

-(ZYHBottomMenuView *)bottomView
{
    if (!_bottomView) {
        _bottomView = [[ZYHBottomMenuView alloc] init];
        _bottomView.delegate = self;
    }
    return _bottomView;
}

- (UIView *)ClickHidView{
    if (!_ClickHidView) {
        _ClickHidView = [[UIView alloc] init];
        _ClickHidView.backgroundColor = [UIColor clearColor];
        
    }
    return _ClickHidView;
}


- (UIView *)JRSJBGView{
    if (!_JRSJBGView) {
        _JRSJBGView = [[UIView alloc] init];
        _JRSJBGView.backgroundColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        _JRSJBGView.frame = CGRectMake(LL_ScreenWidth-80, self.topView.ZH_bottom+295, 120,30);
//        _JRSJBGView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.16].CGColor;
//        _JRSJBGView.layer.shadowOffset = CGSizeMake(0,3);
//        _JRSJBGView.layer.shadowRadius = 6;
//        _JRSJBGView.layer.shadowOpacity = 1;
        _JRSJBGView.layer.cornerRadius = 15;
        
        _JRSJBtn = [[UIButton alloc]init];
        [_JRSJBtn setTitle:Localized(@"bookJoinBookcase", nil) forState:UIControlStateNormal];
        [_JRSJBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        _JRSJBtn.frame = CGRectMake(0, 0, 80, 30);
        _JRSJBtn.titleLabel.font = BoldFont(14);
        [_JRSJBtn addTarget:self action:@selector(clickAddBookshelf) forControlEvents:UIControlEventTouchUpInside];
        [_JRSJBGView addSubview:_JRSJBtn];
    }
    return _JRSJBGView;
}

- (UIView *)OpenListenView{
    if (!_OpenListenView) {
        _OpenListenView = [[UIView alloc] init];
        _OpenListenView.frame = CGRectMake(LL_ScreenWidth-71, self.bottomView.ZH_top-73, 50,50);
//        _OpenListenView.backgroundColor = [UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0];
//        _OpenListenView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.10].CGColor;
//        _OpenListenView.layer.shadowOffset = CGSizeMake(0,0);
//        _OpenListenView.layer.shadowRadius = 12;
//        _OpenListenView.layer.shadowOpacity = 1;
//        _OpenListenView.layer.cornerRadius = 30;
        
        UIImageView * IMg = [[UIImageView alloc]init];
        IMg.frame = CGRectMake(0, 0, 50, 50);
        IMg.image = [UIImage imageNamed:@"Listen_icon_BookDetailGoListen"];
        [_OpenListenView addSubview:IMg];
        
        UIButton *ClickBtn = [[UIButton alloc]init];
        ClickBtn.frame = CGRectMake(0, 0, 50, 50);
        [ClickBtn addTarget:self action:@selector(clickOpen) forControlEvents:UIControlEventTouchUpInside];
        [_OpenListenView addSubview:ClickBtn];
    }
    return _OpenListenView;
}

- (void)clickOpen{
    if ([self.delegate respondsToSelector:@selector(gotoListen)]) {
        [self.delegate gotoListen];
    }
    
}

- (void)clickAddBookshelf{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.NowReadbookDetaModel._id];
    if (bookRLMObj != nil) {
        [bookRLMObj updateBookMessage:^{
            bookRLMObj.addTime = [[NSDate date] timeIntervalSince1970];
            bookRLMObj.joinbookcase = YES;
        }];
    }
    _JRSJBGView.hidden = YES;
    
    [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]} Success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            
        }
    } failure:^(NSError * _Nonnull error) {
    }];
}

- (UIView *)TopMorePopView{
    if (!_TopMorePopView) {
        _TopMorePopView = [[UIView alloc] init];
        _TopMorePopView.backgroundColor = [UIColor clearColor];
        _TopMorePopView.frame = CGRectMake(ViewSize(self).width-118-16, self.topView.ZH_bottom, 118,185);
        _TopMorePopView.alpha = 0;
        
        _TopMorePopBGimage = [[UIImageView alloc]init];
        _TopMorePopBGimage.frame = CGRectMake(0, 0, 118, 185);
        _TopMorePopBGimage.image = [UIImage imageNamed:@"TopMoreBtn_Click_BGImg"];
        [_TopMorePopView addSubview:_TopMorePopBGimage];
        
        _WLineLab = [[UILabel alloc]init];
        _WLineLab.frame = CGRectMake(12, 53, 94, 1);
        _WLineLab.backgroundColor = HexStringColor(@"#F5F5F5");
        [_TopMorePopView addSubview:_WLineLab];
        
        _WLineLab22 = [[UILabel alloc]init];
        _WLineLab22.frame = CGRectMake(12, 97, 94, 1);
        _WLineLab22.backgroundColor = HexStringColor(@"#F5F5F5");
        [_TopMorePopView addSubview:_WLineLab22];
        
        _WLineLab33 = [[UILabel alloc]init];
        _WLineLab33.frame = CGRectMake(12, 141, 94, 1);
        _WLineLab33.backgroundColor = HexStringColor(@"#F5F5F5");
        [_TopMorePopView addSubview:_WLineLab33];
        
        _ZDDYBtn = [[UIButton alloc]init];
        [_ZDDYBtn setTitle:[NSString stringWithFormat:@" %@",Localized(@"ReadTopPopZDDYTitle", nil)] forState:UIControlStateNormal];
        [_ZDDYBtn setTitleColor:HexStringColor(@"6C6C6C") forState:UIControlStateNormal];
        _ZDDYBtn.frame = CGRectMake(14, 9, 90, 44);
        [_ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYClose"] forState:UIControlStateNormal];
//        [_ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYOpen"] forState:UIControlStateSelected];
        _ZDDYBtn.titleLabel.font = kFont(14);
        _ZDDYBtn.titleEdgeInsets = UIEdgeInsetsZero;
        _ZDDYBtn.imageEdgeInsets = UIEdgeInsetsZero;
        _ZDDYBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        _ZDDYBtn.titleLabel.adjustsFontSizeToFitWidth = YES;
        _ZDDYBtn.contentHorizontalAlignment = 1;
        [_ZDDYBtn addTarget:self action:@selector(ClickZDDY) forControlEvents:UIControlEventTouchUpInside];
        [_TopMorePopView addSubview:_ZDDYBtn];
        
        UIButton *btn = [[UIButton alloc]init];
        [btn setTitle:[NSString stringWithFormat:@" %@",Localized(@"ReadTopPopZPXQTitle", nil)] forState:UIControlStateNormal];
        [btn setTitleColor:HexStringColor(@"6C6C6C") forState:UIControlStateNormal];
        btn.frame = CGRectMake(14, 53, 90, 44);
        [btn setImage:[UIImage imageNamed:@"TopMore_icon_BookMes"] forState:UIControlStateNormal];
        btn.titleLabel.font = kFont(14);
        btn.titleEdgeInsets = UIEdgeInsetsZero;
        btn.imageEdgeInsets = UIEdgeInsetsZero;
        btn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        btn.titleLabel.adjustsFontSizeToFitWidth = YES;
        btn.contentHorizontalAlignment = 1;
        [btn addTarget:self action:@selector(ClickZPXQ) forControlEvents:UIControlEventTouchUpInside];
        [_TopMorePopView addSubview:btn];
                
        UIButton *btn2 = [[UIButton alloc]init];
        [btn2 setTitle:[NSString stringWithFormat:@" %@",Localized(@"ReadTopPopWDSJTitle", nil)] forState:UIControlStateNormal];
        [btn2 setTitleColor:HexStringColor(@"6C6C6C") forState:UIControlStateNormal];
        btn2.frame = CGRectMake(14, 97, 90, 44);
        [btn2 setImage:[UIImage imageNamed:@"TopMore_icon_MySJ"] forState:UIControlStateNormal];
        btn2.titleLabel.font = kFont(14);
        btn2.titleEdgeInsets = UIEdgeInsetsZero;
        btn2.imageEdgeInsets = UIEdgeInsetsZero;
        btn2.imageView.contentMode = UIViewContentModeScaleAspectFit;
        btn2.contentHorizontalAlignment = 1;
        [btn2 addTarget:self action:@selector(ClickWDSJ) forControlEvents:UIControlEventTouchUpInside];
        [_TopMorePopView addSubview:btn2];

        UIButton *btn3 = [[UIButton alloc]init];
        [btn3 setTitle:[NSString stringWithFormat:@" %@",Localized(@"ReadTopPopTSZJTitle", nil)] forState:UIControlStateNormal];
        [btn3 setTitleColor:HexStringColor(@"6C6C6C") forState:UIControlStateNormal];
        btn3.frame = CGRectMake(14, 141, 90, 44);
        [btn3 setImage:[UIImage imageNamed:@"TopMore_icon_JB"] forState:UIControlStateNormal];
        btn3.titleLabel.font = kFont(14);
        btn3.titleEdgeInsets = UIEdgeInsetsZero;
        btn3.imageEdgeInsets = UIEdgeInsetsZero;
        btn3.imageView.contentMode = UIViewContentModeScaleAspectFit;
        btn3.contentHorizontalAlignment = 1;
        [btn3 addTarget:self action:@selector(ClickTSZJ) forControlEvents:UIControlEventTouchUpInside];
        [_TopMorePopView addSubview:btn3];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _WLineLab.backgroundColor = HexStringColor(@"#303030");
            _WLineLab22.backgroundColor = HexStringColor(@"#303030");
            _WLineLab33.backgroundColor = HexStringColor(@"#303030");
        }
    }
    return _TopMorePopView;
}

- (UIView *)SettingView{
    if (!_SettingView) {
        _SettingView = [[UIView alloc] init];
        _SettingView.backgroundColor = [UIColor whiteColor];
//        _SettingView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
//        _SettingView.layer.shadowOffset = CGSizeMake(0,-3);
//        _SettingView.layer.shadowRadius = 6;
//        _SettingView.layer.shadowOpacity = 1;
        _SettingView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);
        
        _LDLab = [[UILabel alloc]init];
        _LDLab.frame = CGRectMake(21, 29, 55, 21);
        _LDLab.font = kFont(14);
        _LDLab.textColor = HexStringColor(@"#333333");
        _LDLab.text = Localized(@"亮度", nil);
        [_SettingView addSubview:_LDLab];
        [_SettingView addSubview:self.LDslider];
        
        _ZHLab = [[UILabel alloc]init];
        _ZHLab.frame = CGRectMake(21, 85, 55, 17);
        _ZHLab.font = kFont(12);
        _ZHLab.textColor = HexStringColor(@"#333333");
        _ZHLab.text = Localized(@"字号", nil);
        [_SettingView addSubview:_ZHLab];
        [_SettingView addSubview:self.fontLab];
        [_SettingView addSubview:self.increaseFont];
        [_SettingView addSubview:self.decreaseFont];
        
        UIView * FNBgView = [[UIView alloc]init];
        FNBgView.frame = CGRectMake(LL_ScreenWidth-77-21, 79, 77, 29);
        FNBgView.layer.borderColor = [UIColor colorWithRed:204/255.0 green:204/255.0 blue:204/255.0 alpha:1.0].CGColor;
        FNBgView.layer.borderWidth = 1;
        FNBgView.layer.cornerRadius = 14.5;
        [_SettingView addSubview:FNBgView];
        _FNBgView = FNBgView;
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ChooseFont)];
        [FNBgView addGestureRecognizer:tap];
        

        [FNBgView addSubview:self.fontNameLab];
        
        [self.fontNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(FNBgView).offset(18);
            make.height.equalTo(29);
            make.top.equalTo(FNBgView);
        }];
        
        _fontImgView = [[UIImageView alloc]init];
        _fontImgView.image = [UIImage imageNamed:@"zwy_btn_FontRight"];
        [FNBgView addSubview:_fontImgView];
        [_fontImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.fontNameLab.mas_right).offset(2);
            make.height.equalTo(18);
            make.width.equalTo(18);
            make.centerY.equalTo(FNBgView);
        }];
        
        _HJJLab = [[UILabel alloc]init];
        _HJJLab.frame = CGRectMake(21, 137, 55, 17);
        _HJJLab.font = kFont(12);
        _HJJLab.textColor = HexStringColor(@"#333333");
        _HJJLab.text = Localized(@"ReadSetHJJTitle", nil);
        [_SettingView addSubview:_HJJLab];
        
        _OHJJBtn = [[UIButton alloc]init];
        [_OHJJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_hjj"] forState:UIControlStateNormal];
        _OHJJBtn.layer.cornerRadius = 10;
        _OHJJBtn.layer.borderWidth = 1;
        _OHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        _OHJJBtn.frame = CGRectMake(78, 136, 43, 20);
        [_SettingView addSubview:_OHJJBtn];
        [_OHJJBtn addTarget:self action:@selector(ClickOHJJBtn) forControlEvents:UIControlEventTouchUpInside];
        
        _THJJBtn = [[UIButton alloc]init];
        [_THJJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_hjjThree"] forState:UIControlStateNormal];
        _THJJBtn.layer.cornerRadius = 10;
        _THJJBtn.layer.borderWidth = 1;
        _THJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        _THJJBtn.frame = CGRectMake(127, 136, 43, 20);
        [_SettingView addSubview:_THJJBtn];
        [_THJJBtn addTarget:self action:@selector(ClickTHJJBtn) forControlEvents:UIControlEventTouchUpInside];
        
        _ThreeHJJBtn = [[UIButton alloc]init];
        [_ThreeHJJBtn setImage:[UIImage imageNamed:@"ShortRead_icon_hjjTwo"] forState:UIControlStateNormal];
        _ThreeHJJBtn.layer.cornerRadius = 10;
        _ThreeHJJBtn.layer.borderWidth = 1;
        _ThreeHJJBtn.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
        _ThreeHJJBtn.frame = CGRectMake(176, 136, 43, 20);
        [_SettingView addSubview:_ThreeHJJBtn];
        [_ThreeHJJBtn addTarget:self action:@selector(ClickThreeHJJBtn) forControlEvents:UIControlEventTouchUpInside];
        
        if ([ZYHReadConfigManager sharedInstance].lineSpace == 1) {
            _OHJJBtn.layer.borderWidth = 1;
            _THJJBtn.layer.borderWidth = 1.5;
            _ThreeHJJBtn.layer.borderWidth = 1;
            _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        }else if ([ZYHReadConfigManager sharedInstance].lineSpace == 0.5) {
            _OHJJBtn.layer.borderWidth = 1.5;
            _THJJBtn.layer.borderWidth = 1;
            _ThreeHJJBtn.layer.borderWidth = 1;
            _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        }else {
            _OHJJBtn.layer.borderWidth = 1;
            _THJJBtn.layer.borderWidth = 1;
            _ThreeHJJBtn.layer.borderWidth = 1.5;
            _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
            _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        }
        
        
        _BJLab = [[UILabel alloc]init];
        _BJLab.frame = CGRectMake(21, 189, 55, 17);
        _BJLab.font = kFont(12);
        _BJLab.textColor = HexStringColor(@"#333333");
        _BJLab.text = Localized(@"背景", nil);
        [_SettingView addSubview:_BJLab];
        [_SettingView addSubview:self.themeView];
        
        _FYLab = [[UILabel alloc]init];
        _FYLab.frame = CGRectMake(21, 241, 55, 17);
        _FYLab.font = kFont(12);
        _FYLab.textColor = HexStringColor(@"#333333");
        _FYLab.text = Localized(@"翻页", nil);
        [_SettingView addSubview:_FYLab];
        [_SettingView addSubview:self.FZTypeBtn];
        [_SettingView addSubview:self.FGTypeBtn];
        [_SettingView addSubview:self.HDTypeBtn];
        [_SettingView addSubview:self.GDTypeBtn];
        
        _LDslider.frame = CGRectMake(78, 29, ViewSize(self).width - 78-21, 21);
        
        _decreaseFont.frame = CGRectMake(78, 79, 62, 29);
        _fontLab.frame = CGRectMake(78+62, 79, 31, 29);
        _increaseFont.frame = CGRectMake(78+62+31, 79, 62, 29);
        
        _themeView.frame = CGRectMake(78, 180, ViewSize(self).width - 78, 36);
        _themeView.delegate = self;
    }
    return _SettingView;
}

- (void)ClickOHJJBtn{
    _OHJJBtn.layer.borderWidth = 1.5;
    _THJJBtn.layer.borderWidth = 1;
    _ThreeHJJBtn.layer.borderWidth = 1;
    _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
    _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;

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
    _OHJJBtn.layer.borderWidth = 1;
    _THJJBtn.layer.borderWidth = 1.5;
    _ThreeHJJBtn.layer.borderWidth = 1;
    _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
    _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    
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
    _OHJJBtn.layer.borderWidth = 1;
    _THJJBtn.layer.borderWidth = 1;
    _ThreeHJJBtn.layer.borderWidth = 1.5;
    _OHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    _THJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    _ThreeHJJBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
    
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

-(YDSlider *)LDslider
{
    if (!_LDslider) {
        _LDslider = [[YDSlider alloc] init];
        _LDslider.minimumValueImage = [UIImage imageNamed:@"zwy_icon_ld1"];
        _LDslider.maximumValueImage = [UIImage imageNamed:@"zwy_icon_ld2"];

        _LDslider.minimumValue = 0;
        _LDslider.maximumValue = 1.0;
        _LDslider.minimumTrackTintColor = UIColorFromRGB(0xFF6464);
        _LDslider.maximumTrackTintColor = UIColorFromRGB(0xE2E2E2);
        [_LDslider setThumbImage:[self thumbImage] forState:UIControlStateNormal];
        [_LDslider setThumbImage:[self thumbImage] forState:UIControlStateHighlighted];
        [_LDslider addTarget:self action:@selector(changeMsg:) forControlEvents:UIControlEventValueChanged];
        _LDslider.value = [UIScreen mainScreen].brightness;
//        [_slider addObserver:self forKeyPath:@"highlighted" options:NSKeyValueObservingOptionNew|NSKeyValueObservingOptionOld context:NULL];
    }
    return _LDslider;
}



-(UIButton *)increaseFont
{
    if (!_increaseFont) {
        _increaseFont = [UIButton buttonWithType:UIButtonTypeCustom];
        [_increaseFont setImage:[UIImage imageNamed:@"ShortRead_icon_FontZJ"] forState:UIControlStateNormal];
        _increaseFont.layer.cornerRadius = 14.5;
        _increaseFont.backgroundColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
//        [_increaseFont addTarget:self action:@selector(changeFont:) forControlEvents:UIControlEventTouchUpInside];
        [_increaseFont addTarget:self action:@selector(touchDown:) forControlEvents:UIControlEventTouchDown];
        [_increaseFont addTarget:self action:@selector(touchUp:) forControlEvents:UIControlEventTouchUpOutside|UIControlEventTouchUpInside|UIControlEventTouchCancel];
    }
    return _increaseFont;
}
-(UIButton *)decreaseFont
{
    if (!_decreaseFont) {
        _decreaseFont = [UIButton buttonWithType:UIButtonTypeCustom];//[LSYReadUtilites commonButtonSEL:@selector(changeFont:) target:self];
        [_decreaseFont setImage:[UIImage imageNamed:@"ShortRead_icon_FontJS"] forState:UIControlStateNormal];
        _decreaseFont.backgroundColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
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
        _timer = [NSTimer scheduledTimerWithTimeInterval:0.15 target:self selector:@selector(increaseFF) userInfo:nil repeats:YES];
    } else {
        _timer = [NSTimer scheduledTimerWithTimeInterval:0.15 target:self selector:@selector(decreaseFF) userInfo:nil repeats:YES];
    }
    [_timer fire];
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

-(UILabel *)fontLab
{
    if (!_fontLab) {
        _fontLab = [[UILabel alloc] init];
        _fontLab.font = kFont(12);
        _fontLab.textAlignment = 1;
        _fontLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        _fontLab.text = [NSString stringWithFormat:@"%d",(int)[ZYHReadConfigManager sharedInstance].fontSize];
    }
    return _fontLab;
}

-(UILabel *)fontNameLab
{
    if (!_fontNameLab) {
        _fontNameLab = [[UILabel alloc] init];
        _fontNameLab.font = kFont(12);
        _fontNameLab.textAlignment = 1;
        _fontNameLab.textColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor;
        if ([ZYHReadConfigManager sharedInstance].fontName.length>0) {
            _fontNameLab.text = [ZYHReadConfigManager sharedInstance].LookfontName;
        }else{
            _fontNameLab.text = NSLocalizedStringForKey(@"fontDefaultTitle", nil);
        }
    }
    return _fontNameLab;
}



-(ZYHThemeView *)themeView
{
    if (!_themeView) {
        _themeView = [[ZYHThemeView alloc] init];
        _themeView.backgroundColor = UIColor.whiteColor;
    }
    return _themeView;
}

- (UIButton *)FZTypeBtn{
    if (!_FZTypeBtn) {
        _FZTypeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_FZTypeBtn setTitle:@"仿真" forState:UIControlStateNormal];
        //screenWidth - 56  64
        _FZTypeBtn.frame = CGRectMake(78, 235, (screenWidth - 123)/4.0, 29);
        [_FZTypeBtn.titleLabel setFont:kFont(12)];
        [_FZTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
        [_FZTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
        
        _FZTypeBtn.layer.cornerRadius = 14.5;
        _FZTypeBtn.backgroundColor = UIColor.clearColor;
        if ([ZYHReadConfigManager sharedInstance].pageType == ZYHRealTypePage) {
            _FZTypeBtn.layer.borderWidth = 1.5;
            _FZTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _FZTypeBtn.selected = YES;
        }else{
            _FZTypeBtn.layer.borderWidth = 1;
            _FZTypeBtn.layer.borderColor =  [UIColor colorWithRed:204/255.0 green:204/255.0 blue:204/255.0 alpha:1.0].CGColor;
        }
        [_FZTypeBtn addTarget:self action:@selector(changepageType:) forControlEvents:UIControlEventTouchUpInside];
        _FZTypeBtn.layer.cornerRadius = 14.5;
        _FZTypeBtn.layer.masksToBounds = YES;
    }
    return _FZTypeBtn;
}

-(UIButton *)FGTypeBtn
{
    if (!_FGTypeBtn) {
        _FGTypeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_FGTypeBtn setTitle:@"覆盖" forState:UIControlStateNormal];
        //screenWidth - 56  64
        _FGTypeBtn.frame = CGRectMake(78+(screenWidth - 123)/4.0+8, 235, (screenWidth - 123)/4.0, 29);
        [_FGTypeBtn.titleLabel setFont:kFont(12)];
        [_FGTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
        [_FGTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
        
        _FGTypeBtn.layer.cornerRadius = 14.5;
        _FGTypeBtn.backgroundColor = UIColor.clearColor;
        if ([ZYHReadConfigManager sharedInstance].pageType == ZYHCoverPage) {
            _FGTypeBtn.layer.borderWidth = 1.5;
            _FGTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _FGTypeBtn.selected = YES;
        }else{
            _FGTypeBtn.layer.borderWidth = 1;
            _FGTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        }
        [_FGTypeBtn addTarget:self action:@selector(changepageType:) forControlEvents:UIControlEventTouchUpInside];
        _FGTypeBtn.layer.cornerRadius = 14.5;
        _FGTypeBtn.layer.masksToBounds = YES;
    }
    return _FGTypeBtn;
}

-(UIButton *)HDTypeBtn
{
    if (!_HDTypeBtn) {
        _HDTypeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_HDTypeBtn setTitle:@"平移" forState:UIControlStateNormal];
        //screenWidth - 56  64
        _HDTypeBtn.frame = CGRectMake(78+(screenWidth - 123)/4.0+8+(screenWidth - 123)/4.0+8, 235, (screenWidth - 123)/4.0, 29);
        [_HDTypeBtn.titleLabel setFont:kFont(12)];
        [_HDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
        [_HDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
        
        _HDTypeBtn.layer.cornerRadius = 14.5;
        _HDTypeBtn.backgroundColor = UIColor.clearColor;
        if ([ZYHReadConfigManager sharedInstance].pageType == ZYHSliderPage) {
            _HDTypeBtn.layer.borderWidth = 1.5;
            _HDTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _HDTypeBtn.selected = YES;
        }else{
            _HDTypeBtn.layer.borderWidth = 1;
            _HDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        }
        [_HDTypeBtn addTarget:self action:@selector(changepageType:) forControlEvents:UIControlEventTouchUpInside];
        _HDTypeBtn.layer.cornerRadius = 14.5;
        _HDTypeBtn.layer.masksToBounds = YES;
    }
    return _HDTypeBtn;
}

-(UIButton *)GDTypeBtn
{
    if (!_GDTypeBtn) {
        _GDTypeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_GDTypeBtn setTitle:@"上下" forState:UIControlStateNormal];
        //screenWidth - 56  64
        _GDTypeBtn.frame = CGRectMake(78+(screenWidth - 123)/4.0+8+(screenWidth - 123)/4.0+8+(screenWidth - 123)/4.0+8, 235, (screenWidth - 123)/4.0, 29);
        [_GDTypeBtn.titleLabel setFont:kFont(12)];
        [_GDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
        [_GDTypeBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateSelected];
        _GDTypeBtn.layer.cornerRadius = 14.5;
        _GDTypeBtn.backgroundColor = UIColor.clearColor;
        if ([ZYHReadConfigManager sharedInstance].pageType == ZYHScrollPage) {
            _GDTypeBtn.layer.borderWidth = 1.5;
            _GDTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _GDTypeBtn.selected = YES;
        }else{
            _GDTypeBtn.layer.borderWidth = 1;
            _GDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
        }
        [_GDTypeBtn addTarget:self action:@selector(changepageType:) forControlEvents:UIControlEventTouchUpInside];
        _GDTypeBtn.layer.cornerRadius = 14.5;
        _GDTypeBtn.layer.masksToBounds = YES;
    }
    return _GDTypeBtn;
}

#pragma mark 修改翻页类型
-(void)changepageType:(UIButton *)sender
{
    _FZTypeBtn.selected = NO;
    _FGTypeBtn.selected = NO;
    _HDTypeBtn.selected = NO;
    _GDTypeBtn.selected = NO;
    
    _FZTypeBtn.layer.borderWidth = 1;
    _FGTypeBtn.layer.borderWidth = 1;
    _HDTypeBtn.layer.borderWidth = 1;
    _GDTypeBtn.layer.borderWidth = 1;
    _FZTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    _FGTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    _HDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    _GDTypeBtn.layer.borderColor =  [ZYHReadConfigManager sharedInstance].BKWXZColor.CGColor;
    
    if (sender == _FZTypeBtn) {
        [ZYHReadConfigManager sharedInstance].pageType = ZYHRealTypePage;
        _FZTypeBtn.layer.borderWidth = 1.5;
        _FZTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _FZTypeBtn.selected = YES;
    }else if (sender == _FGTypeBtn) {
        [ZYHReadConfigManager sharedInstance].pageType = ZYHCoverPage;
        _FGTypeBtn.layer.borderWidth = 1.5;
        _FGTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _FGTypeBtn.selected = YES;
    }else if (sender == _HDTypeBtn) {
        [ZYHReadConfigManager sharedInstance].pageType = ZYHSliderPage;
        _HDTypeBtn.layer.borderWidth = 1.5;
        _HDTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _HDTypeBtn.selected = YES;
    }else {
        [ZYHReadConfigManager sharedInstance].pageType = ZYHScrollPage;
        _GDTypeBtn.layer.borderWidth = 1.5;
        _GDTypeBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
        _GDTypeBtn.selected = YES;
    }
    NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
    if (ReadConfigData != nil) {
        NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:ReadConfigDic];
        if (sender == _FZTypeBtn) {
            [NewDic setValue:@"1" forKey:@"pageType"];
        }else if (sender == _FGTypeBtn) {
            [NewDic setValue:@"2" forKey:@"pageType"];
        }else if (sender == _HDTypeBtn) {
            [NewDic setValue:@"3" forKey:@"pageType"];
        }else {
            [NewDic setValue:@"4" forKey:@"pageType"];
        }
        NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:NewDic];
        [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    [[NSNotificationCenter defaultCenter] postNotificationName:@"ChangePageStyle" object:nil];
}

#pragma mark showMsg 设置亮度
-(void)changeMsg:(UISlider *)sender
{
    [[UIScreen mainScreen] setBrightness:sender.value];
}

-(UIImage *)thumbImage
{
    CGRect rect = CGRectMake(0, 0, 29,29);
    UIBezierPath *path = [UIBezierPath bezierPath];
    path.lineWidth = 5;
    [path addArcWithCenter:CGPointMake(rect.size.width/2, rect.size.height/2) radius:14.5 startAngle:0 endAngle:2*M_PI clockwise:YES];
    
    UIImage *image = nil;
    UIGraphicsBeginImageContextWithOptions(rect.size, NO, 0);
    {
        [UIColorFromRGB(0xFFFFFF) setFill];
        
        [path fill];
        image = UIGraphicsGetImageFromCurrentImageContext();
    }
    UIGraphicsEndImageContext();
    return image;
}

#pragma mark 字体大小
-(void)changeFont:(UIButton *)sender
{
    if (sender == _increaseFont) {
        if (floor([ZYHReadConfigManager sharedInstance].fontSize) == floor(kConfigMaxFontSize)) {
            return;
        }
        [ZYHReadConfigManager sharedInstance].fontSize++;
        _fontLab.text = [NSString stringWithFormat:@"%d",(int)[ZYHReadConfigManager sharedInstance].fontSize];
    }
    else{
        if (floor([ZYHReadConfigManager sharedInstance].fontSize) == floor(kConfigMinFontSize)){
            return;
        }
        [ZYHReadConfigManager sharedInstance].fontSize--;
        _fontLab.text = [NSString stringWithFormat:@"%d",(int)[ZYHReadConfigManager sharedInstance].fontSize];
    }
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

#pragma mark 修改字体
- (void)ChooseFont{
    self.TopMorePopView.alpha = 0;
    [UIView animateWithDuration:AnimationDelay animations:^{
        self.topView.frame = CGRectMake(0, -LL_StatusBarAndNavigationBarHeight, ViewSize(self).width,LL_StatusBarAndNavigationBarHeight);
        self.bottomView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,BottomViewHeight);
        if (self.bottomView.isSetting) {
            self.SettingView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);
        }else{
            self.SettingView.frame = CGRectMake(0, ViewSize(self).height, ViewSize(self).width,274+LL_TabbarSafeBottomMargin);
        }
    } completion:^(BOOL finished) {
        self.hidden = YES;
        self.bottomView.isSetting = NO;
    }];
    if ([self.delegate respondsToSelector:@selector(gotoReadFontView)]) {
        [self.delegate gotoReadFontView];
    }
}
#pragma mark 自动订阅
- (void)ClickZDDY{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self gotoTopMoreView];
        [self.viewController presentPopupWindowLoginPage];
        return;
    }
    if (self.ZDDYBtn.selected == YES) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"SureQXZDDYTitle", nil) preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

        UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]} success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
        //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                    if ([resDic[@"status"] intValue]==1) {
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = YES;
                        }];
                        self.ZDDYBtn.selected = YES;
                        [self.ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYOpen"] forState:UIControlStateNormal];
                    }else{
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = NO;
                        }];
                        self.ZDDYBtn.selected = NO;
                        [self.ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYClose"] forState:UIControlStateNormal];
                    }
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
            }];
        }];
        [alertController addAction:ok];
        [alertController addAction:cancel];
        [self.viewController presentViewController:alertController animated:YES completion:nil];
    }else{
        [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
    //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                if ([resDic[@"status"] intValue]==1) {
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = YES;
                    }];
                    self.ZDDYBtn.selected = YES;
                    [self.ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYOpen"] forState:UIControlStateNormal];
                }else{
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = NO;
                    }];
                    self.ZDDYBtn.selected = NO;
                    [self.ZDDYBtn setImage:[UIImage imageNamed:@"TopMore_icon_ZJDYClose"] forState:UIControlStateNormal];
                }
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }
}

- (void)ClickZPXQ{
    if ([self.delegate respondsToSelector:@selector(gotoTopZPXQ)]) {
        [self.delegate gotoTopZPXQ];
    }
}

- (void)ClickWDSJ{
    if ([self.delegate respondsToSelector:@selector(gotoTopWDSJ)]) {
        [self.delegate gotoTopWDSJ];
    }
}

- (void)ClickTSZJ{
    if ([self.delegate respondsToSelector:@selector(gotoTopTSZJ)]) {
        [self.delegate gotoTopTSZJ];
    }
}



- (void)cleanTimer
{
    if (_timer.isValid)
    {
        [_timer invalidate];
        _timer = nil;
    }
}

- (void)dealloc
{
    [self cleanTimer];
}


@end


@interface ZYHThemeView ()
@property (nonatomic,strong) UIView *theme1;
@property (nonatomic,strong) UIView *theme2;
@property (nonatomic,strong) UIView *theme3;
@property (nonatomic,strong) UIView *theme4;
@property (nonatomic,strong) UIView *theme5;
@property (nonatomic,strong) UIView *theme6;

@end
@implementation ZYHThemeView
- (instancetype)init
{
    self = [super init];
    if (self) {
        [self setup];
        
    }
    return self;
}
-(void)setup{
    [self setBackgroundColor:UIColor.whiteColor];
    
    [self addSubview:self.theme1];
//    [self addSubview:self.theme2];
    [self addSubview:self.theme3];
    [self addSubview:self.theme4];
    [self addSubview:self.theme5];
    [self addSubview:self.theme6];

}


-(UIView *)theme1
{
    if (!_theme1) {
        _theme1 = [[UIView alloc] init];
        _theme1.backgroundColor = HexStringColor(@"F7F7F7");
        _theme1.layer.cornerRadius  = 18;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHWhiteTheme) {
            _theme1.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _theme1.layer.borderWidth = 1.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme1.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme1.layer.borderWidth = 0;
//            }
        }else{
            _theme1.layer.borderColor = [UIColor clearColor].CGColor;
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
            _theme2.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _theme2.layer.borderWidth = 1.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme2.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme2.layer.borderWidth = 0;
//            }
        }else{
            _theme2.layer.borderColor = [UIColor clearColor].CGColor;
            _theme2.layer.borderWidth = 1;
        }
        [_theme2 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme2;
}

-(UIView *)theme3
{
    if (!_theme3) {
        _theme3 = [[UIView alloc] init];
        _theme3.backgroundColor = UIColorFromRGB(0xFAEED6);
        _theme3.layer.cornerRadius  = 18;
        _theme3.clipsToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHYellowTheme) {
            _theme3.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _theme3.layer.borderWidth = 1.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme3.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme3.layer.borderWidth = 0;
//            }
        }else{
            _theme3.layer.borderColor = [UIColor clearColor].CGColor;
            _theme3.layer.borderWidth = 1;
        }
        [_theme3 addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(changeTheme:)]];
    }
    return _theme3;
}

-(UIView *)theme4
{
    if (!_theme4) {
        _theme4 = [[UIView alloc] init];
        _theme4.backgroundColor = UIColorFromRGB(0xE8F3FF);
        _theme4.layer.cornerRadius  = 18;
        _theme4.clipsToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHBlueTheme) {
            _theme4.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _theme4.layer.borderWidth = 1.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme4.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme4.layer.borderWidth = 0;
//            }
        }else{
            _theme4.layer.borderColor = [UIColor clearColor].CGColor;
            _theme4.layer.borderWidth = 1;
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
            _theme5.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _theme5.layer.borderWidth = 1.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme6.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme6.layer.borderWidth = 0;
//            }
        }else{
            _theme5.layer.borderColor = [UIColor clearColor].CGColor;
            _theme5.layer.borderWidth = 1;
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
        _theme6.backgroundColor = UIColorFromRGB(0xFFE4E6);
        if ([ZYHReadConfigManager sharedInstance].theme == ZYHPurpleTheme) {
            _theme6.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            _theme6.layer.borderWidth = 1.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                _theme6.layer.borderColor = [UIColor clearColor].CGColor;
//                _theme6.layer.borderWidth = 0;
//            }
        }else{
            _theme6.layer.borderColor = [UIColor clearColor].CGColor;
            _theme6.layer.borderWidth = 1;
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
            view.layer.borderColor = [ZYHReadConfigManager sharedInstance].SetViewTextColor.CGColor;
            view.layer.borderWidth = 1.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                view.layer.borderColor = [UIColor clearColor].CGColor;
//                view.layer.borderWidth = 0;
//            }
        } else {
            view.layer.borderColor = [UIColor clearColor].CGColor;
            view.layer.borderWidth = 0;
        }
    }
    NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
    if (@available(iOS 13.0, *)) {
        [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;//黑色
    } else {
        // Fallback on earlier versions
    }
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
    if (_delegate && [_delegate respondsToSelector:@selector(refreshZYHTheme)]) {
        [_delegate refreshZYHTheme];
    }
    
}
-(void)layoutSubviews
{
    CGFloat spacing = 14;
    _theme1.frame = CGRectMake(0, 0, 36, 36);
//    _theme2.frame = CGRectMake(DistanceFromLeftGuiden(_theme1)+spacing, 17, 38, 38);
    _theme3.frame = CGRectMake(DistanceFromLeftGuiden(_theme1)+spacing, 0, 36, 36);
    _theme4.frame = CGRectMake(DistanceFromLeftGuiden(_theme3)+spacing, 0, 36, 36);
    _theme5.frame = CGRectMake(DistanceFromLeftGuiden(_theme4)+spacing, 0, 36, 36);
    _theme6.frame = CGRectMake(DistanceFromLeftGuiden(_theme5)+spacing, 0, 36, 36);

}
@end
