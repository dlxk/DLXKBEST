//
//  ChooseYHJView.m
//  DLXK
//
//  Created by dlxk on 2021/10/20.
//

#import "ChooseYHJView.h"

#import "ChooseCardStockTableViewCell.h"
@interface ChooseYHJView ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;

@property (nonatomic, strong) NSMutableArray *RechargeArr;

@property (nonatomic, strong) UILabel *TopTitleLab;

@property (nonatomic, copy) NSString *SelectIDStr;
@property (nonatomic, copy) NSDictionary *SelectDic;

@property (nonatomic,strong) UIView * Nodataview;
@end

@implementation ChooseYHJView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = [UIColor whiteColor];
        [self setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:12];
        
        self.MainDataArr = [[NSMutableArray alloc]init];
        self.RechargeArr = [[NSMutableArray alloc]init];
        
        _TopTitleLab = [[UILabel alloc]init];
        _TopTitleLab.frame = CGRectMake(0, 6, LL_ScreenWidth, 45);
        _TopTitleLab.textColor = HexStringColor(@"#212121");
        _TopTitleLab.font = BoldFont(18);
        _TopTitleLab.textAlignment = 1;
        [self addSubview:_TopTitleLab];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 57, LL_ScreenWidth, 1);
        HeadWView.backgroundColor = HexStringColor(@"#F7F7F7");
        [self addSubview:HeadWView];
        
        UIButton* CloseBtn = [[UIButton alloc] init];
        [CloseBtn setTitle:Localized(@"取消", nil) forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
        CloseBtn.frame = CGRectMake(0, 6, 36+32, 45);
        [CloseBtn addTarget:self action:@selector(CloseClick) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:CloseBtn];

        UIButton* SureBtn = [[UIButton alloc] init];
        [SureBtn setTitle:Localized(@"确认", nil) forState:UIControlStateNormal];
        SureBtn.titleLabel.font = kFont(18);
        [SureBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        SureBtn.frame = CGRectMake(LL_ScreenWidth-36-32, 6, 36+32, 45);
        [SureBtn addTarget:self action:@selector(SureClick) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:SureBtn];
        
        self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 58, LL_ScreenWidth, self.bounds.size.height-58) style:UITableViewStylePlain];
        self.MainTableView.delegate = self;
        self.MainTableView.dataSource = self;
        self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        self.MainTableView.backgroundColor = [UIColor whiteColor];
        [self addSubview:self.MainTableView];

        self.MainTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
            if (self.MainTableView.mj_footer.state == MJRefreshStateNoMoreData) {
                [self.MainTableView.mj_footer resetNoMoreData];
            }
            [self LoadTheData];
        }];

        // 1.调整(iOS7以上)表格分隔线边距
        if ([self.MainTableView respondsToSelector:@selector(setSeparatorInset:)]) {
            self.MainTableView.separatorInset = UIEdgeInsetsZero;
        }
        // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
        if ([self.MainTableView respondsToSelector:@selector(setLayoutMargins:)]) {
            self.MainTableView.layoutMargins = UIEdgeInsetsZero;
        }
        if (@available(iOS 15.0, *)) {
            _MainTableView.sectionHeaderTopPadding = 0;
        }
        
        self.SelectIDStr = @"";
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.backgroundColor = HexStringColor(@"#1F1F1F");
            HeadWView.backgroundColor = HexStringColor(@"#313131");
            [CloseBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [SureBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
            self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        }
    }
    return self;
}

- (void)LoadTheData{
    if ([self.YHJType isEqualToString:@"YHJ"]) {
        self.TopTitleLab.text = Localized(@"储值加送", nil);
    }else{
        self.TopTitleLab.text = Localized(@"订阅券", nil);
    }
    
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools POSTCouponAllWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [self.MainDataArr removeAllObjects];
            NSArray * dataArr = resDic[@"data"];
            for (int i = 0; i<dataArr.count; i++) {
                NSDictionary * typeDic = dataArr[i];
                NSString *typeStr = [NSString stringWithFormat:@"%@",typeDic[@"type"]];
                if ([self.YHJType isEqualToString:@"YHJ"]) {
                    if ([typeStr isEqualToString:@"recharge"]) {
                        [self.MainDataArr addObject:typeDic];
                    }
                }else{
                    if ([typeStr isEqualToString:@"subscribe"]) {
                        [self.MainDataArr addObject:typeDic];
                    }
                }
            }
            [self.MainTableView reloadData];

            if (self.MainDataArr.count == 0) {
                [self showNoDataView];
                self.Nodataview.hidden = NO;
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                [self.Nodataview removeFromSuperview];
                self.Nodataview = nil;
                if (!self.Nodataview.hidden) {
                    self.Nodataview.hidden = YES;
                }
                [self.MainTableView.mj_footer resetNoMoreData];
            }
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
    }];
}

- (void)CloseClick{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(YHJCloseBtnClick)]) {
        [self.delegate YHJCloseBtnClick];
    }
}

- (void)SureClick{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(YHJConfirmBtnClickWithDic:)]) {
        [self.delegate YHJConfirmBtnClickWithDic:self.SelectDic];
    }
}

- (void)ClickGoHYZX{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(YHJGoYHZXBtnClick)]) {
        [self.delegate YHJGoYHZXBtnClick];
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MainDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ChooseCardStockTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[ChooseCardStockTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.CellSelect = self.SelectIDStr;
    NSDictionary * Dic = self.MainDataArr[indexPath.row];
    cell.CellDic = Dic;
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 90;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary * Dic = self.MainDataArr[indexPath.row];
    if ([self.SelectIDStr isEqualToString:[NSString stringWithFormat:@"%@",Dic[@"id"]]]) {
        self.SelectDic = nil;
        self.SelectIDStr = @"";
    }else{
        self.SelectDic = Dic;
        self.SelectIDStr = [NSString stringWithFormat:@"%@",Dic[@"id"]];
    }
    [self.MainTableView reloadData];
}

// 显示无数据提示
- (void)showNoDataView
{
    if (!_Nodataview) {
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor whiteColor];
        [self.MainTableView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"ChooseYHJ_icon_NoData"];
        [self.Nodataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.Nodataview addSubview:lab];
        lab.text = Localized(@"暂无储值加送,储值加送仅可通过会员福利领取", nil);
        lab.textColor = HexStringColor(@"#9C9C9C");
        lab.font = kFont(12);
        lab.textAlignment = NSTextAlignmentCenter;
        
        UIButton * Btn = [[UIButton alloc]init];
        [self.Nodataview addSubview:Btn];
        [Btn setTitle:Localized(@"前往会员中心", nil) forState:UIControlStateNormal];
        [Btn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        Btn.titleLabel.font = kFont(16);
        Btn.layer.borderWidth = 1;
        Btn.layer.cornerRadius = 21;
        Btn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        [Btn addTarget:self action:@selector(ClickGoHYZX) forControlEvents:UIControlEventTouchUpInside];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _Nodataview.backgroundColor = [UIColor clearColor];
            lab.textColor = HexStringColor(@"#626262");
        }
        
        [nodataimg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(self.Nodataview);
            make.width.equalTo(239);
            make.height.equalTo(130);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(nodataimg.bottom).offset(16);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(45);
        }];
        
        [Btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(lab.bottom).offset(10);
            make.width.equalTo(200);
            make.height.equalTo(42);
        }];
    }
}
@end
