//
//  CatalogsListTableViewCell.h
//  DuLeXingKong
//
//  Created by Peter on 2020/2/12.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BookChapterListModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface CatalogsListTableViewCell : UITableViewCell

@property (nonatomic, copy) NSString * BookID;

@property (nonatomic, strong) BookChapterDetailsModel *model;

@end

NS_ASSUME_NONNULL_END
