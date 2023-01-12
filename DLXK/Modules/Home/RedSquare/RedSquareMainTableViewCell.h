//
//  RedSquareMainTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/1/6.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RedSquareMainTableViewCell : UITableViewCell
@property (nonatomic, strong) UIImageView *CellMainView;

@property (nonatomic, strong) UIImageView *CoverImageV;

@property (nonatomic, strong) UIImageView *BookBQView;

@property (nonatomic, strong) UILabel *NameLab;

@property (nonatomic, strong) UIImageView *UserImageV;

@property (nonatomic, strong) UILabel *ZZNameLab;

@property (nonatomic, strong) UILabel *BookJJLab;

@property (nonatomic, strong) UIImageView *QiangView;
@property (nonatomic, strong) UILabel *StateLab;

@property (nonatomic, strong) UIButton *JRSJBtn;

@property (nonatomic, copy) NSDictionary *CellDic;
@end

NS_ASSUME_NONNULL_END
