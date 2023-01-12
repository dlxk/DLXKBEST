//
//  BulkSubscriptionViewController.h
//  DLXK
//
//  Created by dlxk on 2021/8/2.
//

#import <UIKit/UIKit.h>
#import "ZYHReadBookContentViewController.h"
NS_ASSUME_NONNULL_BEGIN
//批量订阅
@interface BulkSubscriptionViewController : UIViewController

@property (nonatomic, strong) NSArray *chapters;

@property (nonatomic,weak) id<ZYHReadBookContentControllerDelegate> _Nullable delegate;

@property (nonatomic, strong) BookModel *BookMessageModel;

//点击批量订阅时传入的章节
@property (nonatomic,strong) BookChapterDetailsModel * NowChapterDetailsModel;

@end

NS_ASSUME_NONNULL_END
