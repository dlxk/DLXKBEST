//
//  BlockManagementTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BlockManagementTableViewCell : UITableViewCell

@property (strong, nonatomic) UIImageView *CoverImageV;

@property (strong, nonatomic) UILabel *BookNameL;//

@property (strong, nonatomic) UIButton *RightZDGMBtn;//作者

@property (nonatomic, strong) OtherUserModel *model;

@property (nonatomic, copy) void(^updateListBlock)(void);
@end

NS_ASSUME_NONNULL_END
