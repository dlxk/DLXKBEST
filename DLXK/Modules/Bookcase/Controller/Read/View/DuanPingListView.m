//
//  DuanPingListView.m
//  DLXK
//
//  Created by dlxk on 2022/4/20.
//

#import "DuanPingListView.h"
#import "ZYHReadBookContentViewController.h"

#import "DuanPingTextTableViewCell.h"
#import "DuanPingVoiceTableViewCell.h"
#import "DuanPingSonTableViewCell.h"
@interface DuanPingListView ()<UITableViewDelegate,UITableViewDataSource,DuanPingTextCellDelegate,DuanPingVoiceCellDelegate,DuanPingSonCellDelegate,UITextViewDelegate>
@property (nonatomic, strong) UIButton *NGZBtn;
@property (nonatomic, strong) UIButton *NXXBtn;
@property (nonatomic, strong) UIView *HeadLineView;

@property (nonatomic, strong) UIView *HeadYuanWenView;
@property (nonatomic, strong) UILabel *HeadYuanWenLab;

@property (nonatomic, strong) UIScrollView *MainScrollView;

@property (nonatomic, strong) UITableView *DynamicTableView;
@property (nonatomic, strong) NSMutableArray *DynamicDataArr;
@property (nonatomic, assign) NSInteger DynamicTablePage;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIView *bottomView;

//@property (nonatomic, strong) DynamicModel *SelectModel;
@property (nonatomic, copy) NSString *ISHFHF;
@property (nonatomic, copy) NSDictionary *SelectFatherDic;
@property (nonatomic, copy) NSDictionary *SelectDic;

@property (nonatomic, strong) UIView *MessageTableHeadView;
@property (nonatomic, strong) UIView *OpenTZView;
@property (nonatomic, strong) UILabel *ZanNumLab;
@property (nonatomic, strong) UILabel *HuiFuNumLab;
@property (nonatomic, strong) UILabel *ATNumLab;

@property (nonatomic, strong) UITableView *MessageTableView;
@property (nonatomic, strong) NSMutableArray *MessageDataArr;
@property (nonatomic, assign) NSInteger MessageTablePage;

@property (nonatomic, strong) UIView *SendDuanPingView;
@property (nonatomic, strong) UITextView * DuanPingtextView;
@property (nonatomic, strong) UILabel * DuanPingPlaceholderLabel;
@end

@implementation DuanPingListView

- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self != nil) {
        [self setupUI];
        self.ISHFHF = @"";
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    }
    return self;
}

- (void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
}

