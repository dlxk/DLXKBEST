//
//  RedEnvelopeDetailTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/1/13.
//

#import "RedEnvelopeDetailTableViewCell.h"
#import "UserInformationViewController.h"
@implementation RedEnvelopeDetailTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _UserImageV = [[UIImageView alloc]init];
        _UserImageV.layer.cornerRadius = 24;
        _UserImageV.layer.masksToBounds = YES;
        [self.contentView addSubview:_UserImageV];
        _UserImageV.userInteractionEnabled = YES;
        
        UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap)];
        [self.UserImageV addGestureRecognizer:Otap];
        
        _LeftTopLab = [[UILabel alloc]init];
        _LeftTopLab.font = kFont(16);
        _LeftTopLab.textColor = HexStringColor(@"#333333");
        [self.contentView addSubview:_LeftTopLab];
        
        _LeftBottomLab = [[UILabel alloc]init];
        _LeftBottomLab.font = kFont(14);
        _LeftBottomLab.textColor = HexStringColor(@"#9A9A9A");
        [self.contentView addSubview:_LeftBottomLab];
        
        _RightTextLab = [[UILabel alloc]init];
        _RightTextLab.font = kFont(16);
        _RightTextLab.textColor = HexStringColor(@"#333333");
        _RightTextLab.textAlignment = 2;
        _RightTextLab.numberOfLines = 0;
        [self.contentView addSubview:_RightTextLab];
        
        _RightSQZJLab  = [[UILabel alloc]init];
        _RightSQZJLab.font = kFont(14);
        _RightSQZJLab.textColor = HexStringColor(@"#FEBD4F");
        _RightSQZJLab.textAlignment = 2;
        _RightSQZJLab.text = Localized(@"手气最佳", nil);
        [self.contentView addSubview:_RightSQZJLab];
        
        [self.RightSQZJLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.RightTextLab.bottom).offset(2);
            make.right.equalTo(self.RightTextLab);
            make.height.equalTo(20);
        }];
        
        _ZJImgView  = [[UIImageView alloc]init];
        _ZJImgView.image = [UIImage imageNamed:@"RedEnvelopeDetail_icon_SQZJ"];
        [self.contentView addSubview:_ZJImgView];
        
        [self.ZJImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.contentView.mas_bottom).offset(-17);
            make.right.equalTo(self.RightSQZJLab.mas_left).offset(-4);
            make.width.equalTo(17);
            make.height.equalTo(14);
        }];
        
        _CelllineView = [[UIView alloc]init];
        _CelllineView.backgroundColor = [UIColor colorWithHexString:@"#F6F6F6"];
        [self.contentView addSubview:_CelllineView];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
            _LeftBottomLab.textColor = HexStringColor(@"#4D4D4D");
            _RightTextLab.textColor = HexStringColor(@"#FFFFFF");
            _RightSQZJLab.textColor = HexStringColor(@"#FEBD4F");
            _CelllineView.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.UserImageV.frame = CGRectMake(18, 14, 44, 44);
    
    self.LeftTopLab.frame = CGRectMake(70, 14, LL_ScreenWidth-102, 22);
    
    self.LeftBottomLab.frame = CGRectMake(70, 38, LL_ScreenWidth-102, 20);
    
    self.RightTextLab.frame = CGRectMake(LL_ScreenWidth-200,14,200-18,22);
        
    self.CelllineView.frame = CGRectMake(18, 71, LL_ScreenWidth-18, 1);
}

- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    
    [_UserImageV loadImageWithUrl:[NSString stringWithFormat:@"%@",CellDic[@"uinfo"][@"avatar"]] placeHolder:nil];
    
    _LeftTopLab.text = [NSString stringWithFormat:@"%@", CellDic[@"uinfo"][@"nick"]];
    
    _LeftBottomLab.text = [NSString stringWithFormat:@"%@",CellDic[@"addtime"]];

    _RightTextLab.text = [NSString stringWithFormat:@"%@%@", CellDic[@"money"],Localized(@"rechargeXingKongBiTitle", nil)];
    
    if ([CellDic[@"luck"] intValue] == 1) {
        _RightSQZJLab.hidden = NO;
        _ZJImgView.hidden = NO;
    }else{
        _RightSQZJLab.hidden = YES;
        _ZJImgView.hidden = YES;
    }
}

- (void)OGItap{
    NSDictionary *binfo = _CellDic[@"uinfo"];
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",binfo[@"uid"]];
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
