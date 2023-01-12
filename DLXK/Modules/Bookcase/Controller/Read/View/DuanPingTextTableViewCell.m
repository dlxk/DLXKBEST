//
//  DuanPingTextTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/4/21.
//

#import "DuanPingTextTableViewCell.h"
#import "CommentListModel.h"

@implementation DuanPingTextTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _AvatarImgV = [[UIImageView alloc]init];
        _AvatarImgV.layer.cornerRadius = 20;
        _AvatarImgV.layer.masksToBounds = YES;
        [self.contentView addSubview:_AvatarImgV];
        
        _GJImgV = [[UIImageView alloc]init];
        [self.contentView addSubview:_GJImgV];
        
        _UserNameLab = [[UILabel alloc]init];
        _UserNameLab.font = BoldFont(16);
        [self.contentView addSubview:_UserNameLab];
        
        _UserVipImgV = [[UIImageView alloc]init];
        [self.contentView addSubview:_UserVipImgV];
        
        _UserHZImg = [[UIImageView alloc]init];
        [self.contentView addSubview:_UserHZImg];
        
        _UserISQDImg = [[UIImageView alloc]init];
        [self.contentView addSubview:_UserISQDImg];
        
        _UserLvImg = [[UIImageView alloc]init];
        [self.contentView addSubview:_UserLvImg];
        
        _UserISZZImg = [[UIImageView alloc]init];
        [self.contentView addSubview:_UserISZZImg];
        
        _ClickAvatarBtn = [[UIButton alloc]init];
        [self.contentView addSubview:_ClickAvatarBtn];

        _JBBtn = [[UIButton alloc]init];
        [self.contentView addSubview:_JBBtn];
        
        _ContentLab = [[UILabel alloc]init];
        _ContentLab.font = kFont(16);
        [self.contentView addSubview:_ContentLab];
        
        _giftImageView = [[UIImageView alloc]init];
        [self.contentView addSubview:_giftImageView];
        
        _TimeLab = [[UILabel alloc]init];
        _TimeLab.font = kFont(12);
        [self.contentView addSubview:_TimeLab];
        
        _DZBtn = [[UIButton alloc]init];
        _DZBtn.titleLabel.font = kFont(12);
        [self.contentView addSubview:_DZBtn];
        self.DZBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
        
        _CKGDBtn = [[UIButton alloc]init];
        _CKGDBtn.titleLabel.font = BoldFont(14);
        [self.contentView addSubview:_CKGDBtn];
        
        [_ClickAvatarBtn addTarget:self action:@selector(ClickTX) forControlEvents:UIControlEventTouchUpInside];
        [_DZBtn addTarget:self action:@selector(ClickDZ) forControlEvents:UIControlEventTouchUpInside];
        [_CKGDBtn addTarget:self action:@selector(ClickCKGD) forControlEvents:UIControlEventTouchUpInside];
        [_JBBtn addTarget:self action:@selector(ClickJB) forControlEvents:UIControlEventTouchUpInside];
        [_CKGDBtn setTitleColor:HexStringColor(@"#5194EF") forState:UIControlStateNormal];
        [_CKGDBtn setImage:[UIImage imageNamed:@"DuanPing_icon_PLLBCKGD"] forState:UIControlStateNormal];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#252727");
            [_JBBtn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLLBCellMore_night"] forState:UIControlStateNormal];//hui
            [self.DZBtn setTitleColor:HexStringColor(@"#4A4A4A") forState:UIControlStateNormal];
            _UserNameLab.textColor = HexStringColor(@"#909393");
            _ContentLab.textColor = HexStringColor(@"#909393");
            _TimeLab.textColor = HexStringColor(@"#4A4A4A");
        }else{
            self.contentView.backgroundColor = [UIColor whiteColor];
            [_JBBtn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLLBCellMore"] forState:UIControlStateNormal];//hei
            _UserNameLab.textColor = HexStringColor(@"#333333");
            _ContentLab.textColor = HexStringColor(@"#333333");
            _TimeLab.textColor = HexStringColor(@"#D4D4D4");
            [_DZBtn setTitleColor:HexStringColor(@"#D4D4D4") forState:UIControlStateNormal];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    [self.AvatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(10);
        make.left.equalTo(self.contentView).offset(22);
        make.width.equalTo(40);
        make.height.equalTo(40);
    }];
    
    [self.GJImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.AvatarImgV);
        make.width.equalTo(106.0*40.0/54.0);
        make.height.equalTo(106.0*40.0/54.0);
    }];
    
    [self.UserNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.AvatarImgV).offset(9);
        make.left.equalTo(self.AvatarImgV.mas_right).offset(10);
        make.height.equalTo(22);
    }];
    
    [self.ClickAvatarBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.AvatarImgV);
        make.left.equalTo(self.AvatarImgV);
        make.width.equalTo(200);
        make.height.equalTo(40);
    }];
    