- (void)setupUI{
    UIView * BgView = [[UIView alloc]init];
    BgView.frame = CGRectMake(0, 0, LL_ScreenWidth, screenHeight-143);
    [BgView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
    BgView.backgroundColor = [UIColor whiteColor];
    [self addSubview:BgView];
    
    self.NGZBtn = [[UIButton alloc]init];
    self.NGZBtn.frame = CGRectMake(LL_ScreenWidth/2.0-113, 0, 113, 50);
    self.NGZBtn.titleLabel.font = BoldFont(16);
    [self.NGZBtn addTarget:self action:@selector(ClickGZBtn) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.NGZBtn];
    self.NGZBtn.selected = YES;
    
    self.NXXBtn = [[UIButton alloc]init];
    self.NXXBtn.frame = CGRectMake(LL_ScreenWidth/2.0, 0, 113, 50);
    self.NXXBtn.titleLabel.font = kFont(16);
    [self.NXXBtn addTarget:self action:@selector(ClickXXBtn) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.NXXBtn];
    self.NXXBtn.selected = NO;
    
    [self.NGZBtn setTitle:Localized(@"评论", nil) forState:UIControlStateNormal];
    [self.NXXBtn setTitle:Localized(@"配音", nil) forState:UIControlStateNormal];
    
    UIView * line2View = [[UIView alloc]init];
    line2View.frame = CGRectMake(0, 50, LL_ScreenWidth, 1);
    [self addSubview:line2View];
    
    self.HeadLineView = [[UIView alloc]init];
    self.HeadLineView.backgroundColor = HexStringColor(@"#FF544C");
    self.HeadLineView.layer.cornerRadius = 2;
    self.HeadLineView.layer.masksToBounds = YES;
    [self addSubview:self.HeadLineView];
    self.HeadLineView.frame = CGRectMake(LL_ScreenWidth/2.0-113+42.5, 46, 28, 4);
    
    self.HeadYuanWenView = [[UIView alloc]init];
    self.HeadYuanWenView.frame =  CGRectMake(21, 75, LL_ScreenWidth-42, 67);
    [self addSubview:self.HeadYuanWenView];

    self.HeadYuanWenLab = [[UILabel alloc]init];
    self.HeadYuanWenLab.font = kFont(14);
    self.HeadYuanWenLab.numberOfLines = 0;
    [self.HeadYuanWenView addSubview:self.HeadYuanWenLab];
    
    [self.HeadYuanWenLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.HeadYuanWenView).offset(13);
        make.left.equalTo(self.HeadYuanWenView).offset(22);
        make.width.equalTo(LL_ScreenWidth-86);
        make.height.lessThanOrEqualTo(@(41));
    }];
    
    self.MainScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 152, LL_ScreenWidth, screenHeight-143-152-81)];
    self.MainScrollView.showsHorizontalScrollIndicator = NO;
    self.MainScrollView.bounces = NO;
    self.MainScrollView.pagingEnabled = YES;
    self.MainScrollView.contentSize = CGSizeMake(LL_ScreenWidth * 2, 0);
    self.MainScrollView.delegate = self;
    [self addSubview:self.MainScrollView];
    
    self.DynamicTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, screenHeight-143-152-81) style:UITableViewStylePlain];
    self.DynamicTableView.delegate = self;
    self.DynamicTableView.dataSource = self;
    self.DynamicTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    if (@available(iOS 15.0, *)) {
        _DynamicTableView.sectionHeaderTopPadding = 0;
    }
    [self.MainScrollView addSubview:self.DynamicTableView];
    _DynamicTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [self LoadMorePLList];
    }];
    
    self.MessageTableView = [[UITableView alloc]initWithFrame:CGRectMake(LL_ScreenWidth, 0, LL_ScreenWidth, screenHeight-143-152-81) style:UITableViewStylePlain];
    self.MessageTableView.delegate = self;
    self.MessageTableView.dataSource = self;
    self.MessageTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.MainScrollView addSubview:self.MessageTableView];
    if (@available(iOS 15.0, *)) {
        _MessageTableView.sectionHeaderTopPadding = 0;
    }
    
    _MessageTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [self LoadMorePYList];
    }];
    
    UIView * lineView = [[UIView alloc]init];
    lineView.frame = CGRectMake(0, screenHeight-143-81, LL_ScreenWidth, 1);
    [self addSubview:lineView];
    
    UIButton * LeftCloseBtn = [[UIButton alloc]init];
    LeftCloseBtn.frame = CGRectMake(21, screenHeight-143-80+24, 22, 22);
    [LeftCloseBtn addTarget:self action:@selector(LeftCloseClick) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:LeftCloseBtn];
    
    UIView * KFBView = [[UIView alloc]init];
    KFBView.frame = CGRectMake(59, screenHeight-143-80+19, LL_ScreenWidth-59-104, 32);
    KFBView.layer.cornerRadius = 16;
    KFBView.layer.masksToBounds = YES;
    [self addSubview:KFBView];
    
    UILabel * ZCLab = [[UILabel alloc]init];
    ZCLab.frame = CGRectMake(16, 0, LL_ScreenWidth-59-104-16, 32);
    ZCLab.text = Localized(@"发表您的看法～", nil);
    ZCLab.font = kFont(14);
    [KFBView addSubview:ZCLab];
    
    UIButton *ClickBtn = [[UIButton alloc]init];
    ClickBtn.frame = CGRectMake(59, screenHeight-143-80+19, LL_ScreenWidth-59-104, 32);
    [ClickBtn addTarget:self action:@selector(ClickPLBtn) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:ClickBtn];
    
    UIImageView * Icon2 = [[UIImageView alloc]init];
    Icon2.frame = CGRectMake(LL_ScreenWidth-82, screenHeight-143-80+17, 20, 20);
    [self addSubview:Icon2];
    
    UILabel * TLab2 = [[UILabel alloc]init];
    TLab2.text = Localized(@"打赏", nil);
    TLab2.textAlignment = 1;
    TLab2.frame = CGRectMake(LL_ScreenWidth-82-9, screenHeight-143-80+35, 20+18, 17);
    TLab2.font = kFont(12);
    [self addSubview:TLab2];
    
    UIButton *ClickBtn2 = [[UIButton alloc]init];
    ClickBtn2.frame = CGRectMake(LL_ScreenWidth-82-9, screenHeight-143-80+17, 20+18, 35);
    [ClickBtn2 addTarget:self action:@selector(ClickDSBtn) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:ClickBtn2];
    
    UIImageView * Icon4 = [[UIImageView alloc]init];
    Icon4.frame = CGRectMake(LL_ScreenWidth-43, screenHeight-143-80+17, 20, 20);
    [self addSubview:Icon4];
    
    UILabel * TLab4 = [[UILabel alloc]init];
    TLab4.text = Localized(@"配音", nil);
    TLab4.textAlignment = 1;
    TLab4.frame = CGRectMake(LL_ScreenWidth-43-9, screenHeight-143-80+35, 20+18, 17);
    TLab4.font = kFont(12);
    [self addSubview:TLab4];

    UIButton *ClickBtn4 = [[UIButton alloc]init];
    ClickBtn4.frame = CGRectMake(LL_ScreenWidth-43-9, screenHeight-143-80+17, 20+18, 35);
    [ClickBtn4 addTarget:self action:@selector(ClickPYBtn) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:ClickBtn4];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        BgView.backgroundColor = HexStringColor(@"#252727");
        [self.NGZBtn setTitleColor:HexStringColor(@"#444444") forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateSelected];
        [self.NXXBtn setTitleColor:HexStringColor(@"#444444") forState:UIControlStateNormal];
        [self.NXXBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateSelected];
        self.HeadYuanWenView.backgroundColor = HexStringColor(@"#2E2F30");
        self.HeadYuanWenLab.textColor = HexStringColor(@"#909393");
        self.DynamicTableView.backgroundColor = HexStringColor(@"#252727");
        self.MessageTableView.backgroundColor = HexStringColor(@"#252727");
        lineView.backgroundColor = HexStringColor(@"#303030");
        line2View.backgroundColor = HexStringColor(@"#303030");
        [LeftCloseBtn setImage:[UIImage imageNamed:@"DuanPing_icon_PLLBClose_night"] forState:UIControlStateNormal];
        KFBView.backgroundColor = HexStringColor(@"#2E2F30");
        ZCLab.textColor = HexStringColor(@"#909393");
        Icon2.image = [UIImage imageNamed:@"DuanPing_icon_PLLBDS_night"];
        TLab2.textColor = HexStringColor(@"#909393");
        Icon4.image = [UIImage imageNamed:@"DuanPing_icon_PLLBPY_night"];
        TLab4.textColor = HexStringColor(@"#909393");
    }else{
        BgView.backgroundColor = [UIColor whiteColor];
        [self.NGZBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
        [self.NXXBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateNormal];
        [self.NXXBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
        self.HeadYuanWenView.backgroundColor = HexStringColor(@"#F5F5F5");
        self.HeadYuanWenLab.textColor = HexStringColor(@"#8C8C8C");
        self.DynamicTableView.backgroundColor = [UIColor whiteColor];
        self.MessageTableView.backgroundColor = [UIColor whiteColor];
        lineView.backgroundColor = HexStringColor(@"#F1F1F1");
        line2View.backgroundColor = HexStringColor(@"#F1F1F1");
        [LeftCloseBtn setImage:[UIImage imageNamed:@"DuanPing_icon_PLLBClose"] forState:UIControlStateNormal];
        KFBView.backgroundColor = HexStringColor(@"#F5F5F5");
        ZCLab.textColor = HexStringColor(@"#C3C3C3");
        Icon2.image = [UIImage imageNamed:@"DuanPing_icon_PLLBDS"];
        TLab2.textColor = HexStringColor(@"#333333");
        Icon4.image = [UIImage imageNamed:@"DuanPing_icon_PLLBPY"];
        TLab4.textColor = HexStringColor(@"#333333");
    }
}

- (void)setDuanMessDic:(NSDictionary *)DuanMessDic{
    _DuanMessDic = DuanMessDic;
    self.HeadYuanWenLab.text = [NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanContent"]];
    [self ClickGZBtn];
}
#pragma mark - 点击事件
- (void)LeftCloseClick{
    if ([self.delegate respondsToSelector:@selector(readViewClickClosePLLB)]) {
        [self.delegate readViewClickClosePLLB];
    }
}

- (void)ClickPLBtn{//评论
    NSDictionary * Dic = @{@"content":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanContent"]],@"id":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanId"]]};
    if ([self.delegate respondsToSelector:@selector(readViewClickPLBtnWithDuanMessDic:)]) {
        [self.delegate readViewClickPLBtnWithDuanMessDic:Dic];
    }
}

