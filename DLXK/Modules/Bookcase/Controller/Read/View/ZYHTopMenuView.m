//
//  ZYHTopMenuView.m
//  DLXK
//
//  Created by dlxk on 2021/7/22.
//

#import "ZYHTopMenuView.h"
#import "ZYHMenuView.h"
@interface ZYHTopMenuView ()

@end

@implementation ZYHTopMenuView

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
//    self.layer.shadowOffset = CGSizeMake(0,3);
//    self.layer.shadowRadius = 6;
//    self.layer.shadowOpacity = 1;
    
    [self setBackgroundColor:HexStringColor(@"#FFFFFF")];
    
    [self addSubview:self.LeftBackBtn];
    [self addSubview:self.FDownloadBtn];
    [self addSubview:self.TGiftBtn];
    [self addSubview:self.TPLBtn];
    [self addSubview:self.FMoreBtn];
    self.FDownloadBtn.hidden = YES;
    self.TGiftBtn.hidden = YES;
    
    [self refreshZYHTopMenuView];
}

- (void)refreshZYHTopMenuView{
    self.backgroundColor = [ZYHReadConfigManager sharedInstance].TCBGColor;
    
    _LeftBackBtn.imageView.image = [[UIImage imageNamed:@"Top_Icon_LBack"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_LeftBackBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
    
    _FDownloadBtn.imageView.image = [[UIImage imageNamed:@"Top_Icon_Dol"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_FDownloadBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
    
    _TGiftBtn.imageView.image = [[UIImage imageNamed:@"Top_Icon_Gift"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_TGiftBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
    
    _TPLBtn.imageView.image = [[UIImage imageNamed:@"Top_Icon_PL"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_TPLBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
    
    _FMoreBtn.imageView.image = [[UIImage imageNamed:@"Top_Icon_More"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    [_FMoreBtn.imageView setTintColor:[ZYHReadConfigManager sharedInstance].JRSJBtnBgColor];
    
    [_LeftBackBtn setImage:[[UIImage imageNamed:@"Top_Icon_LBack"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _LeftBackBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
    
    [_FDownloadBtn setImage:[[UIImage imageNamed:@"Top_Icon_Dol"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _FDownloadBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
    
    [_TGiftBtn setImage:[[UIImage imageNamed:@"Top_Icon_Gift"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _TGiftBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
    
    [_TPLBtn setImage:[[UIImage imageNamed:@"Top_Icon_PL"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _TPLBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
    
    [_FMoreBtn setImage:[[UIImage imageNamed:@"Top_Icon_More"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    _FMoreBtn.tintColor = [ZYHReadConfigManager sharedInstance].JRSJBtnBgColor;
}

- (UIButton *)LeftBackBtn{
    if (!_LeftBackBtn){
        _LeftBackBtn = [[UIButton alloc] init];
        _LeftBackBtn.backgroundColor = [UIColor clearColor];
        [_LeftBackBtn setImage:[UIImage imageNamed:@"Top_Icon_LBack"] forState:UIControlStateNormal];
        _LeftBackBtn.frame = CGRectMake(13, 5+LL_StatusBarHeight, 34, 34);
        [_LeftBackBtn addTarget:self action:@selector(ClickTopRightBackBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _LeftBackBtn;
}

- (UIButton *)FDownloadBtn{
    if (!_FDownloadBtn){
        _FDownloadBtn = [[UIButton alloc] init];
        _FDownloadBtn.backgroundColor = [UIColor clearColor];
        [_FDownloadBtn setImage:[UIImage imageNamed:@"Top_Icon_Dol"] forState:UIControlStateNormal];
        _FDownloadBtn.frame = CGRectMake(LL_ScreenWidth-141-34, 5+LL_StatusBarHeight, 34, 34);
        [_FDownloadBtn addTarget:self action:@selector(ClickFDownloadBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _FDownloadBtn;
}

- (UIButton *)TGiftBtn{
    if (!_TGiftBtn){
        _TGiftBtn = [[UIButton alloc] init];
        _TGiftBtn.backgroundColor = [UIColor clearColor];
        [_TGiftBtn setImage:[UIImage imageNamed:@"Top_Icon_Gift"] forState:UIControlStateNormal];
        _TGiftBtn.frame = CGRectMake(LL_ScreenWidth-99-34, 5+LL_StatusBarHeight, 34, 34);
        [_TGiftBtn addTarget:self action:@selector(ClickTGiftBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _TGiftBtn;
}

- (UIButton *)TPLBtn{
    if (!_TPLBtn){
        _TPLBtn = [[UIButton alloc] init];
        _TPLBtn.backgroundColor = [UIColor clearColor];
        [_TPLBtn setImage:[UIImage imageNamed:@"Top_Icon_PL"] forState:UIControlStateNormal];
        _TPLBtn.frame = CGRectMake(LL_ScreenWidth-57-34, 5+LL_StatusBarHeight, 34, 34);
        [_TPLBtn addTarget:self action:@selector(ClickTPLBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _TPLBtn;
}

- (UIButton *)FMoreBtn{
    if (!_FMoreBtn){
        _FMoreBtn = [[UIButton alloc] init];
        _FMoreBtn.backgroundColor = [UIColor clearColor];
        [_FMoreBtn setImage:[UIImage imageNamed:@"Top_Icon_More"] forState:UIControlStateNormal];
        _FMoreBtn.frame = CGRectMake(LL_ScreenWidth-15-34, 5+LL_StatusBarHeight, 34, 34);
        [_FMoreBtn addTarget:self action:@selector(ClickFMoreBtn) forControlEvents:UIControlEventTouchUpInside];
    }
    return _FMoreBtn;
}

- (void)ClickTopRightBackBtn{
    if (_delegate && [_delegate respondsToSelector:@selector(gotoTopLeftBack)]) {
        [_delegate gotoTopLeftBack];
    }
    [self refreshZYHTopMenuView];
}

- (void)ClickFDownloadBtn{
    if (_delegate && [_delegate respondsToSelector:@selector(gotoCache)]) {
        [_delegate gotoCache];
    }
    [self refreshZYHTopMenuView];
}

- (void)ClickTGiftBtn{
    if (_delegate && [_delegate respondsToSelector:@selector(gotoGiftView)]) {
        [_delegate gotoGiftView];
    }
    [self refreshZYHTopMenuView];
}

- (void)ClickTPLBtn{
    if (_delegate && [_delegate respondsToSelector:@selector(gotoPLView)]) {
        [_delegate gotoPLView];
    }
    [self refreshZYHTopMenuView];
}

- (void)ClickFMoreBtn{
    if (_delegate && [_delegate respondsToSelector:@selector(gotoTopMoreView)]) {
        [_delegate gotoTopMoreView];
    }
    [self refreshZYHTopMenuView];
}

@end
