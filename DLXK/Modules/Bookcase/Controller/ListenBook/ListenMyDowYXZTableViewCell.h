//
//  ListenMyDowYXZTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ListenMyDowYXZTableViewCellDelegate <NSObject>

-(void)ListenMyDowYXZTableViewCellClickCellmodel:(NSDictionary *)CellDic WithBtnType:(NSString *)BtnType;

@end

@interface ListenMyDowYXZTableViewCell : UITableViewCell

@property (nonatomic, strong) UIImageView *BookCvoerImageV;

@property (nonatomic, strong) UILabel *BookNameLab;

@property (nonatomic, strong) UILabel *NumAndSizeLab;

@property (nonatomic, strong) UIButton *GuanLiBtn;

@property (nonatomic, strong) UIImageView *RightChooseImage;

@property (nonatomic, strong) UIButton *ChooseBtn;

@property (nonatomic, copy) NSDictionary *CellDic;

@property (nonatomic, assign) NSInteger editType;

@property (nonatomic, weak) id<ListenMyDowYXZTableViewCellDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
