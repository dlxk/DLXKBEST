//
//  ATForwardingDynamicTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/1.
//

#import "ATForwardingDynamicTableViewCell.h"
#import "UserInformationViewController.h"
#import "DynamicTopicViewController.h"
#import <SDWebImage/UIButton+WebCache.h>
#import "UILabel+YBAttributeTextTapAction.h"
#import "CommentDetailsViewController.h"
#import "CommentListModel.h"
@implementation ATForwardingDynamicTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _UserHeadImgView = [[UIImageView alloc]init];
        _UserHeadImgView.layer.cornerRadius = 24;
        _UserHeadImgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_UserHeadImgView];
        
        self.GJImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:self.GJImgView];
        [self.GJImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.UserHeadImgView);
            make.width.equalTo(106.0*48.0/54.0);
            make.height.equalTo(106.0*48.0/54.0);
        }];
        
        _UserNameLab = [[UILabel alloc]init];
        _UserNameLab.font = kFont(16);
        _UserNameLab.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_UserNameLab];
        
        [self.UserNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(18);
            make.left.equalTo(self.contentView).offset(78);
            make.height.equalTo(22);
        }];
        
        _VipImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:_VipImgView];
        
        [self.VipImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.UserNameLab);
            make.left.equalTo(self.UserNameLab.right).offset(6);
            make.width.equalTo(16);
            make.height.equalTo(16);
        }];
        
        _TimeLab = [[UILabel alloc]init];
        _TimeLab.font = kFont(14);
        _TimeLab.textColor = HexStringColor(@"#9A9A9A");
        [self.contentView addSubview:_TimeLab];
        
        _LeftCellClickBtn = [[UIButton alloc]init];
        [_LeftCellClickBtn addTarget:self action:@selector(ClickHeadImg) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_LeftCellClickBtn];
        
        _MianContentLab = [[UILabel alloc]init];
        _MianContentLab.font = kFont(16);
        _MianContentLab.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_MianContentLab];
        
        [self.MianContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(80);
            make.left.equalTo(self.contentView).offset(16);
            make.right.equalTo(self.contentView).offset(-16);
        }];
        
        _AtView = [[UIView alloc]init];
        _AtView.backgroundColor = HexStringColor(@"#F5F5F5");
        _AtView.layer.cornerRadius = 4;
        _AtView.layer.masksToBounds = YES;
        [self.contentView addSubview:_AtView];
        
        [self.AtView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.MianContentLab.bottom).offset(14);
            make.left.equalTo(self.contentView).offset(16);
            make.right.equalTo(self.contentView).offset(-16);
        }];
        
        _ATContentLab = [[UILabel alloc]init];
        _ATContentLab.font = kFont(14);
        _ATContentLab.textColor = HexStringColor(@"#212121");
        [_AtView addSubview:_ATContentLab];
        
        [self.ATContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AtView).offset(8);
            make.left.equalTo(self.AtView).offset(12);
            make.right.equalTo(self.AtView).offset(-12);
        }];
        
        _OldView = [[UIView alloc]init];
        _OldView.backgroundColor = [UIColor whiteColor];
        _OldView.layer.cornerRadius = 4;
        _OldView.layer.masksToBounds = YES;
        [_AtView addSubview:_OldView];
        [self.OldView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ATContentLab.bottom).offset(8);
            make.left.equalTo(self.AtView).offset(12);
            make.right.equalTo(self.AtView).offset(-12);
            make.height.equalTo(82);
            make.bottom.equalTo(self.AtView).offset(-14);
        }];
        
        _BookImgView = [[UIImageView alloc]init];
        _BookImgView.layer.cornerRadius = 4;
        _BookImgView.layer.masksToBounds = YES;
        [_OldView addSubview:_BookImgView];
        
        _PicImgView = [[UIImageView alloc]init];
        [_OldView addSubview:_PicImgView];
        
        _OldTopLab = [[UILabel alloc]init];
        _OldTopLab.font = kFont(14);
        _OldTopLab.textColor = HexStringColor(@"#2F2F2F");
        [_OldView addSubview:_OldTopLab];
        
        _OldBoLab = [[UILabel alloc]init];
        _OldBoLab.font = kFont(12);
        _OldBoLab.textColor = HexStringColor(@"#848484");
        [_OldView addSubview:_OldBoLab];
        
        [self.BookImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView).offset(6);
            make.left.equalTo(self.OldView).offset(8);
            make.width.equalTo(52);
            make.height.equalTo(70);
        }];
        
        [self.PicImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView);
            make.left.equalTo(self.OldView);
            make.width.equalTo(78);
            make.height.equalTo(78);
        }];
        
        _RightHuiFuBtn= [[UIButton alloc]init];
        [_RightHuiFuBtn setTitleColor:HexStringColor(@"#707070") forState:UIControlStateNormal];
        [_RightHuiFuBtn setTitle:Localized(@"查看", nil) forState:UIControlStateNormal];
        _RightHuiFuBtn.titleLabel.font = kFont(12);
        [self.contentView addSubview:_RightHuiFuBtn];
        _RightHuiFuBtn.layer.borderColor = HexStringColor(@"#D1D1D1").CGColor;
        _RightHuiFuBtn.layer.borderWidth = 1;
        _RightHuiFuBtn.layer.cornerRadius = 13.5;
        _RightHuiFuBtn.layer.masksToBounds = YES;
        
        _CelllineView = [[UIView alloc]init];
        _CelllineView.backgroundColor = HexStringColor(@"#F8F8F8");
        [self.contentView addSubview:_CelllineView];
        [self.CelllineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AtView.mas_bottom).offset(18);
            make.bottom.equalTo(self.contentView);
            make.left.equalTo(self.contentView);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(1);
        }];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickBookView)];
        self.OldView.userInteractionEnabled = YES;
        [self.OldView addGestureRecognizer:tap];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _UserNameLab.textColor = HexStringColor(@"#FFFFFF");
            _TimeLab.textColor = HexStringColor(@"#4D4D4D");
            _MianContentLab.textColor = HexStringColor(@"#FFFFFF");
            _OldView.backgroundColor = HexStringColor(@"#282828");
            _OldTopLab.textColor = HexStringColor(@"#FFFFFF");
            _OldBoLab.textColor = HexStringColor(@"#848484");
            [_RightHuiFuBtn setTitleColor:HexStringColor(@"#848484") forState:UIControlStateNormal];
            _RightHuiFuBtn.layer.borderColor = HexStringColor(@"#848484").CGColor;
            _CelllineView.backgroundColor = HexStringColor(@"#282828");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.UserHeadImgView.frame = CGRectMake(16, 18, 48, 48);
    
    self.LeftCellClickBtn.frame = CGRectMake(0, 0, 68, 68);
    
    self.TimeLab.frame = CGRectMake(78, 46, LL_ScreenWidth-78, 20);
    
    self.RightHuiFuBtn.frame = CGRectMake(LL_ScreenWidth-66, 29, 50, 27);
    
}

