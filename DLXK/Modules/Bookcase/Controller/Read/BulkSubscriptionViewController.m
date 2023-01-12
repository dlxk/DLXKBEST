//
//  BulkSubscriptionViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/2.
//

#import "BulkSubscriptionViewController.h"
#import "BatchChapterTableViewCell.h"
#import "BatchChapterHeaderTableViewCell.h"
#import "MemberCenterViewController.h"

#import "RechargeViewController.h"
#import "LSYSubscribeModel.h"

#import "BookDBRLMObject.h"
#import "BookReadRecordDBRLMObject.h"
#import "ChooseYHJView.h"
@interface BulkSubscriptionViewController ()<UITableViewDelegate,UITableViewDataSource,ChooseYHJViewDelegate>{
    NSString *_ids;
}

@property(nonatomic,strong)UITableView *myTableView;
@property(nonatomic,strong)UIButton *rightBtn;


@property(nonatomic,strong)UILabel *selectedChapters;
@property(nonatomic,strong)UILabel *priceLabel;
@property(nonatomic,strong)UILabel *myBalanceLabel;

@property(nonatomic,strong)UIButton *gotoChargeBtn;
@property(nonatomic,strong)UIButton *buyBatchChapterBtn;
@property(nonatomic,strong)UILabel *downloadLabel;

@property(nonatomic,strong)NSMutableArray *expansionList;
@property(nonatomic,strong)NSMutableArray *SelectZTList;
@property(nonatomic,strong)NSMutableArray *SelectList;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, strong) BookChapterListModel *listModel;

@property (nonatomic,strong) UILabel * YHJLab;
@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) ChooseYHJView *SureView;
@property (nonatomic,copy) NSString * YHJId;
@property (nonatomic,copy) NSString * YHJZKStr;
@end

@implementation BulkSubscriptionViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.navigationItem.title = Localized(@"bookPLDYTitle", nil);
    self.view.backgroundColor = UIColor.whiteColor;
    self.YHJId = @"";
    self.YHJZKStr = @"";
    [self initData];
    [self setupUI];
    if (@available(iOS 15.0, *)) {
        _myTableView.sectionHeaderTopPadding = 0;
    }
    [_myTableView reloadData];
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(0, 0, 50, 44);
    [btn setTitle:Localized(@"全选", nil) forState:0];
    [btn setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateSelected];
    [btn.titleLabel setFont: kFont(16)];
    [btn setTitleColor:HexStringColor(@"#333333") forState:0];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#191919");
        _myTableView.backgroundColor = HexStringColor(@"#191919");
        [btn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    }
    [btn addTarget:self action:@selector(rightBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    _rightBtn = btn;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:_rightBtn];

}

- (void)rightBtnClick:(UIButton *)sender{
    [sender setSelected: !sender.isSelected];
    
    if (sender.isSelected == NO) {
        _SelectList = [[NSMutableArray alloc]init];
        _SelectZTList = [[NSMutableArray alloc]init];
        [self refreshPrice];

        [_buyBatchChapterBtn setEnabled:NO];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#5B5B5B");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#1F1F1F") forState:0];
    }else{
        _SelectList = [[NSMutableArray alloc]init];
        _SelectZTList = [[NSMutableArray alloc]init];
        for (int XX = 0; XX<self.MainDataArr.count; XX++) {
            [_SelectZTList addObject:[NSString stringWithFormat:@"%d",XX]];
            NSDictionary *MainDdic = self.MainDataArr[XX];
            NSArray * SecArr = MainDdic[@"data"];
            for (int i = 0; i<SecArr.count; i++) {
                NSDictionary * MGChapterMessDic = SecArr[i];
                [_SelectList addObject:MGChapterMessDic];
            }
        }

        [self refreshPrice];

        [_buyBatchChapterBtn setEnabled:YES];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#FF544C");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    }
    
    [_myTableView reloadData];
}

#pragma mark - loadNewData

-(void)findUserFinance{
    [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
        //设置变化范围及动画时间
        self.myBalanceLabel.text = [NSString stringWithFormat:@"%@：%@ %@",Localized(@"PayDQYETitle", nil),[UserModel sharedUserModel].money,Localized(@"rechargeXingKongBiTitle", nil)];
    } failure:^(NSError * _Nonnull error) {
    }];
}

