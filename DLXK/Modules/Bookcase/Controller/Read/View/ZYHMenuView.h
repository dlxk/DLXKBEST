//
//  ZYHMenuView.h
//  DLXK
//
//  Created by dlxk on 2021/6/15.
//

#import <UIKit/UIKit.h>

@class ZYHMenuView;
@class ZYHBottomMenuView;
@class ZYHTopMenuView;
NS_ASSUME_NONNULL_BEGIN

//@protocol ZYHCatalogViewDelegate;
//@protocol ZYHBottomMenuViewDelegate;
@protocol ZYHMenuViewDelegate <NSObject>
@optional
-(void)menuViewDidHidden:(ZYHMenuView *)menu;
-(void)menuViewDidAppear:(ZYHMenuView *)menu;

-(void)menuViewInvokeCatalog:(ZYHBottomMenuView *)bottomMenu;//点击目录

-(void)menuViewJumpChapter:(NSUInteger)chapter page:(NSUInteger)page;


-(void)gotoNight;
-(void)gotoSetting;
-(void)gotoMoreSetting;

-(void)gotoReadFontView;

-(void)gotoCache;

-(void)gotoTopLeftBack;
-(void)gotoGiftView;
-(void)gotoPLView;
-(void)gotoTopMoreView;

-(void)gotoTopZPXQ;
-(void)gotoTopWDSJ;
-(void)gotoTopTSZJ;
-(void)gotoListen;
//-(void)cancelShowMenu:(ZYHMenuView *)menu;

@end

@interface ZYHMenuView : UIView

@property (nonatomic,weak) id<ZYHMenuViewDelegate> delegate;

@property (nonatomic,strong) BookModel * NowReadbookDetaModel; //书籍信息
//章节总数
@property (nonatomic,copy) NSArray <BookChapterDetailsModel *>*charpterDBs;
@property (nonatomic,copy) NSArray *charpterIDsArr;//章节id数组，排序和上面那个数组一样，通过取下标的方法定位章节位置
//当前阅读的章节
@property (nonatomic,strong) BookChapterDetailsModel * NowChapterDetailsModel;
//当前阅读的进度 章里面的页数
@property (nonatomic,assign) NSInteger Nowpage;

-(void)showAnimation:(BOOL)animation;
-(void)hiddenAnimation:(BOOL)animation;

-(void)refreshBlackView;

//-(void)showInView:(UIView *)view;
//-(void)dismiss;
//-(void)showInView:(UIView *)view complete:(void(^)(void))complete;
//-(void)dismissComplete:(void(^)(void))complete;

@end

@protocol ZYHThemeViewDelegate <NSObject>

-(void)refreshZYHTheme;

@end
@interface ZYHThemeView : UIView//颜色选择器

@property (nonatomic,weak) id<ZYHThemeViewDelegate> delegate;
@end
NS_ASSUME_NONNULL_END
