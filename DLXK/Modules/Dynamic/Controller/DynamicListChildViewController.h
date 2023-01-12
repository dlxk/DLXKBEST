//
//  DynamicListChildViewController.h
//  DLXK
//
//  Created by dlxk on 2022/6/16.
//

#import <UIKit/UIKit.h>
#import "JXCategoryListContainerView.h"
NS_ASSUME_NONNULL_BEGIN

@interface DynamicListChildViewController : UIViewController<JXCategoryListContentViewDelegate>

@property (nonatomic,copy)NSString *DynamicType;

@end

NS_ASSUME_NONNULL_END
