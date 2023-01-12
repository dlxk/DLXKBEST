//
//  MyCardStockTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/10/13.
//

#import "MyCardStockTableViewCell.h"

@implementation MyCardStockTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
    
        self.CoverBGView = [[UIImageView alloc] init];
        [self.contentView addSubview:self.CoverBGView];

        self.CoverImageV = [[UIImageView alloc] init];
        [self.contentView addSubview:self.CoverImageV];
        
        self.BookNameL = [[UILabel alloc] init];
        self.BookNameL.font = BoldFont(46);
        self.BookNameL.textAlignment = 1;
        [self.contentView addSubview:self.BookNameL];
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), 0, LL_ScaleWidth(130), LL_ScaleWidth(64))];
        self.BookBQL.font = BoldFont(15);
        [self.contentView addSubview:self.BookBQL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), LL_ScaleWidth(64)-18, LL_ScaleWidth(130), 18)];
        self.BookZZL.font = kFont(13);
        self.BookZZL.numberOfLines = 0;
        [self.contentView addSubview:self.BookZZL];
        
        self.QSYLab = [[UILabel alloc] init];
        self.QSYLab.textColor = HexStringColor(@"#FF5B5B");
        self.QSYLab.font = BoldFont(14);
        self.QSYLab.textAlignment = 1;
        self.QSYLab.text = Localized(@"去使用", nil);
        self.QSYLab.layer.borderWidth = 1;
        self.QSYLab.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        self.QSYLab.layer.cornerRadius = 4;
        self.QSYLab.layer.masksToBounds = YES;
        self.QSYLab.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:self.QSYLab];
        
        self.TimeLab = [[UILabel alloc] init];
        self.TimeLab.textColor = HexStringColor(@"#6C6C6C");
        self.TimeLab.font = kFont(12);
        self.TimeLab.textAlignment = 1;
        [self.contentView addSubview:self.TimeLab];
        
        
        self.GQImageV = [[UIImageView alloc] init];
        [self.contentView addSubview:self.GQImageV];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.QSYLab.backgroundColor = [UIColor whiteColor];
            self.TimeLab.textColor = HexStringColor(@"#6C6C6C");
        }
        
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.CoverBGView.frame = CGRectMake(20, 18, LL_ScreenWidth-40, 92);
    
    self.CoverImageV.frame = CGRectMake(20+97, 18+6, 1, 82);
    
    self.BookNameL.frame = CGRectMake(20, 18, 97, 92);
    
    self.BookBQL.frame = CGRectMake(20+115, 18+14, LL_ScreenWidth-235, 21);
    
    self.BookZZL.frame = CGRectMake(20+115, 18+43, LL_ScreenWidth-235, 35);
    
    self.QSYLab.frame = CGRectMake(LL_ScreenWidth-100, 18+20, 66, 28);
    
    self.TimeLab.frame = CGRectMake(LL_ScreenWidth-110, 18+50, 86, 27);
    
    self.GQImageV.frame = CGRectMake(LL_ScreenWidth-26-60, 18+6, 60, 60);
}

- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    
    if ([self.CellType isEqualToString:@"GQ"]) {
        self.BookBQL.textColor = HexStringColor(@"#7C7C7C");
        self.BookZZL.textColor = HexStringColor(@"#8C8C8C");
        self.BookNameL.textColor = HexStringColor(@"#7C7C7C");
        self.CoverBGView.image = [UIImage imageNamed:@"CardStock_bgimg_GQ"];
        self.CoverImageV.image = [UIImage imageNamed:@"CardStock_icon_GQLine"];
        if ([_CellDic[@"used"] intValue]==0) {
            self.GQImageV.image = [UIImage imageNamed:@"CardStock_icon_GQicon"];
        }else{
            self.GQImageV.image = [UIImage imageNamed:@"CardStock_icon_SYicon"];
        }
        self.GQImageV.hidden = NO;
        self.QSYLab.hidden = YES;
        self.TimeLab.hidden = YES;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.BookBQL.textColor = HexStringColor(@"#7C7C7C");
            self.BookZZL.textColor = HexStringColor(@"#8C8C8C");
            self.BookNameL.textColor = HexStringColor(@"#7C7C7C");
        }
    }else{
        self.BookBQL.textColor = HexStringColor(@"#212121");
        self.BookZZL.textColor = HexStringColor(@"#6C6C6C");
        self.BookNameL.textColor = HexStringColor(@"#FF5B5B");
        self.CoverBGView.image = [UIImage imageNamed:@"CardStock_bgimg_WSY"];
        self.CoverImageV.image = [UIImage imageNamed:@"CardStock_icon_WSYLine"];
        self.GQImageV.image = [UIImage imageNamed:@"CardStock_icon_GQicon"];
        self.GQImageV.hidden = YES;
        self.QSYLab.hidden = NO;
        self.TimeLab.hidden = NO;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.BookBQL.textColor = HexStringColor(@"#212121");
            self.BookZZL.textColor = HexStringColor(@"#6C6C6C");
            self.BookNameL.textColor = HexStringColor(@"#FF5B5B");
        }
    }
    
    if ([[NSString stringWithFormat:@"%@",_CellDic[@"type"]] isEqualToString:@"recharge"]) {
        NSString *costStr = [NSString stringWithFormat:@"%@ %%",_CellDic[@"discount"]];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSFontAttributeName value:BoldFont(46) range:NSMakeRange(0, costMAttributedStr.length-2)];
        [costMAttributedStr addAttribute:NSFontAttributeName value:BoldFont(18) range:NSMakeRange(costMAttributedStr.length-2, 2)];
        self.BookNameL.attributedText = costMAttributedStr;
    }else{
        NSString *costStr = [NSString stringWithFormat:@"%@ 折",_CellDic[@"discount"]];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSFontAttributeName value:BoldFont(44) range:NSMakeRange(0, costMAttributedStr.length-2)];
        [costMAttributedStr addAttribute:NSFontAttributeName value:BoldFont(14) range:NSMakeRange(costMAttributedStr.length-2, 2)];
        self.BookNameL.attributedText = costMAttributedStr;
    }
    self.TimeLab.text = [NSString stringWithFormat:@"%@",_CellDic[@"expire"]];
    self.BookBQL.text = [NSString stringWithFormat:@"%@",_CellDic[@"title"]];
    self.BookZZL.text = [NSString stringWithFormat:@"%@",_CellDic[@"descript"]];

}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
