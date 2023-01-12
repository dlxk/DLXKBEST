//
//  ZYHReadChooseFontView.m
//  DLXK
//
//  Created by dlxk on 2021/7/26.
//

#import "ZYHReadChooseFontView.h"

#import "TicketsListModel.h"
@interface ZYHReadChooseFontView ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) UIButton *CloseBtn;
@property (nonatomic, strong) UIView *FontBgView;

@property (nonatomic, strong) UILabel *HeadFontLab;


@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *list;
@end
@implementation ZYHReadChooseFontView

- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI{
    _list = [NSMutableArray arrayWithCapacity:0];
    
    FontModel *defaultModel = [FontModel new];
    defaultModel.name = NSLocalizedStringForKey(@"fontDefaultTitle", nil);
    defaultModel.fontName = @"";
    [_list addObject:defaultModel];
    
    self.backgroundColor = [UIColor clearColor];
    
    self.CloseBtn = [[UIButton alloc]init];
    self.CloseBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, self.ZH_size.height-440-LL_TabbarSafeBottomMargin);
    [self.CloseBtn addTarget:self action:@selector(ClickLBackBtn) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.CloseBtn];
    
    self.FontBgView = [[UIView alloc]init];
    self.FontBgView.frame = CGRectMake(0, self.ZH_size.height-440-LL_TabbarSafeBottomMargin, LL_ScreenWidth, 440+LL_TabbarSafeBottomMargin);
    [self addSubview:self.FontBgView];
    
    UIButton * LBackBtn = [[UIButton alloc]init];
    LBackBtn.frame = CGRectMake(1, 0, 54, 54);
    [LBackBtn setImage:[UIImage imageNamed:@"ReadFont_icon_LBack"] forState:UIControlStateNormal];
    [LBackBtn addTarget:self action:@selector(ClickLBackBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.FontBgView addSubview:LBackBtn];
    
    _HeadFontLab = [[UILabel alloc]initWithFrame:CGRectMake(0, 16, LL_ScreenWidth, 22)];
    _HeadFontLab.font = BoldFont(16);
    _HeadFontLab.textAlignment = 1;
    _HeadFontLab.text = Localized(@"fontTitle", nil);
    [self.FontBgView addSubview:_HeadFontLab];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 54, LL_ScreenWidth, 385) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.FontBgView addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.FontBgView.backgroundColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        self.FontBgView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
        self.FontBgView.layer.shadowOffset = CGSizeMake(0,-3);
        self.FontBgView.layer.shadowRadius = 6;
        self.FontBgView.layer.shadowOpacity = 1;
        
        self.MainTableView.backgroundColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        _HeadFontLab.textColor = HexStringColor(@"#9C9C9C");
    }else{
        [self.FontBgView setBackgroundColor:[UIColor whiteColor]];
        self.FontBgView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
        self.FontBgView.layer.shadowOffset = CGSizeMake(0,-3);
        self.FontBgView.layer.shadowRadius = 6;
        self.FontBgView.layer.shadowOpacity = 1;
        
        self.MainTableView.backgroundColor = [UIColor whiteColor];
        _HeadFontLab.textColor = HexStringColor(@"#222222");
    }
    [self GetData];
}

- (void)updateColor{
    [self.MainTableView removeFromSuperview];
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 54, LL_ScreenWidth, 385) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.FontBgView addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.FontBgView.backgroundColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        self.FontBgView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
        self.FontBgView.layer.shadowOffset = CGSizeMake(0,-3);
        self.FontBgView.layer.shadowRadius = 6;
        self.FontBgView.layer.shadowOpacity = 1;
        
        self.MainTableView.backgroundColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        _HeadFontLab.textColor = HexStringColor(@"#9C9C9C");
    }else{
        [self.FontBgView setBackgroundColor:[UIColor whiteColor]];
        self.FontBgView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
        self.FontBgView.layer.shadowOffset = CGSizeMake(0,-3);
        self.FontBgView.layer.shadowRadius = 6;
        self.FontBgView.layer.shadowOpacity = 1;
        
        self.MainTableView.backgroundColor = [UIColor whiteColor];
        _HeadFontLab.textColor = HexStringColor(@"#222222");
    }
    
    [self GetData];
}

