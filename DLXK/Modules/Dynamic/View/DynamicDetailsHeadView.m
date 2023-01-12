//
//  DynamicDetailsHeadView.m
//  DLXK
//
//  Created by dlxk on 2023/1/11.
//

#import "DynamicDetailsHeadView.h"
#import "ReleaseTheDynamicDXBookTableViewCell.h"

#import "UserInformationViewController.h"
#import "DynamicTopicViewController.h"
#import <SDWebImage/UIButton+WebCache.h>
#import "UILabel+YBAttributeTextTapAction.h"

@interface DynamicDetailsHeadView ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UIImageView *AvatarImgV;//tx
@property (nonatomic, strong) UIImageView *GJImgV;

@property (nonatomic, strong) UIButton *ClickAvatarBtn;

@property (nonatomic, strong) UILabel *UserNameLab;
@property (nonatomic, strong) UILabel *TimeLab;

@property (nonatomic, strong) UIImageView *UserVipImgV;

@property (nonatomic, strong) UIButton *DZBtn;

@property (nonatomic, strong) UILabel *ContentLab;

@property (nonatomic ,strong) UITableView *DXBookTableView;
@property (nonatomic, strong) NSMutableArray *DXBookAry;

@property (nonatomic,strong) NSMutableDictionary * UserDic;

@end

