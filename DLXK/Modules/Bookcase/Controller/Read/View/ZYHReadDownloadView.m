//
//  ZYHReadDownloadView.m
//  DLXK
//
//  Created by dlxk on 2021/7/1.
//

#import "ZYHReadDownloadView.h"
#import "RechargeViewController.h"
#import "LSYBatchSubscribeViewController.h"
#import "LSYSubscribeModel.h"
#import "ChooseYHJView.h"
#import "MemberCenterViewController.h"
@interface ZYHReadDownloadView ()<ChooseYHJViewDelegate>
@end
@implementation ZYHReadDownloadView

- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self != nil) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI{
    UIView * BgView = [[UIView alloc]init];
    BgView.frame = CGRectMake(0, 0, LL_ScreenWidth, 488);
    BgView.layer.cornerRadius = 12;
//    BgView.layer.masksToBounds = YES;
    BgView.backgroundColor = [UIColor whiteColor];
    [self addSubview:BgView];
    
    _AllfeeView = [[UIView alloc]init];
    _AllfeeView.frame = CGRectMake(16, 20, LL_ScreenWidth-32, 50);
    _AllfeeView.layer.cornerRadius = 8;
    _AllfeeView.layer.masksToBounds = YES;
    _AllfeeView.backgroundColor = [UIColor whiteColor];
    _AllfeeView.layer.borderWidth = 1;
    _AllfeeView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    [BgView addSubview:_AllfeeView];

    _AllfeeLabel = [[UILabel alloc] init];
    _AllfeeLabel.font = kFont(16);
    _AllfeeLabel.textColor = HexStringColor(@"#FF544C");
    _AllfeeLabel.frame = CGRectMake(0, 0, LL_ScreenWidth-32, 50);
    _AllfeeLabel.text = Localized(@"所有免费章节(含已订)", nil);
    _AllfeeLabel.textAlignment = 1;
    [_AllfeeView addSubview:_AllfeeLabel];

    _TenView = [[UIView alloc]init];
    _TenView.frame = CGRectMake(16, 86, LL_ScreenWidth/3.0-18, 59);
    _TenView.layer.cornerRadius = 8;
    _TenView.layer.masksToBounds = YES;
    _TenView.backgroundColor = HexStringColor(@"#F5F5F5");
    _TenView.layer.borderWidth = 1;
    _TenView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    [BgView addSubview:_TenView];

    _TenLabel = [[UILabel alloc] init];
    _TenLabel.font = kFont(14);
    _TenLabel.textColor = HexStringColor(@"#222222");
    _TenLabel.frame = CGRectMake(0, 8, LL_ScreenWidth/3.0-18, 20);
    _TenLabel.text = @"后10章";
    _TenLabel.textAlignment = 1;
    [_TenView addSubview:_TenLabel];
    
    _TenMoneyLabel = [[UILabel alloc] init];
    _TenMoneyLabel.font = kFont(12);
    _TenMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    _TenMoneyLabel.frame = CGRectMake(0, 34, LL_ScreenWidth/3.0-18, 17);
    _TenMoneyLabel.text = @"430星空币";
    _TenMoneyLabel.textAlignment = 1;
    [_TenView addSubview:_TenMoneyLabel];
    
    _thirtyView = [[UIView alloc]init];
    _thirtyView.frame = CGRectMake(27+LL_ScreenWidth/3.0-18, 86, LL_ScreenWidth/3.0-18, 59);
    _thirtyView.layer.cornerRadius = 8;
    _thirtyView.layer.masksToBounds = YES;
    _thirtyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _thirtyView.layer.borderWidth = 1;
    _thirtyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    [BgView addSubview:_thirtyView];

    _thirtyLabel = [[UILabel alloc] init];
    _thirtyLabel.font = kFont(14);
    _thirtyLabel.textColor = HexStringColor(@"#222222");
    _thirtyLabel.frame = CGRectMake(0, 8, LL_ScreenWidth/3.0-18, 20);
    _thirtyLabel.text = @"后30章";
    _thirtyLabel.textAlignment = 1;
    [_thirtyView addSubview:_thirtyLabel];
    
    _thirtyMoneyLabel = [[UILabel alloc] init];
    _thirtyMoneyLabel.font = kFont(12);
    _thirtyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    _thirtyMoneyLabel.frame = CGRectMake(0, 34, LL_ScreenWidth/3.0-18, 17);
    _thirtyMoneyLabel.text = @"430星空币";
    _thirtyMoneyLabel.textAlignment = 1;
    [_thirtyView addSubview:_thirtyMoneyLabel];
    
    _fiftyView = [[UIView alloc]init];
    _fiftyView.frame = CGRectMake(38+LL_ScreenWidth/3.0-18+LL_ScreenWidth/3.0-18, 86, LL_ScreenWidth/3.0-18, 54);
    _fiftyView.layer.cornerRadius = 8;
    _fiftyView.layer.masksToBounds = YES;
    _fiftyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _fiftyView.layer.borderWidth = 1;
    _fiftyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    [BgView addSubview:_fiftyView];

    _fiftyLabel = [[UILabel alloc] init];
    _fiftyLabel.font = kFont(14);
    _fiftyLabel.textColor = HexStringColor(@"#222222");
    _fiftyLabel.frame = CGRectMake(0, 8, LL_ScreenWidth/3.0-18, 20);
    _fiftyLabel.text = @"后50章";
    _fiftyLabel.textAlignment = 1;
    [_fiftyView addSubview:_fiftyLabel];
    
    _fiftyMoneyLabel = [[UILabel alloc] init];
    _fiftyMoneyLabel.font = kFont(12);
    _fiftyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    _fiftyMoneyLabel.frame = CGRectMake(0, 34, LL_ScreenWidth/3.0-18, 17);
    _fiftyMoneyLabel.text = @"430星空币";
    _fiftyMoneyLabel.textAlignment = 1;
    [_fiftyView addSubview:_fiftyMoneyLabel];
    
    _OnehundredView = [[UIView alloc]init];
    _OnehundredView.frame = CGRectMake(16, 157, LL_ScreenWidth/3.0-18, 59);
    _OnehundredView.layer.cornerRadius = 8;
    _OnehundredView.layer.masksToBounds = YES;
    _OnehundredView.backgroundColor = HexStringColor(@"#F5F5F5");
    _OnehundredView.layer.borderWidth = 1;
    _OnehundredView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    [BgView addSubview:_OnehundredView];

    _OnehundredLabel = [[UILabel alloc] init];
    _OnehundredLabel.font = kFont(14);
    _OnehundredLabel.textColor = HexStringColor(@"#222222");
    _OnehundredLabel.frame = CGRectMake(0, 8, LL_ScreenWidth/3.0-18, 20);
    _OnehundredLabel.text = @"后100章";
    _OnehundredLabel.textAlignment = 1;
    [_OnehundredView addSubview:_OnehundredLabel];
    
    _OnehundredMoneyLabel = [[UILabel alloc] init];
    _OnehundredMoneyLabel.font = kFont(12);
    _OnehundredMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    _OnehundredMoneyLabel.frame = CGRectMake(0, 34, LL_ScreenWidth/3.0-18, 17);
    _OnehundredMoneyLabel.text = @"430星空币";
    _OnehundredMoneyLabel.textAlignment = 1;
    [_OnehundredView addSubview:_OnehundredMoneyLabel];
    
    _AllZJView = [[UIView alloc]init];
    _AllZJView.frame = CGRectMake(27+LL_ScreenWidth/3.0-18, 157, LL_ScreenWidth/3.0-18, 59);
    _AllZJView.layer.cornerRadius = 8;
    _AllZJView.layer.masksToBounds = YES;
    _AllZJView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllZJView.layer.borderWidth = 1;
    _AllZJView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    [BgView addSubview:_AllZJView];

    _AllZJLabel = [[UILabel alloc] init];
    _AllZJLabel.font = kFont(14);
    _AllZJLabel.textColor = HexStringColor(@"#222222");
    _AllZJLabel.frame = CGRectMake(0, 8, LL_ScreenWidth/3.0-18, 20);
    _AllZJLabel.text = @"剩余全部48章";
    _AllZJLabel.textAlignment = 1;
    [_AllZJView addSubview:_AllZJLabel];
    
    _AllZJMoneyLabel = [[UILabel alloc] init];
    _AllZJMoneyLabel.font = kFont(12);
    _AllZJMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    _AllZJMoneyLabel.frame = CGRectMake(0, 34, LL_ScreenWidth/3.0-18, 17);
    _AllZJMoneyLabel.text = @"430星空币";
    _AllZJMoneyLabel.textAlignment = 1;
    [_AllZJView addSubview:_AllZJMoneyLabel];
    
    _DiYBtn = [[UIButton alloc]init];
    _DiYBtn.backgroundColor = HexStringColor(@"#F5F5F5");
    _DiYBtn.frame = CGRectMake(38+LL_ScreenWidth/3.0-18+LL_ScreenWidth/3.0-18, 157, LL_ScreenWidth/3.0-18, 59);
    [_DiYBtn setTitleColor:HexStringColor(@"#222222") forState:UIControlStateNormal];
    [_DiYBtn setTitle:@"自定义" forState:UIControlStateNormal];
    _DiYBtn.titleLabel.font = kFont(14);
    _DiYBtn.layer.cornerRadius = 8;
    _DiYBtn.layer.masksToBounds = YES;
    [_DiYBtn addTarget:self action:@selector(DiYBtnClick) forControlEvents:UIControlEventTouchUpInside];
    [BgView addSubview:_DiYBtn];
    
    
    _RealPayLabel = [[UILabel alloc] init];
    _RealPayLabel.frame = CGRectMake(16,232,screenWidth - 100,22);
    _RealPayLabel.font = kFont(16);
    _RealPayLabel.textColor = UIColorFromRGB(0x212121);

    _RealPayLabel.text = @"实付 0 星空币";//[NSString stringWithFormat:@"总计 %@ 星空币",[UserModel sharedUserModel].money];
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:@"总计 0 星空币"];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,1)];
    _RealPayLabel.attributedText = Availatt;
    [BgView addSubview:_RealPayLabel];
    self.AllTypeStr = @"No";
    self.AllPriceStr = @"0";
    
    _YHJLab = [[UILabel alloc]init];
    _YHJLab.text = Localized(@"不使用订阅券",nil);
    _YHJLab.font = kFont(16);
    _YHJLab.textColor = HexStringColor(@"#3C3C3C");
    _YHJLab.textAlignment = 2;
    [BgView addSubview:_YHJLab];
    [self.YHJLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(BgView).offset(-42);
        make.top.equalTo(BgView).offset(232);
        make.height.equalTo(22);
    }];
    
    UIImageView * BRimgView = [[UIImageView alloc]init];
    BRimgView.image = [UIImage imageNamed:@"DingYue_icon_Right20"];
    [BgView addSubview:BRimgView];
    [BRimgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_YHJLab.mas_right).offset(6);
        make.top.equalTo(_YHJLab).offset(1);
        make.width.equalTo(20);
        make.height.equalTo(20);
    }];
    
    UIButton * OpenYHJBtn = [[UIButton alloc]init];
    OpenYHJBtn.frame = CGRectMake(screenWidth-200, 222, 200, 40);
    [OpenYHJBtn addTarget:self action:@selector(ClickOpenYHJ) forControlEvents:UIControlEventTouchUpInside];
    [BgView addSubview:OpenYHJBtn];

    _BalanceLabel = [[UILabel alloc] init];
    _BalanceLabel.frame = CGRectMake(16,262,screenWidth - 150,20);
    _BalanceLabel.font = kFont(14);
    _BalanceLabel.textColor = UIColorFromRGB(0x9C9C9C);
    _BalanceLabel.text = @"余额 0 星空币";
    _BalanceLabel.text = [NSString stringWithFormat:@"当前余额 %@ 星空币",[UserModel sharedUserModel].money];
    [BgView addSubview:_BalanceLabel];
    
    _gotoChargeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _gotoChargeBtn.frame = CGRectMake(screenWidth - 16 - 60, 253, 60, 40);
    [_gotoChargeBtn setTitle:Localized(@"去充值", nil) forState:0];
    [_gotoChargeBtn setTitleColor:UIColorFromRGB(0xFF6464) forState:0];
    _gotoChargeBtn.titleLabel.font = kFont(16);
    _gotoChargeBtn.tag = 0;
    _gotoChargeBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    [_gotoChargeBtn addTarget:self action:@selector(btnClick) forControlEvents:UIControlEventTouchUpInside];
    [BgView addSubview:_gotoChargeBtn];
    
    _buyBatchChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _buyBatchChapterBtn.frame = CGRectMake(16, 300, screenWidth - 32, 44);
    _buyBatchChapterBtn.layer.cornerRadius = 22;
    _buyBatchChapterBtn.clipsToBounds = YES;
    
