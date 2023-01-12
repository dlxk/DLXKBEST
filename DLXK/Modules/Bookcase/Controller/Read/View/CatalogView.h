//
//  CatalogView.h
//  DuLeXingKong
//
//  Created by 陈坤 on 2020/3/3.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol ZYHCatalogViewDelegate <NSObject>

-(void)ZYHCatalogmenuViewJumpChapter:(NSUInteger)chapter page:(NSUInteger)page;
-(void)hiddenCatalog;

@end

@interface CatalogView : UIView<UITableViewDelegate,UITableViewDataSource>{
    BOOL _isDaoXu;
    UILabel *label;
    CALayer *line1;
    CALayer *line2;
    CALayer *line3;
}

@property(nonatomic,strong)UITableView *tableView;

@property (nonatomic, strong) UILabel *ZXLab;
@property (nonatomic, strong) UIImageView *ZXDXImgView;

@property(nonatomic,strong)UILabel *bookNameLabel;
@property(nonatomic,copy)NSString *NowbookID;
@property(nonatomic,strong)UILabel *catalogCountLabel;
@property(nonatomic,strong)UIButton *paixunBtn;
@property(nonatomic)NSUInteger chapter;//当前显示的章节

@property (nonatomic,weak) id<ZYHCatalogViewDelegate> delegate;

@property (nonatomic,strong)NSArray *list;

- (void)updateColor;

@end

NS_ASSUME_NONNULL_END
