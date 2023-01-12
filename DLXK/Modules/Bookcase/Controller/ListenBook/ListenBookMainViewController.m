//
//  ListenBookMainViewController.m
//  DLXK
//
//  Created by dlxk on 2021/12/8.
//

#import "ListenBookMainViewController.h"
#import "AppDelegate.h"
#import "BookReadRecordDBRLMObject.h"

#import <AVFoundation/AVFoundation.h>
#import <MediaPlayer/MediaPlayer.h>
#import "GKTimer.h"

#import "UIImage+GIF.h"
#import <SDWebImage/UIView+WebCache.h>

#import "ListenDanXuanTableViewCell.h"
#import "ListenDownloadTableViewCell.h"

#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKShareKit/FBSDKShareKit.h>
#import <TencentOpenAPI/TencentOAuth.h> //导入头文件
#import "WXApi.h"
#import "WXApiManager.h"
#import "WeiboSDK.h"
#import "QQShareManager.h"

#import "ListenMyDownloadViewController.h"
#import "BulkSubscriptionViewController.h"
#import "ListenBookChooseDownloadViewController.h"
#import "ZYHBookReadViewController.h"

#import "LSYSubscribeModel.h"

#import <AudioToolbox/AudioToolbox.h>
#import <UIKit/UIFeedbackGenerator.h>

@interface ListenBookMainViewController ()<UITableViewDelegate,UITableViewDataSource,FBSDKSharingDelegate,GKAudioPlayerDelegate,UIPickerViewDelegate,UIPickerViewDataSource,GKDownloadManagerDelegate,ListenDownloadTableViewCellDelegate>
@property (nonatomic, strong)UIImageView * HeadBgImgView;

@property (nonatomic, strong) UIButton *HeadNavigationBackButton;
@property (nonatomic, strong) UIButton *HeadNavigationRightMoreButton;

@property (nonatomic, strong) UIView *FXView;
@property (nonatomic, strong) UIView *FXToFriendView;

@property (nonatomic, strong) UIImageView *BookCoverView;
@property (nonatomic, strong) UILabel *BookNameLab;
@property (nonatomic, strong) UILabel *BookAuthorLab;

@property (nonatomic, strong) UIView *HUDUView;
@property (nonatomic, strong) UILabel *BookNowChapterNameLab;

@property (nonatomic, strong) UIView *BFJDView;
@property (nonatomic, strong) UISlider *BFJDslider;
@property (nonatomic, strong) UILabel *NowTimeLab;
@property (nonatomic, strong) UILabel *AllTimeLab;

@property (nonatomic, strong) UIView *PlayerKZQView;
@property (nonatomic, strong) UIButton *houtuiBtn;
@property (nonatomic, strong) UIButton *LastChapterBtn;
@property (nonatomic, strong) UIButton *VoicePlayerBtn;
@property (nonatomic, strong) UIButton *NextChapterBtn;
@property (nonatomic, strong) UIButton *qianjinBtn;

@property (nonatomic, strong) UIButton *BoDownloadBtn;
@property (nonatomic, strong) UIButton *JoinBoocaseBtn;
@property (nonatomic, strong) UIButton *BoClockBtn;
@property (nonatomic, strong) UIButton *BoSpeedBtn;
@property (nonatomic, strong) UIButton *BoMuLuBtn;

@property (nonatomic, strong) UIImageView *BoJoinBoocaseImgV;
@property (nonatomic, strong) UIImageView *BoClockImgV;

@property (nonatomic, strong) UILabel *BoJoinBoocaseLab;
@property (nonatomic, strong) UILabel *BoClockLab;
@property (nonatomic, strong) UILabel *BoSpeedLab;
@property (nonatomic, strong) UILabel *BoMuLuLab;

@property (nonatomic, strong) UIView *YinYuanView;
@property (nonatomic, strong) UILabel *BoYinYuanLab;
@property (nonatomic, strong) UIButton *BoLookYuanWenBtn;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIView *PopTabListBgView;
@property (nonatomic, strong) UIButton *PopTabLeftBtn;
@property (nonatomic, strong) UILabel *PopTitleLab;

@property (nonatomic, strong) UILabel *ZXLab;
@property (nonatomic, strong) UIImageView *ZXDXImgView;
@property (nonatomic, strong) UIButton *PopTabRightBtn;

@property (nonatomic, strong) UIView *TableViewHeadView;
@property (nonatomic, strong) UILabel *MuLuNumLab;
@property (nonatomic, strong) UIButton *GoBulkSubscriptionBtn;
@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, copy) NSString *TableViewShowType;

@property (nonatomic, strong) UIView *PopTabListBottomView;
@property (nonatomic, strong) UIButton *PopCloseBtn;
@property (nonatomic, strong) UIButton *PopDowloadBtn;
@property (nonatomic, strong) UIView *PopGoDowloadCenterView;
@property (nonatomic, strong) UILabel *PopDowloadListNumLab;
@property (nonatomic, strong) UIButton *PopGoDowloadCenterBtn;

@property (nonatomic, strong) UIButton *buyCurrentChapterBtn;
@property (nonatomic, strong) UIButton *OpenZDDYBtn;

@property (nonatomic, strong) NSMutableArray *DownloadTableAry;//下载
@property (nonatomic, strong) NSMutableArray *ClcokTableAry;//定时
@property (nonatomic, strong) NSMutableArray *SpeedTableAry;//语速
@property (nonatomic, strong) NSMutableArray *MuLuTableAry;//目录
@property (nonatomic, assign) BOOL descSorted;

@property (nonatomic, strong) UIView *PopSpeedBottomView;
@property (nonatomic, strong) NSMutableArray *SpeedBgAry;//语速红点
@property (nonatomic, strong) UISlider *SpeedSlider;

@property (nonatomic, strong) BookChapterListModel *listModel;

@property (nonatomic, strong) UIView *PopChooseZDYTimeBgView;
@property (nonatomic, strong) UIPickerView *pickerView;
@property (nonatomic, strong) NSArray *dataSouce;
@property (nonatomic, assign) long                  XiaoShi;
@property (nonatomic, assign) long                  FenZhong;

@property (nonatomic, assign) int                  SYZJNum;     // 在听完本章后 剩余的章节数量
@property (nonatomic, assign) long                  DJSNum;     // 在听完本章后 剩余的章节数量

@property (nonatomic, assign) BOOL                  isAutoPlay;     // 是否自动播放，用于切换歌曲
@property (nonatomic, assign) BOOL                  isDraging;      // 是否正在拖拽进度条
@property (nonatomic, assign) BOOL                  isSeeking;      // 是否在快进快退，锁屏时操作
@property (nonatomic, assign) BOOL                  isChanged;      // 是否正在切换歌曲，点击上一曲下一曲按钮
@property (nonatomic, assign) BOOL                  isCoverScroll;  // 是否转盘在滑动
@property (nonatomic, assign) BOOL                  isPaused;       // 是否点击暂停
@property (nonatomic, assign) BOOL                  isInterrupt;    // 是否被打断

@property (nonatomic, assign) NSTimeInterval        duration;       // 总时间
@property (nonatomic, assign) NSTimeInterval        currentTime;    // 当前时间
@property (nonatomic, assign) NSTimeInterval        positionTime;   // 锁屏时的滑杆时间

@property (nonatomic, strong) NSTimer               *seekTimer;     // 快进、快退定时器
@property (nonatomic, assign) BOOL                  ifNowPlay;      // 是否立即播放
@property (nonatomic, assign) float                 toSeekProgress; // 之前的观看seek进度

@property (nonatomic, strong) NSTimer       *playTimer;
@end

@implementation ListenBookMainViewController

+ (instancetype)sharedInstance {
    static ListenBookMainViewController *playerVC = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        playerVC = [ListenBookMainViewController new];
    });
    return playerVC;
}

#pragma mark - Life Cycle
- (instancetype)init {
    if (self = [super init]) {
        self.HeadBgImgView = [[UIImageView alloc]init];
//        self.HeadBgImgView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScaleHeight(373));
//        self.HeadBgImgView.frame = CGRectMake(0, -80, LL_ScreenWidth, LL_ScreenHeight+160);
        self.HeadBgImgView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [self.view addSubview:self.HeadBgImgView];
        
        UIView * GaryView = [[UIView alloc]init];
        GaryView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        GaryView.backgroundColor = HexStringColor(@"#000000");
        GaryView.alpha = 0.36;
        [self.HeadBgImgView addSubview:GaryView];
        
        _HeadNavigationBackButton = [[UIButton alloc]init];
        _HeadNavigationBackButton.frame = CGRectMake(9, LL_StatusBarHeight, 44, 44);
        [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"Listen_icon_TopLeftBtn"] forState:UIControlStateNormal];
        [_HeadNavigationBackButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_HeadNavigationBackButton];
        
        _HeadNavigationRightMoreButton = [[UIButton alloc]init];
        _HeadNavigationRightMoreButton.frame = CGRectMake(LL_ScreenWidth-8-44, LL_StatusBarHeight, 44, 44);
        [_HeadNavigationRightMoreButton setImage:[UIImage imageNamed:@"Listen_icon_TopRightBtn"] forState:UIControlStateNormal];
        [_HeadNavigationRightMoreButton addTarget:self action:@selector(OpenFX) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_HeadNavigationRightMoreButton];
        
        _BookCoverView = [[UIImageView alloc]init];
        _BookCoverView.frame = CGRectMake(LL_ScreenWidth/2.0-LL_ScaleHeight(62.5), LL_ScaleHeight(106), LL_ScaleHeight(125), LL_ScaleHeight(169));
        _BookCoverView.layer.cornerRadius = LL_ScaleHeight(9.12);
        _BookCoverView.layer.masksToBounds = YES;
        [self.view addSubview:self.BookCoverView];
        
        _BookNameLab = [[UILabel alloc]init];
        _BookNameLab.frame = CGRectMake(0, LL_ScaleHeight(287), LL_ScreenWidth, LL_ScaleHeight(28));
        _BookNameLab.font = SemiboldFont(20);
        _BookNameLab.adjustsFontSizeToFitWidth = YES;
        _BookNameLab.textColor = HexStringColor(@"#FFFFFF");
        _BookNameLab.textAlignment = 1;
        [self.view addSubview:_BookNameLab];
        
        _BookAuthorLab = [[UILabel alloc]init];
        _BookAuthorLab.frame = CGRectMake(0, LL_ScaleHeight(319), LL_ScreenWidth, LL_ScaleHeight(20));
        _BookAuthorLab.font = kFont(14);
        _BookAuthorLab.adjustsFontSizeToFitWidth = YES;
        _BookAuthorLab.textColor = HexStringColor(@"#FFFFFF");
        _BookAuthorLab.textAlignment = 1;
        [self.view addSubview:_BookAuthorLab];

        self.currentDingShi = Localized(@"不开启", nil);
        self.currentYuSu = Localized(@"1.0倍数", nil);
        [self setupUI];
        
        [self RequestTTSPer];

//        [self.coverView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showLyricView)]];
//        [self.lyricView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showCoverView)]];
    }
    return self;
}

#pragma mark - Public Methods
- (void)initialData {
    [GKWYMusicTool hidePlayBtn];
    [self RequestTTSPer];
}
//将外界传入的值赋值
- (void)setPlayBook:(BookModel *)bookModel{
    self.bookDetaModel = bookModel;
    
    _HeadBgImgView.contentMode = UIViewContentModeScaleAspectFill;
    [_HeadBgImgView sd_setImageWithURL:[NSURL URLWithString:bookModel.cover] placeholderImage:[UIColorFromRGB(0xE2E2E2) createImage] options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
        if (!image) {
            self.HeadBgImgView.image = [[self mainColorOfImage:image] createImage];
        }else{
            self.HeadBgImgView.image = [[self mainColorOfImage:image] createImage];
        }
    }];
    
//    _HeadBgImgView.contentMode = UIViewContentModeScaleAspectFill;
    _HeadBgImgView.layer.masksToBounds = YES;
//    [_HeadBgImgView sd_setImageWithURL:[NSURL URLWithString:bookModel.cover] placeholderImage:[UIColorFromRGB(0xE2E2E2) createImage] options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
//        dispatch_async(dispatch_get_global_queue(0, 0), ^{
//                CIContext *context = [CIContext contextWithOptions:nil];
//                CIImage *ciImage = [CIImage imageWithCGImage:image.CGImage];
//                CIFilter *filter = [CIFilter filterWithName:@"CIGaussianBlur"];
//                [filter setValue:ciImage forKey:kCIInputImageKey];
//                //设置模糊程度
//                [filter setValue:@50.0f forKey: @"inputRadius"];
//                CIImage *result = [filter valueForKey:kCIOutputImageKey];
//                CGRect frame = [ciImage extent];
//                NSLog(@"%f,%f,%f,%f",frame.origin.x,frame.origin.y,frame.size.width,frame.size.height);
//                CGImageRef outImage = [context createCGImage: result fromRect:ciImage.extent];
//                UIImage * blurImage = [UIImage imageWithCGImage:outImage];
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    self.HeadBgImgView.image = blurImage;
//                });
//            });
//    }];
    
    [self.BookCoverView loadImageWithUrl:bookModel.cover placeHolder:@"cover_defaultW108"];
    [GKWYMusicTool SetCoverImg:bookModel.cover];
    _BookNameLab.text = bookModel.title;
    _BookAuthorLab.text = [NSString stringWithFormat:@"%@",bookModel.author];
    
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.bookDetaModel._id];
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
            self.BoJoinBoocaseLab.text = Localized(@"bookJoinToBookshelfTitle", nil);
            self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boHasJoinedBook"];
            self.BoJoinBoocaseLab.alpha = 0.44;
        }else{
            self.BoJoinBoocaseLab.text = Localized(@"bookJoinBookcase", nil);
            self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boJoinBookCase"];
            self.BoJoinBoocaseLab.alpha = 0.88;
        }
    }else{
        self.BoJoinBoocaseLab.text = Localized(@"bookJoinBookcase", nil);
        self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boJoinBookCase"];
        self.BoJoinBoocaseLab.alpha = 0.88;
    }
    
//    [_HUDUView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:12];

    self.ISZhiDingZhangJie = NO;
    [self RequestCatalogue];
    
}

/**
 播放指定位置的音乐

 @param bookModel 书籍信息
 @param bookChapterModel 指定章节
 */
- (void)playWithBookModel:(BookModel *)bookModel andBookChapterDetailsModel:(BookChapterDetailsModel *)bookChapterModel{
    self.bookDetaModel = bookModel;
    self.bookChapterDetail = bookChapterModel;
    
    _HeadBgImgView.contentMode = UIViewContentModeScaleAspectFill;
    [_HeadBgImgView sd_setImageWithURL:[NSURL URLWithString:bookModel.cover] placeholderImage:[UIColorFromRGB(0xE2E2E2) createImage] options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
        if (!image) {
            self.HeadBgImgView.image = [[self mainColorOfImage:image] createImage];
        }else{
            self.HeadBgImgView.image = [[self mainColorOfImage:image] createImage];
        }
    }];
    
//    _HeadBgImgView.contentMode = UIViewContentModeScaleAspectFill;
    _HeadBgImgView.layer.masksToBounds = YES;
//    [_HeadBgImgView sd_setImageWithURL:[NSURL URLWithString:bookModel.cover] placeholderImage:[UIColorFromRGB(0xE2E2E2) createImage] options:SDWebImageRetryFailed completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
//        dispatch_async(dispatch_get_global_queue(0, 0), ^{
//                CIContext *context = [CIContext contextWithOptions:nil];
//                CIImage *ciImage = [CIImage imageWithCGImage:image.CGImage];
//                CIFilter *filter = [CIFilter filterWithName:@"CIGaussianBlur"];
//                [filter setValue:ciImage forKey:kCIInputImageKey];
//                //设置模糊程度
//                [filter setValue:@30.0f forKey: @"inputRadius"];
//                CIImage *result = [filter valueForKey:kCIOutputImageKey];
//                CGRect frame = [ciImage extent];
//                NSLog(@"%f,%f,%f,%f",frame.origin.x,frame.origin.y,frame.size.width,frame.size.height);
//                CGImageRef outImage = [context createCGImage: result fromRect:ciImage.extent];
//                UIImage * blurImage = [UIImage imageWithCGImage:outImage];
//                dispatch_async(dispatch_get_main_queue(), ^{
//                    self.HeadBgImgView.image = blurImage;
//                });
//            });
//    }];
    
    [self.BookCoverView loadImageWithUrl:bookModel.cover placeHolder:@"cover_defaultW108"];
    [GKWYMusicTool SetCoverImg:bookModel.cover];
    _BookNameLab.text = bookModel.title;
    _BookAuthorLab.text = [NSString stringWithFormat:@"%@",bookModel.author];
    
//    [_HUDUView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:12];
    
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.bookDetaModel._id];
    if (bookRLMObj != nil) {
        if (bookRLMObj.joinbookcase) {
            self.BoJoinBoocaseLab.text = Localized(@"bookJoinToBookshelfTitle", nil);
            self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boHasJoinedBook"];
            self.BoJoinBoocaseLab.alpha = 0.44;
        }else{
            self.BoJoinBoocaseLab.text = Localized(@"bookJoinBookcase", nil);
            self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boJoinBookCase"];
            self.BoJoinBoocaseLab.alpha = 0.88;
        }
    }else{
        self.BoJoinBoocaseLab.text = Localized(@"bookJoinBookcase", nil);
        self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boJoinBookCase"];
        self.BoJoinBoocaseLab.alpha = 0.88;
    }
    
    

    self.ISZhiDingZhangJie = YES;
    [self RequestCatalogue];
}

