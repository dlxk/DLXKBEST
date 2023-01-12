//
//  ZYHReadPageView.m
//  DLXK
//
//  Created by dlxk on 2021/6/11.
//

#import "ZYHReadPageView.h"
#import <CoreText/CoreText.h>
#import "ZYHReadBookContentViewController.h"
//segmentationDic
//内容 content
//内容分页 pages
//总页数 totalPage
//是否有作者有话说 IsHaveZZYHS
//最后一页的类型IsAllInLastPage
//IsHaveZZYHS 为yes时 IsAllInLastPage的值 1全部放得下 2最后一页放得下作者有话说 放不下评论 3最后一页放得下部分作者有话说 4一行都放不下 直接翻页
//IsHaveZZYHS 为no时 IsAllInLastPage的值 1评论放的下 2评论放不下，需要翻页

//作者有话说从哪一页开始 ZZYHSStartPage
//内容最后一页除开内容剩余高度 SYHeight
//内容最后一页展示的作者有话说内容 ZZFirstPageShow
//剩余作者有话说内容 SYZZYHS
//剩余作者有话说分页 SYZZYHSPagesArr
//作者有话说最后一页展示的内容 ZZLastPageShow
//作者有话说最后一页展示的内容的高度 SYLastPageZZHeight
//最后一页只有评论 Zuihouyiyezhiyoupinlun
@implementation ZYHReadPageView
{
    NSRange _selectRange;
    NSArray *_pathArray;
    NSString *_Did;
    UIPanGestureRecognizer *_pan;
    //滑动手势有效区间
    CGRect _leftRect;
    CGRect _rightRect;
    
    CGRect _menuRect;
}

+(void)paginateWithContent:(NSArray *)body charpter:(NSString *)charpter bounds:(CGRect)bounds segmentationType:(NSString *)FGType complete:(void(^)(NSDictionary *segmentationDic))complete
{
    NSDictionary * segmentationDic = @{@"content":@"加载失败",
                                       @"pages":@[],
                                       @"totalPage":@"0",
                                       @"IsHaveZZYHS":@"No"
    };
    if (complete) {
        complete(segmentationDic);
    }
}

+(NSArray *)segmentationPageWithContent:(NSAttributedString *)content bounds:(CGRect)bounds
{
    NSMutableArray *pageArray = [NSMutableArray array];
    if (content) {
        CTFramesetterRef frameSetter;
        CGPathRef path;
        frameSetter = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef) content);
        path = CGPathCreateWithRect(bounds, NULL);
        
        int currentOffset = 0;
        int currentInnerOffset = 0;
        BOOL hasMorePages = YES;
        // 防止死循环，如果在同一个位置获取CTFrame超过2次，则跳出循环
        int preventDeadLoopSign = currentOffset;
        int samePlaceRepeatCount = 0;
        
        while (hasMorePages) {
            if (preventDeadLoopSign == currentOffset) {
                ++samePlaceRepeatCount;
            } else {
                samePlaceRepeatCount = 0;
            }
            if (samePlaceRepeatCount > 1) {
                // 退出循环前检查一下最后一页是否已经加上
                if (pageArray.count == 0) {
                    [pageArray addObject:@(currentOffset)];
                }else {
                    NSUInteger lastOffset = [[pageArray lastObject] integerValue];
                    if (lastOffset != currentOffset) {
                        [pageArray addObject:@(currentOffset)];
                    }
                }
                break;
            }
            [pageArray addObject:@(currentOffset)];
            
            CTFrameRef frame = CTFramesetterCreateFrame(frameSetter, CFRangeMake(currentInnerOffset, 0), path, NULL);
            CFRange range = CTFrameGetVisibleStringRange(frame);
            if ((range.location + range.length) != content.length) {
                currentOffset += range.length;
                currentInnerOffset += range.length;
            } else {
                // 已经分完，提示跳出循环
                hasMorePages = NO;
            }
            if (frame) CFRelease(frame);
        }
        
        CGPathRelease(path);
        CFRelease(frameSetter);
    }
    return pageArray.copy;
}

/// 解析章节内容属性
+(NSDictionary *)paraserFontArrribute:(ZYHReadConfigManager *)config
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    dict[NSForegroundColorAttributeName] = config.fontColor;

    if (config.fontName && config.fontName.length > 0) {
        dict[NSFontAttributeName] = [UIFont fontWithName:config.fontName size:config.fontSize];
    }else{
        dict[NSFontAttributeName] = [UIFont fontWithName:Localized(@"RegularFontName", nil) size:config.fontSize];
    }
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
//    CGFloat LineNumF = config.lineSpace*config.fontSize-config.fontSize;
    
    CGFloat LineNumF = config.lineSpace*config.fontSize;
    paragraphStyle.lineSpacing = LineNumF;
    
    if ([ZYHReadConfigManager sharedInstance].lineSpace == 0.5) {
        paragraphStyle.paragraphSpacing = config.fontSize/20.0*14.0;
    }else if ([ZYHReadConfigManager sharedInstance].lineSpace == 1) {
        paragraphStyle.paragraphSpacing = config.fontSize;
    }else {
        paragraphStyle.paragraphSpacing = config.fontSize*1.5;
    }
    paragraphStyle.alignment = NSTextAlignmentJustified;
    dict[NSParagraphStyleAttributeName] = paragraphStyle;
    //字间距
    dict[NSKernAttributeName] = @(34.0*[ZYHReadConfigManager sharedInstance].fontSize/1000.0);
//    dict[NSKernAttributeName] = @0.7f;
    //    paragraphStyle.firstLineHeadIndent = config.firstLineHeadIndent
    return [dict copy];
}

/// 解析作者有话说内容属性
+(NSDictionary *)ZZYHSFontArrribute:(ZYHReadConfigManager *)config
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    dict[NSForegroundColorAttributeName] = config.fontColor;

    if (config.fontName && config.fontName.length > 0) {
        dict[NSFontAttributeName] = [UIFont fontWithName:config.fontName size:config.fontSize];
    }else{
        dict[NSFontAttributeName] = [UIFont systemFontOfSize:config.fontSize];
    }
    
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = config.lineSpace;
    paragraphStyle.paragraphSpacing = config.lineSpace+4;
    paragraphStyle.alignment = NSTextAlignmentJustified;
    dict[NSParagraphStyleAttributeName] = paragraphStyle;
    return [dict copy];
}

