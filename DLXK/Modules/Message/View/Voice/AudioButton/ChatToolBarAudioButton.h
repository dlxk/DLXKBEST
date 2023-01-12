//
//  ChatToolBarAudioButton.h
//  XmppBlog
//
//  Created by Andrew on 2017/7/16.
//  Copyright © 2017年 lanouhn. All rights reserved.
//

#import <UIKit/UIKit.h>

/*
 * 目录文件结构
 
 * |Recorder&Player 录音机和播放器
 * || amr_wav_converter     ----- 用于amr文件和wav文件互转
 * || DPAudioRecorder       ----- 录音机
 * || DPAudioPlayer         ----- 播放器
 
 * |Timer 定时器用于录音时长计数
 * ||JX_GCDTimerManager     ----- 定时器
 
 * |AudioButton 按钮
 * ||ChatToolBarAudioButton ----- 发送语音按钮
 */

@protocol DPChatToolBarAudioDelegate <NSObject>

@required

/*
 * 录音完成
 *
 * @param audioData amr文件data
 * @prram body      附带信息,比如录音时长等信息
 */
- (void)DPAudioRecordingFinishWithData:(NSData *)audioData withBodyString:(NSString *)body;

@optional

/*
 * 开始录音
 *
 * @param isRecording 是否开始
 *
 */
- (void)DPAudioStartRecording:(BOOL)isRecording;

/*
 * 录音失败
 */
- (void)DPAudioRecordingFail:(NSString *)reason;

/*
 * 音频值测量
 *
 * @param power 音频值
 */
- (void)DPAudioSpeakPower:(float)power;

/*
 * 按钮状态变化
 *
 * @param power gestureRecognizer
 */
- (void)DPAudiogestureRecognizer:(NSString *)Str;

@end

@interface ChatToolBarAudioButton : UIButton

@property (nonatomic, assign) id <DPChatToolBarAudioDelegate> delegate;

@end
