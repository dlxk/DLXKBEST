//
//  ListenDanXuanTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import "ListenDanXuanTableViewCell.h"

@implementation ListenDanXuanTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _LeftPlayImage = [[UIImageView alloc]init];
        self.LeftPlayImage.image = [UIImage imageNamed:@"Listen_icon_CellPlaying"];
        [self.contentView addSubview:_LeftPlayImage];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.font = kFont(16);
        _NameLab.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_NameLab];
        
        _RightChooseImage = [[UIImageView alloc]init];
        self.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellChoose"];
        [self.contentView addSubview:_RightChooseImage];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _NameLab.textColor = HexStringColor(@"#FFFFFF");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    self.LeftPlayImage.frame = CGRectMake(18, 14, 18, 18);
    
    self.RightChooseImage.frame = CGRectMake(LL_ScreenWidth-16-24, 11, 24, 24);
}

- (void)SetXZType:(BOOL)type WithCellType:(NSString *)CellStr{
    if (type == YES) {
        _NameLab.textColor = HexStringColor(@"#FF544C");
        self.RightChooseImage.hidden = NO;
    }else{
        _NameLab.textColor = HexStringColor(@"#212121");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _NameLab.textColor = HexStringColor(@"#FFFFFF");
        }
        self.RightChooseImage.hidden = YES;
    }
    if ([CellStr isEqualToString:@"语速"]) {
        self.NameLab.frame = CGRectMake(18, 0, LL_ScreenWidth-46-18, 46);
        self.LeftPlayImage.hidden = YES;
    }else if ([CellStr isEqualToString:@"定时"]) {
        self.NameLab.frame = CGRectMake(18, 0, LL_ScreenWidth-46-18, 46);
        self.LeftPlayImage.hidden = YES;
    }else if ([CellStr isEqualToString:@"声音选择"]) {
        self.NameLab.frame = CGRectMake(18, 0, LL_ScreenWidth-46-18, 46);
        self.LeftPlayImage.hidden = YES;
    }else if ([CellStr isEqualToString:@"目录"]) {
        if (type == YES) {
            self.NameLab.frame = CGRectMake(40, 0, LL_ScreenWidth-46-40, 46);
            self.LeftPlayImage.hidden = NO;
        }else{
            self.NameLab.frame = CGRectMake(18, 0, LL_ScreenWidth-46-18, 46);
            self.LeftPlayImage.hidden = YES;
        }
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