- (void)initData{
    [HttpTools bookBatchSubscribeAllWithUrl:@"" withParams:@{@"id":[NSString stringWithFormat:@"%@",self.BookMessageModel._id]} Success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            self.MainDataArr = [[NSMutableArray alloc]initWithArray:resDic[@"list"]];
            self.myBalanceLabel.text = [NSString stringWithFormat:@"%@：%@ %@",Localized(@"PayDQYETitle", nil),resDic[@"balance"],Localized(@"rechargeXingKongBiTitle", nil)];
            self.expansionList = [[NSMutableArray alloc]init];
            self.SelectZTList = [[NSMutableArray alloc]init];
            self.SelectList = [[NSMutableArray alloc]init];
            [self.myTableView reloadData];
            [self rightBtnClick:self.rightBtn];
            
            if (!self.NowChapterDetailsModel) {
                [self.expansionList addObject:@"0"];
                [self.myTableView reloadData];
            }else{
                int aa  = 0;
                int XZide  = 0;
                for (int i = 0; i<self.MainDataArr.count; i++) {
                    NSDictionary *Maindic = self.MainDataArr[i];
                    NSArray * SecArr = Maindic[@"data"];
                    for (int index = 0; index < SecArr.count; index++) {
                        NSDictionary * ChapterMessDic = SecArr[index];
                        if ([[NSString stringWithFormat:@"%@",ChapterMessDic[@"cid"]] isEqualToString:self.NowChapterDetailsModel.chapterid]) {
                            aa = i;
                            XZide = index;
                            [self.expansionList addObject:[NSString stringWithFormat:@"%d",i]];
                        }
                    }
                }
                [self.myTableView reloadData];
                [self.myTableView selectRowAtIndexPath:[NSIndexPath indexPathForRow:XZide inSection:aa] animated:YES
                      scrollPosition:UITableViewScrollPositionMiddle];
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {

    }];
}

- (void)setupUI{
    
    _myTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, screenHeight - NavigationHeight - 211) style:UITableViewStylePlain];
    _myTableView.delegate = self;
    _myTableView.dataSource = self;
    _myTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    _myTableView.tableFooterView = [UIView new];
    _myTableView.backgroundColor = HexStringColor(@"#F8F8F8");
    [self.view addSubview:_myTableView];
    
    {
        
        UIView *bottomView = [[UIView alloc] init];
        bottomView.frame = CGRectMake(0,screenHeight - NavigationHeight - 211,screenWidth,211);
        bottomView.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.15].CGColor;
        bottomView.layer.shadowOffset = CGSizeMake(0,2);
        bottomView.layer.shadowOpacity = 1;
        bottomView.layer.shadowRadius = 14;
        [self.view addSubview:bottomView];

        _selectedChapters = [[UILabel alloc] init];
        _selectedChapters.frame = CGRectMake(18,16,screenWidth - 100,20);
        _selectedChapters.font = kFont(14);
        _selectedChapters.textColor = HexStringColor(@"#333333");
        _selectedChapters.text = [NSString stringWithFormat:@"%@：0%@",Localized(@"选中", nil),Localized(@"个章节", nil)];
        [bottomView addSubview:_selectedChapters];
        
        _priceLabel = [[UILabel alloc] init];
        _priceLabel.frame = CGRectMake(18,44,screenWidth - 100,20);
        _priceLabel.font = kFont(14);
        _priceLabel.textColor = HexStringColor(@"#333333");
        _priceLabel.text = @"总计：0星空币";//[NSString stringWithFormat:@"总计 %@ 星空币",[UserModel sharedUserModel].money];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:@"总计：0星空币"];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,1)];
        _priceLabel.attributedText = Availatt;
        [bottomView addSubview:_priceLabel];
        
        _downloadLabel = [[UILabel alloc] init];
        _downloadLabel.frame = CGRectMake(18,66,screenWidth,20);
        _downloadLabel.text = [NSString stringWithFormat:@"(全部订阅享受%@折优惠！)",[UserModel sharedUserModel].discount];
        _downloadLabel.textAlignment = 0;
        _downloadLabel.font = kFont(14);
        _downloadLabel.textColor = HexStringColor(@"#FF544C");
        [bottomView addSubview:_downloadLabel];
        
        _YHJLab = [[UILabel alloc]init];
        _YHJLab.text = Localized(@"不使用订阅券",nil);
        _YHJLab.font = kFont(14);
        _YHJLab.textColor = HexStringColor(@"#333333");
        _YHJLab.textAlignment = 2;
        [bottomView addSubview:_YHJLab];
        [self.YHJLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(bottomView).offset(-38);
            make.top.equalTo(bottomView).offset(44);
            make.height.equalTo(20);
        }];
        
        UIImageView * BRimgView = [[UIImageView alloc]init];
        BRimgView.image = [UIImage imageNamed:@"DingYue_icon_Right20"];
        [bottomView addSubview:BRimgView];
        [BRimgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(_YHJLab.mas_right).offset(2);
            make.top.equalTo(_YHJLab).offset(1);
            make.width.equalTo(18);
            make.height.equalTo(18);
        }];
        
        UIButton * OpenYHJBtn = [[UIButton alloc]init];
        OpenYHJBtn.frame = CGRectMake(screenWidth-200, 44, 200, 20);
        [OpenYHJBtn addTarget:self action:@selector(ClickOpenYHJ) forControlEvents:UIControlEventTouchUpInside];
        [bottomView addSubview:OpenYHJBtn];

        _myBalanceLabel = [[UILabel alloc] init];
        _myBalanceLabel.frame = CGRectMake(18,94,screenWidth - 150,20);
        _myBalanceLabel.font = kFont(14);
        _myBalanceLabel.textColor = HexStringColor(@"#333333");
        _myBalanceLabel.text = @"余额：0星空币";
        _myBalanceLabel.text = [NSString stringWithFormat:@"余额：%@星空币",[UserModel sharedUserModel].money];
        [bottomView addSubview:_myBalanceLabel];
        
        _gotoChargeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _gotoChargeBtn.frame = CGRectMake(screenWidth - 18 - 60, 84, 60, 40);
        [_gotoChargeBtn setTitle:Localized(@"去充值", nil) forState:0];
        [_gotoChargeBtn setTitleColor:UIColorFromRGB(0xFF544C) forState:0];
        _gotoChargeBtn.titleLabel.font = kFont(14);
        _gotoChargeBtn.tag = 0;
        [_gotoChargeBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        _gotoChargeBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
        [bottomView addSubview:_gotoChargeBtn];
        
        _buyBatchChapterBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _buyBatchChapterBtn.frame = CGRectMake(18, 139, screenWidth - 36, 38);
        _buyBatchChapterBtn.layer.cornerRadius = 19;
        _buyBatchChapterBtn.clipsToBounds = YES;
        [_buyBatchChapterBtn setEnabled:NO];
        _buyBatchChapterBtn.backgroundColor = UIColorFromRGB(0xCCCCCC);
        [_buyBatchChapterBtn setTitleColor:UIColor.whiteColor forState:0];
        [_buyBatchChapterBtn setTitle:@"确认订阅" forState:0];
        _buyBatchChapterBtn.titleLabel.font = BoldFont(18);
        _buyBatchChapterBtn.tag = 2;
        [_buyBatchChapterBtn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [bottomView addSubview:_buyBatchChapterBtn];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            bottomView.layer.backgroundColor = [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:1.0].CGColor;
            bottomView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.1500].CGColor;
            _selectedChapters.textColor = HexStringColor(@"#FFFFFF");
            _priceLabel.textColor = HexStringColor(@"#FFFFFF");
            _YHJLab.textColor = HexStringColor(@"#FFFFFF");
            _myBalanceLabel.textColor = HexStringColor(@"#FFFFFF");
            _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#5B5B5B");
            [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#1F1F1F") forState:0];
        }
    }

}