//    _buyBatchChapterBtn.backgroundColor = UIColorFromRGB(0xCCCCCC);
    [_buyBatchChapterBtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFF9393),UIColorFromRGB(0xFF5C5C)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(screenWidth - 32, 44)] forState:UIControlStateNormal];
    [_buyBatchChapterBtn setTitleColor:UIColor.whiteColor forState:0];
    [_buyBatchChapterBtn setTitle:@"订阅下载" forState:0];
    _buyBatchChapterBtn.titleLabel.font = BoldFont(18);
    _buyBatchChapterBtn.tag = 2;
    [_buyBatchChapterBtn addTarget:self action:@selector(DYXZClick) forControlEvents:UIControlEventTouchUpInside];
    [BgView addSubview:_buyBatchChapterBtn];
    
    [_AllfeeView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickAllFee)]];
    [_TenView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickTen)]];
    [_thirtyView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickThir)]];
    [_fiftyView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickFif)]];
    [_OnehundredView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickOne)]];
    [_AllZJView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickAllZJ)]];
}

- (void)ClickAllFee{
    _AllfeeView.backgroundColor = [UIColor whiteColor];
    _AllfeeView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _AllfeeLabel.textColor = HexStringColor(@"#FF544C");
    
    _TenView.backgroundColor = HexStringColor(@"#F5F5F5");
    _TenView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _TenLabel.textColor = HexStringColor(@"#222222");
    _TenMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _thirtyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _thirtyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _thirtyLabel.textColor = HexStringColor(@"#222222");
    _thirtyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _fiftyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _fiftyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _fiftyLabel.textColor = HexStringColor(@"#222222");
    _fiftyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _OnehundredView.backgroundColor = HexStringColor(@"#F5F5F5");
    _OnehundredView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _OnehundredLabel.textColor = HexStringColor(@"#222222");
    _OnehundredMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _AllZJView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllZJView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllZJLabel.textColor = HexStringColor(@"#222222");
    _AllZJMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    self.SelectDowArr = [[NSMutableArray alloc]init];
    for (int i = 0; i<self.list.count; i++) {
        BookChapterDetailsModel *model = self.list[i];
        if ([model.price intValue] == 0) {
            [self.SelectDowArr addObject:model.chapterid];
        }
    }
    [_buyBatchChapterBtn setTitle:@"订阅下载" forState:0];
    
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:@"总计 0 星空币"];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,1)];
    _RealPayLabel.attributedText = Availatt;
    self.AllTypeStr = @"No";
    self.AllPriceStr = @"0";
}

