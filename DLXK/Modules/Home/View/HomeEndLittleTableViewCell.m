//
//  HomeEndLittleTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/11/8.
//

#import "HomeEndLittleTableViewCell.h"

@implementation HomeEndLittleTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        self.CoverImageV = [[UIImageView alloc] initWithFrame:CGRectMake(16, 0, 48, 63)];
        self.CoverImageV.layer.cornerRadius = 2;
        self.CoverImageV.layer.masksToBounds = YES;
        [self.contentView addSubview:self.CoverImageV];

        self.BookNameL = [[UILabel alloc] initWithFrame:CGRectMake(70, 0, LL_ScreenWidth-87-18-85, 20)];
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookNameL.font = BoldFont(14);
        [self.contentView addSubview:self.BookNameL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(70, 21, LL_ScreenWidth-87-18-85, 17)];
        self.BookZZL.textColor = HexStringColor(@"#7E7E7E");
        self.BookZZL.font = kFont(12);
        [self.contentView addSubview:self.BookZZL];
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(70, 46, LL_ScreenWidth-87-18-85, 17)];
        self.BookBQL.textColor = HexStringColor(@"#AAAAAA");
        self.BookBQL.font = kFont(12);
        [self.contentView addSubview:self.BookBQL];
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
    
    _BookZZL.text = _model.shortIntro;
    
    self.BookBQL.text = [NSString stringWithFormat:@"%@·%@",model.author,model.size];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
        self.BookZZL.textColor = HexStringColor(@"#989898");
        self.BookBQL.textColor = HexStringColor(@"#707070");
    }else{
        self.contentView.backgroundColor = [UIColor whiteColor];
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookZZL.textColor = HexStringColor(@"#7E7E7E");
        self.BookBQL.textColor = HexStringColor(@"#AAAAAA");
    }
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
