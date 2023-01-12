//
//  DynamicDetailsViewController.m
//  DLXK
//
//  Created by dlxk on 2021/9/3.
//

#import "DynamicDetailsViewController.h"

#import "FlowReplyModel.h"

#import "DynamicTableViewCell.h"
#import "DynamicDetailsTableViewCell.h"

#import "BookDetailsAddCommentView.h"

#import <IQKeyboardManager/IQKeyboardManager.h>

#import "DynamicDetailsHeadView.h"
@interface DynamicDetailsViewController ()<UITextFieldDelegate,DynamicTableViewCellDelegate>

@property (nonatomic, strong) UIView *headerView;
@property (nonatomic, strong) DynamicDetailsHeadView * DYHeadView;
@property (nonatomic, strong) UIButton *NVLeftBtn;

@property (nonatomic, strong) UIView *bottomView;
@property (nonatomic, strong) UIView *TexBgview;
@property (nonatomic, strong) UITextField *NametextF;
@property (nonatomic, strong) UIButton *composeButton;

//@property (nonatomic, strong) UIImageView * ChooseImgV;
//@property (nonatomic, strong) UIButton * ChoosepicCloseBtn;
@property (nonatomic, strong) UIView * BoToolView;
@property (nonatomic, strong) UIView * LineView;
//@property (nonatomic, strong) UIButton * ChoosepicBtn;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIButton *DarkBGBtn;

//@property (nonatomic, strong) CommentModel *commentModel;
@property (nonatomic, assign) CGFloat keyboardH;

@end

@implementation DynamicDetailsViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    [[IQKeyboardManager sharedManager] setEnable:NO];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    
    self.DarkBGBtn = [[UIButton alloc]init];
    self.DarkBGBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
    self.DarkBGBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5500];
    [self.DarkBGBtn addTarget:self action:@selector(ClickCloseText) forControlEvents:UIControlEventTouchUpInside];
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.DarkBGBtn];
    self.DarkBGBtn.hidden = YES;
    [keyWin addSubview:self.bottomView];
    self.bottomView.layer.cornerRadius = 0;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [[IQKeyboardManager sharedManager] setEnable:YES];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    
    [self.DarkBGBtn removeFromSuperview];
    [self.bottomView removeFromSuperview];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.navigationItem.title = NSLocalizedStringForKey(@"commentDetailsTitle", nil);
    self.view.backgroundColor = [UIColor whiteColor];
    self.refreshed = YES;
    self.mored = YES;
    self.offset = kTabBarHeight;
    self.tableViewStyle = TableViewStylePlain;
    self.tableView.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
