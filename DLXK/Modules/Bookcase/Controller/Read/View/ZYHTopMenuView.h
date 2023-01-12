//
//  ZYHTopMenuView.h
//  DLXK
//
//  Created by dlxk on 2021/7/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@protocol ZYHMenuViewDelegate;
@interface ZYHTopMenuView : UIView

@property (nonatomic,strong) UIButton *LeftBackBtn;
@property (nonatomic,strong) UIButton *FDownloadBtn;
@property (nonatomic,strong) UIButton *TGiftBtn;
@property (nonatomic,strong) UIButton *TPLBtn;
@property (nonatomic,strong) UIButton *FMoreBtn;

@property (nonatomic,weak) id<ZYHMenuViewDelegate>delegate;

- (void)refreshZYHTopMenuView;
@end

NS_ASSUME_NONNULL_END
