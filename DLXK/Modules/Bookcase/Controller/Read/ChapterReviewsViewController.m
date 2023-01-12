//
//  ChapterReviewsViewController.m
//  DLXK
//
//  Created by dlxk on 2021/7/30.
//

#import "ChapterReviewsViewController.h"

#import "BookDetailsNormalCommentTableViewCell.h"
#import "BookDetailsGiftCommentTableViewCell.h"
#import "BookDetailsZYHPicCommentTableViewCell.h"
#import "CommentListModel.h"
#import "CommentDetailsViewController.h"

#import "BookDetailsAddCommentView.h"

@interface ChapterReviewsViewController ()<BookDetailsNormalCommentTableViewCellDelegate,BookDetailsGiftCommentTableViewCellDelegate,BookDetailsZYHPicCommentTableViewCellDelegate>

@property (nonatomic, strong) UIView *bottomView;

@property (nonatomic, strong) UIButton *NARightBtn;
@property (nonatomic, copy) NSString *GLViewOpen;

@property (nonatomic, strong) UIView *boTextBGView;
@property (nonatomic, strong) UITextField *NametextF;
@property (nonatomic, strong) UIButton *composeButton;

@property (nonatomic, copy) NSString *jnumStr;
@end

@implementation ChapterReviewsViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        UIButton *backButton = [UIButton buttonWithType:UIButtonTypeCustom];
        backButton.frame = CGRectMake(0, 0, 44, 44);//上边界、左边界、下边界、右边界
        [backButton setImageEdgeInsets:UIEdgeInsetsMake(13,3,13,23)];
        backButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [backButton setImage:[UIImage imageNamed:@"BookDetail_icon_TopLeftBack"] forState:UIControlStateNormal];
        [backButton setImage:[UIImage imageNamed:@"BookDetail_icon_TopLeftBack"] forState:UIControlStateHighlighted];
        [backButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
        self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:backButton];
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        if (@available(iOS 13.0, *)) {
            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleLightContent;//白色
        } else {
            // Fallback on earlier versions
        }
    }else{
        self.view.backgroundColor = HexStringColor(@"#FFFFFF");
        if (@available(iOS 13.0, *)) {
            [UIApplication sharedApplication].statusBarStyle = UIStatusBarStyleDarkContent;//黑色
        } else {
            // Fallback on earlier versions
        }
    }
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.navigationItem.title = NSLocalizedStringForKey(@"ChapterReviewsTitle", nil);
    self.GLViewOpen = @"No";
    self.jnumStr = @"";
    self.view.backgroundColor = [UIColor whiteColor];
    self.refreshed = YES;
    self.mored = YES;
    self.offset = kTabBarHeight;
    self.tableViewStyle = TableViewStylePlain;
    self.tableView.backgroundColor = kBgColor;
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([BookDetailsNormalCommentTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([BookDetailsNormalCommentTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([BookDetailsZYHPicCommentTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([BookDetailsZYHPicCommentTableViewCell class])];
    [self.tableView registerNib:[UINib nibWithNibName:NSStringFromClass([BookDetailsGiftCommentTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([BookDetailsGiftCommentTableViewCell class])];
    [self.view addSubview:self.tableView];
    
    UIView * bobgview = [[UIView alloc]init];
    bobgview.frame = CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-49-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, 49);
    bobgview.backgroundColor = [UIColor whiteColor];
    bobgview.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
    bobgview.layer.shadowOffset = CGSizeMake(0,-3);
    bobgview.layer.shadowRadius = 12;
    bobgview.layer.shadowOpacity = 1;
    bobgview.layer.cornerRadius = 12;
    bobgview.layer.masksToBounds=NO;
    [self.view addSubview:bobgview];
    
    
    [self.view addSubview:self.bottomView];
    
    UIButton *composeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    composeButton.frame = CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-49-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, 49);
    composeButton.titleLabel.font = BoldFont(14);
    [composeButton setImage:[UIImage imageNamed:@"AllComments_icon_XPL"] forState:UIControlStateNormal];
    [composeButton setTitle:[NSString stringWithFormat:@"  %@", NSLocalizedStringForKey(@"addCommentTitle", nil)] forState:UIControlStateNormal];
    [composeButton setTitleColor:UIColorFromRGB(0x222222) forState:UIControlStateNormal];
    [composeButton addTarget:self action:@selector(clickCompose) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:composeButton];
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [self loadNewData];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.tableView.backgroundColor = HexStringColor(@"#1F1F1F");
        bobgview.backgroundColor = HexStringColor(@"#1F1F1F");
        bobgview.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.0300].CGColor;
        _bottomView.backgroundColor = HexStringColor(@"#1F1F1F");
        [composeButton setTitleColor:UIColorFromRGB(0xFFFFFF) forState:UIControlStateNormal];
    }else{
        self.view.backgroundColor = HexStringColor(@"#FFFFFF");
        bobgview.backgroundColor = [UIColor whiteColor];
        bobgview.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
        _bottomView.backgroundColor = [UIColor whiteColor];
        [composeButton setTitleColor:UIColorFromRGB(0x222222) forState:UIControlStateNormal];
    }
    
}

#pragma mark -
- (void)loadNewData {
    [super loadNewData];
    if (self.LookCharpterPLID != nil) {
        [HttpTools getCommentListInChapterWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.BookMessageModel._id],@"chapterid":self.LookCharpterPLID, @"page":@(self.page)} success:^(id  _Nonnull json) {
            CommentListModel *model = json;
            if (model.success) {
                if (model.manage == 1) {
                    self.jnumStr = [NSString stringWithFormat:@"%ld",(long)model.jnum];
                    
                    self.NARightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
                    [self.NARightBtn setTitle:Localized(@"AllCommentsManagementReview", nil) forState:UIControlStateNormal];
                    [self.NARightBtn setTitle:Localized(@"AllCommentsExitManagement", nil) forState:UIControlStateSelected];
                    self.NARightBtn.titleLabel.font = kFont(16);
                    [self.NARightBtn setTitleColor:HexStringColor(@"#3C3C3C") forState:UIControlStateNormal];
                    self.NARightBtn.selected = NO;
                    CGRect namerect = [Localized(@"AllCommentsManagementReview", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
                    self.NARightBtn.frame = CGRectMake(LL_ScreenWidth-namerect.size.width-15-21, LL_StatusBarHeight+6, namerect.size.width+21, 32);
                    
                    [self.NARightBtn addTarget:self action:@selector(PrepaidphonerecordsBtn) forControlEvents:UIControlEventTouchUpInside];
                    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]initWithCustomView:self.NARightBtn];
                }
                
                [self.dataMArray removeAllObjects];
                [self.dataMArray addObjectsFromArray:model.posts];
                [self.tableView reloadData];
                
                if (model.posts.count == 0) {
                    [self.tableView.mj_footer endRefreshingWithNoMoreData];
                } else {
                   [self.tableView.mj_footer resetNoMoreData];
                }
                [MBProgressHUD an_hideHudForView:self.view];
            } else {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
            !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        } failure:^(NSError * _Nonnull error) {
           [MBProgressHUD an_hideHudForView:self.view]; !self.tableView.mj_header.isRefreshing?:[self.tableView.mj_header endRefreshing];
        }];
    }
}

- (void)loadMoreData {
    [super loadMoreData];
    if (self.LookCharpterPLID != nil) {
        [HttpTools getCommentListInChapterWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.BookMessageModel._id],@"chapterid":self.LookCharpterPLID, @"page":@(self.page)} success:^(id  _Nonnull json) {
            CommentListModel *model = json;
            if (model.success) {
                [self.dataMArray addObjectsFromArray:model.posts];
                [self.tableView reloadData];
                
                if (model.posts.count == 0) {
                    [self.tableView.mj_footer endRefreshingWithNoMoreData];
                } else {
                    !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
                }
            } else {
                !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            !self.tableView.mj_footer.isRefreshing?:[self.tableView.mj_footer endRefreshing];
        }];
    }
}


#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataMArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    CommentModel *model = self.dataMArray[indexPath.row];
    // 礼物评论cell
    if ([model.type isEqualToString:@"gift"]) {
        BookDetailsGiftCommentTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([BookDetailsGiftCommentTableViewCell class])];
        cell.GLViewOpen = self.GLViewOpen;
        cell.jnumStr = self.jnumStr;
        cell.model = model;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        return cell;
    }else if ([model.type isEqualToString:@"pic"]) {
        BookDetailsZYHPicCommentTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([BookDetailsZYHPicCommentTableViewCell class])];
        cell.GLViewOpen = self.GLViewOpen;
        cell.jnumStr = self.jnumStr;
        cell.model = model;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.delegate = self;
        return cell;
    }
    
    // 正常评论cell
    BookDetailsNormalCommentTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([BookDetailsNormalCommentTableViewCell class])];
    cell.GLViewOpen = self.GLViewOpen;
    cell.jnumStr = self.jnumStr;
    cell.model = model;
    cell.delegate = self;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    CommentModel *model = self.dataMArray[indexPath.row];
    int openh = 0;
    int conh = 0;
    if ([self.GLViewOpen isEqualToString:@"Yes"]) {
        openh = 32;
    }
    if ([model.type isEqualToString:@"gift"]) {// 礼物评论cell //无回复125 有回复62+评论高度
        if ([model.replycount intValue]>0) {
            return 113 + 16+model.replyArrH+14+42+11+1+openh;
        }else{
            return 113 + 11+1+openh;
        }
    }else if ([model.type isEqualToString:@"pic"]) {
        if (model.contentH > model.contentOpenH) {
            //文本实际高度>最大高度，需要添加后缀
            if (model.cellISOpen == YES) {
                conh = model.contentCloseH;
            }else{
                conh = model.contentOpenH;
            }
        }else{
            conh = model.contentH;
        }
        if ([model.replycount intValue]>0) {
            return 67+conh+40+model.replyArrH+14+42+11+1+openh+98;
        }else{
            return 67+conh+24+11+1+openh+98;
        }
    }  else {
        if (model.contentH > model.contentOpenH) {
            //文本实际高度>最大高度，需要添加后缀
            if (model.cellISOpen == YES) {
                conh = model.contentCloseH;
            }else{
                conh = model.contentOpenH;
            }
        }else{
            conh = model.contentH;
        }
        if ([model.replycount intValue]>0) {
            return 67+conh+40+model.replyArrH+14+42+11+1+openh;
        }else{
            return 67+conh+24+11+1+openh;
        }
    }