//    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([DynamicDetailsTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([DynamicDetailsTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([DynamicTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([DynamicTableViewCell class])];
    
    
    if (self.SelectModel.binfo6.count>1) {
        self.headerView = [[UIView alloc]init];
        self.headerView.frame = CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+3+36+8);
        
        self.DYHeadView = [[DynamicDetailsHeadView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+3+36+8)];
        self.DYHeadView.SelectDic = self.SelectDic;
        self.DYHeadView.SelectModel = self.SelectModel;
        [self.headerView addSubview: self.DYHeadView];
        
        NSArray * bookArr = _SelectModel.binfo6;
        if (bookArr.count>4) {
            self.headerView.frame = CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+3+36+8+91*4);
            self.DYHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+3+36+8+91*4);
            
            _NVLeftBtn = [[UIButton alloc]init];
            [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_close"] forState:UIControlStateNormal];
            [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_open"] forState:UIControlStateSelected];
            [_NVLeftBtn setTitle:Localized(@"查看更多", nil) forState:UIControlStateNormal];
            [_NVLeftBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
            _NVLeftBtn.titleLabel.font = kFont(14);
            [_NVLeftBtn addTarget:self action:@selector(ClickNavLeftBtn:) forControlEvents:UIControlEventTouchUpInside];
            [self.headerView addSubview:_NVLeftBtn];
            CGRect goodrect = [Localized(@"查看更多", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(14)} context:nil];
            _NVLeftBtn.frame = CGRectMake(12, 74+self.SelectModel.ZDYcontentH+14+91*4+3, goodrect.size.width + 22, 36);
            [_NVLeftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.headerView).offset(-8);
                make.centerX.equalTo(self.headerView);
                make.width.equalTo(goodrect.size.width + 22);
                make.height.equalTo(36);
            }];
            _NVLeftBtn.titleEdgeInsets = UIEdgeInsetsMake(0, -_NVLeftBtn.imageView.frame.size.width - _NVLeftBtn.frame.size.width + _NVLeftBtn.titleLabel.intrinsicContentSize.width, 0, 0);
            _NVLeftBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 0, -_NVLeftBtn.titleLabel.frame.size.width - _NVLeftBtn.frame.size.width + _NVLeftBtn.imageView.frame.size.width);
            
            
            
            UIView *LineView = [[UIView alloc]init];
            LineView.backgroundColor = HexStringColor(@"#F4F4F5");
            [self.headerView addSubview:LineView];
            
            [LineView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.headerView);
                make.left.equalTo(self.headerView);
                make.right.equalTo(self.headerView);
                make.height.equalTo(8);
            }];
            
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                LineView.backgroundColor = HexStringColor(@"#111111");
                [_NVLeftBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
                [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_close_Dark"] forState:UIControlStateNormal];
                [_NVLeftBtn setImage:[UIImage imageNamed:@"WDPL_nav_open_Dark"] forState:UIControlStateSelected];
            }
        } else {
            self.headerView.frame = CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+91*bookArr.count+3+8);
            self.DYHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+91*bookArr.count+3+8);
            
            UIView *LineView = [[UIView alloc]init];
            LineView.backgroundColor = HexStringColor(@"#F4F4F5");
            [self.headerView addSubview:LineView];
            
            [LineView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.bottom.equalTo(self.headerView);
                make.left.equalTo(self.headerView);
                make.right.equalTo(self.headerView);
                make.height.equalTo(8);
            }];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                LineView.backgroundColor = HexStringColor(@"#111111");
            }
        }
        
        self.tableView.tableHeaderView = self.headerView;
    }
    
    [self.view addSubview:self.tableView];
    
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadNewData];
}

- (void)ClickNavLeftBtn:(UIButton *)Btn{
    NSArray * bookArr = _SelectModel.binfo6;
    self.headerView.frame = CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+3+8+91*bookArr.count);
    self.DYHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 74+self.SelectModel.ZDYcontentH+14+3+8+91*bookArr.count);
    [self.DYHeadView OpenDyHeadView];
    self.NVLeftBtn.hidden = YES;
    [self.tableView reloadData];
}


#pragma mark -
- (void)loadNewData {
    [super loadNewData];
    // 评论列表
    [HttpTools DynamicFlowReplyWithParams:@{@"id":[NSString stringWithFormat:@"%@",_SelectModel.Dynamicid], @"page":@(self.page)} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"data"];
            [self.dataMArray removeAllObjects];
            for (int i = 0; i<DataArr.count; i++) {
                NSDictionary * DADADADADic = DataArr[i];
                FlowReplyModel *model = [FlowReplyModel mj_objectWithKeyValues:DADADADADic];
                [self.dataMArray addObject:model];
            }
            [self.tableView reloadData];

            if (self.dataMArray.count == 0) {
                [self.tableView.mj_footer endRefreshingWithNoMoreData];
            } else {
               [self.tableView.mj_footer resetNoMoreData];
            }
            [MBProgressHUD an_hideHudForView:self.view];
        }else {
            [MBProgressHUD an_hideHudForView:self.view];
        }
        !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
    } failure:^(NSError * _Nonnull error) {
       [MBProgressHUD an_hideHudForView:self.view]; !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
    }];
}

