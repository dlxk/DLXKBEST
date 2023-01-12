//
//  ZYHBookReadViewController.h
//  DLXK
//
//  Created by dlxk on 2021/6/10.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ZYHBookReadViewController : UIViewController

@property (nonatomic,strong) BookModel * bookDetaModel; //书籍信息

@property (nonatomic,strong) BookChapterDetailsModel * bookChapterDetail; //章节信息

@property (nonatomic,copy) NSString * ISZhiDingZhangJie; //是否是选择章节进入

@property (nonatomic,copy)NSString * LastVCName;

@end

NS_ASSUME_NONNULL_END
