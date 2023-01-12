//
//  BookDetailsZYHPicCommentTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/6/2.
//

#import <UIKit/UIKit.h>
#import "CommentListModel.h"

NS_ASSUME_NONNULL_BEGIN

@protocol BookDetailsZYHPicCommentTableViewCellDelegate <NSObject>

- (void)BookDetailsZYHPicCommentTableCellClickCellmodel:(CommentModel *)Cellmodel WithBtnType:(NSString *)BtnType;

@end

@interface BookDetailsZYHPicCommentTableViewCell : UITableViewCell

@property (nonatomic, weak) id<BookDetailsZYHPicCommentTableViewCellDelegate> delegate;

@property (nonatomic, strong) CommentModel *model;

@property (nonatomic, copy) NSString *GLViewOpen;
@property (nonatomic, copy) NSString *jnumStr;


@end

NS_ASSUME_NONNULL_END
