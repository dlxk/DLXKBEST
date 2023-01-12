//
//  DuanPingSonTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/4/21.
//

#import "DuanPingSonTableViewCell.h"
#import "CommentListModel.h"
#import "UserInformationViewController.h"
#import "UILabel+YBAttributeTextTapAction.h"

@implementation DuanPingSonTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _AvatarImgV = [[UIImageView alloc]init];
        _AvatarImgV.layer.cornerRadius = 10;
        _AvatarImgV.layer.masksToBounds = YES;
        [self.contentView addSubview:_AvatarImgV];
        
        _UserNameLab = [[UILabel alloc]init];
        _UserNameLab.font = BoldFont(16);
        [self.contentView addSubview:_UserNameLab];
        
        _ClickAvatarBtn = [[UIButton alloc]init];
        [self.contentView addSubview:_ClickAvatarBtn];
        
        _ContentLab = [[UILabel alloc]init];
        _ContentLab.font = kFont(16);
        self.ContentLab.userInteractionEnabled = YES;
        [self.contentView addSubview:_ContentLab];
        
        _TimeLab = [[UILabel alloc]init];
        _TimeLab.font = kFont(12);
        [self.contentView addSubview:_TimeLab];
        
        _DZBtn = [[UIButton alloc]init];
        _DZBtn.titleLabel.font = kFont(12);
        [self.contentView addSubview:_DZBtn];
        
        _CKGDBtn = [[UIButton alloc]init];
        _CKGDBtn.titleLabel.font = BoldFont(14);
        [self.contentView addSubview:_CKGDBtn];
        
        [_ClickAvatarBtn addTarget:self action:@selector(ClickTX) forControlEvents:UIControlEventTouchUpInside];
        [_DZBtn addTarget:self action:@selector(ClickDZ) forControlEvents:UIControlEventTouchUpInside];
        [_CKGDBtn addTarget:self action:@selector(ClickCKGD) forControlEvents:UIControlEventTouchUpInside];
        [_CKGDBtn setTitleColor:HexStringColor(@"#5194EF") forState:UIControlStateNormal];
        [_CKGDBtn setImage:[UIImage imageNamed:@"DuanPing_icon_PLLBCKGD"] forState:UIControlStateNormal];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#252727");
            [self.DZBtn setTitleColor:HexStringColor(@"#4A4A4A") forState:UIControlStateNormal];
            _UserNameLab.textColor = HexStringColor(@"#909393");
            _ContentLab.textColor = HexStringColor(@"#909393");
            _TimeLab.textColor = HexStringColor(@"#4A4A4A");
        }else{
            self.contentView.backgroundColor = [UIColor whiteColor];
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
        make.left.equalTo(self.contentView).offset(72);
        make.width.equalTo(20);
        make.height.equalTo(20);
    }];
    
    
    [self.UserNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.AvatarImgV).offset(2);
        make.left.equalTo(self.AvatarImgV.mas_right).offset(8);
        make.height.equalTo(16);
    }];
    
    [self.ClickAvatarBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(10);
        make.left.equalTo(self.contentView).offset(72);
        make.width.equalTo(200);
        make.height.equalTo(20);
    }];
    
    [self.TimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.ContentLab.mas_bottom).offset(11);
        make.left.equalTo(self.contentView).offset(72);
        make.right.equalTo(self.contentView).offset(46);
        make.height.equalTo(12);
    }];
    
    [self.DZBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.equalTo(20);
        make.right.equalTo(self.contentView).offset(-21);
        make.centerY.equalTo(self.TimeLab);
    }];
    
    
}
//{
//"_id" = 45;
//content = "\U02c3\U1dc4\U0323\U0323\U0325\U2313\U02c2\U1dc5\U0323\U0323\U0325";
//isliked = 0;
//likecount = 0;
//rid = 0;
//rnick = "";
//ruid = "";
//uinfo =             {
//"_id" = 70694;
//avatar = "https://avatar.dlxk.com/9e/1b/bd/9e1bbda89da498952d805127d8e1651c.jpg";
//lv = LV2;
//nick = lmflmflmflmf;
//sign = "";
//vip = 4;
//};
//updated = "4\U670822\U65e5 19:18";
- (void)setTaskDic:(NSDictionary *)TaskDic{
    _TaskDic = TaskDic;
    
    AuthorModel *model = [AuthorModel mj_objectWithKeyValues:_TaskDic[@"uinfo"]];
    
    [_AvatarImgV loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",model.avatar] placeHolder:nil];
    _UserNameLab.text = model.nick;

    if ([model.vip isEqualToString:@"0"]) {
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _UserNameLab.textColor = HexStringColor(@"#909393");
        }else{
            _UserNameLab.textColor = HexStringColor(@"#333333");
        }
    }else{
        _UserNameLab.textColor = HexStringColor(@"#FF544C");
    }

    if (self.WZNum == [self.FatherDic[@"OpenNumber"] intValue]) {//需要判断要不要显示最后更多
        if ([self.FatherDic[@"YuanShujuDic"][@"replycount"] intValue] > self.WZNum) {
            self.CKGDBtn.hidden = NO;
            [_CKGDBtn setTitle:[NSString stringWithFormat:@"查看 %ld 条回复",[self.FatherDic[@"YuanShujuDic"][@"replycount"] intValue]-self.WZNum] forState:UIControlStateNormal];
            [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.TimeLab.mas_bottom).offset(8);
                make.left.equalTo(self.contentView).offset(72);
                make.height.equalTo(16);
            }];
            [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(42);
                make.left.equalTo(self.contentView).offset(72);
                make.right.equalTo(self.contentView).offset(-21);
                make.bottom.equalTo(self.contentView).offset(-45);
            }];
        }else{
            self.CKGDBtn.hidden = YES;
            [self.CKGDBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.height.equalTo(0);
            }];
            [self.ContentLab mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(42);
                make.left.equalTo(self.contentView).offset(72);
                make.right.equalTo(self.contentView).offset(-21);
                make.bottom.equalTo(self.contentView).offset(-25);
            }];
        }
    }else{
        self.CKGDBtn.hidden = YES;
        [self.CKGDBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(0);
        }];
        [self.ContentLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(42);
            make.left.equalTo(self.contentView).offset(72);
            make.right.equalTo(self.contentView).offset(-21);
            make.bottom.equalTo(self.contentView).offset(-25);
        }];
    }
    
    if ([NSString stringWithFormat:@"%@",_TaskDic[@"rnick"]].length>0) {
        NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
//        paragraphStyle.lineHeightMultiple = 1.2;
        paragraphStyle.lineSpacing = 7;
        NSString * FStr = [NSString stringWithFormat:@"回复 %@ :%@",_TaskDic[@"rnick"],_TaskDic[@"content"]];
        NSString * FNickStr = [NSString stringWithFormat:@"%@",_TaskDic[@"rnick"]];
        
        NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:FStr];
        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#C3C3C3") range:NSMakeRange(3,FNickStr.length)];
        [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, FStr.length)];
        [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, FStr.length)];
        
        _ContentLab.attributedText = Fatt;
        [_ContentLab yb_removeAttributeTapActions];
        [_ContentLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
            centerVc.userId = [NSString stringWithFormat:@"%@",self.TaskDic[@"ruid"]];
            [self.viewController.navigationController pushViewController:centerVc animated:YES];
        }];
    }else{
        _ContentLab.text = [NSString stringWithFormat:@"%@",_TaskDic[@"content"]];
    }
    
    [_DZBtn setImage:[UIImage imageNamed:@"BookDetails_icon_WDZ"] forState:UIControlStateNormal];
    [_DZBtn setImage:[UIImage imageNamed:@"BookDetails_icon_DZ"] forState:UIControlStateSelected];
    
    _DZBtn.selected = ([_TaskDic[@"isliked"] intValue] == 1);
    [_DZBtn setTitle:[NSString stringWithFormat:@"%@",_TaskDic[@"likecount"]] forState:UIControlStateNormal];
    
    _TimeLab.text = [NSString stringWithFormat:@"%@",_TaskDic[@"updated"]];
}