- (void)ClickPYBtn{//配音
    NSDictionary * Dic = @{@"content":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanContent"]],@"id":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanId"]]};
    if ([self.delegate respondsToSelector:@selector(readViewClickPYBtnWithDuanMessDic:)]) {
        [self.delegate readViewClickPYBtnWithDuanMessDic:Dic];
    }
}

- (void)ClickDSBtn{//打赏
    NSDictionary * Dic = @{@"content":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanContent"]],@"id":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanId"]]};
    if ([self.delegate respondsToSelector:@selector(readViewClickDSBtnWithDuanMessDic:)]) {
        [self.delegate readViewClickDSBtnWithDuanMessDic:Dic];
    }
}
- (void)ClickGZBtn{
    self.NGZBtn.titleLabel.font = BoldFont(16);
    self.NXXBtn.titleLabel.font = kFont(16);
    self.NGZBtn.selected = YES;
    self.NXXBtn.selected = NO;
    [self.MainScrollView setContentOffset:CGPointMake(0, 0) animated:NO];
    [self LoadPLList];
}

- (void)ClickXXBtn{
    self.NGZBtn.titleLabel.font = kFont(16);
    self.NXXBtn.titleLabel.font = BoldFont(16);
    self.NGZBtn.selected = NO;
    self.NXXBtn.selected = YES;

    [self.MainScrollView setContentOffset:CGPointMake(LL_ScreenWidth, 0) animated:NO];
    [self LoadPYList];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if (scrollView == self.MainScrollView) {
        CGFloat offSetW = scrollView.contentOffset.x;
        CGFloat YDW = 113-113*(LL_ScreenWidth-offSetW)/LL_ScreenWidth;
        self.HeadLineView.frame = CGRectMake(LL_ScreenWidth/2.0-113+42.5+YDW, 46, 28, 4);
    }
}
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView == self.MainScrollView) {
        CGFloat offSetW = scrollView.contentOffset.x;
        if (offSetW == 0) {
            self.NGZBtn.titleLabel.font = BoldFont(16);
            self.NXXBtn.titleLabel.font = kFont(16);
            self.NGZBtn.selected = YES;
            self.NXXBtn.selected = NO;
            if (self.DynamicDataArr.count>0) {
                    
            }else{
                [self LoadPLList];
            }
        }else{
            self.NGZBtn.titleLabel.font = kFont(16);
            self.NXXBtn.titleLabel.font = BoldFont(16);
            self.NGZBtn.selected = NO;
            self.NXXBtn.selected = YES;
            if (self.MessageDataArr.count>0) {
                    
            }else{
                [self LoadPYList];
            }
        }
    }
}

