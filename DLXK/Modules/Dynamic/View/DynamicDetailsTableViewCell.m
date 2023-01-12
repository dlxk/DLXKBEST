//
//  DynamicDetailsTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/10.
//

#import "DynamicDetailsTableViewCell.h"
#import "UILabel+YBAttributeTextTapAction.h"
#import "UserInformationViewController.h"
#import "NSString+ANTransform.h"
@implementation DynamicDetailsTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _avatarImageView = [[UIImageView alloc]init];
        [self.contentView addSubview:_avatarImageView];
        _avatarImageView.userInteractionEnabled = YES;
        UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickHeadImg)];
        [_avatarImageView addGestureRecognizer:Otap];
        
        _lvImageView = [[UIImageView alloc]init];
        [self.contentView addSubview:_lvImageView];
        
        _nicknameLabel = [[UILabel alloc]init];
        _nicknameLabel.font = kFont(16);
        _nicknameLabel.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_nicknameLabel];
        
        _timeLabel = [[UILabel alloc]init];
        _timeLabel.font = kFont(12);
        _timeLabel.textColor = HexStringColor(@"#999999");
        [self.contentView addSubview:_timeLabel];
        
        _ZDBtn = [[UIButton alloc]init];
        [_ZDBtn setImage:[UIImage imageNamed:@"Dynamic_icon_CellWDZ"] forState:UIControlStateNormal];
        [_ZDBtn setImage:[UIImage imageNamed:@"Dynamic_icon_CellDZ"] forState:UIControlStateSelected];
        [self.ZDBtn setTitleColor:HexStringColor(@"#FF6473") forState:UIControlStateNormal];
        self.ZDBtn.titleLabel.font = kFont(13);
        [self.contentView addSubview:_ZDBtn];
        [_ZDBtn addTarget:self action:@selector(ClickDZ) forControlEvents:UIControlEventTouchUpInside];
        
        _commentButton = [[UIButton alloc]init];
        [_commentButton setImage:[UIImage imageNamed:@"BookDetails_icon_HFPL"] forState:UIControlStateNormal];
        [self.contentView addSubview:_commentButton];
        [_commentButton addTarget:self action:@selector(ClickXPL) forControlEvents:UIControlEventTouchUpInside];
        
        _contentLabel = [[UILabel alloc]init];
        _contentLabel.font = kFont(16);
        _contentLabel.textColor = HexStringColor(@"#212121");
        _contentLabel.numberOfLines = 0;
        [self.contentView addSubview:_contentLabel];

        _ReplyBgView = [[UIView alloc]init];
        _ReplyBgView.backgroundColor = HexStringColor(@"#F5F5F5");
        _ReplyBgView.layer.cornerRadius = 8;
        _ReplyBgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_ReplyBgView];
        
        _CelllineView = [[UIView alloc]init];
        _CelllineView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
        [self.contentView addSubview:_CelllineView];
        
        [self.avatarImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(18);
            make.left.equalTo(self.contentView).offset(18);
            make.width.equalTo(40);
            make.height.equalTo(40);
        }];

        [self.nicknameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(18);
            make.left.equalTo(self.contentView).offset(72);
            make.height.equalTo(22);
        }];
        
        [self.lvImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.nicknameLabel);
            make.left.equalTo(self.nicknameLabel.mas_right).offset(6);
            make.width.equalTo(28);
            make.height.equalTo(12);
        }];
        
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(48);
            make.left.equalTo(self.contentView).offset(72);
            make.height.equalTo(17);
        }];
        
        [self.commentButton mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(27);
            make.right.equalTo(self.contentView).offset(-16);
            make.width.equalTo(22);
            make.height.equalTo(22);
        }];
        
        [self.ZDBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(27);
            make.right.equalTo(self.contentView).offset(-46);
            make.height.equalTo(22);
        }];
        
        [self.contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(79).priority(200);
            make.left.equalTo(self.contentView).offset(72);
            make.width.equalTo(LL_ScreenWidth-90);
        }];
        
        [self.ReplyBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentLabel.mas_bottom).offset(14).priority(200);
            make.left.equalTo(self.contentView).offset(72);
            make.width.equalTo(LL_ScreenWidth-90);
            make.bottom.equalTo(self.contentView).offset(-19);
            make.height.equalTo(0);
        }];

        [self.CelllineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ReplyBgView.mas_bottom).offset(18);
            make.bottom.equalTo(self.contentView);
            make.left.equalTo(self.contentView);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(1);
        }];


        self.avatarImageView.mas_key = @"avatarImageView";
        self.ZDBtn.mas_key = @"ZDBtn";
        self.commentButton.mas_key = @"commentButton";
        self.contentLabel.mas_key = @"contentLabel";
        self.ReplyBgView.mas_key = @"ReplyBgView";
        self.CelllineView.mas_key = @"CelllineView";
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _nicknameLabel.textColor = HexStringColor(@"#FFFFFF");
            _timeLabel.textColor = HexStringColor(@"#4D4D4D");
            _contentLabel.textColor = HexStringColor(@"#FFFFFF");
            _ReplyBgView.backgroundColor = HexStringColor(@"#282828");
            _CelllineView.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    self.contentLabel.preferredMaxLayoutWidth = LL_ScreenWidth-140;
}

