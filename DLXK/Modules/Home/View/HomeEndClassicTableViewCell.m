//
//  HomeEndClassicTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/11/9.
//

#import "HomeEndClassicTableViewCell.h"
#import "iCarousel.h"
@interface HomeEndClassicTableViewCell()<iCarouselDelegate,iCarouselDataSource>

@property (nonatomic,strong) UIImageView * cellBgView;

@property (nonatomic,strong) UIButton * statusBtn;
@property (nonatomic,strong) UIButton * XYBtn;
@property (nonatomic,strong) UIButton * GYBtn;
@property (nonatomic,strong) UIButton * DMBtn;
@property (nonatomic,strong) UIButton * TJBBtn;

@property (nonatomic,strong) UIImageView * RedLineView;

@property (nonatomic, strong) iCarousel *filmCarousel;
@property (nonatomic, strong) UIButton *filmCloseBtn;
@property (nonatomic, strong) UIView *selectView;
@property (nonatomic, copy) NSString *HBType;
@property (nonatomic, strong) NSMutableArray *EffectDataArr;

@property (nonatomic, strong) UIScrollView *TitleScrollView;
@property (nonatomic, strong) NSMutableArray *EffectLabArr;
@end

@implementation HomeEndClassicTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _cellBgView = [[UIImageView alloc]init];
        _cellBgView.frame = CGRectMake(18, 2, LL_ScreenWidth-36, 191-99+LL_Scale375Width(99));
        _cellBgView.image = [UIImage imageNamed:@"Home_icon_TJJDWJBG"];
        _cellBgView.userInteractionEnabled = YES;
        [self.contentView addSubview:_cellBgView];
        
        
        
        self.RedLineView = [[UIImageView alloc]init];
        self.RedLineView.image = [UIImage imageNamed:@"Home_icon_TJJDWJXZ"];
        self.RedLineView.frame = CGRectMake(7, 9, 45, 12);
        [_cellBgView addSubview:self.RedLineView];
        
        
        
        self.XYBtn = [[UIButton alloc]init];
        [_cellBgView addSubview:self.XYBtn];
        self.GYBtn = [[UIButton alloc]init];
        [_cellBgView addSubview:self.GYBtn];
        self.DMBtn = [[UIButton alloc]init];
        [_cellBgView addSubview:self.DMBtn];
    
        [_XYBtn setTitle:Localized(@"现言", nil) forState:UIControlStateNormal];
        [_GYBtn setTitle:Localized(@"古言", nil) forState:UIControlStateNormal];
        [_DMBtn setTitle:Localized(@"轻小说", nil) forState:UIControlStateNormal];
        
        [_XYBtn setTitleColor:HexStringColor(@"#999999") forState:UIControlStateNormal];
        [_XYBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
        [_GYBtn setTitleColor:HexStringColor(@"#999999") forState:UIControlStateNormal];
        [_GYBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
        [_DMBtn setTitleColor:HexStringColor(@"#999999") forState:UIControlStateNormal];
        [_DMBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
        
        _XYBtn.selected = YES;
        _GYBtn.selected = NO;
        _DMBtn.selected = NO;
        
        _XYBtn.frame = CGRectMake(0, 12, 32+24, 25);
        _GYBtn.frame = CGRectMake(70-12, 12, 32+24, 25);
        _DMBtn.frame = CGRectMake(132-12, 12, 48+24, 25);
        
        _XYBtn.titleLabel.font = BoldFont(18);
        _GYBtn.titleLabel.font = kFont(16);
        _DMBtn.titleLabel.font = kFont(16);
        
        [_XYBtn addTarget:self action:@selector(ClickXY) forControlEvents:UIControlEventTouchUpInside];
        [_GYBtn addTarget:self action:@selector(ClickGY) forControlEvents:UIControlEventTouchUpInside];
        [_DMBtn addTarget:self action:@selector(ClickDM) forControlEvents:UIControlEventTouchUpInside];
        
        _XYBtn.contentVerticalAlignment = UIControlContentVerticalAlignmentBottom;
        _GYBtn.contentVerticalAlignment = UIControlContentVerticalAlignmentBottom;
        _DMBtn.contentVerticalAlignment = UIControlContentVerticalAlignmentBottom;
        
        self.TitleScrollView = [[UIScrollView alloc]init];
        self.TitleScrollView.frame = CGRectMake(18, 55+2+LL_Scale375Width(99)+13, LL_ScreenWidth-36, 18);
        self.TitleScrollView.backgroundColor = [UIColor clearColor];
        self.TitleScrollView.contentSize = CGSizeMake(LL_ScreenWidth, 18);
        self.TitleScrollView.contentOffset = CGPointMake(0, 0);
        self.TitleScrollView.userInteractionEnabled = NO;
        [self.contentView addSubview:self.TitleScrollView];
        
        //(18, 55+2, LL_ScreenWidth-36, 99)
        [self.contentView addSubview:self.filmCarousel];
        
        UIImageView * LImgYY = [[UIImageView alloc]init];
        LImgYY.frame = CGRectMake(0,2+34+LL_Scale375Width(49.5)-71,70,142);
        LImgYY.image = [UIImage imageNamed:@"Home_icon_TJJDWJLYY"];
        [self.contentView addSubview:LImgYY];
        
        UIImageView * RImgYY = [[UIImageView alloc]init];
        RImgYY.frame = CGRectMake(LL_ScreenWidth-70,2+34+LL_Scale375Width(49.5)-71,70,142);
        RImgYY.image = [UIImage imageNamed:@"Home_icon_TJJDWJRYY"];
        [self.contentView addSubview:RImgYY];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _cellBgView.image = [UIImage imageNamed:@"Home_icon_TJJDWJBG_Dark"];
            self.RedLineView.image = [UIImage imageNamed:@"Home_icon_TJJDWJXZ_Dark"];
            LImgYY.image = [UIImage imageNamed:@"Home_icon_TJJDWJLYY_Dark"];
            RImgYY.image = [UIImage imageNamed:@"Home_icon_TJJDWJRYY_Dark"];
            
            [_XYBtn setTitleColor:HexStringColor(@"#B99797") forState:UIControlStateNormal];
            [_XYBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
            [_GYBtn setTitleColor:HexStringColor(@"#B99797") forState:UIControlStateNormal];
            [_GYBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
            [_DMBtn setTitleColor:HexStringColor(@"#B99797") forState:UIControlStateNormal];
            [_DMBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        }else{
            self.contentView.backgroundColor = [UIColor whiteColor];
            _cellBgView.image = [UIImage imageNamed:@"Home_icon_TJJDWJBG"];
            self.RedLineView.image = [UIImage imageNamed:@"Home_icon_TJJDWJXZ"];
            LImgYY.image = [UIImage imageNamed:@"Home_icon_TJJDWJLYY"];
            RImgYY.image = [UIImage imageNamed:@"Home_icon_TJJDWJRYY"];
        }
        
    }
    return self;
    
}

- (void)setCellType:(NSString *)CellType{
    _CellType = CellType;
}

- (void)setALLArray:(NSArray *)ALLArray{
    _ALLArray = ALLArray;
    
    for (int i = 0; i<ALLArray.count; i++) {
        NSDictionary  * XSSDDic = ALLArray[i];
        if (i == 0) {
            BookListModel *cats = [BookListModel mj_objectWithKeyValues:XSSDDic];
            [_XYBtn setTitle:cats.name forState:UIControlStateNormal];
            _XYArray = cats.books;
        }
        if (i == 1) {
            BookListModel *cats = [BookListModel mj_objectWithKeyValues:XSSDDic];
            [_GYBtn setTitle:cats.name forState:UIControlStateNormal];
            self.GYArray = cats.books;
        }
        if (i == 2) {
            BookListModel *cats = [BookListModel mj_objectWithKeyValues:XSSDDic];
            [_DMBtn setTitle:cats.name forState:UIControlStateNormal];
            self.DMArray = cats.books;
        }
    }

    if (self.RedLineView.frame.origin.x < 20) {
        [self ClickXY];
    }else if (self.RedLineView.frame.origin.x < 70) {
        [self ClickGY];
    }else {
        [self ClickDM];
    }
    
}

- (void)setXYArray:(NSArray *)XYArray{
    _XYArray = XYArray;
}

- (void)ClickXY{
    _XYBtn.selected = YES;
    _GYBtn.selected = NO;
    _DMBtn.selected = NO;
    _XYBtn.titleLabel.font = BoldFont(18);
    _GYBtn.titleLabel.font = kFont(16);
    _DMBtn.titleLabel.font = kFont(16);
    self.EffectDataArr = [[NSMutableArray alloc]initWithArray:self.XYArray];
    for (UIView *view in self.TitleScrollView.subviews) {
        [view removeFromSuperview];
    }
    self.EffectLabArr = [[NSMutableArray alloc]init];
    for (int i = 0; i<_EffectDataArr.count*3; i++) {
        int k = i%_EffectDataArr.count;
        BookModel *model = self.EffectDataArr[k];

        UILabel * Lab = [[UILabel alloc]init];
        Lab.font = kFont(13);
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            Lab.textColor = HexStringColor(@"#FFFFFF");
        }else{
            Lab.textColor = HexStringColor(@"#333333");
        }
        Lab.text = model.title;
        Lab.frame = CGRectMake(LL_Scale375Width(73)*i, 0, LL_Scale375Width(63), 18);
        [self.TitleScrollView  addSubview:Lab];
        [self.EffectLabArr addObject:Lab];
    }
    [self.filmCarousel reloadData];
    self.TitleScrollView.contentSize = CGSizeMake(LL_Scale375Width(73)*self.EffectDataArr.count*3, 18);
    self.TitleScrollView.contentOffset = CGPointMake(LL_Scale375Width(73)*self.EffectDataArr.count, 0);
    [self.filmCarousel scrollToItemAtIndex:2 animated:NO];
}

- (void)ClickGY{
    _XYBtn.selected = NO;
    _GYBtn.selected = YES;
    _DMBtn.selected = NO;
    _XYBtn.titleLabel.font = kFont(16);
    _GYBtn.titleLabel.font = BoldFont(18);
    _DMBtn.titleLabel.font = kFont(16);
    self.EffectDataArr = [[NSMutableArray alloc]initWithArray:self.GYArray];
    for (UIView *view in self.TitleScrollView.subviews) {
        [view removeFromSuperview];
    }
    self.EffectLabArr = [[NSMutableArray alloc]init];
    for (int i = 0; i<_EffectDataArr.count*3; i++) {
        int k = i%_EffectDataArr.count;
        BookModel *model = self.EffectDataArr[k];

        UILabel * Lab = [[UILabel alloc]init];
        Lab.font = kFont(13);
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            Lab.textColor = HexStringColor(@"#FFFFFF");
        }else{
            Lab.textColor = HexStringColor(@"#333333");
        }
        Lab.text = model.title;
        Lab.frame = CGRectMake(LL_Scale375Width(73)*i, 0, LL_Scale375Width(63), 18);
        [self.TitleScrollView  addSubview:Lab];
        [self.EffectLabArr addObject:Lab];
    }
    [self.filmCarousel reloadData];
    self.TitleScrollView.contentSize = CGSizeMake(LL_Scale375Width(73)*self.EffectDataArr.count*3, 18);
    self.TitleScrollView.contentOffset = CGPointMake(LL_Scale375Width(73)*self.EffectDataArr.count, 0);
    [self.filmCarousel scrollToItemAtIndex:2 animated:NO];
}

- (void)ClickDM{
    _XYBtn.selected = NO;
    _GYBtn.selected = NO;
    _DMBtn.selected = YES;
    _XYBtn.titleLabel.font = kFont(16);
    _GYBtn.titleLabel.font = kFont(16);
    _DMBtn.titleLabel.font = BoldFont(18);
    self.EffectDataArr = [[NSMutableArray alloc]initWithArray:self.DMArray];
    for (UIView *view in self.TitleScrollView.subviews) {
        [view removeFromSuperview];
    }
    self.EffectLabArr = [[NSMutableArray alloc]init];
    for (int i = 0; i<_EffectDataArr.count*3; i++) {
        int k = i%_EffectDataArr.count;
        BookModel *model = self.EffectDataArr[k];

        UILabel * Lab = [[UILabel alloc]init];
        Lab.font = kFont(13);
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            Lab.textColor = HexStringColor(@"#FFFFFF");
        }else{
            Lab.textColor = HexStringColor(@"#333333");
        }
        Lab.text = model.title;
        Lab.frame = CGRectMake(LL_Scale375Width(73)*i, 0, LL_Scale375Width(63), 18);
        [self.TitleScrollView  addSubview:Lab];
        [self.EffectLabArr addObject:Lab];
    }
    [self.filmCarousel reloadData];
    self.TitleScrollView.contentSize = CGSizeMake(LL_Scale375Width(73)*self.EffectDataArr.count*3, 18);
    self.TitleScrollView.contentOffset = CGPointMake(LL_Scale375Width(73)*self.EffectDataArr.count, 0);
    [self.filmCarousel scrollToItemAtIndex:2 animated:NO];
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    // Configure the view for the selected state
}