- (void)btnClick:(UIButton *)sender{
    switch (sender.tag) {
        case 0:
        {
            RechargeViewController *rechargeVc = [[RechargeViewController alloc] init];
            [self.navigationController pushViewController:rechargeVc animated:YES];
        }
            break;
        case 2:
        {//订阅
            [self gotoBatchSubscribe];
        }
            break;
        case 3:
        {//订阅并下载
            [sender setSelected: !sender.isSelected];
            if (sender.isSelected) {
                _downloadLabel.textColor = UIColorFromRGB(0x5194EF);
            }else{
                _downloadLabel.textColor = UIColorFromRGB(0x9a9a9a);
            }
        }
            break;
        default:
            break;
    }
}

- (void)refreshPrice{
    NSInteger totalPrice = 0;
    NSMutableArray *chaptersss = [[NSMutableArray alloc]init];
    for (int index = 0; index < _SelectList.count; index++) {
        NSDictionary * ChapterMessDic = _SelectList[index];
        if ([ChapterMessDic[@"isvip"] intValue] == 1) {
            totalPrice += [ChapterMessDic[@"price"] integerValue];
            [chaptersss addObject:[NSString stringWithFormat:@"%@",ChapterMessDic[@"cid"]]];
        }
    }
    
    _priceLabel.text = [NSString stringWithFormat:@"总计 %ld 星空币",(long)totalPrice];

    if (self.MainDataArr.count == self.SelectZTList.count||_rightBtn.selected) {
        NSInteger DAZEPrice = totalPrice*[[UserModel sharedUserModel].discount intValue]/100.0;
        
        if (self.YHJId.length>0) {
            DAZEPrice = totalPrice*[self.YHJZKStr intValue]/100.0;
        }else{
            DAZEPrice = totalPrice*[[UserModel sharedUserModel].discount intValue]/100.0;
        }
        
        NSString * ShowStr = [NSString stringWithFormat:@"总计：%ld星空币 %ld",(long)DAZEPrice,(long)totalPrice];
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
        
        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];
        
        [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
        [Availatt addAttribute:NSStrikethroughColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
        
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];
        
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
        
        _priceLabel.attributedText = Availatt;
    }else{
        if (![self.YHJId isEqualToString:@"WXZ"]) {
            NSInteger DAZEPrice = totalPrice*[self.YHJZKStr intValue]/100.0;
            NSString * ShowStr = [NSString stringWithFormat:@"总计：%ld星空币 %ld",(long)DAZEPrice,(long)totalPrice];
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:ShowStr];
            
            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleNone) range:NSMakeRange(0,ShowStr.length)];
            //设置删除线和删除线颜色 NSStrikethroughColorAttributeName
            [Availatt addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlinePatternSolid | NSUnderlineStyleSingle) range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            [Availatt addAttribute:NSStrikethroughColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)DAZEPrice].length)];
            
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#ABABAB") range:NSMakeRange(ShowStr.length-[NSString stringWithFormat:@"%ld",(long)totalPrice].length,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            
            _priceLabel.attributedText = Availatt;
        }else{
            NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"总计：%ld 星空币",(long)totalPrice]];
            [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,[NSString stringWithFormat:@"%ld",(long)totalPrice].length)];
            _priceLabel.attributedText = Availatt;
        }
    }

    _selectedChapters.text = [NSString stringWithFormat:@"选中：%lu个章节",(unsigned long)chaptersss.count];;

    _ids = [chaptersss componentsJoinedByString:@","];
    
    if (chaptersss.count > 0) {
        [_buyBatchChapterBtn setEnabled:YES];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#FF544C");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:0];
    }else{
        [_buyBatchChapterBtn setEnabled:NO];
        _buyBatchChapterBtn.backgroundColor = HexStringColor(@"#5B5B5B");
        [_buyBatchChapterBtn setTitleColor:HexStringColor(@"#1F1F1F") forState:0];
    }
}

