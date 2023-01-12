//
//  HomeHotLabelsTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/9/1.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface HomeHotLabelsTableViewCell : UITableViewCell

@property (nonatomic, strong) NSArray *dataArray;

@property (weak, nonatomic) IBOutlet UICollectionView *collectionView;

@property (weak, nonatomic) IBOutlet UICollectionViewFlowLayout *layout;

@property (nonatomic, assign) BOOL hotShowed;

@end

NS_ASSUME_NONNULL_END
