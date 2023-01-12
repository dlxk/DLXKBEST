//
//  HomeNewExpressTableViewCell.h
//  DLXK
//
//  Created by 张永辉 on 2022/4/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HomeNewExpressTableViewCell : UITableViewCell
@property (nonatomic, strong) UICollectionView *collectionView;

@property (nonatomic, strong) NSArray *dataArray;
@end

NS_ASSUME_NONNULL_END
