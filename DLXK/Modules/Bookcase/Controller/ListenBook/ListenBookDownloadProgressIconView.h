//
//  ListenBookDownloadProgressIconView.h
//  DLXK
//
//  Created by dlxk on 2021/12/29.
//

#import <UIKit/UIKit.h>

@class ListenBookDownloadProgressIconView;
NS_ASSUME_NONNULL_BEGIN
@protocol ListenBookDownloadProgressViewDelegate <NSObject>

-(void)progressViewOver:(ListenBookDownloadProgressIconView *)progressView;

@end
@interface ListenBookDownloadProgressIconView : UIView
//进度值0-1.0之间
@property (nonatomic,assign)CGFloat progressValue;
//内部label文字
@property(nonatomic,strong)NSString *contentText;
//内部显示图片名
@property(nonatomic,strong)NSString *ImageName;

//value等于1的时候的代理
@property(nonatomic,weak)id<ListenBookDownloadProgressViewDelegate>delegate;

@end

NS_ASSUME_NONNULL_END
