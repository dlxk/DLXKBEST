//
//  MyAttentionListTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/6/27.
//

#import "MyAttentionListTableViewCell.h"
#import "UserInformationViewController.h"
@implementation MyAttentionListTableViewCell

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
        
        _RightHuiFenBtn = [[UIButton alloc]init];
        _RightHuiFenBtn.titleLabel.font = kFont(12);
        _RightHuiFenBtn.layer.cornerRadius = 12.5;
        _RightHuiFenBtn.layer.masksToBounds = YES;
        [_RightHuiFenBtn addTarget:self action:@selector(ClickRightBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_RightHuiFenBtn];
        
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
    
    self.RightHuiFenBtn.frame = CGRectMake(LL_ScreenWidth-18-64, 11+9.5, 64, 25);
}

- (void)setModel:(OtherUserModel *)model {
    _model = model;
    
    [_UserHeadImgView loadAvatarImageWithUrl:_model.avatar placeHolder:nil];
    
    _LeftTopLab.text = _model.nick;
    
    _LeftBottomLab.text = [[NSString stringWithFormat:@"%@",_model.addtime] getShowStrFromTimeStamp];
    if ([[NSString stringWithFormat:@"%@",_model.vip] isEqualToString:@"0"]) {
        self.VipImgView.hidden = YES;
        _LeftTopLab.textColor = HexStringColor(@"#212121");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
        }
    }else{
        _LeftTopLab.textColor = HexStringColor(@"#FF544C");
        self.VipImgView.hidden = NO;
        self.VipImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",_model.vip]];
    }
    
    if (_model._id.integerValue == [UserModel sharedUserModel].uid.integerValue) {
        _RightHuiFenBtn.hidden = YES;
    } else {
        _RightHuiFenBtn.hidden = NO;
    }
    
    if ([_TitleType isEqualToString:@"UserListTypeMyFollow"] || [_TitleType isEqualToString:@"UserListTypeUserFollow"]) { // 关注列表
        if (_model.isfollow == 1) { // 我关注了他
            [_RightHuiFenBtn setTitle:[NSString stringWithFormat:@"已%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
            _RightHuiFenBtn.backgroundColor = HexStringColor(@"#F4F4F4");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
                _RightHuiFenBtn.backgroundColor = HexStringColor(@"#282828");
            }
        } else if (_model.isfollow == 2) { // 相互关注
            [_RightHuiFenBtn setTitle:[NSString stringWithFormat:@"互相%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
            _RightHuiFenBtn.backgroundColor = HexStringColor(@"#F4F4F4");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
                _RightHuiFenBtn.backgroundColor = HexStringColor(@"#282828");
            }
        } else { // 未关注
            [_RightHuiFenBtn setTitle:[NSString stringWithFormat:@"%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_RightHuiFenBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            _RightHuiFenBtn.backgroundColor = HexStringColor(@"#FF544C");
        }
    } else { // 粉丝列表
        if (_model.isfollow == 1) { // 我关注了他
            [_RightHuiFenBtn setTitle:[NSString stringWithFormat:@"互相%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
            _RightHuiFenBtn.backgroundColor = HexStringColor(@"#F4F4F4");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
                _RightHuiFenBtn.backgroundColor = HexStringColor(@"#282828");
            }
        } else if (_model.isfollow == 2) { // 相互关注
            [_RightHuiFenBtn setTitle:[NSString stringWithFormat:@"互相%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
            _RightHuiFenBtn.backgroundColor = HexStringColor(@"#F4F4F4");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [_RightHuiFenBtn setTitleColor:HexStringColor(@"#7C7C7C") forState:UIControlStateNormal];
                _RightHuiFenBtn.backgroundColor = HexStringColor(@"#282828");
            }
        } else { // 待关注
            [_RightHuiFenBtn setTitle:Localized(@"回粉", nil) forState:UIControlStateNormal];
            [_RightHuiFenBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            _RightHuiFenBtn.backgroundColor = HexStringColor(@"#FF544C");
        }
    }
}

- (void)ClickRightBtn:(UIButton *)Btn{
    if (_model.isfollow == 0) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
        [HttpTools addAttentionWithParams:@{@"_id":_model._id} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.viewController.view];
            BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
            if (model.success) {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"已%@", NSLocalizedStringForKey(@"followTitle", nil)] toView:self.viewController.view];
                
                self.model.isfollow = 2;
                [self setModel:self.model];
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.viewController.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
        }];
    } else {
        [HttpTools cancelAttentionWithParams:@{@"_id":_model._id} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.viewController.view];
            BaseModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:@"已取消" toView:self.viewController.view];

                self.model.isfollow = 0;
                [self setModel:self.model];
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.viewController.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
        }];
    }
}

- (void)ClickHeadImg{
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = _model.uid;
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
