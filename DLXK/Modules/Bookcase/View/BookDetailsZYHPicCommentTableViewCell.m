//
//  BookDetailsZYHPicCommentTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/6/2.
//

#import "BookDetailsZYHPicCommentTableViewCell.h"
#import "UserInformationViewController.h"
#import "CommentDetailsViewController.h"
#import "UILabel+YBAttributeTextTapAction.h"
@interface BookDetailsZYHPicCommentTableViewCell()

@property (weak, nonatomic) IBOutlet UIImageView *avatarImageView;
@property (weak, nonatomic) IBOutlet UILabel *nicknameLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *NickNameLabLeft;

@property (weak, nonatomic) IBOutlet UIImageView *DingImgView;
@property (weak, nonatomic) IBOutlet UIImageView *JHImgView;

@property (weak, nonatomic) IBOutlet UILabel *ZJMLab;

@property (weak, nonatomic) IBOutlet UILabel *timeLabel;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *contentLabTop;

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *ReplyBgViewHeight;
@property (weak, nonatomic) IBOutlet UIView *ReplyBgView;
@property (weak, nonatomic) IBOutlet UILabel *FReplyLab;
@property (weak, nonatomic) IBOutlet UILabel *TwoReplyLab;
@property (weak, nonatomic) IBOutlet UILabel *ThreeReplyLab;
@property (weak, nonatomic) IBOutlet UIButton *CKPLXQBtn;

@property (weak, nonatomic) IBOutlet UILabel *contentLabel;

@property (weak, nonatomic) IBOutlet UIButton *supportButton;
@property (weak, nonatomic) IBOutlet UIButton *commentButton;

- (IBAction)clickAvatar:(UIButton *)sender;
- (IBAction)clickLike:(UIButton *)sender;

@property (weak, nonatomic) IBOutlet UIView *GLView;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *GLViewHeight;
@property (weak, nonatomic) IBOutlet UIButton *ZDBtn;
@property (weak, nonatomic) IBOutlet UIButton *JJBtn;
@property (weak, nonatomic) IBOutlet UIButton *CCBtn;

@property (weak, nonatomic) IBOutlet UIImageView *GJImgView;

@property (weak, nonatomic) IBOutlet UIImageView *ShowPicImgView;

@property (weak, nonatomic) IBOutlet UIImageView *VIPImgView;

@property (nonatomic, strong) UIImageView *UserHZImg;
@property (nonatomic, strong) UIImageView *UserISQDImg;
@property (nonatomic, strong) UIImageView *UserLvImg;
@property (nonatomic, strong) UIImageView *UserISZZImg;


@property (weak, nonatomic) IBOutlet UIView *CellBottomLineView;
@property (weak, nonatomic) IBOutlet UIButton *RightMoreBtn;

@end

@implementation BookDetailsZYHPicCommentTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    _ReplyBgView.layer.masksToBounds = YES;
    _ReplyBgView.layer.cornerRadius = 8.f;
    _ReplyBgView.backgroundColor = HexStringColor(@"#F5F5F5");
    
    //使图片在右边，文字在左边（正常情况下是文字在右边，图片在左边）
    [_CKPLXQBtn setSemanticContentAttribute:UISemanticContentAttributeForceRightToLeft];
    //设置图片和文字之间的间隙
    _CKPLXQBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 0);
    
