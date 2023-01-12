//
//  DressUpCollectionViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DressUpCollectionViewCell : UICollectionViewCell

@property (strong, nonatomic) UIView *CoverBGView;

@property (strong, nonatomic) UIImageView *UserImageV;

@property (strong, nonatomic) UIImageView *CoverImageV;

@property (strong, nonatomic) UILabel *BookNameL;//书名

@property (strong, nonatomic) UILabel *BookBQL;//标签

@property (nonatomic, copy) NSDictionary * DressDic;

@end

NS_ASSUME_NONNULL_END