//    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    //预设高度，宏自己的
    return 129;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    CommentModel *model = self.dataMArray[indexPath.row];
    CommentDetailsViewController *detailsVc = [[CommentDetailsViewController alloc] initWithModel:model];
    [self.navigationController pushViewController:detailsVc animated:YES];
}

-(void)BookDetailsNormalCommentTableCellClickCellmodel:(CommentModel *)Cellmodel WithBtnType:(NSString *)BtnType{
    if ([BtnType isEqualToString:@"ZK"]) {
        if (Cellmodel.contentH > Cellmodel.contentOpenH) {
            if (Cellmodel.cellISOpen == YES) {
                Cellmodel.cellISOpen = NO;
            }else{
                Cellmodel.cellISOpen = YES;
            }
            [self.tableView reloadData];
        }else{
            CommentDetailsViewController *detailsVc = [[CommentDetailsViewController alloc] initWithModel:Cellmodel];
            [self.navigationController pushViewController:detailsVc animated:YES];
        }
    }else if ([BtnType isEqualToString:@"PL"]) {
        @weakify(self);
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [weak_self presentPopupWindowLoginPage];
            return;
        }
        
        UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
        coverView.backgroundColor = UIColorFromRGB(0x222222);
        coverView.alpha = 0.1;
        [self.view addSubview:coverView];
        
        BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
        addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
        addCommentView.ID = Cellmodel._id;
        addCommentView.PLType = @"3";
        @weakify(addCommentView);
        @weakify(coverView);
        addCommentView.clickCancelBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
        };
        addCommentView.clickAddSuccessBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
            
            [weak_self loadNewData];
        };
        [self.view addSubview:addCommentView];
    }else{
        
    }
}

