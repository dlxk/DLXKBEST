//
//  BookCaseGroupTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/9/29.
//

#import "BookCaseGroupTableViewCell.h"

@implementation BookCaseGroupTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        _CoverImageV = [[UIImageView alloc]init];
        [self.contentView addSubview:_CoverImageV];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.textAlignment = 0;
        [self.contentView addSubview:_NameLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.CoverImageV.frame = CGRectMake(18, 17, 18, 18);
    
    self.NameLab.frame = CGRectMake(44, 16, LL_ScreenWidth-44, 20);
    
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
