//
//  ReadTopGiftView.h
//  DLXK
//
//  Created by dlxk on 2021/7/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ReadTopGiftView : UIView

@property (nonatomic, copy) NSString *bookId;

@property (nonatomic, copy) NSString *cid;

@property (nonatomic, copy) NSString *did;

@property (nonatomic, copy) NSArray *gifts;

- (void)loadFansGiftData;

@end

NS_ASSUME_NONNULL_END