- (void)ClickTen{
    _AllfeeView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllfeeView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllfeeLabel.textColor = HexStringColor(@"#222222");
    
    _TenView.backgroundColor = [UIColor whiteColor];
    _TenView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _TenLabel.textColor = HexStringColor(@"#FF544C");
    _TenMoneyLabel.textColor = HexStringColor(@"#FF544C");
    
    _thirtyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _thirtyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _thirtyLabel.textColor = HexStringColor(@"#222222");
    _thirtyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _fiftyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _fiftyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _fiftyLabel.textColor = HexStringColor(@"#222222");
    _fiftyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _OnehundredView.backgroundColor = HexStringColor(@"#F5F5F5");
    _OnehundredView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _OnehundredLabel.textColor = HexStringColor(@"#222222");
    _OnehundredMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _AllZJView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllZJView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllZJLabel.textColor = HexStringColor(@"#222222");
    _AllZJMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    self.SelectDowArr = [[NSMutableArray alloc]init];
    int aa = 0;
    for (int i = 0; i<self.list.count; i++) {
        BookChapterDetailsModel *model = self.list[i];
        if (i >= self.chapter&&i <= self.chapter+10) {
            [self.SelectDowArr addObject:model.chapterid];
            aa = aa + [model.price intValue];
        }
    }
    _TenMoneyLabel.text = [NSString stringWithFormat:@"%d%@",aa,Localized(@"rechargeXingKongBiTitle", nil)];
    [_buyBatchChapterBtn setTitle:@"订阅下载" forState:0];
    
    NSString * Pr = [NSString stringWithFormat:@"%d",aa];
    self.AllTypeStr = @"No";
    self.AllPriceStr = Pr;
    if (self.YHJId.length>0) {
        NSInteger DAZEPrice = aa*[self.YHJZKStr intValue]/100.0;
        NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)aa,(long)DAZEPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)aa].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

        _RealPayLabel.attributedText = Availatt;
    }else{
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"总计 %d %@",aa,Localized(@"rechargeXingKongBiTitle", nil)]];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,Pr.length)];
        _RealPayLabel.attributedText = Availatt;
    }
}

