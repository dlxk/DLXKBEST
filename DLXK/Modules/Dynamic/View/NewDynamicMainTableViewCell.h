//
//  NewDynamicMainTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/6/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewDynamicMainTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *UserHeadImgView;
@property (nonatomic, strong) UIImageView *GJImgView;

@property (nonatomic, strong) UILabel *UserNameLab;

@property (nonatomic, strong) UIImageView *VipImgView;
@property (nonatomic, strong) UIImageView *UserLvImgView;

@property (nonatomic, strong) UILabel *TimeLab;

@property (nonatomic, strong) UIButton *LeftCellClickBtn;

@property (nonatomic, strong) UILabel *MianContentLab;

@end

NS_ASSUME_NONNULL_END
