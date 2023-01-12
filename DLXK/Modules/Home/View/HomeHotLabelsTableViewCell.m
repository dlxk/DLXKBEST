//
//  HomeHotLabelsTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/1.
//

#import "HomeHotLabelsTableViewCell.h"
#import "HomeBookCollectionViewCell.h"

@interface HomeHotLabelsTableViewCell()<UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout>

@property (nonatomic, assign) CGSize style1ItemSize;
@property (nonatomic, assign) CGSize style2ItemSize;

@property (nonatomic, strong) UIScrollView * headTagTitleScrollV;
@property (nonatomic, assign) long Titlenum;

@property (nonatomic, strong) NSMutableArray *HotShowArray;
@end

@implementation HomeHotLabelsTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
    [_collectionView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeBookCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([HomeBookCollectionViewCell class])];
    self.HotShowArray = [[NSMutableArray alloc]init];
    _style1ItemSize = CGSizeMake(100, 162);
    
    CGFloat width = floor((screenWidth - 18 - 1) / 4.0);
    CGFloat height = floor((width-17) * 96.0/72.0 + 75);
    _style2ItemSize = CGSizeMake(width, height);
    
    _headTagTitleScrollV = [[UIScrollView alloc]init];
    _headTagTitleScrollV.backgroundColor = [UIColor whiteColor];
    _headTagTitleScrollV.contentSize = CGSizeMake(LL_ScreenWidth, 26);
    _headTagTitleScrollV.contentOffset = CGPointMake(0, 0);
    _headTagTitleScrollV.frame = CGRectMake(0, 2, LL_ScreenWidth, 26);
    [self addSubview:_headTagTitleScrollV];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.collectionView.backgroundColor = HexStringColor(@"#1F1F1F");
        _headTagTitleScrollV.backgroundColor = HexStringColor(@"#1F1F1F");
    }else{
        self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
        self.collectionView.backgroundColor = HexStringColor(@"#FFFFFF");
        _headTagTitleScrollV.backgroundColor = [UIColor whiteColor];
    }
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setDataArray:(NSArray *)dataArray {
    _dataArray = dataArray;
    
    for (UIView *view in self.headTagTitleScrollV.subviews) {
        [view removeFromSuperview];
    }
    
    self.Titlenum = 0;
    double Typewidth = 18;
    for (int i = 0; i<dataArray.count; i++) {
        NSDictionary * goodsdic = dataArray[i];
        UIButton *titlebtn = [[UIButton alloc]init];
        [titlebtn setTitle:[NSString stringWithFormat:@"%@",goodsdic[@"name"]] forState:UIControlStateNormal];
        CGRect TypeBtnDrect = [[NSString stringWithFormat:@"%@",goodsdic[@"name"]] boundingRectWithSize:CGSizeMake(MAXFLOAT, 45) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(14)} context:nil];
        titlebtn.frame = CGRectMake(Typewidth , 0, TypeBtnDrect.size.width + 24, 26);
        titlebtn.layer.cornerRadius = 12.5;
        titlebtn.layer.masksToBounds = YES;
        Typewidth = Typewidth + TypeBtnDrect.size.width + 24 + 22;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            if (i==0) {
                [titlebtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
                [titlebtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFCB185),UIColorFromRGB(0xFF7469),UIColorFromRGB(0xF95252)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(TypeBtnDrect.size.width + 24, 26)] forState:UIControlStateNormal];
                BookListModel *model = [BookListModel mj_objectWithKeyValues:goodsdic];
                self.HotShowArray = [[NSMutableArray alloc]initWithArray:model.books];
                [_collectionView reloadData];
            }else{
                [titlebtn setTitleColor:[UIColor colorWithHexString:@"7F7F7F"] forState:UIControlStateNormal];
                [titlebtn setBackgroundImage:[UIColorFromRGB(0x2C2C2C) createImage] forState:UIControlStateNormal];
            }
        }else{
            if (i==0) {
                [titlebtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
                [titlebtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFCB185),UIColorFromRGB(0xFF7469),UIColorFromRGB(0xF95252)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(TypeBtnDrect.size.width + 24, 26)] forState:UIControlStateNormal];
                BookListModel *model = [BookListModel mj_objectWithKeyValues:goodsdic];
                self.HotShowArray = [[NSMutableArray alloc]initWithArray:model.books];
                [_collectionView reloadData];
            }else{
                [titlebtn setTitleColor:[UIColor colorWithHexString:@"A3A3A3"] forState:UIControlStateNormal];
                [titlebtn setBackgroundImage:[UIColorFromRGB(0xF5F5F5) createImage] forState:UIControlStateNormal];
            }
        }
        
        titlebtn.titleLabel.font = kFont(14);
        titlebtn.tag = 100000000+i;
        [titlebtn addTarget:self action:@selector(change:) forControlEvents:(UIControlEventTouchUpInside)];
        [self.headTagTitleScrollV addSubview:titlebtn];
        //横竖两种滚轮都不显示
        self.headTagTitleScrollV.showsVerticalScrollIndicator = NO;
        self.headTagTitleScrollV.showsHorizontalScrollIndicator = NO;
    }
    self.headTagTitleScrollV.contentSize = CGSizeMake(Typewidth+10, 26);
    
}

