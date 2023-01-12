//
//  HomeShortBookListTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/11/11.
//

#import "HomeShortBookListTableViewCell.h"

@implementation HomeShortBookListTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        self.lineView = [[UIView alloc]initWithFrame:CGRectMake(18, 7, LL_ScreenWidth-36, 98)];
        _lineView.layer.cornerRadius = 6;
        _lineView.layer.masksToBounds = YES;
        _lineView.backgroundColor = HexStringColor(@"#F9F9F9");
        [self.contentView addSubview:self.lineView];
        
        self.CoverImageV = [[UIImageView alloc] initWithFrame:CGRectMake(27, 0, 68, 97)];
        self.CoverImageV.layer.cornerRadius = 4;
        self.CoverImageV.layer.masksToBounds = YES;
        [self.contentView addSubview:self.CoverImageV];

        self.BookNameL = [[UILabel alloc] initWithFrame:CGRectMake(103, 19, LL_ScreenWidth-103-33, 34)];
        self.BookNameL.textColor = HexStringColor(@"#6B6B6B");
        self.BookNameL.font = kFont(12);
        self.BookNameL.numberOfLines = 0;
        [self.contentView addSubview:self.BookNameL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(103, 74, LL_ScreenWidth-103-33, 17)];
        self.BookZZL.textColor = HexStringColor(@"#AAAAAA");
        self.BookZZL.font = kFont(12);
        [self.contentView addSubview:self.BookZZL];
        
        self.BookLeftL = [[UILabel alloc] init];
        self.BookLeftL.textColor = HexStringColor(@"#9F9F9F");
        self.BookLeftL.font = kFont(9);
        self.BookLeftL.layer.borderWidth = 0.5;
        self.BookLeftL.layer.cornerRadius = 2;
        self.BookLeftL.layer.borderColor = HexStringColor(@"#BFBFBF").CGColor;
        self.BookLeftL.textAlignment = 1;
        [self.contentView addSubview:self.BookLeftL];
        
        self.BookRightL = [[UILabel alloc] init];
        self.BookRightL.textColor = HexStringColor(@"#9F9F9F");
        self.BookRightL.font = kFont(9);
        self.BookRightL.layer.borderWidth = 0.5;
        self.BookRightL.layer.cornerRadius = 2;
        self.BookRightL.layer.borderColor = HexStringColor(@"#BFBFBF").CGColor;
        self.BookRightL.textAlignment = 1;
        [self.contentView addSubview:self.BookRightL];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _lineView.backgroundColor = HexStringColor(@"#323232");
            self.BookNameL.textColor = HexStringColor(@"#9D9D9D");
            self.BookZZL.textColor = HexStringColor(@"#707070");
        }else{
            self.contentView.backgroundColor = [UIColor whiteColor];
            _lineView.backgroundColor = HexStringColor(@"#F9F9F9");
            self.BookNameL.textColor = HexStringColor(@"#6B6B6B");
            self.BookZZL.textColor = HexStringColor(@"#AAAAAA");
        }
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
    
    _BookNameL.text = _model.shortIntro;
    
    if ([model.zt isEqualToString:@"连载中"]||[model.zt isEqualToString:@"連載中"]) {
        _BookZZL.text = [NSString stringWithFormat:@"%@·%@·%@",model.author,model.cat,Localized(@"lianZai", nil)];
    }else if ([model.zt isEqualToString:@"已完结"]||[model.zt isEqualToString:@"已完結"]) {
        _BookZZL.text = [NSString stringWithFormat:@"%@·%@·%@",model.author,model.cat,Localized(@"wanJie", nil)];
    }else{
        _BookZZL.text = [NSString stringWithFormat:@"%@·%@·%@",model.author,model.cat,model.zt];
    }
    
    NSArray *tags = [model.tag componentsSeparatedByString:@","];
    if (tags.count == 0) {
        _BookLeftL.hidden = YES;
        _BookRightL.hidden = YES;
    }else{
        if (tags.count == 1) {
            
            _BookLeftL.hidden = NO;
            _BookRightL.hidden = YES;
            CGRect TypeBtnDrect = [[NSString stringWithFormat:@"%@",tags[0]] boundingRectWithSize:CGSizeMake(MAXFLOAT, 15) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(9)} context:nil];
            
            self.BookRightL.text = [NSString stringWithFormat:@"%@",tags[0]];
            self.BookRightL.frame = CGRectMake(LL_ScreenWidth-28-TypeBtnDrect.size.width-10, 75, TypeBtnDrect.size.width+10, 15);
        }else if (tags.count > 1){
            _BookLeftL.hidden = NO;
            _BookRightL.hidden = NO;
            
            CGRect TypeBtnDrect = [[NSString stringWithFormat:@"%@",tags[0]] boundingRectWithSize:CGSizeMake(MAXFLOAT, 15) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(9)} context:nil];
            CGRect RightLDrect = [[NSString stringWithFormat:@"%@",tags[1]] boundingRectWithSize:CGSizeMake(MAXFLOAT, 15) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(9)} context:nil];

            self.BookLeftL.text = [NSString stringWithFormat:@"%@",tags[0]];
            self.BookRightL.text = [NSString stringWithFormat:@"%@",tags[1]];
            
            self.BookLeftL.frame = CGRectMake(LL_ScreenWidth-28-RightLDrect.size.width-10-TypeBtnDrect.size.width-10-4, 75, TypeBtnDrect.size.width+10, 15);
            self.BookRightL.frame = CGRectMake(LL_ScreenWidth-28-RightLDrect.size.width-10, 75, RightLDrect.size.width+10, 15);
        }
        
    }

}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
