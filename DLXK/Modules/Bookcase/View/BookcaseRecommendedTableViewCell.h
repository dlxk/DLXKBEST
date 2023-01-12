//
//  BookcaseRecommendedTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/9/27.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BookcaseRecommendedTableViewCell : UITableViewCell

@property (nonatomic, strong) UIView *CellMainView;

@property (nonatomic, strong) UIImageView *CoverImageV;

@property (nonatomic, strong) UILabel *NameLab;

@property (nonatomic, strong) UILabel *ZZNameLab;

@property (nonatomic, strong) UIView *BookBQView;

@property (nonatomic, strong) UILabel *BookJJLab;

@property (nonatomic, strong) UIButton *JRSJBtn;

@property (nonatomic, copy) NSDictionary *CellDic;

@end

NS_ASSUME_NONNULL_END