//    UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap)];
//    [self.FReplyLab addGestureRecognizer:Otap];
//
//    UITapGestureRecognizer *Ttap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(TGItap)];
//    [self.TwoReplyLab addGestureRecognizer:Ttap];
//
//    UITapGestureRecognizer *Htap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(HGItap)];
//    [self.ThreeReplyLab addGestureRecognizer:Htap];
    self.FReplyLab.userInteractionEnabled = YES;
    self.TwoReplyLab.userInteractionEnabled = YES;
    self.ThreeReplyLab.userInteractionEnabled = YES;
    
    self.contentLabel.userInteractionEnabled = YES;
    UITapGestureRecognizer *Htap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ZKItap)];
    [self.contentLabel addGestureRecognizer:Htap];
    
    self.ShowPicImgView.userInteractionEnabled = YES;
    UITapGestureRecognizer *Ttap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(CKTPItap)];
    [self.ShowPicImgView addGestureRecognizer:Ttap];
    
    _UserHZImg = [[UIImageView alloc]init];
    [self.contentView addSubview:_UserHZImg];
    
    _UserISQDImg = [[UIImageView alloc]init];
    [self.contentView addSubview:_UserISQDImg];
    
    _UserLvImg = [[UIImageView alloc]init];
    [self.contentView addSubview:_UserLvImg];
    
    _UserISZZImg = [[UIImageView alloc]init];
    [self.contentView addSubview:_UserISZZImg];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setModel:(CommentModel *)model {
    _model = model;
    
    if (!_model) return;
    [_avatarImageView loadAvatarImageWithUrl:_model.author.avatar placeHolder:nil];
    if (_model.author.headdress.length>0) {
        [self.GJImgView loadImageWithUrl:_model.author.headdress placeHolder:nil];
    }else{
        self.GJImgView.image = nil;
    }
    
    [_ShowPicImgView loadImageWithUrl:_model.img placeHolder:nil];
    
    _nicknameLabel.text = _model.author.nick;
//    if (_model.author.type == 1) {
//        _nicknameLabel.textColor = HexStringColor(@"#FF544C");
//    }else{
//        _nicknameLabel.textColor = HexStringColor(@"#212121");
//    }
    if ([_model.author.vip isEqualToString:@"0"]) {
        self.VIPImgView.hidden = YES;
        _nicknameLabel.textColor = HexStringColor(@"#212121");
        [self.UserHZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLabel.mas_right).offset(4);
            make.centerY.equalTo(self.nicknameLabel);
        }];
    }else{
        _nicknameLabel.textColor = HexStringColor(@"#FF544C");
        self.VIPImgView.hidden = NO;
        self.VIPImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",_model.author.vip]];
        [self.UserHZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLabel.mas_right).offset(4+16+4);
            make.centerY.equalTo(self.nicknameLabel);
        }];
    }
    
    [self.UserISQDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.UserHZImg.mas_right).offset(4);
        make.centerY.equalTo(self.nicknameLabel);
    }];
    
    [self.UserLvImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.UserISQDImg.mas_right).offset(4);
        make.centerY.equalTo(self.nicknameLabel);
    }];
    
    [self.UserISZZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.UserLvImg.mas_right).offset(4);
        make.centerY.equalTo(self.nicknameLabel);
    }];
    _ReplyBgView.hidden = NO;

    if ([_GLViewOpen isEqualToString:@"Yes"]) {
        _GLView.hidden = NO;
        _GLViewHeight.constant = 32;
        
        self.ZDBtn.layer.borderWidth = 0.5;
        self.ZDBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        self.ZDBtn.layer.cornerRadius = 10;
        self.ZDBtn.layer.masksToBounds = YES;
        
        self.JJBtn.layer.borderWidth = 0.5;
        self.JJBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        self.JJBtn.layer.cornerRadius = 10;
        self.JJBtn.layer.masksToBounds = YES;
        
        self.CCBtn.layer.borderWidth = 0.5;
        self.CCBtn.layer.borderColor = HexStringColor(@"#A7D094").CGColor;
        self.CCBtn.layer.cornerRadius = 10;
        self.CCBtn.layer.masksToBounds = YES;
        
        if (_model.istop == 1) {
            self.ZDBtn.selected = YES;
            self.ZDBtn.layer.borderColor = HexStringColor(@"#A7D094").CGColor;
        }else{
            self.ZDBtn.selected = NO;
        }
        if (_model.isgood == 1) {
            self.JJBtn.selected = YES;
            self.JJBtn.layer.borderColor = HexStringColor(@"#A7D094").CGColor;
        }else{
            [self.JJBtn setTitle:[NSString stringWithFormat:@"加精华[今日剩余次数%@]",self.jnumStr] forState:UIControlStateNormal];
            self.JJBtn.selected = NO;
        }
    }else{
        _GLView.hidden = YES;
        _GLViewHeight.constant = 0;
    }
    
    if (_model.author.blv >= 1) {//显示徽章
        if (_model.author.qd == 1) {//显示fans
            if (_model.author.type == 1) {
                self.UserHZImg.image = _model.author.HZImg;
                self.UserISQDImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserLvImg.image = _model.author.DJImg;
                self.UserISZZImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
            }else{
                self.UserHZImg.image = _model.author.HZImg;
                self.UserISQDImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserLvImg.image = _model.author.DJImg;
                self.UserISZZImg.image = nil;
            }
            [self.UserLvImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.UserISQDImg.mas_right).offset(4);
                make.centerY.equalTo(self.nicknameLabel);
                make.width.equalTo(37);
                make.height.equalTo(16);
            }];
        }else{
            if (_model.author.type == 1) {
                self.UserHZImg.image = _model.author.HZImg;
                self.UserISQDImg.image = _model.author.DJImg;
                self.UserLvImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
                self.UserISZZImg.image = nil;
            }else{
                self.UserHZImg.image = _model.author.HZImg;
                self.UserISQDImg.image = _model.author.DJImg;
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }
            [self.UserISQDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.UserHZImg.mas_right).offset(4);
                make.centerY.equalTo(self.nicknameLabel);
                make.width.equalTo(37);
                make.height.equalTo(16);
            }];
        }
    }else{
        if (_model.author.qd == 1) {//显示粉丝
            if (_model.author.type == 1) {//显示作者
                self.UserHZImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserISQDImg.image = _model.author.DJImg;
                self.UserLvImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
                self.UserISZZImg.image = nil;
            }else{
                self.UserHZImg.image = [UIImage imageNamed:@"User_Badge_Fans"];
                self.UserISQDImg.image = _model.author.DJImg;
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }
            [self.UserISQDImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.UserHZImg.mas_right).offset(4);
                make.centerY.equalTo(self.nicknameLabel);
                make.width.equalTo(37);
                make.height.equalTo(16);
            }];
        }else{//不显示粉丝
            if (_model.author.type == 1) {//显示作者
                self.UserHZImg.image = _model.author.DJImg;
                self.UserISQDImg.image = [UIImage imageNamed:@"PL_icon_ZZ"];
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }else{
                self.UserHZImg.image = _model.author.DJImg;
                self.UserISQDImg.image = nil;
                self.UserLvImg.image = nil;
                self.UserISZZImg.image = nil;
            }
            if ([_model.author.vip isEqualToString:@"0"]) {
                [self.UserHZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.nicknameLabel.mas_right).offset(4);
                    make.centerY.equalTo(self.nicknameLabel);
                    make.width.equalTo(37);
                    make.height.equalTo(16);
                }];
            }else{
                [self.UserHZImg mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.nicknameLabel.mas_right).offset(4+16+4);
                    make.centerY.equalTo(self.nicknameLabel);
                    make.width.equalTo(37);
                    make.height.equalTo(16);
                }];
            }
        }
    }
    
    if (_model.istop == 1) {
        if (_model.isgood == 1) {
            _NickNameLabLeft.constant = 26;
            _DingImgView.hidden = NO;
            _JHImgView.hidden = NO;
        }else{
            _NickNameLabLeft.constant = 26;
            _DingImgView.hidden = NO;
            _JHImgView.hidden = YES;
        }
    }else{
        if (_model.isgood == 1) {
            _NickNameLabLeft.constant = 8;
            _DingImgView.hidden = YES;
            _JHImgView.hidden = NO;
        }else{
            _NickNameLabLeft.constant = 8;
            _DingImgView.hidden = YES;
            _JHImgView.hidden = YES;
        }
    }
    if (_model.chaptername.length > 0) {
        _ZJMLab.text = [NSString stringWithFormat:@"%@",_model.chaptername];
        _contentLabTop.constant = 67;//62
    }else{
        _contentLabTop.constant = 67;
        _ZJMLab.text = @"";
    }
    _timeLabel.text = _model.updated;
    
    if (_model.contentH > _model.contentOpenH) {
        //文本实际高度>最大高度，需要添加后缀
        if (_model.cellISOpen == YES) {
            _contentLabel.attributedText = _model.contentCloseAttributedStr;
        }else{
            _contentLabel.attributedText = _model.contentOpenAttributedStr;
        }
    }else{
        _contentLabel.attributedText = _model.contentAttributedStr;
    }
    _contentLabel.lineBreakMode = NSLineBreakByTruncatingMiddle;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.ReplyBgView.backgroundColor = HexStringColor(@"#323232");
        self.FReplyLab.textColor = HexStringColor(@"#FFFFFF");
        self.TwoReplyLab.textColor = HexStringColor(@"#FFFFFF");
        self.ThreeReplyLab.textColor = HexStringColor(@"#FFFFFF");
        if ([_model.author.vip isEqualToString:@"0"]) {
            _nicknameLabel.textColor = HexStringColor(@"#FFFFFF");
        }else{
            _nicknameLabel.textColor = HexStringColor(@"#FF544C");
        }
        _CellBottomLineView.hidden = NO;
        _CellBottomLineView.backgroundColor = HexStringColor(@"#313131");
        [self.RightMoreBtn setImage:[UIImage imageNamed:@"PL_icon_JB_night"] forState:UIControlStateNormal];
    }else{
        self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
        self.ReplyBgView.backgroundColor = HexStringColor(@"#F5F5F5");
        self.FReplyLab.textColor = HexStringColor(@"#333333");
        self.TwoReplyLab.textColor = HexStringColor(@"#333333");
        self.ThreeReplyLab.textColor = HexStringColor(@"#333333");
        if ([_model.author.vip isEqualToString:@"0"]) {
            _nicknameLabel.textColor = HexStringColor(@"#212121");
        }else{
            _nicknameLabel.textColor = HexStringColor(@"#FF544C");
        }
        _CellBottomLineView.hidden = NO;
        _CellBottomLineView.backgroundColor = HexStringColor(@"#F4F4F4");
        [self.RightMoreBtn setImage:[UIImage imageNamed:@"PL_icon_JB"] forState:UIControlStateNormal];
    }
    if ([_model.replycount intValue] > 0) {
        [_CKPLXQBtn setTitle:[NSString stringWithFormat:Localized(@"CommentCKGTitle", nil),[_model.replycount intValue]] forState:UIControlStateNormal];

        _ReplyBgViewHeight.constant = _model.replyArrH+14+42;
        NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
//        paragraphStyle.lineHeightMultiple = 1.2;
        paragraphStyle.lineSpacing = 6;
        if (_model.reply.count >= 3) {
            NSDictionary * FD = _model.reply[0];
            NSString * FStr = [NSString stringWithFormat:@"%@：%@",FD[@"nick"],FD[@"content"]];
            NSString * FNickStr = [NSString stringWithFormat:@"%@",FD[@"nick"]];
            NSString * FFNkStr = [NSString stringWithFormat:@"%@",FD[@"fnick"]];

            NSDictionary * TD = _model.reply[1];
            NSString * TStr = [NSString stringWithFormat:@"%@：%@",TD[@"nick"],TD[@"content"]];
            NSString * TNickStr = [NSString stringWithFormat:@"%@",TD[@"nick"]];
            NSString * TFNickStr = [NSString stringWithFormat:@"%@",TD[@"fnick"]];

            NSDictionary * THD = _model.reply[2];
            NSString * THStr = [NSString stringWithFormat:@"%@：%@",THD[@"nick"],THD[@"content"]];
            NSString * THNickStr = [NSString stringWithFormat:@"%@",THD[@"nick"]];
            NSString * THFNickStr = [NSString stringWithFormat:@"%@",THD[@"fnick"]];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                FStr = [NSString stringWithFormat:@"%@：%@",FD[@"nick"],Localized(@"查看图片", nil)];
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    FStr = [NSString stringWithFormat:@"%@回复%@：%@",FD[@"nick"],FD[@"fnick"],Localized(@"查看图片", nil)];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    FStr = [NSString stringWithFormat:@"%@回复%@：%@",FD[@"nick"],FD[@"fnick"],FD[@"content"]];
                }
            }
            if ([NSString stringWithFormat:@"%@",TD[@"img"]].length >0) {
                TStr = [NSString stringWithFormat:@"%@：%@",TD[@"nick"],Localized(@"查看图片", nil)];
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    TStr = [NSString stringWithFormat:@"%@回复%@：%@",TD[@"nick"],TD[@"fnick"],Localized(@"查看图片", nil)];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    TStr = [NSString stringWithFormat:@"%@回复%@：%@",TD[@"nick"],TD[@"fnick"],TD[@"content"]];
                }
            }
            if ([NSString stringWithFormat:@"%@",THD[@"img"]].length >0) {
                THStr = [NSString stringWithFormat:@"%@：%@",THD[@"nick"],Localized(@"查看图片", nil)];
                if ([NSString stringWithFormat:@"%@",THD[@"fnick"]].length >0) {
                    THStr = [NSString stringWithFormat:@"%@回复%@：%@",THD[@"nick"],THD[@"fnick"],Localized(@"查看图片", nil)];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",THD[@"fnick"]].length >0) {
                    THStr = [NSString stringWithFormat:@"%@回复%@：%@",THD[@"nick"],THD[@"fnick"],THD[@"content"]];
                }
            }
            
            NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:FStr];
            [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(0,FNickStr.length)];
            
            NSMutableAttributedString *Tatt = [[NSMutableAttributedString alloc]initWithString:TStr];
            [Tatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(0,TNickStr.length)];
            
            NSMutableAttributedString *THatt = [[NSMutableAttributedString alloc]initWithString:THStr];
            [THatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(0,THNickStr.length)];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(FStr.length-4,4)];
            }
            if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(FNickStr.length+2,FFNkStr.length)];
            }
            
            if ([NSString stringWithFormat:@"%@",TD[@"img"]].length >0) {
                [Tatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(TStr.length-4,4)];
            }
            if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                [Tatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(TNickStr.length+2,TFNickStr.length)];
            }

            if ([NSString stringWithFormat:@"%@",THD[@"img"]].length >0) {
                [THatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(THStr.length-4,4)];
            }
            if ([NSString stringWithFormat:@"%@",THD[@"fnick"]].length >0) {
                [THatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(THNickStr.length+2,THFNickStr.length)];
            }
            
            [Fatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0, FStr.length)];
            [Tatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0, TStr.length)];
            [THatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0, THStr.length)];
            [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, FStr.length)];
            [Tatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TStr.length)];
            [THatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, THStr.length)];
            _FReplyLab.attributedText = Fatt;
            _TwoReplyLab.attributedText = Tatt;
            _ThreeReplyLab.attributedText = THatt;
            
            [_FReplyLab yb_removeAttributeTapActions];
            [_TwoReplyLab yb_removeAttributeTapActions];
            [_ThreeReplyLab yb_removeAttributeTapActions];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FNickStr.length+2,FFNkStr.length)),NSStringFromRange(NSMakeRange(FStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else if (index == 1){
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",FD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",FD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",FD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }else{
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",FD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",FD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",FD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FNickStr.length+2,FFNkStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }
                    }];
                }else{
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                        centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                        [self.viewController.navigationController pushViewController:centerVc animated:YES];
                    }];
                }
            }
            if ([NSString stringWithFormat:@"%@",TD[@"img"]].length >0) {
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length)),NSStringFromRange(NSMakeRange(TNickStr.length+2,TFNickStr.length)),NSStringFromRange(NSMakeRange(TStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else if (index == 1){
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",TD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",TD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",TD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }else{
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length)),NSStringFromRange(NSMakeRange(TStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",TD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",TD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",TD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length)),NSStringFromRange(NSMakeRange(TNickStr.length+2,TFNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }
                    }];
                }else{
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                        centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                        [self.viewController.navigationController pushViewController:centerVc animated:YES];
                    }];
                }
            }
            if ([NSString stringWithFormat:@"%@",THD[@"img"]].length >0) {
                if ([NSString stringWithFormat:@"%@",THD[@"fnick"]].length >0) {
                    [_ThreeReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,THNickStr.length)),NSStringFromRange(NSMakeRange(THNickStr.length+2,THFNickStr.length)),NSStringFromRange(NSMakeRange(THStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",THD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else if (index == 1){
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",THD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",THD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",THD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",THD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }else{
                    [_ThreeReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,THNickStr.length)),NSStringFromRange(NSMakeRange(THStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",THD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",THD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",THD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",THD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",THD[@"fnick"]].length >0) {
                    [_ThreeReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,THNickStr.length)),NSStringFromRange(NSMakeRange(THNickStr.length+2,THFNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",THD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",THD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }
                    }];
                } else{
                    [_ThreeReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,THNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                        centerVc.userId = [NSString stringWithFormat:@"%@",THD[@"uid"]];
                        [self.viewController.navigationController pushViewController:centerVc animated:YES];
                    }];
                }
            }
        }else if (_model.reply.count == 2) {
            NSDictionary * FD = _model.reply[0];
            NSString * FStr = [NSString stringWithFormat:@"%@：%@",FD[@"nick"],FD[@"content"]];
            NSString * FNickStr = [NSString stringWithFormat:@"%@",FD[@"nick"]];
            NSString * FFNkStr = [NSString stringWithFormat:@"%@",FD[@"fnick"]];

            NSDictionary * TD = _model.reply[1];
            NSString * TStr = [NSString stringWithFormat:@"%@：%@",TD[@"nick"],TD[@"content"]];
            NSString * TNickStr = [NSString stringWithFormat:@"%@",TD[@"nick"]];
            NSString * TFNickStr = [NSString stringWithFormat:@"%@",TD[@"fnick"]];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                FStr = [NSString stringWithFormat:@"%@：%@",FD[@"nick"],Localized(@"查看图片", nil)];
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    FStr = [NSString stringWithFormat:@"%@回复%@：%@",FD[@"nick"],FD[@"fnick"],Localized(@"查看图片", nil)];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    FStr = [NSString stringWithFormat:@"%@回复%@：%@",FD[@"nick"],FD[@"fnick"],FD[@"content"]];
                }
            }
            if ([NSString stringWithFormat:@"%@",TD[@"img"]].length >0) {
                TStr = [NSString stringWithFormat:@"%@：%@",TD[@"nick"],Localized(@"查看图片", nil)];
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    TStr = [NSString stringWithFormat:@"%@回复%@：%@",TD[@"nick"],TD[@"fnick"],Localized(@"查看图片", nil)];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    TStr = [NSString stringWithFormat:@"%@回复%@：%@",TD[@"nick"],TD[@"fnick"],TD[@"content"]];
                }
            }
            
            NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:FStr];
            [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(0,[NSString stringWithFormat:@"%@",FD[@"nick"]].length)];
            
            NSMutableAttributedString *Tatt = [[NSMutableAttributedString alloc]initWithString:TStr];
            [Tatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(0,[NSString stringWithFormat:@"%@",TD[@"nick"]].length)];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(FStr.length-4,4)];
            }
            if ([NSString stringWithFormat:@"%@",TD[@"img"]].length >0) {
                [Tatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(TStr.length-4,4)];
            }
            
            if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(FNickStr.length+2,FFNkStr.length)];
            }
            if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                [Tatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(TNickStr.length+2,TFNickStr.length)];
            }
            
            [Fatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0, FStr.length)];
            [Tatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0, TStr.length)];
            [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, FStr.length)];
            [Tatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TStr.length)];
            
            _FReplyLab.attributedText = Fatt;
            _TwoReplyLab.attributedText = Tatt;
            _ThreeReplyLab.attributedText = nil;
            
            [_FReplyLab yb_removeAttributeTapActions];
            [_TwoReplyLab yb_removeAttributeTapActions];
            [_ThreeReplyLab yb_removeAttributeTapActions];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FNickStr.length+2,FFNkStr.length)),NSStringFromRange(NSMakeRange(FStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else if (index == 1){
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",FD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",FD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",FD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }else{
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",FD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",FD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",FD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FNickStr.length+2,FFNkStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }
                    }];
                }else{
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                        centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                        [self.viewController.navigationController pushViewController:centerVc animated:YES];
                    }];
                }
            }
            if ([NSString stringWithFormat:@"%@",TD[@"img"]].length >0) {
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length)),NSStringFromRange(NSMakeRange(TNickStr.length+2,TFNickStr.length)),NSStringFromRange(NSMakeRange(TStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else if (index == 1){
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",TD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",TD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",TD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }else{
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length)),NSStringFromRange(NSMakeRange(TStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",TD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",TD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",TD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",TD[@"fnick"]].length >0) {
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length)),NSStringFromRange(NSMakeRange(TNickStr.length+2,TFNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }
                    }];
                }else{
                    [_TwoReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,TNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                        centerVc.userId = [NSString stringWithFormat:@"%@",TD[@"uid"]];
                        [self.viewController.navigationController pushViewController:centerVc animated:YES];
                    }];
                }
            }

        }else if (_model.reply.count == 1) {
            NSDictionary * FD = _model.reply[0];
            NSString * FStr = [NSString stringWithFormat:@"%@：%@",FD[@"nick"],FD[@"content"]];
            NSString * FNickStr = [NSString stringWithFormat:@"%@",FD[@"nick"]];
            NSString * FFNkStr = [NSString stringWithFormat:@"%@",FD[@"fnick"]];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                FStr = [NSString stringWithFormat:@"%@：%@",FD[@"nick"],Localized(@"查看图片", nil)];
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    FStr = [NSString stringWithFormat:@"%@回复%@：%@",FD[@"nick"],FD[@"fnick"],Localized(@"查看图片", nil)];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    FStr = [NSString stringWithFormat:@"%@回复%@：%@",FD[@"nick"],FD[@"fnick"],FD[@"content"]];
                }
            }
            
            NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:FStr];
            [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(0,FNickStr.length)];
            [Fatt addAttribute:NSFontAttributeName value:kFont(14) range:NSMakeRange(0, FStr.length)];
            [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, FStr.length)];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(FStr.length-4,4)];
            }
            if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(FNickStr.length+2,FFNkStr.length)];
            }
            
            _FReplyLab.attributedText = Fatt;
            _TwoReplyLab.attributedText = nil;
            _ThreeReplyLab.attributedText = nil;
            
            [_FReplyLab yb_removeAttributeTapActions];
            [_TwoReplyLab yb_removeAttributeTapActions];
            [_ThreeReplyLab yb_removeAttributeTapActions];
            
            if ([NSString stringWithFormat:@"%@",FD[@"img"]].length >0) {
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FNickStr.length+2,FFNkStr.length)),NSStringFromRange(NSMakeRange(FStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else if (index == 1){
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",FD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",FD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",FD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }else{
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FStr.length-4,4))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UIImageView *clickedImageView = [[UIImageView alloc]init];
                            if ([[NSString stringWithFormat:@"%@",FD[@"img"]] containsString:@"_s"]) {
                                [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[[NSString stringWithFormat:@"%@",FD[@"img"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
                                    if (image) {
                                        [QDHScanImage scanBigImageWithImageView:clickedImageView];
                                    }
                                }];
                            }else{
                                [clickedImageView loadImageWithUrl:[NSString stringWithFormat:@"%@",FD[@"img"]] placeHolder:nil];
                                [QDHScanImage scanBigImageWithImageView:clickedImageView];
                            }
                        }
                    }];
                }
            }else{
                if ([NSString stringWithFormat:@"%@",FD[@"fnick"]].length >0) {
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length)),NSStringFromRange(NSMakeRange(FNickStr.length+2,FFNkStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index == 0) {
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }else{
                            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"fuid"]];
                            [self.viewController.navigationController pushViewController:centerVc animated:YES];
                        }
                    }];
                }else{
                    [_FReplyLab yb_addAttributeTapActionWithRanges:@[NSStringFromRange(NSMakeRange(0,FNickStr.length))] tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                        centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
                        [self.viewController.navigationController pushViewController:centerVc animated:YES];
                    }];
                }
            }
        }else{
            _ReplyBgViewHeight.constant = 0;
            _ReplyBgView.hidden = YES;
        }
    }else{
        _ReplyBgViewHeight.constant = 0;
        _ReplyBgView.hidden = YES;
    }
    
    _supportButton.selected = (_model.isliked == 1);
    [_supportButton setTitle:_model.likecount forState:UIControlStateNormal];
    [_commentButton setTitle:_model.replycount forState:UIControlStateNormal];
}

