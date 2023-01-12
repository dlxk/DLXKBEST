//
//  BasicinformationTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/8/23.
//

#import "BasicinformationTableViewCell.h"

@implementation BasicinformationTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.font = BoldFont(18);
        _NameLab.textColor = HexStringColor(@"#212121");
        _NameLab.adjustsFontSizeToFitWidth = YES;
        [self.contentView addSubview:_NameLab];
        
        _RightLab = [[UILabel alloc]init];
        _RightLab.font = kFont(18);
        _RightLab.textColor = HexStringColor(@"#6C6C6C");
        _RightLab.textAlignment = 2;
        [self.contentView addSubview:_RightLab];
        
        _TXImage = [[UIImageView alloc]init];
        _TXImage.layer.cornerRadius = 20;
        _TXImage.layer.masksToBounds = YES;
        [self.contentView addSubview:_TXImage];
        
        _RightImage = [[UIImageView alloc]init];
        [self.contentView addSubview:_RightImage];
        
        UIView *lineLab = [[UIView alloc]init];
        lineLab.frame = CGRectMake(16, 61, LL_ScreenWidth-32, 1);
        lineLab.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
        [self.contentView addSubview:lineLab];

        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _NameLab.textColor = HexStringColor(@"#FFFFFF");
            _RightLab.textColor = HexStringColor(@"#9E9E9E");
            lineLab.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.NameLab.frame = CGRectMake(16, 0, 100, 62);
    
    self.RightLab.frame = CGRectMake(LL_ScreenWidth-236, 0, 200, 62);
    
    self.RightImage.frame = CGRectMake(LL_ScreenWidth-12-18, 25, 12, 12);
    
    self.TXImage.frame = CGRectMake(LL_ScreenWidth-36-40, 10, 40, 40);
    
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
