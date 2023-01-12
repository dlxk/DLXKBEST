//
//  ZYHReadBookContentViewController.h
//  DLXK
//
//  Created by dlxk on 2021/6/10.
//

#import <UIKit/UIKit.h>

@class BookChapterDBRLMObject;
@class ZYHReadBookContentViewController;

NS_ASSUME_NONNULL_BEGIN

@protocol ZYHReadBookContentControllerDelegate <NSObject>

-(void)lastPage:(ZYHReadBookContentViewController *)controller;

-(void)nextPage:(ZYHReadBookContentViewController *)controller;

-(void)invokeMenu:(ZYHReadBookContentViewController *)controller;

-(void)ClickLeftBackBtn;
-(void)ClickRightPLBtn;

- (void)lsySubscribeViewGotoCharge;//充值
- (void)lsySubscribeViewSubcribeCurrentChapter:(BookChapterDetailsModel *)CurrentChapter WithAuto:(NSString *)Auto;//订阅本章
- (void)lsySubscribeViewSubcribeBatchChapter;//批量订阅

- (void)lsySubscribeViewSubcribeBatchChapterSuccess;//批量订阅成功

@end

@protocol LSYReadViewControllerDelegate <NSObject>

-(void)readViewShowWithCGRectMake:(CGRect)frame WithType:(NSString *)type WithDid:(NSString *)did;
-(void)readViewhiddenMenu;

-(void)readViewBackNewMessArr:(NSArray *)MesArr;
-(void)readViewClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readViewClickPYBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readViewClickFXBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readViewClickDSBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readViewClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readViewClickClosePLLB;
-(void)readViewDJTXTZWithUid:(NSString *)uid;
@end

@interface ZYHReadBookContentViewController : UIViewController

@property (nonatomic,assign,getter=isMirror) BOOL mirror;   //是否是镜像，仿真翻页使用该参数

@property (nonatomic,assign,readonly) NSInteger page;   //当前阅读的页数
@property (nonatomic,assign,readonly) NSInteger charpterIndex; //当前阅读章节的索引

@property (nonatomic,strong,readonly) NSAttributedString *content;  //内容
@property (nonatomic,strong,readonly) NSString *charpter;       //章节
@property (nonatomic,assign,readonly) NSInteger totalPage;      //总页数
@property (nonatomic,assign,readonly) NSInteger totalCharpter;  //总章节

@property (nonatomic,strong) BookChapterDetailsModel *charpterModel;    //当前阅读的章节
@property (nonatomic,copy) NSString *charpterName;    //当前阅读的章节名称

@property (nonatomic,strong) NSAttributedString *charpterContent;   //当前章节的所有内容包括标题
//@property (nonatomic,strong) NSArray *pages;        //分页信息
@property (nonatomic,strong) NSDictionary *charpterDic;        //分页信息

@property (nonatomic,strong) BookModel * SonBookMessageModel; //书籍信息
//章节总数
@property (nonatomic,copy) NSArray <BookChapterDetailsModel *>*charpterDBs;
@property (nonatomic,copy) NSString *CharpterCommentCount;    //章节评论数量

@property (nonatomic,weak) id<ZYHReadBookContentControllerDelegate> delegate;

@property (nonatomic,weak) id<LSYReadViewControllerDelegate>LSYdelegate;
/// 设置内容显示
/// @param charpter 章节名称
//// @ content 内容 *old
/// @param bookMessageModel 书籍信息 *New
/// @param page 当前页数
/// @param totalPage 章节总页数
/// @param chaprterIndex 当前章节数
/// @param totalCharpter 总章节数
-(void)setCharpter:(NSString *)charpter BookMessageModel:(BookModel *)bookMessageModel page:(NSInteger)page totalPage:(NSInteger)totalPage charpterIndex:(NSInteger)chaprterIndex totalCharpter:(NSInteger)totalCharpter charpterDic:(NSDictionary *)MesDic BookChapterModel:(BookChapterDetailsModel *)bookChapterModel;

- (void)refreshView;

- (void)UpdetaRightCount:(NSString *)Str;

@property (nonatomic,strong) NSDictionary *DuanMegDic;        //段信息
- (void)UpdetaDuanDic:(NSDictionary *)Dic;

@property (nonatomic,copy)NSString * LastVCName;
@end

NS_ASSUME_NONNULL_END
