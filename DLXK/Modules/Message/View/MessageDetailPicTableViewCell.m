//
//  MessageDetailPicTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/12.
//

#import "MessageDetailPicTableViewCell.h"
#import "UIImageView+WebCache.h"

#import "UserInformationViewController.h"


#import <Photos/Photos.h>
#import "TZImageManager.h"
#import <MobileCoreServices/MobileCoreServices.h>
#import "FLAnimatedImage.h"

typedef void(^MyImageBlock)(UIImage * _Nullable image);

@implementation MessageDetailPicTableViewCell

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
        _CellCBGView.layer.cornerRadius = 7;
        _CellCBGView.layer.masksToBounds = YES;
        [self.contentView addSubview:_CellCBGView];

        _MianImgView = [[UIImageView alloc]init];
        [_CellCBGView addSubview:_MianImgView];
        
        _VideoPlayerImgView = [[UIImageView alloc]init];
        _VideoPlayerImgView.image = [UIImage imageNamed:@"Message_icon_VideoPlayer"];
        [_CellCBGView addSubview:_VideoPlayerImgView];
        
        _VideoTimeLab = [[UILabel alloc]init];
        _VideoTimeLab.font = kFont(9);
        _VideoTimeLab.textColor = [UIColor whiteColor];
        [_MianImgView addSubview:_VideoTimeLab];
        
        self.MianImgView.userInteractionEnabled = YES;
        self.VideoPlayerImgView.userInteractionEnabled = YES;
        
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
        self.VideoTimeLab.textAlignment = 0;
        self.CellCBGView.backgroundColor = [UIColor whiteColor];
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
        NSString * extraStr = [NSString stringWithFormat:@"%@",_DataDic[@"extra"]];
        NSArray *array = [extraStr componentsSeparatedByString:@","];
        if (array.count>1) {
            double ImgW = [NSString stringWithFormat:@"%@",array[0]].doubleValue;
            double ImgH = [NSString stringWithFormat:@"%@",array[1]].doubleValue;
            double MaxH = (LL_ScreenWidth/3.0)*ImgH/ImgW;
            if (ImgW>LL_ScreenWidth/3.0) {
                [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.UserHeadImgView);
                    make.left.equalTo(self.contentView).offset(64);
                    make.width.equalTo(LL_ScreenWidth/3.0);
                    make.height.equalTo(MaxH);
                }];
            }else if (ImgH<50) {
                [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.UserHeadImgView).offset(0);
                    make.left.equalTo(self.contentView).offset(64);
                    make.width.equalTo(60);
                    make.height.equalTo(60);
                }];
            }else{
                [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.UserHeadImgView).offset(0);
                    make.left.equalTo(self.contentView).offset(64);
                    make.width.equalTo(ImgW);
                    make.height.equalTo(ImgH);
                }];
            }
        }else{
            [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.UserHeadImgView).offset(0);
                make.left.equalTo(self.contentView).offset(64);
                make.width.equalTo(148);
                make.height.equalTo(148);
            }];
        }
        [self.UserHeadImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",_receiverDic[@"avatar"]]]];
    }else{
        self.VideoTimeLab.textAlignment = 2;
        self.CellCBGView.backgroundColor = HexStringColor(@"#88AAFF");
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
        NSString * extraStr = [NSString stringWithFormat:@"%@",_DataDic[@"extra"]];
        NSArray *array = [extraStr componentsSeparatedByString:@","];
        if (array.count>1) {
            double ImgW = [NSString stringWithFormat:@"%@",array[0]].doubleValue;
            double ImgH = [NSString stringWithFormat:@"%@",array[1]].doubleValue;
            double MaxH = (LL_ScreenWidth/3.0)*ImgH/ImgW;
            if (ImgW>LL_ScreenWidth/3.0) {
                [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.UserHeadImgView).offset(0);
                    make.right.equalTo(self.contentView).offset(-64);
                    make.width.equalTo(LL_ScreenWidth/3.0);
                    make.height.equalTo(MaxH);
                }];
            }else if (ImgH<50) {
                [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.UserHeadImgView).offset(0);
                    make.right.equalTo(self.contentView).offset(-64);
                    make.width.equalTo(60);
                    make.height.equalTo(60);
                }];
            }else{
                [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.UserHeadImgView).offset(0);
                    make.right.equalTo(self.contentView).offset(-64);
                    make.width.equalTo(ImgW);
                    make.height.equalTo(ImgH);
                }];
            }
        }else{
            [self.CellCBGView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.UserHeadImgView).offset(0);
                make.right.equalTo(self.contentView).offset(-64);
                make.width.equalTo(148);
                make.height.equalTo(148);
            }];
        }
        [self.UserHeadImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",_mineDic[@"avatar"]]]];
    }
    
    [self.MianImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.CellCBGView);
        make.left.equalTo(self.CellCBGView);
        make.width.equalTo(self.CellCBGView);
        make.height.equalTo(self.CellCBGView);
    }];
    
    [self.VideoPlayerImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.CellCBGView);
        make.width.equalTo(40);
        make.height.equalTo(40);
    }];
    
    [self.VideoTimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.CellCBGView);
        make.bottom.equalTo(self.CellCBGView).offset(-2);
        make.width.equalTo(self.CellCBGView).offset(-10);
        make.height.equalTo(13);
    }];
    

    
    if ([[NSString stringWithFormat:@"%@",_DataDic[@"type"]]isEqualToString:@"1"]) {
        self.VideoPlayerImgView.hidden = YES;
        self.VideoTimeLab.text = @"";
        [self.MianImgView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@%@",self.messurl,_DataDic[@"content"]]]];
    }else{
        self.VideoPlayerImgView.hidden = NO;
        NSInteger VideoSC = [self getVideoTimeByUrlString:[NSString stringWithFormat:@"%@%@",self.messurl,_DataDic[@"content"]]];
        if (VideoSC>=60) {
            self.VideoTimeLab.text = [NSString stringWithFormat:@"%ld:%ld",VideoSC/60,VideoSC%60];
        }else{
            if (VideoSC>=10){
                self.VideoTimeLab.text = [NSString stringWithFormat:@"0:%ld",(long)VideoSC];
            }else{
                self.VideoTimeLab.text = [NSString stringWithFormat:@"0:0%ld",(long)VideoSC];
            }
        }
        [self getThumbnailImage:[NSURL fileURLWithPath:[NSString stringWithFormat:@"%@%@",self.messurl,_DataDic[@"content"]]] completion:^(UIImage * _Nullable image) {
            self.MianImgView.image = image;
        }];
        self.MianImgView.image = [self getThumbnailImage:[NSString stringWithFormat:@"%@%@",self.messurl,_DataDic[@"content"]]];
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
//content = "cb/6a/e1/cb6ae13910f1d58b6d5b1c7190101eff.jpg";
//extra = "240,240";
//isread = 0;
//messid = 87039;
//mine = 1;
//posted = 1637654530;
//type = 1;
//}
//{
//content = "40/16/0a/40160ad58b7d46b7d80e93bfc86eefc8.mp4";
//extra = "360.000000,480.000000";
//isread = 0;
//messid = 87083;
//mine = 1;
//posted = 1637657547;
//type = 3;
//}


- (void)getThumbnailImage:(NSURL *)videoURL completion:(MyImageBlock)handler {

    dispatch_async(dispatch_get_global_queue(0, 0), ^{

        AVURLAsset *asset = [[AVURLAsset alloc] initWithURL:videoURL options:nil];
        
        AVAssetImageGenerator *generator = [[AVAssetImageGenerator alloc] initWithAsset:asset];
        
        generator.appliesPreferredTrackTransform = YES;
        
        CMTime time = CMTimeMakeWithSeconds(0.0, 600);
        
        NSError *error = nil;
        
        CMTime actualTime;
        
        CGImageRef imageRef = [generator copyCGImageAtTime:time actualTime:&actualTime error:&error];
        
        UIImage *thumb = [[UIImage alloc] initWithCGImage:imageRef];
        
        CGImageRelease(imageRef);
        
        dispatch_async(dispatch_get_main_queue(), ^{
            handler(thumb);
        });
    });
}

////网络url获取第一帧
- (UIImage*)getThumbnailImage:(NSString*)videoURL{
    AVURLAsset *asset = [[AVURLAsset alloc] initWithURL:[NSURL fileURLWithPath:videoURL] options:nil];

    AVAssetImageGenerator *gen = [[AVAssetImageGenerator alloc] initWithAsset:asset];
    gen.appliesPreferredTrackTransform = YES;

    CMTime time = CMTimeMakeWithSeconds(0.0, 600);

    NSError *error = nil;

    CMTime actualTime;

    CGImageRef image = [gen copyCGImageAtTime:time actualTime:&actualTime error:&error];

    UIImage *thumb = [[UIImage alloc] initWithCGImage:image];

    CGImageRelease(image);

    return thumb;
}


//本地url获取第一帧
- (UIImage *)BenDiShahe_getVideoThumbnail:(NSString *)filePath
{
    NSURL *sourceURL = [NSURL fileURLWithPath:filePath];
    AVAsset *asset = [AVAsset assetWithURL:sourceURL];
    AVAssetImageGenerator *imageGenerator = [[AVAssetImageGenerator alloc]initWithAsset:asset];
    imageGenerator.appliesPreferredTrackTransform = YES;
    CMTime time = CMTimeMake(0, 1);
    NSError *error;
    CGImageRef imageRef = [imageGenerator copyCGImageAtTime:time actualTime:NULL error:&error];
    UIImage *thumbnail = [UIImage imageWithCGImage:imageRef];
    CGImageRelease(imageRef);  // CGImageRef won't be released by ARC
    return thumbnail;
}

- (NSInteger)getVideoTimeByUrlString:(NSString *)urlString {
    NSURL *videoUrl = [NSURL URLWithString:urlString];
    AVURLAsset *avUrl = [AVURLAsset assetWithURL:videoUrl];
    CMTime time = [avUrl duration];
    int seconds = ceil(time.value/time.timescale);
    return seconds;
}
@end