#pragma mark - tableview

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (tableView == self.DynamicTableView) {
        return self.DynamicDataArr.count;
    }else{
        return self.MessageDataArr.count;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.DynamicTableView) {
        NSDictionary *Maindic = self.DynamicDataArr[section];
        if ([[NSString stringWithFormat:@"%@",Maindic[@"IsOpen"]] isEqualToString:@"No"]) {
            return 1;
        }else{
            return [Maindic[@"OpenNumber"] intValue]+1;
        }
    }else{
        NSDictionary *Maindic = self.MessageDataArr[section];
        if ([[NSString stringWithFormat:@"%@",Maindic[@"IsOpen"]] isEqualToString:@"No"]) {
            return 1;
        }else{
            return [Maindic[@"OpenNumber"] intValue]+1;
        }
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    DuanPingSonTableViewCell *Soncell=[tableView dequeueReusableCellWithIdentifier:@"TextSon"];
    if (Soncell==nil) {
        Soncell=[[DuanPingSonTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"TextSon"];
    }
    Soncell.delegate = self;
    Soncell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    if (tableView == self.DynamicTableView) {
        DuanPingTextTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"Text"];
        if (cell==nil) {
            cell=[[DuanPingTextTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Text"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.delegate = self;

        NSDictionary *Dic = self.DynamicDataArr[indexPath.section];
        if ([[Dic[@"IsOpen"] stringValue] isEqualToString:@"No"]) {
            cell.TaskDic = Dic;
            return cell;
        }else{
            if (indexPath.row == 0) {
                cell.TaskDic = Dic;
                return cell;
            }else{
                NSArray * SonArr = Dic[@"SonArr"];
                if (indexPath.row-1<SonArr.count) {
                    Soncell.WZNum = indexPath.row;
                    Soncell.CellTypeStr = @"Left";
                    Soncell.FatherDic = Dic;
                    Soncell.TaskDic = SonArr[indexPath.row-1];
                    return Soncell;
                }else{
                    Soncell.WZNum = SonArr.count;
                    Soncell.CellTypeStr = @"Left";
                    Soncell.FatherDic = Dic;
                    Soncell.TaskDic = SonArr[SonArr.count-1];
                    return Soncell;
                }
            }
        }
    }else{
        DuanPingVoiceTableViewCell*Voicecell=[tableView dequeueReusableCellWithIdentifier:@"Voice"];
        if (Voicecell==nil) {
            Voicecell=[[DuanPingVoiceTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Voice"];
        }
        Voicecell.selectionStyle = UITableViewCellSelectionStyleNone;
        Voicecell.delegate = self;
        NSDictionary *Dic = self.MessageDataArr[indexPath.section];
        if ([[Dic[@"IsOpen"] stringValue] isEqualToString:@"No"]) {
            Voicecell.TaskDic = Dic;
            return Voicecell;
        }else{
            if (indexPath.row == 0) {
                Voicecell.TaskDic = Dic;
                return Voicecell;
            }else{
                NSArray * SonArr = Dic[@"SonArr"];
                if (indexPath.row-1<SonArr.count) {
                    Soncell.WZNum = indexPath.row;
                    Soncell.CellTypeStr = @"Right";
                    Soncell.FatherDic = Dic;
                    Soncell.TaskDic = SonArr[indexPath.row-1];
                    return Soncell;
                }else{
                    Soncell.WZNum = SonArr.count;
                    Soncell.CellTypeStr = @"Right";
                    Soncell.FatherDic = Dic;
                    Soncell.TaskDic = SonArr[SonArr.count-1];
                    return Soncell;
                }
            }
        }
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
//    if (tableView == self.DynamicTableView) {
//        return UITableViewAutomaticDimension;
//    }else{
//        return 130;
//    }
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.DynamicTableView) {
        NSDictionary *Dic = self.DynamicDataArr[indexPath.section];
        self.SelectFatherDic = Dic;
        if ([[Dic[@"IsOpen"] stringValue] isEqualToString:@"No"]) {
            self.ISHFHF = @"No";
            self.SelectDic = Dic[@"YuanShujuDic"];
        }else{
            if (indexPath.row == 0) {
                self.ISHFHF = @"No";
                self.SelectDic = Dic[@"YuanShujuDic"];
            }else{
                NSArray * SonArr = Dic[@"SonArr"];
                self.ISHFHF = @"Yes";
                if (indexPath.row-1<SonArr.count) {
                    self.SelectDic = SonArr[indexPath.row-1];
                }else{
                    self.SelectDic = SonArr[SonArr.count-1];
                }
            }
        }
    }else{
        NSDictionary *Dic = self.MessageDataArr[indexPath.section];
        self.SelectFatherDic = Dic;
        if ([[Dic[@"IsOpen"] stringValue] isEqualToString:@"No"]) {
            self.ISHFHF = @"No";
            self.SelectDic = Dic[@"YuanShujuDic"];
        }else{
            if (indexPath.row == 0) {
                self.ISHFHF = @"No";
                self.SelectDic = Dic[@"YuanShujuDic"];
            }else{
                NSArray * SonArr = Dic[@"SonArr"];
                self.ISHFHF = @"Yes";
                if (indexPath.row-1<SonArr.count) {
                    self.SelectDic = SonArr[indexPath.row-1];
                }else{
                    self.SelectDic = SonArr[SonArr.count-1];
                }
            }
        }
    }
    
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.SendDuanPingView];
    self.SendDuanPingView.hidden = YES;
    self.SendDuanPingView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, 400);
    self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.32];
    [UIView animateWithDuration:0.3 animations:^{
        self.SendDuanPingView.frame = CGRectMake(0, LL_ScreenHeight-400, LL_ScreenWidth, 400);
        self.SendDuanPingView.hidden = NO;
    } completion:^(BOOL finished) {
    }];
}

- (void)CellClickBtnType:(NSString *)BtnType WithCellDic:(NSDictionary *)dic{
    self.SelectDic = dic;
    if ([BtnType isEqualToString:@"CKGD"]) {
        [self LoadDPSonListWithFatherDic:dic AndISLeft:YES];
    }else if ([BtnType isEqualToString:@"JB"]) {
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.bottomView];

        [UIView animateWithDuration:0.3 animations:^{
            self.bottomView.frame = CGRectMake(0, screenHeight -205, screenWidth, 226);
        } completion:^(BOOL finished) {
            
        }];
    }else if ([BtnType isEqualToString:@"DZ"]) {

    }else if ([BtnType isEqualToString:@"DJTX"]) {
        if ([self.delegate respondsToSelector:@selector(readViewDJTXTZWithUid:)]) {
            [self.delegate readViewDJTXTZWithUid:[NSString stringWithFormat:@"%@",dic[@"YuanShujuDic"][@"author"][@"_id"]]];
        }
    }else{
        
    }
}
- (void)VoiceCellClickBtnType:(NSString *)BtnType WithCellDic:(NSDictionary *)dic{
    self.SelectDic = dic;
    if ([BtnType isEqualToString:@"CKGD"]) {
        [self LoadDPSonListWithFatherDic:dic AndISLeft:NO];
    }else if ([BtnType isEqualToString:@"JB"]) {
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.bottomView];

        [UIView animateWithDuration:0.3 animations:^{
            self.bottomView.frame = CGRectMake(0, screenHeight -205, screenWidth, 226);
        } completion:^(BOOL finished) {
            
        }];
    }else if ([BtnType isEqualToString:@"DZ"]) {

    }else if ([BtnType isEqualToString:@"DJTX"]) {
        if ([self.delegate respondsToSelector:@selector(readViewDJTXTZWithUid:)]) {
            [self.delegate readViewDJTXTZWithUid:[NSString stringWithFormat:@"%@",dic[@"YuanShujuDic"][@"author"][@"_id"]]];
        }
    }else{
        
    }
}

