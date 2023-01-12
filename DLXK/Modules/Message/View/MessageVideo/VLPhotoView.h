//
//  VLPhotoView.h
//  JCVideoRecordDemo
//
//  Created by 林霞 on 2019/4/24.
//  Copyright © 2019年 zhengjiacheng. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^JCRecordPlayerViewCancelBlock)(void);
typedef void(^JCRecordPlayerViewConfirmBlock)(void);

@interface VLPhotoView : UIView

@property (nonatomic, copy) JCRecordPlayerViewCancelBlock cancelBlock;
@property (nonatomic, copy) JCRecordPlayerViewConfirmBlock confirmBlock;
@property (nonatomic, strong) UIImage *image;
@property (nonatomic, strong) NSURL *playUrl;
@end

NS_ASSUME_NONNULL_END
