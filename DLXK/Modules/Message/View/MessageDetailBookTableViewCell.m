//
//  MessageDetailBookTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/18.
//

#import "MessageDetailBookTableViewCell.h"
#import "UIImageView+WebCache.h"

#import "UserInformationViewController.h"
@implementation MessageDetailBookTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor clearColor];
        
        _headTimeLab = [[UILabel alloc]init];
        _headTimeLab.font = kFont(12);
        _headTimeLab.textColor = HexStringColor(@"#9A9A9A");
        _headTimeLab.textAlignment = 1;
        [self.contentView addSubview:_headTimeLab];
        
        _UserHeadImgView = [[UIImageView alloc]init];
        _UserHeadImgView.layer.cornerRadius = 19;
        _UserHeadImgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_UserHeadImgView];
        _UserHeadImgView.userInteractionEnabled = YES;
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickHeadImg)];
        [self.UserHeadImgView addGestureRecognizer:tap];
        
        _CellCBGView = [[UIView alloc]init];
        _CellCBGView.backgroundColor = [UIColor whiteColor];
//        _CellCBGView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.05].CGColor;
//        _CellCBGView.layer.shadowOffset = CGSizeMake(0,0);
//        _CellCBGView.layer.shadowRadius = 6;
//        _CellCBGView.layer.shadowOpacity = 1;
        _CellCBGView.layer.cornerRadius = 4;
        [self.contentView addSubview:_CellCBGView];
        
        _BookCoverImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:_BookCoverImgView];
        
        _BookNameLab = [[UILabel alloc]init];
        _BookNameLab.font = kFont(16);
        _BookNameLab.textColor = HexStringColor(@"#212121");
        _BookNameLab.numberOfLines = 0;
        [self.contentView addSubview:_BookNameLab];
        
        _BookRemakeLab = [[UILabel alloc]init];
        _BookRemakeLab.font = kFont(12);
        _BookRemakeLab.textColor = HexStringColor(@"#9A9A9A");
        _BookRemakeLab.numberOfLines = 0;
        [self.contentView addSubview:_BookRemakeLab];
        
        self.CellCBGView.userInteractionEnabled = YES;
        UILongPressGestureRecognizer *longPress =
            [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressed:)];
        [self.CellCBGView addGestureRecognizer:longPress];

        UITapGestureRecognizer *textMessageTap =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapTextMessage:)];
        textMessageTap.numberOfTapsRequired = 1;
        textMessageTap.numberOfTouchesRequired = 1;
        [self.CellCBGView addGestureRecognizer:textMessageTap];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _CellCBGView.backgroundColor = HexStringColor(@"#282828");
            _BookRemakeLab.textColor = HexStringColor(@"#848484");
            _BookNameLab.textColor = HexStringColor(@"#FFFFFF");
        }
    }
    return self;
    
}

- (void)tapTextMessage:(UIGestureRecognizer *)gestureRecognizer {
    if ([self.delegate respondsToSelector:@selector(didTapMessageCell:)]) {
        [self.delegate didTapMessageCell:self.DataDic];
    }
}

- (void)longPressed:(id)sender {
    UILongPressGestureRecognizer *press = (UILongPressGestureRecognizer *)sender;
    if (press.state == UIGestureRecognizerStateEnded) {
        return;
    } else if (press.state == UIGestureRecognizerStateBegan) {
        [self.delegate didLongTouchMessageCell:self.DataDic inView:self.CellCBGView];
    }
}


- (void)layoutSubviews{
    [super layoutSubviews];
    
}

