//
//  ZYHBottomMenuView.h
//  DLXK
//
//  Created by dlxk on 2021/6/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

//@class ZYHBottomMenuView;
//@class ZYHMenuView;
//
//@protocol ZYHBottomMenuViewDelegate <NSObject>
//@optional
//
//@end

@protocol ZYHMenuViewDelegate;

@interface ZYHBottomMenuView : UIView{
}
//@property (nonatomic,weak) id<ZYHBottomMenuViewDelegate>delegate;

@property (nonatomic,weak) id<ZYHMenuViewDelegate>delegate;
//章节总数
@property (nonatomic,copy) NSArray <BookChapterDetailsModel *>*charpterDBs;
@property (nonatomic,copy) NSArray *charpterIDsArr;//章节id数组，排序和上面那个数组一样，通过取下标的方法定位章节位置
//当前阅读的章节
@property (nonatomic,strong) BookChapterDetailsModel * NowChapterDetailsModel;
//当前阅读的进度 章里面的页数
@property (nonatomic,assign) NSInteger Nowpage;

@property (nonatomic) BOOL isNightTheme;//是否打开夜间
@property (nonatomic) BOOL isSetting;//是否打开设置

- (void)refreshView;

@end

NS_ASSUME_NONNULL_END
