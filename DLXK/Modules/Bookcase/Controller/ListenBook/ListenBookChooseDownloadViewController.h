//
//  ListenBookChooseDownloadViewController.h
//  DLXK
//
//  Created by dlxk on 2022/7/8.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ListenBookChooseDownloadViewController : UIViewController

/** 当前播放的TTsPer的id */
@property (nonatomic, copy) NSString *currentPerId;

@property (nonatomic, strong) NSArray *chapters;

@property (nonatomic, strong) BookModel *BookMessageModel;

@end

NS_ASSUME_NONNULL_END