//    [self.UserVipImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.UserNameLab.mas_right).offset(10);
//        make.centerY.equalTo(self.UserNameLab);
//    }];
//
//    [self.UserHZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.UserVipImgV.mas_right).offset(4);
//        make.centerY.equalTo(self.UserNameLab);
//    }];
//
//    [self.UserISQDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.UserHZImg.mas_right).offset(4);
//        make.centerY.equalTo(self.UserNameLab);
//    }];
//
//    [self.UserLvImg mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.UserISQDImg.mas_right).offset(4);
//        make.centerY.equalTo(self.UserNameLab);
//    }];
//
//    [self.UserISZZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.UserLvImg.mas_right).offset(4);
//        make.centerY.equalTo(self.UserNameLab);
//    }];
    
    [self.JBBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.AvatarImgV);
        make.right.equalTo(self.contentView).offset(-21);
        make.width.equalTo(20);
        make.height.equalTo(20);
    }];
    
    [self.TimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.ContentLab.mas_bottom).offset(4);
        make.left.equalTo(self.contentView).offset(72);
        make.right.equalTo(self.contentView).offset(46);
        make.height.equalTo(17);
    }];
    
    [self.DZBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.height.equalTo(20);
        make.right.equalTo(self.contentView).offset(-21);
        make.centerY.equalTo(self.TimeLab);
    }];
}

//        NSDictionary * NewDic = @{@"YuanShujuDic":YuanShujuDic,
//                                  @"IsOpen":@"No",
//                                  @"OpenNumber":@"0",
//                                  @"OpenPage":@"1",
//                                  @"HasMoreOpen":@"No",
//        };

