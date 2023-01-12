//
//  DuanPingListView.h
//  DLXK
//
//  Created by dlxk on 2022/4/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol LSYReadViewControllerDelegate;
@interface DuanPingListView : UIView

@property (nonatomic,copy)NSDictionary *DuanMessDic;//章节数组

@property (nonatomic,weak) id<LSYReadViewControllerDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
