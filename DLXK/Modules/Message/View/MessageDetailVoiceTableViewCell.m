//
//  MessageDetailVoiceTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/12.
//

#import "MessageDetailVoiceTableViewCell.h"
#import "UIImageView+WebCache.h"
#import "DPAudioPlayer.h"
#import "UserInformationViewController.h"
#import "FLAnimatedImageView.h"
#import "UIImage+GIF.h"
#import <SDWebImage/UIView+WebCache.h>

@implementation MessageDetailVoiceTableViewCell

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
        _CellCBGView.layer.cornerRadius = 10;
        [self.contentView addSubview:_CellCBGView];

        _CellWView = [[UIView alloc]init];
        _CellWView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_CellWView];
        
        _CellBFImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:_CellBFImgView];
        
        _ZJContentLab = [[UILabel alloc]init];
        _ZJContentLab.font = kFont(14);
        _ZJContentLab.textColor = HexStringColor(@"#3C3C3C");
        _ZJContentLab.numberOfLines = 0;
        [self.contentView addSubview:_ZJContentLab];
        
        _CellRedView = [[UIView alloc]init];
        _CellRedView.backgroundColor = HexStringColor(@"#FF544C");
        _CellRedView.layer.cornerRadius = 5.5;
        _CellRedView.layer.masksToBounds = YES;
        [self.contentView addSubview:_CellRedView];
        
        self.CellCBGView.userInteractionEnabled = YES;
        UILongPressGestureRecognizer *longPress =
            [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressed:)];
        [self.CellCBGView addGestureRecognizer:longPress];

        UITapGestureRecognizer *textMessageTap =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapTextMessage:)];
        textMessageTap.numberOfTapsRequired = 1;
        textMessageTap.numberOfTouchesRequired = 1;
        [self.CellCBGView addGestureRecognizer:textMessageTap];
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
        self.CellCBGView.backgroundColor = [UIColor whiteColor];
        self.CellWView.backgroundColor = [UIColor whiteColor];
        _ZJContentLab.textColor = HexStringColor(@"#212121");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.CellCBGView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.CellWView.backgroundColor = HexStringColor(@"#1F1F1F");
            _ZJContentLab.textColor = HexStringColor(@"#FFFFFF");
        }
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
            make.top.equalTo(self.UserHeadImgView).offset(0);
            make.left.equalTo(self.contentView).offset(64);
            make.width.equalTo(109);
            make.height.equalTo(40);
        }];
        
//        [self.CellWView mas_remakeConstraints:^(MASConstraintMaker *make) {
//            make.top.equalTo(self.UserHeadImgView).offset(8);
//            make.left.equalTo(self.CellCBGView);
//            make.width.equalTo(20);
//            make.height.equalTo(20);
//        }];
        
        [self.CellBFImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(10);
            make.left.equalTo(self.CellCBGView).offset(11);
            make.width.equalTo(26);
            make.height.equalTo(20);
        }];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [self.CellBFImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.CellCBGView).offset(9);
                make.left.equalTo(self.CellCBGView).offset(11);
                make.width.equalTo(23);
                make.height.equalTo(22);
            }];
        }
        
        
        
        self.ZJContentLab.textAlignment = 0;
        [self.ZJContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView);
            make.left.equalTo(self.CellCBGView).offset(11+26+6);
            make.width.equalTo(55);
            make.height.equalTo(40);
        }];
        
        [self.CellRedView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView);
            make.left.equalTo(self.CellCBGView.mas_right).offset(10);
            make.width.equalTo(11);
            make.height.equalTo(11);
        }];
        
        [self.UserHeadImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",_receiverDic[@"avatar"]]]];
        self.CellBFImgView.image = [UIImage imageNamed:@"Mess_icon_BlackVoice"];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.CellBFImgView.image = [UIImage imageNamed:@"Mess_icon_BlackVoice_Dark"];
        }
        if ([[NSString stringWithFormat:@"%@''",_DataDic[@"extra"]] intValue] >= 30) {
            [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.UserHeadImgView).offset(0);
                make.left.equalTo(self.contentView).offset(64);
                make.width.equalTo(128);
                make.height.equalTo(40);
            }];
        }else{
            [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.UserHeadImgView).offset(0);
                make.left.equalTo(self.contentView).offset(64);
                make.width.equalTo(84+([[NSString stringWithFormat:@"%@''",_DataDic[@"extra"]] intValue]/30.0*24));
                make.height.equalTo(40);
            }];
        }
    }else{
        self.CellCBGView.backgroundColor = HexStringColor(@"#5A7DF6");
        self.CellWView.backgroundColor = HexStringColor(@"#5A7DF6");
        _ZJContentLab.textColor = [UIColor whiteColor];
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
            make.top.equalTo(self.UserHeadImgView).offset(0);
            make.right.equalTo(self.contentView).offset(-64);
            make.width.equalTo(109);
            make.height.equalTo(40);
        }];
        
