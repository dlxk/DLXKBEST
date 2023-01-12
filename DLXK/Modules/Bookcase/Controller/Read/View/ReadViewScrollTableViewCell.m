//
//  ReadViewScrollTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/7/8.
//

#import "ReadViewScrollTableViewCell.h"
#import "ZYHReadPageView.h"


@interface ReadViewScrollTableViewCell ()<LSYReadViewControllerDelegate>

@end

@implementation ReadViewScrollTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor clearColor];

        [self.contentView addSubview:self.readView];
        
//        [_readView mas_remakeConstraints:^(MASConstraintMaker *make) {
//            make.top.equalTo(self.contentView);
//            make.bottom.equalTo(self.contentView);
//            make.left.equalTo(self.contentView).offset(21);
//            make.right.equalTo(self.contentView).offset(-21);
//        }];
        
        [self.contentView addSubview:self.SubscribeView];
        self.SubscribeView.hidden = YES;
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.SubscribeView.frame = CGRectMake(0, LL_ScreenHeight-215-44-44-LL_StatusBarHeight, LL_ScreenWidth, 215);
}

- (void)setCellMessageDic:(NSDictionary *)CellMessageDic{
    _CellMessageDic = CellMessageDic;
    
//    segmentationDic = @{@"content":attrString,
//                        @"IsHaveZZYHS":@"Yes",
//                        @"H1":[NSString stringWithFormat:@"%f",H1],
//                        @"ZZYHSatt":ZZYHSatt,
//                        @"ZZHeight":[NSString stringWithFormat:@"%f",H2],
//                        @"CelltotalPage":@"2",
//                        @"DuanMessArray":DuanMessArray.copy,
//                        @"Duanbody":body.copy,
//                        @"Code":@"200"
//    };
    
    NSAttributedString * Mecot = CellMessageDic[@"content"];
    
    NSMutableAttributedString *charpterContent = [[NSMutableAttributedString alloc] initWithAttributedString:Mecot];
    [charpterContent addAttribute:NSForegroundColorAttributeName value:[ZYHReadConfigManager sharedInstance].fontColor range:NSMakeRange(0, charpterContent.length)];

    
    NSArray * AllMeiYiYeDuanArray = CellMessageDic[@"DuanMessArray"];
    
    if (_ISVip == 1) {
        self.SubscribeView.hidden = NO;
        [self updateSubClolor];
        self.readView.frame = CGRectMake(21, 0, LL_ScreenWidth-42, [CellMessageDic[@"H1"] doubleValue]);
        self.readView.frameRef = [LSYReadParser parserContent:charpterContent bouds:CGRectMake(0, 0, LL_ScreenWidth-42, [CellMessageDic[@"H1"] doubleValue])];
        self.readView.MessArr = AllMeiYiYeDuanArray;
        self.readView.attributeString = charpterContent;
    }else{
        self.SubscribeView.hidden = YES;
        self.readView.frame = CGRectMake(21, 0, LL_ScreenWidth-42, [CellMessageDic[@"H1"] doubleValue]);
        self.readView.frameRef = [LSYReadParser parserContent:charpterContent bouds:CGRectMake(0, 0, LL_ScreenWidth-42, [CellMessageDic[@"H1"] doubleValue])];
        self.readView.MessArr = AllMeiYiYeDuanArray;
        self.readView.attributeString = charpterContent;
    }
}

