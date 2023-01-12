//
//  AccountsSecurityTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/8/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AccountsSecurityTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *LeftStateImage;

@property (nonatomic, strong) UILabel *NameLab;
@property (nonatomic, strong) UILabel *ShowLab;

@property (nonatomic, strong) UILabel *RightLab;

@property (nonatomic, strong) UIImageView *RightCellImage;

@property (nonatomic, strong) UILabel *RightCellLab;

@property (nonatomic, copy) NSString *CellTypeStr;
@end

NS_ASSUME_NONNULL_END