//        [self.CellWView mas_remakeConstraints:^(MASConstraintMaker *make) {
//            make.top.equalTo(self.UserHeadImgView).offset(8);
//            make.right.equalTo(self.CellCBGView);
//            make.width.equalTo(20);
//            make.height.equalTo(20);
//        }];
        
        [self.CellBFImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView).offset(10);
            make.right.equalTo(self.CellCBGView).offset(-11);
            make.width.equalTo(26);
            make.height.equalTo(20);
        }];
        
        
        
        
        self.ZJContentLab.textAlignment = 2;
        [self.ZJContentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView);
            make.right.equalTo(self.CellCBGView).offset(-11-26-6);
            make.width.equalTo(55);
            make.height.equalTo(40);
        }];
        
        [self.CellRedView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.CellCBGView);
            make.right.equalTo(self.CellCBGView.mas_left).offset(-10);
            make.width.equalTo(11);
            make.height.equalTo(11);
        }];
        self.CellRedView.hidden = YES;
        [self.UserHeadImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",_mineDic[@"avatar"]]]];
        self.CellBFImgView.image = [UIImage imageNamed:@"Mess_icon_WVoice"];
        
        if ([[NSString stringWithFormat:@"%@''",_DataDic[@"extra"]] intValue] >= 30) {
            [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.UserHeadImgView).offset(0);
                make.right.equalTo(self.contentView).offset(-64);
                make.width.equalTo(128);
                make.height.equalTo(40);
            }];
        }else{
            [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.UserHeadImgView).offset(0);
                make.right.equalTo(self.contentView).offset(-64);
                make.width.equalTo(84+([[NSString stringWithFormat:@"%@''",_DataDic[@"extra"]] intValue]/30.0*24));
                make.height.equalTo(40);
            }];
        }
    }
    
    self.ZJContentLab.text = [NSString stringWithFormat:@"%@''",_DataDic[@"extra"]];
    
    if ([[NSString stringWithFormat:@"%@",_DataDic[@"isread"]] isEqualToString:@"0"]) {
        self.CellRedView.hidden = YES;
    }
}

- (void)StatGif{
    if ([_DataDic[@"mine"] intValue]==0) {//对方的消息
        self.CellBFImgView.hidden = YES;
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.CellBFGifImgView  removeFromSuperview];
            NSString *filePath = [[NSBundle bundleWithPath:[[NSBundle mainBundle] bundlePath]] pathForResource:@"YuYingHei" ofType:@"gif"];
            NSData *imageData = [NSData dataWithContentsOfFile:filePath];
            self.CellBFGifImgView = [UIImageView imageViewWithGIFData:imageData];
            [self.CellCBGView addSubview:self.CellBFGifImgView];
            [self.CellBFGifImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.CellCBGView).offset(10);
                make.left.equalTo(self.CellCBGView).offset(11);
                make.width.equalTo(26);
                make.height.equalTo(20);
            }];
        });
    }else{
        self.CellBFImgView.hidden = YES;
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.CellBFGifImgView  removeFromSuperview];
            NSString *BaifilePath = [[NSBundle bundleWithPath:[[NSBundle mainBundle] bundlePath]] pathForResource:@"YuYingBai" ofType:@"gif"];
            NSData *BaiimageData = [NSData dataWithContentsOfFile:BaifilePath];
            self.CellBFGifImgView = [UIImageView imageViewWithGIFData:BaiimageData];
            [self.CellCBGView addSubview:self.CellBFGifImgView];
            [self.CellBFGifImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.CellCBGView).offset(10);
                make.right.equalTo(self.CellCBGView).offset(-11);
                make.width.equalTo(26);
                make.height.equalTo(20);
            }];
        });
    }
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
//content = "57/a1/69/57a169895aa0f1a671aee6e6aa36b200.mp3";
//extra = "";
//isread = 0;
//messid = 87795;
//mine = 1;
//posted = 1637822768;
//type = 2;
//}
@end
