//
//  ReleaseTheDynamicViewController.h
//  DLXK
//
//  Created by dlxk on 2021/8/16.
//

#import <UIKit/UIKit.h>
#import "DynamicListModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface ReleaseTheDynamicViewController : UIViewController

@property (nonatomic,copy)NSString * ZFJRStr;
@property (nonatomic, strong) DynamicModel *SelectModel;
@property (nonatomic, copy) NSDictionary *SelectDic;
@end

NS_ASSUME_NONNULL_END
