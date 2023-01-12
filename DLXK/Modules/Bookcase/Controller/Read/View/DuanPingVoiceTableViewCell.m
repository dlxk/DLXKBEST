//
//  DuanPingVoiceTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/4/21.
//

#import "DuanPingVoiceTableViewCell.h"
#import "DPAudioRecorder.h"
#import "DPAudioPlayer.h"
#import "CommentListModel.h"
#import "UserInformationViewController.h"
#import <Photos/Photos.h>
#import "TZImageManager.h"
#import <MobileCoreServices/MobileCoreServices.h>
#import "FLAnimatedImage.h"
#import "UIImage+GIF.h"
#import <SDWebImage/UIView+WebCache.h>
@implementation DuanPingVoiceTableViewCell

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
        
        _BFView = [[UIView alloc]init];
        [self.contentView addSubview:_BFView];
        
        _BFImgV = [[UIImageView alloc]init];
        [self.contentView addSubview:_BFImgV];
        
        _BFGIFImgV = [[UIImageView alloc]init];
        [self.contentView addSubview:_BFGIFImgV];
        
        _BFSCLab = [[UILabel alloc]init];
        _BFSCLab.font = kFont(16);
        _BFSCLab.textAlignment = 2;
        [self.contentView addSubview:_BFSCLab];
        
        _BFBtn = [[UIButton alloc]init];
        [_BFBtn addTarget:self action:@selector(ClickBF) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_BFBtn];
        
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
        
        dispatch_async(dispatch_get_main_queue(), ^{
            
            CAGradientLayer *gl = [CAGradientLayer layer];
            gl.frame = CGRectMake(0,0,144,35);
            gl.startPoint = CGPointMake(0, 0.5);
            gl.endPoint = CGPointMake(1, 0.5);
            gl.colors = @[(__bridge id)HexStringColor(@"#FF5B5B").CGColor,(__bridge id)HexStringColor(@"#F2A3A3").CGColor];
            gl.locations = @[@(0),@(1.0f)];
            [self.BFView.layer addSublayer:gl];
            self.BFView.layer.cornerRadius = 17.5;
            self.BFView.layer.masksToBounds = YES;
            
        });
        
        _BFSCLab.textColor = HexStringColor(@"#FFFFFF");
        self.BFImgV.image = [UIImage imageNamed:@"DuanPing_icon_PLLBCellBF"];
        [_ClickAvatarBtn addTarget:self action:@selector(ClickTX) forControlEvents:UIControlEventTouchUpInside];
        [_DZBtn addTarget:self action:@selector(ClickDZ) forControlEvents:UIControlEventTouchUpInside];
        [_CKGDBtn addTarget:self action:@selector(ClickCKGD) forControlEvents:UIControlEventTouchUpInside];
        [_JBBtn addTarget:self action:@selector(ClickJB) forControlEvents:UIControlEventTouchUpInside];
        [_CKGDBtn setImage:[UIImage imageNamed:@"DuanPing_icon_PLLBCKGD"] forState:UIControlStateNormal];
        [_CKGDBtn setTitleColor:HexStringColor(@"#5194EF") forState:UIControlStateNormal];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#252727");
            [_JBBtn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLLBCellMore_night"] forState:UIControlStateNormal];//hui
            [self.DZBtn setTitleColor:HexStringColor(@"#4A4A4A") forState:UIControlStateNormal];
            _UserNameLab.textColor = HexStringColor(@"#909393");
            _TimeLab.textColor = HexStringColor(@"#4A4A4A");
        }else{
            self.contentView.backgroundColor = [UIColor whiteColor];
            [_JBBtn setBackgroundImage:[UIImage imageNamed:@"DuanPing_icon_PLLBCellMore"] forState:UIControlStateNormal];//hei
            _UserNameLab.textColor = HexStringColor(@"#333333");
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
    
    [self.GJImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.AvatarImgV);
        make.width.equalTo(106.0*40.0/54.0);
        make.height.equalTo(106.0*40.0/54.0);
    }];
    
    [self.UserNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.AvatarImgV).offset(9);
        make.left.equalTo(self.AvatarImgV.mas_right).offset(10);
        make.height.equalTo(22);
    }];
    
    [self.ClickAvatarBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.AvatarImgV);
        make.left.equalTo(self.AvatarImgV);
        make.width.equalTo(200);
        make.height.equalTo(40);
    }];
    
    [self.JBBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.AvatarImgV);
        make.right.equalTo(self.contentView).offset(-21);
        make.width.equalTo(20);
        make.height.equalTo(20);
    }];
    
    [self.BFBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.BFView);
        make.left.equalTo(self.BFView);
        make.right.equalTo(self.BFView);
        make.height.equalTo(self.BFView);
    }];
    
    [self.BFSCLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.BFView);
        make.left.equalTo(self.BFView);
        make.right.equalTo(self.BFView).offset(-14);
        make.height.equalTo(self.BFView);
    }];
    
    [self.DZBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.equalTo(20);
        make.right.equalTo(self.contentView).offset(-21);
        make.centerY.equalTo(self.TimeLab);
    }];
    
    [self.BFView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(49);
        make.left.equalTo(self.contentView).offset(72);
        make.width.equalTo(144);
        make.height.equalTo(35);
    }];
    
    [self.BFImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.BFView);
        make.left.equalTo(self.BFView).offset(16);
        make.width.equalTo(24);
        make.height.equalTo(24);
    }];
        
    [self.BFGIFImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.BFView);
        make.left.equalTo(self.BFView).offset(4);
        make.width.equalTo(48);
        make.height.equalTo(48);
    }];
    
}
//"_id" = 63;
//author =             {
//    "_id" = 70694;
//    avatar = "https://avatar.dlxk.com/9e/1b/bd/9e1bbda89da498952d805127d8e1651c.jpg";
//    blv = "";
//    lv = LV2;
//    nick = lmflmflmflmf;
//    qd = 0;
//    type = 0;
//    vip = 4;
//};
//content = "https://brief.dlxk.com/2e/4e/4e/2e4e4ef2f511426626cefb1b3e2fc1d1.mp3";
//img = "";
//isliked = 0;
//len = 4;
//likecount = 0;
//replycount = 0;
//type = voice;
//updated = "\U6628\U5929 14:55";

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
        if ([YuanShujuDic[@"replycount"] intValue] > 0) {//显示打开
            self.CKGDBtn.hidden = NO;
            [_CKGDBtn setTitle:[NSString stringWithFormat:@"查看 %@ 条回复",YuanShujuDic[@"replycount"]] forState:UIControlStateNormal];
            [self.CKGDBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.TimeLab.mas_bottom).offset(8);
                make.left.equalTo(self.contentView).offset(72);
                make.height.equalTo(16);
            }];
            [self.TimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(89);
                make.left.equalTo(self.contentView).offset(72);
                make.right.equalTo(self.contentView).offset(46);
                make.height.equalTo(17);
                make.bottom.equalTo(self.contentView).offset(-24);
            }];
        }else{
            self.CKGDBtn.hidden = YES;
            [self.CKGDBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.height.equalTo(0);
            }];
            [self.TimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(89);
                make.left.equalTo(self.contentView).offset(72);
                make.right.equalTo(self.contentView).offset(46);
                make.height.equalTo(17);
                make.bottom.equalTo(self.contentView).offset(-4);
            }];
        }
    }else{//已经展开
        self.CKGDBtn.hidden = YES;
        [self.CKGDBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(0);
        }];
        [self.TimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(89);
            make.left.equalTo(self.contentView).offset(72);
            make.right.equalTo(self.contentView).offset(46);
            make.height.equalTo(17);
            make.bottom.equalTo(self.contentView).offset(-4);
        }];
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        AVURLAsset* audioAsset = [AVURLAsset URLAssetWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",YuanShujuDic[@"content"]]] options:nil];
        CMTime audioDuration = audioAsset.duration;
        float audioDurationSeconds = CMTimeGetSeconds(audioDuration);
        self.BFSCLab.text = [NSString stringWithFormat:@"%.1f\"",audioDurationSeconds];
    });
    
    
    [_DZBtn setImage:[UIImage imageNamed:@"BookDetails_icon_WDZ"] forState:UIControlStateNormal];
    [_DZBtn setImage:[UIImage imageNamed:@"BookDetails_icon_DZ"] forState:UIControlStateSelected];
    
    _DZBtn.selected = ([YuanShujuDic[@"isliked"] intValue] == 1);
    [_DZBtn setTitle:[NSString stringWithFormat:@"%@ ",YuanShujuDic[@"likecount"]] forState:UIControlStateNormal];
    
    _TimeLab.text = [NSString stringWithFormat:@"%@",YuanShujuDic[@"updated"]];
    

    
    
}

