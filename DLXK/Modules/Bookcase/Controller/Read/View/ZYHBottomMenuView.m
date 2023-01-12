//
//  ZYHBottomMenuView.m
//  DLXK
//
//  Created by dlxk on 2021/6/22.
//

#import "ZYHBottomMenuView.h"
#import "ZYHMenuView.h"
#import "AppDelegate.h"
#import "YDSlider.h"
@interface ZYHBottomMenuView ()

@property (nonatomic,strong) UIView *SYCZJNameView;
@property (nonatomic,strong) UILabel *SYCZJNameLab;
@property (nonatomic,assign) NSInteger LastChapterpage;

@property (nonatomic,strong) YDSlider *ZJJDslider;
@property (nonatomic,strong) UIButton *lastChapterBtn;
@property (nonatomic,strong) UIButton *nextChapterBtn;

//底部5个按钮
@property (nonatomic,strong) UIButton *catalogBtn;
@property (nonatomic,strong) UIButton *lightBlackChangeBtn;
@property (nonatomic,strong) UIButton *settingBtn;
@property (nonatomic,strong) UIButton *moreBtn;

@end

@implementation ZYHBottomMenuView
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setup];
    }
    return self;
}

-(void)setup{
    self.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
//    self.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
//    self.layer.shadowOffset = CGSizeMake(0,-3);
//    self.layer.shadowRadius = 6;
//    self.layer.shadowOpacity = 1;
    [self setBackgroundColor:HexStringColor(@"#FFFFFF")];
    
    [self addSubview:self.lastChapterBtn];
    [self addSubview:self.nextChapterBtn];
    [self addSubview:self.ZJJDslider];


    CGFloat spaceWidth = (screenWidth - 6 - 56*4)/4.0;
    NSArray *titles = @[Localized(@"catalogsTitle", nil),Localized(@"bookBottomRiJianTitle", nil),Localized(@"settingsTitle", nil),@"更多"];
    NSArray *imgs = @[@"zwy_btn_ml",@"zwy_btn_yj",@"zwy_btn_sz_pre",@"zwy_btn_more"];//zwy night_btn_rj

    for (int index = 0; index < 4; index++) {
        
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.backgroundColor = UIColor.clearColor;
        btn.frame = CGRectMake(3 + spaceWidth/2.0 + (56 + spaceWidth) * index, 65, 56, 56);
        btn.tag = index;
        [btn setTitle:titles[index] forState:UIControlStateNormal];
        [btn setImage:[UIImage imageNamed:imgs[index]] forState:UIControlStateNormal];
        [btn.titleLabel setFont:kFont(12)];
        [btn setTitleColor:UIColorFromRGB(0x3C3C3C) forState:0];

        [btn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        
        CGSize imageSize = btn.imageView.frame.size;
        CGSize titleSize = btn.titleLabel.frame.size;
        btn.titleEdgeInsets = UIEdgeInsetsMake(0, -imageSize.width,  -imageSize.height - 5,  0);
        btn.imageEdgeInsets = UIEdgeInsetsMake(-titleSize.height - 5,  0,  0,  -titleSize.width - 0);
        
        if (btn.tag == 0) {
            _catalogBtn = btn;
        }else if(btn.tag == 1){
            _lightBlackChangeBtn = btn;
        }else if(btn.tag == 2){
            _settingBtn = btn;
        }else if(btn.tag == 3){
            _moreBtn = btn;
        }
        
        [self addSubview:btn];
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _isNightTheme = YES;
    }else{
        _isNightTheme = NO;
    }
    
    self.isSetting = NO;
    [self refreshView];
}

- (void)btnClick:(UIButton *)sender{
    if (sender.tag == 4) {
        
    }else if(sender.tag == 3){
        if (_delegate && [_delegate respondsToSelector:@selector(gotoMoreSetting)]) {
            [_delegate gotoMoreSetting];
        }
    }else if(sender.tag == 2){
        self.isSetting = !_isSetting;
        if (_delegate && [_delegate respondsToSelector:@selector(gotoSetting)]) {
            [_delegate gotoSetting];
        }
    }else if(sender.tag == 1){//    zhangyonghui
        self.isNightTheme = !_isNightTheme;
        if (_isNightTheme) {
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
        [(NavigationViewController *)(self.viewController.navigationController) UpdateColor];
        if (_delegate && [_delegate respondsToSelector:@selector(gotoNight)]) {
            [_delegate gotoNight];
        }
        [self refreshView];
    }else if(sender.tag == 0){
        if (_delegate && [_delegate respondsToSelector:@selector(menuViewInvokeCatalog:)]) {
            [_delegate menuViewInvokeCatalog:self];
        }
    }
}

- (void)setIsSetting:(BOOL)isSetting{
    _isSetting = isSetting;
    [self refreshView];
    CGFloat height =  130 + ([AppDelegate getStatusHeight] > 20 ? 34.0 : 0);
    self.frame = CGRectMake(0, screenHeight - height, screenWidth,height);
}

- (void)setFrame:(CGRect)frame{
    [super setFrame:frame];
}

- (void)setIsNightTheme:(BOOL)isNightTheme{
    _isNightTheme = isNightTheme;
    [self refreshView];
}

- (void)refreshView{
    [_catalogBtn setImage:[[UIImage imageNamed:@"zwy_btn_ml"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    [_settingBtn setImage:[[UIImage imageNamed:@"zwy_btn_sz_pre"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    [_moreBtn setImage:[[UIImage imageNamed:@"zwy_btn_more"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        [self setBackgroundColor:[ZYHReadConfigManager sharedInstance].TCBGColor];
        NSArray *bottomBtns = @[_catalogBtn,_lightBlackChangeBtn,_settingBtn,_moreBtn];
        for (int index = 0; index < bottomBtns.count; index++) {
            UIButton *btn = bottomBtns[index];
            [btn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
        }
//        self.catalogBtn.imageView.image = [[UIImage imageNamed:@"zwy_btn_ml"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
//        [self.catalogBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
//        self.settingBtn.imageView.image = [[UIImage imageNamed:@"zwy_btn_sz_pre"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
//        [self.settingBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
//        self.moreBtn.imageView.image = [[UIImage imageNamed:@"zwy_btn_more"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
//        [self.moreBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
        _catalogBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        _settingBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        _moreBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        [_lightBlackChangeBtn setImage:[UIImage imageNamed:@"zwy night_btn_rj"] forState:UIControlStateNormal];
        
        [_lastChapterBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateNormal];
        [_nextChapterBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateNormal];
        [self.lightBlackChangeBtn setTitle:Localized(@"bookBottomRiJianTitle", nil) forState:UIControlStateNormal];
        
        _ZJJDslider.minimumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderLeftColor;
        _ZJJDslider.maximumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        [_ZJJDslider setThumbImage:[self thumbImage] forState:UIControlStateNormal];
        [_ZJJDslider setThumbImage:[self thumbImage] forState:UIControlStateHighlighted];
    }else{
        [self setBackgroundColor:[ZYHReadConfigManager sharedInstance].TCBGColor];
        NSArray *bottomBtns = @[_catalogBtn,_lightBlackChangeBtn,_settingBtn,_moreBtn];
        for (int index = 0; index < bottomBtns.count; index++) {
            UIButton *btn = bottomBtns[index];
            [btn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:0];
        }
//        self.catalogBtn.imageView.image = [[UIImage imageNamed:@"zwy_btn_ml"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
//        [self.catalogBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
//        self.settingBtn.imageView.image = [[UIImage imageNamed:@"zwy_btn_sz_pre"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
//        [self.settingBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
//        self.moreBtn.imageView.image = [[UIImage imageNamed:@"zwy_btn_more"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
//        [self.moreBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
//        [_lightBlackChangeBtn setImage:[UIImage imageNamed:@"zwy_btn_yj"] forState:UIControlStateNormal];
//        self.lightBlackChangeBtn.imageView.image = [[UIImage imageNamed:@"zwy_btn_yj"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
//        [self.lightBlackChangeBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
        _catalogBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        _settingBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        _moreBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        [_lightBlackChangeBtn setImage:[[UIImage imageNamed:@"zwy_btn_yj"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
        _lightBlackChangeBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
        
        [_lastChapterBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateNormal];
        [_nextChapterBtn setTitleColor:[ZYHReadConfigManager sharedInstance].SetViewTextColor forState:UIControlStateNormal];
        [self.lightBlackChangeBtn setTitle:Localized(@"bookBottomYeJianTitle", nil) forState:UIControlStateNormal];
        
        _ZJJDslider.minimumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderLeftColor;
        _ZJJDslider.maximumTrackTintColor = [ZYHReadConfigManager sharedInstance].SliderRightColor;
        [_ZJJDslider setThumbImage:[self thumbImage] forState:UIControlStateNormal];
        [_ZJJDslider setThumbImage:[self thumbImage] forState:UIControlStateHighlighted];
    }
}

#pragma mark -
-(YDSlider *)ZJJDslider
{
    if (!_ZJJDslider) {
        _ZJJDslider = [[YDSlider alloc] init];
        _ZJJDslider.minimumValue = 0;
        _ZJJDslider.maximumValue = 1.0;
//        _ZJJDslider.layer.cornerRadius = 10.5;
//        _ZJJDslider.layer.masksToBounds = YES;
        _ZJJDslider.minimumTrackTintColor = UIColorFromRGB(0xFF6464);
        _ZJJDslider.maximumTrackTintColor = UIColorFromRGB(0xE2E2E2);
        [_ZJJDslider setThumbImage:[self thumbImage] forState:UIControlStateNormal];
        [_ZJJDslider setThumbImage:[self thumbImage] forState:UIControlStateHighlighted];
        _ZJJDslider.continuous = NO;
        [_ZJJDslider addTarget:self action:@selector(changeMsg:) forControlEvents:UIControlEventValueChanged];
    }
    return _ZJJDslider;
}

#pragma mark showMsg 拖动章节
-(void)changeMsg:(UISlider *)sender
{
//    self.SYCZJNameView.hidden = NO;
    if ([self.delegate respondsToSelector:@selector(menuViewJumpChapter:page:)]) {
        NSInteger index = sender.value;
        [self.delegate menuViewJumpChapter:index page:0];
    }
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
        if (_isNightTheme) {
            [UIColorFromRGB(0xFFFFFF) setFill];
        }else{
            [UIColorFromRGB(0xFFFFFF) setFill];
        }
        
        [path fill];
        image = UIGraphicsGetImageFromCurrentImageContext();
    }
    UIGraphicsEndImageContext();
    return image;
}

- (UIButton *)lastChapterBtn
{
    if (!_lastChapterBtn) {
        _lastChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _lastChapterBtn.frame = CGRectMake(0, 11, 88, 40);
        [_lastChapterBtn setTitle:Localized(@"ReadBottomSYZTitle", nil) forState:UIControlStateNormal];
        [_lastChapterBtn setTitleColor:HexStringColor(@"3C3C3C") forState:UIControlStateNormal];
        _lastChapterBtn.titleLabel.font = kFont(14);
        [_lastChapterBtn addTarget:self action:@selector(jumpChapter:) forControlEvents:UIControlEventTouchUpInside];

    }
    return _lastChapterBtn;
}

-(UIButton *)nextChapterBtn
{
    if (!_nextChapterBtn) {
        _nextChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _nextChapterBtn.frame = CGRectMake(screenWidth - 88, 11, 88, 40);
        [_nextChapterBtn setTitle:Localized(@"ReadBottomXYZTitle", nil) forState:UIControlStateNormal];
        [_nextChapterBtn setTitleColor:HexStringColor(@"3C3C3C") forState:UIControlStateNormal];
        _nextChapterBtn.titleLabel.font = kFont(14);
        [_nextChapterBtn addTarget:self action:@selector(jumpChapter:) forControlEvents:UIControlEventTouchUpInside];

    }
    return _nextChapterBtn;
}
    
- (void)setNowChapterDetailsModel:(BookChapterDetailsModel *)NowChapterDetailsModel{
    _NowChapterDetailsModel = NowChapterDetailsModel;
    
//    _SYCZJNameView.hidden = YES;
    
    _ZJJDslider.minimumValue = 0;
    _ZJJDslider.maximumValue = self.charpterIDsArr.count-1;
    
//    self.chapterLabel.text = NowChapterDetailsModel.title;
    if ([self.charpterIDsArr  containsObject:self.NowChapterDetailsModel.chapterid]) {
        NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
//        _LastChapterpage = index;
        _ZJJDslider.value = index;
    }
    
//    _chapterProgressLabel.text = [NSString stringWithFormat:@"%.1f%%",(float)index/(float)self.charpterIDsArr.count * 100.0];
}

#pragma mark - Button Click
-(void)jumpChapter:(UIButton *)sender
{
    if (sender == _nextChapterBtn) {
        if ([self.delegate respondsToSelector:@selector(menuViewJumpChapter:page:)]) {
            NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
            if (index==self.charpterIDsArr.count-1) {
                //当前在最后一章
            }else{
                [self.delegate menuViewJumpChapter:index+1 page:0];
                _ZJJDslider.value = index+1;
            }
        }
    }
    else{
        if ([self.delegate respondsToSelector:@selector(menuViewJumpChapter:page:)]) {
            NSInteger index = [self.charpterIDsArr indexOfObject:self.NowChapterDetailsModel.chapterid];
            if (index==0) {
                //当前在第一章
            }else{
                [self.delegate menuViewJumpChapter:index-1 page:0];
                _ZJJDslider.value = index-1;
            }
        }
        
    }
}

-(void)layoutSubviews
{
    [super layoutSubviews];
//48
    _ZJJDslider.frame = CGRectMake(90, 20.5, ViewSize(self).width - 90 - 90, 21);

}


@end