- (void)playMusic {
    // 首先检查网络状态
    NSString *networkState = [GKWYMusicTool networkState];
    if ([networkState isEqualToString:@"none"]) {
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"网络连接失败", nil) toView:self.view];
        // 设置播放状态为暂停
        [_VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterPlayer"] forState:UIControlStateNormal];
        return;
    }else {
        if (!kPlayer.playUrlStr) { // 没有播放地址
            // 需要重新请求
            [self RequestCatalogue];
        }else {
            if (kPlayer.playerState == GKAudioPlayerStateStopped) {
                [kPlayer play];
                if ([self.currentYuSu isEqualToString:Localized(@"0.5倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:0.5];
                }else if ([self.currentYuSu isEqualToString:Localized(@"0.75倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:0.75];
                }else if ([self.currentYuSu isEqualToString:Localized(@"1.0倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.0];
                }else if ([self.currentYuSu isEqualToString:Localized(@"1.5倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.25];
                }else if ([self.currentYuSu isEqualToString:Localized(@"2.0倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.5];
                }else if ([self.currentYuSu isEqualToString:Localized(@"2.5倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.75];
                }else if ([self.currentYuSu isEqualToString:Localized(@"3.0倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:2.0];
                }
            }else if (kPlayer.playerState == GKAudioPlayerStatePaused) {
                [kPlayer resume];
            }else {
                [kPlayer play];
                if ([self.currentYuSu isEqualToString:Localized(@"0.5倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:0.5];
                }else if ([self.currentYuSu isEqualToString:Localized(@"0.75倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:0.75];
                }else if ([self.currentYuSu isEqualToString:Localized(@"1.0倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.0];
                }else if ([self.currentYuSu isEqualToString:Localized(@"1.5倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.25];
                }else if ([self.currentYuSu isEqualToString:Localized(@"2.0倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.5];
                }else if ([self.currentYuSu isEqualToString:Localized(@"2.5倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:1.75];
                }else if ([self.currentYuSu isEqualToString:Localized(@"3.0倍数", nil)]) {
                    [kPlayer setPlayerPlayRate:2.0];
                }
            }
        }
    }
}

- (void)pauseMusic {
    [kPlayer pause];
}

- (void)stopMusic {
    [kPlayer stop];
}

- (void)playNextMusic {
    // 播放
    if (self.playStyle == GKWYPlayerPlayStyleLoop) {//循环
        NSArray *musicList = self.MuLuTableAry;
        __block NSUInteger currentIndex = 0;
        [musicList enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                currentIndex = idx;
                *stop = YES;
            }
        }];
        [self playNextMusicWithIndex:currentIndex];
    }else if (self.playStyle == GKWYPlayerPlayStyleOne) {//听完本章后
        if (self.isAutoPlay) {  // 判断是不是循环播放自动播放完毕
            if (self.SYZJNum > 0) {
                self.SYZJNum = self.SYZJNum - 1;
                __block NSUInteger currentIndex = 0;
                [self.MuLuTableAry enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    if ([obj.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                        currentIndex = idx;
                        *stop = YES;
                    }
                }];
                [self playNextMusicWithIndex:currentIndex];
            }else{
                [self pauseMusic];
                self.playStyle = GKWYPlayerPlayStyleLoop;
                self.BoClockImgV.alpha = 1;
                self.BoClockLab.alpha = 1;
                self.BoClockLab.text = Localized(@"定时", nil);
            }
        }else {  // 循环播放切换歌曲
            self.playStyle = GKWYPlayerPlayStyleLoop;
            
            self.BoClockImgV.alpha = 1;
            self.BoClockLab.alpha = 1;
            self.BoClockLab.text = Localized(@"定时", nil);
            __block NSUInteger currentIndex = 0;
            [self.MuLuTableAry enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([obj.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                    currentIndex = idx;
                    *stop = YES;
                }
            }];
            [self playNextMusicWithIndex:currentIndex];
        }
    }else {//规定时间播放
        if (self.DJSNum > 0) {
            __block NSUInteger currentIndex = 0;
            [self.MuLuTableAry enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([obj.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                    currentIndex = idx;
                    *stop = YES;
                }
            }];
            [self playNextMusicWithIndex:currentIndex];
        }else{
            [self pauseMusic];
            self.playStyle = GKWYPlayerPlayStyleLoop;

            self.BoClockImgV.alpha = 1;
            self.BoClockLab.alpha = 1;
            self.BoClockLab.text = Localized(@"定时", nil);
        }
    }
}

- (void)playNextMusicWithIndex:(NSInteger)index {
    if (self.MuLuTableAry.count>0) {
        if (index < self.MuLuTableAry.count - 1) {
            index ++;
        }else {
    //        index = 0;
        }
        if (index == 0) {
            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterUnClick"] forState:UIControlStateNormal];
            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
        }else if(index == self.MuLuTableAry.count-1) {
            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterUnClick"] forState:UIControlStateNormal];
        }else{
            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
        }

        // 切换到下一首
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            BookChapterDetailsModel * TableMo = self.MuLuTableAry[index];
            [self playWithBookModel:self.bookDetaModel andBookChapterDetailsModel:TableMo];
        });
    }
}
//上一首
- (void)playPrevMusic {

    // 播放
    if (self.playStyle == GKWYPlayerPlayStyleLoop) {
        __block NSUInteger currentIndex = 0;
        [self.MuLuTableAry enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                currentIndex = idx;
                *stop = YES;
            }
        }];
        [self playPrevMusicWithIndex:currentIndex];

    }else if (self.playStyle == GKWYPlayerPlayStyleOne) {
        self.playStyle = GKWYPlayerPlayStyleLoop;

        self.BoClockImgV.alpha = 1;
        self.BoClockLab.alpha = 1;
        self.BoClockLab.text = Localized(@"定时", nil);
        __block NSUInteger currentIndex = 0;
        [self.MuLuTableAry enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                currentIndex = idx;
                *stop = YES;
            }
        }];

        [self playPrevMusicWithIndex:currentIndex];
    }else {
        if (self.DJSNum > 0) {
            __block NSUInteger currentIndex = 0;
            [self.MuLuTableAry enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([obj.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                    currentIndex = idx;
                    *stop = YES;
                }
            }];
            [self playPrevMusicWithIndex:currentIndex];
        }else{
            [self pauseMusic];
            self.playStyle = GKWYPlayerPlayStyleLoop;

            self.BoClockImgV.alpha = 1;
            self.BoClockLab.alpha = 1;
            self.BoClockLab.text = Localized(@"定时", nil);
        }
    }
}

- (void)playPrevMusicWithIndex:(NSInteger)index {
    if (self.MuLuTableAry.count>0) {
        // 列表已经打乱顺序，直接播放上一首一首即可
        if (index > 0) {
            index --;
        }else if (index == 0) {
    //        index = self.MuLuTableAry.count - 1;
        }
        if (index == 0) {
            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterUnClick"] forState:UIControlStateNormal];
            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
        }else if(index == self.MuLuTableAry.count-1) {
            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterUnClick"] forState:UIControlStateNormal];
        }else{
            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
        }
        // 切换到下一首
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            BookChapterDetailsModel * TableMo = self.MuLuTableAry[index];
            [self playWithBookModel:self.bookDetaModel andBookChapterDetailsModel:TableMo];
        });
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    KDownloadManager.delegate = self;
    [(NavigationViewController *)(self.navigationController) UpdateColor];
    [GKWYMusicTool hidePlayBtn];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
//    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    
    KDownloadManager.delegate = nil;
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    
    [GKWYMusicTool showPlayBtn];
    [GKWYMusicTool SetCoverImg:self.bookDetaModel.cover];
}

- (void)dealloc {
    [self removeNotifications];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    
    NSLog(@"didReceiveMemoryWarning");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    
    // 添加通知
    [self addNotifications];
    // 设置播放器的代理
    kPlayer.delegate                = self;
    
    // 锁屏控制(这里只能设置一次，多次设置事件也会调用多次)
    [self setupLockScreenControlInfo];
     
    // Do any additional setup after loading the view.
}

#pragma mark - Private Methods
- (void)setupUI {
//    _HUDUView = [[UIView alloc]init];
//    _HUDUView.backgroundColor = [UIColor whiteColor];
//    _HUDUView.frame = CGRectMake(0, LL_ScaleHeight(325), LL_ScreenWidth, LL_ScaleHeight(369));
//    [self.view addSubview:_HUDUView];
    
    _BookNowChapterNameLab = [[UILabel alloc]init];
    _BookNowChapterNameLab.frame = CGRectMake(18, LL_ScaleHeight(349), LL_ScreenWidth-36, 22);
    _BookNowChapterNameLab.font = kFont(16);
    _BookNowChapterNameLab.adjustsFontSizeToFitWidth = YES;
    _BookNowChapterNameLab.textColor = HexStringColor(@"#FFFFFF");
    _BookNowChapterNameLab.textAlignment = 1;
    [self.view addSubview:_BookNowChapterNameLab];
    
    NSArray *imgnamearr2 = @[@"Listen_icon_boDowland",@"Listen_icon_boJoinBookCase",@"Listen_icon_boClock",@"Listen_icon_boSpeed",@"Listen_icon_boBooksDirectory"];
    NSArray *labelnamearr2 = @[Localized(@"下载", nil),Localized(@"bookJoinBookcase", nil),Localized(@"定时", nil),Localized(@"语速", nil),Localized(@"共%@章", nil)];

    for (int i = 0; i<5; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*LL_ScaleWidth(82.8), LL_ScaleHeight(403), LL_ScaleWidth(82.8), 49);
        [self.view addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        GNImgV.image = [UIImage imageNamed:imgnamearr2[i]];
//        GNImgV.alpha = 0.65;
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView);
            make.centerX.equalTo(GNView);
            make.height.equalTo(28);
            make.width.equalTo(28);
        }];
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 32, LL_ScaleWidth(82.8), 17);
        CYGNLab.text = labelnamearr2[i];
        CYGNLab.textColor = HexStringColor(@"#FFFFFF");
        CYGNLab.font = kFont(14);
        CYGNLab.textAlignment = 1;
        CYGNLab.alpha = 0.88;
        [GNView addSubview:CYGNLab];
        
        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(82.8), 49);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickCY:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
        
        if (i == 1) {
            self.BoJoinBoocaseImgV = GNImgV;
            self.BoJoinBoocaseLab = CYGNLab;
        }
        if (i == 2) {
            self.BoClockImgV = GNImgV;
            self.BoClockLab = CYGNLab;
            self.BoClockImgV.alpha = 1;
            self.BoClockLab.alpha = 1;
        }
        if (i == 3) {
            self.BoSpeedLab = CYGNLab;
        }
        if (i == 4) {
            self.BoMuLuLab = CYGNLab;
        }
    }
    
    self.BFJDView = [[UIView alloc]init];
    self.BFJDView.backgroundColor = [UIColor clearColor];
    self.BFJDView.frame = CGRectMake(0, LL_ScaleHeight(403)+49+29-3, LL_ScreenWidth, 7+11+17);
    [self.view addSubview:self.BFJDView];
    
    [self.BFJDView addSubview:self.BFJDslider];
    self.BFJDslider.frame = CGRectMake(18, 0, LL_ScreenWidth-36, 10);
    
    _NowTimeLab = [[UILabel alloc]init];
    _NowTimeLab.frame = CGRectMake(16, 7+11, LL_ScreenWidth/2.0, 17);
    _NowTimeLab.font = kFont(12);
    _NowTimeLab.adjustsFontSizeToFitWidth = YES;
    _NowTimeLab.textColor = HexStringColor(@"#FFFFFF");
    _NowTimeLab.textAlignment = 0;
    _NowTimeLab.text = @"00:00";
    _NowTimeLab.alpha = 0.65;
    [self.BFJDView addSubview:_NowTimeLab];
    
    _AllTimeLab = [[UILabel alloc]init];
    _AllTimeLab.frame = CGRectMake(LL_ScreenWidth/2.0, 7+11, LL_ScreenWidth/2.0-16, 17);
    _AllTimeLab.font = kFont(12);
    _AllTimeLab.adjustsFontSizeToFitWidth = YES;
    _AllTimeLab.textColor = HexStringColor(@"#FFFFFF");
    _AllTimeLab.textAlignment = 2;
    _AllTimeLab.text = @"00:00";
    _AllTimeLab.alpha = 0.65;
    [self.BFJDView addSubview:_AllTimeLab];
    
    
    
    self.PlayerKZQView = [[UIView alloc]init];
    self.PlayerKZQView.backgroundColor = [UIColor clearColor];
    self.PlayerKZQView.frame = CGRectMake(0, LL_ScaleHeight(403)+49+72, LL_ScreenWidth, 53);
    [self.view addSubview:self.PlayerKZQView];
    
    _houtuiBtn = [[UIButton alloc]init];
    _houtuiBtn.frame = CGRectMake(22, 7.5, 40, 38);
    [_houtuiBtn setImage:[UIImage imageNamed:@"Listen_icon_houtui"] forState:UIControlStateNormal];
    [_houtuiBtn addTarget:self action:@selector(ClickHouTuiBtn) forControlEvents:UIControlEventTouchUpInside];
    _houtuiBtn.alpha = 0.65;
    [self.PlayerKZQView addSubview:_houtuiBtn];
    
    _LastChapterBtn = [[UIButton alloc]init];
    _LastChapterBtn.frame = CGRectMake(52+LL_ScreenWidth/4.0-58.25, 7.5, 38, 38);
    [_LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
    [_LastChapterBtn addTarget:self action:@selector(ClickLastBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.PlayerKZQView addSubview:_LastChapterBtn];
    
    _VoicePlayerBtn = [[UIButton alloc]init];
    _VoicePlayerBtn.frame = CGRectMake(LL_ScreenWidth/2.0-26.5, 0, 53, 53);
    [_VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterPlayer"] forState:UIControlStateNormal];
    [_VoicePlayerBtn addTarget:self action:@selector(ClickPlayBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.PlayerKZQView addSubview:_VoicePlayerBtn];
    
    _NextChapterBtn = [[UIButton alloc]init];
    _NextChapterBtn.frame = CGRectMake(LL_ScreenWidth/2.0+26.5+LL_ScreenWidth/4.0-58.25, 7.5, 38, 38);
    [_NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
    [_NextChapterBtn addTarget:self action:@selector(ClickNextBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.PlayerKZQView addSubview:_NextChapterBtn];
    
    _qianjinBtn = [[UIButton alloc]init];
    _qianjinBtn.frame = CGRectMake(LL_ScreenWidth-32-30, 7.5, 40, 38);
    [_qianjinBtn setImage:[UIImage imageNamed:@"Listen_icon_qianjin"] forState:UIControlStateNormal];
    [_qianjinBtn addTarget:self action:@selector(ClickQianJinBtn) forControlEvents:UIControlEventTouchUpInside];
    _qianjinBtn.alpha = 0.65;
    [self.PlayerKZQView addSubview:_qianjinBtn];
    
    _buyCurrentChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    _buyCurrentChapterBtn.frame = CGRectMake(18, LL_ScaleHeight(403)+49+72+53+63, screenWidth - 36, 38);
    _buyCurrentChapterBtn.layer.cornerRadius = 19;
    _buyCurrentChapterBtn.clipsToBounds = YES;
    [_buyCurrentChapterBtn setTitleColor:UIColor.whiteColor forState:0];
    [_buyCurrentChapterBtn setTitle:@"订阅本章（0星空币）" forState:0];
    _buyCurrentChapterBtn.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.29];
    _buyCurrentChapterBtn.titleLabel.font = kFont(16);
    _buyCurrentChapterBtn.tag = 1;
    [_buyCurrentChapterBtn addTarget:self action:@selector(buyCurrentChapterClick) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_buyCurrentChapterBtn];
    
    _OpenZDDYBtn = [[UIButton alloc]init];
    _OpenZDDYBtn.frame = CGRectMake(80, LL_ScaleHeight(403)+49+72+53+63+38, screenWidth-160, 40);
    [_OpenZDDYBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    [_OpenZDDYBtn setTitle:Localized(@"开启自动订阅", nil) forState:0];
    [_OpenZDDYBtn setTitle:Localized(@"关闭自动订阅", nil) forState:UIControlStateSelected];
    _OpenZDDYBtn.titleLabel.font = kFont(14);
    [_OpenZDDYBtn addTarget:self action:@selector(ClickZDDYBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_OpenZDDYBtn];
    
    _buyCurrentChapterBtn.hidden = YES;
    _OpenZDDYBtn.hidden = YES;
    
    
    
    UIView * BoBgView = [[UIView alloc]init];
    BoBgView.frame = CGRectMake(0,LL_ScreenHeight-86,LL_ScreenWidth,86);
    BoBgView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
    BoBgView.alpha = 0.07;
    [self.view addSubview:BoBgView];
    
    [self.view addSubview:self.YinYuanView];
    
    _BoLookYuanWenBtn = [[UIButton alloc]init];
    _BoLookYuanWenBtn.frame = CGRectMake(LL_ScreenWidth-94-18, LL_ScreenHeight-34-34, 94, 34);
    [_BoLookYuanWenBtn setTitle:Localized(@"查看原文", nil) forState:UIControlStateNormal];
    [_BoLookYuanWenBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    _BoLookYuanWenBtn.titleLabel.font = kFont(16);
    _BoLookYuanWenBtn.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:0.29];
    _BoLookYuanWenBtn.layer.cornerRadius = 17;
    _BoLookYuanWenBtn.layer.masksToBounds = YES;
    [_BoLookYuanWenBtn addTarget:self action:@selector(ClickLookYuanWen) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_BoLookYuanWenBtn];
    
//    _BoDownloadBtn = [[UIButton alloc]init];
//    _BoDownloadBtn.frame = CGRectMake(0, LL_ScaleHeight(281), LL_ScreenWidth, LL_ScaleHeight(20));
//    [_BoDownloadBtn setImage:[UIImage imageNamed:@"Listen_icon_boDowland"] forState:UIControlStateNormal];
//    [self.view addSubview:_BoDownloadBtn];
//
//    _JoinBoocaseBtn = [[UIButton alloc]init];
//    _JoinBoocaseBtn.frame = CGRectMake(0, LL_ScaleHeight(281), LL_ScreenWidth, LL_ScaleHeight(20));
//    [_JoinBoocaseBtn setImage:[UIImage imageNamed:@"Listen_icon_boJoinBookCase"] forState:UIControlStateNormal];
//    [self.view addSubview:_JoinBoocaseBtn];
//
//    _BoClockBtn = [[UIButton alloc]init];
//    _BoClockBtn.frame = CGRectMake(0, LL_ScaleHeight(281), LL_ScreenWidth, LL_ScaleHeight(20));
//    [_BoClockBtn setImage:[UIImage imageNamed:@"Listen_icon_boClock"] forState:UIControlStateNormal];
//    [self.view addSubview:_BoClockBtn];
//
//    _BoSpeedBtn = [[UIButton alloc]init];
//    _BoSpeedBtn.frame = CGRectMake(0, LL_ScaleHeight(281), LL_ScreenWidth, LL_ScaleHeight(20));
//    [_BoSpeedBtn setImage:[UIImage imageNamed:@"Listen_icon_boSpeed"] forState:UIControlStateNormal];
//    [self.view addSubview:_BoSpeedBtn];
//
//    _BoMuLuBtn = [[UIButton alloc]init];
//    _BoMuLuBtn.frame = CGRectMake(0, LL_ScaleHeight(281), LL_ScreenWidth, LL_ScaleHeight(20));
//    [_BoMuLuBtn setImage:[UIImage imageNamed:@"Listen_icon_boBooksDirectory"] forState:UIControlStateNormal];
//    [self.view addSubview:_BoMuLuBtn];
    
}

#pragma mark - 订阅本章
- (void)buyCurrentChapterClick{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentPopupWindowLoginPage];
        return;
    }
    NSMutableDictionary *params = [[NSMutableDictionary alloc]init];
    [params setValue:self.bookDetaModel._id forKey:@"_id"];
    [params setValue:self.bookChapterDetail.chapterid forKey:@"chapterid"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools bookSubscribeWithUrl:@"book/subscribe/" withParams:params Success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        LSYSubscribeModel *model = [LSYSubscribeModel mj_objectWithKeyValues:json];
        if (model.success) {
            BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id] AndChapterID:[NSString stringWithFormat:@"%@",self.bookChapterDetail.chapterid]];
            [ChapterDBModel updateChapterMessage:^{
                ChapterDBModel.isUnlock = @"1";
                ChapterDBModel.upTimestamp = model.timestamp.longLongValue;
            }];
            [self playWithBookModel:self.bookDetaModel andBookChapterDetailsModel:self.bookChapterDetail];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
    }];
}

- (void)ClickZDDYBtn{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        return;
    }
    if (self.OpenZDDYBtn.selected == YES) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"SureQXZDDYTitle", nil) preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

        UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.bookDetaModel._id]} success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
        //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                    if ([resDic[@"status"] intValue]==1) {
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = YES;
                        }];
                        self.OpenZDDYBtn.selected = YES;
                    }else{
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = NO;
                        }];
                        self.OpenZDDYBtn.selected = NO;
                    }
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
            }];
        }];
        [alertController addAction:ok];
        [alertController addAction:cancel];
        [self presentViewController:alertController animated:YES completion:nil];
    }else{
        [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.bookDetaModel._id]} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
    //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                if ([resDic[@"status"] intValue]==1) {
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = YES;
                    }];
                    self.OpenZDDYBtn.selected = YES;
                }else{
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = NO;
                    }];
                    self.OpenZDDYBtn.selected = NO;
                }
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }
}

