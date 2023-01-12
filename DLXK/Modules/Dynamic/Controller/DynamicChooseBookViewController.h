//
//  DynamicChooseBookViewController.h
//  DLXK
//
//  Created by dlxk on 2021/8/16.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DynamicChooseBookViewController : UIViewController

@property (nonatomic, copy) NSString *ChooseBookType;

@property (nonatomic, copy) NSArray *ChooseBookArr;//下载

@property (nonatomic, copy) void(^clickSelectBookBlock)(NSDictionary *BookDic);

@property (nonatomic, copy) void(^clickDXBookBlock)(NSArray *BookArr);

@end

NS_ASSUME_NONNULL_END
