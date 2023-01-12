//
//  LSYBatchSubscribeViewController.h
//  DuLeXingKong
//
//  Created by HE XIN on 2020/7/6.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ZYHReadBookContentViewController.h"

NS_ASSUME_NONNULL_BEGIN
//订阅下载
@interface LSYBatchSubscribeViewController : UIViewController

@property (nonatomic, strong) NSArray *chapters;
@property (nonatomic,weak) id<ZYHReadBookContentControllerDelegate> _Nullable delegate;

@property (nonatomic, strong) BookModel *BookMessageModel;
@end

NS_ASSUME_NONNULL_END