- (void)loadMoreData {
    [super loadMoreData];
    // 评论列表
    [HttpTools DynamicFlowReplyWithParams:@{@"id":[NSString stringWithFormat:@"%@",_SelectModel.Dynamicid], @"page":@(self.page)} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"data"];
            for (int i = 0; i<DataArr.count; i++) {
                NSDictionary * DADADADADic = DataArr[i];
                FlowReplyModel *model = [FlowReplyModel mj_objectWithKeyValues:DADADADADic];
                [self.dataMArray addObject:model];
            }
            
            if (DataArr.count == 0) {
                [self.tableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
            }
        } else {
            !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
    }];
}


#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (self.SelectModel.binfo6.count>1) {
        return 1;
    }else{
        return 2;
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.SelectModel.binfo6.count>1) {
        return self.dataMArray.count;
    }else{
        if (section == 0) {
            return 1;
        }else{
            return self.dataMArray.count;
        }
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.SelectModel.binfo6.count>1) {
        FlowReplyModel *model = self.dataMArray[indexPath.row];
        DynamicDetailsTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[DynamicDetailsTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.model = model;
        @weakify(self);
        cell.clickDelBlock = ^{
            [weak_self clickCellPL:model.rid];
        };
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        return cell;
    }else{
        if (indexPath.section == 0) {
            DynamicTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([DynamicTableViewCell class])];
            DynamicModel *model = self.SelectModel;
            cell.RightBtnType = @"Head";
            NSDictionary *dic = self.SelectDic;
            cell.CellDYDic = dic;
            cell.model = model;
            cell.delegate = self;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            
            return cell;
        }else{
            FlowReplyModel *model = self.dataMArray[indexPath.row];
            DynamicDetailsTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
            if (cell==nil) {
                cell=[[DynamicDetailsTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
            }
            cell.model = model;
            @weakify(self);
            cell.clickDelBlock = ^{
                [weak_self clickCellPL:model.rid];
            };
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            
            return cell;
        }
    }
}

- (void)clickCellPL:(NSString *)ID{
    UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
    coverView.backgroundColor = UIColorFromRGB(0x222222);
    coverView.alpha = 0.1;
    [self.view addSubview:coverView];
    
    BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
    addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
    addCommentView.ID = ID;
    addCommentView.PLType = @"2";
    @weakify(addCommentView);
    @weakify(coverView);
    addCommentView.clickCancelBlock = ^{
        [weak_addCommentView removeFromSuperview];
        [weak_coverView removeFromSuperview];
    };
    @weakify(self);
    addCommentView.clickAddSuccessBlock = ^{
        [weak_addCommentView removeFromSuperview];
        [weak_coverView removeFromSuperview];
        
        [weak_self loadNewData];
    };
    [self.view addSubview:addCommentView];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.SelectModel.binfo6.count>1) {
        return UITableViewAutomaticDimension;
    }else{
        if (indexPath.section == 0) {
            //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"  92=72+14+6
            DynamicModel *model = self.SelectModel;
            NSDictionary *dic = self.SelectDic;
            if (model.type == 0) {
                return 92+model.ZDYcontentH;
            }else if (model.type == 1) {
                return 92+model.cinfo.contentH+96;
            }else if (model.type == 2) {
                return 210;
            }else if (model.type == 5) {
                NSArray * PicArr = dic[@"cinfo"];
                CGFloat rowHeight = 0;
                if (PicArr.count>3) {
                    rowHeight = (LL_ScreenWidth/3.0-20)*2+14;
                }else{
                    rowHeight = (LL_ScreenWidth/3.0-20);
                }
                return 92+model.ZDYcontentH+rowHeight;
            }else if (model.type == 6){//89=75+14
                NSArray * binfo6Arr = dic[@"binfo6"];
                if (binfo6Arr.count==1) {
                    return 92+model.ZDYcontentH+89;
                } else {//89=75+14 多本就是158=144+14
                    return 92+model.ZDYcontentH+158;
                }
            }else{
                NSDictionary *Cindit = dic[@"cinfo"];
                if ([Cindit[@"type"] intValue] == 0) {
                    return 92+model.ZDYcontentH;
                }else if ([Cindit[@"type"] intValue] == 5){//转发的图片
                    NSArray * PicArr = Cindit[@"cinfo"];
                    CGFloat rowHeight = 0;
                    if (PicArr.count>3) {
                        rowHeight = (LL_ScreenWidth/3.0-20)*2+14;
                    }else{
                        rowHeight = (LL_ScreenWidth/3.0-20);
                    }
                    return 92+model.ZDYcontentH+rowHeight;
                }else{
                    return 92+model.ZDYcontentH+96;
                }
            }
        }else{
            return UITableViewAutomaticDimension;
        }
    }
    
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    //预设高度，宏自己的
    return 129;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (self.SelectModel.binfo6.count>1) {
        return 59;
    }else{
        if (section == 0) {
            return 0;
        }else{
            return 59;
        }
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (self.SelectModel.binfo6.count>1) {
        UIView *sectionHeaderView = [[UIView alloc]init];
        sectionHeaderView.backgroundColor = [UIColor whiteColor];
        sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 39);
        UILabel * LeftTitleLab = [[UILabel alloc]init];
        LeftTitleLab.frame = CGRectMake(18, 16, LL_ScreenWidth-36, 20);
        LeftTitleLab.font = BoldFont(14);
        LeftTitleLab.text = [NSString stringWithFormat:@"%@(%lu)",Localized(@"commentPinglunhuifu", nil),(unsigned long)self.dataMArray.count];
        LeftTitleLab.textColor = HexStringColor(@"#212121");
        [sectionHeaderView addSubview:LeftTitleLab];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            sectionHeaderView.backgroundColor = HexStringColor(@"#1F1F1F");
            LeftTitleLab.textColor = HexStringColor(@"#FFFFFF");
        }
        return sectionHeaderView;
    }else{
        UIView *sectionHeaderView = [[UIView alloc]init];
        sectionHeaderView.backgroundColor = [UIColor whiteColor];
        if (section == 0) {
            sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
        }else{
            sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 39);
            
            UILabel * LeftTitleLab = [[UILabel alloc]init];
            LeftTitleLab.frame = CGRectMake(18, 16, LL_ScreenWidth-36, 20);
            LeftTitleLab.font = BoldFont(14);
            LeftTitleLab.text = [NSString stringWithFormat:@"%@(%lu)",Localized(@"commentPinglunhuifu", nil),(unsigned long)self.dataMArray.count];
            LeftTitleLab.textColor = HexStringColor(@"#212121");
            [sectionHeaderView addSubview:LeftTitleLab];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                sectionHeaderView.backgroundColor = HexStringColor(@"#1F1F1F");
                LeftTitleLab.textColor = HexStringColor(@"#FFFFFF");
            }
        }
        
        return sectionHeaderView;
    }
    
}

