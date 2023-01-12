//
//  ListenBookMainViewController.h
//  DLXK
//
//  Created by dlxk on 2021/12/8.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, GKWYPlayerPlayStyle) {
    GKWYPlayerPlayStyleLoop,        // 循环播放
    GKWYPlayerPlayStyleOne,         // 单曲循环 听完本章后
    GKWYPlayerPlayStyleRandom       // 随机播放 定时播放
};

#define kWYPlayerVC [ListenBookMainViewController sharedInstance]

@interface ListenBookMainViewController : UIViewController

@property (nonatomic,strong) BookModel * bookDetaModel; //书籍信息

@property (nonatomic,strong) BookChapterDetailsModel * bookChapterDetail; //章节信息

@property (nonatomic,strong) BookChapterDetailsModel * NowPlayBookChapterModel; //章节信息

@property (nonatomic, assign) BOOL ISZhiDingZhangJie; //是否是选择章节进入

@property (nonatomic, assign) GKWYPlayerPlayStyle   playStyle;      // 循环类型

/** 当前播放的音频的id */
@property (nonatomic, copy) NSString *currentPlayId;

/** 当前播放的TTsPer的id */
@property (nonatomic, copy) NSString *currentPerId;

@property (nonatomic, copy) NSString *currentDingShi;
@property (nonatomic, copy) NSString *currentYuSu;

/** 是否正在播放 */
@property (nonatomic, assign) BOOL isPlaying;


+ (instancetype)sharedInstance;

/**
 初始化播放器数据
 */
- (void)initialData;

/**
 重置播放器书籍信息

 @param bookModel 书籍信息
 */
- (void)setPlayBook:(BookModel *)bookModel;

/**
 重置播放器书籍信息和播放当前章节
 
 @param bookModel 书籍信息
 @param bookChapterModel 指定章节
 */
- (void)playWithBookModel:(BookModel *)bookModel andBookChapterDetailsModel:(BookChapterDetailsModel *)bookChapterModel;

/**
 播放
 */
- (void)playMusic;

/**
 暂停
 */
- (void)pauseMusic;

/**
 停止
 */
- (void)stopMusic;

/**
 下一曲
 */
- (void)playNextMusic;

/**
 上一曲
 */
- (void)playPrevMusic;

@end

NS_ASSUME_NONNULL_END
