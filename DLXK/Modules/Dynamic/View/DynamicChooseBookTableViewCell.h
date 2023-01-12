//
//  DynamicChooseBookTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/8/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DynamicChooseBookTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *LeftUserHeadImgView;

@property (nonatomic, strong) UILabel *LeftTopLab;

@property (nonatomic, strong) UILabel *LeftBottomLab;

@property (nonatomic, strong) UILabel *LeftReadLab;

@property (nonatomic, strong) BookModel *model;

@property (nonatomic, strong) UIImageView *RightChooseImage;
@end

NS_ASSUME_NONNULL_END