- (void)ClickLookYuanWen{
    [self NowMaskDidClick];
    ZYHBookReadViewController *PageVc = [[ZYHBookReadViewController alloc] init];
    PageVc.ISZhiDingZhangJie = @"Yes";
    PageVc.bookDetaModel = self.bookDetaModel;
    PageVc.bookChapterDetail = self.bookChapterDetail;
    PageVc.LastVCName = @"ListenBook";
    [self.navigationController pushViewController:PageVc animated:YES];
}

#pragma mark - 下载
- (void)ClickCY:(UIButton *)Btn{
    if (Btn.tag == 0) {//下载
        [self NowMaskDidClick];
        ListenBookChooseDownloadViewController *vc = [[ListenBookChooseDownloadViewController alloc] init];
        vc.currentPerId = self.currentPerId;
        vc.BookMessageModel = self.bookDetaModel;
        [self.navigationController pushViewController:vc animated:YES];
//        [self maskBtnDidClick];
//        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
//        [keyWin addSubview:self.maskBtn];
//        [keyWin addSubview:self.PopTabListBgView];
//        self.PopTabListBgView.hidden = YES;
//        self.PopTabListBgView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-323);
//
//        self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
//        [UIView animateWithDuration:0.3 animations:^{
//            self.PopTabListBgView.frame = CGRectMake(0, 323, LL_ScreenWidth, LL_ScreenHeight-323);
//            self.PopTabListBgView.hidden = NO;
//        } completion:^(BOOL finished) {
//        }];
//        self.TableViewShowType = @"下载章节";
//        _PopTitleLab.text = Localized(@"选择章节", nil);
//        _PopTabLeftBtn.hidden = NO;
//        _PopTabRightBtn.hidden = NO;
//        [_PopTabRightBtn setTitle:Localized(@"全选", nil) forState:UIControlStateNormal];
//        _PopCloseBtn.hidden = YES;
//        _PopGoDowloadCenterView.hidden = NO;
//        _PopGoDowloadCenterBtn.hidden = NO;
//        _PopDowloadBtn.hidden = NO;
//        _TableViewHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 50);
//        _MuLuNumLab.hidden = NO;
//        _MuLuNumLab.text = Localized(@"未订阅章节暂不支持下载！", nil);
//        _GoBulkSubscriptionBtn.hidden = NO;
//        [self.MainTableView reloadData];
    }else if (Btn.tag == 1) {//加入书架
        // 加入书架
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.bookDetaModel._id];
        if (bookRLMObj != nil) {
            if (bookRLMObj.joinbookcase) {
                
            }else{
                [bookRLMObj updateBookMessage:^{
                    bookRLMObj.addTime = [[NSDate date] timeIntervalSince1970];
                    bookRLMObj.joinbookcase = YES;
                }];
                [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":self.bookDetaModel._id} Success:^(id  _Nonnull json) {
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        
                    }
                } failure:^(NSError * _Nonnull error) {

                }];
                self.BoJoinBoocaseLab.text = Localized(@"bookJoinToBookshelfTitle", nil);
                self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boHasJoinedBook"];
                self.BoJoinBoocaseLab.alpha = 0.44;
            }
        }else{
            BookDBRLMObject *bookRLMModel = [[BookDBRLMObject alloc] init];
            [bookRLMModel configWithBookModel:self.bookDetaModel];
            bookRLMModel.addTime = [[NSDate date] timeIntervalSince1970];
            [bookRLMModel joinToBookshelf];
            [HttpTools BookCaseBookshelfAddWithParams:@{@"_id":self.bookDetaModel._id} Success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    
                }
            } failure:^(NSError * _Nonnull error) {

            }];
            self.BoJoinBoocaseLab.text = Localized(@"bookJoinToBookshelfTitle", nil);
            self.BoJoinBoocaseImgV.image = [UIImage imageNamed:@"Listen_icon_boHasJoinedBook"];
            self.BoJoinBoocaseLab.alpha = 0.44;
        }
    }else if (Btn.tag == 2) {//定时
        [self NowMaskDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [keyWin addSubview:self.PopTabListBgView];
        self.PopTabListBgView.hidden = YES;
        self.PopTabListBgView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-323);
        
        self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
        [UIView animateWithDuration:0.3 animations:^{
            self.PopTabListBgView.frame = CGRectMake(0, 323, LL_ScreenWidth, LL_ScreenHeight-323);
            self.PopTabListBgView.hidden = NO;
        } completion:^(BOOL finished) {
        }];
        self.TableViewShowType = @"定时";
        _PopTitleLab.text = Localized(@"定时", nil);
        _PopTabLeftBtn.hidden = YES;
        _PopTabRightBtn.hidden = YES;
        _ZXDXImgView.hidden = YES;
        _ZXLab.hidden = YES;
        _PopCloseBtn.hidden = NO;
        _PopGoDowloadCenterView.hidden = YES;
        _PopGoDowloadCenterBtn.hidden = YES;
        _PopDowloadBtn.hidden = YES;
        _TableViewHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 6);
        _MuLuNumLab.hidden = YES;
        _GoBulkSubscriptionBtn.hidden = YES;
        [self.MainTableView reloadData];
    }else if (Btn.tag == 3) {//语速
        [self NowMaskDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [keyWin addSubview:self.PopSpeedBottomView];
        self.PopSpeedBottomView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 272);
        self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
        [UIView animateWithDuration:0.3 animations:^{
            self.PopSpeedBottomView.frame = CGRectMake(0, LL_ScreenHeight-272, LL_ScreenWidth, 272);
        } completion:^(BOOL finished) {
        }];
    
    }else if (Btn.tag == 4) {//目录
        [self NowMaskDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [keyWin addSubview:self.PopTabListBgView];
        self.PopTabListBgView.hidden = YES;
        self.PopTabListBgView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-323);
        
        self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
        [UIView animateWithDuration:0.3 animations:^{
            self.PopTabListBgView.frame = CGRectMake(0, 323, LL_ScreenWidth, LL_ScreenHeight-323);
            self.PopTabListBgView.hidden = NO;
        } completion:^(BOOL finished) {
        }];
        self.TableViewShowType = @"目录";
        _PopTitleLab.text = Localized(@"选择章节", nil);
        _PopTabLeftBtn.hidden = YES;
        _PopTabRightBtn.hidden = NO;
        _ZXDXImgView.hidden = NO;
        _ZXLab.hidden = NO;
//        [_PopTabRightBtn setTitle:Localized(@"倒序", nil) forState:UIControlStateNormal];
        _PopCloseBtn.hidden = NO;
        _PopGoDowloadCenterView.hidden = YES;
        _PopGoDowloadCenterBtn.hidden = YES;
        _PopDowloadBtn.hidden = YES;
        _TableViewHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 6);
        _MuLuNumLab.hidden = YES;
        _MuLuNumLab.text = [NSString stringWithFormat:@"%@ %@",self.bookDetaModel.zt,self.BoMuLuLab.text];
        _GoBulkSubscriptionBtn.hidden = YES;
        [self.MainTableView reloadData];
        for (int i = 0; i<self.MuLuTableAry.count; i++) {
            BookChapterDetailsModel *EVEModel = self.MuLuTableAry[i];
            if ([EVEModel.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:i inSection:0]
                animated:YES
                  scrollPosition:UITableViewScrollPositionMiddle];
            }
        }
    }
}

- (void)RequestCatalogue{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
    if (bookRLMObj.needupDate) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.bookDetaModel._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BookChapterListModel *model = json;
            if (model.success) {
                self.listModel = model;
                BookDBRLMObject * NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                if (model.chapters != nil) {
                    [self.MuLuTableAry removeAllObjects];
                    [self.MuLuTableAry addObjectsFromArray:model.chapters];
                    
                    NSString *costStr = [NSString stringWithFormat:NSLocalizedStringForKey(@"共%@章", nil), [NSString stringWithFormat:@"%lu",(unsigned long)self.MuLuTableAry.count]];
                    self.BoMuLuLab.text = costStr;
                    
                    [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                    
                    for (BookChapterDetailsModel *chapterDetailsModel in model.chapters) {
                        BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                        
                        bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                        bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.bookDetaModel._id];
                        bookRLMModel.author = [NSString stringWithFormat:@"%@",self.bookDetaModel.author];
                        bookRLMModel.chaptersName = chapterDetailsModel.title;
                        bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                        bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                        bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                        bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                        bookRLMModel.price = [chapterDetailsModel.price intValue];
                        bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                        bookRLMModel.type = chapterDetailsModel.type;
                        [bookRLMModel joinChapterMessage];
                    }
                    
                    NSLog(@"更新章节目录完毕");
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.lastSubscribe = model.lastSubscribe;
                        NBRLMObj.needupDate = NO;
                    }];
                }
                if ([model.ZJauto intValue] == 0) {
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.AutoOpen = NO;
                    }];
                }else{
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.AutoOpen = YES;
                    }];
                }
                [self PanduanISZhiDingZhangJie];
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
        }];
    }else{
        RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
        if (results.count == 0) {
            {
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.bookDetaModel._id]} success:^(id  _Nonnull json) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    BookChapterListModel *model = json;
                    if (model.success) {
                        self.listModel = model;
                        BookDBRLMObject * NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                        if (model.chapters != nil) {
                            [self.MuLuTableAry removeAllObjects];
                            [self.MuLuTableAry addObjectsFromArray:model.chapters];
                            [self.MainTableView reloadData];
                            
        //                    for (int i = 0; i<model.chapters.count; i++) {
        //                        BookChapterDetailsModel *EVEModel = model.chapters[i];
        //                        if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
        //                            [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:i inSection:0]
        //                            animated:YES
        //                              scrollPosition:UITableViewScrollPositionMiddle];
        //                        }
        //                    }
                            
                            NSString *costStr = [NSString stringWithFormat:NSLocalizedStringForKey(@"共%@章", nil), [NSString stringWithFormat:@"%lu",(unsigned long)self.MuLuTableAry.count]];
                            self.BoMuLuLab.text = costStr;
                            
                            [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
                            
                            for (BookChapterDetailsModel *chapterDetailsModel in model.chapters) {
                                BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                                
                                bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                                bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.bookDetaModel._id];
                                bookRLMModel.author = [NSString stringWithFormat:@"%@",self.bookDetaModel.author];
                                bookRLMModel.chaptersName = chapterDetailsModel.title;
                                bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                                bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                                bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                                bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                                bookRLMModel.price = [chapterDetailsModel.price intValue];
                                bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                                bookRLMModel.type = chapterDetailsModel.type;
                                [bookRLMModel joinChapterMessage];
                            }
                            
                            NSLog(@"更新章节目录完毕");
                            [NBRLMObj updateBookMessage:^{
                                NBRLMObj.lastSubscribe = model.lastSubscribe;
                                NBRLMObj.needupDate = NO;
                            }];
                        }
                        if ([model.ZJauto intValue] == 0) {
                            [NBRLMObj updateBookMessage:^{
                                NBRLMObj.AutoOpen = NO;
                            }];
                        }else{
                            [NBRLMObj updateBookMessage:^{
                                NBRLMObj.AutoOpen = YES;
                            }];
                        }
                        [self PanduanISZhiDingZhangJie];
                    } else {
                        [MBProgressHUD an_showMessage:model.msg toView:self.view];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_hideHudForView:self.view];
                }];
                
            }
            return;
        }else{
            [self.MuLuTableAry removeAllObjects];
            for (BookChapterDBRLMObject *bookChapterRLMObj in results) {
                BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
                [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
                [self.MuLuTableAry addObject:model];
            }
            [self.MainTableView reloadData];
            
            NSString *costStr = [NSString stringWithFormat:NSLocalizedStringForKey(@"共%@章", nil), [NSString stringWithFormat:@"%lu",(unsigned long)self.MuLuTableAry.count]];
            self.BoMuLuLab.text = costStr;
            [self PanduanISZhiDingZhangJie];
        }
    }
}
//判断是不是指定章节
- (void)PanduanISZhiDingZhangJie{
    if (self.ISZhiDingZhangJie == YES) {
        if (![self.bookChapterDetail.chapterid isEqualToString:self.currentPlayId]) {
            self.currentPlayId = self.bookChapterDetail.chapterid;

            self.toSeekProgress = 0;

            self.ifNowPlay = YES;

            [kNotificationCenter postNotificationName:GKWYMUSIC_PLAYMUSICCHANGENOTIFICATION object:nil];
            self.BookNowChapterNameLab.text = [NSString stringWithFormat:@"%@",self.bookChapterDetail.title];
            //判断是否下载了
            if ([GKWYMusicTool JudgeBookCharpter:self.currentPlayId AndBookid:self.bookDetaModel._id AndPer:self.currentPerId]) {
                // 已下载，直接用下载数据播放
                [kPlayer resume];
                GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.bookDetaModel._id,self.currentPlayId,self.currentPerId]];
                kPlayer.playUrlStr = [[KDownloadManager downloadDataDir] stringByAppendingPathComponent:dModel.fileName];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [kPlayer play];
                    if ([self.currentYuSu isEqualToString:Localized(@"0.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"0.75倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.0];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.25];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"3.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:2.0];
                    }
                });
            }else{
                //未下载，请求播放数据
                [self getMusicInfo];
            }
        }else {
            self.ifNowPlay = YES;
            if (self.isPlaying) return;
            //判断是否下载了
            if ([GKWYMusicTool JudgeBookCharpter:self.currentPlayId AndBookid:self.bookDetaModel._id AndPer:self.currentPerId]) {
                // 已下载，直接用下载数据播放
                [kPlayer resume];
                GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.bookDetaModel._id,self.currentPlayId,self.currentPerId]];
                kPlayer.playUrlStr = [[KDownloadManager downloadDataDir] stringByAppendingPathComponent:dModel.fileName];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [kPlayer play];
                    if ([self.currentYuSu isEqualToString:Localized(@"0.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"0.75倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.0];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.25];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"3.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:2.0];
                    }
                });
            }else{
                [self getMusicInfo];
            }
        }
    }else{
        BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:self.bookDetaModel._id];
        if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
            //未看过
            if (self.MuLuTableAry.count>0) {
                BookChapterDetailsModel * TableMo = self.MuLuTableAry[0];
                self.bookChapterDetail = TableMo;
                self.currentPlayId = TableMo.chapterid;
                [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterUnClick"] forState:UIControlStateNormal];
                [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
            }
        }else{
            //看过
            //获取阅读记录的章节id
            if (!readRecordModel.lastReadChaptersID) {
                //为空
                if (self.MuLuTableAry.count>0) {
                    BookChapterDetailsModel * TableMo = self.MuLuTableAry[0];
                    self.bookChapterDetail = TableMo;
                    self.currentPlayId = TableMo.chapterid;
                    [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterUnClick"] forState:UIControlStateNormal];
                    [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
                }
            }else{
                self.currentPlayId = readRecordModel.lastReadChaptersID;
                for (int i = 0; i<self.MuLuTableAry.count; i++) {
                    BookChapterDetailsModel *EVEModel = self.MuLuTableAry[i];
                    if ([EVEModel.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                        self.bookChapterDetail = EVEModel;
                        if (i == 0) {
                            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterUnClick"] forState:UIControlStateNormal];
                            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
                        }else if(i == self.MuLuTableAry.count-1) {
                            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
                            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterUnClick"] forState:UIControlStateNormal];
                        }else{
                            [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
                            [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
                        }
                        
                    }
                }
                
            }
        }
        self.BookNowChapterNameLab.text = [NSString stringWithFormat:@"%@",self.bookChapterDetail.title];
        self.toSeekProgress = 0;
        self.ifNowPlay = YES;
        //判断是否下载了
        if ([GKWYMusicTool JudgeBookCharpter:self.currentPlayId AndBookid:self.bookDetaModel._id AndPer:self.currentPerId]) {
            // 已下载，直接用下载数据播放
            GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.bookDetaModel._id,self.currentPlayId,self.currentPerId]];
            kPlayer.playUrlStr = [[KDownloadManager downloadDataDir] stringByAppendingPathComponent:dModel.fileName];
            [self playMusic];
        }else{
            [self getMusicInfo];
        }
    }
    
    if (self.bookChapterDetail.isvip == YES) {
        [_buyCurrentChapterBtn setTitle:[NSString stringWithFormat:Localized(@"订阅本章（%@星空币）", nil),self.bookChapterDetail.price] forState:0];
        self.buyCurrentChapterBtn.hidden = NO;
        self.OpenZDDYBtn.hidden = NO;
        self.VoicePlayerBtn.alpha = 0.32;
        
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.bookDetaModel._id]];
        if (bookRLMObj.AutoOpen == YES) {
            _OpenZDDYBtn.selected = YES;
        }else{
            _OpenZDDYBtn.selected = NO;
        }
    }else{
        self.buyCurrentChapterBtn.hidden = YES;
        self.OpenZDDYBtn.hidden = YES;
        
        self.VoicePlayerBtn.alpha = 1;
    }
}

