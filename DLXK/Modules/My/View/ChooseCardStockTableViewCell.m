//
//  ChooseCardStockTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/10/20.
//

#import "ChooseCardStockTableViewCell.h"

@implementation ChooseCardStockTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
    
        self.CoverBGView = [[UIImageView alloc] init];
        self.CoverBGView.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.1];
        self.CoverBGView.layer.cornerRadius = 12;
        [self.contentView addSubview:self.CoverBGView];

        self.CoverImageV = [[UIImageView alloc] init];
        [self.contentView addSubview:self.CoverImageV];
        
        self.BookNameL = [[UILabel alloc] init];
        self.BookNameL.font = BoldFont(46);
        self.BookNameL.textAlignment = 1;
        [self.contentView addSubview:self.BookNameL];
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), 0, LL_ScaleWidth(130), LL_ScaleWidth(64))];
        self.BookBQL.font = BoldFont(16);
        [self.contentView addSubview:self.BookBQL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), LL_ScaleWidth(64)-18, LL_ScaleWidth(130), 18)];
        self.BookZZL.font = kFont(12);
        self.BookZZL.numberOfLines = 0;
        [self.contentView addSubview:self.BookZZL];

        self.GQImageV = [[UIImageView alloc] init];
        [self.contentView addSubview:self.GQImageV];
        
        
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.CoverBGView.frame = CGRectMake(58, 15, LL_ScreenWidth-76, 74);
    
    self.CoverImageV.frame = CGRectMake(18, 15, 89, 74);
    
    self.BookNameL.frame = CGRectMake(18, 15, 89, 74);
    
    self.BookBQL.frame = CGRectMake(127, 15+15, LL_ScreenWidth-193, 22);
    
    self.BookZZL.frame = CGRectMake(127, 15+42, LL_ScreenWidth-193, 17);
    
    self.GQImageV.frame = CGRectMake(LL_ScreenWidth-30-16, 15+29, 16, 16);
}

- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
    self.BookBQL.textColor = HexStringColor(@"#333333");
    self.BookZZL.textColor = HexStringColor(@"#999999");
    
//    self.CoverBGView.image = [UIImage imageNamed:@"CardStock_bgimg_WSY"];
    self.CoverImageV.image = [UIImage imageNamed:@"YHJCell_icon_LeftBG"];
    
    if ([self.CellSelect isEqualToString:[NSString stringWithFormat:@"%@",_CellDic[@"id"]]]) {
        self.GQImageV.image = [UIImage imageNamed:@"YHJCell_icon_XZ"];
    }else{
        self.GQImageV.image = [UIImage imageNamed:@"YHJCell_icon_WXZ"];
    }
    
    if ([[NSString stringWithFormat:@"%@",_CellDic[@"type"]] isEqualToString:@"recharge"]) {
        
        NSString *costStr = [NSString stringWithFormat:@"%@%%",_CellDic[@"discount"]];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSFontAttributeName value:[UIFont fontWithName:Localized(@"DINCondensedFontName", nil) size:36] range:NSMakeRange(0, costMAttributedStr.length-1)];
        [costMAttributedStr addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(costMAttributedStr.length-1, 1)];
        self.BookNameL.attributedText = costMAttributedStr;
    }else{
        NSString *costStr = [NSString stringWithFormat:@"%@折",_CellDic[@"discount"]];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSFontAttributeName value:[UIFont fontWithName:Localized(@"DINCondensedFontName", nil) size:36] range:NSMakeRange(0, costMAttributedStr.length-1)];
        [costMAttributedStr addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(costMAttributedStr.length-1, 1)];
        self.BookNameL.attributedText = costMAttributedStr;
    }
    
    self.BookBQL.text = [NSString stringWithFormat:@"%@",_CellDic[@"title"]];
    self.BookZZL.text = [NSString stringWithFormat:@"%@",_CellDic[@"expire"]];

}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
