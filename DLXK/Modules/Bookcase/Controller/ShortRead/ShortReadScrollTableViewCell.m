//
//  ShortReadScrollTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/10/19.
//

#import "ShortReadScrollTableViewCell.h"
#import "UserInformationViewController.h"
@interface ShortReadScrollTableViewCell ()<LSYReadViewControllerDelegate>

@property (nonatomic,strong)UIBlurEffect *blurEffect;

@property (nonatomic,strong)UIVisualEffectView *visualView;

@end
@implementation ShortReadScrollTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor clearColor];
        
        _TopBTView = [[UIView alloc]init];
        [self.contentView addSubview:_TopBTView];
        
        _CellBookTitleLabel = [[UILabel alloc] init];
        _CellBookTitleLabel.font = BoldFont(28);
        _CellBookTitleLabel.numberOfLines = 0;
        [_TopBTView addSubview:_CellBookTitleLabel];
        
        _AuthorHeadImgView = [[UIImageView alloc]init];
        _AuthorHeadImgView.layer.cornerRadius = 9;
        [_TopBTView addSubview:_AuthorHeadImgView];

        _AuthorNameLabel = [[UILabel alloc] init];
        _AuthorNameLabel.font = [UIFont systemFontOfSize:14];
        [_TopBTView addSubview:_AuthorNameLabel];
        
        _ClickAuthorBtn = [[UIButton alloc]init];
        [_ClickAuthorBtn addTarget:self action:@selector(ClickZZ) forControlEvents:UIControlEventTouchUpInside];
        [_TopBTView addSubview:_ClickAuthorBtn];
        
        self.BQScrollView = [[UIScrollView alloc]init];
        _BQScrollView.backgroundColor = [UIColor clearColor];
        _BQScrollView.contentSize = CGSizeMake(LL_ScreenWidth, 15);
        _BQScrollView.contentOffset = CGPointMake(0, 0);
        [self.TopBTView addSubview:self.BQScrollView];

        [self.contentView addSubview:self.readView];
        
        _CellBYYView = [[UIView alloc]init];
        
        [self.contentView addSubview:self.CellBYYView];
        
        _CellBYDYLab = [[UILabel alloc] init];
        _CellBYDYLab.frame = CGRectMake(0,60,screenWidth,20);
        _CellBYDYLab.font = kFont(14);
        _CellBYDYLab.textColor = HexStringColor(@"#FF544C");
        _CellBYDYLab.textAlignment = 1;
        [_CellBYYView addSubview:_CellBYDYLab];
        
        UIImageView * GMXBIMg = [[UIImageView alloc]init];
        GMXBIMg.frame = CGRectMake(LL_ScreenWidth/2.0-8, 84, 16, 16);
        GMXBIMg.image = [UIImage imageNamed:@"ShortRead_icon_CellBuy"];
        [_CellBYYView addSubview:GMXBIMg];
        
        UIButton * BuyNextBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        BuyNextBtn.frame = CGRectMake(0, 0, screenWidth, 160);
        [BuyNextBtn addTarget:self action:@selector(ClickDYBZ) forControlEvents:UIControlEventTouchUpInside];
        [_CellBYYView addSubview:BuyNextBtn];
        
        
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

}

