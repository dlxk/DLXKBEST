//
//  HomeShortBookListTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/11/11.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HomeShortBookListTableViewCell : UITableViewCell

@property (strong, nonatomic) UIView *CoverBGView;

@property (strong, nonatomic) UIImageView *CoverImageV;

@property (strong, nonatomic) UILabel *BookNameL;//书名

@property (strong, nonatomic) UILabel *BookZZL;//作者

@property (strong, nonatomic) UILabel *BookBQL;//标签

@property (strong, nonatomic) UILabel *BookLeftL;
@property (strong, nonatomic) UILabel *BookRightL;

@property (strong, nonatomic) UIView *lineView;

@property (nonatomic, strong) BookModel *model;

@end

NS_ASSUME_NONNULL_END