+(NSDictionary *)paginateWithModel:(BookChapterDetailsModel *)ChapterModel bounds:(CGRect)bounds{
    
    NSDictionary * segmentationDic = @{@"content":@"加载失败",
                                       @"pages":@[],
                                       @"totalPage":@"0",
                                       @"IsHaveZZYHS":@"No",
                                       @"Code":@"404"
    };
    if (!ChapterModel) {
        return segmentationDic;
    }
    
    NSArray *body = ChapterModel.body;
    NSString *charpter = ChapterModel.title;
    NSString *say = [NSString stringWithFormat:@"%@",ChapterModel.say];
    NSMutableArray *pageArray = [NSMutableArray array];
    
    if ([ChapterModel.type isEqualToString:@"1"]||ChapterModel.isvip == YES) {
        //标题富文本
        NSMutableAttributedString *attrString = [[NSMutableAttributedString  alloc]initWithString:[NSString stringWithFormat:@"\n%@\r\n",charpter]];
        
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        dict[NSForegroundColorAttributeName] = [ZYHReadConfigManager sharedInstance].fontColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            dict[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }else{
            dict[NSFontAttributeName] = [UIFont systemFontOfSize:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.lineSpacing = 50;
        dict[NSParagraphStyleAttributeName] = paragraphStyle;
        dict[NSKernAttributeName] = @(48.0*[ZYHReadConfigManager sharedInstance].chapterFontSize/1000.0);
        //dict 标题的富文本设置
        [attrString setAttributes:dict range:NSMakeRange(0, attrString.length)];
        
        NSMutableAttributedString *BTAttStr = [[NSMutableAttributedString  alloc]initWithString:[NSString stringWithFormat:@"\n%@\r\n",charpter]];
        [BTAttStr setAttributes:dict range:NSMakeRange(0, BTAttStr.length)];
        
        NSString * content = @"";
        for (int i = 0; i<body.count; i++) {
            NSDictionary *DuanDic = body[i];
            NSString * ConStr = [NSString stringWithFormat:@"%@\r\n",DuanDic[@"content"]];
            content = [NSString stringWithFormat:@"%@%@",content,ConStr];
        }
        if ([ChapterModel.type isEqualToString:@"1"]) {
            content = @"";
        }
        
        //内容的富文本设置
        NSMutableAttributedString *contentAttr = [[NSMutableAttributedString  alloc] initWithString:content];
        NSDictionary *contentAttribute = [ZYHReadPageView paraserFontArrribute:[ZYHReadConfigManager sharedInstance]];
        [contentAttr setAttributes:contentAttribute range:NSMakeRange(0, contentAttr.length)];
        //标题拼接上内容
        [attrString appendAttributedString:contentAttr];
        
        pageArray = [[NSMutableArray alloc]initWithArray:[self segmentationPageWithContent:attrString bounds:bounds]];
//        pageArray = [[NSMutableArray alloc]initWithArray:[self segmentationPageWithContent:attrString bounds: CGRectMake(0, 0, bounds.size.width, bounds.size.height-5)]];
       
        segmentationDic = @{@"content":attrString,
                            @"pages":pageArray.copy,
                            @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
                            @"IsHaveZZYHS":@"No",
                            @"IsAllInLastPage":@"1",
                            @"SYHeight":@"200",
                            @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
                            @"AllMeiYiYeDuanArray":@[@[@{@"DuanId":@"1",
                                                         @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                         @"DuanStartRange":@"0",
                                                         @"DuanRangeLength":@"0",
                                                         @"DuanContent":@"接下来还有更多精彩情节，订阅后即可阅读哦～",
                           }]],
                            @"Duanbody":body.copy,
                            @"Code":@"200"
        };
        return segmentationDic;
    }
    
    if (body.count>0) {
        if (!charpter) {
            return segmentationDic;
        }

        //标题富文本[charpter stringByAppendingString:@"\r\n\n"]
        NSMutableAttributedString *attrString = [[NSMutableAttributedString  alloc]initWithString:@"\n"];
        NSMutableDictionary *BTDT = [NSMutableDictionary dictionary];
        BTDT[NSForegroundColorAttributeName] = [ZYHReadConfigManager sharedInstance].fontColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            BTDT[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }else{
            BTDT[NSFontAttributeName] = [UIFont systemFontOfSize:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }
        NSMutableParagraphStyle *BTStyle = [[NSMutableParagraphStyle alloc] init];
        BTStyle.lineSpacing = 4;
        BTDT[NSParagraphStyleAttributeName] = BTStyle;
        BTDT[NSKernAttributeName] = @(24.0*[ZYHReadConfigManager sharedInstance].chapterFontSize/1000.0);
        [attrString setAttributes:BTDT range:NSMakeRange(0, attrString.length)];
        
        
        NSMutableAttributedString *BTAttr = [[NSMutableAttributedString  alloc]initWithString:[NSString stringWithFormat:@"%@\r\n",charpter]];
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        dict[NSForegroundColorAttributeName] = [ZYHReadConfigManager sharedInstance].fontColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            dict[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }else{
            dict[NSFontAttributeName] = [UIFont systemFontOfSize:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
//        paragraphStyle.lineSpacing = [ZYHReadConfigManager sharedInstance].chapterLineSpace;
        paragraphStyle.lineSpacing = 50;
    //    paragraphStyle.alignment = NSTextAlignmentCenter;
        dict[NSParagraphStyleAttributeName] = paragraphStyle;
        dict[NSKernAttributeName] = @(48.0*[ZYHReadConfigManager sharedInstance].chapterFontSize/1000.0);
        //dict 标题的富文本设置
        [BTAttr setAttributes:dict range:NSMakeRange(0, BTAttr.length)];
        
        [attrString appendAttributedString:BTAttr];
        
        NSMutableAttributedString *BTAttStr = [[NSMutableAttributedString  alloc]initWithString:@"\n"];
        [BTAttStr setAttributes:BTDT range:NSMakeRange(0, BTAttStr.length)];
        NSMutableAttributedString *BTJSAttr = [[NSMutableAttributedString  alloc]initWithString:[NSString stringWithFormat:@"%@\r\n",charpter]];
        [BTJSAttr setAttributes:dict range:NSMakeRange(0, BTJSAttr.length)];
        [BTAttStr appendAttributedString:BTJSAttr];
        
        NSString * content = @"";
        for (int i = 0; i<body.count; i++) {
            NSDictionary *DuanDic = body[i];
            NSString * ConStr = [NSString stringWithFormat:@"%@\r\n",DuanDic[@"content"]];
            content = [NSString stringWithFormat:@"%@%@",content,ConStr];
        }
        
        //内容的富文本设置
        NSMutableAttributedString *contentAttr = [[NSMutableAttributedString  alloc] initWithString:content];
        NSDictionary *contentAttribute = [ZYHReadPageView paraserFontArrribute:[ZYHReadConfigManager sharedInstance]];
        [contentAttr setAttributes:contentAttribute range:NSMakeRange(0, contentAttr.length)];
        //标题拼接上内容
        [attrString appendAttributedString:contentAttr];
//        [attrString addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInt:NSUnderlineStylePatternDashDotDot] range:NSMakeRange(0, contentAttr.length)];//下划线
        
        pageArray = [[NSMutableArray alloc]initWithArray:[self segmentationPageWithContent:attrString bounds:bounds]];
//        pageArray = [[NSMutableArray alloc]initWithArray:[self segmentationPageWithContent:attrString bounds: CGRectMake(0, 0, bounds.size.width, bounds.size.height-5)]];
        
        int First = 0;
        NSMutableArray *AllMeiYiYeDuanArray = [[NSMutableArray alloc]init];
        NSMutableArray *MeiYiYeDuanArray = [[NSMutableArray alloc]init];
        for (int i = 0; i<body.count; i++) {
            NSDictionary *DuanDic = body[i];
            NSString * ConStr = [[NSString stringWithFormat:@"%@",DuanDic[@"content"]] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            
            NSString * NewCStr = [NSString stringWithFormat:@"%@\r\n",DuanDic[@"content"]];
            NSMutableAttributedString *NewCAttr = [[NSMutableAttributedString  alloc] initWithString:NewCStr];
            [NewCAttr setAttributes:contentAttribute range:NSMakeRange(0, NewCAttr.length)];
            [BTAttStr appendAttributedString:NewCAttr];
            
            NSRange range = [attrString.string rangeOfString:ConStr];
            if (range.location >= BTAttStr.length-NewCStr.length && range.location+range.length <= BTAttStr.length) {//代表获取的range为想要的地址
                if (First+1<pageArray.count) {
                    long NowIndex = [pageArray[First] longValue];
                    long AA = [pageArray[First+1] longValue];
                    if (range.location<AA) {
                        if (range.location+range.length<=AA) {
                            NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                          @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                          @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)range.location-NowIndex],
                                                          @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)range.length],
                                                          @"DuanContent":ConStr,
                            };
                            [attrString addAttributes:activeAttr range:range];
                            
                            [MeiYiYeDuanArray addObject:activeAttr];
                        }else{
                            NSDictionary * QianBuFenactiveAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                                   @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                                   @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)range.location-NowIndex],
                                                                   @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)AA-range.location],
                                                                   @"DuanContent":ConStr,
                            };
                            [attrString addAttributes:QianBuFenactiveAttr range:NSMakeRange(range.location, AA-range.location)];
                            
                            NSDictionary * HuoBuFenactiveAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                                  @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                                  @"DuanStartRange":@"0",
                                                                  @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)range.length+range.location-AA],
                                                                  @"DuanContent":ConStr,
                            };
                            [attrString addAttributes:HuoBuFenactiveAttr range:NSMakeRange(AA, range.length+range.location-AA)];
                            
    //                        [MeiYiYeDuanArray addObject:QianBuFenactiveAttr];//前半段不需要显示后面的图标，所以不需要加上
                            [AllMeiYiYeDuanArray addObject:MeiYiYeDuanArray];
                            MeiYiYeDuanArray = [[NSMutableArray alloc]init];
                            [MeiYiYeDuanArray addObject:HuoBuFenactiveAttr];
                            First = First + 1;
                        }
                    }else{
                        [AllMeiYiYeDuanArray addObject:MeiYiYeDuanArray];
                        First = First + 1;
                        NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                      @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                      @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)range.location-AA],
                                                      @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)range.length],
                                                      @"DuanContent":ConStr,
                        };
                        [attrString addAttributes:activeAttr range:range];
                        MeiYiYeDuanArray = [[NSMutableArray alloc]init];
                        [MeiYiYeDuanArray addObject:activeAttr];
                    }
                }else{
                    if (First == pageArray.count-1) {
                        long NowIndex = [pageArray[First] longValue];
                        NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                      @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                      @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)range.location-NowIndex],
                                                      @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)range.length],
                                                      @"DuanContent":ConStr,
                        };
                        [attrString addAttributes:activeAttr range:range];
                        
                        [MeiYiYeDuanArray addObject:activeAttr];
                        if (i == body.count-1) {
                            [AllMeiYiYeDuanArray addObject:MeiYiYeDuanArray];
                        }
                    }
                }
            }else{
                NSRange NewZQRG = [NewCStr rangeOfString:ConStr];
                //BTAttStr.length-NewCStr.length
                if (First+1<pageArray.count) {
                    long NowIndex = [pageArray[First] longValue];
                    long AA = [pageArray[First+1] longValue];
                    if (BTAttStr.length-NewCStr.length+NewZQRG.location<AA) {
                        if (BTAttStr.length-NewCStr.length+NewZQRG.location+NewZQRG.length<=AA) {
                            NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                          @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                          @"DuanStartRange":[NSString stringWithFormat:@"%lu",BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location-NowIndex],
                                                          @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)NewZQRG.length],
                                                          @"DuanContent":ConStr,
                            };
                            [attrString addAttributes:activeAttr range:NSMakeRange(BTAttStr.length-NewCStr.length+NewZQRG.location, NewZQRG.length)];
                            
                            [MeiYiYeDuanArray addObject:activeAttr];
                        }else{
                            NSDictionary * QianBuFenactiveAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                                   @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                                   @"DuanStartRange":[NSString stringWithFormat:@"%lu",BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location-NowIndex],
                                                                   @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)AA-(BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location)],
                                                                   @"DuanContent":ConStr,
                            };
                            [attrString addAttributes:QianBuFenactiveAttr range:NSMakeRange(BTAttStr.length-NewCStr.length+NewZQRG.location, AA-(BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location))];
                            
                            NSDictionary * HuoBuFenactiveAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                                  @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                                  @"DuanStartRange":@"0",
                                                                  @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)NewZQRG.length+(BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location)-AA],
                                                                  @"DuanContent":ConStr,
                            };
                            [attrString addAttributes:HuoBuFenactiveAttr range:NSMakeRange(AA, NewZQRG.length+(BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location)-AA)];
                            
    //                        [MeiYiYeDuanArray addObject:QianBuFenactiveAttr];//前半段不需要显示后面的图标，所以不需要加上
                            [AllMeiYiYeDuanArray addObject:MeiYiYeDuanArray];
                            MeiYiYeDuanArray = [[NSMutableArray alloc]init];
                            [MeiYiYeDuanArray addObject:HuoBuFenactiveAttr];
                            First = First + 1;
                        }
                    }else{
                        [AllMeiYiYeDuanArray addObject:MeiYiYeDuanArray];
                        First = First + 1;
                        NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                      @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                      @"DuanStartRange":[NSString stringWithFormat:@"%lu",(BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location)-AA],
                                                      @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)NewZQRG.length],
                                                      @"DuanContent":ConStr,
                        };
                        [attrString addAttributes:activeAttr range:NSMakeRange(BTAttStr.length-NewCStr.length+NewZQRG.location, NewZQRG.length)];
                        MeiYiYeDuanArray = [[NSMutableArray alloc]init];
                        [MeiYiYeDuanArray addObject:activeAttr];
                    }
                }else{
                    if (First == pageArray.count-1) {
                        long NowIndex = [pageArray[First] longValue];
                        NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                                      @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                                      @"DuanStartRange":[NSString stringWithFormat:@"%lu",(BTAttStr.length-NewCStr.length+(unsigned long)NewZQRG.location)-NowIndex],
                                                      @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)NewZQRG.length],
                                                      @"DuanContent":ConStr,
                        };
                        [attrString addAttributes:activeAttr range:NSMakeRange(BTAttStr.length-NewCStr.length+NewZQRG.location, NewZQRG.length)];
                        
                        [MeiYiYeDuanArray addObject:activeAttr];
                        if (i == body.count-1) {
                            [AllMeiYiYeDuanArray addObject:MeiYiYeDuanArray];
                        }
                    }
                }
            }
        }

        if ([ZYHReadConfigManager sharedInstance].OpenZZYHS == YES) {
            //不打开作者有话说
            //计算最后一页需要的高度
            NSInteger index = pageArray.count-1;
            NSInteger loc = [pageArray[index] integerValue];
            NSInteger len = attrString.length - loc;
            NSAttributedString *LastPageConetnt =[attrString attributedSubstringFromRange:NSMakeRange(loc, len)];
            
            UILabel * SizeLab = [[UILabel alloc]init];
            SizeLab.numberOfLines = 0;
            SizeLab.frame = CGRectMake(0, 0, bounds.size.width, MAXFLOAT);
            SizeLab.attributedText = LastPageConetnt;
            [SizeLab sizeToFit];
            CGFloat H1 = SizeLab.ZH_size.height;
            CGFloat SYHeight = bounds.size.height-H1;
            if (SYHeight>40+36) {//最后一页放得下作者有话说和评论
                segmentationDic = @{@"content":attrString,
                                    @"pages":pageArray.copy,
                                    @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
                                    @"IsHaveZZYHS":@"No",
                                    @"IsAllInLastPage":@"1",
                                    @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                    @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                    @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                    @"Duanbody":body.copy,
                                    @"Code":@"200"
                };
            }else{//放不下 要翻页
                segmentationDic = @{@"content":attrString,
                                    @"pages":pageArray.copy,
                                    @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                    @"IsHaveZZYHS":@"No",
                                    @"IsAllInLastPage":@"2",
                                    @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                    @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                    @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                    @"Duanbody":body.copy,
                                    @"Code":@"200"
                };
            }
            
//            segmentationDic = @{@"content":attrString,
//                                @"pages":pageArray.copy,
//                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
//                                @"IsHaveZZYHS":@"No",
//                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
//                                @"Code":@"200",
//                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
//            };
            return segmentationDic;
        }else{
            //打开作者有话说
            if (say.length>0&&![say isEqualToString:@"(null)"]) {
                //计算最后一页需要的高度
                NSInteger index = pageArray.count-1;
                NSInteger loc = [pageArray[index] integerValue];
                NSInteger len = attrString.length - loc;
                NSAttributedString *LastPageConetnt =[attrString attributedSubstringFromRange:NSMakeRange(loc, len)];
                
                UILabel * SizeLab = [[UILabel alloc]init];
                SizeLab.numberOfLines = 0;
                SizeLab.frame = CGRectMake(0, 0, bounds.size.width, MAXFLOAT);
                SizeLab.attributedText = LastPageConetnt;
                [SizeLab sizeToFit];
                CGFloat H1 = SizeLab.ZH_size.height;
                CGFloat SYHeight = bounds.size.height-H1;
                                
                //作者有话说 去掉头尾的换行
                NSString *NewZZYHS = [say stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
                NSMutableDictionary * ZZYHSdic = [NSMutableDictionary dictionary];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    ZZYHSdic[NSForegroundColorAttributeName] = HexStringColor(@"#9C9C9C");
                }else{
                    ZZYHSdic[NSForegroundColorAttributeName] = HexStringColor(@"#222222");
                }
                if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
                    ZZYHSdic[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:14];
                }else{
                    ZZYHSdic[NSFontAttributeName] = [UIFont systemFontOfSize:14];
                }
                NSMutableParagraphStyle *ZZYHSStyle = [[NSMutableParagraphStyle alloc] init];
                ZZYHSStyle.lineSpacing = 10;
                ZZYHSStyle.paragraphSpacing = 0;
                ZZYHSStyle.alignment = NSTextAlignmentJustified;
                ZZYHSdic[NSParagraphStyleAttributeName] = ZZYHSStyle;
                ZZYHSdic[NSKernAttributeName] = @0.28f;
                NSMutableAttributedString * ZZYHSatt = [[NSMutableAttributedString alloc] initWithString:NewZZYHS];
                [ZZYHSatt setAttributes:ZZYHSdic range:NSMakeRange(0, ZZYHSatt.length)];
                
                SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-70, MAXFLOAT);
                SizeLab.attributedText = ZZYHSatt;
                [SizeLab sizeToFit];
                CGFloat H2 = SizeLab.ZH_size.height;
                NSDictionary * segmentationDic;
                                
                if (SYHeight>H2+41+48+26+36) {//最后一页放得下作者有话说和评论
                    segmentationDic = @{@"content":attrString,
                                        @"pages":pageArray.copy,
                                        @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
                                        @"IsHaveZZYHS":@"Yes",
                                        @"IsAllInLastPage":@"1",
                                        @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                        @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                        @"ZZFirstPageShow":ZZYHSatt,
                                        @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H2],
                                        @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                        @"ZZYHSatt":ZZYHSatt,
                                        @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                        @"Duanbody":body.copy,
                                        @"Code":@"200"
                    };
                }else if (SYHeight>H2+41+48+18) {//最后一页放得下作者有话说 放不下评论
                    segmentationDic = @{@"content":attrString,
                                        @"pages":pageArray.copy,
                                        @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                        @"IsHaveZZYHS":@"Yes",
                                        @"IsAllInLastPage":@"2",
                                        @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                        @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                        @"ZZFirstPageShow":ZZYHSatt,
                                        @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H2],
                                        @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                        @"ZZYHSatt":ZZYHSatt,
                                        @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                        @"Duanbody":body.copy,
                                        @"Code":@"200"
                    };
                }else if (SYHeight>20+41+48+18) {//最后一页放得下部分作者有话说
                    NSArray * ZZArr = [self segmentationPageWithContent:ZZYHSatt bounds:CGRectMake(0, 0, LL_ScreenWidth-70, SYHeight-41-48-18)];
                    if (ZZArr.count>1) {
                        NSAttributedString *FirstPageZZ =[ZZYHSatt attributedSubstringFromRange:NSMakeRange(0, [ZZArr[1] integerValue])];
                        NSAttributedString *SYZZYHS =[ZZYHSatt attributedSubstringFromRange:NSMakeRange([ZZArr[1] integerValue], ZZYHSatt.length-[ZZArr[1] integerValue])];
                        
                        NSArray * SYZZYHSArr = [self segmentationPageWithContent:SYZZYHS bounds:CGRectMake(0, 0, LL_ScreenWidth-70, bounds.size.height-36)];
                        NSInteger ZZLas = [SYZZYHSArr[SYZZYHSArr.count-1] integerValue];
                        NSAttributedString *LastPageZZ =[SYZZYHS attributedSubstringFromRange:NSMakeRange(ZZLas, SYZZYHS.length-ZZLas)];
                        
                        SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-70, MAXFLOAT);
                        SizeLab.attributedText = LastPageZZ;
                        [SizeLab sizeToFit];
                        CGFloat H3 = SizeLab.ZH_size.height;
                        CGFloat SYLastPageZZHeight = bounds.size.height-H3-36;
                        
                        if (SYLastPageZZHeight>=26+36) {//不用再加一页给评论
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)SYZZYHSArr.count],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"3",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":FirstPageZZ,
                                                @"SYZZYHS":SYZZYHS,
                                                @"SYZZYHSPagesArr":SYZZYHSArr.copy,
                                                @"ZZLastPageShow":LastPageZZ,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H3],
                                                @"Zuihouyiyezhiyoupinlun":@"No",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }else{
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)SYZZYHSArr.count+1],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"3",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":FirstPageZZ,
                                                @"SYZZYHS":SYZZYHS,
                                                @"SYZZYHSPagesArr":SYZZYHSArr.copy,
                                                @"ZZLastPageShow":LastPageZZ,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H3],
                                                @"Zuihouyiyezhiyoupinlun":@"Yes",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }
                    }else{
                        NSAttributedString *FirstPageZZ = ZZYHSatt;
                        NSAttributedString *SYZZYHS = ZZYHSatt;
                        
                        NSArray * SYZZYHSArr = [self segmentationPageWithContent:SYZZYHS bounds:CGRectMake(0, 0, LL_ScreenWidth-70, bounds.size.height-36)];
                        NSInteger ZZLas = [SYZZYHSArr[SYZZYHSArr.count-1] integerValue];
                        NSAttributedString *LastPageZZ =[SYZZYHS attributedSubstringFromRange:NSMakeRange(ZZLas, SYZZYHS.length-ZZLas)];
                        
                        SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-70, MAXFLOAT);
                        SizeLab.attributedText = LastPageZZ;
                        [SizeLab sizeToFit];
                        CGFloat H3 = SizeLab.ZH_size.height;
                        CGFloat SYLastPageZZHeight = bounds.size.height-H3-36;
                        
                        if (SYLastPageZZHeight>=26+36) {//不用再加一页给评论
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)SYZZYHSArr.count],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"3",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":FirstPageZZ,
                                                @"SYZZYHS":SYZZYHS,
                                                @"SYZZYHSPagesArr":SYZZYHSArr.copy,
                                                @"ZZLastPageShow":LastPageZZ,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H3],
                                                @"Zuihouyiyezhiyoupinlun":@"No",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }else{
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)SYZZYHSArr.count+1],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"3",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":FirstPageZZ,
                                                @"SYZZYHS":SYZZYHS,
                                                @"SYZZYHSPagesArr":SYZZYHSArr.copy,
                                                @"ZZLastPageShow":LastPageZZ,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H3],
                                                @"Zuihouyiyezhiyoupinlun":@"Yes",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }
                    }
                }else{//一行都放不下 直接翻页
                    NSArray * ZZArr = [self segmentationPageWithContent:ZZYHSatt bounds:CGRectMake(0, 0, LL_ScreenWidth-70, bounds.size.height-41-48-18)];
                    if (ZZArr.count>1) {//两页以上 才计算后面的
                        NSAttributedString *FirstPageZZ =[ZZYHSatt attributedSubstringFromRange:NSMakeRange(0, [ZZArr[1] integerValue])];
                        NSAttributedString *SYZZYHS =[ZZYHSatt attributedSubstringFromRange:NSMakeRange([ZZArr[1] integerValue], ZZYHSatt.length-[ZZArr[1] integerValue])];
                        
                        NSArray * SYZZYHSArr = [self segmentationPageWithContent:SYZZYHS bounds:CGRectMake(0, 0, LL_ScreenWidth-70, bounds.size.height-36)];
                        NSInteger ZZLas = [SYZZYHSArr[SYZZYHSArr.count-1] integerValue];
                        NSAttributedString *LastPageZZ =[SYZZYHS attributedSubstringFromRange:NSMakeRange(ZZLas, SYZZYHS.length-ZZLas)];
                        
                        SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-70, MAXFLOAT);
                        SizeLab.attributedText = LastPageZZ;
                        [SizeLab sizeToFit];
                        CGFloat H3 = SizeLab.ZH_size.height;
                        CGFloat SYLastPageZZHeight = bounds.size.height-H3-36;
                        
                        if (SYLastPageZZHeight>=26+36) {//不用再加一页给评论
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)SYZZYHSArr.count+1],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"4",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":FirstPageZZ,
                                                @"SYZZYHS":SYZZYHS,
                                                @"SYZZYHSPagesArr":SYZZYHSArr.copy,
                                                @"ZZLastPageShow":LastPageZZ,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H3],
                                                @"Zuihouyiyezhiyoupinlun":@"No",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }else{
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)SYZZYHSArr.count+2],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"4",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":FirstPageZZ,
                                                @"SYZZYHS":SYZZYHS,
                                                @"SYZZYHSPagesArr":SYZZYHSArr.copy,
                                                @"ZZLastPageShow":LastPageZZ,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H3],
                                                @"Zuihouyiyezhiyoupinlun":@"Yes",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }
                    }else{//一行都放不下 直接翻页 但是内容又在一页之内
                        CGFloat SYFirstPageZZHeight = bounds.size.height-H2-41-48;
                        if (SYFirstPageZZHeight>=26+36) {//不用再加一页给评论
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)ZZArr.count],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"4",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":ZZYHSatt,
                                                @"SYZZYHS":ZZYHSatt,
                                                @"SYZZYHSPagesArr":ZZArr.copy,
                                                @"ZZLastPageShow":ZZYHSatt,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H2],
                                                @"Zuihouyiyezhiyoupinlun":@"No",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }else{
                            segmentationDic = @{@"content":attrString,
                                                @"pages":pageArray.copy,
                                                @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+(unsigned long)ZZArr.count+1],
                                                @"IsHaveZZYHS":@"Yes",
                                                @"IsAllInLastPage":@"4",
                                                @"ZZYHSStartPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count-1],
                                                @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                                @"ZZYHSatt":ZZYHSatt,
                                                @"ZZArr":ZZArr.copy,
                                                @"ZZFirstPageShow":ZZYHSatt,
                                                @"SYZZYHS":ZZYHSatt,
                                                @"SYZZYHSPagesArr":ZZArr.copy,
                                                @"ZZLastPageShow":ZZYHSatt,
                                                @"SYLastPageZZHeight":[NSString stringWithFormat:@"%f",H2],
                                                @"Zuihouyiyezhiyoupinlun":@"Yes",
                                                @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                                @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                                @"Duanbody":body.copy,
                                                @"Code":@"200"
                            };
                        }
                    }
                }
                return segmentationDic;
            }else{
                //不打开作者有话说
                //计算最后一页需要的高度
                NSInteger index = pageArray.count-1;
                NSInteger loc = [pageArray[index] integerValue];
                NSInteger len = attrString.length - loc;
                NSAttributedString *LastPageConetnt =[attrString attributedSubstringFromRange:NSMakeRange(loc, len)];
                
                UILabel * SizeLab = [[UILabel alloc]init];
                SizeLab.numberOfLines = 0;
                SizeLab.frame = CGRectMake(0, 0, bounds.size.width, MAXFLOAT);
                SizeLab.attributedText = LastPageConetnt;
                [SizeLab sizeToFit];
                CGFloat H1 = SizeLab.ZH_size.height;
                CGFloat SYHeight = bounds.size.height-H1;
                if (SYHeight>40+36) {//最后一页放得下作者有话说和评论
                    segmentationDic = @{@"content":attrString,
                                        @"pages":pageArray.copy,
                                        @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
                                        @"IsHaveZZYHS":@"No",
                                        @"IsAllInLastPage":@"1",
                                        @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                        @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                        @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                        @"Duanbody":body.copy,
                                        @"Code":@"200"
                    };
                }else{//放不下 要翻页
                    segmentationDic = @{@"content":attrString,
                                        @"pages":pageArray.copy,
                                        @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                        @"IsHaveZZYHS":@"No",
                                        @"IsAllInLastPage":@"2",
                                        @"SYHeight":[NSString stringWithFormat:@"%f",SYHeight],
                                        @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count+1],
                                        @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
                                        @"Duanbody":body.copy,
                                        @"Code":@"200"
                    };
                }