- (void)RequestTTSPer{
    [HttpTools ListenBookTTSPerWithParams:@{} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * resArr = resDic[@"data"];
            NSLog(@"kAppListenTTSPer:%@",json);
            NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:resArr];
            [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppListenTTSPer];
            [[NSUserDefaults standardUserDefaults] synchronize];
            if (resArr.count>0) {
                NSDictionary *FDic = resArr[0];
                self.currentPerId = [NSString stringWithFormat:@"%@",FDic[@"per"]];
                self.BoYinYuanLab.text = [NSString stringWithFormat:@"%@",FDic[@"name"]];
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
        
//        {
//            "0.baidu" = "\U6210\U719f\U5973\U58f0";
//            "1.baidu" = "\U6210\U719f\U7537\U58f0";
//            "106.baidu" = "\U60c5\U611f\U7537\U58f0";
//            "x2_mingge.iflytek" = "\U5c0f\U8bf4\U7537\U58f0";
//            "x2_qianxue2.iflytek" = "\U60c5\U611f\U5973\U58f0";
//            "x2_xiaoai_novel.iflytek" = "温柔女声";
//        }
    } failure:^(NSError * _Nonnull error) {
    }];
}

/**
 获取歌曲详细信息
 */
- (void)getMusicInfo{
//    [self setupTitleWithModel:self.model];
    
    if (self.isPlaying || kPlayer.playerState == GKAudioPlayerStatePaused) {
        self.isPlaying = NO;
        [self stopMusic];
    }
    if (self.currentPerId == nil) {
        [MBProgressHUD an_showMessage:Localized(@"获取音源文件失败", nil) toView:nil];
        return;
    }
    for (int i = 0; i<self.MuLuTableAry.count; i++) {
        BookChapterDetailsModel *EVEModel = self.MuLuTableAry[i];
        if ([EVEModel.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
            self.bookChapterDetail = EVEModel;
            if (i == 0) {
                [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterUnClick"] forState:UIControlStateNormal];
                [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
            }else if(i == self.MuLuTableAry.count-1) {
                [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
                [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterUnClick"] forState:UIControlStateNormal];
            }else{
                [self.LastChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_LastChapterCanClick"] forState:UIControlStateNormal];
                [self.NextChapterBtn setImage:[UIImage imageNamed:@"Listen_icon_NextChapterCanClick"] forState:UIControlStateNormal];
            }
        }
    }
    [HttpTools ListenBookTTSPathWithParams:@{@"bid":self.bookDetaModel._id,@"cid":self.currentPlayId,@"per":self.currentPerId} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
//            NSInteger duration = self.model.file_duration.integerValue;
//            // 总时间
//            self.controlView.totalTime = [GKWYMusicTool timeStrWithSecTime:duration];

//            if (self.toSeekProgress) {
//                self.controlView.currentTime = [GKWYMusicTool timeStrWithSecTime:duration * self.toSeekProgress];
//
//                self.BFJDslider.value = self.toSeekProgress;
//            }

            // 设置播放地址
            kPlayer.playUrlStr = [NSString stringWithFormat:@"%@",resDic[@"path"]];

            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{

                if (self.ifNowPlay) {
                    [kPlayer play];
                    if ([self.currentYuSu isEqualToString:Localized(@"0.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"0.75倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.0];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.25];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"3.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:2.0];
                    }
                }
            });
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }        
    } failure:^(NSError * _Nonnull error) {
    }];
    
    [self setupLockScreenMediaInfoNull];
    
//    // 初始化数据
//    self.lyricView.lyrics = nil;
//
//    [self.controlView initialData];
//
//    if (self.ifNowPlay) {
//        [self.controlView showLoadingAnim];
//    }
//
//    self.controlView.is_love        = self.model.isLike;
//    self.controlView.is_download    = self.model.isDownload;
//
    
//
//    if (self.model.isDownload) {
//        // 背景图
//        NSData *imgData = [NSData dataWithContentsOfFile:self.model.song_imagePath];
//        if (imgData) {
//            self.bgImageView.image = [UIImage imageWithData:imgData];
//        }
//
//        [self resetCoverViewWithModel:self.model];
//
//        [self setupTitleWithModel:self.model];
//
//        NSInteger duration = self.model.file_duration.integerValue;
//        // 总时间
//        self.controlView.totalTime = [GKWYMusicTool timeStrWithSecTime:duration];
//
//        if (self.toSeekProgress) {
//            self.controlView.currentTime = [GKWYMusicTool timeStrWithSecTime:duration * self.toSeekProgress];
//
//            self.BFJDslider.value = self.toSeekProgress;
//        }
//
//        // 设置播放地址
//        kPlayer.playUrlStr = self.model.song_localPath;
//
//        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//
//            if (self.ifNowPlay) {
//                [kPlayer play];
//            }
//        });
//
//        // 解析歌词
//        self.lyricView.lyrics = [GKLyricParser lyricParserWithUrl:self.model.song_lyricPath isDelBlank:YES];
//    }else {
//        NSString *networkState = [GKWYMusicTool networkState];
//        if ([networkState isEqualToString:@"none"]) {
//            [GKMessageTool showTips:@"网络连接失败"];
//
//            return;
//        }
//
//        // 获取歌曲信息
//        NSString *api = [NSString stringWithFormat:@"baidu.ting.song.play&songid=%@", self.model.song_id];
//
//        [kHttpManager get:api params:nil successBlock:^(id responseObject) {
//            self.model = [GKWYMusicModel yy_modelWithDictionary:responseObject[@"songinfo"]];
//
//            NSDictionary *bitrate = responseObject[@"bitrate"];
//            self.model.file_link        = bitrate[@"file_link"];
//            self.model.file_duration    = bitrate[@"file_duration"];
//            self.model.file_size        = bitrate[@"file_size"];
//            self.model.file_extension   = bitrate[@"file_extension"];
//
//            // 背景图片
//            [self.bgImageView sd_setImageWithURL:[NSURL URLWithString:self.model.pic_radio] placeholderImage:[UIImage imageNamed:@"cm2_fm_bg-ip6"]];
//
//            [self resetCoverViewWithModel:self.model];
//
//            [self setupTitleWithModel:self.model];
//
           
//
//            // 解析歌词
//            self.lyricView.lyrics = [GKLyricParser lyricParserWithUrl:self.model.lrclink isDelBlank:YES];
//
//        } failureBlock:^(NSError *error) {
//            NSLog(@"获取详情失败==%@", error);
//            [GKMessageTool showError:@"数据请求失败，请检查网络后重试！"];
//        }];
//    }
}

- (void)goBack{
//    [self.navigationController popViewControllerAnimated:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)OpenFX{
    [self NowMaskDidClick];
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.FXView];
    self.FXView.hidden = YES;
    self.FXView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 331);
    
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
    [UIView animateWithDuration:0.3 animations:^{
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight-331, LL_ScreenWidth, 331);
        self.FXView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}

- (void)addNotifications {
    [[UIApplication sharedApplication] beginReceivingRemoteControlEvents];
    // 插拔耳机
    [kNotificationCenter addObserver:self selector:@selector(ListenaudioSessionRouteChange:) name:AVAudioSessionRouteChangeNotification object:nil];
    // 播放打断
    [kNotificationCenter addObserver:self selector:@selector(ListenaudioSessionInterruption:) name:AVAudioSessionInterruptionNotification object:nil];
}

- (void)removeNotifications {
    [[UIApplication sharedApplication] endReceivingRemoteControlEvents];
    [kNotificationCenter removeObserver:self name:AVAudioSessionRouteChangeNotification object:nil];
    [kNotificationCenter removeObserver:self name:AVAudioSessionInterruptionNotification object:nil];
}

- (void)setupLockScreenMediaInfo {
    MPNowPlayingInfoCenter *playingCenter = [MPNowPlayingInfoCenter defaultCenter];
    
    NSMutableDictionary *playingInfo = [NSMutableDictionary new];
    playingInfo[MPMediaItemPropertyAlbumTitle] = self.bookDetaModel.title;
    playingInfo[MPMediaItemPropertyTitle]      = self.bookChapterDetail.title;
    playingInfo[MPMediaItemPropertyArtist]     = self.bookDetaModel.author;
    UIImage *image = self.BookCoverView.image;
    MPMediaItemArtwork *artwork = [[MPMediaItemArtwork alloc] initWithBoundsSize:CGSizeMake(99, 133) requestHandler:^UIImage * _Nonnull(CGSize size) {
        return image;
    }];
    
//    [[MPMediaItemArtwork alloc] initWithImage:self.BookCoverView.image]
    playingInfo[MPMediaItemPropertyArtwork] = artwork;

    // 当前播放的时间
    playingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = [NSNumber numberWithFloat:(self.duration * self.BFJDslider.value) / 1000];
    // 进度的速度
    playingInfo[MPNowPlayingInfoPropertyPlaybackRate] = [NSNumber numberWithFloat:1.0];
    // 总时间
    playingInfo[MPMediaItemPropertyPlaybackDuration] = [NSNumber numberWithFloat:self.duration / 1000];
    if (@available(iOS 10.0, *)) {
        playingInfo[MPNowPlayingInfoPropertyPlaybackProgress] = [NSNumber numberWithFloat:self.BFJDslider.value];
    } else {
        // Fallback on earlier versions
    }
    playingCenter.nowPlayingInfo = playingInfo;
}

- (void)setupLockScreenMediaInfoNull {
    
    MPNowPlayingInfoCenter *playingCenter = [MPNowPlayingInfoCenter defaultCenter];
    
    NSMutableDictionary *playingInfo = [NSMutableDictionary new];
    playingInfo[MPMediaItemPropertyAlbumTitle] = self.bookDetaModel.title;
    playingInfo[MPMediaItemPropertyTitle]      = self.bookChapterDetail.title;
    playingInfo[MPMediaItemPropertyArtist]     = self.bookDetaModel.author;
    UIImage *image = self.BookCoverView.image;
    MPMediaItemArtwork *artwork = [[MPMediaItemArtwork alloc] initWithBoundsSize:CGSizeMake(99, 133) requestHandler:^UIImage * _Nonnull(CGSize size) {
        return image;
//        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
//
//        }];
    }];
    playingInfo[MPMediaItemPropertyArtwork] = artwork;
    
    // 当前播放的时间
    playingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = [NSNumber numberWithFloat:(self.duration * self.BFJDslider.value) / 1000];
    // 进度的速度
    playingInfo[MPNowPlayingInfoPropertyPlaybackRate] = [NSNumber numberWithFloat:1.0];
    // 总时间
    playingInfo[MPMediaItemPropertyPlaybackDuration] = [NSNumber numberWithFloat:self.duration / 1000];
    if (@available(iOS 10.0, *)) {
        playingInfo[MPNowPlayingInfoPropertyPlaybackProgress] = [NSNumber numberWithFloat:self.BFJDslider.value];
    } else {
        // Fallback on earlier versions
    }
    playingCenter.nowPlayingInfo = playingInfo;
}

#pragma mark - Notifications
- (void)ListenaudioSessionRouteChange:(NSNotification *)notify {
    NSDictionary *interuptionDict = notify.userInfo;
    
    NSInteger routeChangeReason = [[interuptionDict valueForKey:AVAudioSessionRouteChangeReasonKey] integerValue];
    switch (routeChangeReason) {
        case AVAudioSessionRouteChangeReasonNewDeviceAvailable:
            NSLog(@"耳机插入");
            // 继续播放音频，什么也不用做
            break;
        case AVAudioSessionRouteChangeReasonOldDeviceUnavailable:
        {
            NSLog(@"耳机拔出");
            // 注意：拔出耳机时系统会自动暂停你正在播放的音频，因此只需要改变UI为暂停状态即可
            if (self.isPlaying) {
                [self pauseMusic];
            }
        }
            break;
            
        default:
            break;
    }
}

- (void)ListenaudioSessionInterruption:(NSNotification *)notify {
    NSDictionary *interuptionDict = notify.userInfo;
    
    NSInteger interruptionType = [interuptionDict[AVAudioSessionInterruptionTypeKey] integerValue];
    NSInteger interruptionOption = [interuptionDict[AVAudioSessionInterruptionOptionKey] integerValue];
    
    if (interruptionType == AVAudioSessionInterruptionTypeBegan) {
        // 收到播放中断的通知，暂停播放
        if (self.isPlaying) {
            self.isInterrupt = YES;
            [self pauseMusic];
            self.isPlaying = NO;
        }
    }else if (interruptionType == AVAudioSessionInterruptionTypeEnded){
        if (self.isInterrupt) {
            self.isInterrupt = NO;
            // 中断结束，判断是否需要恢复播放
            if (interruptionOption == AVAudioSessionInterruptionOptionShouldResume) {
                if (!self.isPlaying) {
                    [self playMusic];
                    self.isPlaying = YES;
                }
            }
        }
    }
}


- (void)setupLockScreenControlInfo {
    MPRemoteCommandCenter *commandCenter = [MPRemoteCommandCenter sharedCommandCenter];
    // 锁屏播放
    [commandCenter.playCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        NSLog(@"锁屏暂停后点击播放");
        if (!self.isPlaying) {
            [self playMusic];
        }
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    // 锁屏暂停
    [commandCenter.pauseCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        NSLog(@"锁屏正在播放点击后暂停");
        
        if (self.isPlaying) {
            [self pauseMusic];
        }
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    
    [commandCenter.stopCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        [self pauseMusic];
        
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    
    // 播放和暂停按钮（耳机控制）
    MPRemoteCommand *playPauseCommand = commandCenter.togglePlayPauseCommand;
    playPauseCommand.enabled = YES;
    [playPauseCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        
        if (self.isPlaying) {
            [self pauseMusic];
        }else {
            [self playMusic];
        }
        
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    
    // 上一曲
    MPRemoteCommand *previousCommand = commandCenter.previousTrackCommand;
    [previousCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        
        [self playPrevMusic];
        
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    
    // 下一曲
    MPRemoteCommand *nextCommand = commandCenter.nextTrackCommand;
    nextCommand.enabled = YES;
    [nextCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        
        self.isAutoPlay = NO;
        
        if (self.isPlaying) {
            [self stopMusic];
        }
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            
            self.isChanged  = YES;
            
            [self playNextMusic];
        });
        
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    
    // 快进
    MPRemoteCommand *forwardCommand = commandCenter.seekForwardCommand;
    forwardCommand.enabled = YES;
    [forwardCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        
        MPSeekCommandEvent *seekEvent = (MPSeekCommandEvent *)event;
        if (seekEvent.type == MPSeekCommandEventTypeBeginSeeking) {
            [self seekingForwardStart];
        }else {
            [self seekingForwardStop];
        }
        
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    
    // 快退
    MPRemoteCommand *backwardCommand = commandCenter.seekBackwardCommand;
    backwardCommand.enabled = YES;
    [backwardCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
        
        MPSeekCommandEvent *seekEvent = (MPSeekCommandEvent *)event;
        if (seekEvent.type == MPSeekCommandEventTypeBeginSeeking) {
            [self seekingBackwardStart];
        }else {
            [self seekingBackwardStop];
        }
        
        return MPRemoteCommandHandlerStatusSuccess;
    }];
    
    // 拖动进度条
    if (@available(iOS 9.1, *)) {
        [commandCenter.changePlaybackPositionCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent * _Nonnull event) {
            
            MPChangePlaybackPositionCommandEvent *positionEvent = (MPChangePlaybackPositionCommandEvent *)event;
            
            if (positionEvent.positionTime != self.positionTime) {
                self.positionTime = positionEvent.positionTime;
                
                self.currentTime = self.positionTime * 1000;
                
                [kPlayer setPlayerProgress:((float)self.currentTime / self.duration)];
            }
            
            return MPRemoteCommandHandlerStatusSuccess;
        }];
    } else {
        // Fallback on earlier versions
    }
}

#pragma mark - 快进快退方法
// 快进开始
- (void)seekingForwardStart {
    if (!self.isPlaying) return;
    self.isSeeking = YES;
    
    self.currentTime = self.BFJDslider.value * self.duration;
    
    self.seekTimer = [GKTimer scheduledTimerWithTimeInterval:0.05 target:self selector:@selector(seekingForwardAction) userInfo:nil repeats:YES];
}

// 快进结束
- (void)seekingForwardStop {
    if (!self.isPlaying) return;
    if (!self.seekTimer) return;
    
    self.isSeeking = NO;
    [self seekTimeInvalidated];
    
    [kPlayer setPlayerProgress:((float)self.currentTime / self.duration)];
}

- (void)seekingForwardAction {
    if (self.currentTime >= self.duration) {
        [self seekTimeInvalidated];
    }else {
        self.currentTime += 1000;
        
        self.BFJDslider.value = self.duration == 0 ? 0 : (float)self.currentTime / self.duration;
        
        self.NowTimeLab.text = [GKWYMusicTool timeStrWithMsTime:self.currentTime];
    }
}

// 快退开始
- (void)seekingBackwardStart {
    if (!self.isPlaying) return;
    
    self.isSeeking   = YES;
    
    self.currentTime = self.BFJDslider.value * self.duration;
    
    self.seekTimer = [GKTimer scheduledTimerWithTimeInterval:0.05 target:self selector:@selector(seekingBackwardAction) userInfo:nil repeats:YES];
}

// 快退结束
- (void)seekingBackwardStop {
    if (!self.isPlaying) return;
    if (!self.seekTimer) return;
    
    self.isSeeking = NO;
    
    [self seekTimeInvalidated];
    
    [kPlayer setPlayerProgress:((float)self.currentTime / self.duration)];
}

- (void)seekingBackwardAction {
    if (self.currentTime <= 0) {
        [self seekTimeInvalidated];
    }else {
        self.currentTime-= 1000;
        
        self.BFJDslider.value = self.duration == 0 ? 0 : (float)self.currentTime / self.duration;
        
        self.NowTimeLab.text = [GKWYMusicTool timeStrWithMsTime:self.currentTime];
    }
}

- (void)seekTimeInvalidated {
    if (self.seekTimer) {
        [self.seekTimer invalidate];
        self.seekTimer = nil;
    }
}

#pragma mark - GKPlayerDelegate
// 播放状态改变
- (void)gkPlayer:(GKAudioPlayer *)player statusChanged:(GKAudioPlayerState)status {
    switch (status) {
        case GKAudioPlayerStateLoading:{    // 加载中
            dispatch_async(dispatch_get_main_queue(), ^{
                NSString *path = [[NSBundle mainBundle] pathForResource:@"bfxz" ofType:@"gif"];
                NSData *gifData = [NSData dataWithContentsOfFile:path];
                [self.VoicePlayerBtn setImage:[UIImage sd_animatedGIFWithData:gifData] forState:UIControlStateNormal];
            });
            self.isPlaying = NO;
        }
            break;
        case GKAudioPlayerStateBuffering: { // 缓冲中
            dispatch_async(dispatch_get_main_queue(), ^{
                NSString *path = [[NSBundle mainBundle] pathForResource:@"bfxz" ofType:@"gif"];
                NSData *gifData = [NSData dataWithContentsOfFile:path];
                [self.VoicePlayerBtn setImage:[UIImage sd_animatedGIFWithData:gifData] forState:UIControlStateNormal];
            });
            
            self.isPlaying = YES;
        }
            break;
        case GKAudioPlayerStatePlaying: {   // 播放中
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterStop"] forState:UIControlStateNormal];
            });
            
            if (self.toSeekProgress > 0) {
                [kPlayer setPlayerProgress:self.toSeekProgress];
                
                self.toSeekProgress = 0;
            }
            
            self.isPlaying = YES;
        }
            break;
        case GKAudioPlayerStatePaused:{     // 暂停
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterPlayer"] forState:UIControlStateNormal];
                if (self.isChanged) {
                    self.isChanged = NO;
                }else {
                    
                }
            });
            self.isPlaying = NO;
        }
            break;
        case GKAudioPlayerStateStoppedBy:{  // 主动停止
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterPlayer"] forState:UIControlStateNormal];
                if (self.isChanged) {
                    self.isChanged = NO;
                }else {
                    NSLog(@"播放停止后暂停动画");
                }
            });
            self.isPlaying = NO;
        }
            break;
        case GKAudioPlayerStateStopped:{    // 打断停止
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterPlayer"] forState:UIControlStateNormal];
                
                [self pauseMusic];
            });
            self.isPlaying = NO;
        }
            break;
        case GKAudioPlayerStateEnded: {     // 播放结束
            NSLog(@"播放结束了");
            if (self.isPlaying) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterStop"] forState:UIControlStateNormal];
                });
                
                self.isPlaying = NO;
                
                // 播放结束，自动播放下一首
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    self.isAutoPlay = YES;
                    
                    [self playNextMusic];
                });
            }else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self.VoicePlayerBtn setImage:[UIImage imageNamed:@"Listen_icon_CenterPlayer"] forState:UIControlStateNormal];
                });
                
                self.isPlaying = NO;
            }
        }
            break;
        case GKAudioPlayerStateError: {     // 播放出错
            NSLog(@"播放出错了");
            dispatch_async(dispatch_get_main_queue(), ^{
                NSString *path = [[NSBundle mainBundle] pathForResource:@"bfxz" ofType:@"gif"];
                NSData *gifData = [NSData dataWithContentsOfFile:path];
                [self.VoicePlayerBtn setImage:[UIImage sd_animatedGIFWithData:gifData] forState:UIControlStateNormal];
            });
            self.isPlaying = NO;
        }
            break;
        default:
            break;
    }
    
    [kNotificationCenter postNotificationName:GKWYMUSIC_PLAYSTATECHANGENOTIFICATION object:nil];
}

