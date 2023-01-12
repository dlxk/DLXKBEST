//
//  MessageDetailMoreTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/11/19.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MessageDetailMoreTableViewCell : UITableViewCell

@property (strong, nonatomic) UILabel *BookZZL;

@property (strong, nonatomic) UIButton *RightZDGMBtn;

@property (nonatomic, strong) UIView *CelllineView;

@property (nonatomic, copy)NSString *CelluserId;
@property (nonatomic, copy) NSDictionary *CellStateDic;

@end

NS_ASSUME_NONNULL_END