- (void)ClickThir{
    _AllfeeView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllfeeView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllfeeLabel.textColor = HexStringColor(@"#222222");
    
    _TenView.backgroundColor = HexStringColor(@"#F5F5F5");
    _TenView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _TenLabel.textColor = HexStringColor(@"#222222");
    _TenMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _thirtyView.backgroundColor = [UIColor whiteColor];
    _thirtyView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _thirtyLabel.textColor = HexStringColor(@"#FF544C");
    _thirtyMoneyLabel.textColor = HexStringColor(@"#FF544C");
    
    _fiftyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _fiftyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _fiftyLabel.textColor = HexStringColor(@"#222222");
    _fiftyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _OnehundredView.backgroundColor = HexStringColor(@"#F5F5F5");
    _OnehundredView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _OnehundredLabel.textColor = HexStringColor(@"#222222");
    _OnehundredMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _AllZJView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllZJView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllZJLabel.textColor = HexStringColor(@"#222222");
    _AllZJMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    self.SelectDowArr = [[NSMutableArray alloc]init];
    int aa = 0;
    for (int i = 0; i<self.list.count; i++) {
        BookChapterDetailsModel *model = self.list[i];
        if (i >= self.chapter&&i <= self.chapter+30) {
            [self.SelectDowArr addObject:model.chapterid];
            aa = aa + [model.price intValue];
        }
    }
    [_buyBatchChapterBtn setTitle:@"订阅下载" forState:0];
    
    NSString * Pr = [NSString stringWithFormat:@"%d",aa];
    self.AllTypeStr = @"No";
    self.AllPriceStr = Pr;
    if (self.YHJId.length>0) {
        NSInteger DAZEPrice = aa*[self.YHJZKStr intValue]/100.0;
        NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)aa,(long)DAZEPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)aa].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

        _RealPayLabel.attributedText = Availatt;
    }else{
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"总计 %d %@",aa,Localized(@"rechargeXingKongBiTitle", nil)]];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,Pr.length)];
        _RealPayLabel.attributedText = Availatt;
    }
}

