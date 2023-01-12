//
//  MyCardStockTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/10/13.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MyCardStockTableViewCell : UITableViewCell

@property (strong, nonatomic) UIImageView *CoverBGView;

@property (strong, nonatomic) UIImageView *CoverImageV;

@property (strong, nonatomic) UILabel *BookNameL;//书名

@property (strong, nonatomic) UILabel *BookBQL;//标签

@property (strong, nonatomic) UILabel *BookZZL;//作者

@property (strong, nonatomic) UILabel *QSYLab;//去使用

@property (strong, nonatomic) UILabel *TimeLab;//去使用
@property (strong, nonatomic) UIImageView *GQImageV;

@property (copy, nonatomic) NSString *CellType;

@property (copy, nonatomic) NSDictionary *CellDic;

@end

NS_ASSUME_NONNULL_END
