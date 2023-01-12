//
//  EmailForgetPasswordViewController.h
//  DLXK
//
//  Created by dlxk on 2022/2/14.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EmailForgetPasswordViewController : UIViewController
//@"SetEmail"绑定邮箱   @"Forget"邮箱找回密码
@property (nonatomic, copy) NSString *ChangeType;

@end

NS_ASSUME_NONNULL_END