- (void)ClickFif{
    _AllfeeView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllfeeView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllfeeLabel.textColor = HexStringColor(@"#222222");
    
    _TenView.backgroundColor = HexStringColor(@"#F5F5F5");
    _TenView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _TenLabel.textColor = HexStringColor(@"#222222");
    _TenMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _thirtyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _thirtyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _thirtyLabel.textColor = HexStringColor(@"#222222");
    _thirtyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _fiftyView.backgroundColor = [UIColor whiteColor];
    _fiftyView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _fiftyLabel.textColor = HexStringColor(@"#FF544C");
    _fiftyMoneyLabel.textColor = HexStringColor(@"#FF544C");
    
    _OnehundredView.backgroundColor = HexStringColor(@"#F5F5F5");
    _OnehundredView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _OnehundredLabel.textColor = HexStringColor(@"#222222");
    _OnehundredMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _AllZJView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllZJView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllZJLabel.textColor = HexStringColor(@"#222222");
    _AllZJMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    self.SelectDowArr = [[NSMutableArray alloc]init];
    int aa = 0;
    for (int i = 0; i<self.list.count; i++) {
        BookChapterDetailsModel *model = self.list[i];
        if (i >= self.chapter&&i <= self.chapter+50) {
            [self.SelectDowArr addObject:model.chapterid];
            aa = aa + [model.price intValue];
        }
    }
    [_buyBatchChapterBtn setTitle:@"订阅下载" forState:0];
    
    NSString * Pr = [NSString stringWithFormat:@"%d",aa];
    self.AllTypeStr = @"No";
    self.AllPriceStr = Pr;
    if (self.YHJId.length>0) {
        NSInteger DAZEPrice = aa*[self.YHJZKStr intValue]/100.0;
        NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)aa,(long)DAZEPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)aa].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

        _RealPayLabel.attributedText = Availatt;
    }else{
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"总计 %d %@",aa,Localized(@"rechargeXingKongBiTitle", nil)]];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,Pr.length)];
        _RealPayLabel.attributedText = Availatt;
    }
}

- (void)ClickOne{
    _AllfeeView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllfeeView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllfeeLabel.textColor = HexStringColor(@"#222222");
    
    _TenView.backgroundColor = HexStringColor(@"#F5F5F5");
    _TenView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _TenLabel.textColor = HexStringColor(@"#222222");
    _TenMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _thirtyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _thirtyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _thirtyLabel.textColor = HexStringColor(@"#222222");
    _thirtyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _fiftyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _fiftyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _fiftyLabel.textColor = HexStringColor(@"#222222");
    _fiftyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _OnehundredView.backgroundColor = [UIColor whiteColor];
    _OnehundredView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _OnehundredLabel.textColor = HexStringColor(@"#FF544C");
    _OnehundredMoneyLabel.textColor = HexStringColor(@"#FF544C");
    
    _AllZJView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllZJView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllZJLabel.textColor = HexStringColor(@"#222222");
    _AllZJMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    self.SelectDowArr = [[NSMutableArray alloc]init];
    int aa = 0;
    for (int i = 0; i<self.list.count; i++) {
        BookChapterDetailsModel *model = self.list[i];
        if (i >= self.chapter&&i <= self.chapter+100) {
            [self.SelectDowArr addObject:model.chapterid];
            aa = aa + [model.price intValue];
        }
    }
    [_buyBatchChapterBtn setTitle:@"订阅下载" forState:0];
    
    NSString * Pr = [NSString stringWithFormat:@"%d",aa];
    self.AllTypeStr = @"No";
    self.AllPriceStr = Pr;
    if (self.YHJId.length>0) {
        NSInteger DAZEPrice = aa*[self.YHJZKStr intValue]/100.0;
        NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)aa,(long)DAZEPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)aa].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

        _RealPayLabel.attributedText = Availatt;
    }else{
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"总计 %d %@",aa,Localized(@"rechargeXingKongBiTitle", nil)]];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,Pr.length)];
        _RealPayLabel.attributedText = Availatt;
    }
}

