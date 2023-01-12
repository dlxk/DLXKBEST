//
//  HomeNewScrollClassTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/12/7.
//

#import "HomeNewScrollClassTableViewCell.h"

#import "HomeNewBookItemCollectionViewCell.h"

@interface HomeNewScrollClassTableViewCell()<UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,UIScrollViewDelegate>

@property (nonatomic, assign) CGSize style1ItemSize;
@property (nonatomic, assign) CGSize style2ItemSize;

@property (nonatomic,strong) UIButton * statusBtn;
@property (nonatomic,strong) UIButton * XYBtn;
@property (nonatomic,strong) UIButton * GYBtn;
@property (nonatomic,strong) UIButton * DMBtn;
@property (nonatomic,strong) UIButton * TJBBtn;

@property (nonatomic,strong) UIView * RedLineView;

@property (nonatomic, strong) UIScrollView * headTagTitleScrollV;
@property (nonatomic, strong) UICollectionView *FcollectionView;
@property (nonatomic, strong) UICollectionView *ScollectionView;
@property (nonatomic, strong) UICollectionView *TcollectionView;

@end

@implementation HomeNewScrollClassTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        self.XYBtn = [[UIButton alloc]init];
        [self.contentView addSubview:self.XYBtn];
        self.GYBtn = [[UIButton alloc]init];
        [self.contentView addSubview:self.GYBtn];
        self.DMBtn = [[UIButton alloc]init];
        [self.contentView addSubview:self.DMBtn];
        
        _XYBtn.frame = CGRectMake(18, 2, 48, 25);
        _GYBtn.frame = CGRectMake(88, 2, 48, 25);
        _DMBtn.frame = CGRectMake(158, 2, 60, 25);
        
        _XYBtn.backgroundColor = HexStringColor(@"#F5F5F5");
        _GYBtn.backgroundColor = HexStringColor(@"#F5F5F5");
        _DMBtn.backgroundColor = HexStringColor(@"#F5F5F5");
        
        [_XYBtn setTitle:Localized(@"现言", nil) forState:UIControlStateNormal];
        [_GYBtn setTitle:Localized(@"古言", nil) forState:UIControlStateNormal];
        [_DMBtn setTitle:Localized(@"轻小说", nil) forState:UIControlStateNormal];
        
        [_XYBtn setTitleColor:HexStringColor(@"#A3A3A3") forState:UIControlStateNormal];
        [_XYBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        [_GYBtn setTitleColor:HexStringColor(@"#A3A3A3") forState:UIControlStateNormal];
        [_GYBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        [_DMBtn setTitleColor:HexStringColor(@"#A3A3A3") forState:UIControlStateNormal];
        [_DMBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        
        [_XYBtn setBackgroundImage:[HexStringColor(@"#F5F5F5") createImage] forState:UIControlStateNormal];
        [_XYBtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFCB185),UIColorFromRGB(0xFF7469),UIColorFromRGB(0xF95252)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(48, 25)] forState:UIControlStateSelected];
        [_GYBtn setBackgroundImage:[HexStringColor(@"#F5F5F5") createImage] forState:UIControlStateNormal];
        [_GYBtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFCB185),UIColorFromRGB(0xFF7469),UIColorFromRGB(0xF95252)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(48, 25)] forState:UIControlStateSelected];
        [_DMBtn setBackgroundImage:[HexStringColor(@"#F5F5F5") createImage] forState:UIControlStateNormal];
        [_DMBtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFCB185),UIColorFromRGB(0xFF7469),UIColorFromRGB(0xF95252)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(60, 25)] forState:UIControlStateSelected];

        _XYBtn.selected = YES;
        _GYBtn.selected = NO;
        _DMBtn.selected = NO;
        
        _XYBtn.titleLabel.font = kFont(13);
        _GYBtn.titleLabel.font = kFont(13);
        _DMBtn.titleLabel.font = kFont(13);
        
        _XYBtn.layer.cornerRadius = 12.5;
        _XYBtn.layer.masksToBounds = YES;
        _GYBtn.layer.cornerRadius = 12.5;
        _GYBtn.layer.masksToBounds = YES;
        _DMBtn.layer.cornerRadius = 12.5;
        _DMBtn.layer.masksToBounds = YES;
        
        [_XYBtn addTarget:self action:@selector(ClickXY) forControlEvents:UIControlEventTouchUpInside];
        [_GYBtn addTarget:self action:@selector(ClickGY) forControlEvents:UIControlEventTouchUpInside];
        [_DMBtn addTarget:self action:@selector(ClickDM) forControlEvents:UIControlEventTouchUpInside];
        