#pragma mark - iCarouselDataSource
-(NSInteger)numberOfItemsInCarousel:(iCarousel *)carousel{
    return self.EffectDataArr.count;
}

-(UIView *)carousel:(iCarousel *)carousel viewForItemAtIndex:(NSInteger)index reusingView:(UIView *)view{
    if (view == nil) {
        view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, LL_Scale375Width(74), LL_Scale375Width(99))];
        view.backgroundColor = [UIColor clearColor];
        
        UIImageView *imageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, LL_Scale375Width(74), LL_Scale375Width(99))];
        imageView.tag = 1000+index;
        imageView.userInteractionEnabled = YES;
        imageView.layer.cornerRadius = 6.5;
        imageView.layer.masksToBounds = YES;
        [view addSubview:imageView];
        
        UITapGestureRecognizer *Otap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(OGItap:)];
        [imageView addGestureRecognizer:Otap];
                
        if (self.EffectDataArr.count>index) {
            BookModel *model = self.EffectDataArr[index];
            [imageView loadImageWithUrl:model.cover placeHolder:nil];
        }else{
            BookModel *model = self.EffectDataArr[self.EffectDataArr.count-1];
            [imageView loadImageWithUrl:model.cover placeHolder:nil];
        }
    }
    return view;
}
//{
//    "_id" = 3358;
//    author = "\U9614\U884c";
//    cat = "\U53e4\U8a00";
//    cover = "https://img.dlxk.com/3/0/3358.jpg";
//    followerCount = 17823;
//    hcover = "https://img.dlxk.com/3/0/3358-h.jpg";
//    isfree = 0;
//    isvip = 1;
//    lastchapter = "\U7b2c\U56db\U5341\U4e03\U7ae0 \U4ef7\U503c\U4e0d\U83f2";
//    length = 0;
//    posted = "2022.09.18";
//    shortIntro = "\U6211\U8d1f\U8d23\U9a8c\U5c38\U7834\U6848\Uff0c\U4f60\U8d1f\U8d23\U4e0a\U69bb\U5c31\U8303\Uff01";
//    size = "10.3\U4e07";
//    tag = "\U60ac\U7591\U63a8\U7406,\U5148\U5a5a\U540e\U7231,\U56e2\U5ba0,\U5f3a\U5f3a\U8054\U5408";
//    timestamp = 1667923165;
//    title = "\U503e\U57ce\U5973\U4ef5\U4f5c";
//    updated = "\U6628\U5929 23:59";
//    zt = "\U8fde\U8f7d\U4e2d";
//}
#pragma mark -- 点击红包
-(void)OGItap:(UITapGestureRecognizer*)tapOne
{
    if (self.EffectDataArr.count>tapOne.view.tag-1000) {
        BookModel *model = self.EffectDataArr[tapOne.view.tag-1000];
        [self.viewController goToBookDetailsWithID:model._id WithLastVCName:@"HomeEndClassicTableViewCell" WithBookType:model.zt];
    }
}

