//
//  BatchChapterHeaderTableViewCell.h
//  DuLeXingKong
//
//  Created by HE XIN on 2020/7/6.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BatchChapterHeaderTableViewCell : UITableViewCell

@property(nonatomic,strong)UILabel *titleLabel;

@property(nonatomic,strong)UILabel *descLabel;

@property(nonatomic,strong)UIImageView *expansionImg;

@property(nonatomic,strong)UIButton *expansionBtn;

@property(nonatomic,strong)UIButton *RightSelectBtn;
@property (nonatomic, strong) BookModel *BookMessageModel;

@property (nonatomic, copy) NSArray * FZArr;

/** 当前播放的TTsPer的id */
@property (nonatomic, copy) NSString *currentPerId;

@property (nonatomic, copy) NSArray * ListenBookArr;
@end

NS_ASSUME_NONNULL_END