//        self.RedLineView = [[UIView alloc]init];
//        self.RedLineView.backgroundColor = [UIColor colorWithRed:255/255.0 green:116/255.0 blue:105/255.0 alpha:1.0];
//        self.RedLineView.layer.cornerRadius = 2;
//        [self.contentView addSubview:self.RedLineView];
//
//        [self.RedLineView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.top.equalTo(_XYBtn.mas_bottom).offset(4);
//            make.centerX.equalTo(_XYBtn);
//            make.width.equalTo(24);
//            make.height.equalTo(3);
//        }];
        
        _headTagTitleScrollV = [[UIScrollView alloc]init];
        _headTagTitleScrollV.backgroundColor = [UIColor whiteColor];
        _headTagTitleScrollV.contentSize = CGSizeMake(LL_ScreenWidth*3, 312);
        _headTagTitleScrollV.contentOffset = CGPointMake(0, 0);
        _headTagTitleScrollV.frame = CGRectMake(0, 64, LL_ScreenWidth, 312);
        self.headTagTitleScrollV.bounces = NO;
        self.headTagTitleScrollV.pagingEnabled = YES;
        _headTagTitleScrollV.delegate = self;
        [self.contentView addSubview:_headTagTitleScrollV];
        
        _style1ItemSize = CGSizeMake(LL_ScreenWidth/2.0, 63+12);
        CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
        CGFloat height = floor((width-17) * 96.0/72.0 + 75);
        _style2ItemSize = CGSizeMake(width, height);
        
        [self.headTagTitleScrollV addSubview:self.FcollectionView];
        self.FcollectionView.frame = CGRectMake(0, 0, screenWidth, 312);
        [self.headTagTitleScrollV addSubview:self.ScollectionView];
        self.ScollectionView.frame = CGRectMake(LL_ScreenWidth, 0, screenWidth, 312);
        [self.headTagTitleScrollV addSubview:self.TcollectionView];
        self.TcollectionView.frame = CGRectMake(LL_ScreenWidth*2, 0, screenWidth, 312);
    }
    return self;
    
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView == self.headTagTitleScrollV) {
        CGFloat offSetW = scrollView.contentOffset.x;
        if (offSetW == 0) {
            [self ClickXY];
        }else if (offSetW == LL_ScreenWidth) {
            [self ClickGY];
        }else if (offSetW == LL_ScreenWidth*2) {
            [self ClickDM];
        }
    }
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
    
    CGFloat offSetW = self.headTagTitleScrollV.contentOffset.x;
    if (offSetW == 0) {
        [self ClickXY];
    }else if (offSetW == LL_ScreenWidth) {
        [self ClickGY];
    }else if (offSetW == LL_ScreenWidth*2) {
        [self ClickDM];
    }
    
}

- (void)setXYArray:(NSArray *)XYArray{
    _XYArray = XYArray;
    _headTagTitleScrollV.contentOffset = CGPointMake(0, 0);
    [_FcollectionView reloadData];
}

- (void)ClickXY{
    _XYBtn.selected = YES;
    _GYBtn.selected = NO;
    _DMBtn.selected = NO;
    _headTagTitleScrollV.contentOffset = CGPointMake(0, 0);
    [self.FcollectionView reloadData];
}