- (void)CellClickBtnType:(NSString *)BtnType WithCellmodel:(DynamicModel *)model WithCellDic:(NSDictionary *)dic{
    if ([BtnType isEqualToString:@"SC"]) {
        
    }else if ([BtnType isEqualToString:@"JB"]) {
        
    }else if ([BtnType isEqualToString:@"PL"]) {

    }else if ([BtnType isEqualToString:@"FX"]) {
        
    }else{
        
    }
}

- (void)ClickCloseText{
    _DarkBGBtn.hidden = YES;
    self.bottomView.layer.cornerRadius = 0;
    [self.NametextF endEditing:YES];
}


#pragma mark -
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    //string就是此时输入的那个字符
    //得到输入框的内容
    if (textField == self.NametextF) {
        NSString * toBeString = [textField.text stringByReplacingCharactersInRange:range withString:string];
        if (toBeString.length>0) {
            _composeButton.enabled = YES;
        }else{
            _composeButton.enabled = NO;
        }
    }
    
    return YES;
}

#pragma mark - 通知处理

- (void)keyboardWillShow:(NSNotification *)notification {
    CGRect keyboardFrame = [[notification.userInfo valueForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    _keyboardH = keyboardFrame.size.height;
    _TexBgview.layer.cornerRadius = 4;
    self.bottomView.layer.cornerRadius = 12;
    _DarkBGBtn.hidden = NO;
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
//        if (self.ChooseImgV.hidden == YES) {
            CGRect frame = CGRectMake(0, screenHeight - 119 - SAFEAREABOTTOMHEIGHT, screenWidth, 119);
            frame.origin.y = screenHeight - keyboardFrame.size.height - frame.size.height;
            self.TexBgview.frame = CGRectMake(18, 16, LL_ScreenWidth-36, 55);
            self.bottomView.frame = frame;
//        }else{
//            CGRect frame = CGRectMake(0, screenHeight - 181 - SAFEAREABOTTOMHEIGHT, screenWidth, 181);
//            frame.origin.y = screenHeight - keyboardFrame.size.height - frame.size.height;
//            self.TexBgview.frame = CGRectMake(18, 15, LL_ScreenWidth-36, 117);
//            self.bottomView.frame = frame;
//        }
    }];
}

