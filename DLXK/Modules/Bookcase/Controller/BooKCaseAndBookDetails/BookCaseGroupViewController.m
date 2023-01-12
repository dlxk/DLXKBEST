//
//  BookCaseGroupViewController.m
//  DLXK
//
//  Created by dlxk on 2022/5/18.
//

#import "BookCaseGroupViewController.h"

#import "RealmManager.h"
#import "BookCaseCollectionViewCell.h"
#import "BookCaseListCollectionViewCell.h"

#import "BookCaseListGroupCollectionViewCell.h"

#import "BookDBRLMObject.h"
#import <Realm/Realm.h>
#import "BookReadingRecordViewController.h"

#import "ZYHBookReadViewController.h"
#import "ShortReadMainViewController.h"

#import "BookReadRecordDBRLMObject.h"
#import "BookcaseGroupDBRLMObject.h"
#import "BookCaseGroupTableViewCell.h"

#import "SJSearchVC.h"
#import "ZYHReadDownloadView.h"
#import "RechargeViewController.h"
#import "LSYBatchSubscribeViewController.h"
#import "BulkSubscriptionViewController.h"
#import "AllCommentListViewController.h"

#import "RecomendTicketsView.h"
#import "RecommendTicketsModel.h"
#import "NewBookGiftView.h"

#import <FBSDKCoreKit/FBSDKCoreKit.h>
#import <FBSDKShareKit/FBSDKShareKit.h>
#import <TencentOpenAPI/TencentOAuth.h> //导入头文件
#import "WXApi.h"
#import "WXApiManager.h"
#import "WeiboSDK.h"
#import "QQShareManager.h"
@interface BookCaseGroupViewController ()<UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,BookCaseCollectionViewCellCellDelegate,BookCaseListCollectionViewCellDelegate,ZYHReadBookContentControllerDelegate,FBSDKSharingDelegate,UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) ZYHReadDownloadView *ReadDownloadView;
//简短的章节信息，不包含内容
@property (nonatomic,copy) NSArray <BookChapterDetailsModel *>*charpterDBs;
//章节id数组，排序和上面那个数组一样，通过取下标的方法定位章节位置
@property (nonatomic,copy) NSArray *charpterIDsArr;

@property (nonatomic, weak) RecomendTicketsView *ticketsView;

@property (nonatomic, strong) RecommendTicketsModel *ticketsModel;

@property (nonatomic, strong) UILabel *HeadNavigationTitleLab;

@property (nonatomic, strong) UILabel *HeadPLGLLab;
@property (nonatomic, strong) UILabel *HeadSmallTitleLab;

@property (nonatomic, strong) UIButton *NVLeftBtn;//返回
@property (nonatomic, strong) UIButton *NVRMoreBtn;//更多操作

@property (nonatomic, strong) UIButton *NVLeftJTBtn;//编辑模式返回箭头
@property (nonatomic, strong) UIButton *NVWCBtn;//完成

@property (nonatomic, strong) UICollectionView *collectionView;

@property (nonatomic, assign) CGSize BookCaseItemSize;

@property (nonatomic, assign) CGSize ListTypeBookItemSize;

@property (nonatomic, strong) UIView *removeBgView;
@property (nonatomic, strong) UIButton *NVQXBtn;//全选
@property (nonatomic, strong) UIButton *YDZFZBtn;//移动到分组
@property (nonatomic, strong) UIButton *removeButton;//删除

@property (nonatomic, strong) NSMutableArray *dataMArray;
@property (nonatomic, strong) NSMutableArray *selectedMArray;

@property (nonatomic, assign) NSInteger editType;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic ,strong) UIView *ConfirmView;
@property (nonatomic, strong) UIButton *ShowStyleBtn;
@property (nonatomic, strong) UIButton *GXStyleBtn;
@property (nonatomic, strong) UIButton *YDStyleBtn;
@property (nonatomic, strong) UIButton *SCStyleBtn;
@property (nonatomic, assign) NSInteger PXStyleType;

@property (nonatomic ,strong) BookModel *SelectModel;
@property (nonatomic ,strong) UIView *CellMoreView;
@property (nonatomic ,strong) UIImageView *CellClickBookCovreImgView;
@property (nonatomic ,strong) UILabel *CellClickBookTitleLab;
@property (nonatomic ,strong) UILabel *CellClickBookZZNameLab;
@property (nonatomic ,strong) UILabel *CellClickBookJJLab;
@property (nonatomic ,strong) UIButton *BQBtn1;
@property (nonatomic ,strong) UIButton *BQBtn2;
@property (nonatomic ,strong) UIButton *BQBtn3;
@property (nonatomic ,strong) UIButton *BQBtn4;
@property (nonatomic ,strong) UIImageView *CellClickBookZDImgView;
@property (nonatomic ,strong) UIImageView *CellClickBookDYImgView;
@property (nonatomic, assign) NSInteger YDDFZType;

@property (nonatomic ,strong) UIView *CellMoreFirstBtnView;
@property (nonatomic ,strong) UIView *CellMoreTwoBtnView;

@property (nonatomic ,strong) UIView *FXView;

@property (nonatomic ,strong) UIView *FXToFriendView;

@property (nonatomic,strong) UIView * Nodataview;

@property (nonatomic ,strong) UIView *YDZFZChooseTableView;
@property (nonatomic ,strong) UITableView *GroupTableView;
@property (nonatomic, strong) NSMutableArray *GroupDataArr;

@property (nonatomic ,strong) UIView *CreateGroupView;
@property (nonatomic ,strong) UILabel *CreateGroupTitleLab;
@property (nonatomic, strong) UITextField *NametextF;

@property (nonatomic, assign) int IsNight;
@end

@implementation BookCaseGroupViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [self loadData];
    [self ChangeLanguage];
}
- (void)ChangeLanguage{
    int aa = 1;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        aa = 1;
    }else{
        aa = 0;
    }
    if (self.IsNight == aa) {
        
    } else {
        TabBarViewController * NewTab = [[TabBarViewController alloc] init];
        NewTab.selectedIndex = 1;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
    }
}

