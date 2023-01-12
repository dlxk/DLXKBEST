//
//  CreateNewSessionTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/6/14.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CreateNewSessionTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *LeftUserHeadImgView;

@property (nonatomic, strong) UILabel *LeftTopLab;

@property (nonatomic, strong) UILabel *LeftBottomLab;

@property (nonatomic, strong) UILabel *RightRedLab;

@property (nonatomic, strong) OtherUserModel *model;
@property (nonatomic, copy) NSString *TitleType;

@end

NS_ASSUME_NONNULL_END