- (void)OGItap{
    if ([_model.replycount intValue] > 0) {
        if (_model.reply.count >= 1) {
            NSDictionary * FD = _model.reply[0];
            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
            [self.viewController.navigationController pushViewController:centerVc animated:YES];
        }
    }
}

- (void)TGItap{
    if ([_model.replycount intValue] > 0) {
        if (_model.reply.count >= 2) {
            NSDictionary * FD = _model.reply[1];
            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
            [self.viewController.navigationController pushViewController:centerVc animated:YES];
        }
    }
}

- (void)HGItap{
    if ([_model.replycount intValue] > 0) {
        if (_model.reply.count >= 3) {
            NSDictionary * FD = _model.reply[2];
            UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
            centerVc.userId = [NSString stringWithFormat:@"%@",FD[@"uid"]];
            [self.viewController.navigationController pushViewController:centerVc animated:YES];
        }
    }
}

- (void)ZKItap{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(BookDetailsZYHPicCommentTableCellClickCellmodel:WithBtnType:)]) {
        [self.delegate BookDetailsZYHPicCommentTableCellClickCellmodel:_model WithBtnType:@"ZK"];
    }
}

- (void)CKTPItap{
    UIImageView *clickedImageView = [[UIImageView alloc]init];
    if ([_model.img containsString:@"_s"]) {
        [clickedImageView sd_setImageWithURL:[NSURL URLWithString:[_model.img stringByReplacingOccurrencesOfString:@"_s" withString:@""]] placeholderImage:nil options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            if (image) {
                [QDHScanImage scanBigImageWithImageView:clickedImageView];
            }
        }];
    }else{
        [clickedImageView loadImageWithUrl:_model.img placeHolder:nil];
        [QDHScanImage scanBigImageWithImageView:clickedImageView];
    }
}