- (void)setModel:(FlowReplyModel *)model{
    _model = model;
    
    if (model.isliked == 1) {
        self.ZDBtn.selected = YES;
    }else{
        self.ZDBtn.selected = NO;
    }
    if ([model.likes intValue]==0) {
        [self.ZDBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
        [self.ZDBtn setTitle:nil forState:UIControlStateNormal];
    }else{
        [self.ZDBtn setTitleColor:HexStringColor(@"#FF6473") forState:UIControlStateNormal];
        [self.ZDBtn setTitle:[NSString stringWithFormat:@"%@",model.likes] forState:UIControlStateNormal];
    }
    
    NSDictionary * MUD = model.uinfo;
    [_avatarImageView loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",MUD[@"avatar"]] placeHolder:nil];
    NSArray *MUDKArr = [MUD allKeys];
    if ([MUDKArr containsObject:@"headdress"]) {
//        [self.GJImgView loadImageWithUrl:_model.author.headdress placeHolder:nil];
    }else{
//        self.GJImgView.image = nil;
    }
    _nicknameLabel.text = [NSString stringWithFormat:@"%@",MUD[@"nick"]];

//    [_lvImageView setImage:_model.author.DJImg];
    
    _timeLabel.text = [model.addtime getYYYYMMDDStrFromTimeStamp];
    
    NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 7;
    
    NSMutableAttributedString *Catt = [[NSMutableAttributedString alloc]initWithString:model.content];
    [Catt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, model.content.length)];
    _contentLabel.attributedText = Catt;
    
    if (model.rlist.count>0) {
        for (UIView *view in self.ReplyBgView.subviews) {
            [view removeFromSuperview];
        }
        
        
        CGFloat AllH = 0;
        CGFloat ALLTop = 0;
        for (int i = 0; i<model.rlist.count; i++) {
            FlowReplyModel * RMD = model.rlist[i];
            NSDictionary * UDic = RMD.uinfo;
            NSString * FStr = [NSString stringWithFormat:@"%@:%@",UDic[@"nick"],RMD.content];
            NSString * FNickStr = [NSString stringWithFormat:@"%@",UDic[@"nick"]];
            
            NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:FStr];
            [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(0,FNickStr.length)];
            [Fatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0, FStr.length)];
            [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, FStr.length)];
            
            UILabel * PLLab = [[UILabel alloc]init];
            PLLab.numberOfLines = 0;
            PLLab.font = kFont(14);
            PLLab.textColor = HexStringColor(@"#5C5C5C");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                PLLab.textColor = HexStringColor(@"#848484");
            }
            PLLab.attributedText = Fatt;
            PLLab.userInteractionEnabled = YES;
            [self.ReplyBgView addSubview:PLLab];
            CGFloat PH = [FStr getAttributedStringHeightFromWidth:screenWidth - 120 fontSize:14 maxRow:0 lineSpacing:7];
            
            [PLLab yb_removeAttributeTapActions];
            
            [PLLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                centerVc.userId = [NSString stringWithFormat:@"%@",UDic[@"uid"]];
                [self.viewController.navigationController pushViewController:centerVc animated:YES];
            }];

            if (model.rlist.count>1) {
                if (i == 0) {
                    AllH = 14 + PH;
                    ALLTop = 14 + PH + 4;
                    [PLLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                        make.top.equalTo(self.ReplyBgView).offset(14).priority(200);
                        make.left.equalTo(self.ReplyBgView).offset(14);
                        make.width.equalTo(LL_ScreenWidth-120);
                    }];
                }else if (i == model.rlist.count-1) {
                    AllH = AllH + PH +14;
                    [PLLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                        make.top.equalTo(self.ReplyBgView).offset(ALLTop).priority(200);
                        make.left.equalTo(self.ReplyBgView).offset(14);
                        make.width.equalTo(LL_ScreenWidth-120);
                    }];
                    ALLTop = ALLTop + PH + 14;
                    [self.ReplyBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                        make.top.equalTo(self.contentLabel.mas_bottom).offset(14).priority(200);
                        make.left.equalTo(self.contentView).offset(72);
                        make.width.equalTo(LL_ScreenWidth-90);
                        make.bottom.equalTo(self.contentView).offset(-19);
                        make.height.equalTo(ALLTop);
                    }];
                }else {
                    AllH = AllH + PH + 4;
                    [PLLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                        make.top.equalTo(self.ReplyBgView).offset(ALLTop).priority(200);
                        make.left.equalTo(self.ReplyBgView).offset(14);
                        make.width.equalTo(LL_ScreenWidth-120);
                    }];
                    ALLTop = ALLTop + PH + 4;
                }
            }else{
                [PLLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.ReplyBgView).offset(14).priority(200);
                    make.left.equalTo(self.ReplyBgView).offset(14);
                    make.width.equalTo(LL_ScreenWidth-120);
                }];
                
                [self.ReplyBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.contentLabel.mas_bottom).offset(14).priority(200);
                    make.left.equalTo(self.contentView).offset(72);
                    make.width.equalTo(LL_ScreenWidth-90);
                    make.bottom.equalTo(self.contentView).offset(-19);
                    make.height.equalTo(PH+28);
                }];
            }
        }
    }else{
        [self.ReplyBgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentLabel.mas_bottom).offset(0).priority(200);
            make.left.equalTo(self.contentView).offset(72);
            make.width.equalTo(LL_ScreenWidth-90);
            make.bottom.equalTo(self.contentView).offset(-19);
            make.height.equalTo(0);
        }];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)ClickHeadImg{
    NSDictionary * MUD = _model.uinfo;
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",MUD[@"_id"]];
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}

- (void)ClickXPL{
    if (_clickDelBlock) {
        _clickDelBlock();
    }
}

- (void)ClickDZ{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:_model.rid forKey:@"id"];
    if (self.ZDBtn.selected) {
        [params setObject:@"1" forKey:@"op"];
    } else {
        [params setObject:@"2" forKey:@"op"];
    }
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools DynamicFlowReplylikedWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = json;
        if (model.success) {
            if (self.ZDBtn.selected) {
                self.model.isliked = 0;
                self.model.likes = [NSString stringWithFormat:@"%zd", self.model.likes.integerValue - 1];
            } else {
               self.model.isliked = 1;
                self.model.likes = [NSString stringWithFormat:@"%zd", self.model.likes.integerValue + 1];
            }
            [self setModel:self.model];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
    }];
}
@end