- (void)keyboardWillHide:(NSNotification *)notification {
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    _keyboardH = 0;
    
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
//        if (self.ChooseImgV.hidden == YES) {
            CGRect frame = CGRectMake(0, screenHeight - 70 - SAFEAREABOTTOMHEIGHT, screenWidth, 70);
            frame.origin.y = screenHeight - frame.size.height;
            self.bottomView.frame = frame;
            self.TexBgview.frame = CGRectMake(18, 16, LL_ScreenWidth-36, 34);
            self.TexBgview.layer.cornerRadius = 17;
//        }else{
//            CGRect frame = CGRectMake(0, screenHeight - 181 - SAFEAREABOTTOMHEIGHT, screenWidth, 181);
//            frame.origin.y = screenHeight - frame.size.height;
//            self.bottomView.frame = frame;
//            self.TexBgview.frame = CGRectMake(18, 15, LL_ScreenWidth-36, 117);
//            self.TexBgview.layer.cornerRadius = 4;
//        }
    }];
}

#pragma mark -

- (void)clickCompose {
    [self.view endEditing:YES];
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools DynamicFlowSendreplyWithParams:@{@"fid":_SelectModel.Dynamicid, @"content": _NametextF.text} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@成功", NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil)] toView:self.view];
            self.NametextF.text = @"";

            [self loadNewData];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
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

- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight - 70, screenWidth, 70)];
        _bottomView.backgroundColor = [UIColor whiteColor];
        _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
        _bottomView.layer.shadowOffset = CGSizeMake(0,-3);
        _bottomView.layer.shadowRadius = 12;
        _bottomView.layer.shadowOpacity = 1;
        
        _TexBgview = [[UIView alloc]init];
        _TexBgview.frame = CGRectMake(18, 16, LL_ScreenWidth-36, 34);
        _TexBgview.layer.cornerRadius = 17;
        _TexBgview.backgroundColor = HexStringColor(@"#F4F4F4");
        _TexBgview.layer.masksToBounds = YES;
        [_bottomView addSubview:_TexBgview];
        
        _NametextF = [[UITextField alloc]init];
        _NametextF.textColor = HexStringColor(@"#212121");
        _NametextF.font = kFont(14);
        _NametextF.placeholder = Localized(@"commentHuifuPinglun", nil);
