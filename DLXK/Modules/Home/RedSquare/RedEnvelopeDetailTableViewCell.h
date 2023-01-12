//
//  RedEnvelopeDetailTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/1/13.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RedEnvelopeDetailTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *UserImageV;

@property (nonatomic, strong) UILabel *LeftTopLab;

@property (nonatomic, strong) UILabel *LeftBottomLab;

@property (nonatomic, strong) UILabel *RightTextLab;

@property (nonatomic, strong) UILabel *RightSQZJLab;
@property (nonatomic, strong) UIImageView *ZJImgView;

@property (nonatomic, strong) UIView *CelllineView;

@property (nonatomic, copy) NSDictionary *CellDic;
@end

NS_ASSUME_NONNULL_END
