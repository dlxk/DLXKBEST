//
//  BlockManagementTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import "BlockManagementTableViewCell.h"

@implementation BlockManagementTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
    
        self.CoverImageV = [[UIImageView alloc] init];
        self.CoverImageV.layer.cornerRadius = 22;
        self.CoverImageV.layer.masksToBounds = YES;
        [self.contentView addSubview:self.CoverImageV];

        self.BookNameL = [[UILabel alloc] init];
        self.BookNameL.textColor = HexStringColor(@"#222222");
        self.BookNameL.font = BoldFont(15);
        [self.contentView addSubview:self.BookNameL];

        self.RightZDGMBtn = [[UIButton alloc] init];
        [self.RightZDGMBtn setTitle:Localized(@"解除屏蔽", nil) forState:UIControlStateNormal];
        [self.RightZDGMBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        self.RightZDGMBtn.titleLabel.font = kFont(14);

        self.RightZDGMBtn.layer.borderColor = [UIColor colorWithRed:255/255.0 green:100/255.0 blue:100/255.0 alpha:1.0].CGColor;
        self.RightZDGMBtn.layer.borderWidth = 1;
        self.RightZDGMBtn.layer.cornerRadius = 16;
        [self.RightZDGMBtn addTarget:self action:@selector(ClickZDGM) forControlEvents:UIControlEventTouchUpInside];
        self.RightZDGMBtn.selected = YES;
        [self.contentView addSubview:self.RightZDGMBtn];
        
        UIView *lineLab = [[UIView alloc]init];
        lineLab.frame = CGRectMake(16, 80, LL_ScreenWidth-32, 1);
        lineLab.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
        [self.contentView addSubview:lineLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
            lineLab.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];

    self.CoverImageV.frame = CGRectMake(16, 18, 44, 44);
    
    self.BookNameL.frame = CGRectMake(78, 28, LL_ScreenWidth-178, 25);
    
    self.RightZDGMBtn.frame = CGRectMake(LL_ScreenWidth-100, 24, 84, 32);
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setModel:(OtherUserModel *)model {
    _model = model;
    
    [_CoverImageV loadAvatarImageWithUrl:_model.avatar placeHolder:nil];
    _BookNameL.text = _model.nick;
}

- (void)ClickZDGM{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools DynamicFlowRemoveblacklistWithParams:@{@"did":[NSString stringWithFormat:@"%@",self.model._id]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:nil];
            if (self.updateListBlock) {
                self.updateListBlock();
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
    }];
}

@end
