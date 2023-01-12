//
//  ListenMyDowXiaZaiZhongTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import <UIKit/UIKit.h>
#import "ListenBookDownloadProgressIconView.h"
NS_ASSUME_NONNULL_BEGIN

@protocol ListenMyDowXiaZaiZhongTableViewCellDelegate <NSObject>

-(void)ListenMyDowXiaZaiZhongTableViewCellClickCellmodel:(GKDownloadModel *)Cellmodel WithBtnType:(NSString *)BtnType;

@end

@interface ListenMyDowXiaZaiZhongTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *RightChooseImage;

@property (nonatomic, strong) UIImageView *LeftTableImage;

@property (nonatomic, strong) UILabel *BookNameLab;

@property (nonatomic, strong) UILabel *StateLab;

@property (nonatomic, strong) ListenBookDownloadProgressIconView *ProgressView;

@property (nonatomic, strong) UIButton *ChooseBtn;

@property (nonatomic, strong) GKDownloadModel *model;

@property (nonatomic, assign) NSInteger editType;

@property (nonatomic, weak) id<ListenMyDowXiaZaiZhongTableViewCellDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
