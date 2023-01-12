//
//  NewBookGiftView.m
//  DLXK
//
//  Created by dlxk on 2022/9/20.
//

#import "NewBookGiftView.h"
#import "GiftsModel.h"
#import "GiftCollectionViewCell.h"
#import "RechargeViewController.h"
#import "FansGiftRankView.h"
#import "PlugARedEnvelopeViewController.h"

@interface NewBookGiftView()<UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,UIScrollViewDelegate>

@end
@implementation NewBookGiftView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setup];
    }
    return self;
}

-(void)setup{
    self.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.52];

    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    self.frame = window.bounds;
    [window addSubview:self];
    
    self.TopCloseBtn = [[UIButton alloc]init];
    self.TopCloseBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-499);
    [self.TopCloseBtn addTarget:self action:@selector(ClickCloseBtn) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.TopCloseBtn];
    
    self.AllBgView = [[UIView alloc]init];//499 450
    self.AllBgView.frame = CGRectMake(0, LL_ScreenHeight-499, LL_ScreenWidth, 499);
    [self.AllBgView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
    [self addSubview:self.AllBgView];
    
    self.HeadbgView = [[UIView alloc]init];
    self.HeadbgView.frame = CGRectMake(0, 0, LL_ScreenWidth, 54);
    [self.AllBgView addSubview:self.HeadbgView];
    
    self.SRHBLab = [[UILabel alloc]init];
    self.SRHBLab.font = kFont(14);
    self.SRHBLab.text = Localized(@"塞入红包", nil);
    [self.HeadbgView addSubview:self.SRHBLab];
    
    self.SRHBImgView = [[UIImageView alloc]init];
    self.SRHBImgView.image = [UIImage imageNamed:@"RedEnvelope_icon_JRFHBVC"];
    [self.HeadbgView addSubview:self.SRHBImgView];
    
    [self.SRHBLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.HeadbgView).offset(18);
        make.top.equalTo(self.HeadbgView).offset(17);
        make.width.lessThanOrEqualTo(LL_ScreenWidth-18-16-18-10);
        make.height.equalTo(20);
    }];

    [self.SRHBImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.SRHBLab.mas_right).offset(2);
        make.centerY.equalTo(self.SRHBLab);
        make.width.equalTo(12);
        make.height.equalTo(12);
    }];
    
    UIButton * SRHBBtn = [[UIButton alloc]init];
    SRHBBtn.frame = CGRectMake(0, 0, 100, 54);
    [SRHBBtn addTarget:self action:@selector(ClickSRHBB) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadbgView addSubview:SRHBBtn];
    