#pragma mark - iCarouselDelegate
- (void)carouselDidEndScrollingAnimation:(iCarousel *)carousel{
    NSLog(@"___1 %lu",carousel.currentItemIndex);
    NSLog(@"___1 scrollOffset%f",carousel.scrollOffset);
    UIView *view = carousel.currentItemView;
//    view.backgroundColor = [UIColor whiteColor];
    self.selectView = view;
}

- (void)carouselDidScroll:(iCarousel *)carousel{
    NSLog(@"___2 %lu",carousel.currentItemIndex);
    NSLog(@"___2 scrollOffset%f",carousel.scrollOffset);
    //这个是滑动时监听
    if (carousel.scrollOffset == 2) {
        self.TitleScrollView.contentOffset = CGPointMake(LL_Scale375Width(73)*self.EffectDataArr.count, 0);
    } else {
        float aa = 0;
        if (carousel.scrollOffset>2) {
            aa = carousel.scrollOffset-2;
            self.TitleScrollView.contentOffset = CGPointMake(LL_Scale375Width(73)*self.EffectDataArr.count+aa*LL_Scale375Width(73), 0);
        } else {
            aa = 2-carousel.scrollOffset;
            self.TitleScrollView.contentOffset = CGPointMake(LL_Scale375Width(73)*self.EffectDataArr.count-aa*LL_Scale375Width(73), 0);
        }
        
    }
    if (self.selectView != carousel.currentItemView) {
        self.selectView.backgroundColor = [UIColor clearColor];
//        UIView *view = carousel.currentItemView;
//        view.backgroundColor = [UIColor whiteColor];
    }
    
}

