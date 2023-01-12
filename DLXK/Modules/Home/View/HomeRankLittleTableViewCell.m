//
//  HomeRankLittleTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/11/4.
//

#import "HomeRankLittleTableViewCell.h"

@implementation HomeRankLittleTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        self.BookPMLab = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 33, 63)];
        self.BookPMLab.textColor = HexStringColor(@"#333333");
        self.BookPMLab.font = kFont(14);
        self.BookPMLab.textAlignment = 1;
        [self.contentView addSubview:self.BookPMLab];
        
        self.CoverImageV = [[UIImageView alloc] initWithFrame:CGRectMake(33, 0, 48, 63)];
        self.CoverImageV.layer.cornerRadius = 2;
        self.CoverImageV.layer.masksToBounds = YES;
        [self.contentView addSubview:self.CoverImageV];

        self.BookNameL = [[UILabel alloc] initWithFrame:CGRectMake(87, 0, LL_ScreenWidth-87-90-85, 20)];
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookNameL.font = BoldFont(14);
        [self.contentView addSubview:self.BookNameL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(87, 21, LL_ScreenWidth-87-18-85, 17)];
        self.BookZZL.textColor = HexStringColor(@"#AAAAAA");
        self.BookZZL.font = kFont(12);
        [self.contentView addSubview:self.BookZZL];
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(87, 46, LL_ScreenWidth-87-18-85, 17)];
        self.BookBQL.textColor = HexStringColor(@"#AAAAAA");
        self.BookBQL.font = kFont(12);
        [self.contentView addSubview:self.BookBQL];
        
        self.BookRDView = [[UIView alloc]init];
        self.BookRDView.layer.cornerRadius = 10.5;
        self.BookRDView.layer.masksToBounds = YES;
        self.BookRDView.backgroundColor = HexStringColor(@"#F8F2EA");
        [self.contentView addSubview:self.BookRDView];
        
        UIImageView * RDImg = [[UIImageView alloc]init];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            RDImg.image = [UIImage imageNamed:@"Home_icon_RankRD_Dark"];
        }else{
            RDImg.image = [UIImage imageNamed:@"Home_icon_RankRD"];
        }
        [self.BookRDView addSubview:RDImg];
        [RDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.BookRDView);
            make.right.equalTo(self.BookRDView).offset(-5);
            make.width.equalTo(10);
            make.height.equalTo(10);
        }];
        
        self.BookRDL = [[UILabel alloc]init];
        self.BookRDL.textColor = HexStringColor(@"#A28A6D");
        self.BookRDL.font = BoldFont(10);
        self.BookRDL.textAlignment = 2;
        [self.BookRDView addSubview:self.BookRDL];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];

}


- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) return;
    
    [_CoverImageV loadImageWithUrl:_model.cover placeHolder:nil];
    
    _BookNameL.text = _model.title;
    
    _BookZZL.text = _model.author;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
        self.BookZZL.textColor = HexStringColor(@"#707070");
        self.BookBQL.textColor = HexStringColor(@"#707070");
        self.BookPMLab.textColor = HexStringColor(@"#FFFFFF");
        self.BookRDView.backgroundColor = HexStringColor(@"#2B2A26");
        self.BookRDL.textColor = HexStringColor(@"#6C6358");
    }else{
        self.contentView.backgroundColor = [UIColor whiteColor];
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookZZL.textColor = HexStringColor(@"#AAAAAA");
        self.BookBQL.textColor = HexStringColor(@"#AAAAAA");
        self.BookPMLab.textColor = HexStringColor(@"#333333");
        self.BookRDView.backgroundColor = HexStringColor(@"#F8F2EA");
        self.BookRDL.textColor = HexStringColor(@"#A28A6D");
    }
    
    if ([_model.zt isEqualToString:@"连载中"]||[_model.zt isEqualToString:@"連載中"]) {
        NSString * ShowStr = [NSString stringWithFormat:@"%@·%@字", Localized(@"lianZai", nil), _model.size];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#4071ED") range:NSMakeRange(0,Localized(@"lianZai", nil).length)];
        self.BookBQL.attributedText = Availatt;
    }else if ([_model.zt isEqualToString:@"已完结"]||[_model.zt isEqualToString:@"已完結"]) {
        NSString * ShowStr = [NSString stringWithFormat:@"%@·%@字", Localized(@"wanJie", nil), _model.size];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#34B923") range:NSMakeRange(0,Localized(@"wanJie", nil).length)];
        self.BookBQL.attributedText = Availatt;
    }else{
        NSString * ShowStr = [NSString stringWithFormat:@"%@·%@字", _model.zt, _model.size];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#34B923") range:NSMakeRange(0,_model.zt.length)];
        self.BookBQL.attributedText = Availatt;
    }
    
    if ([NSString stringWithFormat:@"%@",model.followerCount].intValue >10000) {
        NSString * ShowStr = [NSString stringWithFormat:@"%.2f%@",[model.followerCount doubleValue]/10000.0,Localized(@"万", nil)];
        CGRect TypeBtnDrect = [ShowStr boundingRectWithSize:CGSizeMake(MAXFLOAT, 21) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(10)} context:nil];
        self.BookRDL.text = ShowStr;
        self.BookRDView.frame = CGRectMake(LL_ScreenWidth-18-85-TypeBtnDrect.size.width-22, 0, TypeBtnDrect.size.width+22, 21);
        self.BookRDL.frame = CGRectMake(0, 0, TypeBtnDrect.size.width+6, 21);
        if ([NSString stringWithFormat:@"%@",model.followerCount].intValue >100000) {
            NSString * ShowStr = [NSString stringWithFormat:@"%.1f%@",[model.followerCount doubleValue]/10000.0,Localized(@"万", nil)];
            CGRect TypeBtnDrect = [ShowStr boundingRectWithSize:CGSizeMake(MAXFLOAT, 21) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(10)} context:nil];
            self.BookRDL.text = ShowStr;
            self.BookRDView.frame = CGRectMake(LL_ScreenWidth-18-85-TypeBtnDrect.size.width-22, 0, TypeBtnDrect.size.width+22, 21);
            self.BookRDL.frame = CGRectMake(0, 0, TypeBtnDrect.size.width+6, 21);
            if ([NSString stringWithFormat:@"%@",model.followerCount].intValue >1000000) {
                NSString * ShowStr = [NSString stringWithFormat:@"%.0f%@",[model.followerCount doubleValue]/10000.0,Localized(@"万", nil)];
                CGRect TypeBtnDrect = [ShowStr boundingRectWithSize:CGSizeMake(MAXFLOAT, 21) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(10)} context:nil];
                self.BookRDL.text = ShowStr;
                self.BookRDView.frame = CGRectMake(LL_ScreenWidth-18-85-TypeBtnDrect.size.width-22, 0, TypeBtnDrect.size.width+22, 21);
                self.BookRDL.frame = CGRectMake(0, 0, TypeBtnDrect.size.width+6, 21);
            }
        }
    }else{
        CGRect TypeBtnDrect = [[NSString stringWithFormat:@"%@",model.followerCount] boundingRectWithSize:CGSizeMake(MAXFLOAT, 21) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(10)} context:nil];
        self.BookRDL.text = [NSString stringWithFormat:@"%@",model.followerCount];
        self.BookRDView.frame = CGRectMake(LL_ScreenWidth-18-85-TypeBtnDrect.size.width-22, 0, TypeBtnDrect.size.width+22, 21);
        self.BookRDL.frame = CGRectMake(0, 0, TypeBtnDrect.size.width+6, 21);
    }
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
