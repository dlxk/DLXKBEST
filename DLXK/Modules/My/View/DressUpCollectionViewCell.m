//
//  DressUpCollectionViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import "DressUpCollectionViewCell.h"

@implementation DressUpCollectionViewCell

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self)
    {
        self.contentView.backgroundColor = [UIColor whiteColor];
        CGFloat width = floor((screenWidth - 36 - 42) / 3.0);
        CGFloat height = floor((width) * 109.0/99.0);
        
        self.CoverBGView = [[UIView alloc]init];
        self.CoverBGView.frame = CGRectMake(0, 0, width, height);
        self.CoverBGView.backgroundColor = HexStringColor(@"#F7F7F7");
        self.CoverBGView.layer.cornerRadius = 10;
        self.CoverBGView.layer.masksToBounds = YES;
        [self.contentView addSubview:self.CoverBGView];
        
        self.UserImageV = [[UIImageView alloc]init];
        self.UserImageV.frame = CGRectMake(width/99.0*22.5, height/109.0*27.5, width/99.0*54.0, width/99.0*54.0);
        self.UserImageV.layer.cornerRadius = width/99.0*27.0;
        self.UserImageV.layer.masksToBounds = YES;
        [self.CoverBGView addSubview:self.UserImageV];
        
        self.CoverImageV = [[UIImageView alloc]init];
        [self.CoverBGView addSubview:self.CoverImageV];
        [self.CoverImageV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.UserImageV);
            make.width.equalTo(width/99.0*106.0);
            make.height.equalTo(width/99.0*106.0);
        }];
        

        self.BookNameL = [[UILabel alloc] initWithFrame:CGRectMake(0, height+10, width, 20)];
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookNameL.font = kFont(14);
        self.BookNameL.textAlignment = 0;
        [self.contentView addSubview:self.BookNameL];
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(0, height+32, width, 17)];
        self.BookBQL.textColor = HexStringColor(@"#919394");
        self.BookBQL.font = kFont(12);
        self.BookBQL.textAlignment = 0;
        [self.contentView addSubview:self.BookBQL];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.CoverBGView.backgroundColor = HexStringColor(@"#282828");
            self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
            self.BookBQL.textColor = HexStringColor(@"#919394");
        }
    }
    
    return self;
}

- (void)setDressDic:(NSDictionary *)DressDic{
    _DressDic = DressDic;
    
    [self.UserImageV  loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
    [self.CoverImageV  loadImageWithUrl:[NSString stringWithFormat:@"%@",DressDic[@"url"]] placeHolder:nil];
    
    self.BookNameL.text = [NSString stringWithFormat:@"%@",DressDic[@"name"]];
    
    if ([DressDic[@"expire"] intValue]==0) {
        self.BookBQL.text = [NSString stringWithFormat:@"%@%@",DressDic[@"price"],Localized(@"rechargeXingKongBiTitle", nil)];
        if ([DressDic[@"vip"] intValue]>0) {
            self.BookBQL.text = [NSString stringWithFormat:@"仅VIP%@及以上用户可用",DressDic[@"vip"]];
        }
    }else{
        self.BookBQL.text = [NSString stringWithFormat:@"%@",DressDic[@"expire"]];
    }
    
    
    
//    expire = 0;
//    hid = 14;
//    isused = 0;
//    name = "\U65b0\U5e74\U8d3a\U5c81";
//    price = 500;
//    url = "https://avatar.dlxk.com/headdress/xnh.png";
}

@end
