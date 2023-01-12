//
//  HomeNewBookItemCollectionViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/8/31.
//

#import <UIKit/UIKit.h>
//  有标签
NS_ASSUME_NONNULL_BEGIN

@interface HomeNewBookItemCollectionViewCell : UICollectionViewCell

@property (strong, nonatomic) UIView *CoverBGView;

@property (strong, nonatomic) UIImageView *CoverImageV;

@property (strong, nonatomic) UILabel *BookNameL;//书名

@property (strong, nonatomic) UILabel *BookBQL;//标签

@property (strong, nonatomic) UILabel *BookZZL;//作者

@property (nonatomic, strong) UIScrollView * headTagTitleScrollV;

@property (nonatomic, strong) BookModel *model;

@end

NS_ASSUME_NONNULL_END
