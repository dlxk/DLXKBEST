//
//  MessageChatBackgroundTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/19.
//

#import "MessageChatBackgroundTableViewCell.h"

@implementation MessageChatBackgroundTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.font = kFont(16);
        _NameLab.textColor = HexStringColor(@"#212121");
        _NameLab.adjustsFontSizeToFitWidth = YES;
        [self.contentView addSubview:_NameLab];
        
        _RightLab = [[UILabel alloc]init];
        _RightLab.font = kFont(16);
        _RightLab.textColor = HexStringColor(@"#6C6C6C");
        _RightLab.textAlignment = 2;
        [self.contentView addSubview:_RightLab];
        
        _RightImage = [[UIImageView alloc]init];
        [self.contentView addSubview:_RightImage];
        
        UIView *lineLab = [[UIView alloc]init];
        lineLab.frame = CGRectMake(0, 52, LL_ScreenWidth, 1);
        lineLab.backgroundColor = [UIColor colorWithHexString:@"#F5F5F5"];
        [self.contentView addSubview:lineLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _NameLab.textColor = HexStringColor(@"#FFFFFF");
            _RightLab.textColor = HexStringColor(@"#9E9E9E");
            lineLab.backgroundColor = HexStringColor(@"#313131");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.NameLab.frame = CGRectMake(16, 0, LL_ScreenWidth-146-16, 52);
    
    self.RightLab.frame = CGRectMake(LL_ScreenWidth-146, 0, 100, 52);
    
    self.RightImage.frame = CGRectMake(LL_ScreenWidth-16-26, 13, 26, 26);
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
