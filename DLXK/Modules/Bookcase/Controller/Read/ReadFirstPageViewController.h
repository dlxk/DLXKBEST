//
//  ReadFirstPageViewController.h
//  DLXK
//
//  Created by dlxk on 2021/6/10.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ReadFirstPageViewControllerDelegate <NSObject>

-(void)ReadFirstPagenextPage;

-(void)ReadFirstPageClickLeftBackBtn;

@end

@interface ReadFirstPageViewController : UIViewController

@property (nonatomic, strong) BookModel *BookMessageModel;

@property (nonatomic,assign,getter=isMirror) BOOL mirror;   //是否是镜像，仿真翻页使用该参数

@property (nonatomic,weak) id<ReadFirstPageViewControllerDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
