//
//  ReadViewScrollZZYHSTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/7/27.
//

#import "ReadViewScrollZZYHSTableViewCell.h"

#import "UIImage+ImageScale.h"
@implementation ReadViewScrollZZYHSTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor clearColor];
        
        _AuthorHasSomethingToSayView = [[UIView alloc] init];
        _AuthorHasSomethingToSayView.backgroundColor = [UIColor clearColor];
        _AuthorHasSomethingToSayView.layer.borderWidth = 1;
        _AuthorHasSomethingToSayView.layer.borderColor = HexStringColor(@"#C0BFBE").CGColor;
        _AuthorHasSomethingToSayView.layer.cornerRadius = 6;
        [self.contentView addSubview:_AuthorHasSomethingToSayView];
        
        [self.contentView addSubview:self.SayViewLeftImgView];
        [self.contentView addSubview:self.SayViewRightImgView];
        
        _AuthorHeadImgView = [[UIImageView alloc]init];
        _AuthorHeadImgView.frame = CGRectMake(14,13,24,24);
        _AuthorHeadImgView.layer.cornerRadius = 12;
        [_AuthorHasSomethingToSayView addSubview:_AuthorHeadImgView];

        _AuthorNameLabel = [[UILabel alloc] init];
        _AuthorNameLabel.frame = CGRectMake(46,17,screenWidth - 220,17);
        _AuthorNameLabel.font = [UIFont systemFontOfSize:12];
        [_AuthorHasSomethingToSayView addSubview:_AuthorNameLabel];
        
        _AuthorSayFirstPageLabel = [[UILabel alloc] init];
        _AuthorSayFirstPageLabel.frame = CGRectMake(16,47,screenWidth - 72,20);
        _AuthorSayFirstPageLabel.font = [UIFont systemFontOfSize:14];
        _AuthorSayFirstPageLabel.numberOfLines = 0;
        [_AuthorHasSomethingToSayView addSubview:_AuthorSayFirstPageLabel];
        
        _AFLineView = [[UIView alloc]init];
        _AFLineView.backgroundColor = HexStringColor(@"#C0BFBE");
        [_AuthorHasSomethingToSayView addSubview:_AFLineView];
        
        _AHSTSFirstBZPLLabel = [[UILabel alloc]init];
        _AHSTSFirstBZPLLabel.font = [UIFont systemFontOfSize:14];
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLLabel];
        
        _AHSTSFirstBZPLNumberLabel = [[UILabel alloc]init];
        _AHSTSFirstBZPLNumberLabel.font = [UIFont systemFontOfSize:12];
        _AHSTSFirstBZPLNumberLabel.textAlignment = 2;
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLNumberLabel];
        
        _AHSTSFirstBZPLRightImgV = [[UIImageView alloc]init];
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLRightImgV];
        
        _AHSTSFirstBZPLRightBtn = [[UIButton alloc]init];
        [_AuthorHasSomethingToSayView addSubview:_AHSTSFirstBZPLRightBtn];
        
        self.AHSTSFirstBZPLRightImgV.image = [UIImage imageNamed:@"DuanPing_icon_GDPL"];
        self.AHSTSFirstBZPLLabel.text = Localized(@"ReadBenZhangPLTitle", nil);
        
        _ThisChapterReviewsView = [[UIView alloc] init];
        _ThisChapterReviewsView.layer.cornerRadius = 18;
        _ThisChapterReviewsView.userInteractionEnabled = YES;
        [self.contentView addSubview:_ThisChapterReviewsView];

        _BZPLLAb = [[UILabel alloc] init];
        _BZPLLAb.frame = CGRectMake(14,0,100,36);
        _BZPLLAb.font = [UIFont systemFontOfSize:14];
        _BZPLLAb.textColor = UIColorFromRGB(0x27231B);
        _BZPLLAb.text = Localized(@"ReadBenZhangPLTitle", nil);
        [_ThisChapterReviewsView addSubview:_BZPLLAb];
        
        _ReviewsNumberLabel = [[UILabel alloc] init];
        _ReviewsNumberLabel.frame = CGRectMake(114,0,screenWidth - 42-114-28,36);
        _ReviewsNumberLabel.font = [UIFont systemFontOfSize:12];
        _ReviewsNumberLabel.textColor = UIColorFromRGB(0x888888);
        _ReviewsNumberLabel.textAlignment = 2;
        [_ThisChapterReviewsView addSubview:_ReviewsNumberLabel];
        
        _RightImg = [[UIImageView alloc]init];
        _RightImg.frame = CGRectMake(screenWidth - 42-13-16,10,16,16);
        [_ThisChapterReviewsView addSubview:_RightImg];

        _ThisChapterBZPLRightBtn = [[UIButton alloc]init];
        _ThisChapterBZPLRightBtn.frame = CGRectMake(0, 0, screenWidth-42, 36);
        [_ThisChapterReviewsView addSubview:_ThisChapterBZPLRightBtn];
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    _ThisChapterReviewsView.frame = CGRectMake(21, 18, LL_ScreenWidth-42, 36);
}