- (void)setTaskDic:(NSDictionary *)TaskDic{
    _TaskDic = TaskDic;
    
    NSDictionary * YuanShujuDic = _TaskDic[@"YuanShujuDic"];
    
    AuthorModel *model = [AuthorModel mj_objectWithKeyValues:YuanShujuDic[@"author"]];
    
    [_AvatarImgV loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",model.avatar] placeHolder:nil];
    if (model.headdress.length>0) {
        [self.GJImgV loadImageWithUrl:model.headdress placeHolder:nil];
    }else{
        self.GJImgV.image = nil;
    }
    _UserNameLab.text = model.nick;

    if ([model.vip isEqualToString:@"0"]) {
        self.UserVipImgV.hidden = YES;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _UserNameLab.textColor = HexStringColor(@"#909393");
        }else{
            _UserNameLab.textColor = HexStringColor(@"#333333");
        }
        [self.UserVipImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.UserNameLab.mas_right).offset(4);
            make.centerY.equalTo(self.UserNameLab);
            make.width.equalTo(0);
        }];
    }else{
        [self.UserVipImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.UserNameLab.mas_right).offset(8);
            make.centerY.equalTo(self.UserNameLab);
        }];
        _UserNameLab.textColor = HexStringColor(@"#FF544C");
        self.UserVipImgV.hidden = NO;
        self.UserVipImgV.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",model.vip]];
    }
    
    [self.UserHZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.UserVipImgV.mas_right).offset(4);
        make.centerY.equalTo(self.UserNameLab);
    }];
    
    [self.UserISQDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.UserHZImg.mas_right).offset(4);
        make.centerY.equalTo(self.UserNameLab);
    }];
    
    [self.UserLvImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.UserISQDImg.mas_right).offset(4);
        make.centerY.equalTo(self.UserNameLab);
    }];
    
    [self.UserISZZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.UserLvImg.mas_right).offset(4);
        make.centerY.equalTo(self.UserNameLab);
    }];
    
    if (model.blv >= 1) {//显示徽章
        if (model.qd >= 1) {//显示粉丝
            if (model.type == 1) {//显示作者
                self.UserHZImg.image = model.HZImg;
                self.UserISQDImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserLvImg.image = model.DJImg;
                self.UserISZZImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
            }else{
                self.UserHZImg.image = model.HZImg;
                self.UserISQDImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserLvImg.image = model.DJImg;
                self.UserISZZImg.image = nil;
            }
            [self.UserLvImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.UserISQDImg.mas_right).offset(4);
                make.centerY.equalTo(self.UserNameLab);
                make.width.equalTo(37);
                make.height.equalTo(16);
            }];
        }else{//不显示粉丝
            if (model.type == 1) {//显示作者
                self.UserHZImg.image = model.HZImg;
                self.UserISQDImg.image = model.DJImg;
                self.UserLvImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
                self.UserISZZImg.image = nil;
            }else{
                self.UserHZImg.image = model.HZImg;
                self.UserISQDImg.image = model.DJImg;
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }
            [self.UserISQDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.UserHZImg.mas_right).offset(4);
                make.centerY.equalTo(self.UserNameLab);
                make.width.equalTo(37);
                make.height.equalTo(16);
            }];
        }
    }else{
        if (model.qd >= 1) {//显示粉丝
            if (model.type == 1) {//显示作者
                self.UserHZImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserISQDImg.image = model.DJImg;
                self.UserLvImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
                self.UserISZZImg.image = nil;
            }else{
                self.UserHZImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserISQDImg.image = model.DJImg;
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }
            [self.UserISQDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.UserHZImg.mas_right).offset(4);
                make.centerY.equalTo(self.UserNameLab);
                make.width.equalTo(37);
                make.height.equalTo(16);
            }];
        }else{//不显示粉丝
            if (model.type == 1) {//显示作者
                self.UserHZImg.image = model.DJImg;
                self.UserISQDImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }else{
                self.UserHZImg.image = model.DJImg;
                self.UserISQDImg.image = nil;
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }
            [self.UserHZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.UserVipImgV.mas_right).offset(4);
                make.centerY.equalTo(self.UserNameLab);
                make.width.equalTo(37);
                make.height.equalTo(16);
            }];
        }
    }
    
    if ([[NSString stringWithFormat:@"%@",_TaskDic[@"IsOpen"]] isEqualToString:@"No"]) {//未打开
        if ([[NSString stringWithFormat:@"%@",YuanShujuDic[@"type"]] isEqualToString:@"normal"]) {
            self.giftImageView.hidden = YES;
            [self.giftImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.width.equalTo(0);
                make.height.equalTo(0);
            }];
            if ([YuanShujuDic[@"replycount"] intValue] > 0) {//显示打开
                self.CKGDBtn.hidden = NO;
                [_CKGDBtn setTitle:[NSString stringWithFormat:@"查看 %@ 条回复",YuanShujuDic[@"replycount"]] forState:UIControlStateNormal];
                [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.ContentLab.mas_bottom).offset(25);
                    make.left.equalTo(self.contentView).offset(72);
                    make.height.equalTo(20);
                }];
                [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.contentView).offset(49);
                    make.left.equalTo(self.contentView).offset(72);
                    make.right.equalTo(self.contentView).offset(-21);
                    make.bottom.equalTo(self.contentView).offset(-45);
                }];
            }else{
                self.CKGDBtn.hidden = YES;
                [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.height.equalTo(0);
                }];
                [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.contentView).offset(49);
                    make.left.equalTo(self.contentView).offset(72);
                    make.right.equalTo(self.contentView).offset(-21);
                    make.bottom.equalTo(self.contentView).offset(-25);
                }];
            }
        }else{
            self.giftImageView.hidden = NO;
            if ([YuanShujuDic[@"replycount"] intValue] > 0) {
                [self.giftImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.contentView).offset(50);
                    make.left.equalTo(self.ContentLab.mas_right).offset(4);
                    make.width.equalTo(48);
                    make.height.equalTo(48);
                    make.bottom.equalTo(self.contentView).offset(-45);
                }];
                self.CKGDBtn.hidden = NO;
                [_CKGDBtn setTitle:[NSString stringWithFormat:@"查看 %@ 条回复",YuanShujuDic[@"replycount"]] forState:UIControlStateNormal];
                [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.ContentLab.mas_bottom).offset(25);
                    make.left.equalTo(self.contentView).offset(72);
                    make.height.equalTo(20);
                }];
                [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.contentView).offset(72);
                    make.height.equalTo(22);
                    make.bottom.equalTo(self.contentView).offset(-45);
                }];
            }else{
                [self.giftImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.contentView).offset(50);
                    make.left.equalTo(self.ContentLab.mas_right).offset(4);
                    make.width.equalTo(48);
                    make.height.equalTo(48);
                    make.bottom.equalTo(self.contentView).offset(-25);
                }];
                self.CKGDBtn.hidden = YES;
                [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.height.equalTo(0);
                }];
                [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.bottom.equalTo(self.contentView).offset(-25);
                    make.left.equalTo(self.contentView).offset(72);
                    make.height.equalTo(22);
                }];
            }
            [_giftImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",YuanShujuDic[@"img"]] placeHolder:nil];
        }
    }else{//已经展开
        if ([[NSString stringWithFormat:@"%@",YuanShujuDic[@"type"]] isEqualToString:@"normal"]) {
            self.giftImageView.hidden = YES;
            [self.giftImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.height.equalTo(0);
            }];
            self.CKGDBtn.hidden = YES;
            [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.height.equalTo(0);
            }];
            [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(49);
                make.left.equalTo(self.contentView).offset(72);
                make.right.equalTo(self.contentView).offset(-21);
                make.bottom.equalTo(self.contentView).offset(-25);
            }];
        }else{
            self.giftImageView.hidden = NO;
            [self.giftImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(50);
                make.left.equalTo(self.ContentLab.mas_right).offset(4);
                make.width.equalTo(48);
                make.height.equalTo(48);
                make.bottom.equalTo(self.contentView).offset(-25);
            }];
            [_giftImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",YuanShujuDic[@"img"]] placeHolder:nil];
            self.CKGDBtn.hidden = YES;
            [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.height.equalTo(0);
            }];
            [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.contentView).offset(-25);
                make.left.equalTo(self.contentView).offset(72);
                make.height.equalTo(22);
            }];
        }
    }
    
    
    _ContentLab.text = [NSString stringWithFormat:@"%@",YuanShujuDic[@"content"]];
    
    [_DZBtn setImage:[UIImage imageNamed:@"BookDetails_icon_WDZ"] forState:UIControlStateNormal];
    [_DZBtn setImage:[UIImage imageNamed:@"BookDetails_icon_DZ"] forState:UIControlStateSelected];
    
    _DZBtn.selected = ([YuanShujuDic[@"isliked"] intValue] == 1);
    [_DZBtn setTitle:[NSString stringWithFormat:@"%@ ",YuanShujuDic[@"likecount"]] forState:UIControlStateNormal];
    
    _TimeLab.text = [NSString stringWithFormat:@"%@",YuanShujuDic[@"updated"]];
}