-(void)GetData{
    [HttpTools getFontListSuccess:^(id  _Nonnull json) {
        FontListModel *model = json;
        if (model) {
            self.list = [[NSMutableArray alloc]init];
            [self.list addObjectsFromArray:model.font];
            [self.MainTableView reloadData];
            
            long hig = self.list.count * 55;
            self.CloseBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, self.ZH_size.height-hig-LL_TabbarSafeBottomMargin-55);
            self.FontBgView.frame = CGRectMake(0, self.ZH_size.height-hig-LL_TabbarSafeBottomMargin-55, LL_ScreenWidth, hig+LL_TabbarSafeBottomMargin+55);
            self.MainTableView.frame = CGRectMake(0, 54, LL_ScreenWidth, hig);
        }
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

#pragma mark - Table view data source
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 55;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _list.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"reuseIdentifier"];
    
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"reuseIdentifier"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;

        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(0, 0, 54, 27);
        btn.layer.cornerRadius = 13.5;
        btn.layer.masksToBounds = YES;
        [btn.titleLabel setFont: kFont(12)];
        [btn setTitle:NSLocalizedStringForKey(@"downloadTitle", nil) forState:0];
        [btn setTitle:@" " forState:UIControlStateSelected];
        [btn setImage:[UIImage imageNamed:@"gzsz_icon_xz"] forState:UIControlStateSelected];
        btn.layer.borderWidth = 1;
        cell.accessoryView = btn;
        [btn addTarget:self action:@selector(downloadBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        
        CALayer *line = [[CALayer alloc] init];
        line.frame = CGRectMake(0, 0, screenWidth, 1);
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            cell.backgroundColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
            line.backgroundColor =HexStringColor(@"#3C3C3C").CGColor;
        }else{
            cell.backgroundColor = [UIColor whiteColor];
            line.backgroundColor =HexStringColor(@"#F7F7F7").CGColor;
        }
        [cell.contentView.layer addSublayer:line];
    }
    UIButton *rightBtn = (UIButton *)cell.accessoryView;
    rightBtn.tag = indexPath.row;
    FontModel *model = _list[indexPath.row];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        cell.backgroundColor = [UIColor colorWithRed:34/255.0 green:34/255.0 blue:34/255.0 alpha:1.0];
        [rightBtn setTitleColor:UIColorFromRGB(0x9C9C9C) forState:0];
        rightBtn.layer.borderColor = UIColorFromRGB(0x6C6C6C).CGColor;
    }else{
        cell.backgroundColor = [UIColor whiteColor];
        [rightBtn setTitleColor:UIColorFromRGB(0x222222) forState:0];
        rightBtn.layer.borderColor = UIColorFromRGB(0x6C6C6C).CGColor;
    }

    if (indexPath.row == 0) {
        
        if ([ZYHReadConfigManager sharedInstance].fontName == nil ||
            [ZYHReadConfigManager sharedInstance].fontName.length <= 0)
        {
            //选中了默认
            [rightBtn setHidden:NO];
            [rightBtn setSelected:YES];
            rightBtn.layer.borderColor = UIColor.clearColor.CGColor;
            rightBtn.layer.borderWidth = 0;
        }else{
            [rightBtn setHidden:YES];
        }
        
    }else{
        if ([HttpTools isFontDownloaded:model.fontName]) {//下载了
            [rightBtn setHidden:YES];
            
            if ([[ZYHReadConfigManager sharedInstance].fontName isEqualToString:model.fontName]) {//选中了
                [rightBtn setHidden:NO];
                [rightBtn setSelected:YES];
                rightBtn.layer.borderColor = UIColor.clearColor.CGColor;
                rightBtn.layer.borderWidth = 0;
            }else{
                [rightBtn setHidden:YES];
            }
        }else{
            [rightBtn setHidden:NO];
            [rightBtn setSelected:NO];
            
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                rightBtn.layer.borderColor = UIColorFromRGB(0x6C6C6C).CGColor;
            }else{
                rightBtn.layer.borderColor = UIColorFromRGB(0x222222).CGColor;
            }
            rightBtn.layer.borderWidth = 1;
        }
    }
    
    // Configure the cell...
    cell.textLabel.text = model.name;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        cell.textLabel.textColor = UIColorFromRGB(0x9C9C9C);
    }else{
        cell.textLabel.textColor = UIColorFromRGB(0x212121);
    }
    
    cell.textLabel.font = kFont(16);

    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    FontModel *model = _list[indexPath.row];
    
    if (indexPath.row == 0) {
        [ZYHReadConfigManager sharedInstance].fontName = model.fontName;
        [ZYHReadConfigManager sharedInstance].LookfontName = model.name;
        [[NSNotificationCenter defaultCenter] postNotificationName:@"ChangeFontName" object:nil];
    }else{
        if ([HttpTools isFontDownloaded:model.fontName]) {//下载了
            [ZYHReadConfigManager sharedInstance].fontName = model.fontName;
            [ZYHReadConfigManager sharedInstance].LookfontName = model.name;
            [[NSNotificationCenter defaultCenter] postNotificationName:@"ChangeFontName" object:nil];
        }else{
        }
    }
    
    [tableView reloadData];

}

-(void)downloadBtnClick:(UIButton *)sender{
    if (sender.tag == 0) {
        return;
    }
    FontModel *model = _list[sender.tag];
    [MBProgressHUD an_showIndicatorAndMessageNoHidden:@"下载中" andtoView:self];
    [HttpTools downloadFontToPathWithUrl:model.downurl withFontName:model.fontName Success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self];

        [self.MainTableView reloadData];
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self];
        [MBProgressHUD an_showMessage:@"download failed" toView:nil];
    }];
}



- (void)ClickLBackBtn{
    [self removeFromSuperview];
}

@end