- (void) change:(UIButton*)btn{
    if (self.Titlenum == btn.tag-100000000) {
        
    }else{
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            UIButton *find_btn = (UIButton *)[self.headTagTitleScrollV viewWithTag:100000000+self.Titlenum];
            [find_btn setTitleColor:[UIColor colorWithHexString:@"7F7F7F"] forState:UIControlStateNormal];
            [find_btn setBackgroundImage:[UIColorFromRGB(0x2C2C2C) createImage] forState:UIControlStateNormal];
            self.Titlenum = btn.tag-100000000;
            [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            [btn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFF948B),UIColorFromRGB(0xFF7469),UIColorFromRGB(0xFF7469)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(btn.ZH_size.width, 26)] forState:UIControlStateNormal];
        }else{
            UIButton *find_btn = (UIButton *)[self.headTagTitleScrollV viewWithTag:100000000+self.Titlenum];
            [find_btn setTitleColor:[UIColor colorWithHexString:@"9C9C9C"] forState:UIControlStateNormal];
            [find_btn setBackgroundImage:[UIColorFromRGB(0xF7F7F7) createImage] forState:UIControlStateNormal];
            self.Titlenum = btn.tag-100000000;
            [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            [btn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFF948B),UIColorFromRGB(0xFF7469),UIColorFromRGB(0xFF7469)] gradientType:GradientTypeLeftToRight imgSize:CGSizeMake(btn.ZH_size.width, 26)] forState:UIControlStateNormal];
        }
        
        
        if (self.headTagTitleScrollV.contentSize.width>LL_ScreenWidth) {
            int X = self.headTagTitleScrollV.contentSize.width-LL_ScreenWidth;
            
            self.headTagTitleScrollV.contentOffset = CGPointMake(X/5.0*self.Titlenum, 0);
        }
        NSDictionary * goodsdic = self.dataArray[self.Titlenum];
        BookListModel *model = [BookListModel mj_objectWithKeyValues:goodsdic];
        self.HotShowArray = [[NSMutableArray alloc]initWithArray:model.books];
        [_collectionView reloadData];
    }
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.HotShowArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    HomeBookCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([HomeBookCollectionViewCell class]) forIndexPath:indexPath];
    cell.model = self.HotShowArray[indexPath.row];

    
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    if (_layout.scrollDirection == UICollectionViewScrollDirectionHorizontal) {
        return _style1ItemSize;
    }
    
    return _style2ItemSize;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
    if (_layout.scrollDirection == UICollectionViewScrollDirectionHorizontal) {
        return 16;
    }
    return 0;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
    return 0;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 0, 0, 0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    BookModel *model = self.HotShowArray[indexPath.row];
    [self.viewController goToBookDetailsWithID:model._id WithLastVCName:@"HomeHotLabelsTableViewCell" WithBookType:model.zt];
}

@end