- (void)ClickAllZJ{
    _AllfeeView.backgroundColor = HexStringColor(@"#F5F5F5");
    _AllfeeView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _AllfeeLabel.textColor = HexStringColor(@"#222222");
    
    _TenView.backgroundColor = HexStringColor(@"#F5F5F5");
    _TenView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _TenLabel.textColor = HexStringColor(@"#222222");
    _TenMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _thirtyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _thirtyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _thirtyLabel.textColor = HexStringColor(@"#222222");
    _thirtyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _fiftyView.backgroundColor = HexStringColor(@"#F5F5F5");
    _fiftyView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _fiftyLabel.textColor = HexStringColor(@"#222222");
    _fiftyMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _OnehundredView.backgroundColor = HexStringColor(@"#F5F5F5");
    _OnehundredView.layer.borderColor = HexStringColor(@"#F5F5F5").CGColor;
    _OnehundredLabel.textColor = HexStringColor(@"#222222");
    _OnehundredMoneyLabel.textColor = HexStringColor(@"#6C6C6C");
    
    _AllZJView.backgroundColor = [UIColor whiteColor];
    _AllZJView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    _AllZJLabel.textColor = HexStringColor(@"#FF544C");
    _AllZJMoneyLabel.textColor = HexStringColor(@"#FF544C");
    
    self.SelectDowArr = [[NSMutableArray alloc]init];
    int aa = 0;
    for (int i = 0; i<self.list.count; i++) {
        BookChapterDetailsModel *model = self.list[i];
        if (i >= self.chapter) {
            [self.SelectDowArr addObject:model.chapterid];
            aa = aa + [model.price intValue];
        }
    }
    [_buyBatchChapterBtn setTitle:@"订阅下载" forState:0];
    
    NSString * Pr = [NSString stringWithFormat:@"%d",aa];
    self.AllTypeStr = @"Yes";
    self.AllPriceStr = Pr;
    if (self.YHJId.length>0) {
        NSInteger DAZEPrice = aa*[self.YHJZKStr intValue]/100.0;
        NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)aa,(long)DAZEPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)aa].length)];

        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)aa].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

        _RealPayLabel.attributedText = Availatt;
    }else{
        NSInteger DAZEPrice = [self.AllPriceStr intValue]*[[UserModel sharedUserModel].discount intValue]/100.0;
        NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)[self.AllPriceStr intValue],(long)DAZEPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length)];

        [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length)];

        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

        _RealPayLabel.attributedText = Availatt;
    }
    
}

- (void)DiYBtnClick{
    if ([self.delegate respondsToSelector:@selector(lsySubscribeViewSubcribeBatchChapter)]) {
        [self.delegate lsySubscribeViewSubcribeBatchChapter];
    }
}