//                segmentationDic = @{@"content":attrString,
//                                    @"pages":pageArray.copy,
//                                    @"totalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
//                                    @"IsHaveZZYHS":@"No",
//                                    @"CelltotalPage":[NSString stringWithFormat:@"%lu",(unsigned long)pageArray.count],
//                                    @"AllMeiYiYeDuanArray":AllMeiYiYeDuanArray.copy,
//                                    @"Code":@"200"
//                };
                return segmentationDic;
            }
        }
    }else{
        return segmentationDic;
    }
}

-(void)setAttributeString:(NSAttributedString *)attributeString
{
    _attributeString = attributeString;
    [self setNeedsDisplay];
    if (self.attributeString) {
        if (!_frameRef) {
            return;
        }
        if (self.MessArr.count>0) {
            NSMutableArray * NewSJArr = [[NSMutableArray alloc]init];
            for (int i = 0; i<self.MessArr.count; i++) {
                NSDictionary * Dic = self.MessArr[i];
              
                NSRange stringRange = NSMakeRange(0, 0);
                stringRange.location = [Dic[@"DuanStartRange"] intValue];
                stringRange.length = [Dic[@"DuanRangeLength"] intValue];
                NSArray *path = [LSYReadParser parserRectsWithRange:&stringRange frameRef:_frameRef];
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:Dic];
                if (path.count>0) {
                    CGRect rect = CGRectFromString([path objectAtIndex:path.count-1]);
                    [NewDic setValue:[NSString stringWithFormat:@"%f",rect.origin.x] forKey:@"DuanEndX"];
                    [NewDic setValue:[NSString stringWithFormat:@"%f",rect.origin.y] forKey:@"DuanEndY"];
                    [NewDic setValue:[NSString stringWithFormat:@"%f",rect.size.width] forKey:@"DuanEndWidth"];
                    [NewDic setValue:[NSString stringWithFormat:@"%f",rect.size.height] forKey:@"DuanEndHeight"];
                    [NewDic setValue:@"Yes" forKey:@"DuanEndFXSucces"];
                }else{
                    [NewDic setValue:@"No" forKey:@"DuanEndFXSucces"];
                }
                [NewSJArr addObject:NewDic];
            }
            if ([self.delegate respondsToSelector:@selector(readViewBackNewMessArr:)]) {
                [self.delegate readViewBackNewMessArr:NewSJArr];
            }
        }
    }
}