- (IBAction)clickAvatar:(UIButton *)sender {
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = _model.author._id;
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}

- (IBAction)ClickJBBtn:(UIButton *)sender {
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(BookDetailsZYHPicCommentTableCellClickCellmodel:WithBtnType:)]) {
        [self.delegate BookDetailsZYHPicCommentTableCellClickCellmodel:_model WithBtnType:@"JB"];
    }
}


- (IBAction)ClickCKPLXQBtn:(UIButton *)sender {
    CommentDetailsViewController *detailsVc = [[CommentDetailsViewController alloc] initWithModel:_model];
    [self.viewController.navigationController pushViewController:detailsVc animated:YES];
}

- (IBAction)ClickPLBtn:(UIButton *)sender {
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(BookDetailsZYHPicCommentTableCellClickCellmodel:WithBtnType:)]) {
        [self.delegate BookDetailsZYHPicCommentTableCellClickCellmodel:_model WithBtnType:@"PL"];
    }
}


- (IBAction)clickLike:(UIButton *)sender {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:_model._id forKey:@"_id"];
    if (sender.selected) {
        [params setObject:@"1" forKey:@"op"];
    } else {
        [params setObject:@"2" forKey:@"op"];
    }
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools addLikeWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = json;
        if (model.success) {
            if (sender.selected) {
                self.model.isliked = 0;
                self.model.likecount = [NSString stringWithFormat:@"%zd", self.model.likecount.integerValue - 1];
            } else {
               self.model.isliked = 1;
                self.model.likecount = [NSString stringWithFormat:@"%zd", self.model.likecount.integerValue + 1];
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

- (IBAction)ClickZDBtn:(UIButton *)sender {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:_model._id forKey:@"id"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools CommentTopWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = json;
        if (model.success) {
            if (model.act == 0) {
                self.model.istop = 0;
            } else {
                self.model.istop = 1;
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

- (IBAction)ClickJJBtn:(UIButton *)sender {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:_model._id forKey:@"id"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools CommentGoodWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = json;
        if (model.success) {
            if (model.act == 0) {
                self.model.isgood = 0;
            } else {
                self.model.isgood = 1;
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

- (IBAction)ClickCCBtn:(UIButton *)sender {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:_model._id forKey:@"id"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools CommentDelWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = json;
        if (model.success) {
            
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
    }];
}

@end