@implementation DynamicDetailsHeadView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor whiteColor];
        
        _AvatarImgV = [[UIImageView alloc]init];
        _AvatarImgV.layer.cornerRadius = 22;
        _AvatarImgV.layer.masksToBounds = YES;
        [self addSubview:_AvatarImgV];
        
        _GJImgV = [[UIImageView alloc]init];
        [self addSubview:_GJImgV];
        
        _UserNameLab = [[UILabel alloc]init];
        _UserNameLab.font = BoldFont(16);
        [self addSubview:_UserNameLab];
        
        _UserVipImgV = [[UIImageView alloc]init];
        [self addSubview:_UserVipImgV];
        
        _TimeLab = [[UILabel alloc]init];
        _TimeLab.font = kFont(12);
        [self addSubview:_TimeLab];
        
        _ClickAvatarBtn = [[UIButton alloc]init];
        [self addSubview:_ClickAvatarBtn];
        
        _DZBtn = [[UIButton alloc]init];
        _DZBtn.titleLabel.font = kFont(12);
        [_DZBtn setImage:[UIImage imageNamed:@"Dynamic_icon_CellWDZ"] forState:UIControlStateNormal];
        [_DZBtn setImage:[UIImage imageNamed:@"Dynamic_icon_CellDZ"] forState:UIControlStateSelected];
        [self addSubview:_DZBtn];
        self.DZBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
        
        _ContentLab = [[UILabel alloc]init];
        _ContentLab.font = kFont(16);
        _ContentLab.numberOfLines = 0;
        [self addSubview:_ContentLab];
        
        [_ClickAvatarBtn addTarget:self action:@selector(ClickTX) forControlEvents:UIControlEventTouchUpInside];
        [_DZBtn addTarget:self action:@selector(ClickDZ) forControlEvents:UIControlEventTouchUpInside];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            [self.DZBtn setTitleColor:HexStringColor(@"#4A4A4A") forState:UIControlStateNormal];
            _UserNameLab.textColor = HexStringColor(@"#FFFFFF");
            _TimeLab.textColor = HexStringColor(@"#4D4D4D");
            _ContentLab.textColor = HexStringColor(@"#909393");
        }else{
            _UserNameLab.textColor = HexStringColor(@"#333333");
            _ContentLab.textColor = HexStringColor(@"#333333");
            _TimeLab.textColor = HexStringColor(@"#D4D4D4");
            [_DZBtn setTitleColor:HexStringColor(@"#D4D4D4") forState:UIControlStateNormal];
        }
        
        [self.AvatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self).offset(16);
            make.left.equalTo(self).offset(18);
            make.width.equalTo(44);
            make.height.equalTo(44);
        }];
        
        [self.GJImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.AvatarImgV);
            make.width.equalTo(106.0*44.0/54.0);
            make.height.equalTo(106.0*44.0/54.0);
        }];
        
        [self.UserNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AvatarImgV);
            make.left.equalTo(self.AvatarImgV.mas_right).offset(8);
            make.height.equalTo(22);
        }];
        
        [self.UserVipImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.UserNameLab.mas_right).offset(10);
            make.centerY.equalTo(self.UserNameLab);
        }];
        
        [self.ClickAvatarBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.AvatarImgV);
            make.left.equalTo(self.AvatarImgV);
            make.width.equalTo(200);
            make.height.equalTo(44);
        }];
        
        [self.TimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.AvatarImgV);
            make.left.equalTo(self).offset(70);
            make.right.equalTo(self).offset(46);
            make.height.equalTo(20);
        }];
        
        [self.DZBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(22);
            make.right.equalTo(self).offset(-15);
            make.centerY.equalTo(self.UserNameLab);
        }];
        
        [self.ContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self).offset(74);
            make.left.equalTo(self).offset(18);
            make.right.equalTo(self).offset(-18);
        }];
        
        self.DXBookTableView = [[UITableView alloc]init];
        self.DXBookTableView.delegate = self;
        self.DXBookTableView.dataSource = self;
        self.DXBookTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        self.DXBookTableView.backgroundColor = [UIColor whiteColor];
        if (@available(iOS 15.0, *)) {
            self.DXBookTableView.sectionHeaderTopPadding = 0;
        }
        [self addSubview:self.DXBookTableView];

        // 1.调整(iOS7以上)表格分隔线边距
        if ([self.DXBookTableView respondsToSelector:@selector(setSeparatorInset:)]) {
            self.DXBookTableView.separatorInset = UIEdgeInsetsZero;
        }
        // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
        if ([self.DXBookTableView respondsToSelector:@selector(setLayoutMargins:)]) {
            self.DXBookTableView.layoutMargins = UIEdgeInsetsZero;
        }

        UIView *LineView = [[UIView alloc]init];
        LineView.backgroundColor = HexStringColor(@"#F2F2F2");
        [self addSubview:LineView];
        
        [LineView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self);
            make.left.equalTo(self).offset(18);
            make.right.equalTo(self).offset(-18);
            make.height.equalTo(1);
        }];

        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.backgroundColor = HexStringColor(@"#1F1F1F");
            self.DXBookTableView.backgroundColor = HexStringColor(@"#1F1F1F");
            LineView.backgroundColor = HexStringColor(@"#313131");
            [_DZBtn setImage:[UIImage imageNamed:@"Dynamic_icon_CellWDZ"] forState:UIControlStateNormal];
        }
        
        
    }
    return self;
}

- (void)OpenDyHeadView{
    NSArray * bookArr = _SelectModel.binfo6;
    self.DXBookAry = [[NSMutableArray alloc]initWithArray:bookArr];
    [self.DXBookTableView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(74+self.SelectModel.ZDYcontentH+14);
        make.left.equalTo(self);
        make.width.equalTo(LL_ScreenWidth);
        make.height.equalTo(91*bookArr.count+2);
    }];
    [self.DXBookTableView reloadData];
}