//    [SRHBBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.SRHBLab);
//        make.centerY.equalTo(self.SRHBLab);
//        make.right.equalTo(self.SRHBImgView);
//        make.height.equalTo(40);
//    }];
    
    self.HeadTitleLab = [[UILabel alloc]init];
    self.HeadTitleLab.font = BoldFont(18);
    self.HeadTitleLab.text = Localized(@"送礼物", nil);
    self.HeadTitleLab.frame = CGRectMake(0, 14, LL_ScreenWidth, 25);
    self.HeadTitleLab.textAlignment = 1;
    [self.HeadbgView addSubview:self.HeadTitleLab];
    
    self.HeadRightCloseBtn = [[UIButton alloc]init];
    self.HeadRightCloseBtn.frame = CGRectMake(LL_ScreenWidth-18-36, 0, 36+18, 54);
    [self.HeadRightCloseBtn addTarget:self action:@selector(ClickCloseBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadbgView addSubview:self.HeadRightCloseBtn];
    
    self.HeadLineView = [[UIView alloc]init];
    self.HeadLineView.backgroundColor = HexStringColor(@"#FF544C");
    self.HeadLineView.frame = CGRectMake(0, 53, LL_ScreenWidth, 1);
    [self.HeadbgView addSubview:self.HeadLineView];
    
    self.bgView = [[UIView alloc]init];
    self.bgView.frame = CGRectMake(0, 0, LL_ScreenWidth, 450);
    [self.AllBgView addSubview:self.bgView];
    
    self.XYBtn = [[UIButton alloc]init];
    [self.bgView addSubview:self.XYBtn];
    self.GYBtn = [[UIButton alloc]init];
    [self.bgView addSubview:self.GYBtn];
    self.DMBtn = [[UIButton alloc]init];
    [self.bgView addSubview:self.DMBtn];
    
    [_XYBtn setTitle:Localized(@"礼物", nil) forState:UIControlStateNormal];
    [_GYBtn setTitle:Localized(@"Vip专属", nil) forState:UIControlStateNormal];
    [_DMBtn setTitle:Localized(@"粉丝专属", nil) forState:UIControlStateNormal];
    
    CGRect LWrect = [Localized(@"礼物", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 30) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
    
    CGRect VIPrect = [Localized(@"Vip专属", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 30) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
    
    CGRect FSrect = [Localized(@"粉丝专属", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 30) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
    
    _XYBtn.frame = CGRectMake(10, 0, LWrect.size.width+16, 50);
    _GYBtn.frame = CGRectMake(11+LWrect.size.width+16, 0, VIPrect.size.width+16, 50);
    _DMBtn.frame = CGRectMake(11+LWrect.size.width+16+VIPrect.size.width+16, 0, FSrect.size.width+16, 50);
    
    
    
    _XYBtn.selected = YES;
    _GYBtn.selected = NO;
    _DMBtn.selected = NO;
    
    _XYBtn.titleLabel.font = BoldFont(16);
    _GYBtn.titleLabel.font = kFont(16);
    _DMBtn.titleLabel.font = kFont(16);

    [_XYBtn addTarget:self action:@selector(ClickXY) forControlEvents:UIControlEventTouchUpInside];
    [_GYBtn addTarget:self action:@selector(ClickGY) forControlEvents:UIControlEventTouchUpInside];
    [_DMBtn addTarget:self action:@selector(ClickDM) forControlEvents:UIControlEventTouchUpInside];
    
    self.RedLineView = [[UIView alloc]init];
    self.RedLineView.backgroundColor = HexStringColor(@"#FF544C");
    self.RedLineView.layer.cornerRadius = 1.5;
    [self.bgView addSubview:self.RedLineView];

    [self.RedLineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_XYBtn.mas_bottom).offset(-10);
        make.centerX.equalTo(_XYBtn);
        make.width.equalTo(20);
        make.height.equalTo(3);
    }];
    
    UIButton *ZSBHBtn = [[UIButton alloc]init];
    CGRect ZSPHrect = [Localized(@"赞赏排行", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 30) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
    [ZSBHBtn setTitle:Localized(@"赞赏排行", nil) forState:UIControlStateNormal];
    [ZSBHBtn setTitleColor:HexStringColor(@"#FF6464") forState:UIControlStateNormal];
    ZSBHBtn.titleLabel.font = kFont(14);
    [ZSBHBtn addTarget:self action:@selector(ClickZSPHBtn) forControlEvents:UIControlEventTouchUpInside];
    ZSBHBtn.frame = CGRectMake(LL_ScreenWidth-ZSPHrect.size.width-42, 0, ZSPHrect.size.width+42, 50);
    [self.bgView addSubview:ZSBHBtn];
    
    _headTagTitleScrollV = [[UIScrollView alloc]init];
    _headTagTitleScrollV.backgroundColor = [UIColor clearColor];
    _headTagTitleScrollV.contentSize = CGSizeMake(LL_ScreenWidth*3, 230);
    _headTagTitleScrollV.contentOffset = CGPointMake(0, 0);
    _headTagTitleScrollV.frame = CGRectMake(0, 63, LL_ScreenWidth, 230);
    self.headTagTitleScrollV.bounces = NO;
    self.headTagTitleScrollV.pagingEnabled = YES;
    _headTagTitleScrollV.delegate = self;
    [self.bgView addSubview:_headTagTitleScrollV];

    
    [self.headTagTitleScrollV addSubview:self.FcollectionView];
    self.FcollectionView.frame = CGRectMake(0, 0, screenWidth, 230);
    [self.headTagTitleScrollV addSubview:self.ScollectionView];
    self.ScollectionView.frame = CGRectMake(LL_ScreenWidth, 0, screenWidth, 230);
    [self.headTagTitleScrollV addSubview:self.TcollectionView];
    self.TcollectionView.frame = CGRectMake(LL_ScreenWidth*2, 0, screenWidth, 230);
    
    [_FcollectionView registerNib:[UINib nibWithNibName:NSStringFromClass([GiftCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([GiftCollectionViewCell class])];
    [_ScollectionView registerNib:[UINib nibWithNibName:NSStringFromClass([GiftCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([GiftCollectionViewCell class])];
    [_TcollectionView registerNib:[UINib nibWithNibName:NSStringFromClass([GiftCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([GiftCollectionViewCell class])];

    self.extraLabel = [[UILabel alloc]init];
    self.extraLabel.font = kFont(18);
    [self.bgView addSubview:self.extraLabel];
    
    self.NumberLab = [[UILabel alloc]init];
    _NumberLab.layer.borderWidth = 1;
    _NumberLab.layer.cornerRadius = 4;
    _NumberLab.layer.masksToBounds = YES;
    self.NumberLab.font = kFont(16);
    self.NumberLab.textAlignment = 1;
    [self.bgView addSubview:self.NumberLab];
    
    self.JSBtn = [[UIButton alloc]init];
    [self.bgView addSubview:self.JSBtn];
    
    self.ADDBtn = [[UIButton alloc]init];
    [self.bgView addSubview:self.ADDBtn];
    
    self.extraLabel.frame = CGRectMake(21, 322, LL_ScreenWidth-180, 25);
    self.NumberLab.frame = CGRectMake(LL_ScreenWidth-113, 320, 54, 29);
    self.JSBtn.frame = CGRectMake(LL_ScreenWidth-159, 319.5, 30, 30);
    self.ADDBtn.frame = CGRectMake(LL_ScreenWidth-43, 319.5, 30, 30);
    [self.JSBtn setImage:[UIImage imageNamed:@"BookDetails_SendGifts_Reduce"] forState:UIControlStateNormal];
    [self.ADDBtn setImage:[UIImage imageNamed:@"BookDetails_SendGifts_Add"] forState:UIControlStateNormal];
    [self.JSBtn addTarget:self action:@selector(reduceCount) forControlEvents:UIControlEventTouchUpInside];
    [self.ADDBtn addTarget:self action:@selector(increaceCount) forControlEvents:UIControlEventTouchUpInside];
    
    self.gifts = @[];
    
    self.giveButton = [[UIButton alloc]init];
    [self.bgView addSubview:self.giveButton];
    _giveButton.layer.masksToBounds = YES;
    _giveButton.layer.cornerRadius = 18.f;
    self.giveButton.frame = CGRectMake(LL_ScreenWidth/2.0-77, 371, 154, 36);
    self.giveButton.backgroundColor = HexStringColor(@"#FF6464");
    [self.giveButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    [self.giveButton addTarget:self action:@selector(SendGift) forControlEvents:UIControlEventTouchUpInside];
    
    _count = 1;
    _XYindex = 0;
    _GYindex = -1;
    _DMindex = -1;
    _itemW = floor((screenWidth - 36-36) / 4);
    _NumberLab.text = [NSString stringWithFormat:@"%zd", _count];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.AllBgView.backgroundColor = HexStringColor(@"#252727");
        
        self.HeadbgView.backgroundColor = HexStringColor(@"#252727");
        self.SRHBLab.textColor = HexStringColor(@"#FFFFFF");
        self.HeadTitleLab.textColor = HexStringColor(@"#FFFFFF");
        [_HeadRightCloseBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close_night"] forState:UIControlStateNormal];
        self.HeadLineView.backgroundColor = HexStringColor(@"#303030");
        
        self.bgView.backgroundColor = HexStringColor(@"#252727");
    
        [_XYBtn setTitleColor:HexStringColor(@"#686868") forState:UIControlStateNormal];
        [_XYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_GYBtn setTitleColor:HexStringColor(@"#686868") forState:UIControlStateNormal];
        [_GYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_DMBtn setTitleColor:HexStringColor(@"#686868") forState:UIControlStateNormal];
        [_DMBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        
        _headTagTitleScrollV.backgroundColor = HexStringColor(@"#252727");
        
        self.NumberLab.textColor = HexStringColor(@"#FFFFFF");
        self.NumberLab.layer.borderColor = HexStringColor(@"#5C5C5C").CGColor;
        
    }else{
        self.AllBgView.backgroundColor = [UIColor whiteColor];
        
        self.HeadbgView.backgroundColor = [UIColor whiteColor];
        self.SRHBLab.textColor = HexStringColor(@"#333333");
        self.HeadTitleLab.textColor = HexStringColor(@"#333333");
        [_HeadRightCloseBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close"] forState:UIControlStateNormal];
        self.HeadLineView.backgroundColor = HexStringColor(@"#F4F4F4");
        
        self.bgView.backgroundColor = [UIColor whiteColor];
    
        [_XYBtn setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        [_XYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_GYBtn setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        [_GYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_DMBtn setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        [_DMBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        
        _headTagTitleScrollV.backgroundColor = [UIColor whiteColor];
        
        self.NumberLab.textColor = HexStringColor(@"#333333");
        self.NumberLab.layer.borderColor = HexStringColor(@"#F1F1F1").CGColor;
    }
}

- (void)setOpenHead:(NSString *)OpenHead{
    _OpenHead = OpenHead;
    if ([_OpenHead isEqualToString:@"Yes"]) {
        self.TopCloseBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-499);
        self.AllBgView.frame = CGRectMake(0, LL_ScreenHeight-499, LL_ScreenWidth, 499);
        self.HeadbgView.frame = CGRectMake(0, 0, LL_ScreenWidth, 54);
        self.bgView.frame = CGRectMake(0, 54, LL_ScreenWidth, 450);
    } else {
        self.TopCloseBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-450);
        self.AllBgView.frame = CGRectMake(0, LL_ScreenHeight-450, LL_ScreenWidth, 450);
        self.HeadbgView.frame = CGRectMake(0, 5, LL_ScreenWidth, 54);
        self.bgView.frame = CGRectMake(0, 5, LL_ScreenWidth, 450);
    }
}

- (void)loadFansGiftData {
    [HttpTools PostGiftsNListWithParams:@{@"bid":[NSString stringWithFormat:@"%@",self.bookId]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSDictionary * giftDic = resDic[@"gift"];
            
            NSArray * NormalArr = giftDic[@"normal"];
            NSArray * VipArr = giftDic[@"vip"];
            NSArray * FansArr = giftDic[@"fans"];
            
            self.XYArray = NormalArr;
            self.GYArray = VipArr;
            self.DMArray = FansArr;
            
            if (self.XYArray.count>0) {
                GiftModel *model = [GiftModel mj_objectWithKeyValues:self.XYArray.firstObject];
                self.price = model.money.integerValue;
                self.gid = model.gid;
                [self updateGiveButtonStatus];
                [self.FcollectionView reloadData];
            }
            
            if (self.GYArray.count>0) {
                GiftModel *GYmodel = [GiftModel mj_objectWithKeyValues:self.GYArray.firstObject];
                if ([GYmodel.lock isEqualToString:@"0"]) {
                    self.GYindex = 0;
                }
            }
            
            if (self.DMArray.count>0) {
                GiftModel *DMmodel = [GiftModel mj_objectWithKeyValues:self.DMArray.firstObject];
                if ([DMmodel.lock isEqualToString:@"0"]) {
                    self.DMindex = 0;
                }
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:Localized(@"获取礼物列表失败", nil) toView:nil];
    }];
}

- (void)ClickSRHBB{
    PlugARedEnvelopeViewController *VC = [[PlugARedEnvelopeViewController alloc]init];
    VC.BookIDStr = _bookId;
    VC.BookNameStr = _bookName;
    dispatch_async(dispatch_get_main_queue(), ^{
        [[self getCurrentVC].navigationController pushViewController:VC animated:YES];
    });
    [self removeFromSuperview];
}

//获取当前屏幕显示的viewcontroller
- (UIViewController *)getCurrentVC
{
    UIViewController *rootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;

    UIViewController *currentVC = [self getCurrentVCFrom:rootViewController];

    return currentVC;
}

- (UIViewController *)getCurrentVCFrom:(UIViewController *)rootVC
{
    UIViewController *currentVC;
    if ([rootVC presentedViewController]) {
        // 视图是被presented出来的
        rootVC = [rootVC presentedViewController];
    }
    if ([rootVC isKindOfClass:[UITabBarController class]]) {
        // 根视图为UITabBarController
        currentVC = [self getCurrentVCFrom:[(UITabBarController *)rootVC selectedViewController]];
    } else if ([rootVC isKindOfClass:[UINavigationController class]]){
        // 根视图为UINavigationController
        currentVC = [self getCurrentVCFrom:[(UINavigationController *)rootVC visibleViewController]];
    }
    else {
        // 根视图为非导航类
        currentVC = rootVC;
    }
    return currentVC;
}


- (void)ClickCloseBtn{
    [self removeFromSuperview];
}

- (void)ClickZSPHBtn{
    [self removeFromSuperview];
    FansGiftRankView *RankView = [[NSBundle mainBundle]loadNibNamed:@"FansGiftRankView" owner:self options:nil].lastObject;
    RankView.BookFansId = self.bookId;
    [RankView loadFansGiftRankData];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView == self.headTagTitleScrollV) {
        CGFloat offSetW = scrollView.contentOffset.x;
        if (offSetW == 0) {
            [self ClickXY];
        }else if (offSetW == LL_ScreenWidth) {
            [self ClickGY];
        }else if (offSetW == LL_ScreenWidth*2) {
            [self ClickDM];
        }
    }
}

- (void)ClickXY{
    _XYBtn.selected = YES;
    _GYBtn.selected = NO;
    _DMBtn.selected = NO;
    _headTagTitleScrollV.contentOffset = CGPointMake(0, 0);
    [self.FcollectionView reloadData];
    
    [self.RedLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_XYBtn.mas_bottom).offset(-10);
        make.centerX.equalTo(_XYBtn);
        make.width.equalTo(20);
        make.height.equalTo(3);
    }];
    if (_XYindex>=0) {
        GiftModel *model = [GiftModel mj_objectWithKeyValues:self.XYArray[_XYindex]];
        if ([model.lock isEqualToString:@"0"]) {
            self.price = model.money.integerValue;
            self.gid = model.gid;
        }else {
            self.price = 0;
            self.gid = @"未选择";
        }
    } else {
        self.price = 0;
        self.gid = @"未选择";
    }
}

- (void)ClickGY{
    _XYBtn.selected = NO;
    _GYBtn.selected = YES;
    _DMBtn.selected = NO;
    _headTagTitleScrollV.contentOffset = CGPointMake(LL_ScreenWidth, 0);
    [self.ScollectionView reloadData];
    
    [self.RedLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_GYBtn.mas_bottom).offset(-10);
        make.centerX.equalTo(_GYBtn);
        make.width.equalTo(20);
        make.height.equalTo(3);
    }];
    
    if (_GYindex>=0) {
        GiftModel *model = [GiftModel mj_objectWithKeyValues:self.GYArray[_GYindex]];
        if ([model.lock isEqualToString:@"0"]) {
            self.price = model.money.integerValue;
            self.gid = model.gid;
        }else {
            self.price = 0;
            self.gid = @"未选择";
        }
    } else {
        self.price = 0;
        self.gid = @"未选择";
    }
}

- (void)ClickDM{
    _XYBtn.selected = NO;
    _GYBtn.selected = NO;
    _DMBtn.selected = YES;
    _headTagTitleScrollV.contentOffset = CGPointMake(LL_ScreenWidth*2, 0);
    [self.TcollectionView reloadData];
    
    [self.RedLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(_DMBtn.mas_bottom).offset(-10);
        make.centerX.equalTo(_DMBtn);
        make.width.equalTo(20);
        make.height.equalTo(3);
    }];
    if (_DMindex>=0) {
        GiftModel *model = [GiftModel mj_objectWithKeyValues:self.DMArray[_DMindex]];
        if ([model.lock isEqualToString:@"0"]) {
            self.price = model.money.integerValue;
            self.gid = model.gid;
        }else {
            self.price = 0;
            self.gid = @"未选择";
        }
    } else {
        self.price = 0;
        self.gid = @"未选择";
    }
}

- (void)reduceCount{
    if (_count == 0) {
        return;
    }
    _count --;
    _NumberLab.text = [NSString stringWithFormat:@"%zd", _count];
    [self updateGiveButtonStatus];
}

- (void)increaceCount{
    _count ++;
    _NumberLab.text = [NSString stringWithFormat:@"%zd", _count];
    [self updateGiveButtonStatus];
}

- (void)SendGift{
    NSInteger count = _NumberLab.text.integerValue;
    NSInteger integral = _price * count;
    if (integral < [UserModel sharedUserModel].money.integerValue) {
        if (_count == 0) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"giveGiftsZeroCheckTitle", nil) toView:nil];
            return;
        }
        if ([_gid isEqualToString:@"未选择"]) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"未选择礼物", nil) toView:nil];
            return;
        }
//        NSLog(@"%@",[NSString stringWithFormat:@"%@",_gid]);
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools giveGiftsWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_bookId], @"num":[NSString stringWithFormat:@"%ld",(long)_count], @"gid":[NSString stringWithFormat:@"%@",_gid],@"cid":[NSString stringWithFormat:@"%@",_cid],@"did":[NSString stringWithFormat:@"%@",_did]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            BaseModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"giveGiftsSuccessTitle", nil) toView:nil];

                NSInteger money = [UserModel sharedUserModel].money.integerValue;
                money -= self.price * self.count;
                [UserModel sharedUserModel].money = [NSString stringWithFormat:@"%zd", money];

                [UserDefaults setObject:[UserModel sharedUserModel].mj_JSONString forKey:kUserInfoKey];
                [UserDefaults synchronize];

            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:nil];
        }];
    }else{
        RechargeViewController *centerVc = [[RechargeViewController alloc] init];
        [self.viewController.navigationController pushViewController:centerVc animated:YES];
    }
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (collectionView == _FcollectionView) {
        return _XYArray.count;
    }else if (collectionView == _ScollectionView) {
        return _GYArray.count;
    }else {
        return _DMArray.count;
    }
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
//    GiftCollectionViewCell *cell = (GiftCollectionViewCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"cellId" forIndexPath:indexPath];
    GiftCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([GiftCollectionViewCell class]) forIndexPath:indexPath];
    if (collectionView == _FcollectionView) {
        NSDictionary * Dic = _XYArray[indexPath.row];
        GiftModel *model = [GiftModel mj_objectWithKeyValues:Dic];
        cell.model = model;
        cell.cellSelected = (indexPath.row == _XYindex);
    }else if (collectionView == _ScollectionView) {
        NSDictionary * Dic = _GYArray[indexPath.row];
        GiftModel *model = [GiftModel mj_objectWithKeyValues:Dic];
        cell.model = model;
        cell.cellSelected = (indexPath.row == _GYindex);
    }else {
        NSDictionary * Dic = _DMArray[indexPath.row];
        GiftModel *model = [GiftModel mj_objectWithKeyValues:Dic];
        cell.model = model;
        cell.cellSelected = (indexPath.row == _DMindex);
    }
    
    
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {

    return CGSizeMake(_itemW, 108);
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
    return 12;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
    return 8;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 0, 0, 0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (collectionView == _FcollectionView) {
        NSDictionary * Dic = _XYArray[indexPath.row];
        GiftModel *model = [GiftModel mj_objectWithKeyValues:Dic];
        if ([model.lock isEqualToString:@"0"]) {
            _XYindex = indexPath.row;
            self.price = model.money.integerValue;
            self.gid = model.gid;
        } else {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"未满足条件", nil) toView:nil];
        }
        [self.FcollectionView reloadData];
    }else if (collectionView == _ScollectionView) {
        NSDictionary * Dic = _GYArray[indexPath.row];
        GiftModel *model = [GiftModel mj_objectWithKeyValues:Dic];
        if ([model.lock isEqualToString:@"0"]) {
            _GYindex = indexPath.row;
            self.price = model.money.integerValue;
            self.gid = model.gid;
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@%@",Localized(@"粉丝等级需要达到", nil),model.lvname] toView:nil];
        }
        [self.ScollectionView reloadData];
    }else {
        NSDictionary * Dic = _DMArray[indexPath.row];
        GiftModel *model = [GiftModel mj_objectWithKeyValues:Dic];
        if ([model.lock isEqualToString:@"0"]) {
            _DMindex = indexPath.row;
            self.price = model.money.integerValue;
            self.gid = model.gid;
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@%@",Localized(@"粉丝等级需要达到", nil),model.lvname] toView:nil];
        }
        [self.TcollectionView reloadData];
    }
    [self updateGiveButtonStatus];
}