- (void)carouselCurrentItemIndexDidChange:(iCarousel *)carousel{
    NSLog(@"___3 %lu",carousel.currentItemIndex);
    self.selectView = carousel.currentItemView;
    if (self.EffectDataArr.count == self.EffectLabArr.count) {

    }
//    if (self.EffectDataArr.count>carousel.currentItemIndex) {
//        NSDictionary * NowLDic = self.EffectDataArr[carousel.currentItemIndex];
//        NSArray * rightsArr = NowLDic[@"rights"];
//        int num = 0;
//        for (int i = 0; i<self.KLabArr.count; i++) {
//            UIImageView * IMV = self.ImgVArr[i];
//            UILabel * BLAV = self.BLabArr[i];
//            UILabel * KLAV = self.KLabArr[i];
//            if (rightsArr.count>i) {
//                NSDictionary * RDic = rightsArr[i];
//                IMV.image = [UIImage imageNamed:[NSString stringWithFormat:@"%@",RDic[@"icon"]]];
//                BLAV.text = [NSString stringWithFormat:@"%@",RDic[@"name"]];
//                KLAV.text = [NSString stringWithFormat:@"%@",RDic[@"subtitle"]];
//
//                num = num + [RDic[@"iseffect"] intValue];
//            }
//        }
//        self.QYNumLab.text = [NSString stringWithFormat:@"%d/%lu",num,(unsigned long)rightsArr.count];
//    }
}

