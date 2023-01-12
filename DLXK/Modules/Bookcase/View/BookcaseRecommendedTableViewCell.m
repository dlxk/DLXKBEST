//
//  BookcaseRecommendedTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/27.
//

#import "BookcaseRecommendedTableViewCell.h"
#import "ZYHBookReadViewController.h"
#import "ShortReadMainViewController.h"
#import "SJSearchVC.h"

@implementation BookcaseRecommendedTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = HexStringColor(@"#F5F5F5");
        
        _CellMainView = [[UIView alloc]init];
        _CellMainView.layer.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0].CGColor;
        _CellMainView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1].CGColor;
        _CellMainView.layer.shadowOffset = CGSizeMake(0,2);
        _CellMainView.layer.shadowOpacity = 1;
        _CellMainView.layer.shadowRadius = 17;
        _CellMainView.layer.cornerRadius = 8;
        [self.contentView addSubview:_CellMainView];
        
        UIView * CovBGView = [[UIView alloc]init];
        CovBGView.frame = CGRectMake(42, 24, 84, 113);
        CovBGView.layer.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0].CGColor;
        CovBGView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.14].CGColor;
        CovBGView.layer.shadowOffset = CGSizeMake(0,2);
        CovBGView.layer.shadowOpacity = 1;
        CovBGView.layer.shadowRadius = 9;
        CovBGView.layer.cornerRadius = 5;
        [self.contentView addSubview:CovBGView];
        
        _CoverImageV = [[UIImageView alloc]init];
        _CoverImageV.layer.cornerRadius = 5;
        _CoverImageV.layer.masksToBounds = YES;
        [self.contentView addSubview:_CoverImageV];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.font = BoldFont(20);
        _NameLab.textColor = HexStringColor(@"#333333");
        _NameLab.textAlignment = 0;
        [_CellMainView addSubview:_NameLab];
        
        _ZZNameLab = [[UILabel alloc]init];
        _ZZNameLab.font = kFont(13);
        _ZZNameLab.textColor = HexStringColor(@"#AAAAAA");
        _ZZNameLab.textAlignment = 0;
        [_CellMainView addSubview:_ZZNameLab];
        
        _BookBQView = [[UIView alloc]init];
        [_CellMainView addSubview:_BookBQView];
        
        UIView * FirstView = [[UIView alloc]init];
        FirstView.frame = CGRectMake(24, 151, LL_ScreenWidth-84, 1);
        [FirstView drawLineOfDashByCAShapeLayer:FirstView lineLength:3 lineSpacing:3 lineColor:HexStringColor(@"#AAAAAA") lineDirection:YES];
        [_CellMainView addSubview:FirstView];
        
        _BookJJLab = [[UILabel alloc]init];
        _BookJJLab.font = kFont(14);
        _BookJJLab.textColor = HexStringColor(@"#212121");
        _BookJJLab.numberOfLines = 0;
        [_CellMainView addSubview:_BookJJLab];
        
        UIView *lineLab = [[UIView alloc]init];
        lineLab.frame = CGRectMake(35, 291, LL_ScreenWidth-106, 46);
        [_CellMainView addSubview:lineLab];

        lineLab.layer.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:1.0].CGColor;
        lineLab.layer.cornerRadius = 23;
        lineLab.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.46].CGColor;
        lineLab.layer.shadowOffset = CGSizeMake(0,4);
        lineLab.layer.shadowOpacity = 1;
        lineLab.layer.shadowRadius = 12;
        
        _JRSJBtn = [[UIButton alloc]init];
        _JRSJBtn.frame = CGRectMake(35, 291, LL_ScreenWidth-106, 46);
        [_JRSJBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_JRSJBtn setTitle:Localized(@"bookJoinBookcase", nil) forState:UIControlStateNormal];
        _JRSJBtn.titleLabel.font = kFont(16);
        [_JRSJBtn addTarget:self action:@selector(JoinSJ:) forControlEvents:UIControlEventTouchUpInside];
        [_CellMainView addSubview:_JRSJBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#151515");
            _CellMainView.layer.backgroundColor = [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:1.0].CGColor;
            _CellMainView.layer.cornerRadius = 8;
            _CellMainView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1000].CGColor;
            _CellMainView.layer.shadowOffset = CGSizeMake(0,2);
            
            _NameLab.textColor = HexStringColor(@"#FFFFFF");
            _ZZNameLab.textColor = HexStringColor(@"#707070");
            _BookJJLab.textColor = HexStringColor(@"#FFFFFF");
        }else{
            self.contentView.backgroundColor = HexStringColor(@"#F5F5F5");
            _CellMainView.layer.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0].CGColor;
            _CellMainView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1].CGColor;
            _NameLab.textColor = HexStringColor(@"#333333");
            _ZZNameLab.textColor = HexStringColor(@"#AAAAAA");
            _BookJJLab.textColor = HexStringColor(@"#212121");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    self.CellMainView.frame = CGRectMake(18, 53, LL_ScreenWidth-36, 360);
    
    self.CoverImageV.frame = CGRectMake(42, 24, 84, 113);
    
    self.NameLab.frame = CGRectMake(124, 30, LL_ScreenWidth-142-18, 28);
    
    self.ZZNameLab.frame = CGRectMake(124, 66, LL_ScreenWidth-142-18, 18);
    
    self.BookBQView.frame = CGRectMake(0, 104, LL_ScreenWidth-36, 23);
    
    self.BookJJLab.frame = CGRectMake(24, 171, LL_ScreenWidth-36-48, 100);
    
}

- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.contentView.backgroundColor = HexStringColor(@"#151515");
        _CellMainView.layer.backgroundColor = [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:1.0].CGColor;
        _CellMainView.layer.cornerRadius = 8;
        _CellMainView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1000].CGColor;
        _CellMainView.layer.shadowOffset = CGSizeMake(0,2);
        
        _NameLab.textColor = HexStringColor(@"#FFFFFF");
        _ZZNameLab.textColor = HexStringColor(@"#707070");
        _BookJJLab.textColor = HexStringColor(@"#FFFFFF");
    }else{
        self.contentView.backgroundColor = HexStringColor(@"#F5F5F5");
        _CellMainView.layer.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0].CGColor;
        _CellMainView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.1].CGColor;
        _NameLab.textColor = HexStringColor(@"#333333");
        _ZZNameLab.textColor = HexStringColor(@"#AAAAAA");
        _BookJJLab.textColor = HexStringColor(@"#212121");
    }
    
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",_CellDic[@"_id"]]];
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
            _JRSJBtn.selected = YES;
            [_JRSJBtn setTitle:Localized(@"开始阅读", nil) forState:UIControlStateNormal];
        }else{
            _JRSJBtn.selected = NO;
            [_JRSJBtn setTitle:Localized(@"bookJoinBookcase", nil) forState:UIControlStateNormal];
        }
    }else{
        _JRSJBtn.selected = NO;
        [_JRSJBtn setTitle:Localized(@"bookJoinBookcase", nil) forState:UIControlStateNormal];
    }
    
    [_CoverImageV loadImageWithUrl:[NSString stringWithFormat:@"%@",CellDic[@"cover"]] placeHolder:nil];
    
    self.NameLab.text = [NSString stringWithFormat:@"%@",CellDic[@"title"]];
    
    self.ZZNameLab.text = [NSString stringWithFormat:@"%@·%@",CellDic[@"author"],CellDic[@"cat"]];
    
    [HttpTools getBookDetailsWithParams:@{@"id":[NSString stringWithFormat:@"%@",CellDic[@"_id"]]} success:^(id  _Nonnull json) {
        BookModel *model = json;
        if (model.success) {
            NSString *contentStr = model.longIntro;
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.alignment = NSTextAlignmentJustified;
            paragraphStyle.lineSpacing = 7; // 调整行间距
            NSMutableAttributedString *attStr = [[NSMutableAttributedString alloc] initWithString:contentStr attributes:@{NSFontAttributeName:kFont(14)}];
            [attStr addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#212121") range:NSMakeRange(0, contentStr.length)];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [attStr addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FFFFFF") range:NSMakeRange(0, contentStr.length)];
            }
            [attStr addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, contentStr.length)];
            self.BookJJLab.attributedText = attStr;
            self.BookJJLab.lineBreakMode = NSLineBreakByTruncatingTail;
        }
    } failure:^(NSError * _Nonnull error) {

    }];
    
    NSArray *tags = [[NSString stringWithFormat:@"%@",CellDic[@"tag"]] componentsSeparatedByString:@","];
    for (UIView *view in self.BookBQView.subviews) {
        [view removeFromSuperview];
    }
    if (tags.count == 0) {
        
    } else if (tags.count == 1){
        NSString *firstTag = tags[0];
        UIButton * Fbtn = [[UIButton alloc]init];
        Fbtn.layer.cornerRadius = 12;
        Fbtn.layer.borderWidth = 1;
        Fbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Fbtn setTitle:firstTag forState:UIControlStateNormal];
        Fbtn.titleLabel.font = kFont(12);
        Fbtn.tag = 1;
        [Fbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        Fbtn.frame = CGRectMake((LL_ScreenWidth-namerect.size.width-24-44)/2.0, 0, namerect.size.width+24, 23);
        [Fbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self.BookBQView addSubview:Fbtn];
    } else if (tags.count == 2){
        NSString *firstTag = tags[0];
        UIButton * Fbtn = [[UIButton alloc]init];
        Fbtn.layer.cornerRadius = 12;
        Fbtn.layer.borderWidth = 1;
        Fbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Fbtn setTitle:firstTag forState:UIControlStateNormal];
        Fbtn.titleLabel.font = kFont(12);
        Fbtn.tag = 1;
        [Fbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Fbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];

        NSString *secondTag = tags[1];
        UIButton * Tbtn = [[UIButton alloc]init];
        Tbtn.layer.cornerRadius = 12;
        Tbtn.layer.borderWidth = 1;
        Tbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Tbtn setTitle:secondTag forState:UIControlStateNormal];
        Tbtn.titleLabel.font = kFont(12);
        Tbtn.tag = 2;
        [Tbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Tbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Tnamerect = [secondTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        Fbtn.frame = CGRectMake((LL_ScreenWidth-namerect.size.width-24-Tnamerect.size.width-24-10-44)/2.0, 0, namerect.size.width+24, 23);
        Tbtn.frame = CGRectMake((LL_ScreenWidth-namerect.size.width-24-Tnamerect.size.width-24-10-44)/2.0+namerect.size.width+34, 0, Tnamerect.size.width+24, 23);
        [self.BookBQView addSubview:Fbtn];
        [self.BookBQView addSubview:Tbtn];
    } else if (tags.count == 3){
        NSString *firstTag = tags[0];
        UIButton * Fbtn = [[UIButton alloc]init];
        Fbtn.layer.cornerRadius = 12;
        Fbtn.layer.borderWidth = 1;
        Fbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Fbtn setTitle:firstTag forState:UIControlStateNormal];
        Fbtn.titleLabel.font = kFont(12);
        Fbtn.tag = 1;
        [Fbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Fbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];

        NSString *secondTag = tags[1];
        UIButton * Tbtn = [[UIButton alloc]init];
        Tbtn.layer.cornerRadius = 12;
        Tbtn.layer.borderWidth = 1;
        Tbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Tbtn setTitle:secondTag forState:UIControlStateNormal];
        Tbtn.titleLabel.font = kFont(12);
        Tbtn.tag = 2;
        [Tbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Tbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        
        NSString *threeTag = tags[2];
        UIButton * Threbtn = [[UIButton alloc]init];
        Threbtn.layer.cornerRadius = 12;
        Threbtn.layer.borderWidth = 1;
        Threbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Threbtn setTitle:threeTag forState:UIControlStateNormal];
        Threbtn.titleLabel.font = kFont(12);
        Threbtn.tag = 3;
        [Threbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Threbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Tnamerect = [secondTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Threnamerect = [threeTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGFloat ZCD = namerect.size.width+24+Tnamerect.size.width+24+Threnamerect.size.width+24+20+44;
        Fbtn.frame = CGRectMake((LL_ScreenWidth-ZCD)/2.0, 0, namerect.size.width+24, 23);
        Tbtn.frame = CGRectMake((LL_ScreenWidth-ZCD)/2.0+namerect.size.width+34, 0, Tnamerect.size.width+24, 23);
        Threbtn.frame = CGRectMake((LL_ScreenWidth-ZCD)/2.0+namerect.size.width+34+Tnamerect.size.width+34, 0, Threnamerect.size.width+24, 23);
        
        [self.BookBQView addSubview:Fbtn];
        [self.BookBQView addSubview:Tbtn];
        [self.BookBQView addSubview:Threbtn];
    } else {
        NSString *firstTag = tags[0];
        UIButton * Fbtn = [[UIButton alloc]init];
        Fbtn.layer.cornerRadius = 12;
        Fbtn.layer.borderWidth = 1;
        Fbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Fbtn setTitle:firstTag forState:UIControlStateNormal];
        Fbtn.titleLabel.font = kFont(12);
        Fbtn.tag = 1;
        [Fbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Fbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];

        NSString *secondTag = tags[1];
        UIButton * Tbtn = [[UIButton alloc]init];
        Tbtn.layer.cornerRadius = 12;
        Tbtn.layer.borderWidth = 1;
        Tbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Tbtn setTitle:secondTag forState:UIControlStateNormal];
        Tbtn.titleLabel.font = kFont(12);
        Tbtn.tag = 2;
        [Tbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Tbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        
        NSString *threeTag = tags[2];
        UIButton * Threbtn = [[UIButton alloc]init];
        Threbtn.layer.cornerRadius = 12;
        Threbtn.layer.borderWidth = 1;
        Threbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Threbtn setTitle:threeTag forState:UIControlStateNormal];
        Threbtn.titleLabel.font = kFont(12);
        Threbtn.tag = 3;
        [Threbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Threbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        
        NSString *fourTag = tags[3];
        UIButton * Fourbtn = [[UIButton alloc]init];
        Fourbtn.layer.cornerRadius = 12;
        Fourbtn.layer.borderWidth = 1;
        Fourbtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Fourbtn setTitle:fourTag forState:UIControlStateNormal];
        Fourbtn.titleLabel.font = kFont(12);
        Fourbtn.tag = 4;
        [Fourbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [Fourbtn addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Tnamerect = [secondTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Threnamerect = [threeTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Fnamerect = [fourTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGFloat ZCD = namerect.size.width+24+Tnamerect.size.width+24+Threnamerect.size.width+24+Fnamerect.size.width+24+30+44;
        Fbtn.frame = CGRectMake((LL_ScreenWidth-ZCD)/2.0, 0, namerect.size.width+24, 23);
        Tbtn.frame = CGRectMake((LL_ScreenWidth-ZCD)/2.0+namerect.size.width+34, 0, Tnamerect.size.width+24, 23);
        Threbtn.frame = CGRectMake((LL_ScreenWidth-ZCD)/2.0+namerect.size.width+34+Tnamerect.size.width+34, 0, Threnamerect.size.width+24, 23);
        Fourbtn.frame = CGRectMake((LL_ScreenWidth-ZCD)/2.0+namerect.size.width+34+Tnamerect.size.width+34+Threnamerect.size.width+34, 0, Fnamerect.size.width+24, 23);
        
        [self.BookBQView addSubview:Fbtn];
        [self.BookBQView addSubview:Tbtn];
        [self.BookBQView addSubview:Threbtn];
        [self.BookBQView addSubview:Fourbtn];
    }
}

- (void)ClikcBQBtn:(UIButton *)Btn{
    SJSearchVC *centerVc = [[SJSearchVC alloc] init];
    centerVc.SearchKStr = Btn.titleLabel.text;
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}

- (void)JoinSJ:(UIButton *)sender{
    if (sender.selected) {
        // 打开书籍
        [HttpTools getBookDetailsWithParams:@{@"id":[NSString stringWithFormat:@"%@",_CellDic[@"_id"]]} success:^(id  _Nonnull json) {
            BookModel *model = json;
            if (model.success) {
                if ([model.zt isEqualToString:@"短篇"]) {
                    ShortReadMainViewController * ShortVC= [[ShortReadMainViewController alloc] init];
                    ShortVC.BookID = model._id;
                    ShortVC.LastVCName = @"BookcaseRecommendedTableViewCell";
                    [self.viewController.navigationController pushViewController:ShortVC animated:YES];
                }else{
                    ZYHBookReadViewController *PageVc = [[ZYHBookReadViewController alloc] init];
                    PageVc.ISZhiDingZhangJie = @"No";
                    PageVc.bookDetaModel = model;
                    PageVc.LastVCName = @"BookcaseRecommendedTableViewCell";
                    [self.viewController.navigationController pushViewController:PageVc animated:YES];
                }
            }
        } failure:^(NSError * _Nonnull error) {

        }];
    } else {
        // 加入书架
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",_CellDic[@"_id"]]];
        if (bookRLMObj != nil) {
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.addTime = [[NSDate date] timeIntervalSince1970];
                bookRLMObj.joinbookcase = YES;
            }];
        }else{
            [HttpTools getBookDetailsWithParams:@{@"id":[NSString stringWithFormat:@"%@",_CellDic[@"_id"]]} success:^(id  _Nonnull json) {
                BookModel *model = json;
                if (model.success) {
                    BookDBRLMObject *bookRLMModel = [[BookDBRLMObject alloc] init];
                    [bookRLMModel configWithBookModel:model];
                    bookRLMModel.addTime = [[NSDate date] timeIntervalSince1970];
                    [bookRLMModel joinToBookshelf];
                }
            } failure:^(NSError * _Nonnull error) {

            }];
        }
        
        [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_CellDic[@"_id"]]} Success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                
            }
        } failure:^(NSError * _Nonnull error) {

        }];
    
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"bookJoinToBookshelfTitle", nil) toView:nil];
        sender.selected = !sender.selected;
        [_JRSJBtn setTitle:Localized(@"开始阅读", nil) forState:UIControlStateNormal];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
