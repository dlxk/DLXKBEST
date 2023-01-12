//
//  ZYHReadDownloadView.h
//  DLXK
//
//  Created by dlxk on 2021/7/1.
//

#import <UIKit/UIKit.h>
#import "ZYHReadBookContentViewController.h"
@class ChooseYHJView;
NS_ASSUME_NONNULL_BEGIN

@interface ZYHReadDownloadView : UIView

@property (nonatomic,strong) UILabel * YHJLab;
@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) ChooseYHJView *SureView;
@property (nonatomic,copy) NSString * YHJId;
@property (nonatomic,copy) NSString * YHJZKStr;
@property (nonatomic,copy) NSString * AllTypeStr;
@property (nonatomic,copy) NSString * AllPriceStr;

@property(nonatomic,strong)UIView *AllfeeView;
@property(nonatomic,strong)UILabel *AllfeeLabel;

@property(nonatomic,strong)UIView *TenView;
@property(nonatomic,strong)UILabel *TenLabel;
@property(nonatomic,strong)UILabel *TenMoneyLabel;

@property(nonatomic,strong)UIView *thirtyView;
@property(nonatomic,strong)UILabel *thirtyLabel;
@property(nonatomic,strong)UILabel *thirtyMoneyLabel;

@property(nonatomic,strong)UIView *fiftyView;
@property(nonatomic,strong)UILabel *fiftyLabel;
@property(nonatomic,strong)UILabel *fiftyMoneyLabel;

@property(nonatomic,strong)UIView *OnehundredView;
@property(nonatomic,strong)UILabel *OnehundredLabel;
@property(nonatomic,strong)UILabel *OnehundredMoneyLabel;

@property(nonatomic,strong)UIView *AllZJView;
@property(nonatomic,strong)UILabel *AllZJLabel;
@property(nonatomic,strong)UILabel *AllZJMoneyLabel;

@property(nonatomic,strong)UIButton *DiYBtn;

@property(nonatomic,strong)UILabel *RealPayLabel;
@property(nonatomic,strong)UILabel *BalanceLabel;
@property(nonatomic,strong)UIButton *gotoChargeBtn;

@property(nonatomic,strong)UIButton *buyBatchChapterBtn;

@property(nonatomic)NSUInteger chapter;//当前所在显示的章节

@property (nonatomic,strong)NSArray *list;//章节数组

@property (nonatomic,strong) BookModel * NowReadbookDetaModel; //书籍信息

@property (nonatomic,weak) id<ZYHReadBookContentControllerDelegate> _Nullable delegate;

@property (nonatomic,strong)NSMutableArray * SelectDowArr;//章节数组
@property (nonatomic,strong)NSMutableArray * SelectDowChapterIDArr;//选中章节ID数组
@property(nonatomic,assign)NSUInteger DowNum;
@end

NS_ASSUME_NONNULL_END
