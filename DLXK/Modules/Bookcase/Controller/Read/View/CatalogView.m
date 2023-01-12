//
//  CatalogView.m
//  DuLeXingKong
//
//  Created by 陈坤 on 2020/3/3.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import "CatalogView.h"
#import "CatalogTableViewCell.h"
@implementation CatalogView

- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self != nil) {
        _isDaoXu = NO;
        _chapter = 0;
        [self setupUI];
    }
    return self;
}

- (void)setupUI{
    
    line2 = [CALayer new];
    line2.frame = CGRectMake(0, 0, screenWidth * 0.8, 112 + StatusBarHeight);
    [self.layer addSublayer:line2];
    
    [self addSubview:self.bookNameLabel];

    label = [[UILabel alloc] init];
    label.font = BoldFont(18);
    label.frame = CGRectMake(18, 64 + StatusBarHeight, 60, 25);
    label.text = Localized(@"catalogsTitle", nil);
    [self addSubview:label];

    [self addSubview:self.catalogCountLabel];
    
//    line1 = [CALayer new];
//    line1.frame = CGRectMake(0, 56 + StatusBarHeight, screenWidth * 0.8, 1);
//    [self.layer addSublayer:line1];
    
    line3 = [CALayer new];
    line3.frame = CGRectMake(0, 101 + StatusBarHeight, screenWidth * 0.8, 1);
    [self.layer addSublayer:line3];
    
    _ZXDXImgView = [[UIImageView alloc]init];
    _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX"];
    _ZXDXImgView.frame = CGRectMake(screenWidth * 0.8-36, 68 + StatusBarHeight, 18, 18);
    [self addSubview:_ZXDXImgView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX_Dark"];
    }
    _ZXLab = [[UILabel alloc] init];
    _ZXLab.font = kFont(14);
    _ZXLab.textColor = HexStringColor(@"#333333");
    _ZXLab.frame = CGRectMake(screenWidth * 0.8-138, 67 + StatusBarHeight, 100, 20);
    _ZXLab.textAlignment = 2;
    _ZXLab.text = Localized(@"MLdaoxuTitle", nil);
    [self addSubview:_ZXLab];
    
    [self addSubview:self.paixunBtn];

    _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 102 + StatusBarHeight, screenWidth * 0.8, screenHeight - 102 - StatusBarHeight)];
    _tableView.delegate = self;
    _tableView.dataSource = self;
    self.tableView.tableFooterView = [UIView new];
    if (@available(iOS 15.0, *)) {
        _tableView.sectionHeaderTopPadding = 0;
    }
    [self updateColor];
    [self addSubview:_tableView];
    
//    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(changeTheme:) name:LSYThemeNotification object:nil];

}

-(void)updateColor{
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        line2.backgroundColor = UIColorFromRGB(0x303030).CGColor;
//        line1.backgroundColor = UIColorFromRGB(0x222222).CGColor;
        line3.backgroundColor = UIColorFromRGB(0x303030).CGColor;
        self.tableView.backgroundColor = UIColorFromRGB(0x303030);
        
        label.textColor = UIColorFromRGB(0xFFFFFF);
        _bookNameLabel.textColor = UIColorFromRGB(0xFFFFFF);
        _ZXLab.textColor = HexStringColor(@"#FFFFFF");
        _catalogCountLabel.textColor = HexStringColor(@"#6B6B6B");
        
        _tableView.separatorColor = UIColorFromRGB(0x303030);
        self.backgroundColor = [UIColor clearColor];
    }else{
        line2.backgroundColor = UIColor.whiteColor.CGColor;
//        line1.backgroundColor = UIColorFromRGB(0xF5F5F5).CGColor;
        line3.backgroundColor = UIColorFromRGB(0xF5F5F5).CGColor;
        self.tableView.backgroundColor = UIColor.whiteColor;
        
        _bookNameLabel.textColor = UIColorFromRGB(0x333333);
        label.textColor = HexStringColor(@"#333333");
        _ZXLab.textColor = HexStringColor(@"#333333");
        _catalogCountLabel.textColor = HexStringColor(@"#A3A3A3");
        
        _tableView.separatorColor = UIColorFromRGB(0xf5f5f5);
    }
    [self.tableView reloadData];
}

-(void)changeTheme:(NSNotification *)no
{
//    [ZYHReadConfigManager sharedInstance].theme = no.object;
    [self updateColor];
    [self.tableView reloadData];

}

-(void)setList:(NSArray *)list{
    [self updateColor];
    _list = list;
    [_tableView reloadData];
}

#pragma mark - Table view data source

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 63;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _list.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    CatalogTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"TextSon"];
    if (cell==nil) {
        cell=[[CatalogTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"TextSon"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.backgroundColor = tableView.backgroundColor;
    
    BookChapterDetailsModel *model = nil;
    if (_isDaoXu) {
        model = _list[_list.count - indexPath.row - 1];
        cell.BookID = _NowbookID;
        cell.model = model;
        
    }else{
        model = _list[indexPath.row];
        cell.BookID = _NowbookID;
        cell.model = model;
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (_delegate && [_delegate respondsToSelector:@selector(ZYHCatalogmenuViewJumpChapter:page:)]) {
        if (_isDaoXu) {
            [_delegate ZYHCatalogmenuViewJumpChapter:(_list.count - indexPath.row - 1) page:0];
            [_delegate hiddenCatalog];
        }else{
            [_delegate ZYHCatalogmenuViewJumpChapter:(indexPath.row) page:0];
            [_delegate hiddenCatalog];
        }
    }
}

- (UILabel *)bookNameLabel {
    if (!_bookNameLabel) {
        _bookNameLabel = [[UILabel alloc] init];
        _bookNameLabel.font = BoldFont(20);
        _bookNameLabel.textColor = UIColorFromRGB(0x333333);
        _bookNameLabel.frame = CGRectMake(18, StatusBarHeight+8, screenWidth * 0.8 - 36, 28);
    }
    return _bookNameLabel;
}

- (UILabel *)catalogCountLabel {
    if (!_catalogCountLabel) {
        _catalogCountLabel = [[UILabel alloc] init];
        _catalogCountLabel.font = kFont(14);
        _catalogCountLabel.textColor = HexStringColor(@"#A3A3A3");
        _catalogCountLabel.frame = CGRectMake(62, 64 + StatusBarHeight, screenWidth * 0.8 - 62 - 70, 25);
    }
    return _catalogCountLabel;
}

- (UIButton *)paixunBtn{
    if (!_paixunBtn) {
        _paixunBtn = [UIButton buttonWithType:UIButtonTypeCustom];

        _paixunBtn.frame = CGRectMake(screenWidth * 0.8 - 76, 57 + StatusBarHeight, 76, 40);
//        [_paixunBtn setImage:[UIImage imageNamed:@"zwy_icon_dx"] forState:0];
//        [_paixunBtn setTitle:@"排序" forState:0];
//        [_paixunBtn setTitleColor:UIColorFromRGB(0x5194EF) forState:0];
//        _paixunBtn.titleLabel.font = kFont(14);

        [_paixunBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _paixunBtn;
}

- (void)btnClick:(UIButton *)sender{
    _isDaoXu = !_isDaoXu;
    if (!_isDaoXu) {
        _ZXLab.text = Localized(@"MLdaoxuTitle", nil);
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX"];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_DX_Dark"];
        }
    } else {
        _ZXLab.text = Localized(@"MLzhengxuTitle", nil);
        _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_ZX"];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _ZXDXImgView.image = [UIImage imageNamed:@"ml_btn_ZXDX_ZX_Dark"];
        }
    }
    [_tableView reloadData];
}

@end