- (void)SonCellClickBtnType:(NSString *)BtnType WithCellDic:(NSDictionary *)dic{
    if ([BtnType isEqualToString:@"Left"]) {
        [self LoadDPSonListWithFatherDic:dic AndISLeft:YES];
    }else if ([BtnType isEqualToString:@"Right"]) {
        [self LoadDPSonListWithFatherDic:dic AndISLeft:NO];
    }else if ([BtnType isEqualToString:@"DJTX"]){
        if ([self.delegate respondsToSelector:@selector(readViewDJTXTZWithUid:)]) {
            [self.delegate readViewDJTXTZWithUid:[NSString stringWithFormat:@"%@",dic[@"uinfo"][@"_id"]]];
        }
    }
}
#pragma mark - 数据请求
- (void)LoadPLList{
    _DynamicTablePage = 1;
    [HttpTools PostBriefListWithParams:@{@"cid":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanWhereTheChapterId"]],
                                         @"did":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanId"]],
                                         @"page":[NSString stringWithFormat:@"%ld",(long)_DynamicTablePage],
                                         @"type":@"0"} success:^(id  _Nonnull json) {
        if ([self.DynamicTableView.mj_header isRefreshing]) {
            [self.DynamicTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            if ([resDic[@"comment"] intValue]>0) {
                [self.NGZBtn setTitle:[NSString stringWithFormat:@"%@(%@)",Localized(@"评论", nil),resDic[@"comment"]] forState:UIControlStateNormal];
            }else{
                [self.NGZBtn setTitle:Localized(@"评论", nil) forState:UIControlStateNormal];
            }
            if ([resDic[@"voice"] intValue]>0) {
                [self.NXXBtn setTitle:[NSString stringWithFormat:@"%@(%@)",Localized(@"配音", nil),resDic[@"voice"]] forState:UIControlStateNormal];
            }else{
                [self.NXXBtn setTitle:Localized(@"配音", nil) forState:UIControlStateNormal];
            }
            NSArray * posts = resDic[@"posts"];
            self.DynamicDataArr = [[NSMutableArray alloc]init];
            for (int i = 0; i<posts.count; i++) {
                NSDictionary * YuanShujuDic = posts[i];
                NSDictionary * NewDic = @{@"YuanShujuDic":YuanShujuDic,
                                          @"IsOpen":@"No",
                                          @"OpenNumber":@"0",
                                          @"OpenPage":@"1",
                                          @"HasMoreOpen":@"No",
                                          @"SonArr":@[],
                };
                [self.DynamicDataArr addObject:NewDic];
            }
            [self.DynamicTableView reloadData];
            if (posts.count>0) {
                self.DynamicTablePage += 1;
            }else{
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        if ([self.DynamicTableView.mj_header isRefreshing]) {
            [self.DynamicTableView.mj_header endRefreshing];
        }
    }];
}

- (void)LoadMorePLList{
    [HttpTools PostBriefListWithParams:@{@"cid":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanWhereTheChapterId"]],
                                         @"did":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanId"]],
                                         @"page":[NSString stringWithFormat:@"%ld",(long)_DynamicTablePage],
                                         @"type":@"0"} success:^(id  _Nonnull json) {
        
        !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * posts = resDic[@"posts"];
            for (int i = 0; i<posts.count; i++) {
                NSDictionary * YuanShujuDic = posts[i];
                NSDictionary * NewDic = @{@"YuanShujuDic":YuanShujuDic,
                                          @"IsOpen":@"No",
                                          @"OpenNumber":@"0",
                                          @"OpenPage":@"1",
                                          @"HasMoreOpen":@"No",
                                          @"SonArr":@[],
                };
                [self.DynamicDataArr addObject:NewDic];
            }
            [self.DynamicTableView reloadData];
            if (posts.count == 0) {
                [self.DynamicTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.DynamicTablePage += 1;
                !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
            }
        }else {

            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.DynamicTableView.mj_footer.isRefreshing?:[self.DynamicTableView.mj_footer endRefreshing];
    }];
}

- (void)LoadPYList{
    _MessageTablePage = 1;
    [HttpTools PostBriefListWithParams:@{@"cid":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanWhereTheChapterId"]],
                                         @"did":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanId"]],
                                         @"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage],
                                         @"type":@"1"} success:^(id  _Nonnull json) {
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * posts = resDic[@"posts"];
            if (posts.count>0) {
                self.MessageDataArr = [[NSMutableArray alloc]init];
                for (int i = 0; i<posts.count; i++) {
                    NSDictionary * YuanShujuDic = posts[i];
                    NSDictionary * NewDic = @{@"YuanShujuDic":YuanShujuDic,
                                              @"IsOpen":@"No",
                                              @"OpenNumber":@"0",
                                              @"OpenPage":@"1",
                                              @"HasMoreOpen":@"No",
                                              @"SonArr":@[],
                    };
                    [self.MessageDataArr addObject:NewDic];
                }
                self.MessageTablePage += 1;
            }else{
                [self.MessageTableView.mj_footer endRefreshingWithNoMoreData];
            }
            [self.MessageTableView reloadData];
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
    }];
}

- (void)LoadMorePYList{
    [HttpTools PostBriefListWithParams:@{@"cid":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanWhereTheChapterId"]],
                                         @"did":[NSString stringWithFormat:@"%@",self.DuanMessDic[@"DuanId"]],
                                         @"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage],
                                         @"type":@"1"} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * posts = resDic[@"posts"];
            if (posts.count>0) {
                for (int i = 0; i<posts.count; i++) {
                    NSDictionary * YuanShujuDic = posts[i];
                    NSDictionary * NewDic = @{@"YuanShujuDic":YuanShujuDic,
                                              @"IsOpen":@"No",
                                              @"OpenNumber":@"0",
                                              @"OpenPage":@"1",
                                              @"HasMoreOpen":@"No",
                                              @"SonArr":@[],
                    };
                    [self.MessageDataArr addObject:NewDic];
                }
                self.MessageTablePage += 1;
                !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
            }else{
                [self.MessageTableView.mj_footer endRefreshingWithNoMoreData];
            }
            [self.MessageTableView reloadData];
        } else {
            !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
    }];
}

- (void)LoadDPSonListWithFatherDic:(NSDictionary *)Dic AndISLeft:(BOOL)Isleft{

    [HttpTools PostBriefReplyWithParams:@{@"id":[NSString stringWithFormat:@"%@",Dic[@"YuanShujuDic"][@"_id"]],
                                         @"page":[NSString stringWithFormat:@"%@",Dic[@"OpenPage"]]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * posts = resDic[@"posts"];
            if (posts.count>0) {
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:Dic];
                NSArray * sonarr = Dic[@"SonArr"];
                NSMutableArray * newSonarr = [[NSMutableArray alloc]init];
                
                if (sonarr.count>0) {
                    newSonarr = [[NSMutableArray alloc]initWithArray:sonarr];
                    [newSonarr addObjectsFromArray:posts];
                }else{
                    newSonarr = [[NSMutableArray alloc]initWithArray:posts];
                }
                [NewDic setObject:newSonarr forKey:@"SonArr"];
                [NewDic setObject:@"Yes" forKey:@"IsOpen"];
                [NewDic setObject:[NSString stringWithFormat:@"%lu",(unsigned long)newSonarr.count] forKey:@"OpenNumber"];
                [NewDic setObject:[NSString stringWithFormat:@"%d",[Dic[@"OpenPage"] intValue]+1] forKey:@"OpenPage"];
                if (Isleft == YES) {
                    [self.DynamicDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        NSString * did = [NSString stringWithFormat:@"%@",obj[@"YuanShujuDic"][@"_id"]];
                        if ([[NSString stringWithFormat:@"%@",Dic[@"YuanShujuDic"][@"_id"]] isEqualToString:did]) {
                            [self.DynamicDataArr replaceObjectAtIndex:idx withObject:NewDic];
                            *stop = YES;
                        }
                    }];
                    [self.DynamicTableView reloadData];
                }else{
                    [self.MessageDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        NSString * did = [NSString stringWithFormat:@"%@",obj[@"YuanShujuDic"][@"_id"]];
                        if ([[NSString stringWithFormat:@"%@",Dic[@"YuanShujuDic"][@"_id"]] isEqualToString:did]) {
                            [self.MessageDataArr replaceObjectAtIndex:idx withObject:NewDic];
                            *stop = YES;
                        }
                    }];
                    [self.MessageTableView reloadData];
                }
            }else{
                
            }
            
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
    }];
}