- (void)loadData {
    [self.dataMArray removeAllObjects];
    
    NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
    NSString *userid;
    if (userJsonStr.length > 0) {
        UserModel *model = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
        userid = model.uid;
        
        [HttpTools getTicketsCountWithParams:@{} success:^(id  _Nonnull json) {
            RecommendTicketsModel *model = json;
            if (model.success) {
                self.ticketsModel = model;
            }
        } failure:^(NSError * _Nonnull error) {
        }];
    }else{
        userid = @"0";
    }
    
    RLMResults * results = [BookDBRLMObject BookGroupAllBooksWithGroupID:self.GroupID];
    BookcaseGroupDBRLMObject *BGDB = [BookcaseGroupDBRLMObject BookcaseGroupMessageWithGroupID:self.GroupID];
    _HeadNavigationTitleLab.text = [NSString stringWithFormat:@"%@",BGDB.groupName];
    _HeadSmallTitleLab.text = [NSString stringWithFormat:@"%@",BGDB.groupName];
    
    if (results.count == 0) {
        !self.collectionView.mj_header.isRefreshing?:[self.collectionView.mj_header endRefreshing];
        [self showNoDataView];
        self.Nodataview.hidden = NO;
        [self.collectionView reloadData];
        [self.navigationController popViewControllerAnimated:YES];
        return;
    }
    
    for (BookDBRLMObject *bookRLMObj in results) {
        BookModel *model = [[BookModel alloc] init];
        [model configWithBookRLMObj:bookRLMObj];
        [self.dataMArray addObject:model];
    }

    if (self.dataMArray.count == 0) {
        [self showNoDataView];
        self.Nodataview.hidden = NO;
        [self.collectionView.mj_footer endRefreshingWithNoMoreData];
    } else {
        [self.Nodataview removeFromSuperview];
        self.Nodataview = nil;
        if (!self.Nodataview.hidden) {
            self.Nodataview.hidden = YES;
        }
        [self.collectionView.mj_footer resetNoMoreData];
    }
    [self.collectionView reloadData];
    !self.collectionView.mj_header.isRefreshing?:[self.collectionView.mj_header endRefreshing];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.IsNight = 1;
    }else{
        self.IsNight = 0;
    }
    CGFloat width = floor((screenWidth - 12) / 3.0);
    CGFloat height = floor((width-24) * 130.0/97.0 + 90);
    _BookCaseItemSize = CGSizeMake(width, height);
    
    _ListTypeBookItemSize = CGSizeMake(screenWidth, 74);
    
    _HeadNavigationTitleLab = [[UILabel alloc]init];
    _HeadNavigationTitleLab.font = BoldFont(18);
    _HeadNavigationTitleLab.textColor = HexStringColor(@"#212121");
    _HeadNavigationTitleLab.textAlignment = 1;
    _HeadNavigationTitleLab.frame = CGRectMake(0, LL_StatusBarHeight, LL_ScreenWidth, 44);
    _HeadNavigationTitleLab.text = Localized(@"二次元", nil);
    _HeadNavigationTitleLab.hidden = NO;
    [self.view addSubview:_HeadNavigationTitleLab];
    
    _HeadPLGLLab = [[UILabel alloc]init];
    _HeadPLGLLab.font = BoldFont(20);
    _HeadPLGLLab.textColor = HexStringColor(@"#333333");
    _HeadPLGLLab.textAlignment = 1;
    _HeadPLGLLab.frame = CGRectMake(0, LL_StatusBarHeight, LL_ScreenWidth, 28);
    _HeadPLGLLab.text = Localized(@"批量管理", nil);
    _HeadPLGLLab.hidden = YES;
    [self.view addSubview:_HeadPLGLLab];
    
    _HeadSmallTitleLab = [[UILabel alloc]init];
    _HeadSmallTitleLab.font = kFont(10);
    _HeadSmallTitleLab.textColor = HexStringColor(@"#7F7F7F");
    _HeadSmallTitleLab.textAlignment = 1;
    _HeadSmallTitleLab.frame = CGRectMake(0, LL_StatusBarHeight+30, LL_ScreenWidth, 14);
    _HeadSmallTitleLab.hidden = YES;
    [self.view addSubview:_HeadNavigationTitleLab];
    
    _NVLeftBtn = [[UIButton alloc]init];
    _NVLeftBtn.frame = CGRectMake(5, LL_StatusBarHeight, 44, 44);
    [_NVLeftBtn setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [_NVLeftBtn addTarget:self action:@selector(ClickNavLeftBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_NVLeftBtn];

    _NVLeftJTBtn = [[UIButton alloc]init];
    _NVLeftJTBtn.frame = CGRectMake(5, LL_StatusBarHeight, 44, 44);
    [_NVLeftJTBtn setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [_NVLeftJTBtn addTarget:self action:@selector(ClickWCBtn) forControlEvents:UIControlEventTouchUpInside];
    _NVLeftJTBtn.hidden = YES;
    [self.view addSubview:_NVLeftJTBtn];

    _NVWCBtn = [[UIButton alloc]init];
    _NVWCBtn.frame = CGRectMake(LL_ScreenWidth-68, LL_StatusBarHeight, 68, 44);
    [_NVWCBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
    [_NVWCBtn setTitle:Localized(@"bookshelfwancheng", nil) forState:UIControlStateNormal];
    _NVWCBtn.titleLabel.font = kFont(16);
    [_NVWCBtn addTarget:self action:@selector(ClickWCBtn) forControlEvents:UIControlEventTouchUpInside];
    _NVWCBtn.hidden = YES;
    [self.view addSubview:_NVWCBtn];
    
    _NVRMoreBtn = [[UIButton alloc]init];
    _NVRMoreBtn.frame = CGRectMake(LL_ScreenWidth-51, LL_StatusBarHeight, 44, 44);
    [_NVRMoreBtn setImage:[UIImage imageNamed:@"sj_nav_more"] forState:UIControlStateNormal];
    [_NVRMoreBtn addTarget:self action:@selector(ClickMoreBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_NVRMoreBtn];
    
    _editType = 0;
    [self.view addSubview:self.collectionView];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        _HeadPLGLLab.textColor = HexStringColor(@"#333333");
        _HeadNavigationTitleLab.textColor = HexStringColor(@"#FFFFFF");
        _HeadSmallTitleLab.textColor = HexStringColor(@"#7F7F7F");
        [_NVLeftBtn setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        [_NVLeftJTBtn setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        [_NVWCBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        [_NVRMoreBtn setImage:[UIImage imageNamed:@"sj_nav_more_Dark"] forState:UIControlStateNormal];
        _collectionView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    // Do any additional setup after loading the view.
}

#pragma mark 0普通状态、1编辑状态、2全部选中状态
- (void)setEditType:(NSInteger)editType {
    _editType = editType;
    if (_editType == 0) {
        [self.removeBgView removeFromSuperview];
        _HeadNavigationTitleLab.hidden = YES;
    } else if (_editType == 1) {
        [self.selectedMArray removeAllObjects];
        _HeadNavigationTitleLab.hidden = NO;
        [self.view addSubview:self.removeBgView];
        _YDZFZBtn.enabled = NO;
        _YDZFZBtn.selected = NO;
        _removeButton.enabled = NO;
        _removeButton.selected = NO;
        [_removeButton setTitle:[NSString stringWithFormat:@"%@(0)",Localized(@"bookshelfshanchu", nil)] forState:UIControlStateNormal];
        _NVQXBtn.selected = NO;
    } else if (_editType == 2) {
        [self.selectedMArray removeAllObjects];
        [self.selectedMArray addObjectsFromArray:self.dataMArray];
        _HeadNavigationTitleLab.hidden = NO;
        [self.view addSubview:self.removeBgView];
        _YDZFZBtn.enabled = YES;
        _YDZFZBtn.selected = YES;
        _removeButton.enabled = YES;
        _removeButton.selected = YES;
        [_removeButton setTitle:[NSString stringWithFormat:@"%@(%lu)",Localized(@"bookshelfshanchu", nil), (unsigned long)self.selectedMArray.count] forState:UIControlStateNormal];
        _NVQXBtn.selected = YES;
    }
    [self.collectionView reloadData];
}
#pragma mark UICollectionView代理
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataMArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    if (_ShowType == 0) {
        BookCaseListCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ListCell" forIndexPath:indexPath];
        if (self.dataMArray.count>indexPath.row) {
            BookModel *model = self.dataMArray[indexPath.row];
            cell.IsInGVC = 1;
            cell.model = model;
            cell.delegate = self;
            if (_editType == 0) {
                cell.editType = 0;
            } else {
                if ([self.selectedMArray containsObject:model]) {
                    cell.editType = 2;
                } else {
                    cell.editType = 1;
                }
            }
        }
        return cell;
    }else{
        BookCaseCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([BookCaseCollectionViewCell class]) forIndexPath:indexPath];
        if (self.dataMArray.count>indexPath.row) {
            BookModel *model = self.dataMArray[indexPath.row];
            cell.IsInGVC = 1;
            cell.model = model;
            cell.delegate = self;
            if (_editType == 0) {
                cell.editType = 0;
            } else {
                if ([self.selectedMArray containsObject:model]) {
                    cell.editType = 2;
                } else {
                    cell.editType = 1;
                }
            }
        }
        return cell;
    }
}
//设置每行之间的距离
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
    if (_ShowType == 0) {
        return 16;
    }else{
        return 10;
    }
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
    return 0;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    if (_ShowType == 0) {
        return _ListTypeBookItemSize;
    }else{
        return _BookCaseItemSize;
    }
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    if (_ShowType == 0) {
        return UIEdgeInsetsMake(0, 0, 0, 0);
    }else{
        return UIEdgeInsetsMake(0, 0, 0, 12);//top, left, bottom, right
    }
}
#pragma mark collectionView点击选中
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row<self.dataMArray.count) {
        BookModel *model = self.dataMArray[indexPath.row];
        if (_editType == 0) {
            if ([model.zt isEqualToString:@"短篇"]) {
                ShortReadMainViewController * ShortVC= [[ShortReadMainViewController alloc] init];
                ShortVC.BookID = model._id;
                ShortVC.LastVCName = @"BookcaseViewController";
                [self.navigationController pushViewController:ShortVC animated:YES];
            }else{
                ZYHBookReadViewController *PageVc = [[ZYHBookReadViewController alloc] init];
                PageVc.ISZhiDingZhangJie = @"No";
                PageVc.bookDetaModel = model;
                PageVc.LastVCName = @"BookcaseViewController";
                [self.navigationController pushViewController:PageVc animated:YES];
            }
        } else {
            if ([self.selectedMArray containsObject:model]) {
                [self.selectedMArray removeObject:model];
            } else {
                [self.selectedMArray addObject:model];
            }
            [self.collectionView reloadData];
            
            if (self.selectedMArray.count > 0) {
                _removeButton.enabled = YES;
                _removeButton.selected = YES;
                _YDZFZBtn.enabled = YES;
                _YDZFZBtn.selected = YES;

                if (self.selectedMArray.count == self.dataMArray.count) {
                    _NVQXBtn.selected = YES;
                } else {
                    [_removeButton setTitle:[NSString stringWithFormat:@"%@(%lu)",Localized(@"bookshelfshanchu", nil), (unsigned long)self.selectedMArray.count] forState:UIControlStateNormal];
                    _NVQXBtn.selected = NO;
                }
            } else {
                [_removeButton setTitle:[NSString stringWithFormat:@"%@",Localized(@"bookshelfshanchu", nil)] forState:UIControlStateNormal];
                _removeButton.enabled = NO;
                _removeButton.selected = NO;
                _YDZFZBtn.enabled = NO;
                _YDZFZBtn.selected = NO;
                _NVQXBtn.selected = NO;
            }
        }
    }
}

//header的size
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section
{
    return CGSizeMake(LL_ScreenWidth, 0);
}

//通过设置SupplementaryViewOfKind 来设置头部或者底部的view，其中 ReuseIdentifier 的值必须和 注册是填写的一致
- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath
{
    UICollectionReusableView *headerView = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"reusableView" forIndexPath:indexPath];
    headerView.backgroundColor =[UIColor clearColor];
    
    for (UIView *view in headerView.subviews) {
        [view removeFromSuperview];
    }
    return headerView;
}

#pragma mark 打开移动到分组
- (void)ClickYDZFZBtn{
    [self maskBtnDidClick];
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    self.maskBtn.backgroundColor = HexStringColor(@"#000000");
    self.maskBtn.alpha = 0.55;
    [keyWin addSubview:self.YDZFZChooseTableView];
    [UIView animateWithDuration:0.3 animations:^{
        self.YDZFZChooseTableView.frame = CGRectMake(0, screenHeight-297, screenWidth, 297);
    } completion:^(BOOL finished) {

    }];
    RLMResults<BookcaseGroupDBRLMObject *> *Groups =[BookcaseGroupDBRLMObject allBookcaseGroup];
    self.GroupDataArr = [[NSMutableArray alloc]init];
    for (BookcaseGroupDBRLMObject *bookGroupObj in Groups) {
        NSDictionary * GDic = @{@"name":bookGroupObj.groupName,
                                @"gid":bookGroupObj.groupid,
        };
        [self.GroupDataArr addObject:GDic];
    }
    [self.GroupTableView reloadData];
}

- (void)clickRemove {
    for (BookModel *bookModel in self.selectedMArray) {
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:bookModel._id];
        [bookRLMObj updateBookMessage:^{
            bookRLMObj.joinbookcase = NO;
        }];
        NSLog(@"移除出书架%@",bookRLMObj);
        [HttpTools BookCaseBookshelfDelWithParams:@{@"_id":bookModel._id} Success:^(id  _Nonnull json) {
        } failure:^(NSError * _Nonnull error) {
        }];
    }
    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"booklistRemoveFromBookshelfTitle", nil) toView:self.view];
    [self loadData];
    [_removeButton setTitle:[NSString stringWithFormat:@"%@",Localized(@"bookshelfshanchu", nil)] forState:UIControlStateNormal];
    _removeButton.enabled = NO;
    _removeButton.selected = NO;
    _YDZFZBtn.enabled = NO;
    _YDZFZBtn.selected = NO;
    [self setEditType:0];
}

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight+20, screenWidth, screenHeight - LL_StatusBarAndNavigationBarHeight - kTabBarHeight-20) collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.backgroundColor = [UIColor whiteColor];
        [_collectionView registerNib:[UINib nibWithNibName:NSStringFromClass([BookCaseCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([BookCaseCollectionViewCell class])];
        [self.collectionView registerClass:[BookCaseListCollectionViewCell class] forCellWithReuseIdentifier:@"ListCell"];
        [self.collectionView registerClass:[BookCaseListGroupCollectionViewCell class] forCellWithReuseIdentifier:@"ListGroupCell"];
        //注册headerView  此处的ReuseIdentifier 必须和 cellForItemAtIndexPath 方法中 一致  均为reusableView
        [self.collectionView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"reusableView"];
        
        
        _collectionView.mj_header = [RefreshHeader headerWithRefreshingTarget:self refreshingAction:@selector(loadData)];
        
        _collectionView.dataSource = self;
        _collectionView.delegate = self;
    }
    return _collectionView;
}

- (UIView *)removeBgView {
    if (!_removeBgView) {
        _removeBgView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight - LL_TabbarSafeBottomMargin-42, screenWidth, 42+LL_TabbarSafeBottomMargin)];
        _removeBgView.backgroundColor = [UIColor whiteColor];
        
        _NVQXBtn = [[UIButton alloc]init];
        _NVQXBtn.frame = CGRectMake(0, 0, screenWidth/3.0, 42);
        [_NVQXBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        [_NVQXBtn setTitle:Localized(@"bookshelfSelectAllTitle", nil) forState:UIControlStateNormal];
        [_NVQXBtn setTitle:Localized(@"bookshelfSelectFanAllTitle", nil) forState:UIControlStateSelected];
        _NVQXBtn.titleLabel.font = kFont(16);
        [_NVQXBtn addTarget:self action:@selector(ClickQXBtn) forControlEvents:UIControlEventTouchUpInside];
        _NVQXBtn.selected = NO;
        [_removeBgView addSubview:_NVQXBtn];
        
        _YDZFZBtn = [[UIButton alloc]init];
        _YDZFZBtn.frame = CGRectMake(screenWidth/3.0, 0, screenWidth/3.0, 42);
        [_YDZFZBtn setTitleColor:HexStringColor(@"#BEBEBE") forState:UIControlStateNormal];
        [_YDZFZBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
        [_YDZFZBtn setTitle:Localized(@"移动至分组", nil) forState:UIControlStateNormal];
        _YDZFZBtn.titleLabel.font = kFont(16);
        _YDZFZBtn.selected = NO;
        _YDZFZBtn.enabled = NO;
        [_YDZFZBtn addTarget:self action:@selector(ClickYDZFZBtn) forControlEvents:UIControlEventTouchUpInside];
        [_removeBgView addSubview:_YDZFZBtn];
        
        _removeButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _removeButton.frame = CGRectMake(screenWidth/3.0*2.0, 0, screenWidth/3.0, 42);
        [_removeButton setTitle:[NSString stringWithFormat:@"%@(0)",Localized(@"bookshelfshanchu", nil)] forState:UIControlStateNormal];
        _removeButton.titleLabel.font = kFont(16);
        [_removeButton setTitleColor:HexStringColor(@"#BEBEBE") forState:UIControlStateNormal];
        [_removeButton setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        [_removeButton addTarget:self action:@selector(clickRemove) forControlEvents:UIControlEventTouchUpInside];
        _removeButton.enabled = NO;
        _removeButton.selected = NO;
        [_removeBgView addSubview:_removeButton];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _removeBgView.backgroundColor = HexStringColor(@"#1F1F1F");
            [_NVQXBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [_YDZFZBtn setTitleColor:HexStringColor(@"#626262") forState:UIControlStateNormal];
            [_YDZFZBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
            [_removeButton setTitleColor:HexStringColor(@"#626262") forState:UIControlStateNormal];
            [_removeButton setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        }
    }
    return _removeBgView;
}

- (NSMutableArray *)dataMArray {
    if (!_dataMArray) {
        _dataMArray = [NSMutableArray array];
    }
    return _dataMArray;
}

- (NSMutableArray *)selectedMArray {
    if (!_selectedMArray) {
        _selectedMArray = [NSMutableArray array];
    }
    return _selectedMArray;
}

- (NSMutableArray *)GroupDataArr {
    if (!_GroupDataArr) {
        _GroupDataArr = [[NSMutableArray alloc]init];
    }
    return _GroupDataArr;
}

- (void)ClickNavLeftBtn:(UIButton *)Btn{
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)goSearchView{
    SJSearchVC *searchVc = [[SJSearchVC alloc] init];
    NavigationViewController *nav = [[NavigationViewController alloc] initWithRootViewController:searchVc];
    nav.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:nav animated:NO completion:nil];
}

- (void)goHistoryView{
    BookReadingRecordViewController *moreVc = [[BookReadingRecordViewController alloc] init];
    moreVc.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:moreVc animated:YES];
}

#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    self.ConfirmView.alpha = 0;
    self.ReadDownloadView.frame = CGRectMake(0, screenHeight, screenWidth, 408);
    self.CellMoreView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 433);
    self.FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
    self.FXView = nil;
    self.maskBtn.alpha = 0;
    self.CellMoreView.hidden = YES;
    [self.YDZFZChooseTableView removeFromSuperview];
    [self.CreateGroupView removeFromSuperview];
    [self.ticketsView removeFromSuperview];
}

