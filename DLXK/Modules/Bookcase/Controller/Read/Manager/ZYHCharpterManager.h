//
//  ZYHCharpterManager.h
//  DLXK
//
//  Created by dlxk on 2021/6/11.
//

#import <Foundation/Foundation.h>
//@class
NS_ASSUME_NONNULL_BEGIN

#define ZYHCharpterDownloadCachePath [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject] stringByAppendingPathComponent:@"BookChapterCachePath"]

@protocol ZYHCharpterDownloadManagerDelegate <NSObject>

@optional
// 下载状态改变
- (void)ZYHCharpterDownloadManagerStateChanged;

@end


@interface ZYHCharpterManager : NSObject

+ (instancetype)sharedInstance;

@property (nonatomic, weak) id<ZYHCharpterDownloadManagerDelegate> delegate;

/** 根据id判断文件是否下载完成 */
- (BOOL)checkDownloadWithBookId:(NSString *)bookId charpterId:(NSString *)charpterId;

// 遍历文件（全部）
- (NSMutableArray <BookChapterDetailsModel *> *)downloadFileList;

// 遍历文件（已下载）
- (NSMutableArray <BookChapterDetailsModel *> *)downloadedFileList;

// 添加下载
- (void)addDownloadWithBookId:(NSString *)bookId charpterIds:(NSArray *)charpters;

// 开启下载（开启所有未下载文件）
- (void)StartDownloadList;

@property (nonatomic, strong) NSMutableArray *DownDataArr;

// 清除下载（包括下载中和等待下载的）
- (void)clearDownload;


/// 从第一章开始阅读返回第一章
/// param bookId
/// param complete
//+(void)getCharpterWithBookId:(NSString *)bookId complete:(void(^)(BOOL success,BookChapterDetailsModel *model))complete;

/// 从某一章节开始阅读
/// param bookId
/// param charpterId 阅读的章节	
/// param complete
+(void)getCharpterWithBookId:(NSString *)bookId charpterId:(NSString *)charpterId complete:(void(^)(BOOL success,BookChapterDetailsModel *model))complete;


+(void)slientDownWithBookId:(NSString *)bookId charpterIds:(NSArray *)charpters;


/// 获取所有没有内容的章节信息
/// param bookId
/// param complete
+(void)getAllNoConetntCharpterWithBookId:(NSString *)bookId complete:(void(^)(NSArray <BookChapterDetailsModel *>*charpters))complete;

@end

NS_ASSUME_NONNULL_END
