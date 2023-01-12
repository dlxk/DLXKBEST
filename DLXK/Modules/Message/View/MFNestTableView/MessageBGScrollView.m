//
//  MessageBGScrollView.m
//  DLXK
//
//  Created by dlxk on 2021/10/29.
//

#import "MessageBGScrollView.h"

@implementation MessageBGScrollView


- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    if (gestureRecognizer.state != 0) {
        return YES;
    } else {
        return NO;
    }
}


@end