- (void)setCellMessageDic:(NSDictionary *)CellMessageDic{
    _CellMessageDic = CellMessageDic;
    
    if ([_CellMessageDic[@"IsHaveZZYHS"] isEqualToString:@"Yes"]) {
        _AuthorHasSomethingToSayView.hidden = NO;
        _SayViewLeftImgView.hidden = NO;
        _SayViewRightImgView.hidden = NO;
        _ThisChapterReviewsView.hidden = YES;
        
        [_AuthorHasSomethingToSayView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(25);
            make.bottom.equalTo(self.contentView).offset(-18);
            make.left.equalTo(self.contentView).offset(21);
            make.right.equalTo(self.contentView).offset(-21);
        }];
        
        [_SayViewLeftImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AuthorHasSomethingToSayView).offset(-12);
            make.centerX.equalTo(self.AuthorHasSomethingToSayView);
            make.width.equalTo(100);
            make.height.equalTo(24);
        }];
        
        [_SayViewRightImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AuthorHasSomethingToSayView);
            make.right.equalTo(self.AuthorHasSomethingToSayView);
            make.width.equalTo(29);
            make.height.equalTo(29);
        }];
        
        self.SayViewLeftImgView.image = [[ZYHReadConfigManager sharedInstance].toolColor createImage];
        self.SayViewRightImgView.image = [[ZYHReadConfigManager sharedInstance].toolColor createImage];
        
        [_AuthorSayFirstPageLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AuthorHasSomethingToSayView).offset(48);
            make.bottom.equalTo(self.AuthorHasSomethingToSayView).offset(-62);
            make.left.equalTo(self.AuthorHasSomethingToSayView).offset(14);
            make.right.equalTo(self.AuthorHasSomethingToSayView).offset(-14);
        }];
        
        [_AFLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(1);
            make.bottom.equalTo(self.AuthorHasSomethingToSayView).offset(-36);
            make.left.equalTo(self.AuthorHasSomethingToSayView);
            make.right.equalTo(self.AuthorHasSomethingToSayView);
        }];
        
        [_AHSTSFirstBZPLLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(36);
            make.bottom.equalTo(self.AuthorHasSomethingToSayView);
            make.left.equalTo(self.AuthorHasSomethingToSayView).offset(14);
            make.right.equalTo(self.AuthorHasSomethingToSayView);
        }];
        
        [_AHSTSFirstBZPLNumberLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(36);
            make.bottom.equalTo(self.AuthorHasSomethingToSayView);
            make.left.equalTo(self.AuthorHasSomethingToSayView);
            make.right.equalTo(self.AuthorHasSomethingToSayView).offset(-28);
        }];
        
        [_AHSTSFirstBZPLRightImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.AuthorHasSomethingToSayView).offset(-10);
            make.width.equalTo(16);
            make.height.equalTo(16);
            make.right.equalTo(self.AuthorHasSomethingToSayView).offset(-13);
        }];
        
        [_AHSTSFirstBZPLRightBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.AuthorHasSomethingToSayView);
            make.height.equalTo(36);
            make.left.equalTo(self.AuthorHasSomethingToSayView);
            make.right.equalTo(self.AuthorHasSomethingToSayView);
        }];
        
        NSAttributedString * Mecot = CellMessageDic[@"ZZYHSatt"];
        _AuthorSayFirstPageLabel.attributedText = Mecot;
        [_AuthorHeadImgView loadAvatarImageWithUrl:_CellBookMessageModel.avatar placeHolder:@"avatar_default"];
        _AuthorNameLabel.text = _CellBookMessageModel.author;
    }else{
        _AuthorHasSomethingToSayView.hidden = YES;
        _SayViewLeftImgView.hidden = YES;
        _SayViewRightImgView.hidden = YES;
        _ThisChapterReviewsView.hidden = NO;
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _AuthorNameLabel.textColor = UIColorFromRGB(0xFFFFFF);
        _AuthorSayFirstPageLabel.textColor = UIColorFromRGB(0xFFFFFF);
        _AHSTSFirstBZPLLabel.textColor = HexStringColor(@"#FFFFFF");
        _AHSTSFirstBZPLNumberLabel.textColor = HexStringColor(@"#888888");
        _ThisChapterReviewsView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.03];
        _BZPLLAb.textColor = UIColorFromRGB(0xFFFFFF);
        _RightImg.image = [UIImage imageNamed:@"DuanPing_icon_GDPL"];
    }else{
        _AuthorNameLabel.textColor = HexStringColor(@"#27231B");
        _AuthorSayFirstPageLabel.textColor = HexStringColor(@"#27231B");
        _AHSTSFirstBZPLLabel.textColor = HexStringColor(@"#27231B");
        _AHSTSFirstBZPLNumberLabel.textColor = HexStringColor(@"#888888");
        _ThisChapterReviewsView.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.03];
        _BZPLLAb.textColor = UIColorFromRGB(0x27231B);
        _RightImg.image = [UIImage imageNamed:@"DuanPing_icon_GDPL"];
    }
}

-(UIImageView *)SayViewLeftImgView
{
    if (!_SayViewLeftImgView) {
        _SayViewLeftImgView = [[UIImageView alloc] init];

        UIImageView * img = [[UIImageView alloc]init];
        img.frame = CGRectMake(10,4,80,16);//中间文字背景图片
        img.image = [UIImage imageNamed:@"DuanPing_icon_PLQP_ZZYHSTitle"];
        [_SayViewLeftImgView addSubview:img];
    }
    return _SayViewLeftImgView;
}

-(UIImageView *)SayViewRightImgView
{
    if (!_SayViewRightImgView) {
        _SayViewRightImgView = [[UIImageView alloc] init];

        UIImageView * img = [[UIImageView alloc]init];
        img.frame = CGRectMake(-0.5,-0.5,30,30);//右边折角图片
        img.image = [UIImage imageNamed:@"DuanPing_icon_ZZYHSRight"];
        [_SayViewRightImgView addSubview:img];
    }
    return _SayViewRightImgView;
}


- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
