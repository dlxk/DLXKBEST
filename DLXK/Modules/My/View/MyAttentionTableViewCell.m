//
//  MyAttentionTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/6/29.
//

#import "MyAttentionTableViewCell.h"

@implementation MyAttentionTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    _avatarImageView.layer.masksToBounds = YES;
    _avatarImageView.layer.cornerRadius = 22.f;
    
    _relationButton.layer.masksToBounds = YES;
    _relationButton.layer.cornerRadius = 13;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.nickLabel.textColor = HexStringColor(@"#FFFFFF");
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setModel:(OtherUserModel *)model {
    _model = model;
    
    [_avatarImageView loadAvatarImageWithUrl:_model.avatar placeHolder:nil];
    _nickLabel.text = _model.nick;
    
    if (_model._id.integerValue == [UserModel sharedUserModel].uid.integerValue) {
        _relationButton.hidden = YES;
    } else {
        _relationButton.hidden = NO;
    }
    
//    if ([_TitleType isEqualToString:@"UserListTypeMyFans"]&&_model.isfollow == 1) {//粉丝不能点击
//        _relationButton.userInteractionEnabled = YES;
//    } else {
//        _relationButton.userInteractionEnabled = NO;
//    }
    
    if ([_TitleType isEqualToString:@"UserListTypeMyFollow"] || [_TitleType isEqualToString:@"UserListTypeUserFollow"]) { // 关注列表
        if (_model.isfollow == 1) { // 我关注了他
            [_relationButton setImage:[UIImage imageNamed:@"gzlb_icon_ygz"] forState:UIControlStateNormal];
            [_relationButton setTitle:[NSString stringWithFormat:@" 已%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_relationButton setTitleColor:UIColorFromRGB(0xACD39A) forState:UIControlStateNormal];
            _relationButton.layer.borderWidth = 1;
            _relationButton.layer.borderColor = UIColorFromRGB(0xACD39A).CGColor;
            [_relationButton setBackgroundImage:[UIImage new] forState:UIControlStateNormal];
            
//            [_relationButton setImage:[UIImage imageNamed:@"gzlb_icon_hxgz"] forState:UIControlStateNormal];
//            [_relationButton setTitle:[NSString stringWithFormat:@" 互相%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
//            [_relationButton setTitleColor:UIColorFromRGB(0x5493EF) forState:UIControlStateNormal];
//            _relationButton.layer.borderWidth = 1;
//            _relationButton.layer.borderColor = UIColorFromRGB(0x5493EF).CGColor;
//            [_relationButton setBackgroundImage:[UIImage new] forState:UIControlStateNormal];
        } else if (_model.isfollow == 2) { // 相互关注
            [_relationButton setImage:[UIImage imageNamed:@"gzlb_icon_hxgz"] forState:UIControlStateNormal];
            [_relationButton setTitle:[NSString stringWithFormat:@" 互相%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_relationButton setTitleColor:UIColorFromRGB(0x5493EF) forState:UIControlStateNormal];
            _relationButton.layer.borderWidth = 1;
            _relationButton.layer.borderColor = UIColorFromRGB(0x5493EF).CGColor;
            [_relationButton setBackgroundImage:[UIImage new] forState:UIControlStateNormal];
        } else { // 未关注
            [_relationButton setImage:[UIImage new] forState:UIControlStateNormal];
            [_relationButton setTitle:[NSString stringWithFormat:@"+ %@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_relationButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            _relationButton.layer.borderWidth = 0.01;
            [_relationButton setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFF9393),UIColorFromRGB(0xFF5C5C)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(56, 24)] forState:UIControlStateNormal];
            
//            [_relationButton setImage:[UIImage imageNamed:@"gzlb_icon_ygz"] forState:UIControlStateNormal];
//            [_relationButton setTitle:[NSString stringWithFormat:@" 已%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
//            [_relationButton setTitleColor:UIColorFromRGB(0xACD39A) forState:UIControlStateNormal];
//            _relationButton.layer.borderWidth = 1;
//            _relationButton.layer.borderColor = UIColorFromRGB(0xACD39A).CGColor;
//            [_relationButton setBackgroundImage:[UIImage new] forState:UIControlStateNormal];
        }
    } else { // 粉丝列表
        if (_model.isfollow == 1) { // 我关注了他
            [_relationButton setImage:[UIImage imageNamed:@"gzlb_icon_hxgz"] forState:UIControlStateNormal];
            [_relationButton setTitle:[NSString stringWithFormat:@" 互相%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_relationButton setTitleColor:UIColorFromRGB(0x5493EF) forState:UIControlStateNormal];
            _relationButton.layer.borderWidth = 1;
            _relationButton.layer.borderColor = UIColorFromRGB(0x5493EF).CGColor;
            [_relationButton setBackgroundImage:[UIImage new] forState:UIControlStateNormal];
        } else if (_model.isfollow == 2) { // 相互关注
            [_relationButton setImage:[UIImage imageNamed:@"gzlb_icon_hxgz"] forState:UIControlStateNormal];
            [_relationButton setTitle:[NSString stringWithFormat:@" 互相%@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_relationButton setTitleColor:UIColorFromRGB(0x5493EF) forState:UIControlStateNormal];
            _relationButton.layer.borderWidth = 1;
            _relationButton.layer.borderColor = UIColorFromRGB(0x5493EF).CGColor;
            [_relationButton setBackgroundImage:[UIImage new] forState:UIControlStateNormal];
        } else { // 待关注
            [_relationButton setImage:[UIImage new] forState:UIControlStateNormal];
            [_relationButton setTitle:[NSString stringWithFormat:@"+ %@", NSLocalizedStringForKey(@"followTitle", nil)] forState:UIControlStateNormal];
            [_relationButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            _relationButton.layer.borderWidth = 0.01;
            [_relationButton setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFF9393),UIColorFromRGB(0xFF5C5C)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(56, 24)] forState:UIControlStateNormal];
        }
    }
}


- (IBAction)ClickRightBtn:(UIButton *)sender {
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    {
        if (_model.isfollow == 0) {
            [HttpTools addAttentionWithParams:@{@"_id":_model._id} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.viewController.view];
                BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
                if (model.success) {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"已%@", NSLocalizedStringForKey(@"followTitle", nil)] toView:self.viewController.view];
                    
                    if (self.updateListBlock) {
                        self.updateListBlock();
                    }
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
                    
                    if (self.updateListBlock) {
                        self.updateListBlock();
                    }
                } else {
                    [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.viewController.view];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
            }];
        }
    }
}

@end