- (UIView *)CellMoreView {
    if (_CellMoreView == nil) {
        _CellMoreView = [[UIView alloc]init];
        _CellMoreView.backgroundColor = [UIColor whiteColor];
        _CellMoreView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 433);
        [_CellMoreView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:12];
        
        _CellClickBookCovreImgView = [[UIImageView alloc]init];
        _CellClickBookCovreImgView.frame = CGRectMake(18, 18, 50, 67);
        _CellClickBookCovreImgView.layer.cornerRadius = 3;
        _CellClickBookCovreImgView.layer.masksToBounds = YES;
        [_CellMoreView addSubview:_CellClickBookCovreImgView];
        
        _CellClickBookTitleLab = [[UILabel alloc]init];
        _CellClickBookTitleLab.frame = CGRectMake(76, 26, LL_ScreenWidth-76-18-54, 22);
        _CellClickBookTitleLab.font = BoldFont(16);
        _CellClickBookTitleLab.textColor = HexStringColor(@"#333333");
        [_CellMoreView addSubview:_CellClickBookTitleLab];
        
        _CellClickBookZZNameLab = [[UILabel alloc]init];
        _CellClickBookZZNameLab.frame = CGRectMake(76, 59, LL_ScreenWidth-76-18-54, 18);
        _CellClickBookZZNameLab.font = kFont(13);
        _CellClickBookZZNameLab.textColor = HexStringColor(@"#AAAAAA");
        [_CellMoreView addSubview:_CellClickBookZZNameLab];
        
        UIButton *xqbtn = [[UIButton alloc]init];
        [xqbtn setTitle:[NSString stringWithFormat:@"%@",Localized(@"详情", nil)] forState:UIControlStateNormal];
        [xqbtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        xqbtn.frame = CGRectMake(LL_ScreenWidth-18-54, 25, 54, 23);
        xqbtn.titleLabel.font = kFont(12);
        xqbtn.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.15];
        xqbtn.layer.cornerRadius = 11.5;
        xqbtn.layer.masksToBounds = YES;
        [xqbtn addTarget:self action:@selector(GOSJXQ) forControlEvents:UIControlEventTouchUpInside];
        [_CellMoreView addSubview:xqbtn];
        
        _CellClickBookJJLab = [[UILabel alloc]init];
        _CellClickBookJJLab.frame = CGRectMake(18, 94, LL_ScreenWidth-36, 123);
        _CellClickBookJJLab.font = kFont(14);
        _CellClickBookJJLab.textColor = HexStringColor(@"#747474");
        _CellClickBookJJLab.numberOfLines = 0;
        [_CellMoreView addSubview:_CellClickBookJJLab];
        
        _BQBtn1 = [[UIButton alloc]init];
        _BQBtn1.backgroundColor = HexStringColor(@"#F6F7F8");
        _BQBtn1.layer.cornerRadius = 14;
        [_BQBtn1 setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        _BQBtn1.titleLabel.font = kFont(12);
        [_CellMoreView addSubview:_BQBtn1];
        
        _BQBtn2 = [[UIButton alloc]init];
        _BQBtn2.backgroundColor = HexStringColor(@"#F6F7F8");
        _BQBtn2.layer.cornerRadius = 14;
        [_BQBtn2 setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        _BQBtn2.titleLabel.font = kFont(12);
        [_CellMoreView addSubview:_BQBtn2];
        
        _BQBtn3 = [[UIButton alloc]init];
        _BQBtn3.backgroundColor = HexStringColor(@"#F6F7F8");
        _BQBtn3.layer.cornerRadius = 14;
        [_BQBtn3 setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        _BQBtn3.titleLabel.font = kFont(12);
        [_CellMoreView addSubview:_BQBtn3];
        
        _BQBtn4 = [[UIButton alloc]init];
        _BQBtn4.backgroundColor = HexStringColor(@"#F6F7F8");
        _BQBtn4.layer.cornerRadius = 14;
        [_BQBtn4 setTitleColor:HexStringColor(@"#9D9D9D") forState:UIControlStateNormal];
        _BQBtn4.titleLabel.font = kFont(12);
        [_CellMoreView addSubview:_BQBtn4];
        
        [self.BQBtn1 addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self.BQBtn2 addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self.BQBtn3 addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        [self.BQBtn4 addTarget:self action:@selector(ClikcBQBtn:) forControlEvents:UIControlEventTouchUpInside];
        
        _CellMoreFirstBtnView = [[UIView alloc]init];
        _CellMoreFirstBtnView.frame = CGRectMake(0, 248, LL_ScreenWidth, 74);
        _CellMoreFirstBtnView.backgroundColor = [UIColor clearColor];
        [_CellMoreView addSubview:_CellMoreFirstBtnView];
        
        _CellMoreTwoBtnView = [[UIView alloc]init];
        _CellMoreTwoBtnView.frame = CGRectMake(0, 322, LL_ScreenWidth, 74);
        _CellMoreTwoBtnView.backgroundColor = [UIColor clearColor];
        [_CellMoreView addSubview:_CellMoreTwoBtnView];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _CellMoreView.backgroundColor = HexStringColor(@"#1F1F1F");
            _CellClickBookTitleLab.textColor = HexStringColor(@"#FFFFFF");
            _CellClickBookZZNameLab.textColor = HexStringColor(@"#707070");
            _CellClickBookJJLab.textColor = HexStringColor(@"#878787");
            _BQBtn1.backgroundColor = HexStringColor(@"#2C2C2C");
            [_BQBtn1 setTitleColor:HexStringColor(@"#7F7F7F") forState:UIControlStateNormal];
            _BQBtn2.backgroundColor = HexStringColor(@"#2C2C2C");
            [_BQBtn2 setTitleColor:HexStringColor(@"#7F7F7F") forState:UIControlStateNormal];
            _BQBtn3.backgroundColor = HexStringColor(@"#2C2C2C");
            [_BQBtn3 setTitleColor:HexStringColor(@"#7F7F7F") forState:UIControlStateNormal];
            _BQBtn4.backgroundColor = HexStringColor(@"#2C2C2C");
            [_BQBtn4 setTitleColor:HexStringColor(@"#7F7F7F") forState:UIControlStateNormal];
        }
    }
    return _CellMoreView;
}

- (void)TJBBToDuanPianView{
    NSArray *imgnamearr1 = @[@"BookCase_icon_SwitchNo",@"BookCase_icon_PLQ",@"BookCase_icon_DSZP",@"BookCase_icon_YDFZ"];
    NSArray *imgnamearr2 = @[@"BookCase_icon_YCZP"];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        imgnamearr1 = @[@"BookCase_icon_SwitchNo_Dark",@"BookCase_icon_PLQ_Dark",@"BookCase_icon_DSZP_Dark",@"BookCase_icon_YDFZ_Dark"];
        imgnamearr2 = @[@"BookCase_icon_YCZP_Dark"];
    }
    
    NSArray *labelnamearr1 = @[Localized(@"置顶", nil),Localized(@"评论区", nil),Localized(@"打赏作品", nil),Localized(@"移到分组", nil)];
    NSArray *labelnamearr2 = @[Localized(@"移除作品", nil)];
    
    for (int i = 0; i<4; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*LL_ScaleWidth(103.5), 0, LL_ScaleWidth(103.5), 74);
        [_CellMoreFirstBtnView addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView).offset(10);
            make.centerX.equalTo(GNView);
            make.height.equalTo(22);
            make.width.equalTo(22);
        }];
        
        if (i == 0) {
            [GNImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(13);
                make.centerX.equalTo(GNView);
                make.height.equalTo(19);
                make.width.equalTo(34);
            }];
            self.CellClickBookZDImgView = GNImgV;
        }
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 44, LL_ScaleWidth(103.5), 20);
        CYGNLab.text = labelnamearr1[i];
        CYGNLab.textColor = HexStringColor(@"#333333");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            CYGNLab.textColor = HexStringColor(@"#FFFFFF");
        }
        CYGNLab.font = kFont(14);
        CYGNLab.textAlignment = 1;
        [GNView addSubview:CYGNLab];
        
        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(103.5), 74);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickDPGN:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
    }
    
    for (int i = 0; i<imgnamearr2.count; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*LL_ScaleWidth(103.5), 0, LL_ScaleWidth(103.5), 74);
        [_CellMoreTwoBtnView addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        GNImgV.image = [UIImage imageNamed:imgnamearr2[i]];
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView).offset(10);
            make.centerX.equalTo(GNView);
            make.height.equalTo(22);
            make.width.equalTo(22);
        }];
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 44, LL_ScaleWidth(103.5), 20);
        CYGNLab.text = labelnamearr2[i];
        CYGNLab.textColor = HexStringColor(@"#333333");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            CYGNLab.textColor = HexStringColor(@"#FFFFFF");
        }
        CYGNLab.font = kFont(14);
        CYGNLab.textAlignment = 1;
        [GNView addSubview:CYGNLab];
        
        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(103.5), 74);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickDPCY:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
    }
}

- (void)ClickDPGN:(UIButton *)Btn{
    if (Btn.tag == 0) {//置顶
        if (self.CellClickBookZDImgView.tag == 1) {
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.bookcaseTop = NO;
            }];
            self.CellClickBookZDImgView.tag = 0;
            self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
            }
            [self loadData];
        }else{
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.bookcaseTop = YES;
                bookRLMObj.SJSZTopTime = [[NSDate date] timeIntervalSince1970];
            }];
            self.CellClickBookZDImgView.tag = 1;
            self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
            [self loadData];
        }
    }else if (Btn.tag == 1){//评论区
        [self maskBtnDidClick];
        AllCommentListViewController *listVc = [[AllCommentListViewController alloc] initWithID:self.SelectModel._id];
        [self.navigationController pushViewController:listVc animated:YES];
    }else if (Btn.tag == 2){//打赏
        [self maskBtnDidClick];
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [self presentPopupWindowLoginPage];
            return;
        }
        NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
        RankView.bookId = self.SelectModel._id;
        RankView.cid = @"";
        RankView.did = @"";
        RankView.OpenHead = @"No";
        RankView.bookName = self.SelectModel.title;
        [RankView loadFansGiftData];
    }else if (Btn.tag == 3){//自定义分组
        [self maskBtnDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        self.maskBtn.backgroundColor = HexStringColor(@"#000000");
        self.maskBtn.alpha = 0.55;
        [keyWin addSubview:self.YDZFZChooseTableView];
        self.YDDFZType = 1;
        [UIView animateWithDuration:0.3 animations:^{
            self.YDZFZChooseTableView.frame = CGRectMake(0, screenHeight-297, screenWidth, 297);
        } completion:^(BOOL finished) {

        }];
        RLMResults<BookcaseGroupDBRLMObject *> *Groups =[BookcaseGroupDBRLMObject allBookcaseGroup];
        self.GroupDataArr = [[NSMutableArray alloc]init];
        for (BookcaseGroupDBRLMObject *bookGroupObj in Groups) {
            NSDictionary * GDic = @{@"name":bookGroupObj.groupName,
                                    @"gid":bookGroupObj.groupid,
            };
            [self.GroupDataArr addObject:GDic];
        }
        [self.GroupTableView reloadData];
    }
}

- (void)ClickDPCY:(UIButton *)Btn{
    [self maskBtnDidClick];
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.SelectModel._id];
    if (bookRLMObj) {
        RealmManager *manager = [[RealmManager alloc] init];
        [manager updateRealm:^{
            bookRLMObj.joinbookcase = NO;
        }];
        NSLog(@"移除出书架%@",bookRLMObj);
    }
    [HttpTools BookCaseBookshelfDelWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.SelectModel._id]} Success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            
        }else {

        }
    } failure:^(NSError * _Nonnull error) {

    }];
    [self loadData];
}