// 播放进度改变
- (void)gkPlayer:(GKAudioPlayer *)player currentTime:(NSTimeInterval)currentTime totalTime:(NSTimeInterval)totalTime progress:(float)progress {
    
    if (self.isDraging) return;
    if (self.isSeeking) return;
    
    if (self.toSeekProgress > 0) {
        progress = self.toSeekProgress;
    }
//    self.currentTime = currentTime;
    self.NowTimeLab.text = [GKWYMusicTool timeStrWithMsTime:currentTime];
    self.BFJDslider.value    = progress;
    
    // 更新锁屏信息
    [self setupLockScreenMediaInfo];
}

// 播放总时间
- (void)gkPlayer:(GKAudioPlayer *)player totalTime:(NSTimeInterval)totalTime {
    self.AllTimeLab.text = [GKWYMusicTool timeStrWithMsTime:totalTime];
    self.duration               = totalTime;
}

// 缓冲进度改变
- (void)gkPlayer:(GKAudioPlayer *)player bufferProgress:(float)bufferProgress {
//    self.controlView.bufferProgress = bufferProgress;
}

#pragma mark - tableView
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([self.TableViewShowType isEqualToString:@"语速"]) {
        return self.SpeedTableAry.count;
    }else if ([self.TableViewShowType isEqualToString:@"定时"]) {
        return self.ClcokTableAry.count;
    }else if ([self.TableViewShowType isEqualToString:@"声音选择"]) {
        NSMutableArray * TTsArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppListenTTSPer]]];
        return TTsArr.count;
    }else if ([self.TableViewShowType isEqualToString:@"目录"]) {
        return self.MuLuTableAry.count;
    }else {//下载章节
        return self.MuLuTableAry.count;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.TableViewShowType isEqualToString:@"语速"]) {
        ListenDanXuanTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"语速"];
        if (cell==nil) {
            cell=[[ListenDanXuanTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"语速"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        NSString * YSStr = [NSString stringWithFormat:@"%@",_SpeedTableAry[indexPath.row]];
        cell.NameLab.text = YSStr;
        if ([self.currentYuSu isEqualToString:YSStr]) {
            [cell SetXZType:YES WithCellType:@"语速"];
        }else{
            [cell SetXZType:NO WithCellType:@"语速"];
        }

        return cell;
    }else if ([self.TableViewShowType isEqualToString:@"定时"]) {
        ListenDanXuanTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"定时"];
        if (cell==nil) {
            cell=[[ListenDanXuanTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"定时"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        NSString * YSStr = [NSString stringWithFormat:@"%@",_ClcokTableAry[indexPath.row]];
        cell.NameLab.text = YSStr;
        if ([self.currentDingShi isEqualToString:YSStr]) {
            [cell SetXZType:YES WithCellType:@"定时"];
        }else{
            [cell SetXZType:NO WithCellType:@"定时"];
        }
        return cell;
    }else if ([self.TableViewShowType isEqualToString:@"声音选择"]) {
        NSMutableArray * TTsArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppListenTTSPer]]];
        ListenDanXuanTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"声音选择"];
        if (cell==nil) {
            cell=[[ListenDanXuanTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"声音选择"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        NSDictionary *FDic = TTsArr[indexPath.row];
        NSString * YSStr = [NSString stringWithFormat:@"%@",FDic[@"per"]];
        cell.NameLab.text = [NSString stringWithFormat:@"%@",FDic[@"name"]];
        if ([self.currentPerId isEqualToString:YSStr]) {
            [cell SetXZType:YES WithCellType:@"声音选择"];
        }else{
            [cell SetXZType:NO WithCellType:@"声音选择"];
        }
        return cell;
    }else if ([self.TableViewShowType isEqualToString:@"目录"]) {
        ListenDanXuanTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"目录"];
        if (cell==nil) {
            cell=[[ListenDanXuanTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"目录"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        BookChapterDetailsModel * TableMo = self.MuLuTableAry[indexPath.row];
        NSString * YSStr = [NSString stringWithFormat:@"%@",TableMo.chapterid];
        cell.NameLab.text = [NSString stringWithFormat:@"%@",TableMo.title];
        if ([self.currentPlayId isEqualToString:YSStr]) {
            [cell SetXZType:YES WithCellType:@"目录"];
        }else{
            [cell SetXZType:NO WithCellType:@"目录"];
        }
        return cell;
    }else {//下载章节
        ListenDownloadTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[ListenDownloadTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.currentPerId = self.currentPerId;
        cell.bookDetaModel = self.bookDetaModel;
        BookChapterDetailsModel * TableMo = self.MuLuTableAry[indexPath.row];
        cell.model = TableMo;
        if ([self.DownloadTableAry containsObject:TableMo]) {
            cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_pre"];
        }else{
            cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz"];
        }
        cell.delegate = self;
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.TableViewShowType isEqualToString:@"下载章节"]) {
        return 59;
    }else {
        return 46;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.TableViewShowType isEqualToString:@"语速"]) {
        NSString * YSStr = [NSString stringWithFormat:@"%@",_SpeedTableAry[indexPath.row]];
        self.currentYuSu = YSStr;
        if (indexPath.row == 0) {
            [kPlayer setPlayerPlayRate:0.5];
            self.BoSpeedLab.text = Localized(@"0.5X", nil);
        }else if (indexPath.row == 1) {
            [kPlayer setPlayerPlayRate:0.75];
            self.BoSpeedLab.text = Localized(@"0.75X", nil);
        }else if (indexPath.row == 2) {
            [kPlayer setPlayerPlayRate:1.0];
            self.BoSpeedLab.text = Localized(@"1.0X", nil);
        }else if (indexPath.row == 3) {
            [kPlayer setPlayerPlayRate:1.25];
            self.BoSpeedLab.text = Localized(@"1.5X", nil);
        }else if (indexPath.row == 4) {
            [kPlayer setPlayerPlayRate:1.5];
            self.BoSpeedLab.text = Localized(@"2.0X", nil);
        }
        [self maskBtnDidClick];
    }else if ([self.TableViewShowType isEqualToString:@"定时"]) {
        NSString * YSStr = [NSString stringWithFormat:@"%@",_ClcokTableAry[indexPath.row]];
        self.currentDingShi = YSStr;
        if (indexPath.row == 0) {//不开启
            self.BoClockImgV.alpha = 1;
            self.BoClockLab.alpha = 1;
            self.BoClockLab.text = Localized(@"定时", nil);
            self.playStyle = GKWYPlayerPlayStyleLoop;
            [self maskBtnDidClick];
        }else if (indexPath.row == 1) {
            self.BoClockImgV.alpha = 0.44;
            self.BoClockLab.alpha = 0.44;
            self.BoClockLab.text = Localized(@"听完本章", nil);
            self.playStyle = GKWYPlayerPlayStyleOne;
            self.SYZJNum = 1;
            [self maskBtnDidClick];
        }else if (indexPath.row == 2) {
            self.BoClockImgV.alpha = 0.44;
            self.BoClockLab.alpha = 0.44;
            self.BoClockLab.text = Localized(@"听完两章", nil);
            self.playStyle = GKWYPlayerPlayStyleOne;
            self.SYZJNum = 2;
            [self maskBtnDidClick];
        }else if (indexPath.row == 3) {
            self.BoClockImgV.alpha = 0.44;
            self.BoClockLab.alpha = 0.44;
            self.BoClockLab.text = Localized(@"听完三章", nil);
            self.playStyle = GKWYPlayerPlayStyleOne;
            self.SYZJNum = 3;
            [self maskBtnDidClick];
        }else if (indexPath.row == 4) {
            self.BoClockImgV.alpha = 0.44;
            self.BoClockLab.alpha = 0.44;
            self.playStyle = GKWYPlayerPlayStyleRandom;
            self.DJSNum = 900;
            [self startTimer];
            [self maskBtnDidClick];
        }else if (indexPath.row == 5) {
            self.BoClockImgV.alpha = 0.44;
            self.BoClockLab.alpha = 0.44;
            self.playStyle = GKWYPlayerPlayStyleRandom;
            self.DJSNum = 1800;
            [self startTimer];
            [self maskBtnDidClick];
        }else if (indexPath.row == 6) {
            self.BoClockImgV.alpha = 0.44;
            self.BoClockLab.alpha = 0.44;
            self.playStyle = GKWYPlayerPlayStyleRandom;
            self.DJSNum = 3600;
            [self startTimer];
            [self maskBtnDidClick];
        }else if (indexPath.row == 7) {
            self.BoClockImgV.alpha = 0.44;
            self.BoClockLab.alpha = 0.44;
            self.playStyle = GKWYPlayerPlayStyleRandom;
            self.DJSNum = 5400;
            [self startTimer];
            [self maskBtnDidClick];
        }else{
            [self NowMaskDidClick];
            
            UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
            [keyWin addSubview:self.maskBtn];
            [keyWin addSubview:self.PopChooseZDYTimeBgView];
            self.PopChooseZDYTimeBgView.hidden = YES;
            self.PopChooseZDYTimeBgView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 270+LL_TabbarSafeBottomMargin);
            
            self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
            [UIView animateWithDuration:0.3 animations:^{
                self.PopChooseZDYTimeBgView.frame = CGRectMake(0, LL_ScreenHeight-270-LL_TabbarSafeBottomMargin, LL_ScreenWidth, 270+LL_TabbarSafeBottomMargin);
                self.PopChooseZDYTimeBgView.hidden = NO;
            } completion:^(BOOL finished) {
            }];
            for (int i = 0; i < self.dataSouce.count; ++i) {
                [self.pickerView selectRow:1 inComponent:i animated:YES];
                [self pickerView:self.pickerView didSelectRow:1 inComponent:i];
            }
        }
    }else if ([self.TableViewShowType isEqualToString:@"声音选择"]) {
        NSMutableArray * TTsArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppListenTTSPer]]];
        NSDictionary *FDic = TTsArr[indexPath.row];
        NSString * YSStr = [NSString stringWithFormat:@"%@",FDic[@"per"]];
        self.currentPerId = YSStr;
        self.BoYinYuanLab.text = [NSString stringWithFormat:@"%@",FDic[@"name"]];
        [self ChangePlayStyle];
        [self maskBtnDidClick];
    }else if ([self.TableViewShowType isEqualToString:@"目录"]) {
        BookChapterDetailsModel * TableMo = self.MuLuTableAry[indexPath.row];
        [self playWithBookModel:self.bookDetaModel andBookChapterDetailsModel:TableMo];
        [self maskBtnDidClick];
    }else {//下载章节
        
    }
}

- (void)ListenDownloadTableViewCellClickCellmodel:(BookChapterDetailsModel *)Cellmodel WithBtnType:(NSString *)BtnType{
    if (Cellmodel.isvip) {
        
    }else{
        if ([GKWYMusicTool JudgeBookCharpter:Cellmodel.chapterid AndBookid:self.bookDetaModel._id AndPer:self.currentPerId]) {
            //已下载完成
        }else{
            GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.bookDetaModel._id,Cellmodel.chapterid,self.currentPerId]];
            if (dModel) {
                if(dModel.state == GKDownloadManagerStateFailed){//失败
                    if ([self.DownloadTableAry containsObject:Cellmodel]) {
                        [self.DownloadTableAry removeObject:Cellmodel];
                    }else{
                        [self.DownloadTableAry addObject:Cellmodel];
                    }
                }else if(dModel.state == GKDownloadManagerStateNone||dModel.state == GKDownloadManagerStateWaiting||dModel.state == GKDownloadManagerStateDownloading){//未开始 等待 下载中
                    [KDownloadManager pausedDownloadArr:@[dModel]];
                }else if(dModel.state == GKDownloadManagerStatePaused){//暂停
                    [KDownloadManager resumeDownloadArr:@[dModel]];
                }else if(dModel.state == GKDownloadManagerStateFileFoesNotExist){//不存在
                    if ([self.DownloadTableAry containsObject:Cellmodel]) {
                        [self.DownloadTableAry removeObject:Cellmodel];
                    }
                }
            }else{
                if ([self.DownloadTableAry containsObject:Cellmodel]) {
                    [self.DownloadTableAry removeObject:Cellmodel];
                }else{
                    [self.DownloadTableAry addObject:Cellmodel];
                }
            }
        }
    }
    if (self.DownloadTableAry.count>0) {
        [_PopDowloadBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        _PopDowloadBtn.backgroundColor = HexStringColor(@"#FF544C");
        [self.PopDowloadBtn setTitle:[NSString stringWithFormat:Localized(@"下载(已选%@章)", nil),[NSString stringWithFormat:@"%lu",(unsigned long)self.DownloadTableAry.count]] forState:UIControlStateNormal];
    }else{
        [_PopDowloadBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
        _PopDowloadBtn.backgroundColor = HexStringColor(@"#F2F2F2");
        [_PopDowloadBtn setTitle:Localized(@"下载", nil) forState:UIControlStateNormal];
    }
    [self.MainTableView reloadData];
}

- (void)ChangePlayStyle{
    if (self.isPlaying || kPlayer.playerState == GKAudioPlayerStatePaused) {
        self.isPlaying = NO;
        [self stopMusic];
    }
    //判断是否下载了
    if ([GKWYMusicTool JudgeBookCharpter:self.currentPlayId AndBookid:self.bookDetaModel._id AndPer:self.currentPerId]) {
        // 已下载，直接用下载数据播放
        GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.bookDetaModel._id,self.currentPlayId,self.currentPerId]];
        NSTimeInterval NowTime = self.BFJDslider.value * self.duration;
        // 设置播放地址
        kPlayer.playUrlStr = [[KDownloadManager downloadDataDir] stringByAppendingPathComponent:dModel.fileName];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [kPlayer play];
            [kPlayer setPlayerProgress:((float)NowTime/(float)self.duration)];
            if ([self.currentYuSu isEqualToString:Localized(@"0.5倍数", nil)]) {
                [kPlayer setPlayerPlayRate:0.5];
            }else if ([self.currentYuSu isEqualToString:Localized(@"0.75倍数", nil)]) {
                [kPlayer setPlayerPlayRate:0.75];
            }else if ([self.currentYuSu isEqualToString:Localized(@"1.0倍数", nil)]) {
                [kPlayer setPlayerPlayRate:1.0];
            }else if ([self.currentYuSu isEqualToString:Localized(@"1.5倍数", nil)]) {
                [kPlayer setPlayerPlayRate:1.25];
            }else if ([self.currentYuSu isEqualToString:Localized(@"2.0倍数", nil)]) {
                [kPlayer setPlayerPlayRate:1.5];
            }else if ([self.currentYuSu isEqualToString:Localized(@"2.5倍数", nil)]) {
                [kPlayer setPlayerPlayRate:1.75];
            }else if ([self.currentYuSu isEqualToString:Localized(@"3.0倍数", nil)]) {
                [kPlayer setPlayerPlayRate:2.0];
            }
        });
    }else{
        //未下载
        [HttpTools ListenBookTTSPathWithParams:@{@"bid":self.bookDetaModel._id,@"cid":self.currentPlayId,@"per":self.currentPerId} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSTimeInterval NowTime = self.BFJDslider.value * self.duration;
                // 设置播放地址
                kPlayer.playUrlStr = [NSString stringWithFormat:@"%@",resDic[@"path"]];

                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [kPlayer play];
                    [kPlayer setPlayerProgress:((float)NowTime/(float)self.duration)];
                    if ([self.currentYuSu isEqualToString:Localized(@"0.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"0.75倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:0.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.0];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"1.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.25];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.5];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"2.5倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:1.75];
                    }else if ([self.currentYuSu isEqualToString:Localized(@"3.0倍数", nil)]) {
                        [kPlayer setPlayerPlayRate:2.0];
                    }
                });
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
        }];
    }
}

