//
//  ChatToolBarAudioButton.m
//  XmppBlog
//
//  Created by Andrew on 2017/7/16.
//  Copyright © 2017年 lanouhn. All rights reserved.
//

#import "ChatToolBarAudioButton.h"
#import "DPAudioRecorder.h"

@interface ChatToolBarAudioButton ()
{
    BOOL isCancelSendAudioMessage;      //用户是否取消发送消息
}

@end

@implementation ChatToolBarAudioButton

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        
        self.layer.cornerRadius = 4;
        self.clipsToBounds = YES;
        [self.titleLabel setTextAlignment:NSTextAlignmentCenter];
        self.titleLabel.font = BoldFont(14);
        [self setTitle:@"按住 说话" forState:UIControlStateNormal];
        [self setTitle:@"松开 结束" forState:UIControlStateHighlighted];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [self setBackgroundImage:[HexStringColor(@"#2F2F2F") createImage] forState:UIControlStateNormal];
            [self setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        }else{
            [self setBackgroundImage:[[UIColor whiteColor] createImage] forState:UIControlStateNormal];
            [self setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        }
        
        [self setBackgroundImage:[UIImage imageNamed:@"chatBar_recordSelectedBg"] forState:UIControlStateHighlighted];
        
        UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(longPress:)];
        longPress.minimumPressDuration = 0;
        [self addGestureRecognizer:longPress];
        
        
        __weak typeof(self) weakSelf = self;
        //录音完成回调
        [DPAudioRecorder sharedInstance].audioRecorderFinishRecording = ^(NSData *data, NSUInteger audioTimeLength) {
            if (isCancelSendAudioMessage) {
                if ([weakSelf.delegate respondsToSelector:@selector(DPAudioRecordingFail:)]) {
                    [weakSelf.delegate DPAudioRecordingFail:@"用户取消发送"];
                }
            } else {
                if ([weakSelf.delegate respondsToSelector:@selector(DPAudioRecordingFinishWithData:withBodyString:)]) {
                    [weakSelf.delegate DPAudioRecordingFinishWithData:data withBodyString:[NSString stringWithFormat:@"%ld", audioTimeLength]];
                }               
            }
        };
        
        //录音开始回调
        [DPAudioRecorder sharedInstance].audioStartRecording = ^(BOOL isRecording) {
            if ([weakSelf.delegate respondsToSelector:@selector(DPAudioStartRecording:)]) {
                [weakSelf.delegate DPAudioStartRecording:isRecording];
            }
        };
        
        //录音失败回调
        [DPAudioRecorder sharedInstance].audioRecordingFail = ^(NSString *reason) {
            if ([weakSelf.delegate respondsToSelector:@selector(DPAudioRecordingFail:)]) {
                [weakSelf.delegate DPAudioRecordingFail:reason];
            }
        };
        
        //音频值测量回调
        [DPAudioRecorder sharedInstance].audioSpeakPower = ^(float power) {
            if ([weakSelf.delegate respondsToSelector:@selector(DPAudioSpeakPower:)]) {
                [weakSelf.delegate DPAudioSpeakPower:power];
            }
        };
    }
    return self;
}

- (void)longPress:(UILongPressGestureRecognizer *)gestureRecognizer
{
    CGPoint point = [gestureRecognizer locationInView:self];
    
    if(gestureRecognizer.state == UIGestureRecognizerStateBegan) {
        [self setTitle:@"松开 结束" forState:UIControlStateNormal];
        [self setBackgroundImage:[UIImage imageNamed:@"chatBar_recordSelectedBg"] forState:UIControlStateNormal];
        [self audioStart];
        
    } else if(gestureRecognizer.state == UIGestureRecognizerStateEnded) {
        [self setTitle:@"按住 说话" forState:UIControlStateNormal];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [self setBackgroundImage:[HexStringColor(@"#2F2F2F") createImage] forState:UIControlStateNormal];
            [self setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        }else{
            [self setBackgroundImage:[[UIColor whiteColor] createImage] forState:UIControlStateNormal];
            [self setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        }
        [self audioStop];
    } else if(gestureRecognizer.state == UIGestureRecognizerStateChanged) {
        if ([self.layer containsPoint:point]) {
            [self setTitle:@"松开 结束" forState:UIControlStateNormal];
            isCancelSendAudioMessage = NO;
            if ([self.delegate respondsToSelector:@selector(DPAudiogestureRecognizer:)]) {
                [self.delegate DPAudiogestureRecognizer:@"划到界面内"];
            }
        } else {
            [self setTitle:@"松开 取消" forState:UIControlStateNormal];
            isCancelSendAudioMessage = YES;
            if ([self.delegate respondsToSelector:@selector(DPAudiogestureRecognizer:)]) {
                [self.delegate DPAudiogestureRecognizer:@"划到界面外"];
            }
        }
    } else if (gestureRecognizer.state == UIGestureRecognizerStateFailed) {
        NSLog(@"失败");
    } else if (gestureRecognizer.state == UIGestureRecognizerStateCancelled) {
        NSLog(@"取消");
    }
}

- (void)audioStart
{
    //开始录音
    [[DPAudioRecorder sharedInstance] startRecording];
}

//结束录音
- (void)audioStop
{
    //结束录音
    [[DPAudioRecorder sharedInstance] stopRecording];
}

//录音失败
- (void)audioFailed
{
    //do something
}

@end
