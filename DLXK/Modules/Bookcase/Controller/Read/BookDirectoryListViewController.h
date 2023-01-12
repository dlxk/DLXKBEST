//
//  BookDirectoryListViewController.h
//  DLXK
//
//  Created by dlxk on 2021/6/15.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
//章节目录列表 从书籍详情最新章节进入
@interface BookDirectoryListViewController : UIViewController

@property (nonatomic, strong) BookModel *BookMessageModel;

@end

NS_ASSUME_NONNULL_END
