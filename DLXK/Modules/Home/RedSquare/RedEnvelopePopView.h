//
//  RedEnvelopePopView.h
//  DLXK
//
//  Created by dlxk on 2022/1/11.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RedEnvelopePopView : UIView

- (instancetype)initWithType:(NSString *)type AndHBDic:(NSDictionary *)dic;

@property (nonatomic, strong) UIImageView *BookCoverImgView;
@property (nonatomic, strong) UILabel *SendHbNameLab;
@property (nonatomic, strong) UILabel *BookNameLab;

@property (nonatomic, strong) UIButton *QiangHBBtn;
@property (nonatomic, strong) UIButton *CloseBtn;

@property (nonatomic, copy) NSString *HBViewType;
@property (nonatomic, strong) NSMutableDictionary *HBMessageDic;
@end

NS_ASSUME_NONNULL_END
