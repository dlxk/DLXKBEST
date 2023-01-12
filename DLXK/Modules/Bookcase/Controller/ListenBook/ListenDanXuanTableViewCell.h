//
//  ListenDanXuanTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ListenDanXuanTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *LeftPlayImage;

@property (nonatomic, strong) UILabel *NameLab;

@property (nonatomic, strong) UIImageView *RightChooseImage;

- (void)SetXZType:(BOOL)type WithCellType:(NSString *)CellStr;

@end

NS_ASSUME_NONNULL_END
