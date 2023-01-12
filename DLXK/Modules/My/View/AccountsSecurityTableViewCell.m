//
//  AccountsSecurityTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/8/23.
//

#import "AccountsSecurityTableViewCell.h"

@implementation AccountsSecurityTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.font = kFont(18);
        _NameLab.textColor = HexStringColor(@"#222222");
        _NameLab.adjustsFontSizeToFitWidth = YES;
        [self.contentView addSubview:_NameLab];
        
        _ShowLab = [[UILabel alloc]init];
        _ShowLab.font = kFont(14);
        _ShowLab.textColor = HexStringColor(@"#9C9C9C");
        _ShowLab.adjustsFontSizeToFitWidth = YES;
        [self.contentView addSubview:_ShowLab];
        
        _RightLab = [[UILabel alloc]init];
        _RightLab.font = kFont(16);
        _RightLab.textColor = HexStringColor(@"#3C3C3C");
        _RightLab.textAlignment = 1;
        _RightLab.layer.borderWidth = 1;
        _RightLab.layer.cornerRadius = 5;
        _RightLab.layer.borderColor = HexStringColor(@"#EAEAEA").CGColor;
        [self.contentView addSubview:_RightLab];
        
        _LeftStateImage = [[UIImageView alloc]init];
        [self.contentView addSubview:_LeftStateImage];
        
        UIView *lineLab = [[UIView alloc]init];
        lineLab.frame = CGRectMake(16, 87, LL_ScreenWidth-32, 1);
        lineLab.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
        [self.contentView addSubview:lineLab];

        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _NameLab.textColor = HexStringColor(@"#FFFFFF");
            _ShowLab.textColor = HexStringColor(@"#707070");
            _RightLab.textColor = HexStringColor(@"#FFFFFF");
            _RightLab.layer.borderColor = HexStringColor(@"#5A5A5A").CGColor;
            lineLab.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.LeftStateImage.frame = CGRectMake(16, 31, 24, 24);
    
    self.NameLab.frame = CGRectMake(56, 16, LL_ScreenWidth-166, 25);
    
    self.ShowLab.frame = CGRectMake(56, 51, LL_ScreenWidth-166, 20);
    
    self.RightLab.frame = CGRectMake(LL_ScreenWidth-104, 25, 88, 36);
    
}

- (void)setCellTypeStr:(NSString *)CellTypeStr{
    _CellTypeStr = CellTypeStr;
    
    if ([CellTypeStr isEqualToString:@"WX"]) {
        self.NameLab.text = Localized(@"绑定微信账号", nil);
        if (![[UserModel sharedUserModel].wx isEqualToString:@"0"]) {
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_OK"];
            self.ShowLab.text = Localized(@"已绑定微信账号", nil);
            self.RightLab.text = Localized(@"更换绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#6C6C6C");
        }else{
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_NoBind"];
            self.ShowLab.text = Localized(@"未绑定微信账号", nil);
            self.RightLab.text = Localized(@"立即绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#3C3C3C");
        }
    }else if ([CellTypeStr isEqualToString:@"QQ"]) {
        self.NameLab.text = Localized(@"绑定QQ账号", nil);
        if (![[UserModel sharedUserModel].qq isEqualToString:@"0"]) {
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_OK"];
            self.ShowLab.text = Localized(@"已绑定QQ账号", nil);
            self.RightLab.text = Localized(@"更换绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#6C6C6C");
        }else{
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_NoBind"];
            self.ShowLab.text = Localized(@"未绑定QQ账号", nil);
            self.RightLab.text = Localized(@"立即绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#3C3C3C");
        }
    }else if ([CellTypeStr isEqualToString:@"Phone"]) {
        self.NameLab.text = Localized(@"绑定手机", nil);
        if (![[UserModel sharedUserModel].mobile isEqualToString:@"0"]) {
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_OK"];
            NSString * MStr = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].mobile];
            NSString * DianStr = @"**************************";
            if (MStr.length>6) {
                NSString *string=[NSString stringWithFormat:@"%@%@%@",[MStr substringWithRange:NSMakeRange(0,2)],[DianStr substringWithRange:NSMakeRange(0,MStr.length-4)],[MStr substringWithRange:NSMakeRange(MStr.length-2,2)]];
                self.ShowLab.text = string;
            }else{
                self.ShowLab.text = MStr;
            }
            self.RightLab.text = Localized(@"更换绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#6C6C6C");
        }else{
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_NoBind"];
            self.ShowLab.text = Localized(@"未绑定手机号", nil);
            self.RightLab.text = Localized(@"立即绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#3C3C3C");
        }
    }else if ([CellTypeStr isEqualToString:@"FB"]) {
        self.NameLab.text = Localized(@"绑定Facebook账号", nil);
        if (![[UserModel sharedUserModel].facebook isEqualToString:@"0"]) {
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_OK"];
            self.ShowLab.text = Localized(@"已绑定Facebook账号", nil);
            self.RightLab.text = Localized(@"更换绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#6C6C6C");
        }else{
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_NoBind"];
            self.ShowLab.text = Localized(@"未绑定Facebook账号", nil);
            self.RightLab.text = Localized(@"立即绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#3C3C3C");
        }
    }else if ([CellTypeStr isEqualToString:@"Apple"]) {
        self.NameLab.text = Localized(@"绑定Apple账号", nil);
        if (![[UserModel sharedUserModel].apple isEqualToString:@"0"]) {
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_OK"];
            self.ShowLab.text = Localized(@"已绑定Apple账号", nil);
            self.RightLab.text = Localized(@"更换绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#6C6C6C");
        }else{
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_NoBind"];
            self.ShowLab.text = Localized(@"未绑定Apple账号", nil);
            self.RightLab.text = Localized(@"立即绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#3C3C3C");
        }
    }else if ([CellTypeStr isEqualToString:@"MM"]) {
        self.NameLab.text = Localized(@"设置密码", nil);
        if (![[UserModel sharedUserModel].mobile isEqualToString:@"0"]) {
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_OK"];
            self.ShowLab.text = Localized(@"已设置密码", nil);
            self.RightLab.text = Localized(@"修改密码", nil);
            self.RightLab.textColor = HexStringColor(@"#6C6C6C");
        }else{
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_NoBind"];
            self.ShowLab.text = [NSString stringWithFormat:@"%@",[UserModel sharedUserModel].mobile];
            self.RightLab.text = Localized(@"设置密码", nil);
            self.RightLab.textColor = HexStringColor(@"#3C3C3C");
        }
    }else if ([CellTypeStr isEqualToString:@"Email"]) {
        self.NameLab.text = Localized(@"绑定Email账号", nil);
        if (![[UserModel sharedUserModel].qq isEqualToString:@"0"]) {
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_OK"];
            self.ShowLab.text = Localized(@"已绑定Email账号", nil);
            self.RightLab.text = Localized(@"更换绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#6C6C6C");
        }else{
            self.LeftStateImage.image = [UIImage imageNamed:@"Security_icon_NoBind"];
            self.ShowLab.text = Localized(@"未绑定Email账号", nil);
            self.RightLab.text = Localized(@"立即绑定", nil);
            self.RightLab.textColor = HexStringColor(@"#3C3C3C");
        }
    }else {
        
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _RightLab.textColor = HexStringColor(@"#FFFFFF");
    }
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