- (void)setCellMessageDic:(NSDictionary *)CellMessageDic{
    _CellMessageDic = CellMessageDic;
    
    CGRect TitleDrect = [[NSString stringWithFormat:@"%@",_CellBookMessageModel.remark] boundingRectWithSize:CGSizeMake(LL_ScreenWidth-36, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:BoldFont(28)} context:nil];
    
    _CellBookTitleLabel.frame = CGRectMake(18,25,screenWidth - 36,TitleDrect.size.height);
    
    _CellBookTitleLabel.text = _CellBookMessageModel.remark;
    
    self.TopBTView.frame = CGRectMake(0,0, LL_ScreenWidth, 120+TitleDrect.size.height);
    _AuthorHeadImgView.frame = CGRectMake(18,38+TitleDrect.size.height,18,18);
    _AuthorNameLabel.frame = CGRectMake(42,37+TitleDrect.size.height,screenWidth - 42,20);
    _ClickAuthorBtn.frame = CGRectMake(18,37+TitleDrect.size.height,screenWidth - 18,20);
    self.BQScrollView.frame = CGRectMake(0,69+TitleDrect.size.height, LL_ScreenWidth, 15);
    
    [_AuthorHeadImgView loadAvatarImageWithUrl:_CellBookMessageModel.avatar placeHolder:@"avatar_default"];
    
    _AuthorNameLabel.text = _CellBookMessageModel.author;
    
    _CellBookTitleLabel.textColor = [ZYHReadConfigManager sharedInstance].fontColor;
    _AuthorNameLabel.textColor = [ZYHReadConfigManager sharedInstance].fontColor;
    
    _CellBYYView.backgroundColor = [ZYHReadConfigManager sharedInstance].toolColor;
    _CellBYYView.layer.shadowColor = [ZYHReadConfigManager sharedInstance].toolColor.CGColor;
    _CellBYYView.layer.shadowOffset = CGSizeMake(0,-40);
    _CellBYYView.layer.shadowOpacity = 1;
    _CellBYYView.layer.shadowRadius = 26;
    
    for (UIView *view in self.BQScrollView.subviews) {
        [view removeFromSuperview];
    }
    double Typewidth = 18;
    
    UILabel * SizeLab = [[UILabel alloc]init];
    SizeLab.text = [NSString stringWithFormat:@"%@字",_CellBookMessageModel.size];
    SizeLab.textColor = [ZYHReadConfigManager sharedInstance].fontColor;
    SizeLab.font = kFont(9);
    SizeLab.textAlignment = 1;
    SizeLab.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0600];
    SizeLab.layer.cornerRadius = 2;
    SizeLab.layer.masksToBounds = YES;
    CGRect SizeLabDrect = [[NSString stringWithFormat:@"%@字",_CellBookMessageModel.size] boundingRectWithSize:CGSizeMake(MAXFLOAT, 28) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(9)} context:nil];
    SizeLab.frame = CGRectMake(Typewidth , 0, SizeLabDrect.size.width + 10, 15);
    Typewidth = Typewidth + SizeLabDrect.size.width + 10 + 4;
    [self.BQScrollView addSubview:SizeLab];
    
    UILabel * YDSJLab = [[UILabel alloc]init];
    YDSJLab.text = [NSString stringWithFormat:@"约%d分钟读完",[_CellBookMessageModel.size intValue]/500];
    YDSJLab.textColor = [ZYHReadConfigManager sharedInstance].fontColor;
    YDSJLab.font = kFont(9);
    YDSJLab.textAlignment = 1;
    YDSJLab.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0600];
    YDSJLab.layer.cornerRadius = 2;
    YDSJLab.layer.masksToBounds = YES;
    CGRect YDSJLabDrect = [[NSString stringWithFormat:@"约%d分钟读完",[_CellBookMessageModel.size intValue]/500] boundingRectWithSize:CGSizeMake(MAXFLOAT, 28) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(9)} context:nil];
    YDSJLab.frame = CGRectMake(Typewidth , 0, YDSJLabDrect.size.width + 10, 15);
    Typewidth = Typewidth + YDSJLabDrect.size.width + 10 + 4;
    [self.BQScrollView addSubview:YDSJLab];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        SizeLab.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.0600];
        YDSJLab.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.0600];
    }else{
        SizeLab.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0600];
        YDSJLab.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0600];
    }
    
    NSArray *tags = [_CellBookMessageModel.tags componentsSeparatedByString:@","];
    for (int i = 0; i<tags.count; i++) {
        NSString *firstTag = tags[i];
        UIButton *titlebtn = [[UIButton alloc]init];
        [titlebtn setTitle:firstTag forState:UIControlStateNormal];
        CGRect TypeBtnDrect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 15) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(9)} context:nil];
        titlebtn.frame = CGRectMake(Typewidth , 0, TypeBtnDrect.size.width + 10, 15);
        titlebtn.layer.cornerRadius = 2;
        titlebtn.layer.masksToBounds = YES;
        Typewidth = Typewidth + TypeBtnDrect.size.width + 10 + 4;
        
        [titlebtn setTitleColor:[ZYHReadConfigManager sharedInstance].fontColor forState:UIControlStateNormal];
        [titlebtn setBackgroundImage:[[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0600] createImage] forState:UIControlStateNormal];
        titlebtn.titleLabel.font = kFont(9);
        titlebtn.tag = 100000000+i;