+(NSDictionary *)ScrollTableWithModel:(BookChapterDetailsModel *)ChapterModel bounds:(CGRect)bounds{
    
    NSDictionary * segmentationDic = @{@"content":@"加载失败",
                                       @"IsHaveZZYHS":@"No",
                                       @"CelltotalPage":@"1",
                                       @"pages":@[],
                                       @"totalPage":@"0",
                                       @"Code":@"404"
    };
    if (!ChapterModel) {
        return segmentationDic;
    }
    NSArray *body = ChapterModel.body;
    NSString *charpter = ChapterModel.title;
    NSString *say = [NSString stringWithFormat:@"%@",ChapterModel.say];
    
    if (body.count>0) {
        NSString * content = @"";
        for (int i = 0; i<body.count; i++) {
            NSDictionary *DuanDic = body[i];
            NSString * ConStr = [NSString stringWithFormat:@"%@\r\n",DuanDic[@"content"]];
            content = [NSString stringWithFormat:@"%@%@",content,ConStr];
        }
        if (!charpter) {
            return segmentationDic;
        }

        //标题富文本
        NSMutableAttributedString *attrString = [[NSMutableAttributedString  alloc]initWithString:[charpter stringByAppendingString:@"\n"]];
        
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        dict[NSForegroundColorAttributeName] = [ZYHReadConfigManager sharedInstance].fontColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            dict[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }else{
            dict[NSFontAttributeName] = [UIFont systemFontOfSize:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.lineSpacing = 50;
        dict[NSParagraphStyleAttributeName] = paragraphStyle;
        dict[NSKernAttributeName] = @(48.0*[ZYHReadConfigManager sharedInstance].chapterFontSize/1000.0);
        //dict 标题的富文本设置
        [attrString setAttributes:dict range:NSMakeRange(0, attrString.length)];
        
        //内容的富文本设置
        NSMutableAttributedString *contentAttr = [[NSMutableAttributedString  alloc] initWithString:content];
        NSDictionary *contentAttribute = [ZYHReadPageView paraserFontArrribute:[ZYHReadConfigManager sharedInstance]];
        [contentAttr setAttributes:contentAttribute range:NSMakeRange(0, contentAttr.length)];
        //标题拼接上内容
        [attrString appendAttributedString:contentAttr];
        
        NSMutableAttributedString *BTAttStr = [[NSMutableAttributedString  alloc]initWithString:[charpter stringByAppendingString:@"\n"]];
        [BTAttStr setAttributes:dict range:NSMakeRange(0, BTAttStr.length)];
        
        NSMutableArray *DuanMessArray = [[NSMutableArray alloc]init];
        for (int i = 0; i<body.count; i++) {
            NSDictionary *DuanDic = body[i];
            NSString * ConStr = [[NSString stringWithFormat:@"%@",DuanDic[@"content"]] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            NSRange range = [attrString.string rangeOfString:ConStr];
            
            NSString * NewCStr = [NSString stringWithFormat:@"%@\r\n",DuanDic[@"content"]];
            NSMutableAttributedString *NewCAttr = [[NSMutableAttributedString  alloc] initWithString:NewCStr];
            [NewCAttr setAttributes:contentAttribute range:NSMakeRange(0, NewCAttr.length)];
            [BTAttStr appendAttributedString:NewCAttr];
            if (range.location >= BTAttStr.length-NewCStr.length && range.location+range.length <= BTAttStr.length) {
                //代表获取的range为想要的地址
                NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                              @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                              @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)range.location],
                                              @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)range.length],
                                              @"DuanContent":ConStr,
                };
                [attrString addAttributes:activeAttr range:range];
                [DuanMessArray addObject:activeAttr];
            }else{
                NSRange NewZQRG = [NewCStr rangeOfString:ConStr];
                NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                              @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                              @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)BTAttStr.length-NewCStr.length+NewZQRG.location],
                                              @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)NewZQRG.length],
                                              @"DuanContent":ConStr,
                };
                [attrString addAttributes:activeAttr range:NSMakeRange(BTAttStr.length-NewCStr.length+NewZQRG.location, NewZQRG.length)];
                [DuanMessArray addObject:activeAttr];
            }
        }
        
        UILabel * SizeLab = [[UILabel alloc]init];
        SizeLab.numberOfLines = 0;
        SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, MAXFLOAT);
        SizeLab.attributedText = attrString;
        [SizeLab sizeToFit];
        CGFloat H1 = SizeLab.ZH_size.height;
        
        NSRange range = NSMakeRange(0, attrString.string.length);
        NSMutableDictionary *dictAttributes = [NSMutableDictionary dictionary];
        [SizeLab.attributedText enumerateAttributesInRange:range options:NSAttributedStringEnumerationLongestEffectiveRangeNotRequired usingBlock:^(NSDictionary<NSAttributedStringKey,id> * _Nonnull attrs, NSRange range, BOOL * _Nonnull stop) {
            [dictAttributes addEntriesFromDictionary:attrs];
        }];
        
        CGSize size1 = [attrString.string sizeWithAttributes:dictAttributes];
        NSLog(@"size1:%@", NSStringFromCGSize(size1));
            
        CGSize size2 = [attrString.string boundingRectWithSize:CGSizeMake(LL_ScreenWidth-kLeftMargin-kRightMargin, CGFLOAT_MAX) options:NSStringDrawingUsesLineFragmentOrigin attributes:dictAttributes context:nil].size;
        NSLog(@"size2:%@", NSStringFromCGSize(size2));
        