- (void)ClickLastBtn{
    self.isChanged = YES;
    
    if (self.isPlaying) {
        [self stopMusic];
    }
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        
        [self playPrevMusic];
    });
}

- (void)ClickPlayBtn{
    if (self.bookChapterDetail.isvip) {
        //未解锁
    }else{
        if (self.isPlaying) {
            [self pauseMusic];
        }else {
            [self playMusic];
        }
    }
}
- (void)ClickNextBtn{
    self.isAutoPlay = NO;
    
    if (self.isPlaying) {
        [self stopMusic];
    }
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        
        self.isChanged  = YES;
        
        [self playNextMusic];
    });
}
- (void)ClickChangeListBtn{
//    if ([model.song_id isEqualToString:self.model.song_id]) {
//        if (self.isPlaying) {
//            [self.coverView playedWithAnimated:YES];
//        }
//    }else {
//        __block NSInteger index = 0;
//
//        [self.playList enumerateObjectsUsingBlock:^(GKWYMusicModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
//            if ([obj.song_id isEqualToString:model.song_id]) {
//                index = idx;
//            }
//        }];
//
//        self.isChanged = YES;
//
//        [self playMusicWithIndex:index isSetList:NO];
//    }
}
- (void)ClickQianJinBtn{
    NSTimeInterval NowTime = self.BFJDslider.value * self.duration;
    if (NowTime+15000>self.duration) {
        [kPlayer setPlayerProgress:1];
    }else{
        NowTime = NowTime+ 15000;
        [kPlayer setPlayerProgress:((float)NowTime/(float)self.duration)];

    }
}
- (void)ClickHouTuiBtn{
    NSTimeInterval NowTime = self.BFJDslider.value * self.duration;
    if (NowTime-15000>0) {
        NowTime = NowTime- 15000;
        [kPlayer setPlayerProgress:((float)NowTime/(float)self.duration)];
    }else{
        [kPlayer setPlayerProgress:0];
    }
}

#pragma mark - dataSouce
//有几行
- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView {
    return self.dataSouce.count;
}
//行中有几列
- (NSInteger)pickerView:(UIPickerView *)pickerView numberOfRowsInComponent:(NSInteger)component {
    NSArray * Arr = self.dataSouce[component];
    return Arr.count;
}
//列显示的数据
- (NSString *)pickerView:(UIPickerView *)pickerView titleForRow:(NSInteger) row forComponent:(NSInteger)component {
    return self.dataSouce[component][row];
}

#pragma mark - delegate
// 选中某一组的某一行
- (void)pickerView:(UIPickerView *)pickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
    NSString *selFood = self.dataSouce[component][row];
    NSLog(@"%@", selFood);
    if (component == 0) {
        self.XiaoShi = row;
    }
    if (component == 1) {
        self.FenZhong = row;
    }
}

#pragma mark - GKDownloadManagerDelegate
- (void)gkDownloadManager:(GKDownloadManager *)downloadManager downloadModel:(GKDownloadModel *)downloadModel stateChanged:(GKDownloadManagerState)state {
    if ([self.bookDetaModel._id isEqualToString:downloadModel.fileBookId]) {
        
//        GKActionSheetItem *downloadItem = [GKActionSheetItem new];
//        
//        if (state == GKDownloadManagerStateFinished) {
//            
//            dispatch_async(dispatch_get_main_queue(), ^{
//                // 下载图片及歌词
//                NSData *imgData = [NSData dataWithContentsOfURL:[NSURL URLWithString:downloadModel.fileCover]];
//                [imgData writeToFile:downloadModel.fileImagePath atomically:YES];
//                
//                // 歌词
//                NSData *lrcData = [NSData dataWithContentsOfURL:[NSURL URLWithString:downloadModel.fileLyric]];
//                [lrcData writeToFile:downloadModel.fileLyricPath atomically:YES];
//                
//                downloadItem.title      = @"删除下载";
//                downloadItem.imgName    = @"cm2_lay_icn_dlded_new";
//                downloadItem.tagImgName = @"cm2_lay_icn_dlded_check";
//            });
//        }else {
//            downloadItem.imgName    = @"cm2_lay_icn_dld_new";
//            downloadItem.title      = @"下载";
//        }
//        
//        if ([GKActionSheet hasShow]) {
//            [GKActionSheet updateActionSheetItemWithIndex:1 item:downloadItem];
//        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.MainTableView reloadData];
        });
    }
}

- (void)gkDownloadManager:(GKDownloadManager *)downloadManager downloadModel:(GKDownloadModel *)downloadModel totalSize:(NSInteger)totalSize downloadSize:(NSInteger)downloadSize progress:(float)progress{
    if ([self.bookDetaModel._id isEqualToString:downloadModel.fileBookId]) {
        NSArray *musicList = self.MuLuTableAry;
        __block NSUInteger currentIndex = 0;
        [musicList enumerateObjectsUsingBlock:^(BookChapterDetailsModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.chapterid isEqualToString:downloadModel.fileChapterId]) {
                currentIndex = idx;
                *stop = YES;
            }
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:currentIndex inSection:0];
            [self.MainTableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath,nil] withRowAnimation:UITableViewRowAnimationNone];
            ListenDownloadTableViewCell *cell = [self.MainTableView cellForRowAtIndexPath:indexPath];
            cell.ProgressView.progressValue = progress;
        });
    }
}

#pragma mark - 懒加载
- (int)SYZJNum{
    if (!_SYZJNum) {
        _SYZJNum = 0;
    }
    return _SYZJNum;
}

- (long)DJSNum{
    if (!_DJSNum) {
        _DJSNum = 0;
    }
    return _DJSNum;
}

- (NSMutableArray *)DownloadTableAry {
    if (!_DownloadTableAry) {
        _DownloadTableAry = [[NSMutableArray alloc]init];
    }
    return _DownloadTableAry;
}

- (NSMutableArray *)ClcokTableAry {
    if (!_ClcokTableAry) {
        _ClcokTableAry = [[NSMutableArray alloc]initWithArray:@[Localized(@"不开启", nil),
                                                                Localized(@"听完本章后", nil),
                                                                Localized(@"听完两章后", nil),
                                                                Localized(@"听完三章后", nil),
                                                                Localized(@"15分钟后", nil),
                                                                Localized(@"30分钟后", nil),
                                                                Localized(@"60分钟后", nil),
                                                                Localized(@"90分钟后", nil),
                                                                Localized(@"自定义", nil)]];
    }
    return _ClcokTableAry;
}

- (NSMutableArray *)SpeedTableAry {
    if (!_SpeedTableAry) {
        _SpeedTableAry = [[NSMutableArray alloc]initWithArray:@[Localized(@"0.5倍数", nil),
                                                                Localized(@"0.75倍数", nil),
                                                                Localized(@"1.0倍数", nil),
                                                                Localized(@"1.5倍数", nil),
                                                                Localized(@"2.0倍数", nil)]];
    }
    return _SpeedTableAry;
}

- (NSMutableArray *)MuLuTableAry {
    if (!_MuLuTableAry) {
        _MuLuTableAry = [[NSMutableArray alloc]init];
    }
    return _MuLuTableAry;
}

- (void)startTimer {
    if (self.playTimer) return;
    self.playTimer = [GKTimer scheduledTimerWithTimeInterval:1.0f target:self selector:@selector(timerAction:) userInfo:nil repeats:YES];
}

- (void)stopTimer {
    if (self.playTimer) {
        [self.playTimer invalidate];
        self.playTimer = nil;
    }
}

- (void)timerAction:(id)sender {
    if (self.DJSNum>0) {
        self.DJSNum = self.DJSNum-1;
        dispatch_async(dispatch_get_main_queue(), ^{
            self.BoClockLab.text = [GKWYMusicTool timeStrWithSecTime:self.DJSNum];
        });
    }else{
        self.DJSNum = 0;
        [self stopTimer];
        [self pauseMusic];
        self.playStyle = GKWYPlayerPlayStyleLoop;
        self.BoClockLab.text = Localized(@"定时", nil);
        
        self.BoClockImgV.alpha = 1;
        self.BoClockLab.alpha = 1;
    }
}

-(UISlider *)BFJDslider{
    if (!_BFJDslider) {
        _BFJDslider = [[UISlider alloc] init];
        _BFJDslider.minimumValue = 0;
        _BFJDslider.maximumValue = 1.0;
        _BFJDslider.minimumTrackTintColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _BFJDslider.maximumTrackTintColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.28];
        [_BFJDslider setThumbImage:[self thumbImage] forState:UIControlStateNormal];
        [_BFJDslider setThumbImage:[self thumbImage] forState:UIControlStateHighlighted];
        _BFJDslider.continuous = NO;//默认yes 设置为no 则每次滑块停止移动后才触发事件
        [_BFJDslider addTarget:self action:@selector(changeMsg:) forControlEvents:UIControlEventValueChanged];
    }
    return _BFJDslider;
}

#pragma mark showMsg 拖动进度
-(void)changeMsg:(UISlider *)sender
{
    CGFloat value = sender.value;
    self.NowTimeLab.text = [GKWYMusicTool timeStrWithMsTime:(self.duration * value)];
    if (self.isPlaying) {
        [kPlayer setPlayerProgress:value];
    }else {
        self.toSeekProgress = value;
    }
}

-(UIImage *)thumbImage
{
    CGRect rect = CGRectMake(0, 0, 10,10);
    UIBezierPath *path = [UIBezierPath bezierPath];
    path.lineWidth = 5;
    [path addArcWithCenter:CGPointMake(rect.size.width/2, rect.size.height/2) radius:5 startAngle:0 endAngle:2*M_PI clockwise:YES];
    
    UIImage *image = nil;
    UIGraphicsBeginImageContextWithOptions(rect.size, NO, 0);
    {
        [UIColorFromRGB(0xFFFFFF) setFill];
        [path fill];
        image = UIGraphicsGetImageFromCurrentImageContext();
    }
    UIGraphicsEndImageContext();
    return image;
}

- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.alpha = 1;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}

- (void)maskBtnDidClick {
    [self.maskBtn removeFromSuperview];
    
    [UIView animateWithDuration:0.3 animations:^{
        self.FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
        self.PopTabListBgView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-323);
        self.PopChooseZDYTimeBgView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 270+LL_TabbarSafeBottomMargin);
        self.PopSpeedBottomView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 272);
    } completion:^(BOOL finished) {
        self.FXView = nil;
        self.PopTabListBgView = nil;
        self.PopChooseZDYTimeBgView = nil;
        self.PopSpeedBottomView = nil;
    }];
}

- (void)NowMaskDidClick {
    [self.maskBtn removeFromSuperview];
    
    self.FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
    self.PopTabListBgView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-323);
    self.PopChooseZDYTimeBgView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 270+LL_TabbarSafeBottomMargin);
    self.PopSpeedBottomView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 272);
    
    self.FXView = nil;
    self.PopTabListBgView = nil;
    self.PopChooseZDYTimeBgView = nil;
    self.PopSpeedBottomView = nil;
}


