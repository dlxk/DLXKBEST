//
//  ZYHReadPageView.h
//  DLXK
//
//  Created by dlxk on 2021/6/11.
//

#import <UIKit/UIKit.h>

#import "BookChapterListModel.h"
#import "LSYReadParser.h"

NS_ASSUME_NONNULL_BEGIN
//(44+LL_TabbarSafeBottomMargin)
#define kTopMargin (24+LL_StatusBarHeight)
#define kBottomMargin (44)
#define kLeftMargin 21
#define kRightMargin 21

#define kRefBottomMargin (44)

#define kShortLeftMargin 18
#define kShortRightMargin 18

@protocol LSYReadViewControllerDelegate;
@interface ZYHReadPageView : UIView

@property (nonatomic, assign) BOOL isShowPop;

@property (nonatomic,copy) NSArray *MessArr;

@property (nonatomic,strong) NSAttributedString *attributeString;

@property (nonatomic,assign) CTFrameRef frameRef;

@property (nonatomic,weak) id<LSYReadViewControllerDelegate>delegate;

-(void)cancelSelected;

+(void)paginateWithContent:(NSArray *)body charpter:(NSString *)charpter bounds:(CGRect)bounds segmentationType:(NSString *)FGType complete:(void(^)(NSDictionary *segmentationDic))complete;

+(NSDictionary *)paginateWithModel:(BookChapterDetailsModel *)ChapterModel bounds:(CGRect)bounds;

+(NSDictionary *)ScrollTableWithModel:(BookChapterDetailsModel *)ChapterModel bounds:(CGRect)bounds;

+(NSDictionary *)ShortTableWithModel:(BookChapterDetailsModel *)ChapterModel bounds:(CGRect)bounds;

/// 解析章节内容属性
+(NSDictionary *)paraserFontArrribute:(ZYHReadConfigManager *)config;

/// 解析作者有话说内容属性
+(NSDictionary *)ZZYHSFontArrribute:(ZYHReadConfigManager *)config;

@end

NS_ASSUME_NONNULL_END