- (void)BookDetailsZYHPicCommentTableCellClickCellmodel:(CommentModel *)Cellmodel WithBtnType:(NSString *)BtnType{
    if ([BtnType isEqualToString:@"ZK"]) {
        if (Cellmodel.contentH > Cellmodel.contentOpenH) {
            if (Cellmodel.cellISOpen == YES) {
                Cellmodel.cellISOpen = NO;
            }else{
                Cellmodel.cellISOpen = YES;
            }
            [self.tableView reloadData];
        }else{
            CommentDetailsViewController *detailsVc = [[CommentDetailsViewController alloc] initWithModel:Cellmodel];
            [self.navigationController pushViewController:detailsVc animated:YES];
        }
    }else if ([BtnType isEqualToString:@"PL"]) {
        @weakify(self);
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [weak_self presentPopupWindowLoginPage];
            return;
        }
        
        UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
        coverView.backgroundColor = UIColorFromRGB(0x222222);
        coverView.alpha = 0.1;
        [self.view addSubview:coverView];
        
        BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
        addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
        addCommentView.ID = Cellmodel._id;
        addCommentView.PLType = @"3";
        @weakify(addCommentView);
        @weakify(coverView);
        addCommentView.clickCancelBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
        };
        addCommentView.clickAddSuccessBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
            
            [weak_self loadNewData];
        };
        [self.view addSubview:addCommentView];
    }else{
        
    }
}