-(void)setSelectModel:(DynamicModel *)SelectModel{
    _SelectModel = SelectModel;
    self.UserDic = [[NSMutableDictionary alloc]init];
    [_AvatarImgV loadAvatarImageWithUrl:_SelectModel.uinfo.avatar placeHolder:nil];
    _UserNameLab.text = _SelectModel.uinfo.nick;
    if (_SelectModel.uinfo.headdress.length>0) {
        [self.GJImgV loadImageWithUrl:_SelectModel.uinfo.headdress placeHolder:nil];
    }else{
        self.GJImgV.image = nil;
    }
    if ([_SelectModel.uinfo.vip isEqualToString:@"0"]) {
        _UserNameLab.textColor = HexStringColor(@"#212121");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.UserNameLab.textColor = HexStringColor(@"#FFFFFF");
        }
    }else{
        _UserNameLab.textColor = HexStringColor(@"#FF544C");
        self.UserVipImgV.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",_SelectModel.uinfo.vip]];
    }
    
    if (_SelectModel.addtime.length == 10&&![_SelectModel.addtime containsString:@" "]) {
        self.TimeLab.text = [_SelectModel.addtime getShowStrFromTimeStamp];
    }else{
        _TimeLab.text = _SelectModel.addtime;
    }
    
    [self.DZBtn setTitle:[NSString stringWithFormat:@"%@",_SelectModel.likes] forState:UIControlStateNormal];
    if ([_SelectModel.isliked intValue] == 1) {
        self.DZBtn.selected = YES;
    }else{
        self.DZBtn.selected = NO;
    }
    
    NSString * ShowC = [NSString stringWithFormat:@"%@",_SelectDic[@"content"]];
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
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
        }else{
            [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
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
            _ContentLab.attributedText = Fatt;
            [_ContentLab yb_removeAttributeTapActions];
            [DJArr addObjectsFromArray:UserDJArr];
            [DJArr addObjectsFromArray:TopicDJArr];
            if (DJArr.count>0) {
                [_ContentLab yb_addAttributeTapActionWithRanges:DJArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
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
            _ContentLab.attributedText = Fatt;
        }
    }
    
    NSArray * bookArr = _SelectModel.binfo6;
    self.DXBookAry = [[NSMutableArray alloc]initWithArray:bookArr];
    if (bookArr.count>4) {
        [self.DXBookTableView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self).offset(74+self.SelectModel.ZDYcontentH+14);
            make.left.equalTo(self);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(91*4+2);
        }];
    } else {
        [self.DXBookTableView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self).offset(74+self.SelectModel.ZDYcontentH+14);
            make.left.equalTo(self);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(91*bookArr.count+2);
        }];
    }
    [self.DXBookTableView reloadData];
}

- (void)ClickDZ{
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:[NSString stringWithFormat:@"%@",_SelectModel.Dynamicid] forKey:@"_id"];
    if (_DZBtn.selected == YES) {
        [params setObject:@"1" forKey:@"op"];
    }else{
        [params setObject:@"2" forKey:@"op"];
    }
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
    [HttpTools DynamicFlowLikedWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
        BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
        if (model.success) {
            if (self.DZBtn.selected == YES) {
                self.DZBtn.selected = NO;
                [self.DZBtn setTitle:[NSString stringWithFormat:@"%d ",[self.SelectModel.likes intValue]-1] forState:UIControlStateNormal];
            }else{
                self.DZBtn.selected = YES;
                [self.DZBtn setTitle:[NSString stringWithFormat:@"%d ",[self.SelectModel.likes intValue]+1] forState:UIControlStateNormal];
            }
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.viewController.view];
    }];
}

- (void)ClickTX{
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = _SelectModel.uid;
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}

#pragma mark -
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.DXBookAry.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ReleaseTheDynamicDXBookTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[ReleaseTheDynamicDXBookTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary * BookDic = self.DXBookAry[indexPath.row];
    cell.DelBtn.hidden = YES;
    cell.LeftTopLab.text = [NSString stringWithFormat:@"%@",BookDic[@"name"]];
    cell.LeftBottomLab.text = [NSString stringWithFormat:@"%@",BookDic[@"remark"]];
    [cell.LeftUserHeadImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",BookDic[@"pic"]] placeHolder:nil];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 75+16;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary * BookDic = self.DXBookAry[indexPath.row];
    [self.viewController goToBookDetailsWithID:[NSString stringWithFormat:@"%@",BookDic[@"_id"]] WithLastVCName:@"DynamicDetailsHeadView" WithBookType:@""];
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

@end
