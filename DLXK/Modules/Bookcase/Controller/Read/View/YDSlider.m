//
//  YDSlider.m
//  DLXK
//
//  Created by 张永辉 on 2022/11/29.
//

#import "YDSlider.h"

@implementation YDSlider

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

- (CGRect)trackRectForBounds:(CGRect)bounds
{
//    CGRect result = [super trackRectForBounds:bounds];
//    result.origin.x = 0;  
//    result.origin.y = 0;
//    result.size.height = 21;
//    return result;
    return CGRectMake(0, 0, CGRectGetWidth(self.frame), 21);
}

//获取 Thumb 的尺寸，这里 Bounds 为 slider 的尺寸，trackRect 即为 track 尺寸， value 为 currentValue
//- (CGRect)thumbRectForBounds:(CGRect)bounds trackRect:(CGRect)rect value:(float)value{
//
//    rect.origin.x = rect.origin.x - 12 ;
//
//    rect.size.width = rect.size.width +20;
//
//    return CGRectInset ([super thumbRectForBounds:bounds trackRect:rect value:value], 10 , 10);
//}

@end
