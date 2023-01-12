//
//  ReadViewScrollTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/7/8.
//

#import <UIKit/UIKit.h>
#import "ZYHReadPageView.h"
NS_ASSUME_NONNULL_BEGIN

@protocol ReadViewScrollTableViewCellDelegate <NSObject>

-(void)ReadViewScrollTableViewCellWithBtnTag:(NSInteger )tag WithAuto:(NSString *)Auto;

-(void)readScrollClickPLBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readScrollClickPYBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readScrollClickFXBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readScrollClickDSBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;
-(void)readScrollClickOpenPLLBBtnWithDuanMessDic:(NSDictionary *)DuanMesDic;

@end

@interface ReadViewScrollTableViewCell : UITableViewCell

@property (nonatomic,weak) id<ReadViewScrollTableViewCellDelegate>delegate;

@property (nonatomic,strong) UILabel *CellreadContView;

@property (nonatomic,strong) ZYHReadPageView *readView;

@property (nonatomic,strong) UIView *SubscribeView;//订阅
@property (nonatomic,strong) UIView *SubBGView;
@property(nonatomic,strong)UILabel *myBalanceLabel;
@property(nonatomic,strong)UIButton *gotoChargeBtn;
@property(nonatomic,strong)UIButton *buyCurrentChapterBtn;
@property (nonatomic,strong) UILabel *PLDYLab;
@property(nonatomic,strong)UIButton *buyBatchChapterBtn;

@property (nonatomic,strong) UIButton *autoBuyCheckBtn;
@property (nonatomic,strong) UIImageView *autoImgV;
@property (nonatomic,strong) UILabel *autoLabel;

@property(nonatomic,assign) NSInteger ISVip;

@property(nonatomic,copy) NSDictionary *CellMessageDic;
@property (nonatomic, strong) BookModel *CellBookMessageModel;

@property (nonatomic,strong) NSDictionary *DuanMegDic;        //段信息
@property (nonatomic,copy) NSArray *HuiHuaMsgArr;

@property (nonatomic,strong) NSMutableArray *HuiHuaDMArr;
@property (nonatomic,strong) NSMutableArray *HuiHuaDBtnArr;

@property (nonatomic, strong) UIView *PopTanChuView;
@property (nonatomic, strong) UIImageView *PopTanChuJTImgView;
@property (nonatomic,copy) NSString *PopTanChuDid;

@end

NS_ASSUME_NONNULL_END