//        H1 = size2.height;
        
        NSDictionary *LastDDic = DuanMessArray[DuanMessArray.count-1];
        NSRange stringRange = NSMakeRange(0, 0);
        stringRange.location = [LastDDic[@"DuanStartRange"] intValue];
        stringRange.length = [LastDDic[@"DuanRangeLength"] intValue];
        NSArray *path = [LSYReadParser parserRectsWithRange:&stringRange frameRef:[LSYReadParser parserContent:attrString bouds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, H1)]];
        if (path.count>0) {
            CGRect rect = CGRectFromString([path objectAtIndex:path.count-1]);
            H1 = H1 - rect.origin.y + rect.size.height + rect.size.height;
        }else{
            H1 = H1 + 40;
        }

        if ([ZYHReadConfigManager sharedInstance].OpenZZYHS == YES) {
            //不打开作者有话说
            segmentationDic = @{@"content":attrString,
                                @"IsHaveZZYHS":@"No",
                                @"H1":[NSString stringWithFormat:@"%f",H1],
                                @"CelltotalPage":@"1",
                                @"DuanMessArray":DuanMessArray.copy,
                                @"Duanbody":body.copy,
                                @"Code":@"200"
            };
            return segmentationDic;
        }else{
            //打开作者有话说
            if (say.length>0&&![say isEqualToString:@"(null)"]) {
                //作者有话说 去掉头尾的换行
                NSString *NewZZYHS = [say stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
                NSMutableDictionary * ZZYHSdic = [NSMutableDictionary dictionary];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    ZZYHSdic[NSForegroundColorAttributeName] = HexStringColor(@"#9C9C9C");
                }else{
                    ZZYHSdic[NSForegroundColorAttributeName] = HexStringColor(@"#222222");
                }
                if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
                    ZZYHSdic[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:14];
                }else{
                    ZZYHSdic[NSFontAttributeName] = [UIFont systemFontOfSize:14];
                }
                NSMutableParagraphStyle *ZZYHSStyle = [[NSMutableParagraphStyle alloc] init];
                ZZYHSStyle.lineSpacing = 10;
                ZZYHSStyle.paragraphSpacing = 0;
                ZZYHSStyle.alignment = NSTextAlignmentJustified;
                ZZYHSdic[NSParagraphStyleAttributeName] = ZZYHSStyle;
                ZZYHSdic[NSKernAttributeName] = @0.28f;
                NSMutableAttributedString * ZZYHSatt = [[NSMutableAttributedString alloc] initWithString:NewZZYHS];
                [ZZYHSatt setAttributes:ZZYHSdic range:NSMakeRange(0, ZZYHSatt.length)];
                
                UILabel * SizeLab = [[UILabel alloc]init];
                SizeLab.numberOfLines = 0;
                SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-70, MAXFLOAT);
                SizeLab.attributedText = ZZYHSatt;
                [SizeLab sizeToFit];
                CGFloat H2 = SizeLab.ZH_size.height;

                segmentationDic = @{@"content":attrString,
                                    @"IsHaveZZYHS":@"Yes",
                                    @"H1":[NSString stringWithFormat:@"%f",H1],
                                    @"ZZYHSatt":ZZYHSatt,
                                    @"ZZHeight":[NSString stringWithFormat:@"%f",H2],
                                    @"CelltotalPage":@"2",
                                    @"DuanMessArray":DuanMessArray.copy,
                                    @"Duanbody":body.copy,
                                    @"Code":@"200"
                };
                return segmentationDic;
            }else{
                //不打开作者有话说
                segmentationDic = @{@"content":attrString,
                                    @"IsHaveZZYHS":@"No",
                                    @"H1":[NSString stringWithFormat:@"%f",H1],
                                    @"CelltotalPage":@"1",
                                    @"DuanMessArray":DuanMessArray.copy,
                                    @"Duanbody":body.copy,
                                    @"Code":@"200"
                };
                return segmentationDic;
            }
        }
    }else{
        return segmentationDic;
    }
}