- (void)TJBBToFirstView{
    NSArray *imgnamearr1 = @[@"BookCase_icon_SwitchNo",@"BookCase_icon_SwitchNo",@"BookCase_icon_PLXZ",@"BookCase_icon_PLQ"];
    NSArray *imgnamearr2 = @[@"BookCase_icon_DSZP",@"BookCase_icon_TJP",@"BookCase_icon_YDFZ",@"BookCase_icon_YCZP"];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        imgnamearr1 = @[@"BookCase_icon_SwitchNo_Dark",@"BookCase_icon_SwitchNo_Dark",@"BookCase_icon_PLXZ_Dark",@"BookCase_icon_PLQ_Dark"];
        imgnamearr2 = @[@"BookCase_icon_DSZP_Dark",@"BookCase_icon_TJP_Dark",@"BookCase_icon_YDFZ_Dark",@"BookCase_icon_YCZP_Dark"];
    }
    NSArray *labelnamearr1 = @[Localized(@"置顶", nil),Localized(@"ReadTopPopZDDYTitle", nil),Localized(@"批量下载", nil),Localized(@"评论区", nil)];
    NSArray *labelnamearr2 = @[Localized(@"打赏作品", nil),Localized(@"投推荐票", nil),Localized(@"移到分组", nil),Localized(@"移除作品", nil)];
    
    for (int i = 0; i<4; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*LL_ScaleWidth(103.5), 0, LL_ScaleWidth(103.5), 74);
        [_CellMoreFirstBtnView addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView).offset(10);
            make.centerX.equalTo(GNView);
            make.height.equalTo(22);
            make.width.equalTo(22);
        }];
        
        if (i == 0) {
            [GNImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(13);
                make.centerX.equalTo(GNView);
                make.height.equalTo(19);
                make.width.equalTo(34);
            }];
            self.CellClickBookZDImgView = GNImgV;
        }
        
        if (i == 1) {
            [GNImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(13);
                make.centerX.equalTo(GNView);
                make.height.equalTo(19);
                make.width.equalTo(34);
            }];
            self.CellClickBookDYImgView = GNImgV;
        }
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 44, LL_ScaleWidth(103.5), 20);
        CYGNLab.text = labelnamearr1[i];
        CYGNLab.textColor = HexStringColor(@"#333333");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            CYGNLab.textColor = HexStringColor(@"#FFFFFF");
        }
        CYGNLab.font = kFont(14);
        CYGNLab.textAlignment = 1;
        [GNView addSubview:CYGNLab];
        
        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(103.5), 74);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickGN:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
    }
    
    for (int i = 0; i<4; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*LL_ScaleWidth(103.5), 0, LL_ScaleWidth(103.5), 74);
        [_CellMoreTwoBtnView addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        GNImgV.image = [UIImage imageNamed:imgnamearr2[i]];
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView).offset(10);
            make.centerX.equalTo(GNView);
            make.height.equalTo(22);
            make.width.equalTo(22);
        }];
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 44, LL_ScaleWidth(103.5), 20);
        CYGNLab.text = labelnamearr2[i];
        CYGNLab.textColor = HexStringColor(@"#333333");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            CYGNLab.textColor = HexStringColor(@"#FFFFFF");
        }
        CYGNLab.font = kFont(14);
        CYGNLab.textAlignment = 1;
        [GNView addSubview:CYGNLab];

        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(103.5), 74);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickCY:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
    }
}

- (void)ClickGN:(UIButton *)Btn{
    if (Btn.tag == 0) {//置顶
        if (self.CellClickBookZDImgView.tag == 1) {
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.bookcaseTop = NO;
            }];
            self.CellClickBookZDImgView.tag = 0;
            self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
            }
            [self loadData];
        }else{
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.bookcaseTop = YES;
                bookRLMObj.SJSZTopTime = [[NSDate date] timeIntervalSince1970];
            }];
            self.CellClickBookZDImgView.tag = 1;
            self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
            [self loadData];
        }
    }else if (Btn.tag == 1){//订阅
        [self ClickZDGM];
    }else if (Btn.tag == 2){//批量下载
//        [self maskBtnDidClick];
//        [self p_updateChapterYWXYB];
//        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
//        [keyWin addSubview:self.maskBtn];
//        self.maskBtn.alpha = 0.55;
//        [keyWin addSubview:self.ReadDownloadView];
//        self.ReadDownloadView.delegate = self;
//        self.ReadDownloadView.chapter = 0;
//        self.ReadDownloadView.NowReadbookDetaModel = self.SelectModel;
//        self.ReadDownloadView.list = self.charpterDBs;
//        [UIView animateWithDuration:0.3 animations:^{
//            self.ReadDownloadView.frame = CGRectMake(0, screenHeight-388, screenWidth, 408);
//        } completion:^(BOOL finished) {
//
//        }];
        [self maskBtnDidClick];
        LSYBatchSubscribeViewController *vc = [[LSYBatchSubscribeViewController alloc] init];
        vc.BookMessageModel = self.SelectModel;
        [self.navigationController pushViewController:vc animated:YES];
//        BulkSubscriptionViewController *vc = [[BulkSubscriptionViewController alloc] init];
//        vc.BookMessageModel = self.SelectModel;
//        [self.navigationController pushViewController:vc animated:YES];
    }else if (Btn.tag == 3){//评论区
        [self maskBtnDidClick];
        AllCommentListViewController *listVc = [[AllCommentListViewController alloc] initWithID:self.SelectModel._id];
        [self.navigationController pushViewController:listVc animated:YES];
    }
}
#pragma mark 批量订阅
- (void)lsySubscribeViewSubcribeBatchChapter{
    [self maskBtnDidClick];
    BulkSubscriptionViewController *vc = [[BulkSubscriptionViewController alloc] init];
    vc.BookMessageModel = self.SelectModel;
    [self.navigationController pushViewController:vc animated:YES];
}//
#pragma mark 充值
- (void)lsySubscribeViewGotoCharge{
    [self maskBtnDidClick];
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentPopupWindowLoginPage];
        return;
    }
    RechargeViewController *rechargeVc = [[RechargeViewController alloc] init];
    [self.navigationController pushViewController:rechargeVc animated:YES];
}//

- (void)ClickCY:(UIButton *)Btn{
    if (Btn.tag == 0) {//打赏
        [self maskBtnDidClick];
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [self presentPopupWindowLoginPage];
            return;
        }
        NewBookGiftView *RankView = [[NewBookGiftView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight)];
        RankView.bookId = self.SelectModel._id;
        RankView.cid = @"";
        RankView.did = @"";
        RankView.OpenHead = @"No";
        RankView.bookName = self.SelectModel.title;
        [RankView loadFansGiftData];
    }else if (Btn.tag == 1){//推荐票
        [self maskBtnDidClick];
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [self presentPopupWindowLoginPage];
            return;
        }
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        self.maskBtn.backgroundColor = HexStringColor(@"#000000");
        self.maskBtn.alpha = 0.55;
        @weakify(self);
        RecomendTicketsView *ticketsView = [RecomendTicketsView loadFromXIB];
        ticketsView.bookId = weak_self.SelectModel._id;
        ticketsView.ticketsCount = weak_self.ticketsModel.had;
        CGFloat tickwidth = floor((screenWidth - 40 - 16 * 4)/5);
        ticketsView.frame = CGRectMake(0, weak_self.view.ZH_height - 217 - SAFEAREABOTTOMHEIGHT - tickwidth*2, screenWidth, 217 + SAFEAREABOTTOMHEIGHT+tickwidth*2);
        ticketsView.ViewCloseBlock = ^{
            [weak_self maskBtnDidClick];
        };
        ticketsView.recommendSuccessBlock = ^{
            [HttpTools getTicketsCountWithParams:@{} success:^(id  _Nonnull json) {
                RecommendTicketsModel *model = json;
                if (model.success) {
                    weak_self.ticketsModel = model;
                    weak_self.ticketsView.ticketsCount = weak_self.ticketsModel.had;
                }
            } failure:^(NSError * _Nonnull error) {
            }];
        };
        [keyWin addSubview:ticketsView];
        weak_self.ticketsView = ticketsView;
    }else if (Btn.tag == 2){//分享作品
        [self maskBtnDidClick];
//        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
//        [keyWin addSubview:self.maskBtn];
//        self.maskBtn.alpha = 0.55;
//        [keyWin addSubview:self.FXView];
//        self.FXView.frame = CGRectMake(0, LL_ScreenHeight-331, LL_ScreenWidth, 331);
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        self.maskBtn.backgroundColor = HexStringColor(@"#000000");
        self.maskBtn.alpha = 0.55;
        [keyWin addSubview:self.YDZFZChooseTableView];
        self.YDDFZType = 1;
        [UIView animateWithDuration:0.3 animations:^{
            self.YDZFZChooseTableView.frame = CGRectMake(0, screenHeight-297, screenWidth, 297);
        } completion:^(BOOL finished) {

        }];
        RLMResults<BookcaseGroupDBRLMObject *> *Groups =[BookcaseGroupDBRLMObject allBookcaseGroup];
        self.GroupDataArr = [[NSMutableArray alloc]init];
        for (BookcaseGroupDBRLMObject *bookGroupObj in Groups) {
            NSDictionary * GDic = @{@"name":bookGroupObj.groupName,
                                    @"gid":bookGroupObj.groupid,
            };
            [self.GroupDataArr addObject:GDic];
        }
        [self.GroupTableView reloadData];
    }else if (Btn.tag == 3){//移除
        [self maskBtnDidClick];
        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:self.SelectModel._id];
        if (bookRLMObj) {
            RealmManager *manager = [[RealmManager alloc] init];
            [manager updateRealm:^{
                bookRLMObj.joinbookcase = NO;
            }];
            NSLog(@"移除出书架%@",bookRLMObj);
        }
        [HttpTools BookCaseBookshelfDelWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.SelectModel._id]} Success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                
            }else {

            }
        } failure:^(NSError * _Nonnull error) {

        }];
        [self loadData];
    }
}

- (void)ClickZDGM{
    if (self.CellClickBookDYImgView.tag == 1) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"SureQXZDDYTitle", nil) preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            if (@available(iOS 13.0, *)) {
                alertController.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
            }
            [cancel setValue:HexStringColor(@"#FFFFFF") forKey:@"titleTextColor"];
        }
        UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
            [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.SelectModel._id]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:nil];
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
        //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                    if ([resDic[@"status"] intValue]==1) {
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = YES;
                        }];
                        self.CellClickBookDYImgView.tag = 1;
                        self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
                    }else{
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = NO;
                        }];
                        self.CellClickBookDYImgView.tag = 0;
                        self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
                        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                            self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
                        }
                    }
                }else {
                    [MBProgressHUD an_hideHudForView:nil];
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:nil];

            }];
        }];
        [alertController addAction:ok];
        [alertController addAction:cancel];
        [self presentViewController:alertController animated:YES completion:nil];
    }else{
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.SelectModel._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
    //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                if ([resDic[@"status"] intValue]==1) {
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = YES;
                    }];
                    self.CellClickBookDYImgView.tag = 1;
                    self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
                }else{
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = NO;
                    }];
                    self.CellClickBookDYImgView.tag = 0;
                    self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
                    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                        self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
                    }
                }
            }else {
                [MBProgressHUD an_hideHudForView:nil];
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];

        }];
    }
}
#pragma mark 右上更多
- (UIView *)ConfirmView {
    if (_ConfirmView == nil) {
        _ConfirmView = [[UIView alloc]init];
        _ConfirmView.backgroundColor = [UIColor clearColor];
        _ConfirmView.frame = CGRectMake(LL_ScreenWidth-193, LL_StatusBarHeight + 13, 193, 174);
   
        UIImageView *BGimage = [[UIImageView alloc]init];
//        BGimage.contentMode = UIViewContentModeScaleAspectFill;//UIViewContentModeScaleAspectFill
        [_ConfirmView addSubview:BGimage];
        BGimage.frame = CGRectMake(0, 0, 193, 174);
        BGimage.image = [UIImage imageNamed:@"sj_img_FZGLBGImg"];
        
        UIButton *btn = [[UIButton alloc]init];
        [btn setImage:[UIImage imageNamed:@"sj_icon_more_PL"] forState:UIControlStateNormal];
        [btn setTitle:[NSString stringWithFormat:@"%@",Localized(@" 批量管理", nil)] forState:UIControlStateNormal];
        [btn setTitleColor:HexStringColor(@"#3C3C3C") forState:UIControlStateNormal];
        btn.frame = CGRectMake(20, 38, 160, 20);
        btn.titleLabel.font = kFont(16);
        [btn addTarget:self action:@selector(PublishCommissioned) forControlEvents:UIControlEventTouchUpInside];
        [_ConfirmView addSubview:btn];
        
        _ShowStyleBtn = [[UIButton alloc]init];
        [_ShowStyleBtn setImage:[UIImage imageNamed:@"sj_icon_more_CMMFZ"] forState:UIControlStateNormal];
        [_ShowStyleBtn setTitle:[NSString stringWithFormat:@"%@",Localized(@" 重命名分组", nil)] forState:UIControlStateNormal];
        [_ShowStyleBtn setTitleColor:HexStringColor(@"#3C3C3C") forState:UIControlStateNormal];
        _ShowStyleBtn.frame = CGRectMake(20, 78, 160, 20);
        _ShowStyleBtn.titleLabel.font = kFont(16);
        [_ShowStyleBtn addTarget:self action:@selector(ClickCMMBtn) forControlEvents:UIControlEventTouchUpInside];
        [_ConfirmView addSubview:_ShowStyleBtn];
                
        UIButton *btn2 = [[UIButton alloc]init];
        [btn2 setImage:[UIImage imageNamed:@"sj_icon_more_JSFZ"] forState:UIControlStateNormal];
        [btn2 setTitle:[NSString stringWithFormat:@"%@",Localized(@" 解散分组", nil)] forState:UIControlStateNormal];
        [btn2 setTitleColor:HexStringColor(@"#3C3C3C") forState:UIControlStateNormal];
        [btn2 setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        btn2.frame = CGRectMake(20, 118, 160, 20);
        btn2.titleLabel.font = kFont(16);
        btn2.tag =1;
        [btn2 addTarget:self action:@selector(ClickJSBtn) forControlEvents:UIControlEventTouchUpInside];
        [_ConfirmView addSubview:btn2];
        
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ConfirmView).offset(38);
            make.left.equalTo(self.ConfirmView).offset(35);
            make.height.equalTo(20);
        }];
        
        [_ShowStyleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ConfirmView).offset(78);
            make.left.equalTo(self.ConfirmView).offset(35);
            make.height.equalTo(20);
        }];
        
        [btn2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.ConfirmView).offset(118);
            make.left.equalTo(self.ConfirmView).offset(35);
            make.height.equalTo(20);
        }];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            BGimage.image = [UIImage imageNamed:@"sj_img_FZGLBGImg_Dark"];
            
            [btn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [btn2 setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [_ShowStyleBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            
            
            [btn setImage:[UIImage imageNamed:@"sj_icon_more_PL_Dark"] forState:UIControlStateNormal];
            
            [_ShowStyleBtn setImage:[UIImage imageNamed:@"sj_icon_more_CMMFZ_Dark"] forState:UIControlStateNormal];
            
            [btn2 setImage:[UIImage imageNamed:@"sj_icon_more_JSFZ_Dark"] forState:UIControlStateNormal];
            
        }
    }
    return _ConfirmView;
}

- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.backgroundColor = HexStringColor(@"#000000");
        _maskBtn.alpha = 0.55;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}
#pragma mark 进入编辑模式
- (void)PublishCommissioned{
    [self maskBtnDidClick];
    _NVLeftBtn.hidden = YES;
    _NVRMoreBtn.hidden = YES;
    
    _NVWCBtn.hidden = NO;
    _NVLeftJTBtn.hidden = NO;
    [self setEditType:1];
}

- (void)ClickWCBtn{
    _NVLeftBtn.hidden = NO;
    _NVRMoreBtn.hidden = NO;
    
    _NVWCBtn.hidden = YES;
    _NVLeftJTBtn.hidden = YES;
    [self setEditType:0];
}

- (void)ClickQXBtn{
    if (self.selectedMArray.count == self.dataMArray.count) {
        [self setEditType:1];
    }else{
        [self setEditType:2];
    }
}

- (void)ListCellClickCellmodel:(BookModel *)Cellmodel{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.CellMoreView];
    [self.CellMoreFirstBtnView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview) withObject:nil];
    [self.CellMoreTwoBtnView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview) withObject:nil];
    if ([Cellmodel.zt isEqualToString:@"短篇"]) {
        [self TJBBToDuanPianView];
    } else {
        [self TJBBToFirstView];
    }
    [HttpTools getBookDetailsWithParams:@{@"id":[NSString stringWithFormat:@"%@",Cellmodel._id]} success:^(id  _Nonnull json) {
        BookModel *FHm = json;
        if (FHm.success) {
            self.SelectModel = FHm;
            [self.CellClickBookCovreImgView loadImageWithUrl:FHm.cover placeHolder:nil];
            self.CellClickBookTitleLab.text = FHm.title;
            self.CellClickBookZZNameLab.text = FHm.author;
            
            NSString *contentStr = FHm.longIntro;
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.alignment = NSTextAlignmentJustified;
            paragraphStyle.lineSpacing = 7; // 调整行间距
            NSMutableAttributedString *attStr = [[NSMutableAttributedString alloc] initWithString:contentStr attributes:@{NSFontAttributeName:kFont(14)}];
            [attStr addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#747474") range:NSMakeRange(0, contentStr.length)];
            [attStr addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, contentStr.length)];
            self.CellClickBookJJLab.attributedText = attStr;
            [self SetViewBQmodel:FHm];
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",FHm._id]];
            if (bookRLMObj.AutoOpen == YES) {
                self.CellClickBookDYImgView.tag = 1;
                self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
            }else{
                self.CellClickBookDYImgView.tag = 0;
                self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
                }
            }
            if (bookRLMObj.bookcaseTop == YES) {
                self.CellClickBookZDImgView.tag = 1;
                self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
            }else{
                self.CellClickBookZDImgView.tag = 0;
                self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
                }
            }
        }else{
        }
    } failure:^(NSError * _Nonnull error) {
    }];
    self.maskBtn.backgroundColor = HexStringColor(@"#000000");
    self.maskBtn.alpha = 0.55;
    self.CellMoreView.hidden = NO;
    [UIView animateWithDuration:0.1 animations:^{
        self.CellMoreView.frame = CGRectMake(0, LL_ScreenHeight-433, LL_ScreenWidth, 433);
    } completion:^(BOOL finished) {
        
    }];
}

- (void)ItemCellClickCellmodel:(BookModel *)Cellmodel{
    self.SelectModel = Cellmodel;
    
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.CellMoreView];
    [self.CellMoreFirstBtnView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview) withObject:nil];
    [self.CellMoreTwoBtnView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview) withObject:nil];
    if ([Cellmodel.zt isEqualToString:@"短篇"]) {
        [self TJBBToDuanPianView];
    } else {
        [self TJBBToFirstView];
    }
    [HttpTools getBookDetailsWithParams:@{@"id":[NSString stringWithFormat:@"%@",Cellmodel._id]} success:^(id  _Nonnull json) {
        BookModel *FHm = json;
        if (FHm.success) {
            self.SelectModel = FHm;
            [self.CellClickBookCovreImgView loadImageWithUrl:FHm.cover placeHolder:nil];
            self.CellClickBookTitleLab.text = FHm.title;
            self.CellClickBookZZNameLab.text = FHm.author;
            
            NSString *contentStr = FHm.longIntro;
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.alignment = NSTextAlignmentJustified;
            paragraphStyle.lineSpacing = 7; // 调整行间距
            NSMutableAttributedString *attStr = [[NSMutableAttributedString alloc] initWithString:contentStr attributes:@{NSFontAttributeName:kFont(14)}];
            [attStr addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#747474") range:NSMakeRange(0, contentStr.length)];
            [attStr addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, contentStr.length)];
            self.CellClickBookJJLab.attributedText = attStr;
            [self SetViewBQmodel:FHm];
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",FHm._id]];
            if (bookRLMObj.AutoOpen == YES) {
                self.CellClickBookDYImgView.tag = 1;
                self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
            }else{
                self.CellClickBookDYImgView.tag = 0;
                self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    self.CellClickBookDYImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
                }
            }
            if (bookRLMObj.bookcaseTop == YES) {
                self.CellClickBookZDImgView.tag = 1;
                self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchYes"];
            }else{
                self.CellClickBookZDImgView.tag = 0;
                self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo"];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    self.CellClickBookZDImgView.image = [UIImage imageNamed:@"BookCase_icon_SwitchNo_Dark"];
                }
            }
        }else{
        }
    } failure:^(NSError * _Nonnull error) {
    }];
    self.maskBtn.backgroundColor = HexStringColor(@"#000000");
    self.maskBtn.alpha = 0.55;
    self.CellMoreView.hidden = NO;
    [UIView animateWithDuration:0.1 animations:^{
        self.CellMoreView.frame = CGRectMake(0, LL_ScreenHeight-433, LL_ScreenWidth, 433);
    } completion:^(BOOL finished) {
        
    }];
}

