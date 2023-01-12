//
//  GKWYMusicTool.h
//  GKWYMusic
//
//  Created by gaokun on 2018/4/20.
//  Copyright © 2018年 gaokun. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface GKWYMusicTool : NSObject

/**
 此方法用于保存当前正在播放的音乐列表

 @param musicList 当前正在播放的音乐列表
 */
+ (void)saveMusicList:(NSArray *)musicList;

/**
 此方法用于获取本地保存的播放器正在播放的音乐列表

 @return 音乐列表
 */
+ (NSArray *)musicList;

#pragma mark - history
+ (NSArray *)historys;
+ (void)saveHistory:(NSArray *)historys;
+ (void)delHistoryWithIndex:(NSInteger)index;

#pragma mark - 历史播放信息
+ (NSDictionary *)lastMusicInfo;
+ (NSInteger)playStyle;

#pragma mark - 其他
+ (UIViewController *)visibleViewController;

+ (void)SetCoverImg:(NSString *)url;

+ (BOOL)JudgeBookCharpter:(NSString *)Charpterid AndBookid:(NSString *)bookid AndPer:(NSString *)Perid;

+ (void)showPlayBtn;
+ (void)hidePlayBtn;

+ (void)hiddenbackgroundPlayBtn;

+ (NSString *)networkState;
+ (void)setNetworkState:(NSString *)state;

// 时间转字符串：毫秒-> string
+ (NSString *)timeStrWithMsTime:(NSTimeInterval)msTime;
// 时间转字符串：秒 -> string
+ (NSString *)timeStrWithSecTime:(NSTimeInterval)secTime;

+ (CGSize)sizeWithText:(NSString *)text font:(UIFont *)font;
+ (CGSize)sizeWithText:(NSString *)text font:(UIFont *)font maxW:(CGFloat)maxW;

// 下载
+ (void)downloadMusicWithCharpterIds:(NSArray *)ids AndBookid:(NSString *)bookid AndPer:(NSString *)Perid;

+ (void)downloadMusicWithCharpterId:(NSString *)Charpterid AndBookid:(NSString *)bookid AndPer:(NSString *)Perid AndTitle:(NSString *)name;

@end