- (UIView *)PopChooseZDYTimeBgView {
    if (!_PopChooseZDYTimeBgView) {
        _PopChooseZDYTimeBgView = [[UIView alloc]init];
        _PopChooseZDYTimeBgView.backgroundColor = [UIColor whiteColor];
        _PopChooseZDYTimeBgView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 270+LL_TabbarSafeBottomMargin);
        [_PopChooseZDYTimeBgView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        UIButton * quxiaoButton = [UIButton buttonWithType:UIButtonTypeCustom];
        quxiaoButton.frame = CGRectMake(0,5, LL_ScreenWidth/2, 40);
        [quxiaoButton setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateNormal];
        [quxiaoButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [quxiaoButton addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_PopChooseZDYTimeBgView addSubview:quxiaoButton];
        
        UIButton * confirmButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [confirmButton addTarget:self action:@selector(confirm) forControlEvents:UIControlEventTouchUpInside];
        [confirmButton setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [confirmButton setTitle:@"确定" forState:UIControlStateNormal];
        confirmButton.frame = CGRectMake(LL_ScreenWidth/2, 5, LL_ScreenWidth/2, 40);
        [_PopChooseZDYTimeBgView addSubview:confirmButton];
        
        [_PopChooseZDYTimeBgView addSubview:self.pickerView];
    }
    return _PopChooseZDYTimeBgView;
}

- (void)confirm{
    
}

- (UIPickerView *)pickerView {
    if (!_pickerView) {
        _pickerView = [[UIPickerView alloc] initWithFrame:CGRectMake(0, 40, self.view.bounds.size.width, 230)];
        _pickerView.delegate = self;
        _pickerView.dataSource = self;
//        _pickerView.showsSelectionIndicator = YES;
    }
    return _pickerView;
}

- (NSArray *)dataSouce {
    if (!_dataSouce) {
        _dataSouce = @[@[@"0小时",@"1小时",@"2小时",@"3小时",@"4小时",@"5小时",@"6小时",@"7小时",@"8小时",@"9小时",@"10小时",@"11小时",@"12小时",@"13小时",@"14小时",@"15小时",@"16小时",@"17小时",@"18小时",@"19小时",@"20小时",@"21小时",@"22小时",@"23小时"],@[@"5分钟",@"10分钟",@"15分钟",@"20分钟",@"25分钟",@"30分钟",@"35分钟",@"40分钟",@"45分钟",@"50分钟",@"55分钟"]];
    }
    return _dataSouce;
}

- (UIView *)PopSpeedBottomView{
    if (_PopSpeedBottomView == nil) {
        _PopSpeedBottomView = [[UIView alloc]init];
        _PopSpeedBottomView.backgroundColor = [UIColor whiteColor];
        _PopSpeedBottomView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 272);
        [_PopSpeedBottomView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];

        UILabel *YSSZLab = [[UILabel alloc]init];
        YSSZLab.frame = CGRectMake(0, 14, LL_ScreenWidth, 25);
        YSSZLab.textColor = HexStringColor(@"#333333");
        YSSZLab.font = BoldFont(18);
        YSSZLab.textAlignment = 1;
        YSSZLab.text = Localized(@"语速设置", nil);
        [_PopSpeedBottomView addSubview:YSSZLab];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 53, LL_ScreenWidth, 1);
        HeadWView.backgroundColor = HexStringColor(@"#F4F4F4");
        [_PopSpeedBottomView addSubview:HeadWView];
        
        UILabel *ManLab = [[UILabel alloc]init];
        ManLab.frame = CGRectMake(18, 84, 28, 25);
        ManLab.textColor = HexStringColor(@"#333333");
        ManLab.font = kFont(18);
        ManLab.textAlignment = 0;
        ManLab.text = Localized(@"慢", nil);
        [_PopSpeedBottomView addSubview:ManLab];
        
        UILabel *KuaiLab = [[UILabel alloc]init];
        KuaiLab.frame = CGRectMake(LL_ScreenWidth-18-28, 84, 28, 25);
        KuaiLab.textColor = HexStringColor(@"#333333");
        KuaiLab.font = kFont(18);
        KuaiLab.textAlignment = 2;
        KuaiLab.text = Localized(@"快", nil);
        [_PopSpeedBottomView addSubview:KuaiLab];
        
        _SpeedBgAry = [[NSMutableArray alloc]init];
        for (int i = 0; i<7; i++) {
            UIView * SpBGView = [[UIView alloc]init];
            SpBGView.frame = CGRectMake(51+(LL_ScreenWidth-102-6)/6.0*i, 94, 6, 6);
            SpBGView.backgroundColor = HexStringColor(@"#F2F2F2");
            SpBGView.layer.cornerRadius = 3;
            SpBGView.layer.masksToBounds = YES;
            [_PopSpeedBottomView addSubview:SpBGView];
            
            UILabel * SpShowLab = [[UILabel alloc]init];
            SpShowLab.textColor = HexStringColor(@"#BABABA");
            SpShowLab.frame = CGRectMake(41-5+(LL_ScreenWidth-102-6)/6.0*i, 106, 36, 17);
            SpShowLab.textAlignment = 1;
            SpShowLab.font = kFont(12);
            [_PopSpeedBottomView addSubview:SpShowLab];
            
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                SpBGView.backgroundColor = HexStringColor(@"#484848");
                SpShowLab.textColor = HexStringColor(@"#707070");
            }
            
            if (i == 0) {
                SpShowLab.text = Localized(@"0.5x", nil);
            }else if (i == 1) {
                SpShowLab.text = Localized(@"0.75x", nil);
            }else if (i == 2) {
                SpBGView.backgroundColor = HexStringColor(@"#FF544C");
                SpShowLab.text = Localized(@"1x", nil);
            }else if (i == 3) {
                SpShowLab.text = Localized(@"1.5x", nil);
            }else if (i == 4) {
                SpShowLab.text = Localized(@"2x", nil);
            }else if (i == 5) {
                SpShowLab.text = Localized(@"2.5x", nil);
            }else if (i == 6) {
                SpShowLab.text = Localized(@"3x", nil);
            }else if (i == 7) {
                SpShowLab.text = Localized(@"3.5x", nil);
            }
            [_SpeedBgAry addObject:SpBGView];
        }
        
        _SpeedSlider = [[UISlider alloc] init];
        _SpeedSlider.minimumValue = 0;
        _SpeedSlider.maximumValue = 3.0;
        _SpeedSlider.minimumTrackTintColor = HexStringColor(@"#FF544C");
        _SpeedSlider.maximumTrackTintColor = HexStringColor(@"#F2F2F2");
        [_SpeedSlider setThumbImage:[self SpeedImage] forState:UIControlStateNormal];
        [_SpeedSlider setThumbImage:[self SpeedImage] forState:UIControlStateHighlighted];
        _SpeedSlider.continuous = YES;//默认yes 设置为no 则每次滑块停止移动后才触发事件
        [_SpeedSlider addTarget:self action:@selector(changeSpeed:) forControlEvents:UIControlEventValueChanged];
        _SpeedSlider.frame = CGRectMake(51, 82, LL_ScreenWidth-102, 30);
        _SpeedSlider.value = 1;
        [_PopSpeedBottomView addSubview:_SpeedSlider];
        
        UIButton * ClickBtn = [[UIButton alloc]init];
        ClickBtn.frame = CGRectMake(18, 176, LL_ScreenWidth-36, 46);
        [ClickBtn setTitle:Localized(@"关闭", nil) forState:UIControlStateNormal];
        ClickBtn.titleLabel.font = kFont(16);
        [ClickBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        ClickBtn.backgroundColor = HexStringColor(@"#F6F6F6");
        ClickBtn.layer.cornerRadius = 23;
        ClickBtn.layer.masksToBounds = YES;
        [ClickBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_PopSpeedBottomView addSubview:ClickBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _PopSpeedBottomView.backgroundColor = HexStringColor(@"#1F1F1F");
            YSSZLab.textColor = HexStringColor(@"#FFFFFF");
            HeadWView.backgroundColor = HexStringColor(@"#313131");
            ManLab.textColor = HexStringColor(@"#FFFFFF");
            KuaiLab.textColor = HexStringColor(@"#FFFFFF");
            [ClickBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            ClickBtn.backgroundColor = HexStringColor(@"#313131");
            _SpeedSlider.minimumTrackTintColor = HexStringColor(@"#FF544C");
            _SpeedSlider.maximumTrackTintColor = HexStringColor(@"#484848");
        }
    }
    return _PopSpeedBottomView;
}

#pragma mark changeSpeed 改变语速
-(void)changeSpeed:(UISlider *)sender
{
    CGFloat value = sender.value;
    
    int aaa = 0;
    if (value>=0&&value<0.25) {
        self.currentYuSu = Localized(@"0.5倍数", nil);
        [kPlayer setPlayerPlayRate:0.5];
        self.BoSpeedLab.text = Localized(@"0.5X", nil);
        _SpeedSlider.value = 0;
        aaa = 0;
    }else if (value>=0.25&&value<0.75) {
        self.currentYuSu = Localized(@"0.75倍数", nil);
        [kPlayer setPlayerPlayRate:0.75];
        self.BoSpeedLab.text = Localized(@"0.75X", nil);
        _SpeedSlider.value = 0.5;
        aaa = 1;
    }else if (value>=0.75&&value<1.25) {
        self.currentYuSu = Localized(@"1.0倍数", nil);
        [kPlayer setPlayerPlayRate:1.0];
        self.BoSpeedLab.text = Localized(@"1.0X", nil);
        _SpeedSlider.value = 1.0;
        aaa = 2;
    }else if (value>=1.25&&value<1.75) {
        self.currentYuSu = Localized(@"1.5倍数", nil);
        [kPlayer setPlayerPlayRate:1.25];
        self.BoSpeedLab.text = Localized(@"1.5X", nil);
        _SpeedSlider.value = 1.5;
        aaa = 3;
    }else if (value>=1.75&&value<2.25) {
        self.currentYuSu = Localized(@"2.0倍数", nil);
        [kPlayer setPlayerPlayRate:1.5];
        self.BoSpeedLab.text = Localized(@"2.0X", nil);
        _SpeedSlider.value = 2.0;
        aaa = 4;
    }else if (value>=2.25&&value<2.75) {
        self.currentYuSu = Localized(@"2.5倍数", nil);
        [kPlayer setPlayerPlayRate:1.75];
        self.BoSpeedLab.text = Localized(@"2.5X", nil);
        _SpeedSlider.value = 2.5;
        aaa = 5;
    }else if (value>=2.75&&value<=3) {
        self.currentYuSu = Localized(@"3.0倍数", nil);
        [kPlayer setPlayerPlayRate:2.0];
        self.BoSpeedLab.text = Localized(@"3.0X", nil);
        _SpeedSlider.value = 3.0;
        aaa = 6;
    }
//    AudioServicesPlaySystemSoundWithCompletion(1519, ^{});
//    AudioServicesPlaySystemSoundWithCompletion(1520, ^{});
    
    if (value==0||value==0.5||value==1||value==1.5||value==2||value==2.5||value==3) {
        UIImpactFeedbackGenerator *feedBackGenertor = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleHeavy];
        [feedBackGenertor impactOccurred];
    }
    
    
    for (int i = 0; i<_SpeedBgAry.count; i++) {
        UIView * SPBV = _SpeedBgAry[i];
        if (i<=aaa) {
            SPBV.backgroundColor = HexStringColor(@"#FF544C");
        }else{
            SPBV.backgroundColor = HexStringColor(@"#F2F2F2");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                SPBV.backgroundColor = HexStringColor(@"#484848");
            }
        }
    }
//    [self maskBtnDidClick];
//    self.NowTimeLab.text = [GKWYMusicTool timeStrWithMsTime:(self.duration * value)];
//    if (self.isPlaying) {
//        [kPlayer setPlayerProgress:value];
//    }else {
//        self.toSeekProgress = value;
//    }
}

-(UIImage *)SpeedImage
{
    CGRect rect = CGRectMake(0, 0, 14,14);
    UIBezierPath *path = [UIBezierPath bezierPath];
    path.lineWidth = 5;
    [path addArcWithCenter:CGPointMake(rect.size.width/2, rect.size.height/2) radius:7 startAngle:0 endAngle:2*M_PI clockwise:YES];
    
    UIImage *image = nil;
    UIGraphicsBeginImageContextWithOptions(rect.size, NO, 0);
    {
        [UIColorFromRGB(0xFF544C) setFill];
        [path fill];
        image = UIGraphicsGetImageFromCurrentImageContext();
    }
    UIGraphicsEndImageContext();
    return image;
}



- (UIView *)YinYuanView {
    if (!_YinYuanView) {
        _YinYuanView = [[UIView alloc]init];
        _YinYuanView.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:0.29];
        _YinYuanView.frame = CGRectMake(18, LL_ScreenHeight-34-34, LL_ScreenWidth-18-142, 34);
        _YinYuanView.layer.cornerRadius = 17;
        _YinYuanView.layer.masksToBounds = YES;

        _BoYinYuanLab = [[UILabel alloc]init];
        _BoYinYuanLab.frame = CGRectMake(16, 0, LL_ScreenWidth-18-142-16-10-12-12, 34);
        _BoYinYuanLab.font = kFont(16);
        _BoYinYuanLab.textColor = HexStringColor(@"#FFFFFF");
        _BoYinYuanLab.textAlignment = 0;
        [_YinYuanView addSubview:_BoYinYuanLab];
        
        UIImageView * RgImgV = [[UIImageView alloc]init];
        RgImgV.frame = CGRectMake(LL_ScreenWidth-18-142-12-12, 11, 12, 12);
        RgImgV.image = [UIImage imageNamed:@"Listen_icon_boYYJT"];
        [_YinYuanView addSubview:RgImgV];
        
        NSMutableArray * TTsArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppListenTTSPer]]];
        if (TTsArr.count>0) {
            NSDictionary *FDic = TTsArr[0];
            self.currentPerId = [NSString stringWithFormat:@"%@",FDic[@"per"]];
            self.BoYinYuanLab.text = [NSString stringWithFormat:@"%@",FDic[@"name"]];
        }
        
        UIButton * ClickBtn = [[UIButton alloc]init];
        ClickBtn.frame = CGRectMake(0, 0, LL_ScreenWidth-18-142, 34);
        [ClickBtn addTarget:self action:@selector(ClickOpenChooseYinYuan) forControlEvents:UIControlEventTouchUpInside];
        [_YinYuanView addSubview:ClickBtn];
    }
    return _YinYuanView;
}

-(void)ClickOpenChooseYinYuan{
    [self NowMaskDidClick];
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.PopTabListBgView];
    self.PopTabListBgView.hidden = YES;
    self.PopTabListBgView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-323);
    
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
    [UIView animateWithDuration:0.3 animations:^{
        self.PopTabListBgView.frame = CGRectMake(0, 323, LL_ScreenWidth, LL_ScreenHeight-323);
        self.PopTabListBgView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
    self.TableViewShowType = @"声音选择";
    _PopTitleLab.text = Localized(@"声音选择", nil);
    _PopTabLeftBtn.hidden = YES;
    _PopTabRightBtn.hidden = YES;
    _ZXDXImgView.hidden = YES;
    _ZXLab.hidden = YES;
    _PopCloseBtn.hidden = NO;
    _PopGoDowloadCenterBtn.hidden = YES;
    _PopDowloadBtn.hidden = YES;
    _TableViewHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 6);
    _MuLuNumLab.hidden = YES;
    _GoBulkSubscriptionBtn.hidden = YES;
    [self.MainTableView reloadData];
}

