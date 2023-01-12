//
//  CatalogTableViewCell.h
//  DuLeXingKong
//
//  Created by 陈坤 on 2020/3/3.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CatalogTableViewCell : UITableViewCell

@property(nonatomic,strong)UILabel *chapterNameLabel;
@property(nonatomic,strong)UILabel *wordsLabel;
@property(nonatomic,strong)UIImageView *lockImageView;

@property (nonatomic, copy) NSString * BookID;

@property (nonatomic, strong) BookChapterDetailsModel *model;
@end

NS_ASSUME_NONNULL_END