- (void)updateGiveButtonStatus {
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.AllBgView.backgroundColor = HexStringColor(@"#252727");
        
        self.HeadbgView.backgroundColor = HexStringColor(@"#252727");
        self.SRHBLab.textColor = HexStringColor(@"#FFFFFF");
        self.HeadTitleLab.textColor = HexStringColor(@"#FFFFFF");
        [_HeadRightCloseBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close_night"] forState:UIControlStateNormal];
        self.HeadLineView.backgroundColor = HexStringColor(@"#303030");
        
        self.bgView.backgroundColor = HexStringColor(@"#252727");
    
        [_XYBtn setTitleColor:HexStringColor(@"#686868") forState:UIControlStateNormal];
        [_XYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_GYBtn setTitleColor:HexStringColor(@"#686868") forState:UIControlStateNormal];
        [_GYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_DMBtn setTitleColor:HexStringColor(@"#686868") forState:UIControlStateNormal];
        [_DMBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        
        _headTagTitleScrollV.backgroundColor = HexStringColor(@"#252727");
        
        self.NumberLab.textColor = HexStringColor(@"#FFFFFF");
        self.NumberLab.layer.borderColor = HexStringColor(@"#5C5C5C").CGColor;
        
    }else{
        self.AllBgView.backgroundColor = [UIColor whiteColor];
        
        self.HeadbgView.backgroundColor = [UIColor whiteColor];
        self.SRHBLab.textColor = HexStringColor(@"#333333");
        self.HeadTitleLab.textColor = HexStringColor(@"#333333");
        [_HeadRightCloseBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close"] forState:UIControlStateNormal];
        self.HeadLineView.backgroundColor = HexStringColor(@"#F4F4F4");
        
        self.bgView.backgroundColor = [UIColor whiteColor];
    
        [_XYBtn setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        [_XYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_GYBtn setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        [_GYBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_DMBtn setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        [_DMBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        
        _headTagTitleScrollV.backgroundColor = [UIColor whiteColor];
        
        self.NumberLab.textColor = HexStringColor(@"#333333");
        self.NumberLab.layer.borderColor = HexStringColor(@"#F1F1F1").CGColor;
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        if ([UserModel sharedUserModel].money.length > 0) {
            NSString *scoreDesc = [NSString stringWithFormat:NSLocalizedStringForKey(@"extraIntegralTitle", nil), [UserModel sharedUserModel].money];
            NSMutableAttributedString *scoreMDesc = [[NSMutableAttributedString alloc] initWithString:scoreDesc];
            [scoreMDesc addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x7C7C7C) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFB5B5B) range:[scoreDesc rangeOfString:[UserModel sharedUserModel].money]];
            _extraLabel.attributedText = scoreMDesc;
        }
        _giveButton.backgroundColor = HexStringColor(@"#252727");
        NSInteger count = _NumberLab.text.integerValue;
        NSInteger integral = _price * count;
        if (integral < [UserModel sharedUserModel].money.integerValue) {
            _giveButton.backgroundColor = HexStringColor(@"#FF544C");
            [_giveButton setTitle:NSLocalizedStringForKey(@"DashangTitle", nil) forState:UIControlStateNormal];
        } else {
            _giveButton.backgroundColor = UIColorFromRGB(0xcccccc);
            [_giveButton setTitle:NSLocalizedStringForKey(@"extraNoEnoughTitle", nil) forState:UIControlStateNormal];
        }
    }else{
        if ([UserModel sharedUserModel].money.length > 0) {
            NSString *scoreDesc = [NSString stringWithFormat:NSLocalizedStringForKey(@"extraIntegralTitle", nil), [UserModel sharedUserModel].money];
            NSMutableAttributedString *scoreMDesc = [[NSMutableAttributedString alloc] initWithString:scoreDesc];
            [scoreMDesc addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFB5B5B) range:[scoreDesc rangeOfString:[UserModel sharedUserModel].money]];
            _extraLabel.attributedText = scoreMDesc;
        }
        
        NSInteger count = _NumberLab.text.integerValue;
        NSInteger integral = _price * count;
        if (integral < [UserModel sharedUserModel].money.integerValue) {
            _giveButton.backgroundColor = HexStringColor(@"#FF544C");
            [_giveButton setTitle:NSLocalizedStringForKey(@"DashangTitle", nil) forState:UIControlStateNormal];
        } else {
            _giveButton.backgroundColor = UIColorFromRGB(0xcccccc);
            [_giveButton setTitle:NSLocalizedStringForKey(@"extraNoEnoughTitle", nil) forState:UIControlStateNormal];
        }
    }
}


- (UICollectionView *)FcollectionView {
    if (!_FcollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _FcollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, screenWidth, screenHeight - LL_StatusBarAndNavigationBarHeight - kTabBarHeight) collectionViewLayout:layout];
        _FcollectionView.showsHorizontalScrollIndicator = NO;
        _FcollectionView.showsVerticalScrollIndicator = NO;
        _FcollectionView.backgroundColor = [UIColor clearColor];
        [self.FcollectionView registerClass:[GiftCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
        _FcollectionView.dataSource = self;
        _FcollectionView.delegate = self;
        _FcollectionView.contentInset = UIEdgeInsetsMake(0, 18, 0, 18);
    }
    return _FcollectionView;
}

- (UICollectionView *)ScollectionView {
    if (!_ScollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _ScollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, 154) collectionViewLayout:layout];
        _ScollectionView.showsHorizontalScrollIndicator = NO;
        _ScollectionView.showsVerticalScrollIndicator = NO;
        _ScollectionView.backgroundColor = [UIColor clearColor];
        [_ScollectionView registerClass:[GiftCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
        _ScollectionView.dataSource = self;
        _ScollectionView.delegate = self;
        _ScollectionView.contentInset = UIEdgeInsetsMake(0, 18, 0, 18);
    }
    return _ScollectionView;
}

- (UICollectionView *)TcollectionView {
    if (!_TcollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _TcollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, 154) collectionViewLayout:layout];
        _TcollectionView.showsHorizontalScrollIndicator = NO;
        _TcollectionView.showsVerticalScrollIndicator = NO;
        _TcollectionView.backgroundColor = [UIColor clearColor];
        [_TcollectionView registerClass:[GiftCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
        _TcollectionView.dataSource = self;
        _TcollectionView.delegate = self;
        _TcollectionView.contentInset = UIEdgeInsetsMake(0, 18, 0, 18);
    }
    return _TcollectionView;
}

@end