- (void)btnClick{
    if ([self.delegate respondsToSelector:@selector(lsySubscribeViewGotoCharge)]) {
        [self.delegate lsySubscribeViewGotoCharge];
    }
}
//订阅下载
- (void)DYXZClick{
    [_buyBatchChapterBtn setEnabled:NO];
    
    NSMutableDictionary *params = [NSMutableDictionary dictionaryWithCapacity:0];
    [params setValue:[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id] forKey:@"_id"];
    
    NSMutableArray * MTArr = [[NSMutableArray alloc]init];
    for (int i = 0; i<self.SelectDowArr.count; i++) {
        NSString * CID = self.SelectDowArr[i];
        BookChapterDBRLMObject *CDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id] AndChapterID:CID];
        if (CDBModel != nil) {
            if ([CDBModel.isUnlock isEqualToString:@"0"]) {
                if (CDBModel.price>0) {
                    [MTArr addObject:CID];
                }
            }
        }else{
            [MTArr addObject:CID];
        }
    }
    NSString * ids = @"";
    ids = [MTArr componentsJoinedByString:@","];
    [params setValue:ids forKey:@"cids"];
    if (self.YHJId.length>0) {
        [params setValue:self.YHJId forKey:@"couponid"];
    }
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools bookBatchSubscribeWithUrl:@"subscribe/batch/" withParams:params Success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        LSYSubscribeModel *model = json;
        if (model.success) {
//            [MBProgressHUD an_showMessage:model.result toView:nil];
            self.DowNum = 0;
            for (NSString *charpterid in self.SelectDowArr) {
                BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:self.NowReadbookDetaModel._id AndChapterID:charpterid];
                //文件地址
                NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
                NSFileManager *fileManager = [NSFileManager defaultManager];
                //bookid chapterid time时间戳
                NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",self.NowReadbookDetaModel._id,charpterid,(long)ChapterDBModel.upTimestamp]];
                NSString *dirPath = [filePath stringByDeletingLastPathComponent];
                BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                //判断文件夹是否存在
                if (isDirExist) {
//                    NSLog(@"文件夹存在");
                    //通知主线程刷新
                    dispatch_async(dispatch_get_main_queue(), ^{
                    //回调或者说是通知主线程刷新，
                        self.DowNum = self.DowNum+1;
                        [self.buyBatchChapterBtn setTitle:[NSString stringWithFormat:@"下载中%.0f%%",self.DowNum/self.SelectDowArr.count/100.0*100.0*100.0] forState:0];
                        if (self.DowNum == self.SelectDowArr.count) {
                            [self.buyBatchChapterBtn setEnabled:YES];
                            [self.buyBatchChapterBtn setTitle:@"下载完成" forState:0];
                        }
                    });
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
                BOOL isExist = [fileManager fileExistsAtPath:filePath];
                //判断文件是否存在
                if (isExist) {

                }else{
                    //文件不存在章节信息 进行网络请求
                    [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",self.NowReadbookDetaModel._id], @"cid":charpterid} success:^(id  _Nonnull json) {
                        BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
                        if (Remodel.success) {
                            [ChapterDBModel updateChapterMessage:^{
                                ChapterDBModel.isUnlock = Remodel.isvip?@"0":@"1";
                                ChapterDBModel.price = [Remodel.price intValue];
                            }];
                            if ([ChapterDBModel.isUnlock isEqualToString:@"0"]) {
                                //文件地址
                                NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
                                NSFileManager *fileManager = [NSFileManager defaultManager];
                                //bookid chapterid time时间戳
                                NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",self.NowReadbookDetaModel._id,charpterid,(long)ChapterDBModel.upTimestamp]];
                                NSString *dirPath = [filePath stringByDeletingLastPathComponent];
                                BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                                //判断文件夹是否存在
                                if (isDirExist) {
//                                    NSLog(@"文件夹存在dirPath:%@",dirPath);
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
                                BOOL isExist = [fileManager fileExistsAtPath:filePath];
                                //判断文件是否存在
                                if (isExist) {
                                    BOOL isremoveSuccess = [fileManager removeItemAtPath:filePath error:nil];
                                    if (isremoveSuccess) {
                                        NSLog(@"delete success");
                                    }else{
                                        NSLog(@"delete fail");
                                    }
                                    BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                                    if (iscreateSuccess) {
                                        NSLog(@"create success");
                                    }else{
                                        NSLog(@"create fail");
                                    }
//                                    NSArray *BoArr = Remodel.body;
//                                    NSString *content = [NSString arrayToJSONString:BoArr];
                                    NSDictionary * Dic = json;
                                    NSString *content = [NSString dictionaryToJSONString:Dic];
                                    BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                    if (isSuccess) {
                                        NSLog(@"write success");
                                        //通知主线程刷新
                                        dispatch_async(dispatch_get_main_queue(), ^{
                                        //回调或者说是通知主线程刷新，
                                            self.DowNum = self.DowNum+1;
                                            [self.buyBatchChapterBtn setTitle:[NSString stringWithFormat:@"下载中%.0f%%",self.DowNum/self.SelectDowArr.count/100.0*100.0*100.0] forState:0];
                                            if (self.DowNum == self.SelectDowArr.count) {
                                                [self.buyBatchChapterBtn setEnabled:YES];
                                                [self.buyBatchChapterBtn setTitle:@"下载完成" forState:0];
                                            }
                                        });
                                    } else {
                                        NSLog(@"write fail");
                                    }
                                    
                                }else{
//                                    NSArray *BoArr = Remodel.body;
//                                    NSString *content = [NSString arrayToJSONString:BoArr];
                                    NSDictionary * Dic = json;
                                    NSString *content = [NSString dictionaryToJSONString:Dic];
                                    BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                                    if (iscreateSuccess) {
                                        NSLog(@"create success");
                                    }else{
                                        NSLog(@"create fail");
                                    }
                                    BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                    if (isSuccess) {
                                        NSLog(@"write success");
                                        //通知主线程刷新
                                        dispatch_async(dispatch_get_main_queue(), ^{
                                        //回调或者说是通知主线程刷新，
                                            self.DowNum = self.DowNum+1;
                                            [self.buyBatchChapterBtn setTitle:[NSString stringWithFormat:@"下载中%.0f%%",self.DowNum/self.SelectDowArr.count/100.0*100.0*100.0] forState:0];
                                            if (self.DowNum == self.SelectDowArr.count) {
                                                [self.buyBatchChapterBtn setEnabled:YES];
                                                [self.buyBatchChapterBtn setTitle:@"下载完成" forState:0];
                                            }
                                        });
                                    } else {
                                        NSLog(@"write fail");
                                    }
                                }
                            }
                        }else{
                            [self.buyBatchChapterBtn setEnabled:YES];
                            [self.buyBatchChapterBtn setTitle:@"下载失败" forState:0];
                        }
                    } failure:^(NSError * _Nonnull error) {
                        [self.buyBatchChapterBtn setEnabled:YES];
                        [self.buyBatchChapterBtn setTitle:@"下载失败" forState:0];
                    }];
                }
            }
        }else{
            [MBProgressHUD an_showMessage:model.msg toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:nil];
    }];
    
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
    // 处理耗时操作的代码块...
        
    });
}

