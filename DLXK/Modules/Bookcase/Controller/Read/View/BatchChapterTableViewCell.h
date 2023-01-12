//
//  BatchChapterTableViewCell.h
//  DuLeXingKong
//
//  Created by HE XIN on 2020/7/6.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BatchChapterTableViewCell : UITableViewCell

@property(nonatomic,strong)UILabel *titleLabel;
@property(nonatomic,strong)UILabel *priceLabel;

@property(nonatomic,strong)UILabel *RightStateLabel;

@property(nonatomic,strong)UIButton *RightSelectBtn;

@property (nonatomic, strong) BookModel *BookMessageModel;

@property (nonatomic, strong) BookChapterDetailsModel *BookChapterMessageModel;

/** 当前播放的TTsPer的id */
@property (nonatomic, copy) NSString *currentPerId;

@property (nonatomic, strong) BookChapterDetailsModel *ListenBookChapterModel;

@end

NS_ASSUME_NONNULL_END
