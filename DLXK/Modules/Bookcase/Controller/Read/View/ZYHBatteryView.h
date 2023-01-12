//
//  ZYHBatteryView.h
//  DLXK
//
//  Created by dlxk on 2021/6/15.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ZYHBatteryView : UIView
@property (nonatomic,strong) UIColor *batteryColor;
- (void)setBatteryValue:(NSInteger)value;
@end

NS_ASSUME_NONNULL_END