- (void)BookDetailsGiftCommentTableViewCellClickCellmodel:(CommentModel *)Cellmodel WithBtnType:(NSString *)BtnType{
    if ([BtnType isEqualToString:@"PL"]) {
        @weakify(self);
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [weak_self presentPopupWindowLoginPage];
            return;
        }
        
        UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
        coverView.backgroundColor = UIColorFromRGB(0x222222);
        coverView.alpha = 0.1;
        [self.view addSubview:coverView];
        
        BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
        addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
        addCommentView.ID = Cellmodel._id;
        addCommentView.PLType = @"3";
        @weakify(addCommentView);
        @weakify(coverView);
        addCommentView.clickCancelBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
        };
        addCommentView.clickAddSuccessBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
            
            [weak_self loadNewData];
        };
        [self.view addSubview:addCommentView];
    }else{
        
    }
}

#pragma mark -

- (void)clickCompose {
    UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
    coverView.backgroundColor = UIColorFromRGB(0x222222);
    coverView.alpha = 0.1;
    [self.view addSubview:coverView];
    
    BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
    addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
    addCommentView.ID = self.BookMessageModel._id;
    addCommentView.chapterid = self.LookCharpterPLID;
    addCommentView.PLType = @"1";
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

#pragma mark -

- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight - NavigationHeight - kTabBarHeight, screenWidth, 49)];
        _bottomView.backgroundColor = [UIColor whiteColor];
        [_bottomView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:12];

    }
    return _bottomView;
}

- (void)PrepaidphonerecordsBtn{
    self.NARightBtn.selected = !self.NARightBtn.selected;
    
    if (self.NARightBtn.selected) {
        self.GLViewOpen = @"Yes";
    }else{
        self.GLViewOpen = @"No";
    }
    [self.tableView reloadData];
}

@end
