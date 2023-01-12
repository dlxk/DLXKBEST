//
//  DynamicDetailsTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/9/10.
//

#import <UIKit/UIKit.h>

#import "FlowReplyModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface DynamicDetailsTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *avatarImageView;
@property (nonatomic, strong) UILabel *nicknameLabel;

@property (nonatomic, strong) UILabel *timeLabel;
@property (nonatomic, strong) UIImageView *lvImageView;

@property (nonatomic, strong) UIButton *ZDBtn;
@property (nonatomic, strong) UIButton *commentButton;

@property (nonatomic, strong) UILabel *contentLabel;

@property (nonatomic, strong) UIView *ReplyBgView;

@property (nonatomic, strong) UIView *CelllineView;

@property (nonatomic, strong) FlowReplyModel *model;

@property (nonatomic, copy) void(^clickDelBlock)(void);

@end

NS_ASSUME_NONNULL_END
