//
//  MessageDetailPicTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/11/12.
//

#import <UIKit/UIKit.h>
#import "MessageDetailTableViewCell.h"
NS_ASSUME_NONNULL_BEGIN

@interface MessageDetailPicTableViewCell : UITableViewCell

@property (nonatomic, strong) UILabel *headTimeLab;

@property (nonatomic, strong) UIImageView *UserHeadImgView;
@property (nonatomic, strong) UIImageView *UserDressView;
@property (nonatomic, strong) UIButton *UserClickBtn;

@property (nonatomic, strong) UIView *CellCBGView;

@property (nonatomic, strong) UIImageView *MianImgView;
@property (nonatomic, strong) UIImageView *VideoPlayerImgView;

@property (nonatomic, strong) UILabel *VideoTimeLab;

@property (nonatomic, copy) NSDictionary *mineDic;
@property (nonatomic, copy) NSDictionary *receiverDic;
@property (nonatomic, copy) NSDictionary *DataDic;

@property (nonatomic, copy)NSString *CelluserId;
@property (nonatomic, copy)NSString *messurl;

@property (nonatomic, weak) id<MessageDetailTableViewCellDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