//        _NametextF.placeholder = [NSString stringWithFormat:@"回复 %@",self.commentModel.author.nick];
        _NametextF.userInteractionEnabled = YES;
        _NametextF.frame = CGRectMake(12, 0, LL_ScreenWidth-36-19-17, 34);
        _NametextF.delegate = self;
        [_TexBgview addSubview:_NametextF];
        
        _BoToolView = [[UIView alloc]init];
        _BoToolView.backgroundColor = HexStringColor(@"#F5F5F5");
        _BoToolView.frame = CGRectMake(0, 79, LL_ScreenWidth, 40);
        [_bottomView addSubview:_BoToolView];
        
        _LineView = [[UIView alloc]init];
        _LineView.backgroundColor = HexStringColor(@"#F5F5F5");
        _LineView.frame = CGRectMake(0, 0, LL_ScreenWidth, 1);
        [_BoToolView addSubview:_LineView];

        UIButton *composeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        composeButton.frame = CGRectMake(LL_ScreenWidth-18-52, 8, 52, 24);
        composeButton.backgroundColor = UIColorFromRGB(0xFF544C);
        composeButton.layer.masksToBounds = YES;
        composeButton.layer.cornerRadius = 12;
        composeButton.titleLabel.font = kFont(14);
        [composeButton setTitle:NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil) forState:UIControlStateNormal];
        [composeButton addTarget:self action:@selector(clickCompose) forControlEvents:UIControlEventTouchUpInside];
        composeButton.enabled = NO;
        [_BoToolView addSubview:composeButton];
        _composeButton = composeButton;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _bottomView.backgroundColor = HexStringColor(@"#1F1F1F");
            _bottomView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.0300].CGColor;
            _TexBgview.backgroundColor = HexStringColor(@"#2E2F30");
            _NametextF.textColor = HexStringColor(@"#FFFFFF");
            _NametextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"commentHuifuPinglun", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#626262")}];
            self.NametextF.keyboardAppearance = UIKeyboardAppearanceDark;
            _BoToolView.backgroundColor = HexStringColor(@"#1F1F1F");
            _LineView.backgroundColor = HexStringColor(@"#626262");//2424
//            [_ChoosepicBtn setImage:[UIImage imageNamed:@"Dynamic_ChoosePic_night"] forState:UIControlStateNormal];
            
            [composeButton setBackgroundImage:[UIColorFromRGB(0x434343) createImage] forState:UIControlStateDisabled];
            [composeButton setBackgroundImage:[UIColorFromRGB(0xFF544C) createImage] forState:UIControlStateNormal];
            [composeButton setTitleColor:UIColorFromRGB(0x252525) forState:UIControlStateDisabled];
            [composeButton setTitleColor:UIColorFromRGB(0xFFFFFF) forState:UIControlStateNormal];
        }else{
            _bottomView.backgroundColor = [UIColor whiteColor];
            _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
            _TexBgview.backgroundColor = HexStringColor(@"#F4F4F4");
            _NametextF.textColor = HexStringColor(@"#212121");
            self.NametextF.keyboardAppearance = UIKeyboardAppearanceLight;
            _BoToolView.backgroundColor = HexStringColor(@"#F5F5F5");
            _LineView.backgroundColor = HexStringColor(@"#F5F5F5");
//            [_ChoosepicBtn setImage:[UIImage imageNamed:@"Dynamic_ChoosePic"] forState:UIControlStateNormal];
            
            [composeButton setBackgroundImage:[UIColorFromRGB(0xE7E7E7) createImage] forState:UIControlStateDisabled];
            [composeButton setBackgroundImage:[UIColorFromRGB(0xFF544C) createImage] forState:UIControlStateNormal];
            [composeButton setTitleColor:UIColorFromRGB(0xFFFFFF) forState:UIControlStateDisabled];
            [composeButton setTitleColor:UIColorFromRGB(0xFFFFFF) forState:UIControlStateNormal];
        }
    }
    return _bottomView;
}

@end
