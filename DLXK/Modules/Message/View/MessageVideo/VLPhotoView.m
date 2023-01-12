//
//  VLPhotoView.m
//  JCVideoRecordDemo
//
//  Created by 林霞 on 2019/4/24.
//  Copyright © 2019年 zhengjiacheng. All rights reserved.
//

#import "VLPhotoView.h"

@interface VLPhotoView()
@property (nonatomic, strong) UIButton *cancelButton;
@property (nonatomic, strong) UIButton *confirmButton;
@property (nonatomic, strong) UIImageView *imageView;

@end

@implementation VLPhotoView

- (void)playerButtons{
    CGFloat deta = [UIScreen mainScreen].bounds.size.width/375.0;
    CGFloat width = 65.0*deta;
    
    _cancelButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [_cancelButton setBackgroundImage:[UIImage imageNamed:@"record_video_cancel"] forState:UIControlStateNormal];
    _cancelButton.frame = CGRectMake((self.ZH_width - width)/2, self.ZH_height - 130*deta, width, width);
    [_cancelButton addTarget:self action:@selector(clickCancel) forControlEvents:UIControlEventTouchUpInside];
    
    _confirmButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [_confirmButton setBackgroundImage:[UIImage imageNamed:@"record_video_confirm"] forState:UIControlStateNormal];
    _confirmButton.frame = CGRectMake((self.ZH_width - width)/2, _cancelButton.frame.origin.y , width, width);
    [_confirmButton addTarget:self action:@selector(clickConfirm) forControlEvents:UIControlEventTouchUpInside];
    _confirmButton.alpha = 0;
    _cancelButton.alpha = 0;
    
    [self addSubview:_confirmButton];
    [self addSubview:_cancelButton];
    
    _imageView = [[UIImageView alloc] init];
    _imageView.frame = self.bounds;
    [self addSubview:_imageView];
}

- (void)clickConfirm{
    if (self.confirmBlock) {
        self.confirmBlock();
    }
    [self removeFromSuperview];
}

- (void)clickCancel{
    if (self.cancelBlock) {
        self.cancelBlock();
    }
    [self removeFromSuperview];
}

- (void)showPlayerButtons{
    CGFloat deta = [UIScreen mainScreen].bounds.size.width/375.0;
    CGFloat width = 60.0*deta;
    CGRect cancelRect = _cancelButton.frame;
    CGRect confirmRect = _confirmButton.frame;
    cancelRect.origin.x = 60*deta;
    confirmRect.origin.x = self.ZH_width - 60*deta - width;
    [UIView animateWithDuration:0.2 animations:^{
        self.cancelButton.frame = cancelRect;
        self.confirmButton.frame = confirmRect;
        self.confirmButton.alpha = 1;
        self.cancelButton.alpha = 1;
    }];
}

- (void)setImage:(UIImage *)image {
    _image = image;
    self.imageView.image = image;
    if (!_confirmButton) {
        [self playerButtons];
    }
    [self showPlayerButtons];
}
- (void)setPlayUrl:(NSURL *)playUrl{
    _playUrl = playUrl;
}


@end
