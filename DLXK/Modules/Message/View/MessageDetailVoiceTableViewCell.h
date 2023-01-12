//
//  MessageDetailVoiceTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/11/12.
//

#import <UIKit/UIKit.h>
#import "MessageDetailTableViewCell.h"
NS_ASSUME_NONNULL_BEGIN

@interface MessageDetailVoiceTableViewCell : UITableViewCell

@property (nonatomic, strong) UILabel *headTimeLab;

@property (nonatomic, strong) UIImageView *UserHeadImgView;
@property (nonatomic, strong) UIButton *UserClickBtn;

@property (nonatomic, strong) UIView *CellCBGView;
@property (nonatomic, strong) UIView *CellWView;
@property (nonatomic, strong) UIImageView *CellBFImgView;
@property (nonatomic, strong) UIImageView *CellBFGifImgView;
@property (nonatomic, strong) UILabel *ZJContentLab;

@property (nonatomic, strong) UIView *CellRedView;

@property (nonatomic, copy) NSDictionary *mineDic;
@property (nonatomic, copy) NSDictionary *receiverDic;
@property (nonatomic, copy) NSDictionary *DataDic;

@property (nonatomic, copy)NSString *CelluserId;
@property (nonatomic, copy)NSString *messurl;

@property (nonatomic, weak) id<MessageDetailTableViewCellDelegate> delegate;

- (void)StatGif;
@end

NS_ASSUME_NONNULL_END