+(NSDictionary *)ShortTableWithModel:(BookChapterDetailsModel *)ChapterModel bounds:(CGRect)bounds{
    
    NSDictionary * segmentationDic = @{@"content":@"加载失败",
                                       @"IsHaveZZYHS":@"No",
                                       @"CelltotalPage":@"1",
                                       @"pages":@[],
                                       @"totalPage":@"0",
                                       @"Code":@"404"
    };
    if (!ChapterModel) {
        return segmentationDic;
    }
    NSArray *body = ChapterModel.body;
    NSString *charpter = ChapterModel.title;
    NSString *say = [NSString stringWithFormat:@"%@",ChapterModel.say];
    
    if (body.count>0) {
        NSString * content = @"";
        for (int i = 0; i<body.count; i++) {
            NSDictionary *DuanDic = body[i];
            NSString * ConStr = [NSString stringWithFormat:@"%@\r\n",DuanDic[@"content"]];
            content = [NSString stringWithFormat:@"%@%@",content,ConStr];
        }
        //标题富文本
        NSMutableAttributedString *attrString = [[NSMutableAttributedString  alloc]initWithString:@""];
        
        NSMutableDictionary *dict = [NSMutableDictionary dictionary];
        dict[NSForegroundColorAttributeName] = [ZYHReadConfigManager sharedInstance].fontColor;
        if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
            dict[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }else{
            dict[NSFontAttributeName] = [UIFont systemFontOfSize:[ZYHReadConfigManager sharedInstance].chapterFontSize];
        }
        NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
        paragraphStyle.lineSpacing = 18;
        dict[NSParagraphStyleAttributeName] = paragraphStyle;
        dict[NSKernAttributeName] = @(48.0*[ZYHReadConfigManager sharedInstance].chapterFontSize/1000.0);
        //dict 标题的富文本设置
        [attrString setAttributes:dict range:NSMakeRange(0, attrString.length)];
        
        //内容的富文本设置
        NSMutableAttributedString *contentAttr = [[NSMutableAttributedString  alloc] initWithString:content];
        NSDictionary *contentAttribute = [ZYHReadPageView paraserFontArrribute:[ZYHReadConfigManager sharedInstance]];
        [contentAttr setAttributes:contentAttribute range:NSMakeRange(0, contentAttr.length)];
        //标题拼接上内容
        [attrString appendAttributedString:contentAttr];
        
        NSMutableAttributedString *BTAttStr = [[NSMutableAttributedString  alloc]initWithString:@""];
        [BTAttStr setAttributes:dict range:NSMakeRange(0, BTAttStr.length)];
        
        NSMutableArray *DuanMessArray = [[NSMutableArray alloc]init];
        for (int i = 0; i<body.count; i++) {
            NSDictionary *DuanDic = body[i];
            NSString * ConStr = [[NSString stringWithFormat:@"%@",DuanDic[@"content"]] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            NSRange range = [attrString.string rangeOfString:ConStr];
            
            NSString * NewCStr = [NSString stringWithFormat:@"%@\r\n",DuanDic[@"content"]];
            NSMutableAttributedString *NewCAttr = [[NSMutableAttributedString  alloc] initWithString:NewCStr];
            [NewCAttr setAttributes:contentAttribute range:NSMakeRange(0, NewCAttr.length)];
            [BTAttStr appendAttributedString:NewCAttr];
            if (range.location >= BTAttStr.length-NewCStr.length && range.location+range.length <= BTAttStr.length) {
                //代表获取的range为想要的地址
                NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                              @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                              @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)range.location],
                                              @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)range.length],
                                              @"DuanContent":ConStr,
                };
                [attrString addAttributes:activeAttr range:range];
                [DuanMessArray addObject:activeAttr];
            }else{
                NSRange NewZQRG = [NewCStr rangeOfString:ConStr];
                NSDictionary * activeAttr = @{@"DuanId":[NSString stringWithFormat:@"%@",DuanDic[@"id"]],
                                              @"DuanWhereTheChapterId":[NSString stringWithFormat:@"%@",ChapterModel.chapterid],
                                              @"DuanStartRange":[NSString stringWithFormat:@"%lu",(unsigned long)BTAttStr.length-NewCStr.length+NewZQRG.location],
                                              @"DuanRangeLength":[NSString stringWithFormat:@"%lu",(unsigned long)NewZQRG.length],
                                              @"DuanContent":ConStr,
                };
                [attrString addAttributes:activeAttr range:NSMakeRange(BTAttStr.length-NewCStr.length+NewZQRG.location, NewZQRG.length)];
                [DuanMessArray addObject:activeAttr];
            }
        }
        
        UILabel * SizeLab = [[UILabel alloc]init];
        SizeLab.numberOfLines = 0;
        SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-kShortLeftMargin-kShortRightMargin, MAXFLOAT);
        SizeLab.attributedText = attrString;
        [SizeLab sizeToFit];
        CGFloat H1 = SizeLab.ZH_size.height;
        
        NSRange range = NSMakeRange(0, attrString.string.length);
        NSMutableDictionary *dictAttributes = [NSMutableDictionary dictionary];
        [SizeLab.attributedText enumerateAttributesInRange:range options:NSAttributedStringEnumerationLongestEffectiveRangeNotRequired usingBlock:^(NSDictionary<NSAttributedStringKey,id> * _Nonnull attrs, NSRange range, BOOL * _Nonnull stop) {
            [dictAttributes addEntriesFromDictionary:attrs];
        }];
        
        CGSize size1 = [attrString.string sizeWithAttributes:dictAttributes];
        NSLog(@"size1:%@", NSStringFromCGSize(size1));
            
        CGSize size2 = [attrString.string boundingRectWithSize:CGSizeMake(LL_ScreenWidth-kShortLeftMargin-kShortRightMargin, CGFLOAT_MAX) options:NSStringDrawingUsesLineFragmentOrigin attributes:dictAttributes context:nil].size;
        NSLog(@"size2:%@", NSStringFromCGSize(size2));
        
        H1 = size2.height;
        