- (void)setTaskDic:(NSDictionary *)TaskDic{
    _TaskDic = TaskDic;
    self.UserDic = [[NSMutableDictionary alloc]init];
    if ([self.CellType isEqualToString:@"我的评论"]) {
        self.BookImgView.hidden = NO;
        self.PicImgView.hidden = YES;
        NSDictionary *binfo = TaskDic[@"binfo"];
        [self.BookImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",binfo[@"cover"]] placeHolder:nil];
        [self.OldView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ATContentLab.bottom).offset(8);
            make.left.equalTo(self.AtView).offset(12);
            make.right.equalTo(self.AtView).offset(-12);
            make.height.equalTo(82);
            make.bottom.equalTo(self.AtView).offset(-14);
        }];
        
        [self.OldTopLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView).offset(12);
            make.left.equalTo(self.OldView).offset(74);
            make.right.equalTo(self.OldView).offset(-16);
            make.height.equalTo(20);
        }];
        
        [self.OldBoLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView).offset(36);
            make.left.equalTo(self.OldView).offset(74);
            make.right.equalTo(self.OldView).offset(-16);
            make.height.equalTo(34);
        }];
        self.OldTopLab.text = [NSString stringWithFormat:@"%@",binfo[@"title"]];
        self.OldBoLab.text = [NSString stringWithFormat:@"%@",binfo[@"shortIntro"]];
        
        [_UserHeadImgView loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"avatar"]] placeHolder:nil];
        NSArray * uinfoKeyArr = [TaskDic[@"uinfo"] allKeys];
        if ([uinfoKeyArr containsObject:@"headdress"]) {
            if ([NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"headdress"]].length>0) {
                [self.GJImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"headdress"]] placeHolder:nil];
            }else{
                self.GJImgView.image = nil;
            }
        }else{
            self.GJImgView.image = nil;
        }
        self.UserNameLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"nick"]];
        if ([[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"vip"]] isEqualToString:@"0"]) {
            self.VipImgView.hidden = YES;
            _UserNameLab.textColor = HexStringColor(@"#212121");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _UserNameLab.textColor = HexStringColor(@"#FFFFFF");
            }
        }else{
            _UserNameLab.textColor = HexStringColor(@"#FF544C");
            self.VipImgView.hidden = NO;
            self.VipImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",TaskDic[@"uinfo"][@"vip"]]];
        }
        self.TimeLab.text = [[NSString stringWithFormat:@"%@",TaskDic[@"timestamp"]] getShowStrFromTimeStamp];
        
        {
            _RightHuiFuBtn.hidden = NO;
            NSString * detSC = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"content"]];
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            if (detSC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                NSString *TiHuanWanStr = detSC;
                NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
                NSMutableDictionary * HuaTiDic = [[NSMutableDictionary alloc]init];
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                    }
                }
                self.UserDic = [[NSMutableDictionary alloc]initWithDictionary:TiHuanDic];
                NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *TopicMas = [TopicGex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                for (NSTextCheckingResult *match in TopicMas)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                        [HuaTiDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                
                if (matches.count>0||TopicMas.count>0) {
                    NSMutableArray * DJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * UserDJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * TopicDJArr = [[NSMutableArray alloc]init];
                    NSArray *Newmatches = [self findAllAtWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Newmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length - 1)];
                
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [TiHuanDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [UserDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    NSArray *Topicmatches = [self findAllTopicWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Topicmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [HuaTiDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [TopicDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    _MianContentLab.attributedText = Fatt;
                    [_MianContentLab yb_removeAttributeTapActions];
                    [DJArr addObjectsFromArray:UserDJArr];
                    [DJArr addObjectsFromArray:TopicDJArr];
                    if (DJArr.count>0) {
                        [_MianContentLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                            if (index<DJArr.count) {
                                NSString * RStr = DJArr[index];
                                NSString *PPZFC = [TiHuanWanStr substringWithRange:NSRangeFromString(RStr)];
                                NSArray * THDKZrr = [TiHuanDic allKeys];
                                if ([THDKZrr containsObject:PPZFC]) {
                                    NSString * PPUidS = [TiHuanDic objectForKey:PPZFC];
                                    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                                    centerVc.userId = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }else{
                                    NSString * PPUidS = [HuaTiDic objectForKey:PPZFC];
                                    DynamicTopicViewController *centerVc = [[DynamicTopicViewController alloc] init];
                                    centerVc.DynamicTopicName = PPZFC;
                                    centerVc.DynamicTopicID = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }
                            }
                        }];
                    }
                }else{
                    _MianContentLab.attributedText = Fatt;
                }
            }
        }
        return;
    }
     
    if ([self.CellType isEqualToString:@"我的回复"]) {
        self.BookImgView.hidden = NO;
        self.PicImgView.hidden = YES;
        NSDictionary *binfo = TaskDic[@"uinfo"];
        [self.BookImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",binfo[@"avatar"]] placeHolder:nil];
        [self.OldView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ATContentLab.bottom).offset(8);
            make.left.equalTo(self.AtView).offset(12);
            make.right.equalTo(self.AtView).offset(-12);
            make.height.equalTo(82);
            make.bottom.equalTo(self.AtView).offset(-14);
        }];
        
        [self.OldTopLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView).offset(12);
            make.left.equalTo(self.OldView).offset(82);
            make.right.equalTo(self.OldView).offset(-16);
            make.height.equalTo(20);
        }];
        
        [self.OldBoLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView).offset(36);
            make.left.equalTo(self.OldView).offset(82);
            make.right.equalTo(self.OldView).offset(-16);
            make.height.equalTo(34);
        }];
        self.OldTopLab.text = [NSString stringWithFormat:@"%@",binfo[@"nick"]];
        self.OldBoLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"content"]];
        
        [_UserHeadImgView loadAvatarImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
        if ([UserModel sharedUserModel].headdress.length>0) {
            [self.GJImgView loadImageWithUrl:[UserModel sharedUserModel].headdress placeHolder:nil];
        }else{
            self.GJImgView.image = nil;
        }
        self.UserNameLab.text = [UserModel sharedUserModel].nick;
        if ([[UserModel sharedUserModel].vip isEqualToString:@"0"]) {
            self.VipImgView.hidden = YES;
            _UserNameLab.textColor = HexStringColor(@"#212121");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _UserNameLab.textColor = HexStringColor(@"#FFFFFF");
            }
        }else{
            _UserNameLab.textColor = HexStringColor(@"#FF544C");
            self.VipImgView.hidden = NO;
            self.VipImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",[UserModel sharedUserModel].vip]];
        }
        self.TimeLab.text = [[NSString stringWithFormat:@"%@",TaskDic[@"timestamp"]] getShowStrFromTimeStamp];
        
        {
            _RightHuiFuBtn.hidden = NO;
            NSString * detSC = [NSString stringWithFormat:@"%@",TaskDic[@"content"]];
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            if (detSC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                NSString *TiHuanWanStr = detSC;
                NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
                NSMutableDictionary * HuaTiDic = [[NSMutableDictionary alloc]init];
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                    }
                }
                self.UserDic = [[NSMutableDictionary alloc]initWithDictionary:TiHuanDic];
                NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *TopicMas = [TopicGex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                for (NSTextCheckingResult *match in TopicMas)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                        [HuaTiDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                
                if (matches.count>0||TopicMas.count>0) {
                    NSMutableArray * DJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * UserDJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * TopicDJArr = [[NSMutableArray alloc]init];
                    NSArray *Newmatches = [self findAllAtWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Newmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length - 1)];
                
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [TiHuanDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [UserDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    NSArray *Topicmatches = [self findAllTopicWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Topicmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [HuaTiDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [TopicDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    _MianContentLab.attributedText = Fatt;
                    [_MianContentLab yb_removeAttributeTapActions];
                    [DJArr addObjectsFromArray:UserDJArr];
                    [DJArr addObjectsFromArray:TopicDJArr];
                    if (DJArr.count>0) {
                        [_MianContentLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                            if (index<DJArr.count) {
                                NSString * RStr = DJArr[index];
                                NSString *PPZFC = [TiHuanWanStr substringWithRange:NSRangeFromString(RStr)];
                                NSArray * THDKZrr = [TiHuanDic allKeys];
                                if ([THDKZrr containsObject:PPZFC]) {
                                    NSString * PPUidS = [TiHuanDic objectForKey:PPZFC];
                                    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                                    centerVc.userId = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }else{
                                    NSString * PPUidS = [HuaTiDic objectForKey:PPZFC];
                                    DynamicTopicViewController *centerVc = [[DynamicTopicViewController alloc] init];
                                    centerVc.DynamicTopicName = PPZFC;
                                    centerVc.DynamicTopicID = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }
                            }
                        }];
                    }
                }else{
                    _MianContentLab.attributedText = Fatt;
                }
            }
        }
        return;
    }
    
    if ([TaskDic[@"type"] isEqualToString:@"comment"]) {
        self.BookImgView.hidden = NO;
        self.PicImgView.hidden = YES;
        NSDictionary *binfo = TaskDic[@"binfo"];
        [self.BookImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",binfo[@"cover"]] placeHolder:nil];
        [self.OldView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ATContentLab.bottom).offset(8);
            make.left.equalTo(self.AtView).offset(12);
            make.right.equalTo(self.AtView).offset(-12);
            make.height.equalTo(82);
            make.bottom.equalTo(self.AtView).offset(-14);
        }];
        
        [self.OldTopLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView).offset(12);
            make.left.equalTo(self.OldView).offset(74);
            make.right.equalTo(self.OldView).offset(-16);
            make.height.equalTo(20);
        }];
        
        [self.OldBoLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.OldView).offset(36);
            make.left.equalTo(self.OldView).offset(74);
            make.right.equalTo(self.OldView).offset(-16);
            make.height.equalTo(34);
        }];
        self.OldTopLab.text = [NSString stringWithFormat:@"%@",binfo[@"title"]];
        self.OldBoLab.text = [NSString stringWithFormat:@"%@",binfo[@"shortIntro"]];
        
        [_UserHeadImgView loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"avatar"]] placeHolder:nil];
        NSArray * uinfoKeyArr = [TaskDic[@"uinfo"] allKeys];
        if ([uinfoKeyArr containsObject:@"headdress"]) {
            if ([NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"headdress"]].length>0) {
                [self.GJImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"headdress"]] placeHolder:nil];
            }else{
                self.GJImgView.image = nil;
            }
        }else{
            self.GJImgView.image = nil;
        }
        self.UserNameLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"nick"]];
        if ([[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"vip"]] isEqualToString:@"0"]) {
            self.VipImgView.hidden = YES;
            _UserNameLab.textColor = HexStringColor(@"#212121");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _UserNameLab.textColor = HexStringColor(@"#FFFFFF");
            }
        }else{
            _UserNameLab.textColor = HexStringColor(@"#FF544C");
            self.VipImgView.hidden = NO;
            self.VipImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",TaskDic[@"uinfo"][@"vip"]]];
        }
        self.TimeLab.text = [[NSString stringWithFormat:@"%@",TaskDic[@"timestamp"]] getShowStrFromTimeStamp];
        
        if ([[NSString stringWithFormat:@"%@",TaskDic[@"action"]] isEqualToString:@"liked"]) {
//            _RightHuiFuBtn.hidden = YES;
            self.MianContentLab.text = Localized(@"点赞了这条评论", nil);
        }else if ([[NSString stringWithFormat:@"%@",TaskDic[@"action"]] isEqualToString:@"reply"]) {
            _RightHuiFuBtn.hidden = NO;
            self.MianContentLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"content"]];
        }else if ([[NSString stringWithFormat:@"%@",TaskDic[@"action"]] isEqualToString:@"@"]) {
            _RightHuiFuBtn.hidden = NO;
            NSString * detSC = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"content"]];
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            if (detSC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                NSString *TiHuanWanStr = detSC;
                NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
                NSMutableDictionary * HuaTiDic = [[NSMutableDictionary alloc]init];
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                    }
                }
                self.UserDic = [[NSMutableDictionary alloc]initWithDictionary:TiHuanDic];
                NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *TopicMas = [TopicGex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                for (NSTextCheckingResult *match in TopicMas)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                        [HuaTiDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                
                if (matches.count>0||TopicMas.count>0) {
                    NSMutableArray * DJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * UserDJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * TopicDJArr = [[NSMutableArray alloc]init];
                    NSArray *Newmatches = [self findAllAtWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Newmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length - 1)];
                
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [TiHuanDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [UserDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    NSArray *Topicmatches = [self findAllTopicWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Topicmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [HuaTiDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [TopicDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    _MianContentLab.attributedText = Fatt;
                    [_MianContentLab yb_removeAttributeTapActions];
                    [DJArr addObjectsFromArray:UserDJArr];
                    [DJArr addObjectsFromArray:TopicDJArr];
                    if (DJArr.count>0) {
                        [_MianContentLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                            if (index<DJArr.count) {
                                NSString * RStr = DJArr[index];
                                NSString *PPZFC = [TiHuanWanStr substringWithRange:NSRangeFromString(RStr)];
                                NSArray * THDKZrr = [TiHuanDic allKeys];
                                if ([THDKZrr containsObject:PPZFC]) {
                                    NSString * PPUidS = [TiHuanDic objectForKey:PPZFC];
                                    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                                    centerVc.userId = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }else{
                                    NSString * PPUidS = [HuaTiDic objectForKey:PPZFC];
                                    DynamicTopicViewController *centerVc = [[DynamicTopicViewController alloc] init];
                                    centerVc.DynamicTopicName = PPZFC;
                                    centerVc.DynamicTopicID = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }
                            }
                        }];
                    }
                }else{
                    _MianContentLab.attributedText = Fatt;
                }
            }
        }
    }else{
        //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"
        NSDictionary *detail = TaskDic[@"detail"];
        NSDictionary *cinfo = detail[@"cinfo"];
        
        NSString * detSC = [NSString stringWithFormat:@"%@",detail[@"content"]];
        NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.lineSpacing = 8;
        if (detSC.length > 0) {
            NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
            NSArray *matches = [regex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
            NSString *TiHuanWanStr = detSC;
            NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
            NSMutableDictionary * HuaTiDic = [[NSMutableDictionary alloc]init];
            for (NSTextCheckingResult *match in matches)
            {
                //根据下标一个取出@字符串
                NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                
                NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                
                NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                if (NameMa.count > 0&&UidMa.count > 0) {
                    NSTextCheckingResult *Namech = NameMa[0];
                    NSTextCheckingResult *Uidch = UidMa[0];
                    NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                    NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                    //这里就是替换字符串
                    TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                    [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                }
            }
            self.UserDic = [[NSMutableDictionary alloc]initWithDictionary:TiHuanDic];
            NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
            NSArray *TopicMas = [TopicGex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
            for (NSTextCheckingResult *match in TopicMas)
            {
                //根据下标一个取出@字符串
                NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                
                NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                
                NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                if (NameMa.count > 0&&UidMa.count > 0) {
                    NSTextCheckingResult *Namech = NameMa[0];
                    NSTextCheckingResult *Uidch = UidMa[0];
                    NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                    NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                    //这里就是替换字符串
                    TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                    [HuaTiDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                }
            }
            
            NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
            [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
            }
            [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
            
            if (matches.count>0||TopicMas.count>0) {
                NSMutableArray * DJArr = [[NSMutableArray alloc]init];
                NSMutableArray * UserDJArr = [[NSMutableArray alloc]init];
                NSMutableArray * TopicDJArr = [[NSMutableArray alloc]init];
                NSArray *Newmatches = [self findAllAtWithStr:TiHuanWanStr];
                for (NSTextCheckingResult *Newmatch in Newmatches)
                {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length - 1)];
            
                    NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                    NSArray * THDKZrr = [TiHuanDic allKeys];
                    if ([THDKZrr containsObject:PPZFC]) {
                        [UserDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                    }
                }
                NSArray *Topicmatches = [self findAllTopicWithStr:TiHuanWanStr];
                for (NSTextCheckingResult *Newmatch in Topicmatches)
                {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                    
                    NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                    NSArray * THDKZrr = [HuaTiDic allKeys];
                    if ([THDKZrr containsObject:PPZFC]) {
                        [TopicDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                    }
                }
                _ATContentLab.attributedText = Fatt;
                [_ATContentLab yb_removeAttributeTapActions];
                [DJArr addObjectsFromArray:UserDJArr];
                [DJArr addObjectsFromArray:TopicDJArr];
                if (DJArr.count>0) {
                    [_ATContentLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                        if (index<DJArr.count) {
                            NSString * RStr = DJArr[index];
                            NSString *PPZFC = [TiHuanWanStr substringWithRange:NSRangeFromString(RStr)];
                            NSArray * THDKZrr = [TiHuanDic allKeys];
                            if ([THDKZrr containsObject:PPZFC]) {
                                NSString * PPUidS = [TiHuanDic objectForKey:PPZFC];
                                UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                                centerVc.userId = PPUidS;
                                [self.viewController.navigationController pushViewController:centerVc animated:YES];
                            }else{
                                NSString * PPUidS = [HuaTiDic objectForKey:PPZFC];
                                DynamicTopicViewController *centerVc = [[DynamicTopicViewController alloc] init];
                                centerVc.DynamicTopicName = PPZFC;
                                centerVc.DynamicTopicID = PPUidS;
                                [self.viewController.navigationController pushViewController:centerVc animated:YES];
                            }
                        }
                    }];
                }
            }else{
                _ATContentLab.attributedText = Fatt;
            }
        }
        
        if ([cinfo[@"type"] intValue] == 0) {//纯评论
            self.BookImgView.hidden = YES;
            self.PicImgView.hidden = NO;
            [self.OldView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.ATContentLab.bottom).offset(8);
                make.left.equalTo(self.AtView).offset(12);
                make.right.equalTo(self.AtView).offset(-12);
                make.height.equalTo(78);
                make.bottom.equalTo(self.AtView).offset(-14);
            }];
            
            [self.OldTopLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.OldView).offset(10);
                make.left.equalTo(self.OldView).offset(92);
                make.right.equalTo(self.OldView).offset(-16);
                make.height.equalTo(20);
            }];
            
            [self.OldBoLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.OldView).offset(34);
                make.left.equalTo(self.OldView).offset(92);
                make.right.equalTo(self.OldView).offset(-16);
                make.height.equalTo(34);
            }];
            
            [self.PicImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",cinfo[@"uinfo"][@"avatar"]] placeHolder:nil];
            self.OldTopLab.text = [NSString stringWithFormat:@"%@",cinfo[@"uinfo"][@"nick"]];
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",cinfo[@"content"]];
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            if (ShowC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                NSString *TiHuanWanStr = ShowC;
                NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
                NSMutableDictionary * HuaTiDic = [[NSMutableDictionary alloc]init];
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                    }
                }
                self.UserDic = [[NSMutableDictionary alloc]initWithDictionary:TiHuanDic];
                NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                for (NSTextCheckingResult *match in TopicMas)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                        [HuaTiDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                
                if (matches.count>0||TopicMas.count>0) {
                    NSMutableArray * DJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * UserDJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * TopicDJArr = [[NSMutableArray alloc]init];
                    NSArray *Newmatches = [self findAllAtWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Newmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length - 1)];
                        
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [TiHuanDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [UserDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    NSArray *Topicmatches = [self findAllTopicWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Topicmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [HuaTiDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [TopicDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    _OldBoLab.attributedText = Fatt;
                    [_OldBoLab yb_removeAttributeTapActions];
                    [DJArr addObjectsFromArray:UserDJArr];
                    [DJArr addObjectsFromArray:TopicDJArr];
                    if (DJArr.count>0) {
                        [_OldBoLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                            if (index<DJArr.count) {
                                NSString * RStr = DJArr[index];
                                NSString *PPZFC = [TiHuanWanStr substringWithRange:NSRangeFromString(RStr)];
                                NSArray * THDKZrr = [TiHuanDic allKeys];
                                if ([THDKZrr containsObject:PPZFC]) {
                                    NSString * PPUidS = [TiHuanDic objectForKey:PPZFC];
                                    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                                    centerVc.userId = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }else{
                                    NSString * PPUidS = [HuaTiDic objectForKey:PPZFC];
                                    DynamicTopicViewController *centerVc = [[DynamicTopicViewController alloc] init];
                                    centerVc.DynamicTopicName = PPZFC;
                                    centerVc.DynamicTopicID = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }
                            }
                        }];
                    }
                }else{
                    _OldBoLab.attributedText = Fatt;
                }
            }
        }else if ([cinfo[@"type"] intValue] == 5) {//图片
            self.BookImgView.hidden = YES;
            self.PicImgView.hidden = NO;
            NSArray *PicArr = cinfo[@"cinfo"];
            if (PicArr.count>0) {
                NSDictionary * TimeDic = PicArr[0];
                NSString *UrlStr = @"";
                if ([[NSString stringWithFormat:@"%@%@",detail[@"domain"],TimeDic[@"path"]] containsString:@"_s"]) {
                    UrlStr = [[NSString stringWithFormat:@"%@%@",detail[@"domain"],TimeDic[@"path"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""];
                }
                [self.PicImgView loadImageWithUrl:UrlStr placeHolder:nil];
            }
            [self.OldView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.ATContentLab.bottom).offset(8);
                make.left.equalTo(self.AtView).offset(12);
                make.right.equalTo(self.AtView).offset(-12);
                make.height.equalTo(78);
                make.bottom.equalTo(self.AtView).offset(-14);
            }];
            
            [self.OldTopLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.OldView).offset(10);
                make.left.equalTo(self.OldView).offset(92);
                make.right.equalTo(self.OldView).offset(-16);
                make.height.equalTo(20);
            }];
            
            [self.OldBoLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.OldView).offset(34);
                make.left.equalTo(self.OldView).offset(92);
                make.right.equalTo(self.OldView).offset(-16);
                make.height.equalTo(34);
            }];
            
            self.OldTopLab.text = [NSString stringWithFormat:@"%@",cinfo[@"uinfo"][@"nick"]];
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",cinfo[@"content"]];
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            if (ShowC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                NSString *TiHuanWanStr = ShowC;
                NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
                NSMutableDictionary * HuaTiDic = [[NSMutableDictionary alloc]init];
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                    }
                }
                self.UserDic = [[NSMutableDictionary alloc]initWithDictionary:TiHuanDic];
                NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                for (NSTextCheckingResult *match in TopicMas)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                        [HuaTiDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                
                if (matches.count>0||TopicMas.count>0) {
                    NSMutableArray * DJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * UserDJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * TopicDJArr = [[NSMutableArray alloc]init];
                    NSArray *Newmatches = [self findAllAtWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Newmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length - 1)];
                        
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [TiHuanDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [UserDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    NSArray *Topicmatches = [self findAllTopicWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Topicmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [HuaTiDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [TopicDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    _OldBoLab.attributedText = Fatt;
                    [_OldBoLab yb_removeAttributeTapActions];
                    [DJArr addObjectsFromArray:UserDJArr];
                    [DJArr addObjectsFromArray:TopicDJArr];
                    if (DJArr.count>0) {
                        [_OldBoLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                            if (index<DJArr.count) {
                                NSString * RStr = DJArr[index];
                                NSString *PPZFC = [TiHuanWanStr substringWithRange:NSRangeFromString(RStr)];
                                NSArray * THDKZrr = [TiHuanDic allKeys];
                                if ([THDKZrr containsObject:PPZFC]) {
                                    NSString * PPUidS = [TiHuanDic objectForKey:PPZFC];
                                    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                                    centerVc.userId = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }else{
                                    NSString * PPUidS = [HuaTiDic objectForKey:PPZFC];
                                    DynamicTopicViewController *centerVc = [[DynamicTopicViewController alloc] init];
                                    centerVc.DynamicTopicName = PPZFC;
                                    centerVc.DynamicTopicID = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }
                            }
                        }];
                    }
                }else{
                    _OldBoLab.attributedText = Fatt;
                }
            }
        }else{
            self.BookImgView.hidden = NO;
            self.PicImgView.hidden = YES;
            NSDictionary *binfo = cinfo[@"binfo"];
            [self.BookImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",binfo[@"pic"]] placeHolder:nil];
            [self.OldView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.ATContentLab.bottom).offset(8);
                make.left.equalTo(self.AtView).offset(12);
                make.right.equalTo(self.AtView).offset(-12);
                make.height.equalTo(82);
                make.bottom.equalTo(self.AtView).offset(-14);
            }];
            
            [self.OldTopLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.OldView).offset(12);
                make.left.equalTo(self.OldView).offset(74);
                make.right.equalTo(self.OldView).offset(-16);
                make.height.equalTo(20);
            }];
            
            [self.OldBoLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.OldView).offset(36);
                make.left.equalTo(self.OldView).offset(74);
                make.right.equalTo(self.OldView).offset(-16);
                make.height.equalTo(34);
            }];
            self.OldTopLab.text = [NSString stringWithFormat:@"%@",binfo[@"name"]];
            self.OldBoLab.text = [NSString stringWithFormat:@"%@",binfo[@"remark"]];
        }
        
        [_UserHeadImgView loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"avatar"]] placeHolder:nil];
        NSArray * uinfoKeyArr = [TaskDic[@"uinfo"] allKeys];
        if ([uinfoKeyArr containsObject:@"headdress"]) {
            if ([NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"headdress"]].length>0) {
                [self.GJImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"headdress"]] placeHolder:nil];
            }else{
                self.GJImgView.image = nil;
            }
        }else{
            self.GJImgView.image = nil;
        }
        self.UserNameLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"nick"]];
        if ([[NSString stringWithFormat:@"%@",TaskDic[@"uinfo"][@"vip"]] isEqualToString:@"0"]) {
            self.VipImgView.hidden = YES;
            _UserNameLab.textColor = HexStringColor(@"#212121");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _UserNameLab.textColor = HexStringColor(@"#FFFFFF");
            }
        }else{
            _UserNameLab.textColor = HexStringColor(@"#FF544C");
            self.VipImgView.hidden = NO;
            self.VipImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",TaskDic[@"uinfo"][@"vip"]]];
        }
        self.TimeLab.text = [[NSString stringWithFormat:@"%@",TaskDic[@"timestamp"]] getShowStrFromTimeStamp];
        
        if ([[NSString stringWithFormat:@"%@",TaskDic[@"action"]] isEqualToString:@"liked"]) {
//            _RightHuiFuBtn.hidden = YES;
            self.MianContentLab.text = Localized(@"点赞了这条动态", nil);
        }else if ([[NSString stringWithFormat:@"%@",TaskDic[@"action"]] isEqualToString:@"reply"]) {
            _RightHuiFuBtn.hidden = NO;
            self.MianContentLab.text = [NSString stringWithFormat:@"%@",TaskDic[@"content"]];
        }else if ([[NSString stringWithFormat:@"%@",TaskDic[@"action"]] isEqualToString:@"@"]) {
            _RightHuiFuBtn.hidden = NO;
            NSString * detSC = [NSString stringWithFormat:@"%@",detail[@"content"]];
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            if (detSC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                NSString *TiHuanWanStr = detSC;
                NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
                NSMutableDictionary * HuaTiDic = [[NSMutableDictionary alloc]init];
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                    }
                }
                self.UserDic = [[NSMutableDictionary alloc]initWithDictionary:TiHuanDic];
                NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *TopicMas = [TopicGex matchesInString:detSC options:NSMatchingReportProgress range:NSMakeRange(0, [detSC length])];
                for (NSTextCheckingResult *match in TopicMas)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [detSC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                        [HuaTiDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                
                if (matches.count>0||TopicMas.count>0) {
                    NSMutableArray * DJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * UserDJArr = [[NSMutableArray alloc]init];
                    NSMutableArray * TopicDJArr = [[NSMutableArray alloc]init];
                    NSArray *Newmatches = [self findAllAtWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Newmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length - 1)];
                
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [TiHuanDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [UserDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    NSArray *Topicmatches = [self findAllTopicWithStr:TiHuanWanStr];
                    for (NSTextCheckingResult *Newmatch in Topicmatches)
                    {
                        [Fatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        
                        NSString *PPZFC = [TiHuanWanStr substringWithRange:NSMakeRange(Newmatch.range.location, Newmatch.range.length)];
                        NSArray * THDKZrr = [HuaTiDic allKeys];
                        if ([THDKZrr containsObject:PPZFC]) {
                            [TopicDJArr addObject:NSStringFromRange(NSMakeRange(Newmatch.range.location, Newmatch.range.length))];
                        }
                    }
                    _MianContentLab.attributedText = Fatt;
                    [_MianContentLab yb_removeAttributeTapActions];
                    [DJArr addObjectsFromArray:UserDJArr];
                    [DJArr addObjectsFromArray:TopicDJArr];
                    if (DJArr.count>0) {
                        [_MianContentLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
                            if (index<DJArr.count) {
                                NSString * RStr = DJArr[index];
                                NSString *PPZFC = [TiHuanWanStr substringWithRange:NSRangeFromString(RStr)];
                                NSArray * THDKZrr = [TiHuanDic allKeys];
                                if ([THDKZrr containsObject:PPZFC]) {
                                    NSString * PPUidS = [TiHuanDic objectForKey:PPZFC];
                                    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                                    centerVc.userId = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }else{
                                    NSString * PPUidS = [HuaTiDic objectForKey:PPZFC];
                                    DynamicTopicViewController *centerVc = [[DynamicTopicViewController alloc] init];
                                    centerVc.DynamicTopicName = PPZFC;
                                    centerVc.DynamicTopicID = PPUidS;
                                    [self.viewController.navigationController pushViewController:centerVc animated:YES];
                                }
                            }
                        }];
                    }
                }else{
                    _MianContentLab.attributedText = Fatt;
                }
            }
        }
    }
}