- (void)SetViewBQmodel:(BookModel *)Cellmodel{
    NSArray *tags;
    if (Cellmodel.tags.length>0) {
        tags = [Cellmodel.tags componentsSeparatedByString:@","];
    }else{
        tags = [Cellmodel.tag componentsSeparatedByString:@","];
    }
    self.BQBtn1.hidden = YES;
    self.BQBtn2.hidden = YES;
    self.BQBtn3.hidden = YES;
    self.BQBtn4.hidden = YES;
    if (tags.count == 0) {
    
    } else if (tags.count == 1){
        NSString *firstTag = tags[0];
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        self.BQBtn1.frame = CGRectMake(18, 221, namerect.size.width+24, 25);
        [self.BQBtn1 setTitle:firstTag forState:UIControlStateNormal];
        self.BQBtn1.hidden = NO;
    } else if (tags.count == 2){
        NSString *firstTag = tags[0];
        NSString *secondTag = tags[1];
        
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Tnamerect = [secondTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        self.BQBtn1.frame = CGRectMake(18, 221, namerect.size.width+24, 25);
        self.BQBtn2.frame = CGRectMake(18+namerect.size.width+24+12, 221, Tnamerect.size.width+24, 25);
        [self.BQBtn1 setTitle:firstTag forState:UIControlStateNormal];
        [self.BQBtn2 setTitle:secondTag forState:UIControlStateNormal];
        self.BQBtn1.hidden = NO;
        self.BQBtn2.hidden = NO;
    } else if (tags.count == 3){
        NSString *firstTag = tags[0];
        NSString *secondTag = tags[1];
        NSString *threeTag = tags[2];
        
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Tnamerect = [secondTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Threnamerect = [threeTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        self.BQBtn1.frame = CGRectMake(18, 221, namerect.size.width+24, 25);
        self.BQBtn2.frame = CGRectMake(18+namerect.size.width+24+12, 221, Tnamerect.size.width+24, 25);
        self.BQBtn3.frame = CGRectMake(18+namerect.size.width+24+12+Tnamerect.size.width+24+12, 221, Threnamerect.size.width+24, 25);
        [self.BQBtn1 setTitle:firstTag forState:UIControlStateNormal];
        [self.BQBtn2 setTitle:secondTag forState:UIControlStateNormal];
        [self.BQBtn3 setTitle:threeTag forState:UIControlStateNormal];
        self.BQBtn1.hidden = NO;
        self.BQBtn2.hidden = NO;
        self.BQBtn3.hidden = NO;
    } else {
        NSString *firstTag = tags[0];
        NSString *secondTag = tags[1];
        NSString *threeTag = tags[2];
        NSString *fourTag = tags[3];
       
        CGRect namerect = [firstTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Tnamerect = [secondTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Threnamerect = [threeTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        CGRect Fnamerect = [fourTag boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(12)} context:nil];
        self.BQBtn1.frame = CGRectMake(18, 221, namerect.size.width+24, 25);
        self.BQBtn2.frame = CGRectMake(18+namerect.size.width+24+12, 221, Tnamerect.size.width+24, 25);
        self.BQBtn3.frame = CGRectMake(18+namerect.size.width+24+12+Tnamerect.size.width+24+12, 221, Threnamerect.size.width+24, 25);
        self.BQBtn4.frame = CGRectMake(18+namerect.size.width+24+12+Tnamerect.size.width+24+12+Threnamerect.size.width+24+12, 221, Fnamerect.size.width+24, 25);
        [self.BQBtn1 setTitle:firstTag forState:UIControlStateNormal];
        [self.BQBtn2 setTitle:secondTag forState:UIControlStateNormal];
        [self.BQBtn3 setTitle:threeTag forState:UIControlStateNormal];
        [self.BQBtn4 setTitle:fourTag forState:UIControlStateNormal];
        self.BQBtn1.hidden = NO;
        self.BQBtn2.hidden = NO;
        self.BQBtn3.hidden = NO;
        self.BQBtn4.hidden = NO;
    }
}

- (void)ClikcBQBtn:(UIButton *)Btn{
    [self maskBtnDidClick];
    SJSearchVC *centerVc = [[SJSearchVC alloc] init];
    centerVc.SearchKStr = Btn.titleLabel.text;
    [self.navigationController pushViewController:centerVc animated:YES];
}

- (void)GOSJXQ{
    [self maskBtnDidClick];
    [self goToBookDetailsWithID:self.SelectModel._id WithLastVCName:@"BookcaseViewController" WithBookType:self.SelectModel.zt];
}

- (ZYHReadDownloadView *)ReadDownloadView {
    if (_ReadDownloadView == nil) {
        _ReadDownloadView = [[ZYHReadDownloadView alloc]initWithFrame:CGRectMake(0, screenHeight, screenWidth, 408)];
        _ReadDownloadView.backgroundColor = [UIColor clearColor];
    }
    return _ReadDownloadView;
}

- (void)p_updateChapterYWXYB{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
    if (bookRLMObj.needupDate) {
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"BookReadView 判断%@需要更新章节目录 即将进行网络请求",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.SelectModel._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BookChapterListModel *model = json;
            if (model.success) {
                BookDBRLMObject * NBRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                if (model.chapters != nil) {
                    self.charpterDBs = model.chapters;
                    [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                    NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                    NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                    for (int i = 0; i<model.chapters.count; i++) {
                        BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                        BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                        
                        bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                        bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.SelectModel._id];
                        bookRLMModel.author = [NSString stringWithFormat:@"%@",self.SelectModel.author];
                        bookRLMModel.chaptersName = chapterDetailsModel.title;
                        bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                        bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                        bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                        bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                        bookRLMModel.price = [chapterDetailsModel.price intValue];
                        bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                        bookRLMModel.type = chapterDetailsModel.type;
                        [bookRLMModel joinChapterMessage];
                        
                        [MutArr addObject:chapterDetailsModel];
                        [MutIDArr addObject:chapterDetailsModel.chapterid];
                    }
                    self.charpterDBs = MutArr;
                    self.charpterIDsArr = MutIDArr;
                    
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.needupDate = NO;
                        NBRLMObj.lastSubscribe = model.lastSubscribe;
                    }];
                    NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
                    NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
                    
                    NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
                    NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
                    [LogDic setValue:[NSString stringWithFormat:@"BookReadView 更新章节目录完毕 将%@需要更新设置为No",bookRLMObj.bookName] forKey:NowtimeStr];
                    
                    NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
                    [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
                    [[NSUserDefaults standardUserDefaults] synchronize];
                    [HttpTools LogGatherWithParams];
                }else{
                    self.charpterDBs = [[NSMutableArray alloc]init];
                    self.charpterIDsArr = [[NSMutableArray alloc]init];
                }
                
                if ([model.ZJauto intValue] == 0) {
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.AutoOpen = NO;
                    }];
                }else{
                    [NBRLMObj updateBookMessage:^{
                        NBRLMObj.AutoOpen = YES;
                    }];
                }
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
        }];
    }else{
        NSData *Logdata = [[NSUserDefaults standardUserDefaults] objectForKey:kAppLogDic];
        NSMutableDictionary * LogDic = [[NSMutableDictionary alloc]initWithDictionary:[NSKeyedUnarchiver unarchiveObjectWithData:Logdata]];
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        [LogDic setValue:[NSString stringWithFormat:@"BookReadView 判断%@需要不更新章节目录 读取数据库",bookRLMObj.bookName] forKey:NowtimeStr];
        
        NSData *arrdata = [NSKeyedArchiver archivedDataWithRootObject:LogDic];
        [[NSUserDefaults standardUserDefaults] setObject:arrdata forKey:kAppLogDic];
        [[NSUserDefaults standardUserDefaults] synchronize];
        RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
        if (results.count == 0) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.SelectModel._id]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                BookChapterListModel *model = json;
                if (model.success) {
                    self.charpterDBs = model.chapters;
                    if (model.chapters != nil) {
                        [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                        NSMutableArray * MutArr = [[NSMutableArray alloc]init];
                        NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
                        for (int i = 0; i<model.chapters.count; i++) {
                            BookChapterDetailsModel *chapterDetailsModel = model.chapters[i];
                            BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                            
                            bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                            bookRLMModel.bookid = [NSString stringWithFormat:@"%@",self.SelectModel._id];
                            bookRLMModel.author = [NSString stringWithFormat:@"%@",self.SelectModel.author];
                            bookRLMModel.chaptersName = chapterDetailsModel.title;
                            bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                            bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                            bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                            bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                            bookRLMModel.price = [chapterDetailsModel.price intValue];
                            bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                            bookRLMModel.type = chapterDetailsModel.type;
                            [bookRLMModel joinChapterMessage];
                            
                            [MutArr addObject:chapterDetailsModel];
                            [MutIDArr addObject:chapterDetailsModel.chapterid];
                        }
                        self.charpterDBs = MutArr;
                        self.charpterIDsArr = MutIDArr;
                    }else{
                        self.charpterDBs = [[NSMutableArray alloc]init];
                        self.charpterIDsArr = [[NSMutableArray alloc]init];
                    }
                    
                    if ([model.ZJauto intValue] == 0) {
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = NO;
                        }];
                    }else{
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = YES;
                        }];
                    }
                } else {
                    [MBProgressHUD an_showMessage:model.msg toView:self.view];

                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
            }];
            return;
        }
        NSMutableArray * MutArr = [[NSMutableArray alloc]init];
        NSMutableArray * MutIDArr = [[NSMutableArray alloc]init];
        for (int i = 0; i<results.count; i++) {
            BookChapterDBRLMObject *bookChapterRLMObj = results[i];
            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
            [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
            [MutArr addObject:model];
            [MutIDArr addObject:model.chapterid];
        }
        self.charpterDBs = MutArr;
        self.charpterIDsArr = MutIDArr;
    }
}

- (UIView *)FXView{
    if (_FXView == nil) {
        _FXView = [[UIView alloc]init];
        _FXView.backgroundColor = [UIColor whiteColor];
        _FXView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 331);
        [_FXView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:16];
        
        UILabel * FXZLab = [[UILabel alloc]init];
        FXZLab.frame = CGRectMake(28, 18, 200, 20);
        
        FXZLab.text = Localized(@"分享至", nil);
        FXZLab.font = kFont(14);
        [_FXView addSubview:FXZLab];
        
        UIView * HeadWView = [[UIView alloc]init];
        HeadWView.frame = CGRectMake(0, 248, LL_ScreenWidth, 1);
        [_FXView addSubview:HeadWView];
        
        UIButton* CloseBtn = [[UIButton alloc] init];
        [CloseBtn setTitle:Localized(@"取消", nil) forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        CloseBtn.frame = CGRectMake(0, 248, LL_ScreenWidth, 36+25);
        [CloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_FXView addSubview:CloseBtn];
        //,@"BookCase_FXicon_Line"
        NSArray *imgnamearr1 = @[@"BookCase_FXicon_QQ",@"BookCase_FXicon_WX",@"BookCase_FXicon_PYQ",@"BookCase_FXicon_WB",@"BookCase_FXicon_FB",@"BookCase_FXicon_LJ"];
        //,Localized(@"LINE", nil)
        NSArray *labelnamearr1 = @[Localized(@"QQ", nil),Localized(@"微信", nil),Localized(@"朋友圈", nil),Localized(@"微博", nil),Localized(@"Facebook", nil),Localized(@"复制链接", nil)];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            imgnamearr1 = @[@"DuanPing_icon_FXQQ",@"DuanPing_icon_FXWX",@"DuanPing_icon_FXPYQ",@"DuanPing_icon_FXWB",@"DuanPing_icon_FXFacebook",@"DuanPing_icon_FXWebLJ"];
            FXZLab.textColor = HexStringColor(@"#909393");
            [CloseBtn setTitleColor:HexStringColor(@"#909393") forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#303030");
            _FXView.backgroundColor = HexStringColor(@"#252727");
        }else{
            imgnamearr1 = @[@"BookCase_FXicon_QQ",@"BookCase_FXicon_WX",@"BookCase_FXicon_PYQ",@"BookCase_FXicon_WB",@"BookCase_FXicon_FB",@"BookCase_FXicon_LJ"];
            FXZLab.textColor = HexStringColor(@"#212121");
            [CloseBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
            HeadWView.backgroundColor = HexStringColor(@"#F7F7F7");
            _FXView.backgroundColor = [UIColor whiteColor];
        }
        
        for (int i = 0; i<imgnamearr1.count; i++) {
            UIView * GNView = [[UIView alloc]init];
            GNView.frame = CGRectMake(i*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 50, LL_ScaleWidth(95.5), 95);
            [_FXView addSubview:GNView];
            if (i>3) {
                GNView.frame = CGRectMake((i-4)*LL_ScaleWidth(95.5)+LL_ScaleWidth(16), 148, LL_ScaleWidth(95.5), 95);
            }
            
            UIImageView * GNImgV = [[UIImageView alloc]init];
            GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
            [GNView addSubview:GNImgV];
            [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(10);
                make.centerX.equalTo(GNView);
                make.height.equalTo(44);
                make.width.equalTo(44);
            }];
            
            UILabel * CYGNLab = [[UILabel alloc]init];
            CYGNLab.frame = CGRectMake(0, 65, LL_ScaleWidth(95.5), 20);
            CYGNLab.text = labelnamearr1[i];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                CYGNLab.textColor = HexStringColor(@"#909393");
            }else{
                CYGNLab.textColor = HexStringColor(@"#212121");
            }
            CYGNLab.font = kFont(12);
            CYGNLab.textAlignment = 1;
            [GNView addSubview:CYGNLab];

            UIButton * ClickGNBtn = [[UIButton alloc]init];
            ClickGNBtn.frame = CGRectMake(0, 0, LL_ScaleWidth(95.5), 95);
            ClickGNBtn.tag = i;
            [ClickGNBtn addTarget:self action:@selector(ClickFX:) forControlEvents:UIControlEventTouchUpInside];
            [GNView addSubview:ClickGNBtn];
        }
    }
    return _FXView;
}
#pragma mark 分享
- (void)ClickFX:(UIButton *)Btn{
    [self maskBtnDidClick];
    if (Btn.tag == 0) {//qq
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.SelectModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.SelectModel._id];
        }
        NSString *title = self.SelectModel.title;
        NSString *description = self.SelectModel.shortIntro;
        NSData *previewImageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.SelectModel.cover]]]],1);
        QQApiNewsObject *newsObj = [QQApiNewsObject
                                        objectWithURL:[NSURL URLWithString:utf8String]
                                        title:title
                                        description:description
                                        previewImageData:previewImageData];
        SendMessageToQQReq *req = [SendMessageToQQReq reqWithContent:newsObj];
        //将内容分享到qq
        [QQShareManager handleQQShareWith:req];
    }else if (Btn.tag == 1) {//wx
        if ([WXApi isWXAppInstalled] && [WXApi isWXAppSupportApi]) {
            //message是多媒体分享(链接/网页/图片/音乐各种)
            //text是分享文本,两者只能选其一
            SendMessageToWXReq *req = [[SendMessageToWXReq alloc] init];
            WXMediaMessage *message = [WXMediaMessage message];
            message.title = self.SelectModel.title;
            message.description = self.SelectModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.SelectModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                ext.url = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.SelectModel._id];
                ext.extInfo = self.SelectModel.title;
            }else{
                ext.url = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.SelectModel._id];
                ext.extInfo = self.SelectModel.title;
            }
            message.mediaObject = ext;
            //默认是Session分享给朋友,Timeline是朋友圈,Favorite是收藏
            req.scene = WXSceneSession;
            [WXApi sendReq:req completion:^(BOOL success) {
            }];
          } else {
              [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
          }
    }else if (Btn.tag == 2) {//pyq
        if ([WXApi isWXAppInstalled] && [WXApi isWXAppSupportApi]) {
            //message是多媒体分享(链接/网页/图片/音乐各种)
            //text是分享文本,两者只能选其一
            SendMessageToWXReq *req = [[SendMessageToWXReq alloc] init];
            WXMediaMessage *message = [WXMediaMessage message];
            message.title = self.SelectModel.title;
            message.description = self.SelectModel.shortIntro;
            [message setThumbImage:[UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.SelectModel.cover]]]]];
            req.message = message;
            WXAppExtendObject *ext = [WXAppExtendObject object];
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                ext.url = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.SelectModel._id];
                ext.extInfo = self.SelectModel.title;
            }else{
                ext.url = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.SelectModel._id];
                ext.extInfo = self.SelectModel.title;
            }
            message.mediaObject = ext;
            //默认是Session分享给朋友,Timeline是朋友圈,Favorite是收藏
            req.scene = WXSceneTimeline;
            [WXApi sendReq:req completion:^(BOOL success) {
            }];
          } else {
              [MBProgressHUD an_showMessage:Localized(@"LoginNoWeixinTitle", nil) toView:self.view];
          }
    }else if (Btn.tag == 3) {//wb
//        WBAuthorizeRequest *request = [WBAuthorizeRequest request];
//        request.redirectURI = @"http://";
//        request.scope = @"all";
//        request.userInfo = @{@"SSO_From": @"SendMessageToWeiboViewController",
//                                 @"Other_Info_1": [NSNumber numberWithInt:123],
//                                 @"Other_Info_2": @[@"obj1", @"obj2"],
//                                 @"Other_Info_3": @{@"key1": @"obj1", @"key2": @"obj2"}};
//        [WeiboSDK sendRequest:request completion:^(BOOL success) {
//        }];
        if (![WeiboSDK isWeiboAppInstalled]) {
            [MBProgressHUD an_showMessage:Localized(@"未安装微博", nil) toView:self.view];
        }else {
            WBMessageObject *message = [WBMessageObject message];
            NSString *utf8String;
            if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
                //繁体
                utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.SelectModel._id];
            }else{
                utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.SelectModel._id];
            }
