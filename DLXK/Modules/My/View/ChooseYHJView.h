//
//  ChooseYHJView.h
//  DLXK
//
//  Created by dlxk on 2021/10/20.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ChooseYHJViewDelegate <NSObject>

- (void)YHJCloseBtnClick;

- (void)YHJGoYHZXBtnClick;

- (void)YHJConfirmBtnClickWithDic:(NSDictionary *)dic;

@end

@interface ChooseYHJView : UIView

@property (nonatomic,weak)id <ChooseYHJViewDelegate>delegate;

@property (nonatomic,copy)NSString * YHJType;

- (void)LoadTheData;

@end

NS_ASSUME_NONNULL_END