- (void)ClickTX{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(SonCellClickBtnType:WithCellDic:)]) {
        [self.delegate SonCellClickBtnType:@"DJTX" WithCellDic:self.TaskDic];
    }
}

- (void)ClickDZ{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:[NSString stringWithFormat:@"%@",_TaskDic[@"_id"]] forKey:@"_id"];
    if (_DZBtn.selected == YES) {
        [params setObject:@"1" forKey:@"op"];
    }else{
        [params setObject:@"2" forKey:@"op"];
    }
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools PostBriefReplyLikedWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
        if (model.success) {
            if (self.DZBtn.selected == YES) {
                self.DZBtn.selected = NO;
                [self.DZBtn setTitle:[NSString stringWithFormat:@"%d ",[self.TaskDic[@"likecount"] intValue]-1] forState:UIControlStateNormal];
            }else{
                self.DZBtn.selected = YES;
                [self.DZBtn setTitle:[NSString stringWithFormat:@"%d ",[self.TaskDic[@"likecount"] intValue]+1] forState:UIControlStateNormal];
            }
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
    }];
}

- (void)ClickCKGD{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(SonCellClickBtnType:WithCellDic:)]) {
        [self.delegate SonCellClickBtnType:self.CellTypeStr WithCellDic:self.FatherDic];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