- (void)setDataDic:(NSDictionary *)DataDic{
    _DataDic = DataDic;
    
    if ([_DataDic[@"mine"] intValue]==0) {//对方的消息
        if (![[[NSString stringWithFormat:@"%@",_DataDic[@"posted"]] getShowStrFromTimeStamp] isEqualToString:@"刚刚"]) {
            self.headTimeLab.text = [[NSString stringWithFormat:@"%@",_DataDic[@"posted"]] getShowStrFromTimeStamp];
            [self.headTimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(2);
                make.left.equalTo(self.contentView);
                make.width.equalTo(LL_ScreenWidth);
                make.height.equalTo(17);
            }];
            
            [self.UserHeadImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.headTimeLab.mas_bottom).offset(15);
                make.left.equalTo(self.contentView).offset(18);
                make.width.equalTo(38);
                make.height.equalTo(38);
            }];

        }else{
            [self.headTimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(2);
                make.left.equalTo(self.contentView);
                make.width.equalTo(LL_ScreenWidth);
                make.height.equalTo(0);
            }];
            
            [self.UserHeadImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(15);
                make.left.equalTo(self.contentView).offset(18);
                make.width.equalTo(38);
                make.height.equalTo(38);
            }];
        }
        
        
        [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.UserHeadImgView);
            make.left.equalTo(self.contentView).offset(64);
            make.width.equalTo(LL_ScreenWidth-64-48);
            make.height.equalTo(96);
        }];
        
        [self.BookCoverImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(10);
            make.left.equalTo(self.CellCBGView).offset(14);
            make.width.equalTo(57);
            make.height.equalTo(76);
        }];
        
        [self.BookNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(14);
            make.left.equalTo(self.CellCBGView).offset(81);
            make.right.equalTo(self.CellCBGView).offset(-20);
            make.height.equalTo(22);
        }];
        
        [self.BookRemakeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(47);
            make.left.equalTo(self.CellCBGView).offset(81);
            make.right.equalTo(self.CellCBGView).offset(-20);
            make.height.equalTo(35);
        }];
        
        [self.UserHeadImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",_receiverDic[@"avatar"]]]];
    }else{
        if (![[[NSString stringWithFormat:@"%@",_DataDic[@"posted"]] getShowStrFromTimeStamp] isEqualToString:@"刚刚"]) {
            self.headTimeLab.text = [[NSString stringWithFormat:@"%@",_DataDic[@"posted"]] getShowStrFromTimeStamp];
            [self.headTimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(2);
                make.left.equalTo(self.contentView);
                make.width.equalTo(LL_ScreenWidth);
                make.height.equalTo(17);
            }];
            
            [self.UserHeadImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.headTimeLab.mas_bottom).offset(15);
                make.right.equalTo(self.contentView).offset(-18);
                make.width.equalTo(38);
                make.height.equalTo(38);
            }];
        }else{
            [self.headTimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(2);
                make.left.equalTo(self.contentView);
                make.width.equalTo(LL_ScreenWidth);
                make.height.equalTo(0);
            }];
            
            [self.UserHeadImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.contentView).offset(15);
                make.right.equalTo(self.contentView).offset(-18);
                make.width.equalTo(38);
                make.height.equalTo(38);
            }];
        }
        
        [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.UserHeadImgView);
            make.right.equalTo(self.contentView).offset(-64);
            make.width.equalTo(LL_ScreenWidth-64-48);
            make.height.equalTo(96);
        }];
        
        [self.BookCoverImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(10);
            make.left.equalTo(self.CellCBGView).offset(14);
            make.width.equalTo(57);
            make.height.equalTo(76);
        }];
        
        [self.BookNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(14);
            make.left.equalTo(self.CellCBGView).offset(81);
            make.right.equalTo(self.CellCBGView).offset(-20);
            make.height.equalTo(22);
        }];
        
        [self.BookRemakeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(47);
            make.left.equalTo(self.CellCBGView).offset(81);
            make.right.equalTo(self.CellCBGView).offset(-20);
            make.height.equalTo(35);
        }];
        
        [self.UserHeadImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",_mineDic[@"avatar"]]]];
    }
    
    [self.BookCoverImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",_DataDic[@"binfo"][@"cover"]]]];
    self.BookNameLab.text = [NSString stringWithFormat:@"%@",_DataDic[@"binfo"][@"title"]];
    self.BookRemakeLab.text = [NSString stringWithFormat:@"%@",_DataDic[@"binfo"][@"shortIntro"]];
}

- (void)ClickHeadImg{
    if ([_DataDic[@"mine"] intValue]==0) {//对方的消息
        UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
        centerVc.userId = self.CelluserId;
        [self.viewController.navigationController pushViewController:centerVc animated:YES];
    }else{
        
    }
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}
//{
//binfo =             {
//"_id" = 2577;
//author = "\U4e91\U5fc3";
//cat = "\U53e4\U8a00";
//cover = "https://img.dlxk.com/2/0/2577.jpeg";
//followerCount = 168463;
//hcover = "https://img.dlxk.com/2/0/2577-h.jpeg";
//isfree = 0;
//isvip = 1;
//lastchapter = "\U7b2c\U4e09\U767e\U516b\U5341\U4e09\U7ae0 \U70ed\U95f9\U7684\U8fce\U63a5";
//posted = "2021.04.22";
//shortIntro = "\U91cd\U751f\U53d8\U8eab\U767d\U83b2\U82b1\Uff0c\U8ba9\U767d\U83b2\U5a4a\U65e0\U8def\U53ef\U8d70";
//size = "84.4\U4e07";
//tag = "\U91cd\U751f,\U5bab\U6597,\U590d\U4ec7\U8650\U6e23";
//timestamp = 1637591660;
//title = "\U60f9\U541b\U6b22";
//updated = "\U6628\U5929  22:34";
//zt = "\U8fde\U8f7d\U4e2d";
//};
//content = 2577;
//extra = "";
//isread = 0;
//messid = 87005;
//mine = 0;
//posted = 1637640067;
//type = 4;
//}
@end