//            message.text = self.SelectModel.title;
            message.text = utf8String;
            WBImageObject *imageObject = [WBImageObject object];
            imageObject.imageData = UIImageJPEGRepresentation([UIImage imageWithData:[NSData  dataWithContentsOfURL:[NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.SelectModel.cover]]]], 1.0);
            message.imageObject = imageObject;
            
            WBSendMessageToWeiboRequest *request = [WBSendMessageToWeiboRequest requestWithMessage:message];
            [WeiboSDK sendRequest:request completion:^(BOOL success) {
            }];
        }
    }else if (Btn.tag == 4) {//fb
        FBSDKShareLinkContent *content = [[FBSDKShareLinkContent alloc] init];
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.SelectModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.SelectModel._id];
        }
        content.contentURL = [NSURL URLWithString:utf8String];
//        content.imageURL = [NSURL URLWithString:[NSString  stringWithFormat:@"%@",self.SelectModel.cover]];
//        content.contentDescription = self.SelectModel.shortIntro;
//        content.contentTitle = self.SelectModel.title;

        
//        FBSDKShareDialog *dialog = [[FBSDKShareDialog alloc] initWithViewController:self content:content delegate:self];
        FBSDKShareDialog *dialog = [FBSDKShareDialog dialogWithViewController:self withContent:content delegate:self];
        dialog.shareContent = content;
        dialog.fromViewController = self;
        dialog.delegate = self;
        dialog.mode = FBSDKShareDialogModeNative;
        [dialog show];
    }else if (Btn.tag == 5) {//lj
        NSString *utf8String;
        if ([Localized(@"RegularFontName", nil) isEqualToString:@"PingFangTC-Regular"]) {
            //繁体
            utf8String = [NSString stringWithFormat:@"https://m.dlxk.com/share/%@/",self.SelectModel._id];
        }else{
            utf8String = [NSString stringWithFormat:@"https://z.dlxk.com/share/%@/",self.SelectModel._id];
        }
        NSArray *items = @[utf8String];
        [self mq_share:items target:self];
    }else if (Btn.tag == 6) {
        
    }else {
        
    }
}

#pragma mark - FaceBook Share Delegate
- (void)sharer:(id<FBSDKSharing>)sharer didCompleteWithResults:(NSDictionary *)results {
    NSString *postId = results[@"postId"];
    FBSDKShareDialog *dialog = (FBSDKShareDialog *)sharer;
    if (dialog.mode == FBSDKShareDialogModeBrowser && (postId == nil || [postId isEqualToString:@""])) {
        // 如果使用webview分享的，但postId是空的，
        // 这种情况是用户点击了『完成』按钮，并没有真的分享
        NSLog(@"Cancel");
    } else {
        NSLog(@"Success");
    }
    
}

- (void)sharer:(id<FBSDKSharing>)sharer didFailWithError:(NSError *)error {
    FBSDKShareDialog *dialog = (FBSDKShareDialog *)sharer;
    if (error == nil && dialog.mode == FBSDKShareDialogModeNative) {
        // 如果使用原生登录失败，但error为空，那是因为用户没有安装Facebook app
        // 重设dialog的mode，再次弹出对话框
        dialog.mode = FBSDKShareDialogModeBrowser;
        [dialog show];
    } else {
        NSLog(@"Failure");
    }
}

- (void)sharerDidCancel:(id<FBSDKSharing>)sharer {
    NSLog(@"Cancel");
}

-(void)mq_share:(NSArray *)items target:(id)target{
    if (items.count == 0 || target == nil) {
        return;
    }
    UIActivityViewController *activityVC = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];
    if (@available(iOS 11.0, *)) {//UIActivityTypeMarkupAsPDF是在iOS 11.0 之后才有的
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail,UIActivityTypeOpenInIBooks,UIActivityTypeMarkupAsPDF];
    } else if (@available(iOS 9.0, *)) {//UIActivityTypeOpenInIBooks是在iOS 9.0 之后才有的
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail,UIActivityTypeOpenInIBooks];
    }else {
        activityVC.excludedActivityTypes = @[UIActivityTypeMessage,UIActivityTypeMail];
    }
    activityVC.completionWithItemsHandler = ^(UIActivityType  _Nullable activityType, BOOL completed, NSArray * _Nullable returnedItems, NSError * _Nullable activityError) {
        if (completed) {
            //            MQLog(@">>>>>success");
        }else {
            //            MQLog(@">>>>>faild");
        }
    };
    //这儿一定要做iPhone与iPad的判断，因为这儿只有iPhone可以present，iPad需pop，所以这儿actVC.popoverPresentationController.sourceView = self.view;在iPad下必须有，不然iPad会crash，self.view你可以换成任何view，你可以理解为弹出的窗需要找个依托。
    //    UIViewController *vc = target;
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        activityVC.popoverPresentationController.sourceView = self.view;
        [self presentViewController:activityVC animated:YES completion:nil];
    } else {
        [self presentViewController:activityVC animated:YES completion:nil];
    }
}



- (UIView *)FXToFriendView{
    if (_FXToFriendView == nil) {
        _FXToFriendView = [[UIView alloc]init];
        _FXToFriendView.backgroundColor = [UIColor clearColor];
        _FXToFriendView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight);
    }
    return _FXToFriendView;
}


// 显示无数据提示
- (void)showNoDataView
{
    if (!_Nodataview) {
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, 100, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor clearColor];
        [self.collectionView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"Table_icon_NoDate"];
        [self.Nodataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.Nodataview addSubview:lab];
        
        lab.text = Localized(@"暂无书籍", nil);
        lab.textColor = HexStringColor(@"#9C9C9C");
        lab.font = kFont(18);
        lab.textAlignment = NSTextAlignmentCenter;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _Nodataview.backgroundColor = [UIColor clearColor];
            lab.textColor = HexStringColor(@"#626262");
        }
        
        [nodataimg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(self.Nodataview).offset(40);
            make.width.equalTo(344);
            make.height.equalTo(209);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(nodataimg.bottom).offset(16);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(45);
        }];
    }
}

#pragma mark - 移动到分组
- (UIView *)YDZFZChooseTableView {
    if (_YDZFZChooseTableView == nil) {
        _YDZFZChooseTableView = [[UIView alloc]init];
        _YDZFZChooseTableView.backgroundColor = [UIColor whiteColor];
        _YDZFZChooseTableView.frame = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, 297);
        [_YDZFZChooseTableView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:12];
        
        UILabel * YDZFZTitleLab = [[UILabel alloc]init];
        YDZFZTitleLab.frame = CGRectMake(0, 14, LL_ScreenWidth, 25);
        YDZFZTitleLab.text = Localized(@"移动至分组", nil);
        YDZFZTitleLab.font = BoldFont(18);
        YDZFZTitleLab.textColor = HexStringColor(@"#333333");
        YDZFZTitleLab.textAlignment = 1;
        [_YDZFZChooseTableView addSubview:YDZFZTitleLab];
        
        UIButton * CloseBtn = [[UIButton alloc]init];
        [CloseBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close"] forState:UIControlStateNormal];
        CloseBtn.frame = CGRectMake(LL_ScreenWidth-8-38, 8, 38, 38);
        [CloseBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_YDZFZChooseTableView addSubview:CloseBtn];
         
        UIView * lineView = [[UIView alloc]init];
        lineView.frame = CGRectMake(0, 53, LL_ScreenWidth, 1);
        lineView.backgroundColor = HexStringColor(@"#F4F4F4");
        [_YDZFZChooseTableView addSubview:lineView];
        
        _GroupTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 58, LL_ScreenWidth, 297-58-LL_TabbarSafeBottomMargin) style:UITableViewStylePlain];
        _GroupTableView.delegate = self;
        _GroupTableView.dataSource = self;
        _GroupTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _GroupTableView.backgroundColor = [UIColor whiteColor];
        [_YDZFZChooseTableView addSubview:_GroupTableView];
        
        if (@available(iOS 11.0, *)) {
            _GroupTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        // 1.调整(iOS7以上)表格分隔线边距
        if ([self.GroupTableView respondsToSelector:@selector(setSeparatorInset:)]) {
            self.GroupTableView.separatorInset = UIEdgeInsetsZero;
        }
        // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
        if ([self.GroupTableView respondsToSelector:@selector(setLayoutMargins:)]) {
            self.GroupTableView.layoutMargins = UIEdgeInsetsZero;
        }
        if (@available(iOS 15.0, *)) {
            _GroupTableView.sectionHeaderTopPadding = 0;
        }
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _YDZFZChooseTableView.backgroundColor = HexStringColor(@"#1F1F1F");
            YDZFZTitleLab.textColor = HexStringColor(@"#FFFFFF");
            lineView.backgroundColor = HexStringColor(@"#313131");
            _GroupTableView.backgroundColor = HexStringColor(@"#1F1F1F");
            [CloseBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close_Dark"] forState:UIControlStateNormal];
        }
    }
    return _YDZFZChooseTableView;
}

#pragma mark - UITableView代理
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.GroupDataArr.count+2;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    BookCaseGroupTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hehe"];
    if (cell==nil) {
        cell=[[BookCaseGroupTableViewCell alloc]initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"hehe"];
    }
    cell.NameLab.font = kFont(14);
    if (indexPath.row == 0) {
        cell.NameLab.text = Localized(@"从分组移回书架", nil);
        cell.CoverImageV.image = [UIImage imageNamed:@"BookGroup_icon_YHSJ"];
        cell.NameLab.textColor = HexStringColor(@"#FF544C");
    }else if (indexPath.row == 1) {
        cell.NameLab.text = Localized(@"新建分组", nil);
        cell.CoverImageV.image = [UIImage imageNamed:@"BookGroup_icon_XJFZ"];
        cell.NameLab.textColor = HexStringColor(@"#FF544C");
    }else{
        if (self.GroupDataArr.count>indexPath.row-2) {
            NSDictionary *dic = self.GroupDataArr[indexPath.row-2];
            cell.NameLab.text = dic[@"name"];
            cell.CoverImageV.image = [UIImage imageNamed:@"BookGroup_icon_FZCellLeft"];
            cell.NameLab.textColor = HexStringColor(@"#333333");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                cell.CoverImageV.image = [UIImage imageNamed:@"BookGroup_icon_FZCellLeft_Dark"];
                cell.NameLab.textColor = HexStringColor(@"#FFFFFF");
            }
        }
    }
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 52;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.01;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView * sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    sectionHeaderView.backgroundColor = [UIColor whiteColor];
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {//移回
        for (int i = 0; i<self.selectedMArray.count; i++) {
            BookModel *model = self.selectedMArray[i];
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",model._id]];
            [bookRLMObj updateBookMessage:^{
                bookRLMObj.booksGrouped = @"0";
            }];
        }
        [self maskBtnDidClick];
        [self loadData];
    }else if (indexPath.row == 1) {
        [UIView animateWithDuration:0.3 animations:^{
            self.YDZFZChooseTableView.frame = CGRectMake(0, screenHeight, screenWidth, 297);
        } completion:^(BOOL finished) {
            UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
            [keyWin addSubview:self.CreateGroupView];
            self.CreateGroupTitleLab.text = Localized(@"新建分组", nil);
            self.NametextF.text = @"";
            self.CreateGroupView.frame = CGRectMake(39, LL_ScreenHeight/2.0-85.5-50, LL_ScreenWidth-39-39, 171);
        }];
    }else{
        if (self.GroupDataArr.count>indexPath.row-2) {
            NSString * bids = @"";
            NSDictionary *dic = self.GroupDataArr[indexPath.row-2];
            NSDictionary *Resd = @{@"gid":[NSString stringWithFormat:@"%@",dic[@"gid"]],@"bids":bids};
            if (self.YDDFZType == 1) {
                Resd = @{@"gid":[NSString stringWithFormat:@"%@",dic[@"gid"]],@"bids":[NSString stringWithFormat:@"%@",self.SelectModel._id]};
            }else{
                for (int i = 0; i<self.selectedMArray.count; i++) {
                    BookModel *model = self.selectedMArray[i];
                    if (i == 0) {
                        bids = [NSString stringWithFormat:@"%@",model._id];
                    }else{
                        bids = [NSString stringWithFormat:@"%@,%@",bids,model._id];
                    }
                }
                Resd = @{@"gid":[NSString stringWithFormat:@"%@",dic[@"gid"]],@"bids":bids};
            }
            [HttpTools BookCaseBookshelfChangeGroupWithParams:Resd Success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    if (self.YDDFZType == 1) {
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectModel._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.booksGrouped = [NSString stringWithFormat:@"%@",dic[@"gid"]];
                        }];
                    }else{
                        for (int i = 0; i<self.selectedMArray.count; i++) {
                            BookModel *model = self.selectedMArray[i];
                            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",model._id]];
                            [bookRLMObj updateBookMessage:^{
                                bookRLMObj.booksGrouped = [NSString stringWithFormat:@"%@",dic[@"gid"]];
                            }];
                        }
                    }
                    
                    [self maskBtnDidClick];
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@ %@",Localized(@"已移至分组", nil),dic[@"name"]] toView:nil];
                    [self loadData];
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_showMessage:Localized(@"移动失败", nil) toView:nil];
            }];
        }
    }
}