#pragma mark - 懒加载
- (NSMutableArray *)DynamicDataArr {
    if (!_DynamicDataArr) {
        _DynamicDataArr = [[NSMutableArray alloc]init];
    }
    return _DynamicDataArr;
}

- (NSMutableArray *)MessageDataArr {
    if (!_MessageDataArr) {
        _MessageDataArr = [[NSMutableArray alloc]init];
    }
    return _MessageDataArr;
}

#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    [self.DuanPingtextView endEditing:YES];
    [UIView animateWithDuration:0.3 animations:^{
        self.bottomView.frame = CGRectMake(0, screenHeight, screenWidth, 205);
        self.SendDuanPingView.frame = CGRectMake(0, screenHeight, screenWidth, 400);
    } completion:^(BOOL finished) {
        self.bottomView = nil;
        self.SendDuanPingView = nil;
        [self.maskBtn removeFromSuperview];
    }];
}

- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.backgroundColor = UIColorFromRGBALPHA(0x000000,0.5);
        _maskBtn.alpha = 1;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}

#pragma mark -

- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, 205)];
        _bottomView.backgroundColor = [UIColor whiteColor];
        _bottomView.layer.cornerRadius = 12;
        _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
        _bottomView.layer.shadowOffset = CGSizeMake(0,-3);
        _bottomView.layer.shadowRadius = 12;
        _bottomView.layer.shadowOpacity = 1;
        
        UIImageView * PBimgV = [[UIImageView alloc]init];
        PBimgV.frame = CGRectMake(18, 18, 25, 25);
        PBimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewPB"];
        [_bottomView addSubview:PBimgV];
        
        UILabel *PBLab = [[UILabel alloc]init];
        PBLab.frame = CGRectMake(61, 18, 300, 25);
        PBLab.textColor = HexStringColor(@"#212121");
        PBLab.font = kFont(18);
        PBLab.text = Localized(@"屏蔽", nil);
        [_bottomView addSubview:PBLab];
        
        UIView * PBLview = [[UIView alloc]init];
        PBLview.frame = CGRectMake(0, 61, LL_ScreenWidth, 1);
        PBLview.backgroundColor = HexStringColor(@"#F7F7F7");
        [_bottomView addSubview:PBLview];
        
        UIImageView * TSimgV = [[UIImageView alloc]init];
        TSimgV.frame = CGRectMake(18, 79, 25, 25);
        TSimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewTS"];
        [_bottomView addSubview:TSimgV];
        
        UILabel *TSLab = [[UILabel alloc]init];
        TSLab.frame = CGRectMake(61, 79, 300, 25);
        TSLab.textColor = HexStringColor(@"#212121");
        TSLab.font = kFont(18);
        TSLab.text = Localized(@"投诉", nil);
        [_bottomView addSubview:TSLab];
        
        UIView * TSLview = [[UIView alloc]init];
        TSLview.frame = CGRectMake(0, 122, LL_ScreenWidth, 1);
        TSLview.backgroundColor = HexStringColor(@"#F7F7F7");
        [_bottomView addSubview:TSLview];
        
        UIButton *PBBtn = [[UIButton alloc]init];
        PBBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, 61);
        [PBBtn addTarget:self action:@selector(ClickPB) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:PBBtn];
        
        UIButton *TSBtn = [[UIButton alloc]init];
        TSBtn.frame = CGRectMake(0, 61, LL_ScreenWidth, 61);
        [TSBtn addTarget:self action:@selector(ClickTS) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:TSBtn];
        
        UIButton *CloseBtn = [[UIButton alloc]init];
        CloseBtn.frame = CGRectMake(18, 130, LL_ScreenWidth-36, 45);
        [CloseBtn setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateNormal];
        [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        CloseBtn.layer.cornerRadius = 22.5;
        CloseBtn.layer.masksToBounds = YES;
        [CloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:CloseBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _bottomView.backgroundColor = HexStringColor(@"#1F1F1F");
            _bottomView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.0300].CGColor;
            PBLview.backgroundColor = [UIColor clearColor];
            TSLview.backgroundColor = [UIColor clearColor];
            PBLab.textColor = HexStringColor(@"#FFFFFF");
            TSLab.textColor = HexStringColor(@"#FFFFFF");
            CloseBtn.backgroundColor = HexStringColor(@"#2E2F30");
            [CloseBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            TSimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewTS_night"];
            PBimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewPB_night"];
            PBimgV.frame = CGRectMake(18, 18+4.5, 16, 16);
            TSimgV.frame = CGRectMake(18, 79+4.5, 16, 16);
            PBLab.frame = CGRectMake(18+8+16, 18, 300, 25);
            TSLab.frame = CGRectMake(18+8+16, 79, 300, 25);
        }else{
            _bottomView.backgroundColor = [UIColor whiteColor];
            _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
            PBLview.backgroundColor = HexStringColor(@"#F7F7F7");
            TSLview.backgroundColor = HexStringColor(@"#F7F7F7");
            PBLab.textColor = HexStringColor(@"#212121");
            TSLab.textColor = HexStringColor(@"#212121");
            CloseBtn.backgroundColor = [UIColor clearColor];
            [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
            TSimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewTS"];
            PBimgV.image = [UIImage imageNamed:@"Dynamic_icon_JBViewPB"];
            PBimgV.frame = CGRectMake(18, 18, 25, 25);
            TSimgV.frame = CGRectMake(18, 79, 25, 25);
        }
    }
    return _bottomView;
}

