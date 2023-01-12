//
//  DynamicDetailsViewController.h
//  DLXK
//
//  Created by dlxk on 2021/9/3.
//

#import <UIKit/UIKit.h>
#import "DynamicListModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface DynamicDetailsViewController : DLTableBaseViewController

@property (nonatomic, strong) DynamicModel *SelectModel;
@property (nonatomic, copy) NSDictionary *SelectDic;

@end

NS_ASSUME_NONNULL_END
