//
//  DynamicChooseFriendViewController.h
//  DLXK
//
//  Created by dlxk on 2021/8/16.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^SelectUserBlock)(NSDictionary *FriendMsgDic);

@interface DynamicChooseFriendViewController : UIViewController

@property (nonatomic, copy) SelectUserBlock selectBlock;

@end

NS_ASSUME_NONNULL_END