- (void)ClickPB{
    [self maskBtnDidClick];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self];
    [HttpTools DynamicFlowAddblacklistWithParams:@{@"did":[NSString stringWithFormat:@"%@",self.SelectDic[@"id"]]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:nil];
            
//            if ([self.DynamicDataArr containsObject:self.SelectDic]) {
//                [self.DynamicDicDataArr removeObjectAtIndex:[self.DynamicDataArr indexOfObject:self.SelectModel]];
//                [self.DynamicDataArr removeObject:self.SelectModel];
//
//                [self.DynamicTableView reloadData];
//            }else{
//                [self loadUserInformationData];
//            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self];
    }];
}

- (void)ClickTS{
    [self maskBtnDidClick];
    [MBProgressHUD an_showMessage:Localized(@"投诉成功，感谢您的反馈", nil) toView:nil];
//    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"是否投诉此条动态", nil) preferredStyle:UIAlertControllerStyleAlert];
//
//    UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
//
//    }];
//    [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];
//
//    UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
//        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self];
//        [HttpTools DynamicFlowAddblacklistWithParams:@{@"did":[NSString stringWithFormat:@"%@",self.SelectDic[@"id"]]} success:^(id  _Nonnull json) {
//            NSDictionary * resDic = json;
//            if ([resDic[@"st"] intValue]==200) {
//                [MBProgressHUD an_hideHudForView:self];
//
//            }else {
//                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
//            }
//        } failure:^(NSError * _Nonnull error) {
//            [MBProgressHUD an_hideHudForView:self];
//        }];
//    }];
//    [alertController addAction:ok];
//    [alertController addAction:cancel];
//    [self.viewController presentViewController:alertController animated:YES completion:nil];
}

