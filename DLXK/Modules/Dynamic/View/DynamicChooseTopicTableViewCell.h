//
//  DynamicChooseTopicTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/6/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DynamicChooseTopicTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *LeftUserHeadImgView;

@property (nonatomic, strong) UILabel *LeftTopLab;

@property (nonatomic, strong) UILabel *LeftBottomLab;

@property (nonatomic, strong) UIView *CellLineView;

@property (nonatomic, copy) NSDictionary *CellDic;

@end

NS_ASSUME_NONNULL_END
