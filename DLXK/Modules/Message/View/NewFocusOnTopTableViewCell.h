//
//  NewFocusOnTopTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/11/1.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewFocusOnTopTableViewCell : UITableViewCell
@property (nonatomic, strong) UIImageView *UserHeadImgView;

@property (nonatomic, strong) UILabel *LeftTopLab;

@property (nonatomic, strong) UIImageView *VipImgView;

@property (nonatomic, strong) UILabel *LeftBottomLab;

@property (nonatomic, strong) UIView *RightBgView;

@property (nonatomic, strong) UIButton *LeftCellClickBtn;
@property (nonatomic, strong) UIButton *RightHuiFenBtn;

@property (nonatomic, strong) UIView *CelllineView;

@property (nonatomic, copy) NSDictionary * TaskDic;
@property (nonatomic, strong) OtherUserModel *model;

@property (nonatomic, copy) void(^updateListBlock)(void);
@end

NS_ASSUME_NONNULL_END
