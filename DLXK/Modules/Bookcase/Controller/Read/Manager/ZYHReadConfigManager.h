//
//  ZYHReadConfigManager.h
//  DLXK
//
//  Created by dlxk on 2021/6/11.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
//默认亮度 0.5一半
#define kConfigMaxBrightnessValue 0.5
#define kConfigMinFontSize 14.f
#define kConfigMaxFontSize 200.f

#define kConfigMinLineSpace 5.f
#define kConfigMaxLineSpace 30.f

@interface ZYHReadConfigManager : NSObject

@property (nonatomic,assign) CGFloat lineSpace; //行间距*  老版本是设置值 新版本三个档位 1 1.5 2
@property (nonatomic,assign) CGFloat fontSize;  //字体大小*
@property (nonatomic,strong) NSString *fontName;    //字体名称*
@property (nonatomic,strong) NSString *LookfontName;    //字体名称*

@property (nonatomic,strong) UIColor *fontColor;    //字体颜色
@property (nonatomic,strong) UIImage *backgroundImg;   //主题图片

@property (nonatomic,assign) CGFloat chapterFontSize;   //标题字体大小
@property (nonatomic,assign) CGFloat chapterLineSpace;  //标题行间距

@property (nonatomic,assign) CGFloat firstLineHeadIndent;  //首行缩紧

@property (nonatomic,assign) CGFloat brightness;        //屏幕亮度
@property (nonatomic,assign) ZYHPageType pageType;       //翻页效果*

@property (nonatomic,strong) UIColor *samllCharpterColor;   //左上角小标题颜色

@property (nonatomic,strong) UIColor *toolColor;        //作者有话说那两个背景图片的颜色
@property (nonatomic,strong) UIColor *ZZYHSColor;        //长按颜色

@property (nonatomic,strong) UIColor *BuyBtnBgColor;        //购买按钮背景颜色

@property (nonatomic,strong) UIColor *TCBGColor;        //弹窗背景颜色
@property (nonatomic,strong) UIColor *JRSJBtnBgColor;        //加入书架按钮背景颜色  图标改变色

@property (nonatomic,strong) UIColor *SetViewTextColor;        //设置页面文字颜色

@property (nonatomic,strong) UIColor *SliderLeftColor;        //进度条有进度颜色
@property (nonatomic,strong) UIColor *SliderRightColor;        //进度条没有进度颜色

@property (nonatomic,strong) UIColor *BKWXZColor;        //边框未选中颜色
//设置主题
@property (nonatomic,assign) ZYHThemeType theme;//*
@property (nonatomic,assign) BOOL OpenDarkstyle;//*
@property (nonatomic,assign) BOOL OpenZZYHS;//*打开作者有话说

@property (nonatomic,assign) BOOL OpenDuanPing;//*打开作者有话说

@property (nonatomic,assign) BOOL openLongPress;// 开启长按菜单功能 (滚动模式是不支持长按功能的)

@property (nonatomic,assign) NSInteger progressIndex;// 进度显示索引

+ (instancetype)sharedInstance;

@end

NS_ASSUME_NONNULL_END
