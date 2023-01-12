//
//  HomeRankLittleTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/11/4.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HomeRankLittleTableViewCell : UITableViewCell
@property (strong, nonatomic) UILabel *BookPMLab;//排名

@property (strong, nonatomic) UIView *CoverBGView;

@property (strong, nonatomic) UIImageView *CoverImageV;

@property (strong, nonatomic) UILabel *BookNameL;//书名

@property (strong, nonatomic) UILabel *BookZZL;//作者

@property (strong, nonatomic) UILabel *BookBQL;//标签

@property (strong, nonatomic) UIView *BookRDView;//热度
@property (strong, nonatomic) UILabel *BookRDL;//热度

@property (nonatomic, strong) BookModel *model;

@end

NS_ASSUME_NONNULL_END
