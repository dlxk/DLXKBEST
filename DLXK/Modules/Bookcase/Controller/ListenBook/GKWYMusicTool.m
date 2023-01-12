//
//  GKWYMusicTool.m
//  GKWYMusic
//
//  Created by gaokun on 2018/4/20.
//  Copyright © 2018年 gaokun. All rights reserved.
//

#import "GKWYMusicTool.h"
#import "AppDelegate.h"

#define kDataPath [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject] stringByAppendingPathComponent:@"audio.json"]

#define kLovedDataPath [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject] stringByAppendingPathComponent:@"audio_love.json"]

#define kHistoryDataPath [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject] stringByAppendingPathComponent:@"search_history.json"]

@implementation GKWYMusicTool

+ (void)saveMusicList:(NSArray *)musicList {
    [NSKeyedArchiver archiveRootObject:musicList toFile:kDataPath];
}

+ (NSArray *)musicList {
    NSArray *musics = [NSKeyedUnarchiver unarchiveObjectWithFile:kDataPath];
    
    return musics;
}


#pragma mark - history
+ (NSArray *)historys {
    return [NSKeyedUnarchiver unarchiveObjectWithFile:kHistoryDataPath];
}

+ (void)saveHistory:(NSArray *)historys {
    [NSKeyedArchiver archiveRootObject:historys toFile:kHistoryDataPath];
}

+ (void)delHistoryWithIndex:(NSInteger)index {
    NSMutableArray *arr = [NSMutableArray arrayWithArray:[self historys]];
    
    [arr removeObjectAtIndex:index];
    
    [self saveHistory:arr];
}

+ (NSDictionary *)lastMusicInfo {
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"playInfo"];// 播放信息
}

+ (NSInteger)playStyle {
    return [[NSUserDefaults standardUserDefaults] integerForKey:@"playStyle"];// 播放类型
}

+ (UIViewController *)visibleViewController {
    UIViewController *rootVC = [UIApplication sharedApplication].keyWindow.rootViewController;
    return [rootVC visibleViewControllerIfExist];
}

+ (void)SetCoverImg:(NSString *)url{
    AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    [delegate.PopBookCoverImgV loadImageWithUrl:url placeHolder:@"cover_defaultW108"];
}

+ (BOOL)JudgeBookCharpter:(NSString *)Charpterid AndBookid:(NSString *)bookid AndPer:(NSString *)Perid{
    //文件地址
//    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
//    NSFileManager *fileManager = [NSFileManager defaultManager];
//
//    //bookid chapterid time时间戳
//    NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterListenBookCache/%@/%@/%@.mp3",bookid,Perid,Charpterid]];
//    NSString *dirPath = [filePath stringByDeletingLastPathComponent];
//    BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
//    //判断文件夹是否存在
//    if (isDirExist) {
//        NSLog(@"%@文件夹存在",filePath);
//        return YES;
//    }else{
//        NSLog(@"%@文件夹不存在",filePath);
//        return NO;
//    }
    return [KDownloadManager checkDownloadWithID:[NSString stringWithFormat:@"%@-%@-%@",bookid,Charpterid,Perid]];
}

+ (void)showPlayBtn {
    AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    [delegate initPlayBtn];
    [delegate.ListenPopView setHidden:NO];
    if (kWYPlayerVC.isPlaying) {
        [delegate.playBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_Stop"] forState:UIControlStateNormal];
        [delegate.PopBookCoverImgV resumeRotate];
    }else{
        [delegate.playBtn setImage:[UIImage imageNamed:@"ListenPopView_icon_play"] forState:UIControlStateNormal];
        [delegate.PopBookCoverImgV stopRotating];
    }
}

+ (void)hidePlayBtn {
    AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    [delegate.ListenPopView setHidden:YES];
    [delegate.PopBookCoverImgV stopRotating];
}

+ (void)hiddenbackgroundPlayBtn{
    AppDelegate *delegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    [delegate.ListenPopView setHidden:YES];
    [delegate.PopBookCoverImgV stopRotating];
}

+ (NSString *)networkState {
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"networkState"];// 网络状态
}

+ (void)setNetworkState:(NSString *)state {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:state forKey:@"networkState"];// 网络状态
    [defaults synchronize];
}

+ (NSString *)timeStrWithMsTime:(NSTimeInterval)msTime {
    return [self timeStrWithSecTime:msTime / 1000];
}

+ (NSString *)timeStrWithSecTime:(NSTimeInterval)secTime {
    NSInteger time = (NSInteger)secTime;
    
    if (time / 3600 > 0) { // 时分秒
        NSInteger hour   = time / 3600;
        NSInteger minute = (time % 3600) / 60;
        NSInteger second = (time % 3600) % 60;
        
        return [NSString stringWithFormat:@"%02zd:%02zd:%02zd", hour, minute, second];
    }else { // 分秒
        NSInteger minute = time / 60;
        NSInteger second = time % 60;
        
        return [NSString stringWithFormat:@"%02zd:%02zd", minute, second];
    }
}

+ (CGSize)sizeWithText:(NSString *)text font:(UIFont *)font {
    return [text sizeWithAttributes:@{NSFontAttributeName: font}];
}

+ (CGSize)sizeWithText:(NSString *)text font:(UIFont *)font maxW:(CGFloat)maxW {
    CGSize size = CGSizeMake(maxW, CGFLOAT_MAX);
    
    return [text boundingRectWithSize:size options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName: font} context:nil].size;
}

+ (void)downloadMusicWithCharpterIds:(NSArray *)ids AndBookid:(NSString *)bookid AndPer:(NSString *)Perid {
    for (int i = 0; i<ids.count; i++) {
        NSString * ChID = [NSString stringWithFormat:@"%@",ids[i]];
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:bookid];
        
        BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookid AndChapterID:ChID];
        
        NSString * NewT = [NSString stringWithFormat:@"%@ %@",bookRLMObj.bookName,ChapterDBModel.chaptersName];
        [self downloadMusicWithCharpterId:ChID AndBookid:bookid AndPer:Perid AndTitle:NewT];
    }
}

+ (void)downloadMusicWithCharpterId:(NSString *)Charpterid AndBookid:(NSString *)bookid AndPer:(NSString *)Perid AndTitle:(NSString *)name{
    GKDownloadModel *dModel = [GKDownloadModel new];
    dModel.fileID = [NSString stringWithFormat:@"%@-%@-%@",bookid,Charpterid,Perid];
    dModel.fileBookId = bookid;
    dModel.fileChapterId = Charpterid;
    dModel.fileTTSPerId = Perid;
    dModel.fileListTitle = name;
    dModel.fileUrl = @"还未请求";
    dModel.fileFormat = @"mp3";
    NSString *fileName = [NSString stringWithFormat:@"%@/%@/%@.mp3",bookid,Perid,Charpterid];
    dModel.fileName = fileName;
    dModel.fileLocalPath = [[KDownloadManager downloadDataDir] stringByAppendingPathComponent:fileName];
    [KDownloadManager addDownloadArr:@[dModel]];
    
    
}

@end
