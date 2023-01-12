//
//  ReadViewScrollController.h
//  DLXK
//
//  Created by dlxk on 2021/6/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class ReadViewScrollController;
@protocol ReadViewScrollControllerDelegate <NSObject>

- (void)invokeReadViewScrollMenu:(ReadViewScrollController *)controller;

- (void)ScrollbuyBatchChapterClick;

- (void)ScrollClickBackBtn;

-(void)SCVClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)SCVClickPYBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)SCVClickFXBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)SCVClickDSBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)SCVClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;

@end

@interface ReadViewScrollController : UIViewController

@property (nonatomic,weak) id<ReadViewScrollControllerDelegate> delegate;

@property (nonatomic, strong) BookModel *BookMessageModel;
//章节总数
@property (nonatomic,copy) NSArray <BookChapterDetailsModel *>*charpterDBs;
//章节id数组
@property (nonatomic,copy) NSArray *charpterIDsArr;
//阅读进度
//当前阅读的章节
@property (nonatomic,strong) BookChapterDetailsModel * NowChapterDetailsModel;
//当前阅读的进度 章里面的页数
@property (nonatomic,assign) NSInteger Nowpage;

@property (nonatomic,assign) NSInteger IsSYZCSH;//正式加载上一章
@property (nonatomic,assign) NSInteger IsXYZCSH;//正式加载下一章

@property (nonatomic,assign) NSInteger IsSYZZJZYCCSH;//预加载

@property (nonatomic,copy)NSString * LastVCName;

- (void)CSHFF:(NSString *)Type;
//清除缓存并请求段评数量
- (void)ReloadAndPostDuanPingShuLiang;
@end

NS_ASSUME_NONNULL_END
