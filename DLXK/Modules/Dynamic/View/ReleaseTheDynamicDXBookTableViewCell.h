//
//  ReleaseTheDynamicDXBookTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2023/1/10.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ReleaseTheDynamicDXBookTableViewCell : UITableViewCell

@property (nonatomic, strong) UIView *MainView;

@property (nonatomic, strong) UIImageView *LeftUserHeadImgView;

@property (nonatomic, strong) UILabel *LeftTopLab;

@property (nonatomic, strong) UILabel *LeftBottomLab;

@property (nonatomic, strong) UIButton *DelBtn;

@property (nonatomic, strong) BookModel *model;

@property (nonatomic, copy) void(^clickDelBlock)(void);

@end

NS_ASSUME_NONNULL_END
