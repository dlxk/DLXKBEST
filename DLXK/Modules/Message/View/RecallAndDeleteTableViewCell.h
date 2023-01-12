//
//  RecallAndDeleteTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/11/23.
//

#import <UIKit/UIKit.h>
#import "MessageDetailTableViewCell.h"
NS_ASSUME_NONNULL_BEGIN

@interface RecallAndDeleteTableViewCell : UITableViewCell

@property (nonatomic, strong) UILabel *headTimeLab;

@property (nonatomic, copy) NSDictionary *mineDic;
@property (nonatomic, copy) NSDictionary *receiverDic;
@property (nonatomic, copy) NSDictionary *DataDic;

@property (nonatomic, copy)NSString *CelluserId;

@property (nonatomic, weak) id<MessageDetailTableViewCellDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