- (UIView *)CreateGroupView {
    if (_CreateGroupView == nil) {
        _CreateGroupView = [[UIView alloc]init];
        _CreateGroupView.backgroundColor = [UIColor whiteColor];
        _CreateGroupView.frame = CGRectMake(39, LL_ScreenHeight/2.0-85.5-50, LL_ScreenWidth-39-39, 171);
        _CreateGroupView.layer.cornerRadius = 10;
        
        _CreateGroupTitleLab = [[UILabel alloc]init];
        _CreateGroupTitleLab.frame = CGRectMake(0, 16, LL_ScreenWidth-39-39, 22);
        _CreateGroupTitleLab.text = Localized(@"新建分组", nil);
        _CreateGroupTitleLab.font = BoldFont(16);
        _CreateGroupTitleLab.textColor = HexStringColor(@"#333333");
        _CreateGroupTitleLab.textAlignment = 1;
        [_CreateGroupView addSubview:_CreateGroupTitleLab];
        
        UIView * BGView = [[UIView alloc]init];
        BGView.frame = CGRectMake(40, 50, LL_ScreenWidth-39-39-80, 44);
        BGView.layer.cornerRadius = 22;
        BGView.layer.borderWidth = 1;
        BGView.layer.borderColor = HexStringColor(@"#E9E9E9").CGColor;
        [_CreateGroupView addSubview:BGView];
        
        _NametextF = [[UITextField alloc]init];
        _NametextF.textColor = HexStringColor(@"#333333");
        _NametextF.font = kFont(14);
        _NametextF.placeholder = Localized(@"分组名称", nil);
        _NametextF.userInteractionEnabled = YES;
        _NametextF.frame = CGRectMake(18, 0, LL_ScreenWidth-39-39-80-18, 44);
        [BGView addSubview:_NametextF];
        
        UIView * lineView = [[UIView alloc]init];
        lineView.frame = CGRectMake(0, 127, LL_ScreenWidth-39-39, 1);
        lineView.backgroundColor = HexStringColor(@"#F6F6F6");
        [_CreateGroupView addSubview:lineView];
        
        UIView * SXView = [[UIView alloc]init];
        SXView.frame = CGRectMake(LL_ScreenWidth/2.0-39.5, 127, 1, 44);
        SXView.backgroundColor = HexStringColor(@"#F6F6F6");
        [_CreateGroupView addSubview:SXView];
        
        UIButton * quxiaoButton = [UIButton buttonWithType:UIButtonTypeCustom];
        quxiaoButton.frame = CGRectMake(0,127, LL_ScreenWidth/2.0-39, 44);
        [quxiaoButton setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateNormal];
        [quxiaoButton setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        quxiaoButton.titleLabel.font = kFont(14);
        [quxiaoButton addTarget:self action:@selector(ClickQXB) forControlEvents:UIControlEventTouchUpInside];
        [_CreateGroupView addSubview:quxiaoButton];
        
        UIButton * QDButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [QDButton addTarget:self action:@selector(ClickQDB) forControlEvents:UIControlEventTouchUpInside];
        [QDButton setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        [QDButton setTitle:Localized(@"settingsLogoutConfirmTitle", nil) forState:UIControlStateNormal];
        QDButton.frame = CGRectMake(LL_ScreenWidth/2.0-39, 127, LL_ScreenWidth/2.0-39, 44);
        QDButton.titleLabel.font = kFont(14);
        [_CreateGroupView addSubview:QDButton];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _CreateGroupView.backgroundColor = HexStringColor(@"#1F1F1F");
            _CreateGroupTitleLab.textColor = HexStringColor(@"#FFFFFF");
            BGView.layer.borderColor = HexStringColor(@"#858585").CGColor;
            _NametextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"分组名称", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
            self.NametextF.keyboardAppearance = UIKeyboardAppearanceDark;
            _NametextF.textColor = HexStringColor(@"#FFFFFF");
            lineView.backgroundColor = HexStringColor(@"#313131");
            SXView.backgroundColor = HexStringColor(@"#313131");
            [quxiaoButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [QDButton setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        }
    }
    return _CreateGroupView;
}
- (void)ClickQXB{
    if ([self.CreateGroupTitleLab.text isEqualToString:Localized(@"新建分组", nil)]) {
        [self.CreateGroupView removeFromSuperview];
        [UIView animateWithDuration:0.3 animations:^{
            self.YDZFZChooseTableView.frame = CGRectMake(0, screenHeight-297, screenWidth, 297);
        } completion:^(BOOL finished) {
            [self.GroupTableView reloadData];
        }];
    }else{
        [self maskBtnDidClick];
    }
}
- (void)ClickQDB{
    [self.NametextF endEditing:YES];
    if ([NSString stringWithFormat:@"%@",self.NametextF.text].length>0) {
        if ([self.CreateGroupTitleLab.text isEqualToString:Localized(@"新建分组", nil)]) {
            [HttpTools BookCaseBookshelfCreateGroupWithParams:@{@"gname":[NSString stringWithFormat:@"%@",self.NametextF.text]} Success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    BookcaseGroupDBRLMObject *newGroup = [[BookcaseGroupDBRLMObject alloc]init];
                    newGroup.groupid = [NSString stringWithFormat:@"%@",resDic[@"gid"]];
                    newGroup.groupName = [NSString stringWithFormat:@"%@",self.NametextF.text];
                    newGroup.addTime = [[NSDate date] timeIntervalSince1970];
                    [newGroup joinToBookcaseGroup];
                    
                    RLMResults<BookcaseGroupDBRLMObject *> *Groups =[BookcaseGroupDBRLMObject allBookcaseGroup];
                    self.GroupDataArr = [[NSMutableArray alloc]init];
                    for (BookcaseGroupDBRLMObject *bookGroupObj in Groups) {
                        NSDictionary * GDic = @{@"name":bookGroupObj.groupName,
                                                @"gid":bookGroupObj.groupid,
                        };
                        [self.GroupDataArr addObject:GDic];
                    }
                    
                    [self.CreateGroupView removeFromSuperview];
                    [UIView animateWithDuration:0.3 animations:^{
                        self.YDZFZChooseTableView.frame = CGRectMake(0, screenHeight-297, screenWidth, 297);
                    } completion:^(BOOL finished) {
                        [self.GroupTableView reloadData];
                    }];
                }else {

                }
            } failure:^(NSError * _Nonnull error) {
                
            }];
        }else{
            [HttpTools BookCaseBookshelfEditGroupWithParams:@{@"gid":[NSString stringWithFormat:@"%@",self.GroupID],@"gname":[NSString stringWithFormat:@"%@",self.NametextF.text]} Success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    BookcaseGroupDBRLMObject *newGroup = [BookcaseGroupDBRLMObject BookcaseGroupMessageWithGroupID:[NSString stringWithFormat:@"%@",self.GroupID]];
                    [newGroup updateBookcaseGroup:^{
                        newGroup.groupName = [NSString stringWithFormat:@"%@",self.NametextF.text];
                    }];
                    [self maskBtnDidClick];
                    [MBProgressHUD an_showMessage:Localized(@"重命名成功", nil) toView:nil];
                    [self loadData];
                }else {
                    [self maskBtnDidClick];
                    [MBProgressHUD an_showMessage:Localized(@"重命名失败", nil) toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [self maskBtnDidClick];
                [MBProgressHUD an_showMessage:Localized(@"重命名失败", nil) toView:nil];
            }];
        }
    }
}

- (void)ClickCMMBtn{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.CreateGroupView];
    self.maskBtn.backgroundColor = HexStringColor(@"#000000");
    self.maskBtn.alpha = 0.55;
    self.CreateGroupView.hidden = NO;
    self.CreateGroupTitleLab.text = Localized(@"重命名分组", nil);
    self.NametextF.text = @"";
    [UIView animateWithDuration:0.1 animations:^{
        self.CreateGroupView.frame = CGRectMake(39, LL_ScreenHeight/2.0-85.5-50, LL_ScreenWidth-39-39, 171);
    } completion:^(BOOL finished) {
        
    }];
}

- (void)ClickJSBtn{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    self.maskBtn.backgroundColor = HexStringColor(@"#000000");
    self.maskBtn.alpha = 0.55;
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"确定解散分组吗？", nil) message:Localized(@"解散分组后，分组内的书籍不会被删除，将自动移至书架", nil) preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [self maskBtnDidClick];
    }];
    [cancel setValue:HexStringColor(@"#333333") forKey:@"titleTextColor"];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        if (@available(iOS 13.0, *)) {
            alertController.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
        }
        [cancel setValue:HexStringColor(@"#FFFFFF") forKey:@"titleTextColor"];
    }
    UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        [HttpTools BookCaseBookshelfDelGroupWithParams:@{@"gids":[NSString stringWithFormat:@"%@",self.GroupID]} Success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                BookcaseGroupDBRLMObject *newGroup = [BookcaseGroupDBRLMObject BookcaseGroupMessageWithGroupID:[NSString stringWithFormat:@"%@",self.GroupID]];
                if (newGroup != nil) {
                    [BookcaseGroupDBRLMObject removeBookcaseGroup:newGroup];
                    [self maskBtnDidClick];
                    [MBProgressHUD an_showMessage:Localized(@"解散成功", nil) toView:nil];
                    [self loadData];
                    [self.navigationController popViewControllerAnimated:YES];
                }else{
                    [self maskBtnDidClick];
                    [MBProgressHUD an_showMessage:Localized(@"解散失败", nil) toView:nil];
                }
            }else {
                [self maskBtnDidClick];
                [MBProgressHUD an_showMessage:Localized(@"解散失败", nil) toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [self maskBtnDidClick];
            [MBProgressHUD an_showMessage:Localized(@"解散失败", nil) toView:nil];
        }];
    }];
    [alertController addAction:cancel];
    [alertController addAction:ok];
    [ok setValue:HexStringColor(@"#FF544C") forKey:@"titleTextColor"];
    
    UIViewController *topRootViewController = [UIApplication sharedApplication].keyWindow.rootViewController;
    while (topRootViewController.presentedViewController)
    {
        topRootViewController = topRootViewController.presentedViewController;
    }
    [topRootViewController presentViewController:alertController animated:YES completion:nil];
}

#pragma mark 打开菜单栏
- (void)ClickMoreBtn{
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    [keyWin addSubview:self.ConfirmView];
    self.maskBtn.backgroundColor = [UIColor clearColor];
    self.maskBtn.alpha = 1;
    self.ConfirmView.alpha = 0;
    [UIView animateWithDuration:0.3 animations:^{
        self.ConfirmView.alpha = 1;
    } completion:^(BOOL finished) {
        [UIView animateWithDuration:0.1 animations:^{
            self.ConfirmView.alpha = 1;
        } completion:^(BOOL finished) {
            
        }];
    }];
}

@end
