//
//  DynamicDetailsHeadView.h
//  DLXK
//
//  Created by dlxk on 2023/1/11.
//

#import <UIKit/UIKit.h>
#import "DynamicListModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface DynamicDetailsHeadView : UIView

@property (nonatomic, strong) DynamicModel *SelectModel;

@property (nonatomic, copy) NSDictionary *SelectDic;

- (void)OpenDyHeadView;
@end

NS_ASSUME_NONNULL_END
