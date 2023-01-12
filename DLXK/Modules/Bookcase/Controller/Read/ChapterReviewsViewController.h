//
//  ChapterReviewsViewController.h
//  DLXK
//
//  Created by dlxk on 2021/7/30.
//

#import "DLTableBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN
//章节评论
@interface ChapterReviewsViewController : DLTableBaseViewController

@property (nonatomic, strong) BookModel *BookMessageModel;

@property (nonatomic,copy) NSString * LookCharpterPLID; //是否是选择章节进入

@end

NS_ASSUME_NONNULL_END