#pragma mark -订阅
-(void)gotoBatchSubscribe{
        
    NSMutableDictionary *params = [NSMutableDictionary dictionaryWithCapacity:0];
    [params setValue:_BookMessageModel._id forKey:@"_id"];
    [params setValue:_ids forKey:@"cids"];
    if (self.YHJId.length>0) {
        [params setValue:self.YHJId forKey:@"couponid"];
    }
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    @weakify(self);
    [HttpTools bookBatchSubscribeWithUrl:@"subscribe/batch/" withParams:params Success:^(id  _Nonnull json) {
        @strongify(self);
        [MBProgressHUD an_hideHudForView:nil];
        LSYSubscribeModel *model = json;
        if (model.success) {
//            [self initData];
            [MBProgressHUD an_showMessage:model.result toView:nil];
           if ([self.delegate respondsToSelector:@selector(lsySubscribeViewSubcribeBatchChapterSuccess)]) {
               [self.delegate lsySubscribeViewSubcribeBatchChapterSuccess];
           }
            [self.navigationController popViewControllerAnimated:YES];
        }else{
            [MBProgressHUD an_showMessage:model.msg toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
    }];
}

#pragma mark - UITableViewdelegate & datasource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.MainDataArr.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([_expansionList containsObject:[NSString stringWithFormat:@"%ld",(long)section]]) {
        NSDictionary *Maindic = self.MainDataArr[section];
        NSArray * SecArr = Maindic[@"data"];
        return SecArr.count+1;
    }else{
        return 1;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *MainDdic = self.MainDataArr[indexPath.section];
    NSArray * SecArr = MainDdic[@"data"];
    if (indexPath.row == 0) {
        BatchChapterHeaderTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([BatchChapterHeaderTableViewCell class])];
        if (!cell) {
            cell = [[BatchChapterHeaderTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass([BatchChapterHeaderTableViewCell class])];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        cell.RightSelectBtn.tag = indexPath.section;
        [cell.RightSelectBtn addTarget:self action:@selector(checkBtnClick:) forControlEvents:UIControlEventTouchUpInside];

        cell.titleLabel.text = [NSString stringWithFormat:@"%@",MainDdic[@"title"]];
        
        if (_rightBtn.isSelected) {
            [cell.RightSelectBtn setSelected:YES];
        }else{
            if ([_SelectZTList containsObject:[NSString stringWithFormat:@"%ld",(long)indexPath.section]]) {
                [cell.RightSelectBtn setSelected:YES];
            }else{
                [cell.RightSelectBtn setSelected:NO];
            }
        }
        if ([_expansionList containsObject:[NSString stringWithFormat:@"%ld",(long)indexPath.section]]) {
            [cell.expansionBtn setSelected:YES];
            cell.expansionImg.image = [UIImage imageNamed:@"dyjl_icon_more"];
        }else{
            [cell.expansionBtn setSelected:NO];
            cell.expansionImg.image = [UIImage imageNamed:@"dyjl_icon_more1"];
        }
        cell.expansionBtn.tag = indexPath.section;
        [cell.expansionBtn addTarget:self action:@selector(expansionBtnClick:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }else{
        BatchChapterTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([BatchChapterTableViewCell class])];
        if (!cell) {
            cell = [[BatchChapterTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass([BatchChapterTableViewCell class])];
            
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        
        if (SecArr.count>indexPath.row-1) {
            NSDictionary * ChapterMessDic = SecArr[indexPath.row-1];
        
            cell.RightSelectBtn.tag = indexPath.row+indexPath.section*100000;
            [cell.RightSelectBtn removeTarget:self action:@selector(checkBtnClick:) forControlEvents:UIControlEventTouchUpInside];
            [cell.RightSelectBtn addTarget:self action:@selector(checkOneBtnClick:) forControlEvents:UIControlEventTouchUpInside];
            
            cell.titleLabel.text = [NSString stringWithFormat:@"%@",ChapterMessDic[@"name"]];

            if ([ChapterMessDic[@"isvip"] intValue] == 1) {
                cell.priceLabel.text = [NSString stringWithFormat:@"%@星空币",ChapterMessDic[@"price"]];
            }else{
                if ([ChapterMessDic[@"price"] intValue] == 0) {
                    cell.priceLabel.text = @"免费";
                }else{
                    cell.priceLabel.text = @"已订阅";
                }
            }

            if (_rightBtn.isSelected) {
                [cell.RightSelectBtn setSelected:YES];
            }else{
                if ([_SelectList containsObject:ChapterMessDic]) {
                    [cell.RightSelectBtn setSelected:YES];
                }else{
                    [cell.RightSelectBtn setSelected:NO];
                }
            }
        }
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 48;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    return [UIView new];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
//    NSDictionary *dict = self.dataMArray[indexPath.section];
//    BookModel *model = dict[kSectionData][indexPath.row];
//    [self goToBookDetailsWithID:model._id];
}
#pragma mark -展开的cell点击事件
- (void)checkOneBtnClick:(UIButton *)sender{
    [sender setSelected: !sender.isSelected];
    
    long Numse = sender.tag/100000;
    long NumRow = sender.tag%100000;
    NSDictionary *MainDdic = self.MainDataArr[Numse];
    NSArray * SecArr = MainDdic[@"data"];
    if (SecArr.count>NumRow-1) {
        NSDictionary * ChapterMessDic = SecArr[NumRow-1];
        if (sender.selected) {
            [_SelectList addObject:ChapterMessDic];
        }else{
            [_SelectList removeObject:ChapterMessDic];
        }
    }
    
    int aa = 0;
    for (int i = 0; i<SecArr.count; i++) {
        NSDictionary * MGChapterMessDic = SecArr[i];
        if ([_SelectList containsObject:MGChapterMessDic]) {
            aa = aa+1;
        }
    }
    if (aa == SecArr.count) {
        [_SelectZTList addObject:[NSString stringWithFormat:@"%ld",Numse]];
    }else{
        if ([_SelectZTList containsObject:[NSString stringWithFormat:@"%ld",Numse]]) {
            [_SelectZTList removeObject:[NSString stringWithFormat:@"%ld",Numse]];
        }
    }
    
    if (self.MainDataArr.count == self.SelectZTList.count) {
        _rightBtn.selected = YES;
    }else{
        _rightBtn.selected = NO;
    }
    
    [self refreshPrice];
}

#pragma mark -组头的cell点击事件
- (void)checkBtnClick:(UIButton *)sender{
    [sender setSelected: !sender.isSelected];
    
    NSDictionary *MainDdic = self.MainDataArr[sender.tag];
    if ([_SelectZTList containsObject:[NSString stringWithFormat:@"%ld",sender.tag]]) {
        [_SelectZTList removeObject:[NSString stringWithFormat:@"%ld",sender.tag]];
        
        NSArray * SecArr = MainDdic[@"data"];
        for (int i = 0; i<SecArr.count; i++) {
            NSDictionary * MGChapterMessDic = SecArr[i];
            
            if ([_SelectList containsObject:MGChapterMessDic]) {
                
                [_SelectList removeObject:MGChapterMessDic];
                
            }
        }
    }else{
        [_SelectZTList addObject:[NSString stringWithFormat:@"%ld",sender.tag]];
        NSArray * SecArr = MainDdic[@"data"];
        for (int i = 0; i<SecArr.count; i++) {
            NSDictionary * MGChapterMessDic = SecArr[i];
            [_SelectList addObject:MGChapterMessDic];
        }
    }
    
    if (self.MainDataArr.count == self.SelectZTList.count) {
        _rightBtn.selected = YES;
    }else{
        _rightBtn.selected = NO;
    }
    
    
    [self refreshPrice];

    [UIView performWithoutAnimation:^{
        [self.myTableView reloadSections:[NSIndexSet indexSetWithIndex:sender.tag] withRowAnimation:UITableViewRowAnimationNone];
    }];
}
#pragma mark -左边展开按钮
- (void)expansionBtnClick:(UIButton *)sender{
    
    [sender setSelected: !sender.isSelected];
    if ([_expansionList containsObject:[NSString stringWithFormat:@"%ld",sender.tag]]) {
        [_expansionList removeObject:[NSString stringWithFormat:@"%ld",sender.tag]];
    }else{
        [_expansionList addObject:[NSString stringWithFormat:@"%ld",sender.tag]];
    }
    [UIView performWithoutAnimation:^{
        [self.myTableView reloadSections:[NSIndexSet indexSetWithIndex:sender.tag] withRowAnimation:UITableViewRowAnimationNone];
    }];
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [[NSMutableArray alloc]init];
    }
    return _MainDataArr;
}

- (NSMutableArray *)SelectZTList {
    if (!_SelectZTList) {
        _SelectZTList = [[NSMutableArray alloc]init];
    }
    return _SelectZTList;
}

- (NSMutableArray *)SelectList {
    if (!_SelectList) {
        _SelectList = [[NSMutableArray alloc]init];
    }
    return _SelectList;
}


- (void)ClickOpenYHJ{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.SureView];
    [self.SureView LoadTheData];
    self.maskBtn.alpha = 0.25;

    [UIView animateWithDuration:0.3 animations:^{
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight-367, LL_ScreenWidth, 367);
    } completion:^(BOOL finished) {
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight-367, LL_ScreenWidth, 367);
    }];
}

- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.backgroundColor = HexStringColor(@"#212121");
        _maskBtn.alpha = 0.25;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}

- (ChooseYHJView *)SureView {
    if (_SureView == nil) {
        _SureView = [[ChooseYHJView alloc] initWithFrame:CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367)];
        _SureView.delegate = self;
        _SureView.YHJType = @"DYJ";
    }
    return _SureView;
}