- (void)ClickBookView{
    if ([self.CellType isEqualToString:@"我的回复"]) {
//        NSDictionary *binfo = _TaskDic[@"binfo"];
//        [self.viewController goToBookDetailsWithID:[NSString stringWithFormat:@"%@",binfo[@"_id"]] WithLastVCName:@"ATForwardingDynamicTableViewCell"];

        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools POSTCommentDetailWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_TaskDic[@"binfo"][@"_id"]],@"cid":[NSString stringWithFormat:@"%@",_TaskDic[@"detail"][@"_id"]]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                CommentModel *model = [CommentModel mj_objectWithKeyValues:json];
                CommentDetailsViewController *detailsVc = [[CommentDetailsViewController alloc] initWithModel:model];
                [self.viewController.navigationController pushViewController:detailsVc animated:YES];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
        return;
    }
    if ([self.CellType isEqualToString:@"我的评论"]) {
        NSDictionary *binfo = _TaskDic[@"binfo"];
        [self.viewController goToBookDetailsWithID:[NSString stringWithFormat:@"%@",binfo[@"_id"]] WithLastVCName:@"ATForwardingDynamicTableViewCell" WithBookType:[NSString stringWithFormat:@"%@",binfo[@"zt"]]];
        return;
    }
    if ([_TaskDic[@"type"] isEqualToString:@"comment"]) {
        NSDictionary *binfo = _TaskDic[@"binfo"];
        [self.viewController goToBookDetailsWithID:[NSString stringWithFormat:@"%@",binfo[@"_id"]] WithLastVCName:@"ATForwardingDynamicTableViewCell" WithBookType:[NSString stringWithFormat:@"%@",binfo[@"zt"]]];
    }else{
        //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"
        NSDictionary *detail = _TaskDic[@"detail"];
        NSDictionary *cinfo = detail[@"cinfo"];
        if ([cinfo[@"type"] intValue] == 0) {//纯评论
        }else if ([cinfo[@"type"] intValue] == 5) {//图片
        }else{
            NSDictionary *binfo = cinfo[@"binfo"];
            [self.viewController goToBookDetailsWithID:[NSString stringWithFormat:@"%@",binfo[@"_id"]] WithLastVCName:@"ATForwardingDynamicTableViewCell" WithBookType:[NSString stringWithFormat:@"%@",binfo[@"zt"]]];
        }
    }
}

