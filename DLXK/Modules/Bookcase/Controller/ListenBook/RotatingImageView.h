//
//  RotatingImageView.h
//  DLXK
//
//  Created by dlxk on 2021/12/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RotatingImageView : UIImageView
-(void) startRotating;
// 停止旋转
-(void) stopRotating;
// 恢复旋转
-(void) resumeRotate;
@end

NS_ASSUME_NONNULL_END
