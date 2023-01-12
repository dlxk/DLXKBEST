//
//  MyFCRedPacketsTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/1/11.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MyFCRedPacketsTableViewCell : UITableViewCell
@property (nonatomic, strong) UILabel *LeftTopLab;

@property (nonatomic, strong) UILabel *LeftNumLab;

@property (nonatomic, strong) UILabel *LeftBottomLab;

@property (nonatomic, strong) UILabel *RightTextLab;

@property (nonatomic, strong) UIView *CelllineView;

@property (nonatomic, copy) NSDictionary *CellDic;
@end

NS_ASSUME_NONNULL_END