- (void)ClickTX{
    
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(VoiceCellClickBtnType:WithCellDic:)]) {
        [self.delegate VoiceCellClickBtnType:@"DJTX" WithCellDic:self.TaskDic];
    }
}

- (void)ClickBF{
    [[DPAudioPlayer sharedInstance] startPlayWithURL:[NSString stringWithFormat:@"%@",_TaskDic[@"YuanShujuDic"][@"content"]]];
    dispatch_async(dispatch_get_main_queue(), ^{
        self.BFGIFImgV.hidden = NO;
        self.BFImgV.hidden = YES;
        NSString *filePath = [[NSBundle mainBundle] pathForResource:@"DuanPingLuYinBai" ofType:@"gif"];
        NSData *imageData = [NSData dataWithContentsOfFile:filePath];
        self.BFGIFImgV.image = [UIImage sd_animatedGIFWithData:imageData];
    });
    [DPAudioPlayer sharedInstance].playComplete = ^{
        NSLog(@"播放完成");
        self.BFGIFImgV.image = nil;
        self.BFGIFImgV.hidden = YES;
        self.BFImgV.hidden = NO;
    };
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
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
    }];
}

- (void)ClickCKGD{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(VoiceCellClickBtnType:WithCellDic:)]) {
        [self.delegate VoiceCellClickBtnType:@"CKGD" WithCellDic:self.TaskDic];
    }
}

- (void)ClickJB{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(VoiceCellClickBtnType:WithCellDic:)]) {
        [self.delegate VoiceCellClickBtnType:@"JB" WithCellDic:self.TaskDic];
    }
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
