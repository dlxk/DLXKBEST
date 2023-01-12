//
//  MyAttentionTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/6/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MyAttentionTableViewCell : UITableViewCell

@property (nonatomic, strong) OtherUserModel *model;
@property (nonatomic, copy) NSString *TitleType;
@property (nonatomic, copy) void(^updateListBlock)(void);

@property (weak, nonatomic) IBOutlet UIImageView *avatarImageView;
@property (weak, nonatomic) IBOutlet UILabel *nickLabel;
@property (weak, nonatomic) IBOutlet UIButton *relationButton;
@property (weak, nonatomic) IBOutlet UIView *CellLineView;

@end

NS_ASSUME_NONNULL_END