/*
 此方法用于定制标准carousel的参数类型。
 通过实现这种方法，您可以调整选项，
 例如圆形转盘中显示的项目数量或封面流转盘中的倾斜量，以及转盘是否换行，以及是否应在最终淡出等。
 对于任何选项，您对调整不感满意，只需返回默认值即可。
 这些选项的含义列在下面的iCarouselOption值下。
 在Options Demo中查看该方法的高级用法。
 */
- (CGFloat)carousel:(iCarousel *)carousel valueForOption:(iCarouselOption)option withDefault:(CGFloat)value;{
    switch (option)
        {
            case iCarouselOptionVisibleItems:
            {
                return self.EffectDataArr.count;
            }
            case iCarouselOptionTilt:
            {
                return 0.5;
            }
            case iCarouselOptionSpacing:
            {
                return 1.0;
            }
//            //循环滑动效果
            case iCarouselOptionWrap:
            {
                return YES;
            }
            default:
                break;
        }
    return value;
}

/*
 返回carousel中每个项目的宽度 - 即每个项目视图的间距。
 如果方法未实现，
 则默认为由轮播返回的第一个项目视图的宽度：
 viewForItemAtIndex：reusingView：的dataSource方法。
 如果从carousel返回的视图：viewForItemAtIndex：reusingView：不正确
 （例如，如果视图的大小不同，或者在其背景图像中包含影响其影子的阴影或外部辉光，
 则此方法仅应用于裁剪或填充项目视图 size）
 - 如果你只想放大视图，那么最好使用iCarouselOptionSpacing值。
 */
- (CGFloat)carouselItemWidth:(iCarousel *)carousel{
    return LL_Scale375Width(74);
}

#pragma mark - LazyLoad
-(iCarousel *)filmCarousel{
    if (_filmCarousel == nil) {
        _filmCarousel = [[iCarousel alloc] initWithFrame:CGRectMake(18, 55+2, LL_ScreenWidth-36, LL_Scale375Width(99))];
        _filmCarousel.delegate = self;
        _filmCarousel.dataSource = self;
        _filmCarousel.backgroundColor = [UIColor clearColor];
        _filmCarousel.bounces = NO;
        _filmCarousel.pagingEnabled = YES;
        _filmCarousel.type = iCarouselTypeCoverFlow;
        _filmCarousel.layer.masksToBounds = YES;
    }
    return _filmCarousel;
}


@end