- (NSArray<NSTextCheckingResult *> *)findAllAtWithStr:(NSString *)Str
{
    // 找到文本中所有的@
    NSString *string = Str;
    NSArray * NameKeyArr = [self.UserDic allKeys];
    if (NameKeyArr.count>0) {
        NSMutableArray * AllArr = [[NSMutableArray alloc]init];
        for (int i = 0; i<NameKeyArr.count; i++) {
            NSString *insertString = [NSString stringWithFormat:@"%@",NameKeyArr[i]];
            NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:insertString options:NSRegularExpressionCaseInsensitive error:nil];
            NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
            [AllArr addObjectsFromArray:matches];
        }
        NSArray *matches = AllArr;
        return matches;
    } else {
        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:kATRegular options:NSRegularExpressionCaseInsensitive error:nil];
        NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
        return matches;
    }
}

- (NSArray<NSTextCheckingResult *> *)findAllTopicWithStr:(NSString *)Str
{
    // 找到文本中所有的话题
    NSString *string = Str;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:kTopicRegular options:NSRegularExpressionCaseInsensitive error:nil];
    NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
    return matches;
}

//{
//action = liked;
//content = "";
//detail =             {
//addtime = 1635734927;
//bid = 0;
//cinfo =                 {
//    addtime = 1635734875;
//    bid = 2029;
//    binfo =                     {
//        bid = 2029;
//        name = "\U7535\U7ade\U5927\U795e\U6709\U70b9\U751c";
//        pic = "https://img.dlxk.com/2/0/2029.jpg";
//        remark = "\U5927\U795e\U603b\U5728\U4e16\U754c\U9762\U524d\U79c0\U6069\U7231\Uff01";
//    };
//    content = "#\U5206\U4eab\U597d\U4e66#";
//    id = 772571;
//    isdel = 0;
//    istop = 0;
//    likes = 0;
//    reply = 0;
//    share = 0;
//    tid = 0;
//    type = 6;
//    uid = 78717;
//    uinfo =                     {
//        "_id" = 78717;
//        avatar = "https://avatar.dlxk.com/97/6c/28/976c288fbb3cab1b7874c4927297aa74.jpg";
//        lv = LV2;
//        nick = "\U5927\U5bb6\U597d\Uff01";
//    };
//};
//content = "\U54c8//<a href=\"/profile/78717\" class=\"icon icon-at\" data-id=\"78717\">\U5927\U5bb6\U597d\Uff01</a>\Uff1a#\U5206\U4eab\U597d\U4e66#";
//domain = "https://groupimg.dlxk.com/";
//id = 772575;
//isdel = 0;
//istop = 0;
//likes = 0;
//reply = 0;
//share = 0;
//tid = 772571;
//type = 7;
//uid = 78717;
//uinfo =                 {
//    "_id" = 78717;
//    avatar = "https://avatar.dlxk.com/97/6c/28/976c288fbb3cab1b7874c4927297aa74.jpg";
//    headdress = "https://avatar.dlxk.com/headdress/vip1.png";
//    lv = LV2;
//    nick = "\U5927\U5bb6\U597d\Uff01";
//    vip = 3;
//};
//};
//id = 0;
//timestamp = 1635734934;
//type = flow;
//uinfo =             {
//"_id" = 67535;
//avatar = "https://avatar.dlxk.com/71/61/b9/7161b93665146b762f39476a79257378.jpg";
//headdress = "https://avatar.dlxk.com/headdress/vip4.png";
//lv = LV14;
//nick = "\U6709\U751f\Ud83d\Udc20";
//vip = 4;
//};
//}


- (void)ClickHeadImg{
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",_TaskDic[@"uinfo"][@"_id"]];
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