- (UIView *)PopTabListBgView{
    if (_PopTabListBgView == nil) {
        _PopTabListBgView = [[UIView alloc]init];
        _PopTabListBgView.backgroundColor = [UIColor whiteColor];
        _PopTabListBgView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-323);
        [_PopTabListBgView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        _PopTitleLab = [[UILabel alloc]init];
        _PopTitleLab.frame = CGRectMake(0, 14, LL_ScreenWidth, 25);
        _PopTitleLab.textColor = HexStringColor(@"#333333");
        _PopTitleLab.font = BoldFont(18);
        _PopTitleLab.textAlignment = 1;
        [_PopTabListBgView addSubview:_PopTitleLab];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 53, LL_ScreenWidth, 1);
        HeadWView.backgroundColor = HexStringColor(@"#F4F4F4");
        [_PopTabListBgView addSubview:HeadWView];
        
//        _PopTabLeftBtn = [[UIButton alloc] init];
//        [_PopTabLeftBtn setImage:[UIImage imageNamed:@"Listen_icon_PopViewLeftBtn"] forState:UIControlStateNormal];
//        _PopTabLeftBtn.frame = CGRectMake(6, 9, 44, 44);
//        [_PopTabLeftBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
//        [_PopTabListBgView addSubview:_PopTabLeftBtn];

        _PopTabRightBtn = [[UIButton alloc] init];
//        [_PopTabRightBtn setTitle:Localized(@"全选", nil) forState:UIControlStateNormal];
//        _PopTabRightBtn.titleLabel.font = kFont(16);
//        [_PopTabRightBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
//        CGRect namerect = [Localized(@"全选", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
//        _PopTabRightBtn.frame = CGRectMake(LL_ScreenWidth-namerect.size.width-16-10, 10, namerect.size.width+20, 42);
        [_PopTabRightBtn addTarget:self action:@selector(AllChooseClick) forControlEvents:UIControlEventTouchUpInside];
        [_PopTabListBgView addSubview:_PopTabRightBtn];
        
        _PopTabRightBtn.frame = CGRectMake(screenWidth-86 , 4, 86, 45);
        
        _ZXDXImgView = [[UIImageView alloc]init];
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX"];
        _ZXDXImgView.frame = CGRectMake(screenWidth-36, 17, 18, 18);
        [_PopTabListBgView addSubview:_ZXDXImgView];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX_Dark"];
        }
        _ZXLab = [[UILabel alloc] init];
        _ZXLab.font = kFont(18);
        _ZXLab.textColor = HexStringColor(@"#333333");
        _ZXLab.frame = CGRectMake(screenWidth-138, 14, 100, 25);
        _ZXLab.textAlignment = 2;
        _ZXLab.text = Localized(@"MLdaoxuTitle", nil);
        [_PopTabListBgView addSubview:_ZXLab];
        
        _descSorted = NO;
        
        self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 54, LL_ScreenWidth, LL_ScreenHeight-323-54-62-LL_TabbarSafeBottomMargin) style:UITableViewStylePlain];
        self.MainTableView.delegate = self;
        self.MainTableView.dataSource = self;
        self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        self.MainTableView.backgroundColor = [UIColor whiteColor];
        [_PopTabListBgView addSubview:self.MainTableView];
        
        self.TableViewHeadView = [[UIView alloc]init];
        self.TableViewHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 6);
        
        _MuLuNumLab = [[UILabel alloc]init];
        _MuLuNumLab.frame = CGRectMake(16, 18, LL_ScreenWidth-32, 20);
        _MuLuNumLab.font = kFont(14);
        _MuLuNumLab.textColor = HexStringColor(@"#9C9C9C");
        [self.TableViewHeadView addSubview:_MuLuNumLab];
        
        _GoBulkSubscriptionBtn = [[UIButton alloc]init];
        [_GoBulkSubscriptionBtn setTitle:Localized(@"bookPLDYTitle", nil) forState:UIControlStateNormal];
        _GoBulkSubscriptionBtn.titleLabel.font = kFont(14);
        [_GoBulkSubscriptionBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        _GoBulkSubscriptionBtn.backgroundColor = HexStringColor(@"#FF544C");
        _GoBulkSubscriptionBtn.frame = CGRectMake(LL_ScreenWidth-16-80, 8, 80, 30);
        [_GoBulkSubscriptionBtn addTarget:self action:@selector(GoBulkSubscriptionClick) forControlEvents:UIControlEventTouchUpInside];
        _GoBulkSubscriptionBtn.layer.cornerRadius = 15;
        _GoBulkSubscriptionBtn.layer.masksToBounds = YES;
        [self.TableViewHeadView addSubview:_GoBulkSubscriptionBtn];
        
        self.MainTableView.tableHeaderView = self.TableViewHeadView;

        _PopTabListBottomView = [[UIView alloc]init];
        _PopTabListBottomView.frame = CGRectMake(0, LL_ScreenHeight-323-62-LL_TabbarSafeBottomMargin, LL_ScreenWidth, LL_TabbarSafeBottomMargin+62);
        [_PopTabListBgView addSubview:_PopTabListBottomView];

        _PopGoDowloadCenterView = [[UIView alloc]init];
        _PopGoDowloadCenterView.frame = CGRectMake(20, 8, LL_ScreenWidth/2.0-20, 40);
        [_PopTabListBottomView addSubview:_PopGoDowloadCenterView];
        _PopDowloadListNumLab = [[UILabel alloc]init];
        _PopDowloadListNumLab.font = kFont(14);
        _PopDowloadListNumLab.textColor = HexStringColor(@"#9C9C9C");
        [_PopTabListBottomView addSubview:_PopDowloadListNumLab];
        
        _PopCloseBtn = [[UIButton alloc] init];
        [_PopCloseBtn setTitle:Localized(@"关闭", nil) forState:UIControlStateNormal];
        _PopCloseBtn.titleLabel.font = kFont(16);
        [_PopCloseBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        _PopCloseBtn.frame = CGRectMake(18, 0, LL_ScreenWidth-36, 46);
        _PopCloseBtn.backgroundColor = HexStringColor(@"#F6F6F6");
        _PopCloseBtn.layer.cornerRadius = 23;
        _PopCloseBtn.layer.masksToBounds = YES;
        [_PopCloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_PopTabListBottomView addSubview:_PopCloseBtn];

        _PopGoDowloadCenterBtn = [[UIButton alloc] init];
        [_PopGoDowloadCenterBtn setTitle:Localized(@"下载列表", nil) forState:UIControlStateNormal];
        _PopGoDowloadCenterBtn.titleLabel.font = BoldFont(18);
        [_PopGoDowloadCenterBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
        _PopGoDowloadCenterBtn.frame = CGRectMake(20, 8, LL_ScreenWidth/2.0-20, 40);
        [_PopGoDowloadCenterBtn addTarget:self action:@selector(GoDowloadCenterClick) forControlEvents:UIControlEventTouchUpInside];
        [_PopTabListBottomView addSubview:_PopGoDowloadCenterBtn];
        
        _PopDowloadBtn = [[UIButton alloc] init];
        [_PopDowloadBtn setTitle:Localized(@"下载", nil) forState:UIControlStateNormal];
        _PopDowloadBtn.titleLabel.font = BoldFont(18);
        [_PopDowloadBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
        _PopDowloadBtn.backgroundColor = HexStringColor(@"#F2F2F2");
        _PopDowloadBtn.layer.cornerRadius = 20;
        _PopDowloadBtn.layer.masksToBounds = YES;
        _PopDowloadBtn.frame = CGRectMake(LL_ScreenWidth/2.0, 8, LL_ScreenWidth/2.0-20, 40);
        [_PopDowloadBtn addTarget:self action:@selector(DowClick) forControlEvents:UIControlEventTouchUpInside];
        [_PopTabListBottomView addSubview:_PopDowloadBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _PopTabListBgView.backgroundColor = HexStringColor(@"#1F1F1F");
            _PopTitleLab.textColor = HexStringColor(@"#FFFFFF");
            HeadWView.backgroundColor = HexStringColor(@"#313131");
            _ZXLab.textColor = HexStringColor(@"#FFFFFF");
            self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.TableViewHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
            _MuLuNumLab.textColor = HexStringColor(@"#9C9C9C");
            [_GoBulkSubscriptionBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            _GoBulkSubscriptionBtn.backgroundColor = HexStringColor(@"#FF544C");
            self.PopTabListBottomView.backgroundColor = HexStringColor(@"#1F1F1F");
            _PopDowloadListNumLab.textColor = HexStringColor(@"#9C9C9C");
            [_PopCloseBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            _PopCloseBtn.backgroundColor = HexStringColor(@"#313131");
        }
    }
    return _PopTabListBgView;
}

- (void)AllChooseClick{
    if ([self.TableViewShowType isEqualToString:@"目录"]) {
        NSArray * chapters = self.MuLuTableAry;
        NSArray * sortedchapters = [[chapters reverseObjectEnumerator] allObjects];
        [self.MuLuTableAry removeAllObjects];
        [self.MuLuTableAry addObjectsFromArray:sortedchapters];
        [self.MainTableView reloadData];
        if (_descSorted) {
            _ZXLab.text = Localized(@"MLdaoxuTitle", nil);
            _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX_Dark"];
            }
        } else {
            _ZXLab.text = Localized(@"MLzhengxuTitle", nil);
            _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_ZX"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_ZX_Dark"];
            }
        }
        _descSorted = !_descSorted;
//        for (int i = 0; i<self.MuLuTableAry.count; i++) {
//            BookChapterDetailsModel *EVEModel = self.MuLuTableAry[i];
//            if ([EVEModel.chapterid isEqualToString:self.bookChapterDetail.chapterid]) {
                [self.MainTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0]
                animated:YES
                  scrollPosition:UITableViewScrollPositionTop];
//            }
//        }
    }else if ([self.TableViewShowType isEqualToString:@"下载章节"]) {
        self.DownloadTableAry = [[NSMutableArray alloc]init];
        for (int i = 0; i<self.MuLuTableAry.count; i++) {
            BookChapterDetailsModel * TabMod = self.MuLuTableAry[i];
            if (TabMod.isvip) {
                
            }else{
                if ([GKWYMusicTool JudgeBookCharpter:TabMod.chapterid AndBookid:self.bookDetaModel._id AndPer:self.currentPerId]) {
                    // 已下载
                }else{
                    //未下载
                    [self.DownloadTableAry addObject:TabMod];
                }
            }
        }
        if (self.DownloadTableAry.count>0) {
            [_PopDowloadBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            _PopDowloadBtn.backgroundColor = HexStringColor(@"#FF544C");
            [self.PopDowloadBtn setTitle:[NSString stringWithFormat:Localized(@"下载(已选%@章)", nil),[NSString stringWithFormat:@"%lu",(unsigned long)self.DownloadTableAry.count]] forState:UIControlStateNormal];
        }else{
            [_PopDowloadBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
            _PopDowloadBtn.backgroundColor = HexStringColor(@"#F2F2F2");
            [_PopDowloadBtn setTitle:Localized(@"下载", nil) forState:UIControlStateNormal];
        }
        [self.MainTableView reloadData];
    }
}

- (void)GoDowloadCenterClick{
    [self NowMaskDidClick];
    ListenMyDownloadViewController *vc = [[ListenMyDownloadViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)DowClick{
    NSArray * NewArr = self.DownloadTableAry;
    for (int i = 0; i<NewArr.count; i++) {
        BookChapterDetailsModel * TabMod = NewArr[i];
        NSString * NewT = [NSString stringWithFormat:@"%@ %@",self.bookDetaModel.title,TabMod.title];
        [GKWYMusicTool downloadMusicWithCharpterId:TabMod.chapterid AndBookid:self.bookDetaModel._id AndPer:self.currentPerId AndTitle:NewT];
    }
    self.DownloadTableAry = [[NSMutableArray alloc]init];
    [_PopDowloadBtn setTitleColor:HexStringColor(@"#9C9C9C") forState:UIControlStateNormal];
    _PopDowloadBtn.backgroundColor = HexStringColor(@"#F2F2F2");
    [_PopDowloadBtn setTitle:Localized(@"下载", nil) forState:UIControlStateNormal];
    [self.MainTableView reloadData];
}

- (void)GoBulkSubscriptionClick{
    [self NowMaskDidClick];
    BulkSubscriptionViewController *vc = [[BulkSubscriptionViewController alloc] init];
    vc.NowChapterDetailsModel = self.bookChapterDetail;
    vc.BookMessageModel = self.bookDetaModel;
    [self.navigationController pushViewController:vc animated:YES];
}

- (UIView *)FXView{
    if (_FXView == nil) {
        _FXView = [[UIView alloc]init];
        _FXView.backgroundColor = [UIColor whiteColor];
        _FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
        [_FXView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        UILabel * FXZLab = [[UILabel alloc]init];
        FXZLab.frame = CGRectMake(28, 18, 200, 20);
        
        FXZLab.text = Localized(@"分享至", nil);
        FXZLab.font = kFont(14);
        [_FXView addSubview:FXZLab];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 248, LL_ScreenWidth, 1);
        [_FXView addSubview:HeadWView];
        
        UIButton* CloseBtn = [[UIButton alloc] init];
        [CloseBtn setTitle:Localized(@"取消", nil) forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        CloseBtn.frame = CGRectMake(0, 248, LL_ScreenWidth, 36+25);
        [CloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_FXView addSubview:CloseBtn];
        //,@"BookCase_FXicon_Line"
        NSArray *imgnamearr1 = @[@"BookCase_FXicon_QQ",@"BookCase_FXicon_WX",@"BookCase_FXicon_PYQ",@"BookCase_FXicon_WB",@"BookCase_FXicon_FB",@"BookCase_FXicon_LJ"];
        //,Localized(@"LINE", nil)
        NSArray *labelnamearr1 = @[Localized(@"QQ", nil),Localized(@"微信", nil),Localized(@"朋友圈", nil),Localized(@"微博", nil),Localized(@"Facebook", nil),Localized(@"复制链接", nil)];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            imgnamearr1 = @[@"DuanPing_icon_FXQQ",@"DuanPing_icon_FXWX",@"DuanPing_icon_FXPYQ",@"DuanPing_icon_FXWB",@"DuanPing_icon_FXFacebook",@"DuanPing_icon_FXWebLJ"];
            FXZLab.textColor = HexStringColor(@"#909393");
            [CloseBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#303030");
            _FXView.backgroundColor = HexStringColor(@"#252727");
        }else{
            imgnamearr1 = @[@"BookCase_FXicon_QQ",@"BookCase_FXicon_WX",@"BookCase_FXicon_PYQ",@"BookCase_FXicon_WB",@"BookCase_FXicon_FB",@"BookCase_FXicon_LJ"];
            FXZLab.textColor = HexStringColor(@"#212121");
            [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#F7F7F7");
            _FXView.backgroundColor = [UIColor whiteColor];
        }
        
        for (int i = 0; i<imgnamearr1.count; i++) {
            UIView * GNView = [[UIView alloc]init];
            GNView.frame = CGRectMake(i*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 50, LL_ScaleWidth(95.5), 95);
            [_FXView addSubview:GNView];
            if (i>3) {
                GNView.frame = CGRectMake((i-4)*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 148, LL_ScaleWidth(95.5), 95);
            }
            
            UIImageView * GNImgV = [[UIImageView alloc]init];
            GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
            [GNView addSubview:GNImgV];
            [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(10);
                make.centerX.equalTo(GNView);
                make.height.equalTo(44);
                make.width.equalTo(44);
            }];
            
            UILabel * CYGNLab = [[UILabel alloc]init];
            CYGNLab.frame = CGRectMake(0, 65, LL_ScaleWidth(95.5), 20);
            CYGNLab.text = labelnamearr1[i];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                CYGNLab.textColor = HexStringColor(@"#909393");
            }else{
                CYGNLab.textColor = HexStringColor(@"#212121");
            }
            CYGNLab.font = kFont(12);
            CYGNLab.textAlignment = 1;
            [GNView addSubview:CYGNLab];

            UIButton * ClickGNBtn = [[UIButton alloc]init];
            ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(95.5), 95);
            ClickGNBtn.tag = i;
            [ClickGNBtn addTarget:self action:@selector(ClickFX:) forControlEvents:UIControlEventTouchUpInside];
            [GNView addSubview:ClickGNBtn];
        }
    }
    return _FXView;
}
#pragma mark 分享
- (void)ClickFX:(UIButton *)Btn{
    [self maskBtnDidClick];
    if (Btn.tag == 0) {//qq
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
        }
        NSString *title = self.bookDetaModel.title;
        NSString *description = self.bookDetaModel.shortIntro;
        NSData *previewImageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]],1);
        QQApiNewsObject *newsObj = [QQApiNewsObject
                                        objectWithURL:[NSURL URLWithString:utf8String]
                                        title:title
                                        description:description
                                        previewImageData:previewImageData];
        SendMessageToQQReq *req = [SendMessageToQQReq reqWithContent:newsObj];
        //将内容分享到qq
        [QQShareManager handleQQShareWith:req];
    }else if (Btn.tag == 1) {//wx
        if ([WXApi isWXAppInstalled] && [WXApi isWXAppSupportApi]) {
            //message是多媒体分享(链接/网页/图片/音乐各种)
            //text是分享文本,两者只能选其一
            SendMessageToWXReq *req = [[SendMessageToWXReq alloc] init];
            WXMediaMessage *message = [WXMediaMessage message];
            message.title = self.bookDetaModel.title;
            message.description = self.bookDetaModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                ext.url = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.extInfo = self.bookDetaModel.title;
            }else{
                ext.url = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.extInfo = self.bookDetaModel.title;
            }
            message.mediaObject = ext;
            //默认是Session分享给朋友,Timeline是朋友圈,Favorite是收藏
            req.scene = WXSceneSession;
            [WXApi sendReq:req completion:^(BOOL success) {
            }];
          } else {
              [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
          }
    }else if (Btn.tag == 2) {//pyq
        if ([WXApi isWXAppInstalled] && [WXApi isWXAppSupportApi]) {
            //message是多媒体分享(链接/网页/图片/音乐各种)
            //text是分享文本,两者只能选其一
            SendMessageToWXReq *req = [[SendMessageToWXReq alloc] init];
            WXMediaMessage *message = [WXMediaMessage message];
            message.title = self.bookDetaModel.title;
            message.description = self.bookDetaModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                ext.url = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.extInfo = self.bookDetaModel.title;
            }else{
                ext.url = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
                ext.extInfo = self.bookDetaModel.title;
            }
            message.mediaObject = ext;
            //默认是Session分享给朋友,Timeline是朋友圈,Favorite是收藏
            req.scene = WXSceneTimeline;
            [WXApi sendReq:req completion:^(BOOL success) {
            }];
          } else {
              [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
          }
    }else if (Btn.tag == 3) {//wb
//        WBAuthorizeRequest *request = [WBAuthorizeRequest request];
//        request.redirectURI = @"http://";
//        request.scope = @"all";
//        request.userInfo = @{@"SSO_From": @"SendMessageToWeiboViewController",
//                                 @"Other_Info_1": [NSNumber numberWithInt:123],
//                                 @"Other_Info_2": @[@"obj1", @"obj2"],
//                                 @"Other_Info_3": @{@"key1": @"obj1", @"key2": @"obj2"}};
//        [WeiboSDK sendRequest:request completion:^(BOOL success) {
//        }];
        if (![WeiboSDK isWeiboAppInstalled]) {
            [MBProgressHUD an_showMessage:Localized(@"未安装微博", nil) toView:self.view];
        }else {
            WBMessageObject *message = [WBMessageObject message];
            NSString *utf8String;
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
            }else{
                utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
            }
//            message.text = self.SelectModel.title;
            message.text = utf8String;
            WBImageObject *imageObject = [WBImageObject object];
            imageObject.imageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.bookDetaModel.cover]]]], 1.0);
            message.imageObject = imageObject;
            
            WBSendMessageToWeiboRequest *request = [WBSendMessageToWeiboRequest requestWithMessage:message];
            [WeiboSDK sendRequest:request completion:^(BOOL success) {
            }];
        }
    }else if (Btn.tag == 4) {//fb
        FBSDKShareLinkContent *content = [[FBSDKShareLinkContent alloc] init];
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
        }
        content.contentURL = [NSURL URLWithString:utf8String];
//        content.imageURL = [NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.SelectModel.cover]];
//        content.contentDescription = self.SelectModel.shortIntro;
//        content.contentTitle = self.SelectModel.title;

        
//        FBSDKShareDialog *dialog = [[FBSDKShareDialog alloc] initWithViewController:self content:content delegate:self];
        FBSDKShareDialog *dialog = [FBSDKShareDialog dialogWithViewController:self withContent:content delegate:self];
        dialog.shareContent = content;
        dialog.fromViewController = self;
        dialog.delegate = self;
        dialog.mode = FBSDKShareDialogModeNative;
        [dialog show];
    }else if (Btn.tag == 5) {//lj
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.bookDetaModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.bookDetaModel._id];
        }
        NSArray *items = @[utf8String];
        [self mq_share:items target:self];
    }else if (Btn.tag == 6) {
        
    }else {
        
    }
}

#pragma mark - FaceBook Share Delegate
- (void)sharer:(id<FBSDKSharing>)sharer didCompleteWithResults:(NSDictionary *)results {
    NSString *postId = results[@"postId"];
    FBSDKShareDialog *dialog = (FBSDKShareDialog *)sharer;
    if (dialog.mode == FBSDKShareDialogModeBrowser && (postId == nil || [postId isEqualToString:@""])) {
        // 如果使用webview分享的，但postId是空的，
        // 这种情况是用户点击了『完成』按钮，并没有真的分享
        NSLog(@"Cancel");
    } else {
        NSLog(@"Success");
    }
    
}

- (void)sharer:(id<FBSDKSharing>)sharer didFailWithError:(NSError *)error {
    FBSDKShareDialog *dialog = (FBSDKShareDialog *)sharer;
    if (error == nil && dialog.mode == FBSDKShareDialogModeNative) {
        // 如果使用原生登录失败，但error为空，那是因为用户没有安装Facebook app
        // 重设dialog的mode，再次弹出对话框
        dialog.mode = FBSDKShareDialogModeBrowser;
        [dialog show];
    } else {
        NSLog(@"Failure");
    }
}

- (void)sharerDidCancel:(id<FBSDKSharing>)sharer {
    NSLog(@"Cancel");
}

-(void)mq_share:(NSArray *)items target:(id)target{
    if (items.count == 0 || target == nil) {
        return;
    }
    UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];
    if (@available(iOS 11.0, *)) {//UIActivityTypeMarkupAsPDF是在iOS 11.0 之后才有的
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail,UIActivityTypeOpenInIBooks,UIActivityTypeMarkupAsPDF];
    } else if (@available(iOS 9.0, *)) {//UIActivityTypeOpenInIBooks是在iOS 9.0 之后才有的
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail,UIActivityTypeOpenInIBooks];
    }else {
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail];
    }
    activityVC.completionWithItemsHandler = ^(UIActivityType  _Nullable activityType, BOOL completed, NSArray * _Nullable returnedItems, NSError * _Nullable activityError) {
        if (completed) {
            //            MQLog(@">>>>>success");
        }else {
            //            MQLog(@">>>>>faild");
        }
    };
    //这儿一定要做iPhone与iPad的判断，因为这儿只有iPhone可以present，iPad需pop，所以这儿actVC.popoverPresentationController.sourceView = self.view;在iPad下必须有，不然iPad会crash，self.view你可以换成任何view，你可以理解为弹出的窗需要找个依托。
    //    UIViewController *vc = target;
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        activityVC.popoverPresentationController.sourceView = self.view;
        [self presentViewController:activityVC animated:YES completion:nil];
    } else {
        [self presentViewController:activityVC animated:YES completion:nil];
    }
}



- (UIView *)FXToFriendView{
    if (_FXToFriendView == nil) {
        _FXToFriendView = [[UIView alloc]init];
        _FXToFriendView.backgroundColor = [UIColor clearColor];
        _FXToFriendView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight);
    }
    return _FXToFriendView;
}

-(UIColor *)mainColorOfImage:(UIImage *)image{
#if __IPHONE_OS_VERSION_MAX_ALLOWED > __IPHONE_6_1
    int bitmapInfo =kCGBitmapByteOrderDefault | kCGImageAlphaPremultipliedLast;
#else
   int bitmapInfo = kCGImageAlphaPremultipliedLast;
#endif
   //第一步：先把图片缩小，加快计算速度，但越小结果误差可能越大
    CGSize thumbSize=CGSizeMake(50,50);
    CGColorSpaceRef colorSpace =CGColorSpaceCreateDeviceRGB();
    CGContextRef context =CGBitmapContextCreate(NULL,
                                                 thumbSize.width,
                                                 thumbSize.height,
                                                8,//bits per component
                                                 thumbSize.width*4,
                                                 colorSpace,
                                                 bitmapInfo);
   CGRect drawRect = CGRectMake(0, 0, thumbSize.width, thumbSize.height);
   CGContextDrawImage(context, drawRect, image.CGImage);
   CGColorSpaceRelease(colorSpace);
   //第二步：取每个点的像素值
   unsigned char* data =CGBitmapContextGetData (context);
   if (data == NULL)return nil;
   NSCountedSet *cls=[NSCountedSet setWithCapacity:thumbSize.width*thumbSize.height];
   for (int x=0; x<thumbSize.width; x++) {
       for (int y=0; y<thumbSize.height; y++) {
           int offset = 4*(x*y);
           int red = data[offset];
           int green = data[offset+1];
           int blue = data[offset+2];
           int alpha =  data[offset+3];

           if (red>200&&green>200&&blue>200) {
               
           }else{
               NSArray *clr=@[@(red),@(green),@(blue),@(alpha)];
               [cls addObject:clr];
           }
           
        }
    }
    CGContextRelease(context);
   //第三步：找到出现次数最多的那个颜色
   NSEnumerator *enumerator = [cls objectEnumerator];
   NSArray *curColor = nil;
   NSArray *MaxColor=nil;
   NSUInteger MaxCount=0;
   while ( (curColor = [enumerator nextObject]) != nil ){
       NSUInteger tmpCount = [cls countForObject:curColor];
       if (tmpCount < MaxCount) continue;
        MaxCount=tmpCount;
        MaxColor=curColor;
    }
   return [UIColor colorWithRed:([MaxColor[0]intValue]/255.0f)green:([MaxColor[1]intValue]/255.0f)blue:([MaxColor[2]intValue]/255.0f)alpha:([MaxColor[3]intValue]/255.0f)];
}

@end
