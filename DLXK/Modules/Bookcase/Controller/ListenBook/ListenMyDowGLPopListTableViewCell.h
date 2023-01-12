//
//  ListenMyDowGLPopListTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2022/7/13.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ListenMyDowGLPopListTableViewCellDelegate <NSObject>

-(void)ListenMyDowGLPopListTableViewCellClickCellmodel:(NSDictionary *)CellDic WithBtnType:(NSString *)BtnType;

@end

@interface ListenMyDowGLPopListTableViewCell : UITableViewCell

@property (nonatomic, strong) UILabel *BookNameLab;

@property (nonatomic, strong) UIImageView *RightChooseImage;

@property (nonatomic, strong) UIButton *ChooseBtn;

@property (nonatomic, copy) NSDictionary *CellDic;

@property (nonatomic, assign) NSInteger editType;

@property (nonatomic, weak) id<ListenMyDowGLPopListTableViewCellDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