- (void)maskBtnDidClick {
    self.maskBtn.alpha = 0;
    [UIView animateWithDuration:0.3 animations:^{
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367);
    } completion:^(BOOL finished) {
        self.SureView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 367);
    }];
}

-(void)YHJCloseBtnClick{
    [self maskBtnDidClick];
}

-(void)YHJGoYHZXBtnClick{
    [self maskBtnDidClick];
    MemberCenterViewController *VC = [[MemberCenterViewController alloc]init];
    VC.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:VC animated:YES];
}

-(void)YHJConfirmBtnClickWithDic:(NSDictionary *)dic{
    [self maskBtnDidClick];
    if (dic == nil) {
        _YHJLab.text = Localized(@"不使用订阅券",nil);
        self.YHJId = @"";
    }else{
        NSString *costStr = [NSString stringWithFormat:@"%@折订阅券",dic[@"discount"]];
        NSMutableAttributedString *costMAttributedStr = [[NSMutableAttributedString alloc] initWithString:costStr];
        [costMAttributedStr addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(0, costMAttributedStr.length-4)];
        self.YHJLab.attributedText = costMAttributedStr;
        
        self.YHJId = [NSString stringWithFormat:@"%@",dic[@"id"]];
        self.YHJZKStr = [NSString stringWithFormat:@"%@",dic[@"discount"]];
    }
    [self refreshPrice];
}

@end