//        [titlebtn addTarget:self action:@selector(ClickTags:) forControlEvents:(UIControlEventTouchUpInside)];
        [self.BQScrollView addSubview:titlebtn];
        //横竖两种滚轮都不显示
        self.BQScrollView.showsVerticalScrollIndicator = NO;
        self.BQScrollView.showsHorizontalScrollIndicator = NO;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            [titlebtn setBackgroundImage:[[UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.0600] createImage] forState:UIControlStateNormal];
        }else{
            [titlebtn setBackgroundImage:[[UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.0600] createImage] forState:UIControlStateNormal];
        }
    }
    self.BQScrollView.contentSize = CGSizeMake(Typewidth+10, 15);
    
    NSAttributedString * Mecot = CellMessageDic[@"content"];
    
    NSMutableAttributedString *charpterContent = [[NSMutableAttributedString alloc] initWithAttributedString:Mecot];
    [charpterContent addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, charpterContent.length)];

    NSArray * AllMeiYiYeDuanArray = CellMessageDic[@"DuanMessArray"];
    
    if (_ISVip == 1) {
        if (_ISOpenTop == 1) {
            self.TopBTView.hidden = NO;
            self.readView.frame = CGRectMake(18, 120+TitleDrect.size.height, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue]);
            self.readView.frameRef = [LSYReadParser parserContent:charpterContent bouds:CGRectMake(0, 0, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue])];
            self.readView.MessArr = AllMeiYiYeDuanArray;
            self.readView.attributeString = charpterContent;
            if (_ISLock == 1) {
                self.CellBYYView.hidden = NO;
                self.CellBYYView.frame = CGRectMake(0, [CellMessageDic[@"H1"] doubleValue]+TitleDrect.size.height-40, LL_ScreenWidth, 120);
            }else{
                self.CellBYYView.hidden = YES;
            }
        } else {
            self.TopBTView.hidden = YES;
            self.readView.frame = CGRectMake(18, 0, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue]);
            self.readView.frameRef = [LSYReadParser parserContent:charpterContent bouds:CGRectMake(0, 0, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue])];
            self.readView.MessArr = AllMeiYiYeDuanArray;
            self.readView.attributeString = charpterContent;
            if (_ISLock == 1) {
                self.CellBYYView.hidden = NO;
                self.CellBYYView.frame = CGRectMake(0, [CellMessageDic[@"H1"] doubleValue]-160, LL_ScreenWidth, 120);
            }else{
                self.CellBYYView.hidden = YES;
            }
        }
    }else{
        if (_ISOpenTop == 1) {
            self.TopBTView.hidden = NO;
            self.readView.frame = CGRectMake(18, 120+TitleDrect.size.height, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue]);
            self.readView.frameRef = [LSYReadParser parserContent:charpterContent bouds:CGRectMake(0, 0, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue])];
            self.readView.MessArr = AllMeiYiYeDuanArray;
            self.readView.attributeString = charpterContent;
            if (_ISLock == 1) {
                self.CellBYYView.hidden = NO;
                self.CellBYYView.frame = CGRectMake(0, [CellMessageDic[@"H1"] doubleValue]+TitleDrect.size.height-40, LL_ScreenWidth, 120);
            }else{
                self.CellBYYView.hidden = YES;
            }
        }else{
            self.TopBTView.hidden = YES;
            self.readView.frame = CGRectMake(18, 0, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue]);
            self.readView.frameRef = [LSYReadParser parserContent:charpterContent bouds:CGRectMake(0, 0, LL_ScreenWidth-36, [CellMessageDic[@"H1"] doubleValue])];
            self.readView.MessArr = AllMeiYiYeDuanArray;
            self.readView.attributeString = charpterContent;
            if (_ISLock == 1) {
                self.CellBYYView.hidden = NO;
                self.CellBYYView.frame = CGRectMake(0, [CellMessageDic[@"H1"] doubleValue]-160, LL_ScreenWidth, 120);
            }else{
                self.CellBYYView.hidden = YES;
            }
        }
    }
}


- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    
    // Configure the view for the selected state
}
- (NSMutableArray *)HuiHuaDBtnArr{
    if (!_HuiHuaDBtnArr) {
        _HuiHuaDBtnArr = [[NSMutableArray alloc]init];
    }
    return _HuiHuaDBtnArr;
}