-(void)setList:(NSArray *)list{
    _list = list;
    int aa = 0;
    int bb = 0;
    int cc = 0;
    int dd = 0;
    int ee = 0;
    for (int i = 0; i<self.list.count; i++) {
        BookChapterDetailsModel *model = self.list[i];
        if (i >= self.chapter&&i <= self.chapter+10) {
            [self.SelectDowArr addObject:model.chapterid];
            aa = aa + [model.price intValue];
        }
        if (i >= self.chapter&&i <= self.chapter+30) {
            [self.SelectDowArr addObject:model.chapterid];
            bb = bb + [model.price intValue];
        }
        if (i >= self.chapter&&i <= self.chapter+50) {
            [self.SelectDowArr addObject:model.chapterid];
            cc = cc + [model.price intValue];
        }
        if (i >= self.chapter&&i <= self.chapter+100) {
            [self.SelectDowArr addObject:model.chapterid];
            dd = dd + [model.price intValue];
        }
        if (i >= self.chapter) {
            [self.SelectDowArr addObject:model.chapterid];
            ee = ee + [model.price intValue];
        }
    }
    _TenMoneyLabel.text = [NSString stringWithFormat:@"%d%@",aa,Localized(@"rechargeXingKongBiTitle", nil)];
    _thirtyMoneyLabel.text = [NSString stringWithFormat:@"%d%@",bb,Localized(@"rechargeXingKongBiTitle", nil)];
    _fiftyMoneyLabel.text = [NSString stringWithFormat:@"%d%@",cc,Localized(@"rechargeXingKongBiTitle", nil)];
    _OnehundredMoneyLabel.text = [NSString stringWithFormat:@"%d%@",dd,Localized(@"rechargeXingKongBiTitle", nil)];
    _AllZJMoneyLabel.text = [NSString stringWithFormat:@"%d%@",ee,Localized(@"rechargeXingKongBiTitle", nil)];
    [self ClickAllFee];
}

- (NSMutableArray *)SelectDowArr {
    if (!_SelectDowArr) {
        _SelectDowArr = [[NSMutableArray alloc]init];
    }
    return _SelectDowArr;
}

- (NSMutableArray *)SelectDowChapterIDArr {
    if (!_SelectDowChapterIDArr) {
        _SelectDowChapterIDArr = [[NSMutableArray alloc]init];
    }
    return _SelectDowChapterIDArr;
}

- (void)ClickOpenYHJ{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.SureView];
    [self.SureView LoadTheData];
    self.maskBtn.alpha = 0.25;

    [UIView animateWithDuration:0.3 animations:^{
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight-367, LL_ScreenWidth, 367);
    } completion:^(BOOL finished) {
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight-367, LL_ScreenWidth, 367);
    }];
}

- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.backgroundColor = HexStringColor(@"#212121");
        _maskBtn.alpha = 0.25;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}

- (ChooseYHJView *)SureView {
    if (_SureView == nil) {
        _SureView = [[ChooseYHJView alloc] initWithFrame:CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367)];
        _SureView.delegate = self;
        _SureView.YHJType = @"DYJ";
    }
    return _SureView;
}

- (void)maskBtnDidClick {
    self.maskBtn.alpha = 0;
    [UIView animateWithDuration:0.3 animations:^{
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367);
    } completion:^(BOOL finished) {
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367);
    }];
}

-(void)YHJCloseBtnClick{
    [self maskBtnDidClick];
}

-(void)YHJGoYHZXBtnClick{
    [self maskBtnDidClick];
    MemberCenterViewController *VC = [[MemberCenterViewController alloc]init];
    VC.hidesBottomBarWhenPushed = YES;
    [self.viewController.navigationController pushViewController:VC animated:YES];
}

-(void)YHJConfirmBtnClickWithDic:(NSDictionary *)dic{
    [self maskBtnDidClick];
    if (dic == nil) {
        _YHJLab.text = Localized(@"不使用订阅券",nil);
        self.YHJId = @"";
        
        if ([self.AllTypeStr isEqualToString:@"No"]) {
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"总计 %@ %@",self.AllPriceStr,Localized(@"rechargeXingKongBiTitle", nil)]];
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,self.AllPriceStr.length)];
            _RealPayLabel.attributedText = Availatt;
        }else{
            NSInteger DAZEPrice = [self.AllPriceStr intValue]*[[UserModel sharedUserModel].discount intValue]/100.0;
            NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)[self.AllPriceStr intValue],(long)DAZEPrice];
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length)];

            [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length)];

            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

            _RealPayLabel.attributedText = Availatt;
        }
    }else{
        NSString *costStr = [NSString stringWithFormat:@"%@折订阅券",dic[@"discount"]];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(0, costMAttributedStr.length-4)];
        self.YHJLab.attributedText = costMAttributedStr;
        
        self.YHJId = [NSString stringWithFormat:@"%@",dic[@"id"]];
        self.YHJZKStr = [NSString stringWithFormat:@"%@",dic[@"discount"]];
        
        if ([self.AllPriceStr intValue]>0) {
            NSInteger DAZEPrice = [self.AllPriceStr intValue]*[self.YHJZKStr intValue]/100.0;
            NSString * ShowStr = [NSString stringWithFormat:@"总计 %ld %ld 星空币",(long)[self.AllPriceStr intValue],(long)DAZEPrice];
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];

            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];

            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length)];

            [Availatt addAttribute:NSStrikethroughColorAttributeName value:[UIColor blackColor] range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length)];

            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(4+[NSString stringWithFormat:@"%ld",(long)[self.AllPriceStr intValue]].length,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];

            _RealPayLabel.attributedText = Availatt;
        }
    }
}

@end