//        NSDictionary *LastDDic = DuanMessArray[DuanMessArray.count-1];
//        NSRange stringRange = NSMakeRange(0, 0);
//        stringRange.location = [LastDDic[@"DuanStartRange"] intValue];
//        stringRange.length = [LastDDic[@"DuanRangeLength"] intValue];
//        NSArray *path = [LSYReadParser parserRectsWithRange:&stringRange frameRef:[LSYReadParser parserContent:attrString bouds:CGRectMake(0, 0, LL_ScreenWidth-kLeftMargin-kRightMargin, H1)]];
//        if (path.count>0) {
//            CGRect rect = CGRectFromString([path objectAtIndex:path.count-1]);
//            H1 = H1 - rect.origin.y + rect.size.height + rect.size.height;
//        }

        if ([ZYHReadConfigManager sharedInstance].OpenZZYHS == YES) {
            //不打开作者有话说
            segmentationDic = @{@"content":attrString,
                                @"IsHaveZZYHS":@"No",
                                @"H1":[NSString stringWithFormat:@"%f",H1],
                                @"CelltotalPage":@"1",
                                @"DuanMessArray":DuanMessArray.copy,
                                @"Duanbody":body.copy,
                                @"Code":@"200"
            };
            return segmentationDic;
        }else{
            //打开作者有话说
            if (say.length>0&&![say isEqualToString:@"(null)"]) {
                //作者有话说 去掉头尾的换行
                NSString *NewZZYHS = [say stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
                NSMutableDictionary * ZZYHSdic = [NSMutableDictionary dictionary];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    ZZYHSdic[NSForegroundColorAttributeName] = HexStringColor(@"#9C9C9C");
                }else{
                    ZZYHSdic[NSForegroundColorAttributeName] = HexStringColor(@"#222222");
                }
                if ([ZYHReadConfigManager sharedInstance].fontName && [ZYHReadConfigManager sharedInstance].fontName.length > 0) {
                    ZZYHSdic[NSFontAttributeName] = [UIFont fontWithName:[ZYHReadConfigManager sharedInstance].fontName size:14];
                }else{
                    ZZYHSdic[NSFontAttributeName] = [UIFont systemFontOfSize:14];
                }
                NSMutableParagraphStyle *ZZYHSStyle = [[NSMutableParagraphStyle alloc] init];
                ZZYHSStyle.lineSpacing = 10;
                ZZYHSStyle.paragraphSpacing = 0;
                ZZYHSStyle.alignment = NSTextAlignmentJustified;
                ZZYHSdic[NSParagraphStyleAttributeName] = ZZYHSStyle;
                ZZYHSdic[NSKernAttributeName] = @0.28f;
                NSMutableAttributedString * ZZYHSatt = [[NSMutableAttributedString alloc] initWithString:NewZZYHS];
                [ZZYHSatt setAttributes:ZZYHSdic range:NSMakeRange(0, ZZYHSatt.length)];
                
                UILabel * SizeLab = [[UILabel alloc]init];
                SizeLab.numberOfLines = 0;
                SizeLab.frame = CGRectMake(0, 0, LL_ScreenWidth-70, MAXFLOAT);
                SizeLab.attributedText = ZZYHSatt;
                [SizeLab sizeToFit];
                CGFloat H2 = SizeLab.ZH_size.height;

                segmentationDic = @{@"content":attrString,
                                    @"IsHaveZZYHS":@"Yes",
                                    @"H1":[NSString stringWithFormat:@"%f",H1],
                                    @"ZZYHSatt":ZZYHSatt,
                                    @"ZZHeight":[NSString stringWithFormat:@"%f",H2],
                                    @"CelltotalPage":@"2",
                                    @"DuanMessArray":DuanMessArray.copy,
                                    @"Duanbody":body.copy,
                                    @"Code":@"200"
                };
                return segmentationDic;
            }else{
                //不打开作者有话说
                segmentationDic = @{@"content":attrString,
                                    @"IsHaveZZYHS":@"No",
                                    @"H1":[NSString stringWithFormat:@"%f",H1],
                                    @"CelltotalPage":@"1",
                                    @"DuanMessArray":DuanMessArray.copy,
                                    @"Duanbody":body.copy,
                                    @"Code":@"200"
                };
                return segmentationDic;
            }
        }
    }else{
        return segmentationDic;
    }
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setBackgroundColor:[UIColor clearColor]];
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            
        }else{
            [self addGestureRecognizer:({
                UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPress:)];
                longPress;
            })];
        }
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(cancelSelected) name:@"ViewCloseSelected" object:nil];
    }
    return self;
}

#pragma -mark Gesture Recognizer
-(void)longPress:(UILongPressGestureRecognizer *)longPress
{
    CGPoint point = [longPress locationInView:self];
    [self hiddenMenu];
    if (longPress.state == UIGestureRecognizerStateBegan || longPress.state == UIGestureRecognizerStateChanged) {
        CGRect rect = [LSYReadParser parserRectWithPoint:point range:&_selectRange frameRef:_frameRef];
        _Did = [LSYReadParser DidWithPoint:point range:&_selectRange frameRef:_frameRef];
        if (!CGRectEqualToRect(rect, CGRectZero)) {
            _pathArray = @[NSStringFromCGRect(rect)];
            NSArray *path =[LSYReadParser parserRectsWithRange:&_selectRange frameRef:_frameRef];
            _pathArray = path;
            [self setNeedsDisplay];
        }
    }
    if (longPress.state == UIGestureRecognizerStateEnded) {
        if (!CGRectEqualToRect(_menuRect, CGRectZero)) {
            [self showMenu];
        }
    }
}

#pragma mark Cancel Draw
-(void)cancelSelected
{
    if (self.isShowPop == YES) {
        if (_pathArray) {
            _pathArray = nil;
            [self hiddenMenu];
            [self setNeedsDisplay];
        }
    }
}



#pragma mark Show Menu
-(void)showMenu
{
    self.isShowPop = YES;
    if (CGRectGetMidY(_leftRect)>53) {
//        self.PopTanChuView.frame = CGRectMake((ViewSize(self).width-235)/2.0, ViewSize(self).height-CGRectGetMidY(_menuRect)-73, 235, 43);
//        _PopTanChuJTImgView.frame = CGRectMake(107, 33, 21, 20);
        if ([self.delegate respondsToSelector:@selector(readViewShowWithCGRectMake:WithType:WithDid:)]) {
            [self.delegate readViewShowWithCGRectMake:CGRectMake((ViewSize(self).width-235)/2.0, ViewSize(self).height-CGRectGetMidY(_menuRect)-73, 235, 43) WithType:@"1" WithDid:_Did];
        }
    }else{
//        self.PopTanChuView.frame = CGRectMake((ViewSize(self).width-235)/2.0, CGRectGetMidY(_rightRect)+10, 235, 43);
//        _PopTanChuJTImgView.frame = CGRectMake(107, -10, 21, 20);
        if ([self.delegate respondsToSelector:@selector(readViewShowWithCGRectMake:WithType:WithDid:)]) {
            [self.delegate readViewShowWithCGRectMake:CGRectMake((ViewSize(self).width-235)/2.0, CGRectGetMidY(_rightRect)+10, 235, 43) WithType:@"2" WithDid:_Did];
        }
    }
}
- (BOOL)canBecomeFirstResponder {
    return YES;
}

#pragma mark Hidden Menu
-(void)hiddenMenu
{
    self.isShowPop = NO;
    if ([self.delegate respondsToSelector:@selector(readViewhiddenMenu)]) {
        [self.delegate readViewhiddenMenu];
    }
}
//#pragma mark Menu Function
//-(void)menuCopy:(id)sender
//{
//    [self hiddenMenu];
//    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
//
//    [pasteboard setString:[_content substringWithRange:_selectRange]];
//    [LSYReadUtilites showAlertTitle:@"成功复制以下内容" content:pasteboard.string];
//
//}
//-(void)menuNote:(id)sender
//{
//    [self hiddenMenu];
//    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"笔记" message:[_content substringWithRange:_selectRange]  preferredStyle:UIAlertControllerStyleAlert];
//    [alertController addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
//       textField.placeholder = @"输入内容";
//    }];
//    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
//    UIAlertAction *confirm = [UIAlertAction actionWithTitle:@"确认" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
//        LSYNoteModel *model = [[LSYNoteModel alloc] init];
//        model.content = [_content substringWithRange:_selectRange];
//        model.note = alertController.textFields.firstObject.text;
//        model.date = [NSDate date];
//        [[NSNotificationCenter defaultCenter] postNotificationName:LSYNoteNotification object:model];
//    }];
//    [alertController addAction:cancel];
//    [alertController addAction:confirm];
//    for (UIView* next = [self superview]; next; next = next.superview) {
//        UIResponder* nextResponder = [next nextResponder];
//        if ([nextResponder isKindOfClass:[UIViewController class]]) {
//            [(UIViewController *)nextResponder presentViewController:alertController animated:YES completion:nil];
//            break;
//        }
//    }
//}

-(void)setFrameRef:(CTFrameRef)frameRef
{
    if (_frameRef != frameRef) {
        if (_frameRef) {
            CFRelease(_frameRef);
            _frameRef = nil;
        }
        _frameRef = frameRef;
    }
}
-(void)dealloc
{
    if (_frameRef) {
        CFRelease(_frameRef);
        _frameRef = nil;
    }
}