- (NSMutableArray *)HuiHuaDMArr{
    if (!_HuiHuaDMArr) {
        _HuiHuaDMArr = [[NSMutableArray alloc]init];
    }
    return _HuiHuaDMArr;
}

- (void)ClickZZ{
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",_CellBookMessageModel.authorid];
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}
- (void)ClickDYBZ{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ShortReadScrollTableViewCellWithBtnTag:WithAuto:)]) {
        [self.delegate ShortReadScrollTableViewCellWithBtnTag:0 WithAuto:@"0"];
    }
}


-(ZYHReadPageView *)readView
{
    if (!_readView) {
        _readView = [[ZYHReadPageView alloc] init];
        _readView.backgroundColor = [UIColor clearColor];
        _readView.delegate = self;
    }
    return _readView;
}

- (void)setDuanMegDic:(NSDictionary *)DuanMegDic{
    _DuanMegDic = DuanMegDic;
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
        [self HuiHuaDuanPing];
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
- (void)HuiHuaDuanPing{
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
            Btn.frame = CGRectMake([hhdic[@"DuanEndWidth"] doubleValue]+[hhdic[@"DuanEndX"] doubleValue], self.readView.ZH_height-[hhdic[@"DuanEndY"] doubleValue]-18-([hhdic[@"DuanEndHeight"] doubleValue]-18)/2.0, 20, 18);
            NSString * comment = [NSString stringWithFormat:@"%@",hhdic[@"comment"]];
            NSString * voice = [NSString stringWithFormat:@"%@",hhdic[@"voice"]];
            [Btn setTitle:[NSString stringWithFormat:@"%d",[comment intValue]+[voice intValue]] forState:UIControlStateNormal];
            Btn.titleLabel.font = [UIFont systemFontOfSize:8];
            Btn.tag = i;
            [Btn addTarget:self action:@selector(ClickDuanPingList:) forControlEvents:UIControlEventTouchUpInside];
            [self.readView addSubview:Btn];
            [self.HuiHuaDBtnArr addObject:Btn];
        }
    }
}

- (void)ClickDuanPingList:(UIButton *)Btn{//打开评论列表
    if (self.HuiHuaDMArr.count>Btn.tag) {
        NSDictionary * hhdic = self.HuiHuaDMArr[Btn.tag];
        if ([self.delegate respondsToSelector:@selector(ShortReadScrollClickOpenPLLBBtnWithDuanMessDic:)]) {
            [self.delegate ShortReadScrollClickOpenPLLBBtnWithDuanMessDic:hhdic];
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
    NSArray * DuanBodyArr = _CellMessageDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ShortReadScrollClickPLBtnWithDuanMessDic:)]) {
                [self.delegate ShortReadScrollClickPLBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)ClickPYBtn{//配音
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }
    NSArray * DuanBodyArr = _CellMessageDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if ([self.delegate respondsToSelector:@selector(ShortReadScrollClickPYBtnWithDuanMessDic:)]) {
                [self.delegate ShortReadScrollClickPYBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)ClickFXBtn{//分享
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }
    NSArray * DuanBodyArr = _CellMessageDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if ([self.delegate respondsToSelector:@selector(ShortReadScrollClickFXBtnWithDuanMessDic:)]) {
                [self.delegate ShortReadScrollClickFXBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)ClickDSBtn{//打赏
    if (self.readView.isShowPop == YES) {
        [_readView cancelSelected];
    }
    NSArray * DuanBodyArr = _CellMessageDic[@"Duanbody"];
    [DuanBodyArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        NSString * did = [NSString stringWithFormat:@"%@",obj[@"id"]];
        if ([self.PopTanChuDid isEqualToString:did]) {
            if ([self.delegate respondsToSelector:@selector(ShortReadScrollClickDSBtnWithDuanMessDic:)]) {
                [self.delegate ShortReadScrollClickDSBtnWithDuanMessDic:obj];
            }
            *stop = YES;
        }
    }];
}

- (void)readViewShowWithCGRectMake:(CGRect)frame WithType:(NSString *)type WithDid:(NSString *)did{
    [self.readView addSubview:self.PopTanChuView];
    self.PopTanChuView.frame = CGRectMake(frame.origin.x, frame.origin.y, 235, 53);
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

@end
