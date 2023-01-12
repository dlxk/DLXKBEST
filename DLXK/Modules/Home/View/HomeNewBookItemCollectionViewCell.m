//
//  HomeNewBookItemCollectionViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/8/31.
//

#import "HomeNewBookItemCollectionViewCell.h"

@implementation HomeNewBookItemCollectionViewCell

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self)
    {
        self.contentView.backgroundColor = [UIColor whiteColor];
    
        self.CoverBGView = [[UIView alloc]init];
        self.CoverBGView.frame = CGRectMake(18, 0, LL_Scale375Width(47), LL_Scale375Width(63));
        self.CoverBGView.backgroundColor = [UIColor whiteColor];
        self.CoverBGView.layer.cornerRadius = 2;
        [self.contentView addSubview:self.CoverBGView];
        
//        self.CoverBGView.layer.borderWidth = 0.2;
//        self.CoverBGView.layer.borderColor = HexStringColor(@"#EDEDED").CGColor;
        self.CoverBGView.layer.masksToBounds = YES;
        
        self.CoverImageV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, LL_Scale375Width(47), LL_Scale375Width(63))];
        self.CoverImageV.layer.cornerRadius = 2;
        self.CoverImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.CoverImageV];

        self.BookNameL = [[UILabel alloc] initWithFrame:CGRectMake(18+LL_Scale375Width(47)+6, 3, LL_ScreenWidth/2.0-24-LL_Scale375Width(47), 15)];
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookNameL.font = BoldFont(14);
        [self.contentView addSubview:self.BookNameL];
        
//        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), 0, LL_ScaleWidth(130), LL_ScaleWidth(64))];
//        self.BookBQL.textColor = HexStringColor(@"#6C6C6C");
//        self.BookBQL.font = kFont(13);
//        [self.contentView addSubview:self.BookBQL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(18+LL_Scale375Width(47)+6, 23, LL_ScreenWidth/2.0-24-LL_Scale375Width(47), 12)];
        self.BookZZL.textColor = HexStringColor(@"#AAAAAA");
        self.BookZZL.font = kFont(12);
        [self.contentView addSubview:self.BookZZL];
        
        _headTagTitleScrollV = [[UIScrollView alloc]init];
        _headTagTitleScrollV.backgroundColor = [UIColor whiteColor];
        _headTagTitleScrollV.contentSize = CGSizeMake(LL_ScreenWidth/2.0-24-LL_Scale375Width(47), 15);
        _headTagTitleScrollV.contentOffset = CGPointMake(0, 0);
        _headTagTitleScrollV.frame = CGRectMake(18+LL_Scale375Width(47)+6, 48, LL_ScreenWidth/2.0-24-LL_Scale375Width(47), 15);
        [self addSubview:_headTagTitleScrollV];
    }
    
    return self;
}

- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) return;
    
    [_CoverImageV loadImageWithUrl:_model.cover placeHolder:nil];
    _BookNameL.text = _model.title;
    
    NSArray *tags = [_model.tag componentsSeparatedByString:@","];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.CoverBGView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
        self.BookZZL.textColor = HexStringColor(@"#707070");
        _headTagTitleScrollV.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
        self.CoverBGView.backgroundColor = HexStringColor(@"#FFFFFF");
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookZZL.textColor = HexStringColor(@"#AAAAAA");
        _headTagTitleScrollV.backgroundColor = [UIColor whiteColor];
    }
    
    for (UIView *view in self.headTagTitleScrollV.subviews) {
        [view removeFromSuperview];
    }
    if (tags.count == 0) {
//        _BookBQL.text = @"";
    }else{
        NSString * ShowStr = @"";
        NSString * ZJStr;
        double Typewidth = 0;
        for (int i = 0; i<tags.count; i++) {
            ZJStr = [NSString stringWithFormat:@"%@",tags[i]];
            CGRect Newrect = [ZJStr boundingRectWithSize:CGSizeMake(MAXFLOAT, 15) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(9)} context:nil];
            
            if (Newrect.size.width+10<LL_ScreenWidth/2.0-24-LL_Scale375Width(47)-Typewidth) {
                UILabel *NewLab = [[UILabel alloc] init];
                
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                    NewLab.backgroundColor= HexStringColor(@"#3E3D3D");
                    NewLab.textColor = HexStringColor(@"#9F9F9F");
                }else{
                    NewLab.backgroundColor= HexStringColor(@"#F4F4F4");
                    NewLab.textColor = HexStringColor(@"#9F9F9F");
                }
                NewLab.font = kFont(9);
                NewLab.textAlignment = 1;
                NewLab.layer.cornerRadius = 2;
                NewLab.layer.masksToBounds = YES;
                NewLab.text = ZJStr;
                NewLab.frame = CGRectMake(Typewidth, 0, Newrect.size.width+10, 15);
                [self.headTagTitleScrollV addSubview:NewLab];
                Typewidth = Typewidth + Newrect.size.width+10 +4;
            }
//            if (i == 0) {
//                ZJStr = [NSString stringWithFormat:@"%@",tags[i]];
//                ShowStr = ZJStr;
//            }else{
//                ZJStr = [NSString stringWithFormat:@"%@ %@",ShowStr,tags[i]];
//                if (ZJStr.length>7) {
//
//                }else{
//                    ShowStr = ZJStr;
//                }
//            }
        }
//        _BookBQL.text = ShowStr;
    }
    
    _BookZZL.text = _model.author;
}

@end