#pragma mark - drawRect
//CoreText
//-(void)drawRect:(CGRect)rect
//{
//    [super drawRect:rect];
//    if (self.attributeString) {
//        // 步骤1：得到当前用于绘制画布的上下文，用于后续将内容绘制在画布上
//        // 因为Core Text要配合Core Graphic 配合使用的，如Core Graphic一样，绘图的时候需要获得当前的上下文进行绘制
//        CGContextRef ctx = UIGraphicsGetCurrentContext();
//        // 步骤2：翻转当前的坐标系（因为对于底层绘制引擎来说，屏幕左下角为（0，0））
//        CGContextSetTextMatrix(ctx, CGAffineTransformIdentity);//设置字形的变换矩阵为不做图形变换
//        CGContextTranslateCTM(ctx, 0, self.bounds.size.height);//平移方法，将画布向上平移一个屏幕高
//        CGContextScaleCTM(ctx, 1.0, -1.0);//缩放方法，x轴缩放系数为1，则不变，y轴缩放系数为-1，则相当于以x轴为轴旋转180度
//        // 步骤3：创建绘制区域
//        CGPathRef pathRef = CGPathCreateWithRect(self.bounds, NULL);
//        // 步骤4：创建需要绘制的文字与计算需要绘制的区域
//        //步骤5：根据AttributedString生成CTFramesetterRef 一个frame的工厂，负责生成frame
//        CTFramesetterRef frameSetter = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef) self.attributeString);
//        CTFrameRef frameRef = CTFramesetterCreateFrame(frameSetter, CFRangeMake(0, 0), pathRef, NULL);
//        // 步骤6：进行绘制
//        CTFrameDraw(frameRef, ctx);
//        // 步骤7.内存管理
//        CFRelease(frameRef);
//        CGPathRelease(pathRef);
//        CFRelease(frameSetter);
//    }
//}

-(void)drawRect:(CGRect)rect{
//    [super drawRect:rect];

    if (!self.attributeString) {
        return;
    }
    if (!_frameRef) {
        return;
    }

    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetTextMatrix(ctx, CGAffineTransformIdentity);
    CGContextTranslateCTM(ctx, 0, self.bounds.size.height);
    CGContextScaleCTM(ctx, 1.0, -1.0);

//    // 步骤3：创建绘制区域
//    CGPathRef pathRef = CGPathCreateWithRect(self.bounds, NULL);
//    // 步骤4：创建需要绘制的文字与计算需要绘制的区域
//    //步骤5：根据AttributedString生成CTFramesetterRef 一个frame的工厂，负责生成frame
//    CTFramesetterRef frameSetter = CTFramesetterCreateWithAttributedString((__bridge CFAttributedStringRef) self.attributeString);
//    _frameRef = CTFramesetterCreateFrame(frameSetter, CFRangeMake(0, 0), pathRef, NULL);

    CGRect leftDot,rightDot = CGRectZero;
    _menuRect = CGRectZero;
    [self drawSelectedPath:_pathArray LeftDot:&leftDot RightDot:&rightDot];
    CTFrameDraw(_frameRef, ctx);
    [self drawDotWithLeft:leftDot right:rightDot];

//    CFRelease(_frameRef);
//    _frameRef = nil;
//    CGPathRelease(pathRef);
//    CFRelease(frameSetter);

}

#pragma mark  Draw Selected Path
-(void)drawSelectedPath:(NSArray *)array LeftDot:(CGRect *)leftDot RightDot:(CGRect *)rightDot{
    if (!array.count) {
        _pan.enabled = NO;
//        if ([self.delegate respondsToSelector:@selector(readViewEndEdit)]) {
//            [self.delegate readViewEndEdit];
//        }
        return;
    }
//    if ([self.delegate respondsToSelector:@selector(readViewEditeding)]) {
//        [self.delegate readViewEditeding];
//    }
    _pan.enabled = YES;
    CGMutablePathRef _path = CGPathCreateMutable();
    [[ZYHReadConfigManager sharedInstance].ZZYHSColor setFill];
    for (int i = 0; i < [array count]; i++) {
        CGRect rect = CGRectFromString([array objectAtIndex:i]);
        CGPathAddRect(_path, NULL, rect);
        if (i == 0) {
            *leftDot = rect;
            _menuRect = rect;
        }
        if (i == [array count]-1) {
            *rightDot = rect;
        }
    }
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextAddPath(ctx, _path);
    CGContextFillPath(ctx);
    CGPathRelease(_path);
    
}
-(void)drawDotWithLeft:(CGRect)Left right:(CGRect)right
{
    if (CGRectEqualToRect(CGRectZero, Left) || (CGRectEqualToRect(CGRectZero, right))){
        return;
    }
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGMutablePathRef _path = CGPathCreateMutable();
    [[UIColor orangeColor] setFill];
//     CGPathAddRect(_path, NULL, CGRectMake(CGRectGetMinX(Left)-2, CGRectGetMinY(Left),2, CGRectGetHeight(Left)));
//     CGPathAddRect(_path, NULL, CGRectMake(CGRectGetMaxX(right), CGRectGetMinY(right),2, CGRectGetHeight(right)));
    CGContextAddPath(ctx, _path);
    CGContextFillPath(ctx);
    CGPathRelease(_path);
    CGFloat dotSize = 15;
    _leftRect = CGRectMake(CGRectGetMinX(Left)-dotSize/2-10, ViewSize(self).height-(CGRectGetMaxY(Left)-dotSize/2-10)-(dotSize+20), dotSize+20, dotSize+20);
    _rightRect = CGRectMake(CGRectGetMaxX(right)-dotSize/2-10,ViewSize(self).height- (CGRectGetMinY(right)-dotSize/2-10)-(dotSize+20), dotSize+20, dotSize+20);
//    CGContextDrawImage(ctx,CGRectMake(CGRectGetMinX(Left)-dotSize/2, CGRectGetMaxY(Left)-dotSize/2, dotSize, dotSize),[UIImage imageNamed:@"r_drag-dot"].CGImage);
//    CGContextDrawImage(ctx,CGRectMake(CGRectGetMaxX(right)-dotSize/2, CGRectGetMinY(right)-dotSize/2, dotSize, dotSize),[UIImage imageNamed:@"r_drag-dot"].CGImage);
}

-(BOOL)showImage
{
    NSArray *lines = (NSArray *)CTFrameGetLines(self.frameRef);
    NSUInteger lineCount = [lines count];
    CGPoint lineOrigins[lineCount];
    CTFrameGetLineOrigins(self.frameRef, CFRangeMake(0, 0), lineOrigins);
    
    CTLineRef line = (__bridge CTLineRef)lines[lineCount-1];
    
    NSArray * runObjArray = (NSArray *)CTLineGetGlyphRuns(line);
    CTRunRef run = (__bridge CTRunRef)runObjArray.lastObject;
    NSDictionary *runAttributes = (NSDictionary *)CTRunGetAttributes(run);
    CTRunDelegateRef delegate = (__bridge CTRunDelegateRef)[runAttributes valueForKey:(id)kCTRunDelegateAttributeName];
    if (delegate == nil) {
        return NO;
    }
    else{
        return YES;
    }
}

//- (void)fillImagePosition:(LSYImageData *)imageData;
//{
//    if (self.imageArray.count == 0) {
//        return;
//    }
//    NSArray *lines = (NSArray *)CTFrameGetLines(self.frameRef);
//    NSUInteger lineCount = [lines count];
//    CGPoint lineOrigins[lineCount];
//    CTFrameGetLineOrigins(self.frameRef, CFRangeMake(0, 0), lineOrigins);
//    for (int i = 0; i < lineCount; ++i) {
//        if (imageData == nil) {
//            break;
//        }
//        CTLineRef line = (__bridge CTLineRef)lines[i];
//        NSArray * runObjArray = (NSArray *)CTLineGetGlyphRuns(line);
//        for (id runObj in runObjArray) {
//            CTRunRef run = (__bridge CTRunRef)runObj;
//            NSDictionary *runAttributes = (NSDictionary *)CTRunGetAttributes(run);
//            CTRunDelegateRef delegate = (__bridge CTRunDelegateRef)[runAttributes valueForKey:(id)kCTRunDelegateAttributeName];
//            if (delegate == nil) {
//                continue;
//            }
//
//            NSDictionary * metaDic = CTRunDelegateGetRefCon(delegate);
//            if (![metaDic isKindOfClass:[NSDictionary class]]) {
//                continue;
//            }
//
//            CGRect runBounds;
//            CGFloat ascent;
//            CGFloat descent;
//            runBounds.size.width = CTRunGetTypographicBounds(run, CFRangeMake(0, 0), &ascent, &descent, NULL);
//            runBounds.size.height = ascent + descent;
//
//            CGFloat xOffset = CTLineGetOffsetForStringIndex(line, CTRunGetStringRange(run).location, NULL);
//            runBounds.origin.x = lineOrigins[i].x + xOffset;
//            runBounds.origin.y = lineOrigins[i].y;
//            runBounds.origin.y -= descent;
//
//            CGPathRef pathRef = CTFrameGetPath(self.frameRef);
//            CGRect colRect = CGPathGetBoundingBox(pathRef);
//
//            CGRect delegateBounds = CGRectOffset(runBounds, colRect.origin.x, colRect.origin.y);
//            imageData.imageRect = delegateBounds;
//            break;
//        }
//    }
//}
@end
