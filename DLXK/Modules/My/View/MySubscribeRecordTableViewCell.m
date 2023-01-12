//
//  MySubscribeRecordTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import "MySubscribeRecordTableViewCell.h"

@implementation MySubscribeRecordTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
    
        self.CoverBGView = [[UIView alloc]init];
        self.CoverBGView.backgroundColor = [UIColor whiteColor];
        self.CoverBGView.layer.cornerRadius = 2;
        [self.contentView addSubview:self.CoverBGView];
        
        self.CoverBGView.layer.borderWidth = 0.2;
        self.CoverBGView.layer.borderColor = HexStringColor(@"#EDEDED").CGColor;
        self.CoverBGView.layer.masksToBounds = YES;
        
        self.CoverImageV = [[UIImageView alloc] init];
        self.CoverImageV.layer.cornerRadius = 2;
        self.CoverImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.CoverImageV];

        self.BookNameL = [[UILabel alloc] init];
        self.BookNameL.textColor = HexStringColor(@"#222222");
        self.BookNameL.font = BoldFont(15);
        [self.contentView addSubview:self.BookNameL];
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), 0, LL_ScaleWidth(130), LL_ScaleWidth(64))];
        self.BookBQL.textColor = HexStringColor(@"#6C6C6C");
        self.BookBQL.font = kFont(13);
        [self.contentView addSubview:self.BookBQL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), LL_ScaleWidth(64)-18, LL_ScaleWidth(130), 18)];
        self.BookZZL.textColor = HexStringColor(@"#6C6C6C");
        self.BookZZL.font = kFont(13);
        [self.contentView addSubview:self.BookZZL];
        
        self.RightYDLab = [[UILabel alloc] init];
        self.RightYDLab.textColor = HexStringColor(@"#FC7268");
        self.RightYDLab.font = kFont(13);
        self.RightYDLab.textAlignment = 1;
        self.RightYDLab.layer.borderWidth = 1;
        self.RightYDLab.layer.borderColor = HexStringColor(@"#FC7268").CGColor;
        self.RightYDLab.layer.cornerRadius = 16;
        self.RightYDLab.text = Localized(@"阅读", nil);
        [self.contentView addSubview:self.RightYDLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.CoverBGView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.CoverBGView.layer.borderColor = HexStringColor(@"#1F1F1F").CGColor;
            self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
            self.BookBQL.textColor = HexStringColor(@"#707070");
            self.BookZZL.textColor = HexStringColor(@"#707070");
            self.RightYDLab.textColor = HexStringColor(@"#FF544C");
            self.RightYDLab.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.CoverBGView.frame = CGRectMake(16, 18, 76, 102);
    
    self.CoverImageV.frame = CGRectMake(0, 0, 76, 102);
    
    self.BookNameL.frame = CGRectMake(110, 21, LL_ScreenWidth-126, 25);
    
    self.BookBQL.frame = CGRectMake(110, 60, LL_ScreenWidth-126, 22);
    
    self.BookZZL.frame = CGRectMake(110, 96, LL_ScreenWidth-126, 22);
    
    self.RightYDLab.frame = CGRectMake(LL_ScreenWidth-84, 54, 68, 31);
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) return;
    
    [_CoverImageV loadImageWithUrl:_model.cover placeHolder:nil];
    _BookNameL.text = _model.title;
    
    _BookBQL.text = _model.author;
    
    _BookZZL.text = [NSString stringWithFormat:@"%@ %@",_model.updated,_model.lastchapter];
}


@end
