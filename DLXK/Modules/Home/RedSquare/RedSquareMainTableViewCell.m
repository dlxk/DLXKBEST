//
//  RedSquareMainTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/1/6.
//

#import "RedSquareMainTableViewCell.h"
#import "RedEnvelopeDetailViewController.h"
@implementation RedSquareMainTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
        
        _CellMainView = [[UIImageView alloc]init];
        CGFloat Top = 25;
        CGFloat Bottom = 25;
        CGFloat Left = 25;
        CGFloat Right = 25;
        UIEdgeInsets insets = UIEdgeInsetsMake(Top, Left, Bottom, Right);
        UIImage * img = [UIImage imageNamed:@"RedSquare_icon_CellBg"];
        img = [img resizableImageWithCapInsets:insets];
        _CellMainView.image = img;
        _CellMainView.userInteractionEnabled = YES;
        [self.contentView addSubview:_CellMainView];
        
        _CoverImageV = [[UIImageView alloc]init];
        _CoverImageV.layer.cornerRadius = 3;
        _CoverImageV.layer.masksToBounds = YES;
        _CoverImageV.userInteractionEnabled = YES;
        [_CellMainView addSubview:_CoverImageV];
        
        UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap)];
        [self.CoverImageV addGestureRecognizer:Otap];
        
        _BookBQView = [[UIImageView alloc]init];
        [_CellMainView addSubview:_BookBQView];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.font = BoldFont(18);
        _NameLab.textColor = HexStringColor(@"#212121");
        [_CellMainView addSubview:_NameLab];
        
        _UserImageV = [[UIImageView alloc]init];
        _UserImageV.layer.cornerRadius = 10.5;
        _UserImageV.layer.masksToBounds = YES;
        [_CellMainView addSubview:_UserImageV];
        
        _ZZNameLab = [[UILabel alloc]init];
        _ZZNameLab.font = kFont(12);
        _ZZNameLab.textColor = HexStringColor(@"#3C3C3C");
        [_CellMainView addSubview:_ZZNameLab];
        
        _BookJJLab = [[UILabel alloc]init];
        _BookJJLab.font = kFont(12);
        _BookJJLab.textColor = HexStringColor(@"#FF544C");
        self.BookJJLab.textAlignment = 1;
        _BookJJLab.layer.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.1].CGColor;
//        _BookJJLab.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.1];
        _BookJJLab.layer.cornerRadius = 3;
        [_CellMainView addSubview:_BookJJLab];
        
        _QiangView = [[UIImageView alloc]init];
        _QiangView.image = [UIImage imageNamed:@"RedEnvelope_icon_Qiang"];
        [_CellMainView addSubview:_QiangView];
        
        _StateLab = [[UILabel alloc]init];
        _StateLab.font = kFont(16);
        _StateLab.textColor = HexStringColor(@"#9F9F9F");
        _StateLab.textAlignment = 1;
        [_CellMainView addSubview:_StateLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _NameLab.textColor = HexStringColor(@"#FFFFFF");
            _ZZNameLab.textColor = HexStringColor(@"#FFFFFF");
            _BookJJLab.textColor = HexStringColor(@"#FF544C");
            _StateLab.textColor = HexStringColor(@"#9F9F9F");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    self.CellMainView.frame = CGRectMake(18, 12, LL_ScreenWidth-36, 92);
    
    self.CoverImageV.frame = CGRectMake(8, 9, 55, 74);
    
    self.BookBQView.frame = CGRectMake(0, 0, 42, 44);
    
    self.NameLab.frame = CGRectMake(79, 15, LL_ScreenWidth-36-79-70-5, 22);

    self.UserImageV.frame = CGRectMake(79, 41, 14, 14);
    
    self.ZZNameLab.frame = CGRectMake(101, 41, LL_ScreenWidth-36-101-70-5, 14);
    
//    self.BookJJLab.frame = CGRectMake(100, 83, LL_ScreenWidth-36-100-68-5, 20);
    
    self.QiangView.frame = CGRectMake(LL_ScreenWidth-36-74-6, 16, 74, 74);
    
    self.StateLab.frame = CGRectMake(LL_ScreenWidth-36-54-16, 19, 54, 54);
}

- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    
    [_CoverImageV loadImageWithUrl:[NSString stringWithFormat:@"%@",CellDic[@"binfo"][@"cover"]] placeHolder:nil];
    
    self.NameLab.text = [NSString stringWithFormat:@"%@",CellDic[@"binfo"][@"title"]];
    
//    self.BookBQLab.text = [NSString stringWithFormat:@"%@",CellDic[@"tname"]];
    if ([CellDic[@"type"] intValue] == 1) {//1收藏2推荐票3送礼4订阅
        self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeSC"];
    }else if ([CellDic[@"type"] intValue] == 2) {//1收藏2推荐票3送礼4订阅
        if ([Localized(@"loginPageTitle", nil) isEqualToString:@"登录"]) {
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeTJP"];
        }else{
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeTJP_HK"];
        }
    }else if ([CellDic[@"type"] intValue] == 3) {//1收藏2推荐票3送礼4订阅
        if ([Localized(@"loginPageTitle", nil) isEqualToString:@"登录"]) {
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeSL"];
        }else{
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeSL_HK"];
        }
    }else if ([CellDic[@"type"] intValue] == 4) {//1收藏2推荐票3送礼4订阅
        if ([Localized(@"loginPageTitle", nil) isEqualToString:@"登录"]) {
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeDY"];
        }else{
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeDY_HK"];
        }
    }else{
        if ([Localized(@"loginPageTitle", nil) isEqualToString:@"登录"]) {
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeLY"];
        }else{
            self.BookBQView.image = [UIImage imageNamed:@"RedSquare_icon_CellTypeLY_HK"];
        }
    }
   
    [_UserImageV loadImageWithUrl:[NSString stringWithFormat:@"%@",CellDic[@"uinfo"][@"avatar"]] placeHolder:nil];
    
    self.ZZNameLab.text = [NSString stringWithFormat:@"%@",CellDic[@"uinfo"][@"nick"]];
    
    UILabel * SizeLab = [[UILabel alloc]init];
    SizeLab.font = kFont(12);
    SizeLab.frame = CGRectMake(0, 0, MAXFLOAT, 19);
    SizeLab.text = [NSString stringWithFormat:@"%@",CellDic[@"slogan"]];
    [SizeLab sizeToFit];
    self.BookJJLab.text = [NSString stringWithFormat:@"%@",CellDic[@"slogan"]];
    [self.BookJJLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.CellMainView.mas_bottom).offset(-14);
        make.left.equalTo(self.CellMainView).offset(79);
        make.height.equalTo(19);
        make.width.equalTo(SizeLab.ZH_size.width+8);
    }];
    
    if ([CellDic[@"isdraw"] intValue] == 0) {
        self.QiangView.hidden = NO;
        self.StateLab.hidden = YES;
    }else if ([CellDic[@"isdraw"] intValue] == 1){
        self.QiangView.hidden = YES;
        self.StateLab.hidden = NO;
        self.StateLab.text = Localized(@"已抢过", nil);
    }else if ([CellDic[@"isdraw"] intValue] == 2){
        self.QiangView.hidden = YES;
        self.StateLab.hidden = NO;
        self.StateLab.text = Localized(@"已抢完", nil);
    }
}

//hid = 23;
//isdraw = 0;
//isok = 0;
//money = 1000;
//num = 20;
//slogan = "\U4e3a\U5927\U5927\U9001\U4e0a\U6211\U7684\U5c0f\U5fc3\U5fc3";
//tname = "\U9001\U793c";
//type = 3;

- (void)OGItap{
//    NSDictionary *binfo = _CellDic[@"binfo"];
//    [self.viewController goToBookDetailsWithID:[NSString stringWithFormat:@"%@",binfo[@"_id"]] WithLastVCName:@"RedSquareMainTableViewCell"];
    RedEnvelopeDetailViewController * VC = [[RedEnvelopeDetailViewController alloc]init];
    VC.HIDStr = [NSString stringWithFormat:@"%@",_CellDic[@"hid"]];
    [self.viewController.navigationController pushViewController:VC animated:YES];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