- (void)updateSubClolor{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.CellBookMessageModel._id]];
    if (bookRLMObj.AutoOpen == YES) {
        _autoBuyCheckBtn.selected = YES;
        _autoImgV.image = [UIImage imageNamed:@"ReadBook_icon_autoXZ"];
    }else{
        _autoBuyCheckBtn.selected = NO;
        _autoImgV.image = [UIImage imageNamed:@"ReadBook_icon_autoWXZ"];
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        [self.buyCurrentChapterBtn setTitleColor:HexStringColor(@"#333333") forState:0];
    }else{
        [self.buyCurrentChapterBtn setTitleColor:[UIColor whiteColor] forState:0];
    }
    
    self.buyCurrentChapterBtn.backgroundColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
    self.buyBatchChapterBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor.CGColor;
    [self.buyBatchChapterBtn setTitleColor:[ZYHReadConfigManager sharedInstance].BuyBtnBgColor forState:0];
    self.autoLabel.textColor = [ZYHReadConfigManager sharedInstance].samllCharpterColor;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.SubBGView.alpha = 0.35;
        self.SubBGView.backgroundColor = HexStringColor(@"#3A3A3A");
    }else{
        self.SubBGView.alpha = 0.7;
        self.SubBGView.backgroundColor = [UIColor whiteColor];
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _myBalanceLabel.textColor = HexStringColor(@"#9699A0");
    }else{
        _myBalanceLabel.textColor = HexStringColor(@"#27231B");
    }
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"余额：%@星空币",[UserModel sharedUserModel].money]];
    NSString * ToStr = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].money];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,ToStr.length)];
    _myBalanceLabel.attributedText = Availatt;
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
        _myBalanceLabel.textColor = UIColorFromRGB(0x212121);
        [_SubscribeView addSubview:_myBalanceLabel];
        
        [_myBalanceLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_SubscribeView).offset(16);
            make.left.equalTo(_SubscribeView).offset(21);
            make.height.equalTo(20);
        }];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _myBalanceLabel.textColor = HexStringColor(@"#9699A0");
        }else{
            _myBalanceLabel.textColor = HexStringColor(@"#27231B");
        }
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"余额：%@星空币",[UserModel sharedUserModel].money]];
        NSString * ToStr = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].money];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,ToStr.length)];
        _myBalanceLabel.attributedText = Availatt;
        
        _gotoChargeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _gotoChargeBtn.frame = CGRectMake(screenWidth - 48 - 55, 0, 55, 20);
        [_gotoChargeBtn setTitle:Localized(@"去充值", nil) forState:0];
        [_gotoChargeBtn setTitleColor:UIColorFromRGB(0xFF544C) forState:0];
        _gotoChargeBtn.titleLabel.font = [UIFont systemFontOfSize:14];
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
        [_buyCurrentChapterBtn addTarget:self action:@selector(ClickDYBZ) forControlEvents:UIControlEventTouchUpInside];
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
        [_SubscribeView addSubview:_buyBatchChapterBtn];

        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            _buyBatchChapterBtn.hidden = YES;
            _PLDYLab.hidden = YES;
            ZHEBGView.hidden = YES;
        }
        
        _buyCurrentChapterBtn.backgroundColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor;
        _buyBatchChapterBtn.layer.borderColor = [ZYHReadConfigManager sharedInstance].BuyBtnBgColor.CGColor;
        [_buyBatchChapterBtn setTitleColor:[ZYHReadConfigManager sharedInstance].BuyBtnBgColor forState:0];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _SubBGView.alpha = 0.35;
            _SubBGView.backgroundColor = HexStringColor(@"#3A3A3A");
        }else{
            _SubBGView.alpha = 0.7;
            _SubBGView.backgroundColor = [UIColor whiteColor];
        }
        
    }
    return _SubscribeView;
}

- (void)ClickDYBZ{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ReadViewScrollTableViewCellWithBtnTag:WithAuto:)]) {
        if (self.autoBuyCheckBtn.selected == NO) {
            [self.delegate ReadViewScrollTableViewCellWithBtnTag:_buyCurrentChapterBtn.tag WithAuto:@"0"];
        }else{
            [self.delegate ReadViewScrollTableViewCellWithBtnTag:_buyCurrentChapterBtn.tag WithAuto:@"1"];
        }
    }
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
        if ([self.delegate respondsToSelector:@selector(readScrollClickOpenPLLBBtnWithDuanMessDic:)]) {
            [self.delegate readScrollClickOpenPLLBBtnWithDuanMessDic:hhdic];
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
            if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(readScrollClickPLBtnWithDuanMessDic:)]) {
                [self.delegate readScrollClickPLBtnWithDuanMessDic:obj];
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
            if ([self.delegate respondsToSelector:@selector(readScrollClickPYBtnWithDuanMessDic:)]) {
                [self.delegate readScrollClickPYBtnWithDuanMessDic:obj];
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
            if ([self.delegate respondsToSelector:@selector(readScrollClickFXBtnWithDuanMessDic:)]) {
                [self.delegate readScrollClickFXBtnWithDuanMessDic:obj];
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
            if ([self.delegate respondsToSelector:@selector(readScrollClickDSBtnWithDuanMessDic:)]) {
                [self.delegate readScrollClickDSBtnWithDuanMessDic:obj];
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