- (void)ClickGY{
    _XYBtn.selected = NO;
    _GYBtn.selected = YES;
    _DMBtn.selected = NO;
    _headTagTitleScrollV.contentOffset = CGPointMake(LL_ScreenWidth, 0);
    [self.ScollectionView reloadData];
}

- (void)ClickDM{
    _XYBtn.selected = NO;
    _GYBtn.selected = NO;
    _DMBtn.selected = YES;
    _headTagTitleScrollV.contentOffset = CGPointMake(LL_ScreenWidth*2, 0);
    [self.TcollectionView reloadData];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    // Configure the view for the selected state
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (collectionView == _FcollectionView) {
        return _XYArray.count;
    }else if (collectionView == _ScollectionView) {
        return _GYArray.count;
    }else {
        return _DMArray.count;
    }
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
//    HomeNewBookItemCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([HomeNewBookItemCollectionViewCell class]) forIndexPath:indexPath];
    
    HomeNewBookItemCollectionViewCell *cell = (HomeNewBookItemCollectionViewCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"cellId" forIndexPath:indexPath];
    
    
    if (collectionView == _FcollectionView) {
        cell.model = _XYArray[indexPath.row];
    }else if (collectionView == _ScollectionView) {
        cell.model = _GYArray[indexPath.row];
    }else {
        cell.model = _DMArray[indexPath.row];
    }
    
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {

    return _style1ItemSize;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
    return 4;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
    return 0;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 0, 0, 0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (collectionView == _FcollectionView) {
        BookModel *model = _XYArray[indexPath.row];
        [self.viewController goToBookDetailsWithID:model._id WithLastVCName:@"HomeNewScrollClassTableViewCell" WithBookType:model.zt];
    }else if (collectionView == _ScollectionView) {
        BookModel *model = _GYArray[indexPath.row];
        [self.viewController goToBookDetailsWithID:model._id WithLastVCName:@"HomeNewScrollClassTableViewCell" WithBookType:model.zt];
    }else {
        BookModel *model = _DMArray[indexPath.row];
        [self.viewController goToBookDetailsWithID:model._id WithLastVCName:@"HomeNewScrollClassTableViewCell" WithBookType:model.zt];
    }
}

- (UICollectionView *)FcollectionView {
    if (!_FcollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _FcollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, screenWidth, screenHeight - LL_StatusBarAndNavigationBarHeight - kTabBarHeight) collectionViewLayout:layout];
        _FcollectionView.showsHorizontalScrollIndicator = NO;
        _FcollectionView.showsVerticalScrollIndicator = NO;
        _FcollectionView.backgroundColor = [UIColor whiteColor];
        [self.FcollectionView registerClass:[HomeNewBookItemCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
        _FcollectionView.dataSource = self;
        _FcollectionView.delegate = self;
    }
    return _FcollectionView;
}

- (UICollectionView *)ScollectionView {
    if (!_ScollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _ScollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, 154) collectionViewLayout:layout];
        _ScollectionView.showsHorizontalScrollIndicator = NO;
        _ScollectionView.showsVerticalScrollIndicator = NO;
        _ScollectionView.backgroundColor = [UIColor whiteColor];
        [_ScollectionView registerClass:[HomeNewBookItemCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
        _ScollectionView.dataSource = self;
        _ScollectionView.delegate = self;
    }
    return _ScollectionView;
}

- (UICollectionView *)TcollectionView {
    if (!_TcollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _TcollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, 154) collectionViewLayout:layout];
        _TcollectionView.showsHorizontalScrollIndicator = NO;
        _TcollectionView.showsVerticalScrollIndicator = NO;
        _TcollectionView.backgroundColor = [UIColor whiteColor];
        [_TcollectionView registerClass:[HomeNewBookItemCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
        _TcollectionView.dataSource = self;
        _TcollectionView.delegate = self;
    }
    return _TcollectionView;
}
@end