#pragma mark - 发送段评
- (UIView *)SendDuanPingView {
    if (!_SendDuanPingView) {
        _SendDuanPingView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, 400)];
        _SendDuanPingView.backgroundColor = [UIColor whiteColor];
        [_SendDuanPingView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        UILabel * FXZLab = [[UILabel alloc]init];
        FXZLab.frame = CGRectMake(21, 14, 200, 25);
        FXZLab.text = Localized(@"取消", nil);
        FXZLab.font = kFont(18);
        [_SendDuanPingView addSubview:FXZLab];
        
        UILabel * FBZLab = [[UILabel alloc]init];
        FBZLab.frame = CGRectMake(LL_ScreenWidth-21-200, 14, 200, 25);
        FBZLab.textAlignment = 2;
        FBZLab.text = Localized(@"发表", nil);
        FBZLab.font = kFont(18);
        [_SendDuanPingView addSubview:FBZLab];
        
        UIButton * LeftCloseBtn = [[UIButton alloc]init];
        LeftCloseBtn.frame = CGRectMake(11, 9, 100, 35);
        [LeftCloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_SendDuanPingView addSubview:LeftCloseBtn];
        
        UIButton * RightFBBtn = [[UIButton alloc]init];
        RightFBBtn.frame = CGRectMake(LL_ScreenWidth-21-100, 9, 100, 35);
        [RightFBBtn addTarget:self action:@selector(ClickSendDP) forControlEvents:UIControlEventTouchUpInside];
        [_SendDuanPingView addSubview:RightFBBtn];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 57, LL_ScreenWidth, 1);
        [_SendDuanPingView addSubview:HeadWView];
        
        self.DuanPingtextView = [[UITextView alloc] initWithFrame:CGRectMake(19, 58+18, LL_ScreenWidth-38, 85)];
        self.DuanPingtextView.backgroundColor = [UIColor clearColor];
        //字体
        self.DuanPingtextView.font = kFont(18);
        //允许编辑
        self.DuanPingtextView.editable = YES;
        //用户交互     ///////若想有滚动条 不能交互 上为No，下为Yes
        self.DuanPingtextView.userInteractionEnabled = YES; ///
        self.DuanPingtextView.delegate = self;
        [_SendDuanPingView addSubview:self.DuanPingtextView];
        
        self.DuanPingPlaceholderLabel = [[UILabel alloc]init];
        NSArray * KeyArr = [self.SelectDic allKeys];
        if ([KeyArr containsObject:@"uinfo"]) {
            self.DuanPingPlaceholderLabel.text = [NSString stringWithFormat:@"%@%@",Localized(@"回复",nil),self.SelectDic[@"uinfo"][@"nick"]];
        }else{
            self.DuanPingPlaceholderLabel.text = [NSString stringWithFormat:@"%@%@",Localized(@"回复",nil),self.SelectDic[@"author"][@"nick"]];
        }
        
        self.DuanPingPlaceholderLabel.frame = CGRectMake(23+2, 58+18+7, LL_ScreenWidth-42-4, 25);
        self.DuanPingPlaceholderLabel.numberOfLines = 0;
        self.DuanPingPlaceholderLabel.font = kFont(18);
        [_SendDuanPingView addSubview:self.DuanPingPlaceholderLabel];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            FXZLab.textColor = HexStringColor(@"#909393");
            FBZLab.textColor = HexStringColor(@"#909393");
            HeadWView.backgroundColor = HexStringColor(@"#303030");
            _SendDuanPingView.backgroundColor = HexStringColor(@"#252727");
            self.DuanPingtextView.textColor = HexStringColor(@"#909393");
            self.DuanPingPlaceholderLabel.textColor = HexStringColor(@"#575757");
            self.DuanPingtextView.keyboardAppearance = UIKeyboardAppearanceDark;
        }else{
            FXZLab.textColor = HexStringColor(@"#909393");
            FBZLab.textColor = HexStringColor(@"#FF544C");
            HeadWView.backgroundColor = HexStringColor(@"#F1F1F1");
            _SendDuanPingView.backgroundColor = [UIColor whiteColor];
            self.DuanPingtextView.textColor = HexStringColor(@"#222222");
            self.DuanPingPlaceholderLabel.textColor = HexStringColor(@"#CCCCCC");
            self.DuanPingtextView.keyboardAppearance = UIKeyboardAppearanceLight;
        }
    }
    return _SendDuanPingView;
}

-(void)textViewDidChange:(UITextView *)textView
{
    if (textView.text.length == 0) {
        NSArray * KeyArr = [self.SelectDic allKeys];
        if ([KeyArr containsObject:@"uinfo"]) {
            self.DuanPingPlaceholderLabel.text = [NSString stringWithFormat:@"%@%@",Localized(@"回复",nil),self.SelectDic[@"uinfo"][@"nick"]];
        }else{
            self.DuanPingPlaceholderLabel.text = [NSString stringWithFormat:@"%@%@",Localized(@"回复",nil),self.SelectDic[@"author"][@"nick"]];
        }
    }else{
        self.DuanPingPlaceholderLabel.text = @"";
    }
}

- (void)ClickSendDP{
    [self.DuanPingtextView endEditing:YES];
    if (_DuanPingtextView.text.length==0) {
        return;
    }
    NSDictionary * RESDic;
    if ([self.ISHFHF isEqualToString:@"No"]) {
        RESDic = @{@"id":[NSString stringWithFormat:@"%@",self.SelectDic[@"_id"]],@"content": _DuanPingtextView.text};
    }else{
        RESDic = @{@"id":[NSString stringWithFormat:@"%@",self.SelectFatherDic[@"YuanShujuDic"][@"_id"]],@"rid":[NSString stringWithFormat:@"%@",self.SelectDic[@"_id"]],@"content": _DuanPingtextView.text};
    }
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self];
    [HttpTools PostBriefSendreplyWithParams:RESDic success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self];
        BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
        if (model.success) {
            [self maskBtnDidClick];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@成功", NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil)] toView:self];
            if (self.MainScrollView.contentOffset.x == 0) {
                [self LoadPLList];
            }else{
                [self LoadPYList];
            }
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self];
    }];
}

- (void)keyboardWillShow:(NSNotification *)notification {
    CGRect keyboardFrame = [[notification.userInfo valueForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
        CGRect Sendframe = self.SendDuanPingView.frame;
        Sendframe.origin.y = screenHeight - keyboardFrame.size.height - Sendframe.size.height;
        self.SendDuanPingView.frame = Sendframe;
    }];
}

- (void)keyboardWillHide:(NSNotification *)notification {
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
        
        CGRect Sendframe = self.SendDuanPingView.frame;
        Sendframe.origin.y = screenHeight - Sendframe.size.height;
        self.SendDuanPingView.frame = Sendframe;
    }];
}

@end