- (void)ClickDZ{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:[NSString stringWithFormat:@"%@",_TaskDic[@"YuanShujuDic"][@"_id"]] forKey:@"_id"];
    if (_DZBtn.selected == YES) {
        [params setObject:@"1" forKey:@"op"];
    }else{
        [params setObject:@"2" forKey:@"op"];
    }
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools PostBriefLikedWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
        if (model.success) {
            if (self.DZBtn.selected == YES) {
                self.DZBtn.selected = NO;
                [self.DZBtn setTitle:[NSString stringWithFormat:@"%d ",[self.TaskDic[@"YuanShujuDic"][@"likecount"] intValue]-1] forState:UIControlStateNormal];
            }else{
                self.DZBtn.selected = YES;
                [self.DZBtn setTitle:[NSString stringWithFormat:@"%d ",[self.TaskDic[@"YuanShujuDic"][@"likecount"] intValue]+1] forState:UIControlStateNormal];
            }
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
    }];
}

- (void)ClickTX{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(CellClickBtnType:WithCellDic:)]) {
        [self.delegate CellClickBtnType:@"DJTX" WithCellDic:self.TaskDic];
    }
}

- (void)ClickCKGD{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(CellClickBtnType:WithCellDic:)]) {
        [self.delegate CellClickBtnType:@"CKGD" WithCellDic:self.TaskDic];
    }
}

- (void)ClickJB{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(CellClickBtnType:WithCellDic:)]) {
        [self.delegate CellClickBtnType:@"JB" WithCellDic:self.TaskDic];
    }
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
