//
//  DynamicChooseTopicViewController.h
//  DLXK
//
//  Created by dlxk on 2022/6/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DynamicChooseTopicViewController : UIViewController

@property (nonatomic, copy) void(^clickSelectTopicBlock)(NSDictionary *TopicDic);

@end

NS_ASSUME_NONNULL_END
