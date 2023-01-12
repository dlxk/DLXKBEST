//
//  NewFocusOnBoTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/1.
//

#import "NewFocusOnBoTableViewCell.h"
#import "UserInformationViewController.h"
@implementation NewFocusOnBoTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _UserHeadImgView = [[UIImageView alloc]init];
        _UserHeadImgView.layer.cornerRadius = 22;
        _UserHeadImgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_UserHeadImgView];
        
        _LeftCellClickBtn = [[UIButton alloc]init];
        [_LeftCellClickBtn addTarget:self action:@selector(ClickHeadImg) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_LeftCellClickBtn];
        
        _LeftTopLab = [[UILabel alloc]init];
        _LeftTopLab.font = kFont(16);
        _LeftTopLab.textColor = HexStringColor(@"#333333");
        [self.contentView addSubview:_LeftTopLab];
        
        [self.LeftTopLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(11);
            make.left.equalTo(self.contentView).offset(70);
            make.height.equalTo(22);
        }];
        
        _VipImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:_VipImgView];
        
        [self.VipImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.LeftTopLab);
            make.left.equalTo(self.LeftTopLab.right).offset(6);
            make.width.equalTo(16);
            make.height.equalTo(16);
        }];
        
        _LeftBottomLab = [[UILabel alloc]init];
        _LeftBottomLab.font = kFont(14);
        _LeftBottomLab.textColor = HexStringColor(@"#9A9A9A");
        [self.contentView addSubview:_LeftBottomLab];
        
        _RightGuanZhuBtn= [[UIButton alloc]init];
        _RightGuanZhuBtn.titleLabel.font = kFont(12);
        _RightGuanZhuBtn.layer.cornerRadius = 12.5;
        _RightGuanZhuBtn.layer.borderWidth = 1;
        _RightGuanZhuBtn.layer.masksToBounds = YES;
        [self.contentView addSubview:_RightGuanZhuBtn];
        
        _RightCloseBtn= [[UIButton alloc]init];
        [_RightCloseBtn setImage:[UIImage imageNamed:@"Message_icon_TJGZClose"] forState:UIControlStateNormal];
        [self.contentView addSubview:_RightCloseBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
            _LeftBottomLab.textColor = HexStringColor(@"#4D4D4D");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.UserHeadImgView.frame = CGRectMake(18, 11, 44, 44);
    
    self.LeftCellClickBtn.frame = CGRectMake(0, 0, 66, 66);
    
    self.LeftBottomLab.frame = CGRectMake(70, 11+24, LL_ScreenWidth-164, 20);
    
    self.RightGuanZhuBtn.frame = CGRectMake(LL_ScreenWidth-40-64, 11+9.5, 64, 25);
    
    self.RightCloseBtn.frame = CGRectMake(LL_ScreenWidth-28-12, 19, 28, 28);
}

- (void)setTaskDic:(NSDictionary *)TaskDic{
    _TaskDic = TaskDic;
    
    [_UserHeadImgView loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",TaskDic[@"avatar"]] placeHolder:nil];
    
    if ([[NSString stringWithFormat:@"%@",TaskDic[@"vip"]] isEqualToString:@"0"]) {
        self.VipImgView.hidden = YES;
        _LeftTopLab.textColor = HexStringColor(@"#212121");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {;
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
        }
    }else{
        _LeftTopLab.textColor = HexStringColor(@"#FF544C");
        self.VipImgView.hidden = NO;
        self.VipImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",TaskDic[@"vip"]]];
    }
    _LeftTopLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"nick"]];
    
    _LeftBottomLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"sign"]];
    
    if ([TaskDic[@"Flow"] isEqualToString:@"-1"]) {
        [_RightGuanZhuBtn setTitle:Localized(@"关注", nil) forState:UIControlStateNormal];
        [_RightGuanZhuBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _RightGuanZhuBtn.backgroundColor = HexStringColor(@"#FF544C");
        _RightGuanZhuBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    }else if ([TaskDic[@"Flow"] isEqualToString:@"0"]) {
        [_RightGuanZhuBtn setTitle:Localized(@"已关注", nil) forState:UIControlStateNormal];
        [_RightGuanZhuBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
        _RightGuanZhuBtn.layer.borderColor = HexStringColor(@"#F4F4F4").CGColor;
        _RightGuanZhuBtn.backgroundColor = HexStringColor(@"#F4F4F4");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {;
            [_RightGuanZhuBtn setTitleColor:HexStringColor(@"#989898") forState:UIControlStateNormal];
            _RightGuanZhuBtn.layer.borderColor = HexStringColor(@"#3A3A3A").CGColor;
            _RightGuanZhuBtn.backgroundColor = HexStringColor(@"#3A3A3A");
        }
    }else{
        [_RightGuanZhuBtn setTitle:Localized(@"已互关", nil) forState:UIControlStateNormal];
        [_RightGuanZhuBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
        _RightGuanZhuBtn.layer.borderColor = HexStringColor(@"#F4F4F4").CGColor;
        _RightGuanZhuBtn.backgroundColor = HexStringColor(@"#F4F4F4");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {;
            [_RightGuanZhuBtn setTitleColor:HexStringColor(@"#989898") forState:UIControlStateNormal];
            _RightGuanZhuBtn.layer.borderColor = HexStringColor(@"#3A3A3A").CGColor;
            _RightGuanZhuBtn.backgroundColor = HexStringColor(@"#3A3A3A");
        }
    }
    
}

- (void)ClickHeadImg{
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",_TaskDic[@"_id"]];
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
