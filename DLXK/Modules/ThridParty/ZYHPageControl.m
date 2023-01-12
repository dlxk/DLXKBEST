//
//  ZYHPageControl.m
//  DLXK
//
//  Created by dlxk on 2022/11/16.
//

#import "ZYHPageControl.h"

#define dotW 4
#define activeDotW 6
#define magrin 8

@implementation ZYHPageControl

- (void)setNumberOfPages:(NSInteger)numberOfPages{
    [super setNumberOfPages:numberOfPages];
    //计算圆点间距
//    CGFloat marginX = dotW + magrin;
//    //计算整个pageControll的宽度
//    CGFloat newW = (numberOfPages - 1 ) * marginX + dotW;
//    //设置新frame
//    self.frame = CGRectMake(self.frame.origin.x, self.frame.origin.y, newW, self.frame.size.height);
//    //设置居中
//    CGPoint center = self.center;
//    center.x = self.superview.center.x;
//    self.center = center;
    //遍历subview,设置圆点frame

//    for (int i=0; i<[self.subviews count]; i++) {
//        UIImageView* dot = [self.subviews objectAtIndex:i];
//        if (i == self.currentPage) {
//            [dot setFrame:CGRectMake(i * marginX, dot.frame.origin.y, dotW, dotW)];
//        }else {
//            [dot setFrame:CGRectMake(i * marginX, dot.frame.origin.y, dotW, dotW)];
//        }
//    }
}

- (void) setCurrentPage:(NSInteger)page {

    [super setCurrentPage:page];
//无效
//    for (NSUInteger subviewIndex = 0; subviewIndex < [self.subviews count]; subviewIndex++) {
//
//        UIImageView* subview = [self.subviews objectAtIndex:subviewIndex];
//
//        CGSize size;
//
//        size.height = 4;
//
//        size.width = 4;
//
//
//        [subview setFrame:CGRectMake(subview.frame.origin.x, subview.frame.origin.y,
//
//                                     size.width,size.height)];
//
//        subview.layer.masksToBounds = YES;
//    }
    

}

- (void)layoutSubviews{
    [super layoutSubviews];
    
//    //计算圆点间距
//    CGFloat marginX = dotW + magrin;
//
//    //计算整个pageControll的宽度
//    CGFloat newW = (5 - 1 ) * marginX+4;
//
//    //设置新frame
//    self.frame = CGRectMake(self.frame.origin.x, self.frame.origin.y, newW, self.frame.size.height);
//
//    //设置居中
//    CGPoint center = self.center;
//    center.x = self.superview.center.x;
//    self.center = center;
//
//    //遍历subview,设置圆点frame
//    for (int i=0; i<[self.subviews count]; i++) {
//        UIImageView* dot = [self.subviews objectAtIndex:i];
//
//        if (i == self.currentPage) {
//            [dot setFrame:CGRectMake(i * marginX, dot.frame.origin.y, dotW, dotW)];
//        }else {
//            [dot setFrame:CGRectMake(i * marginX, dot.frame.origin.y, dotW, dotW)];
//        }
//    }
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
