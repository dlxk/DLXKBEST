//
//  ListenMyDownloadViewController.m
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import "ListenMyDownloadViewController.h"
#import "MessageBGScrollView.h"

#import "ListenMyDowGLPopListTableViewCell.h"
#import "ListenMyDowYXZTableViewCell.h"
#import "ListenMyDowXiaZaiZhongTableViewCell.h"

@interface ListenMyDownloadViewController ()<UITableViewDelegate,UITableViewDataSource,ListenMyDowGLPopListTableViewCellDelegate,
ListenMyDowYXZTableViewCellDelegate,ListenMyDowXiaZaiZhongTableViewCellDelegate,GKDownloadManagerDelegate>

@property (nonatomic, strong) UIView *HeadNavigationView;
@property (nonatomic, strong) UIButton *HeadNavigationBackButton;
@property (nonatomic, strong) UILabel *HeadNavigationTitleLab;
@property (nonatomic, strong) UIButton *HeadNavigationRightMoreButton;

@property (nonatomic, strong) UIView *BianJiHeadView;
@property (nonatomic, strong) UIButton *BianJiQuanXuanButton;
@property (nonatomic, strong) UIButton *BianJiWanChengButton;

@property (nonatomic, strong) UIButton *NGZBtn;
@property (nonatomic, strong) UIButton *NXXBtn;
@property (nonatomic, strong) UIView *HeadLineView;

@property (nonatomic, strong) MessageBGScrollView *MainScrollView;

@property (nonatomic, strong) UITableView *DynamicTableView;
@property (nonatomic, strong) NSMutableArray *DynamicDataArr;

@property (nonatomic, strong) UIView *MessageTableHeadView;
@property (nonatomic, strong) UILabel *ATNumLab;
@property (nonatomic, strong) UIButton *QBZTBtn;
@property (nonatomic, strong) UITableView *MessageTableView;
@property (nonatomic, strong) NSMutableArray *MessageDataArr;

@property (nonatomic, strong) UIView *BoDeleteView;
@property (nonatomic, strong) UIButton *BoDeBtn;

@property (nonatomic, strong) UIButton *maskBtn;

@property (nonatomic, strong) UIView *bottomView;

@property (nonatomic, strong) UIView *TableViewHeadView;
@property (nonatomic, strong) UIImageView *TableHeadBookCoverV;
@property (nonatomic, strong) UILabel *TableBookNameL;
@property (nonatomic, strong) UILabel *TableBookNumL;

@property (nonatomic, strong) UIScrollView *YuYinTypeScrollView;
@property (nonatomic, strong) UIView *YuYinLineView;
@property (nonatomic, assign) long Titlenum;
@property (nonatomic, strong) NSMutableArray *YuYinShowArr;
@property (nonatomic, strong) UITableView *MainTableView;

@property (nonatomic, strong) UILabel *PopTableYXZNumL;
@property (nonatomic, strong) UIButton *PopPXBtn;
@property (nonatomic, strong) UIButton *PopBJBtn;

@property (nonatomic, strong) UIButton *PopDeBtn;


@property (nonatomic, assign) NSInteger editType;

@property (nonatomic, strong) NSMutableArray *SelectTableAry;//选中

@property (nonatomic, copy) NSDictionary *SelectGLDic;//选中管理的书籍

@property (nonatomic,strong) UIView * Nodataview;
@property (nonatomic,strong) UIView * NoXXZdataview;

@end

@implementation ListenMyDownloadViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    
    if (self.MainScrollView.contentOffset.x == 0) {
        [self loadRecordData];
    }else{
        [self loadUserInformationData];
    }
    KDownloadManager.delegate = self;
//    [KDownloadManager StartDownloadList];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
//    [self.navigationController setNavigationBarHidden:NO animated:animated];
    KDownloadManager.delegate = nil;
}

- (void)dealloc {
    KDownloadManager.delegate = nil;
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor whiteColor];
    
    _editType = 2;
    
    self.HeadNavigationView = [[UIView alloc]init];
    self.HeadNavigationView.frame =CGRectMake(0, 0, LL_ScreenWidth, LL_StatusBarAndNavigationBarHeight);
    self.HeadNavigationView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.HeadNavigationView];
    
    _HeadNavigationTitleLab = [[UILabel alloc]init];
    _HeadNavigationTitleLab.font = BoldFont(18);
    _HeadNavigationTitleLab.textColor = HexStringColor(@"#212121");
    _HeadNavigationTitleLab.textAlignment = 1;
    _HeadNavigationTitleLab.frame = CGRectMake(0, LL_StatusBarHeight, LL_ScreenWidth, 44);
    _HeadNavigationTitleLab.text = Localized(@"我的下载", nil);
    [self.HeadNavigationView addSubview:_HeadNavigationTitleLab];
    
    _HeadNavigationBackButton = [[UIButton alloc]init];
    _HeadNavigationBackButton.frame = CGRectMake(9, LL_StatusBarHeight, 44, 44);
    [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [_HeadNavigationBackButton addTarget:self action:@selector(goBack) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadNavigationView addSubview:_HeadNavigationBackButton];
    
    _HeadNavigationRightMoreButton = [[UIButton alloc]init];
    [_HeadNavigationRightMoreButton setTitle:Localized(@"编辑", nil) forState:UIControlStateNormal];
    _HeadNavigationRightMoreButton.titleLabel.font = kFont(16);
    [_HeadNavigationRightMoreButton setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
    _HeadNavigationRightMoreButton.selected = NO;
    CGRect namerect = [Localized(@"编辑", nil) boundingRectWithSize:CGSizeMake(MAXFLOAT, 44) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
    _HeadNavigationRightMoreButton.frame = CGRectMake(LL_ScreenWidth-namerect.size.width-32, LL_StatusBarHeight+6, namerect.size.width+32, 32);
    [_HeadNavigationRightMoreButton addTarget:self action:@selector(ClickBianJi) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadNavigationView addSubview:_HeadNavigationRightMoreButton];
    
    self.BianJiHeadView = [[UIView alloc]init];
    self.BianJiHeadView.frame =CGRectMake(0, 0, LL_ScreenWidth, LL_StatusBarAndNavigationBarHeight);
    self.BianJiHeadView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.BianJiHeadView];
    
    _BianJiQuanXuanButton = [[UIButton alloc]init];
    [_BianJiQuanXuanButton setTitle:Localized(@"全选", nil) forState:UIControlStateNormal];
    _BianJiQuanXuanButton.titleLabel.font = kFont(16);
    [_BianJiQuanXuanButton setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
    _BianJiQuanXuanButton.selected = NO;
    _BianJiQuanXuanButton.frame = CGRectMake(0, LL_StatusBarHeight+6, namerect.size.width+32, 32);
    [_BianJiQuanXuanButton addTarget:self action:@selector(ClickQuanXuan) forControlEvents:UIControlEventTouchUpInside];
    [self.BianJiHeadView addSubview:_BianJiQuanXuanButton];
    
    _BianJiWanChengButton = [[UIButton alloc]init];
    [_BianJiWanChengButton setTitle:Localized(@"完成", nil) forState:UIControlStateNormal];
    _BianJiWanChengButton.titleLabel.font = kFont(16);
    [_BianJiWanChengButton setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
    _BianJiWanChengButton.selected = NO;
    _BianJiWanChengButton.frame = CGRectMake(LL_ScreenWidth-namerect.size.width-32, LL_StatusBarHeight+6, namerect.size.width+32, 32);
    [_BianJiWanChengButton addTarget:self action:@selector(ClickWanCheng) forControlEvents:UIControlEventTouchUpInside];
    [self.BianJiHeadView addSubview:_BianJiWanChengButton];
    
    self.BianJiHeadView.hidden = YES;
    
    self.NGZBtn = [[UIButton alloc]init];
    self.NGZBtn.frame = CGRectMake(20, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth/2.0-20, 30);
    self.NGZBtn.titleLabel.font = BoldFont(16);
    [self.NGZBtn setTitleColor:HexStringColor(@"#B3B3B3") forState:UIControlStateNormal];
    [self.NGZBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
    [self.NGZBtn setTitle:Localized(@"下载中", nil) forState:UIControlStateNormal];
    [self.NGZBtn addTarget:self action:@selector(ClickGZBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NGZBtn];
    self.NGZBtn.selected = YES;
    
    self.NXXBtn = [[UIButton alloc]init];
    self.NXXBtn.frame = CGRectMake(LL_ScreenWidth/2.0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth/2.0-20, 30);
    self.NXXBtn.titleLabel.font = BoldFont(16);
    [self.NXXBtn setTitleColor:HexStringColor(@"#B3B3B3") forState:UIControlStateNormal];
    [self.NXXBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateSelected];
    [self.NXXBtn setTitle:Localized(@"已下载", nil) forState:UIControlStateNormal];
    [self.NXXBtn addTarget:self action:@selector(ClickXXBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NXXBtn];
    self.NXXBtn.selected = NO;
    
    self.HeadLineView = [[UIView alloc]init];
    self.HeadLineView.backgroundColor = HexStringColor(@"#FF544C");
    self.HeadLineView.layer.cornerRadius = 2;
    self.HeadLineView.layer.masksToBounds = YES;
    [self.view addSubview:self.HeadLineView];
    self.HeadLineView.frame = CGRectMake(20+(LL_ScreenWidth/2.0-20-22)/2.0, LL_StatusBarAndNavigationBarHeight+34, 22, 3);
    
    UIView * linefourView = [[UIView alloc]init];
    linefourView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight+37, LL_ScreenWidth, 1);
    linefourView.backgroundColor = HexStringColor(@"#F4F4F4");
    [self.view addSubview:linefourView];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.HeadNavigationView.backgroundColor = HexStringColor(@"#1F1F1F");
        _HeadNavigationTitleLab.textColor = HexStringColor(@"#FFFFFF");
        [_HeadNavigationBackButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        [_HeadNavigationRightMoreButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        self.BianJiHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
        [_BianJiQuanXuanButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        [_BianJiWanChengButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#707070") forState:UIControlStateNormal];
        [self.NGZBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        [self.NXXBtn setTitleColor:HexStringColor(@"#707070") forState:UIControlStateNormal];
        [self.NXXBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateSelected];
        linefourView.backgroundColor = HexStringColor(@"#313131");
    }
    
    [self buildUI];
    // Do any additional setup after loading the view.
}

- (void)goBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)ClickBianJi {
    if (_editType == 0) {
        [self setEditType:1];
    }else if (_editType == 2){
        [self setEditType:3];
    }
}

- (void)ClickQuanXuan {
    if (_editType == 1) {
        if (self.SelectTableAry.count == self.DynamicDataArr.count) {
            self.SelectTableAry = [[NSMutableArray alloc]init];
        }else{
            self.SelectTableAry = [[NSMutableArray alloc]initWithArray:self.DynamicDataArr];
        }
        if (self.SelectTableAry.count > 0) {
            _BoDeBtn.selected = YES;
        }else{
            _BoDeBtn.selected = NO;
        }
        [self.BoDeBtn setTitle:[NSString stringWithFormat:@"%@(%lu)",Localized(@"bookshelfshanchu", nil),(unsigned long)self.SelectTableAry.count] forState:UIControlStateNormal];
        [self.DynamicTableView reloadData];
    }else if (_editType == 3){
        if (self.SelectTableAry.count == self.MessageDataArr.count) {
            self.SelectTableAry = [[NSMutableArray alloc]init];
        }else{
            self.SelectTableAry = [[NSMutableArray alloc]initWithArray:self.MessageDataArr];
        }
        if (self.SelectTableAry.count > 0) {
            _BoDeBtn.selected = YES;
        }else{
            _BoDeBtn.selected = NO;
        }
        [self.BoDeBtn setTitle:[NSString stringWithFormat:@"%@(%lu)",Localized(@"bookshelfshanchu", nil),(unsigned long)self.SelectTableAry.count] forState:UIControlStateNormal];
        [self.MessageTableView reloadData];
    }
}

- (void)ClickWanCheng {
    if (_editType == 1) {
        [self setEditType:0];
    }else if (_editType == 3){
        [self setEditType:2];
    }
}
// 0已下载普通状态、1已下载编辑状态、2下载中普通状态、3下载中编辑状态
- (void)ClickGZBtn{//下载中
    self.NGZBtn.titleLabel.font = BoldFont(16);
    self.NXXBtn.titleLabel.font = kFont(16);
    self.NGZBtn.selected = YES;
    self.NXXBtn.selected = NO;
    [self.MainScrollView setContentOffset:CGPointMake(0, 0) animated:YES];
    _editType = 2;
    [self loadRecordData];
    self.HeadLineView.frame = CGRectMake(20+(LL_ScreenWidth/2.0-20-22)/2.0, LL_StatusBarAndNavigationBarHeight+34, 22, 3);
    
}
// 0已下载普通状态、1已下载编辑状态、2下载中普通状态、3下载中编辑状态
- (void)ClickXXBtn{
    self.NGZBtn.titleLabel.font = kFont(16);
    self.NXXBtn.titleLabel.font = BoldFont(16);
    self.NGZBtn.selected = NO;
    self.NXXBtn.selected = YES;
    [self.MainScrollView setContentOffset:CGPointMake(LL_ScreenWidth, 0) animated:YES];
    _editType = 0;
    [self loadUserInformationData];
    self.HeadLineView.frame = CGRectMake(LL_ScreenWidth/2.0+(LL_ScreenWidth/2.0-20-22)/2.0, LL_StatusBarAndNavigationBarHeight+34, 22, 3);
}

- (void)PrepaidphonerecordsBtn{
   
}

- (void)buildUI{
    self.MainScrollView = [[MessageBGScrollView alloc] initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight+38, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-38)];
    self.MainScrollView.showsHorizontalScrollIndicator = NO;
    self.MainScrollView.bounces = NO;
    self.MainScrollView.pagingEnabled = YES;
    self.MainScrollView.contentSize = CGSizeMake(LL_ScreenWidth * 2, 0);
    self.MainScrollView.delegate = self;
    [self.view addSubview:self.MainScrollView];

    self.DynamicTableView = [[UITableView alloc]initWithFrame:CGRectMake(LL_ScreenWidth, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-38) style:UITableViewStylePlain];
    self.DynamicTableView.delegate = self;
    self.DynamicTableView.dataSource = self;
    self.DynamicTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.DynamicTableView.backgroundColor = [UIColor whiteColor];
    if (@available(iOS 15.0, *)) {
        _DynamicTableView.sectionHeaderTopPadding = 0;
    }
    [self.MainScrollView addSubview:self.DynamicTableView];

    if (@available(iOS 11.0, *)) {
        self.DynamicTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }

    // 1.调整(iOS7以上)表格分隔线边距
    if ([self.DynamicTableView respondsToSelector:@selector(setSeparatorInset:)]) {
        self.DynamicTableView.separatorInset = UIEdgeInsetsZero;
    }
    // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
    if ([self.DynamicTableView respondsToSelector:@selector(setLayoutMargins:)]) {
        self.DynamicTableView.layoutMargins = UIEdgeInsetsZero;
    }
    
    self.MessageTableHeadView = [[UIView alloc]init];//160 34 126
    self.MessageTableHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 41);
    self.MessageTableHeadView.backgroundColor = [UIColor whiteColor];
    
    _ATNumLab = [[UILabel alloc]init];
    _ATNumLab.frame = CGRectMake(18, 15, LL_ScreenWidth, 20);
    _ATNumLab.textColor = HexStringColor(@"#B3B3B3");
    _ATNumLab.font = kFont(14);
    [self.MessageTableHeadView addSubview:_ATNumLab];
    
    _QBZTBtn = [[UIButton alloc]init];
    _QBZTBtn.frame = CGRectMake(LL_ScreenWidth-18-80, 11, 80, 28);
    [_QBZTBtn setTitle:Localized(@"全部暂停", nil) forState:UIControlStateNormal];
    [_QBZTBtn setTitle:Localized(@"全部开启", nil) forState:UIControlStateSelected];
    [_QBZTBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
    _QBZTBtn.titleLabel.font = kFont(14);
    _QBZTBtn.backgroundColor = HexStringColor(@"#EEEEEE");
    _QBZTBtn.layer.cornerRadius = 14.5;
    _QBZTBtn.layer.masksToBounds = YES;
    [_QBZTBtn addTarget:self action:@selector(ClickOpenTZ) forControlEvents:UIControlEventTouchUpInside];
    _QBZTBtn.selected = NO;
    [self.MessageTableHeadView addSubview:_QBZTBtn];
    
    self.MessageTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-38) style:UITableViewStylePlain];
    self.MessageTableView.delegate = self;
    self.MessageTableView.dataSource = self;
    self.MessageTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MessageTableView.backgroundColor = [UIColor whiteColor];
    [self.MainScrollView addSubview:self.MessageTableView];
    if (@available(iOS 15.0, *)) {
        _MessageTableView.sectionHeaderTopPadding = 0;
    }
    self.MessageTableView.rowHeight = 70;
//    [self.MessageTableView setEditing:YES animated:YES];
    if (@available(iOS 11.0, *)) {
        self.MessageTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    self.MessageTableView.tableHeaderView = self.MessageTableHeadView;
    
    [self.view addSubview:self.BoDeleteView];
    self.BoDeleteView.hidden = YES;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.MainScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.DynamicTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MessageTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MessageTableHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
        _ATNumLab.textColor = HexStringColor(@"#707070");
        [_QBZTBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        _QBZTBtn.backgroundColor = HexStringColor(@"#414141");
    }
}
#pragma mark - 全部暂停/开启下载
- (void)ClickOpenTZ{
    NSArray * arr = self.MessageDataArr;
    if (_QBZTBtn.selected == NO) {
        [KDownloadManager pausedDownloadArr:arr];
        _QBZTBtn.selected = YES;
    }else{
        [KDownloadManager resumeDownloadArr:arr];
        _QBZTBtn.selected = NO;
    }
}

#pragma mark - 0已下载普通状态、1已下载编辑状态、2下载中普通状态、3下载中编辑状态、4打开管理普通状态、5打开管理编辑状态
- (void)setEditType:(NSInteger)editType {
    _editType = editType;
    self.SelectTableAry = [[NSMutableArray alloc]init];
    if (_editType == 0) {
        _HeadNavigationView.hidden = NO;
        _QBZTBtn.hidden = NO;
        _BianJiHeadView.hidden = YES;
        _BoDeleteView.hidden = YES;
        
        [self.MainScrollView addSubview:self.DynamicTableView];
        [self.MainScrollView addSubview:self.MessageTableView];
        self.DynamicTableView.frame = CGRectMake(LL_ScreenWidth, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-38);
        self.MessageTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-38);
        
        [self.MainScrollView setContentOffset:CGPointMake(LL_ScreenWidth, 0) animated:NO];
    } else if (_editType == 1) {
        _HeadNavigationView.hidden = YES;
        _QBZTBtn.hidden = YES;
        _BianJiHeadView.hidden = NO;
        _BoDeleteView.hidden = NO;
        
        [self.view addSubview:self.DynamicTableView];
        self.DynamicTableView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin-41);
        
        [_BoDeBtn setTitle:[NSString stringWithFormat:@"%@(0)",Localized(@"bookshelfshanchu", nil)] forState:UIControlStateNormal];
    } else if (_editType == 2) {
        _HeadNavigationView.hidden = NO;
        _BianJiHeadView.hidden = YES;
        _BoDeleteView.hidden = YES;
        
        [self.MainScrollView addSubview:self.DynamicTableView];
        [self.MainScrollView addSubview:self.MessageTableView];
        self.DynamicTableView.frame = CGRectMake(LL_ScreenWidth, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-38);
        self.MessageTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-38);
        
        [self.MainScrollView setContentOffset:CGPointMake(0, 0) animated:NO];
    } else if (_editType == 3) {
        _HeadNavigationView.hidden = YES;
        _QBZTBtn.hidden = YES;
        _BianJiHeadView.hidden = NO;
        _BoDeleteView.hidden = NO;
        
        [self.view addSubview:self.MessageTableView];
        self.MessageTableView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-LL_TabbarSafeBottomMargin-41);
        
        [_BoDeBtn setTitle:[NSString stringWithFormat:@"%@(0)",Localized(@"bookshelfshanchu", nil)] forState:UIControlStateNormal];
    }else if (_editType == 4) {
        _PopDeBtn.hidden = YES;
    }else if (_editType == 5) {
        _PopDeBtn.hidden = NO;
    }
    [self.DynamicTableView reloadData];
    [self.MessageTableView reloadData];
    [self.MainTableView reloadData];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    if (scrollView == self.MainScrollView) {
        CGFloat offSetW = scrollView.contentOffset.x;
        if (offSetW == 0) {
            self.NGZBtn.selected = YES;
            self.NXXBtn.selected = NO;
            _editType = 2;
            [self loadRecordData];
            self.HeadLineView.frame = CGRectMake(20+(LL_ScreenWidth/2.0-20-22)/2.0, LL_StatusBarAndNavigationBarHeight+34, 22, 3);
        }else{
            self.NGZBtn.selected = NO;
            self.NXXBtn.selected = YES;
            _editType = 0;
            [self loadUserInformationData];
            self.HeadLineView.frame = CGRectMake(LL_ScreenWidth/2.0+(LL_ScreenWidth/2.0-20-22)/2.0, LL_StatusBarAndNavigationBarHeight+34, 22, 3);
        }
    }
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([cell respondsToSelector:@selector(setLayoutMargins:)]) {
        [cell setLayoutMargins:UIEdgeInsetsZero];
    }
}

- (void)loadUserInformationData{
    //检查文件夹
    [self.DynamicDataArr removeAllObjects];
    
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSString *dirPath = [docPath stringByAppendingPathComponent:@"/BookChapterListenBookCache"];
    NSLog(@"dirPath = %@",dirPath);
    BOOL isDirExist= [fm fileExistsAtPath:dirPath];
    //判断文件夹是否存在
    if (isDirExist) {
//        NSLog(@"文件夹存在");
        NSArray *subPaths;
        subPaths = [fm contentsOfDirectoryAtPath:dirPath error:nil];
        NSLog(@"subPaths = %@",subPaths);
        for (int i = 0; i<subPaths.count; i++) {
            BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageNoUidWithBookID:[NSString stringWithFormat:@"%@",subPaths[i]]];
            NSString *bookCachePath = [NSString stringWithFormat:@"%@/%@",dirPath,subPaths[i]];
            if (bookRLMObj != nil) {//书存在
                NSDictionary * BoDic = @{@"BookName":bookRLMObj.bookName,
                                         @"BookID":[NSString stringWithFormat:@"%@",subPaths[i]],
                                         @"BookCache":bookCachePath,
                                         @"BookCover":bookRLMObj.bookCover,
                                         @"BookCacheSize":[NSString stringWithFormat:@"%llu",[self folderSizeAtPath:bookCachePath]],
                };
                [self.DynamicDataArr addObject:BoDic];
            }
        }
        
        if (subPaths.count == 0) {
            [self showNoDataView];
            self.Nodataview.hidden = NO;
            self.QBZTBtn.hidden = YES;
            self.ATNumLab.hidden = YES;
            self.HeadNavigationRightMoreButton.hidden = YES;
        } else {
            self.QBZTBtn.hidden = NO;
            self.ATNumLab.hidden = NO;
            self.HeadNavigationRightMoreButton.hidden = NO;
            [self.Nodataview removeFromSuperview];
            self.Nodataview = nil;
            if (!self.Nodataview.hidden) {
                self.Nodataview.hidden = YES;
            }
        }
    }else{
        NSLog(@"文件夹不存在");
    }
    [self.DynamicTableView reloadData];
}

- (void)loadRecordData{
    //    if (model.isDownload) {
    //        GKDownloadModel *dModel = [GKDownloadModel new];
    //        dModel.fileID = model.song_id;
    //
    //        [KDownloadManager removeDownloadArr:@[dModel]];
    //    }else {
    //        [GKWYMusicTool downloadMusicWithSongId:model.song_id];
    //    }

    self.MessageDataArr = [[NSMutableArray alloc]initWithArray:[KDownloadManager toDownloadFileList]];
    
    _ATNumLab.text = [NSString stringWithFormat:@"共%lu个",(unsigned long)self.MessageDataArr.count];
    [self.MessageTableView reloadData];
    if (self.MessageDataArr.count == 0) {
        [self showXZZNoDataView];
        self.NoXXZdataview.hidden = NO;
        self.QBZTBtn.hidden = YES;
        self.ATNumLab.hidden = YES;
        self.HeadNavigationRightMoreButton.hidden = YES;
    } else {
        self.QBZTBtn.hidden = NO;
        self.ATNumLab.hidden = NO;
        self.HeadNavigationRightMoreButton.hidden = NO;
        [self.NoXXZdataview removeFromSuperview];
        self.NoXXZdataview = nil;
        if (!self.NoXXZdataview.hidden) {
            self.NoXXZdataview.hidden = YES;
        }
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.DynamicTableView) {
        return self.DynamicDataArr.count;
    }else if (tableView == self.MessageTableView){
        return self.MessageDataArr.count;
    }else{
        return self.YuYinShowArr.count;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.DynamicTableView) {
        ListenMyDowYXZTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"YXZ"];
        if (cell==nil) {
            cell=[[ListenMyDowYXZTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"YXZ"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        NSDictionary *Dic = self.DynamicDataArr[indexPath.row];
        cell.editType = self.editType;
        cell.CellDic = Dic;
        cell.delegate = self;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            if ([self.SelectTableAry containsObject:Dic]) {
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_pre_Dark"];
            }else{
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_Dark"];
            }
        }else{
            if ([self.SelectTableAry containsObject:Dic]) {
                cell.RightChooseImage.image = [UIImage imageNamed:@"ReadingRecord_icon_xz_pre"];
            }else{
                cell.RightChooseImage.image = [UIImage imageNamed:@"ReadingRecord_icon_xz"];
            }
        }
        
        return cell;
    }else if (tableView == self.MessageTableView){
        ListenMyDowXiaZaiZhongTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"XZZ"];
        if (cell==nil) {
            cell=[[ListenMyDowXiaZaiZhongTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"XZZ"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.editType = self.editType;
        GKDownloadModel * Dmodel = self.MessageDataArr[indexPath.row];
        cell.delegate = self;
        cell.model = Dmodel;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            if ([self.SelectTableAry containsObject:Dmodel]) {
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_pre_Dark"];
            }else{
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_Dark"];
            }
        }else{
            if ([self.SelectTableAry containsObject:Dmodel]) {
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_pre"];
            }else{
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz"];
            }
        }
        return cell;
    }else{
        ListenMyDowGLPopListTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[ListenMyDowGLPopListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        NSDictionary *Dic = self.YuYinShowArr[indexPath.row];
        cell.editType = self.editType;
        cell.CellDic = Dic;
        cell.delegate = self;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            if ([self.SelectTableAry containsObject:Dic]) {
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_pre_Dark"];
            }else{
                cell.RightChooseImage.image = [UIImage imageNamed:@"Listen_icon_CellDowloadxz_Dark"];
            }
        }else{
            if ([self.SelectTableAry containsObject:Dic]) {
                cell.RightChooseImage.image = [UIImage imageNamed:@"ReadingRecord_icon_xz_pre"];
            }else{
                cell.RightChooseImage.image = [UIImage imageNamed:@"ReadingRecord_icon_xz"];
            }
        }
        
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.DynamicTableView) {
        return 111;
    }else if (tableView == self.MainTableView) {
        return 51;
    }else{
        return 70;
    }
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
//    if (tableView == self.DynamicTableView) {
//        NSDictionary *dic = self.DynamicDataArr[indexPath.row];
//    }else{
//        NSDictionary *Dic = self.MessageDataArr[indexPath.row];
//    }
}

- (void)tableView:(UITableView *)tableView willBeginEditingRowAtIndexPath:(NSIndexPath *)indexPath {
    if (tableView == self.MessageTableView) {
        self.MainScrollView.scrollEnabled = NO;
    }
}

- (void)tableView:(UITableView *)tableView didEndEditingRowAtIndexPath:(nullable NSIndexPath *)indexPath {
    if (tableView == self.MessageTableView) {
        self.MainScrollView.scrollEnabled = YES;
    }
}

#pragma mark - CellDelegate
- (void)ListenMyDowGLPopListTableViewCellClickCellmodel:(NSDictionary *)CellDic WithBtnType:(NSString *)BtnType{
    if (self.editType == 5) {
        if ([self.SelectTableAry containsObject:CellDic]) {
            [self.SelectTableAry removeObject:CellDic];
        }else{
            [self.SelectTableAry addObject:CellDic];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.MainTableView reloadData];
        });
    }
}

- (void)ListenMyDowYXZTableViewCellClickCellmodel:(NSDictionary *)CellDic WithBtnType:(NSString *)BtnType{
    if (self.editType == 0) {
        self.SelectGLDic = CellDic;
        //点击了管理
        _editType = 4;
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [keyWin addSubview:self.bottomView];
        
        self.bottomView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-158);
        
        self.maskBtn.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.5600];
        
        [UIView animateWithDuration:0.3 animations:^{
            self.bottomView.frame = CGRectMake(0, 158, LL_ScreenWidth, LL_ScreenHeight-158);
        } completion:^(BOOL finished) {
            
        }];
        
        [_TableHeadBookCoverV loadImageWithUrl:[NSString stringWithFormat:@"%@",CellDic[@"BookCover"]] placeHolder:nil];
        _TableBookNameL.text = [NSString stringWithFormat:@"%@",CellDic[@"BookName"]];
        
//        NSString *fileName = [NSString stringWithFormat:@"%@/%@/",model.fileBookId,model.fileTTSPerId];
//        [[NSFileManager defaultManager] createDirectoryAtPath:[[KDownloadManager downloadDataDir] stringByAppendingPathComponent:fileName] withIntermediateDirectories:YES attributes:nil error:nil];

        NSArray *subPaths;
        NSFileManager *fm = [NSFileManager defaultManager];
        subPaths = [fm contentsOfDirectoryAtPath:[NSString stringWithFormat:@"%@",CellDic[@"BookCache"]] error:nil];
        _TableBookNumL.text = [NSString stringWithFormat:@"%lu章｜%@K",(unsigned long)subPaths.count,CellDic[@"BookCacheSize"]];
        
        _PopTableYXZNumL.text = [NSString stringWithFormat:@"%lu章｜%@K",(unsigned long)subPaths.count,CellDic[@"BookCacheSize"]];
        
        for (UIView *view in self.YuYinTypeScrollView.subviews) {
            [view removeFromSuperview];
        }
        
        self.YuYinLineView = [[UIView alloc]init];
        self.YuYinLineView.backgroundColor = HexStringColor(@"#FF544C");
        self.YuYinLineView.layer.cornerRadius = 1.5;
        self.YuYinLineView.layer.masksToBounds = YES;
        [self.YuYinTypeScrollView addSubview:self.YuYinLineView];
        
        
        NSMutableArray * TTsArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppListenTTSPer]]];
        
        self.Titlenum = 0;
        double Typewidth = 7;
        for (int i = 0; i<TTsArr.count; i++) {
            NSDictionary *FDic = TTsArr[i];
            UIButton *titlebtn = [[UIButton alloc]init];
            [titlebtn setTitle:[NSString stringWithFormat:@"%@",FDic[@"name"]] forState:UIControlStateNormal];
            CGRect TypeBtnDrect = [[NSString stringWithFormat:@"%@",FDic[@"name"]] boundingRectWithSize:CGSizeMake(MAXFLOAT, 45) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:kFont(16)} context:nil];
            titlebtn.frame = CGRectMake(Typewidth , 0, TypeBtnDrect.size.width + 22, 34);
            Typewidth = Typewidth + TypeBtnDrect.size.width + 22;
            
            [titlebtn setTitleColor:[UIColor colorWithHexString:@"333333"] forState:UIControlStateNormal];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                [titlebtn setTitleColor:[UIColor colorWithHexString:@"FFFFFF"] forState:UIControlStateNormal];
            }
            titlebtn.titleLabel.font = kFont(16);
            titlebtn.tag = 100000000+i;
            [titlebtn addTarget:self action:@selector(change:) forControlEvents:(UIControlEventTouchUpInside)];
            [self.YuYinTypeScrollView addSubview:titlebtn];
            //横竖两种滚轮都不显示
            self.YuYinTypeScrollView.showsVerticalScrollIndicator = NO;
            self.YuYinTypeScrollView.showsHorizontalScrollIndicator = NO;
            
            if (i == 0) {
                [self.YuYinLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(titlebtn.mas_bottom);
                    make.centerX.equalTo(titlebtn);
                    make.width.equalTo(22);
                    make.height.equalTo(3);
                }];
            }
        }
        self.YuYinTypeScrollView.contentSize = CGSizeMake(Typewidth+10, 25);
        
        
        
        _YuYinShowArr = [[NSMutableArray alloc]init];
        
        NSDictionary *FitstDic = TTsArr[0];
        NSArray *WJPaths;
        WJPaths = [fm contentsOfDirectoryAtPath:[NSString stringWithFormat:@"%@/%@",CellDic[@"BookCache"],[NSString stringWithFormat:@"%@",FitstDic[@"per"]]] error:nil];
        
        for (NSString *file in WJPaths) {
            NSString *YYWJPa = [[NSString stringWithFormat:@"%@/%@",CellDic[@"BookCache"],[NSString stringWithFormat:@"%@",FitstDic[@"name"]]] stringByAppendingPathComponent:file];
            if (file.length >4) {
                NSString * YYChapterID = [file substringWithRange:NSMakeRange(0, file.length-4)];
                BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:[NSString stringWithFormat:@"%@",CellDic[@"BookID"]] AndChapterID:YYChapterID];
                if (ChapterDBModel != nil) {
                    NSDictionary * BoDic = @{@"CharpterName":ChapterDBModel.chaptersName,
                                             @"CharpterID":ChapterDBModel.chaptersid,
                                             @"CharpterPath":YYWJPa,
                                             @"BookName":[NSString stringWithFormat:@"%@",CellDic[@"BookName"]],
                                             @"BookID":[NSString stringWithFormat:@"%@",CellDic[@"BookID"]],
                                             @"BookCache":[NSString stringWithFormat:@"%@",CellDic[@"BookCache"]],
                                             @"BookCover":[NSString stringWithFormat:@"%@",CellDic[@"BookCover"]],
                                             @"BookCacheSize":[NSString stringWithFormat:@"%@",CellDic[@"BookCacheSize"]],
                    };
                    [self.YuYinShowArr addObject:BoDic];
                }
            }
        }
        
        [_MainTableView reloadData];
        
        
    }else if(self.editType == 1){
        if ([self.SelectTableAry containsObject:CellDic]) {
            [self.SelectTableAry removeObject:CellDic];
        }else{
            [self.SelectTableAry addObject:CellDic];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.DynamicTableView reloadData];
            if (self.SelectTableAry.count > 0) {
                self.BoDeBtn.selected = YES;
            }else{
                self.BoDeBtn.selected = NO;
            }
            [self.BoDeBtn setTitle:[NSString stringWithFormat:@"%@(%lu)",Localized(@"bookshelfshanchu", nil),(unsigned long)self.SelectTableAry.count] forState:UIControlStateNormal];
        });
    }
}

- (void) change:(UIButton*)btn{
    if (self.Titlenum == btn.tag-100000000) {
        
    }else{
        self.Titlenum = btn.tag-100000000;
        
        UIButton *find_btn = (UIButton *)[self.YuYinTypeScrollView viewWithTag:100000000+self.Titlenum];
        
        [self.YuYinLineView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(find_btn.mas_bottom);
            make.centerX.equalTo(find_btn);
            make.width.equalTo(22);
            make.height.equalTo(3);
        }];
        
        
        
        if (self.YuYinTypeScrollView.contentSize.width>LL_ScreenWidth) {
            int X = self.YuYinTypeScrollView.contentSize.width-LL_ScreenWidth;
            
            self.YuYinTypeScrollView.contentOffset = CGPointMake(X/5.0*self.Titlenum, 0);
        }
        NSMutableArray * TTsArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppListenTTSPer]]];
        NSDictionary *FitstDic = TTsArr[self.Titlenum];
        
        _YuYinShowArr = [[NSMutableArray alloc]init];
        NSArray *WJPaths;
        NSFileManager *fm = [NSFileManager defaultManager];
        WJPaths = [fm contentsOfDirectoryAtPath:[NSString stringWithFormat:@"%@/%@",self.SelectGLDic[@"BookCache"],[NSString stringWithFormat:@"%@",FitstDic[@"per"]]] error:nil];
        
        for (NSString *file in WJPaths) {
            NSString *YYWJPa = [[NSString stringWithFormat:@"%@/%@",self.SelectGLDic[@"BookCache"],[NSString stringWithFormat:@"%@",FitstDic[@"name"]]] stringByAppendingPathComponent:file];
            if (file.length >4) {
                NSString * YYChapterID = [file substringWithRange:NSMakeRange(0, file.length-4)];
                BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookID"]] AndChapterID:YYChapterID];
                if (ChapterDBModel != nil) {
                    NSDictionary * BoDic = @{@"CharpterName":ChapterDBModel.chaptersName,
                                             @"CharpterID":ChapterDBModel.chaptersid,
                                             @"CharpterPath":YYWJPa,
                                             @"BookName":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookName"]],
                                             @"BookID":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookID"]],
                                             @"BookCache":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookCache"]],
                                             @"BookCover":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookCover"]],
                                             @"BookCacheSize":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookCacheSize"]],
                    };
                    [self.YuYinShowArr addObject:BoDic];
                }
            }
        }
        
        [_MainTableView reloadData];
    }
}

- (void)ListenMyDowXiaZaiZhongTableViewCellClickCellmodel:(GKDownloadModel *)Cellmodel WithBtnType:(NSString *)BtnType{
    
    if ([BtnType isEqualToString:@"JD"]) {
        if(Cellmodel.state == GKDownloadManagerStateNone||Cellmodel.state == GKDownloadManagerStateWaiting||Cellmodel.state == GKDownloadManagerStateDownloading||Cellmodel.state == GKDownloadManagerStateFailed){//未开始 等待 下载中 失败
            [KDownloadManager pausedDownloadArr:@[Cellmodel]];
        }else if(Cellmodel.state == GKDownloadManagerStatePaused){//暂停
            [KDownloadManager resumeDownloadArr:@[Cellmodel]];
        }else if(Cellmodel.state == GKDownloadManagerStateFileFoesNotExist){//不存在
            
        }
    }else{
        if (self.editType == 2) {
            
        }else if(self.editType == 3){
            if ([self.SelectTableAry containsObject:Cellmodel]) {
                [self.SelectTableAry removeObject:Cellmodel];
            }else{
                [self.SelectTableAry addObject:Cellmodel];
            }
            if (self.SelectTableAry.count > 0) {
                _BoDeBtn.selected = YES;
            }else{
                _BoDeBtn.selected = NO;
            }
            [self.BoDeBtn setTitle:[NSString stringWithFormat:@"%@(%lu)",Localized(@"bookshelfshanchu", nil),(unsigned long)self.SelectTableAry.count] forState:UIControlStateNormal];
        }
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.MessageTableView reloadData];
    });
    
}

#pragma mark - GKDownloadManagerDelegate
- (void)gkDownloadManager:(GKDownloadManager *)downloadManager downloadModel:(GKDownloadModel *)downloadModel stateChanged:(GKDownloadManagerState)state {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.MainScrollView.contentOffset.x == 0) {
            [self loadRecordData];
        }else{
            [self loadUserInformationData];
        }
    });
}

- (void)gkDownloadManager:(GKDownloadManager *)downloadManager downloadModel:(GKDownloadModel *)downloadModel totalSize:(NSInteger)totalSize downloadSize:(NSInteger)downloadSize progress:(float)progress{
    
    if (self.editType == 2||self.editType == 3) {
        NSArray *musicList = self.MessageDataArr;
        __block NSUInteger currentIndex = 0;
        [musicList enumerateObjectsUsingBlock:^(GKDownloadModel *obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([obj.fileChapterId isEqualToString:downloadModel.fileChapterId]) {
                currentIndex = idx;
                *stop = YES;
            }
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:currentIndex inSection:0];
            [self.MessageTableView reloadRowsAtIndexPaths:[NSArray arrayWithObjects:indexPath,nil] withRowAnimation:UITableViewRowAnimationNone];
            ListenMyDowXiaZaiZhongTableViewCell *cell = [self.MessageTableView cellForRowAtIndexPath:indexPath];
            cell.ProgressView.progressValue = progress;
        });
    }
}

- (NSMutableArray *)MessageDataArr {
    if (!_MessageDataArr) {
        _MessageDataArr = [NSMutableArray array];
    }
    return _MessageDataArr;
}

- (NSMutableArray *)DynamicDataArr {
    if (!_DynamicDataArr) {
        _DynamicDataArr = [NSMutableArray array];
    }
    return _DynamicDataArr;
}
#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    _editType = 0;
    [UIView animateWithDuration:0.3 animations:^{
        self.bottomView.frame = CGRectMake(0, LL_ScreenHeight+LL_ScreenHeight+LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight-158);
    } completion:^(BOOL finished) {
        [self.maskBtn removeFromSuperview];
        [self.bottomView removeFromSuperview];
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

- (NSMutableArray *)SelectTableAry {
    if (!_SelectTableAry) {
        _SelectTableAry = [[NSMutableArray alloc]init];
    }
    return _SelectTableAry;
}
#pragma mark 删除页面
- (UIView *)BoDeleteView {
    if (!_BoDeleteView) {
        _BoDeleteView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight-LL_TabbarSafeBottomMargin-41, screenWidth, 41+LL_TabbarSafeBottomMargin)];
        _BoDeleteView.backgroundColor = [UIColor whiteColor];
        
        UIView * linefourView = [[UIView alloc]init];
        linefourView.frame = CGRectMake(0, 0, LL_ScreenWidth, 1);
        linefourView.backgroundColor = HexStringColor(@"#F4F4F4");
        [_BoDeleteView addSubview:linefourView];
        
        _BoDeBtn = [[UIButton alloc] init];
        [_BoDeBtn setTitle:Localized(@"bookshelfshanchu", nil) forState:UIControlStateNormal];
        _BoDeBtn.titleLabel.font = kFont(16);
        [_BoDeBtn setTitleColor:HexStringColor(@"#BEBEBE") forState:UIControlStateNormal];
        [_BoDeBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        _BoDeBtn.frame = CGRectMake(0, 1, LL_ScreenWidth, 40);
        [_BoDeBtn addTarget:self action:@selector(BoDeClick) forControlEvents:UIControlEventTouchUpInside];
        [_BoDeleteView addSubview:_BoDeBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _BoDeleteView.backgroundColor = HexStringColor(@"#1F1F1F");
            linefourView.backgroundColor = HexStringColor(@"#313131");
            [_BoDeBtn setTitleColor:HexStringColor(@"#626262") forState:UIControlStateNormal];
            [_BoDeBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateSelected];
        }
    }
    return _BoDeleteView;
}

- (void)BoDeClick{
    if (self.editType == 1) {
        if (self.SelectTableAry.count>0) {
            NSArray * NewArr = self.SelectTableAry;
            for (int i = 0; i<NewArr.count; i++) {
                NSDictionary * Dic = NewArr[i];
                NSString * path = Dic[@"BookCache"];
                NSFileManager *fileManager = [NSFileManager defaultManager];
                [fileManager removeItemAtPath:path error:nil];
                
                BOOL isSuccess = [fileManager removeItemAtPath:path error:nil];
                if (isSuccess) {
                    [self.SelectTableAry removeObject:Dic];
                    NSLog(@"delete success");
                }else{
                    NSLog(@"delete fail");
                }
//                NSString * BookID = Dic[@"BookID"];
            }
//            if (self.SelectTableAry.count == 0) {
                [MBProgressHUD an_showMessage:Localized(@"CacheDelSuccessTitle", nil) toView:self.view];
//            }else{
//                [MBProgressHUD an_showMessage:Localized(@"CacheDelFailTitle", nil) toView:self.view];
//            }
            [self setEditType:0];
            [self loadUserInformationData];
        }
    }else if (self.editType == 3) {
        if (self.SelectTableAry.count>0) {
            [KDownloadManager removeDownloadArr:self.SelectTableAry];
            [self setEditType:2];
            [self loadRecordData];
        }
    }
}
#pragma mark 管理页面
- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, LL_ScreenHeight-158)];
        _bottomView.backgroundColor = [UIColor whiteColor];
        [_bottomView setRoundedCorners:UIRectCornerTopLeft | UIRectCornerTopRight radius:20];
        
        UIButton *PopTabLeftBtn = [[UIButton alloc] init];
        [PopTabLeftBtn setImage:[UIImage imageNamed:@"Listen_icon_PopViewLeftBtn"] forState:UIControlStateNormal];
        PopTabLeftBtn.frame = CGRectMake(6, 9, 44, 44);
        [PopTabLeftBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:PopTabLeftBtn];
        
        _TableHeadBookCoverV = [[UIImageView alloc]init];
        _TableHeadBookCoverV.frame = CGRectMake(18, 48, 49, 66);
        _TableHeadBookCoverV.layer.cornerRadius = 2.9;
        _TableHeadBookCoverV.layer.masksToBounds = YES;
        [_bottomView addSubview:_TableHeadBookCoverV];
        
        _TableBookNameL = [[UILabel alloc]init];
        _TableBookNameL.frame = CGRectMake(76, 60, LL_ScreenWidth-40-76, 20);
        _TableBookNameL.textColor = HexStringColor(@"#333333");
        _TableBookNameL.font = BoldFont(14);
        [_bottomView addSubview:_TableBookNameL];
        
        _TableBookNumL = [[UILabel alloc]init];
        _TableBookNumL.frame = CGRectMake(76, 85, LL_ScreenWidth-40-76, 17);
        _TableBookNumL.textColor = HexStringColor(@"#B3B3B3");
        _TableBookNumL.font = BoldFont(12);
        [_bottomView addSubview:_TableBookNumL];
        
        UIImageView * TCRightimgV = [[UIImageView alloc]init];
        TCRightimgV.frame = CGRectMake(LL_ScreenWidth-30, 75, 12, 12);
        TCRightimgV.image = [UIImage imageNamed:@"ListenMyDownload_icon_popRight"];
        [_bottomView addSubview:TCRightimgV];
        
        UIView * PBLview = [[UIView alloc]init];
        PBLview.frame = CGRectMake(0, 130, LL_ScreenWidth, 6);
        PBLview.backgroundColor = HexStringColor(@"#F4F4F5");
        [_bottomView addSubview:PBLview];
        
        _YuYinTypeScrollView = [[UIScrollView alloc]init];
        _YuYinTypeScrollView.backgroundColor = [UIColor whiteColor];
        _YuYinTypeScrollView.contentSize = CGSizeMake(LL_ScreenWidth, 37);//34+3
        _YuYinTypeScrollView.contentOffset = CGPointMake(0, 0);
        _YuYinTypeScrollView.frame = CGRectMake(0, 155, LL_ScreenWidth, 37);
        [_bottomView addSubview:_YuYinTypeScrollView];
        
        _PopTableYXZNumL = [[UILabel alloc]init];
        _PopTableYXZNumL.frame = CGRectMake(18, 206, LL_ScreenWidth/2.0, 20);
        _PopTableYXZNumL.textColor = HexStringColor(@"#9F9F9F");
        _PopTableYXZNumL.font = kFont(14);
        [_bottomView addSubview:_PopTableYXZNumL];
        
        _PopPXBtn = [[UIButton alloc]init];
        _PopPXBtn.frame = CGRectMake(LL_ScreenWidth-98-60, 206, 60, 20);
        [_PopPXBtn addTarget:self action:@selector(ClickPB) forControlEvents:UIControlEventTouchUpInside];
        [_PopPXBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        _PopPXBtn.titleLabel.font = kFont(14);
        [_PopPXBtn setImage:[UIImage imageNamed:@"ListenMyDownload_icon_PopZX"] forState:UIControlStateNormal];
        [_PopPXBtn setImage:[UIImage imageNamed:@"ListenMyDownload_icon_PopDX"] forState:UIControlStateSelected];
        [_PopPXBtn setTitle:[NSString stringWithFormat:@" %@",Localized(@"MLzhengxuTitle", nil)] forState:UIControlStateNormal];
        [_PopPXBtn setTitle:[NSString stringWithFormat:@" %@",Localized(@"MLdaoxuTitle", nil)] forState:UIControlStateSelected];
        _PopPXBtn.selected = NO;
        [_bottomView addSubview:_PopPXBtn];
        _PopPXBtn.titleEdgeInsets = UIEdgeInsetsZero;
        _PopPXBtn.imageEdgeInsets = UIEdgeInsetsZero;
        _PopPXBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        _PopPXBtn.titleLabel.adjustsFontSizeToFitWidth = YES;
        
        
        _PopBJBtn = [[UIButton alloc]init];
        _PopBJBtn.frame = CGRectMake(LL_ScreenWidth-22-60, 206, 60, 20);
        [_PopBJBtn addTarget:self action:@selector(ClickTS) forControlEvents:UIControlEventTouchUpInside];
        [_PopBJBtn setTitleColor:HexStringColor(@"#333333") forState:UIControlStateNormal];
        _PopBJBtn.titleLabel.font = kFont(14);
        [_PopBJBtn setImage:[UIImage imageNamed:@"ListenMyDownload_icon_PopBJ"] forState:UIControlStateNormal];
        [_PopBJBtn setTitle:[NSString stringWithFormat:@" %@",Localized(@"ReadingRecordbianji", nil)] forState:UIControlStateNormal];
        [_bottomView addSubview:_PopBJBtn];
        _PopBJBtn.titleEdgeInsets = UIEdgeInsetsZero;
        _PopBJBtn.imageEdgeInsets = UIEdgeInsetsZero;
        _PopBJBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        _PopBJBtn.titleLabel.adjustsFontSizeToFitWidth = YES;
        
        self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 240, LL_ScreenWidth, LL_ScreenHeight-158-240-LL_TabbarSafeBottomMargin-40) style:UITableViewStylePlain];
        self.MainTableView.delegate = self;
        self.MainTableView.dataSource = self;
        self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        self.MainTableView.backgroundColor = [UIColor whiteColor];
        [_bottomView addSubview:self.MainTableView];
        if (@available(iOS 15.0, *)) {
            self.MainTableView.sectionHeaderTopPadding = 0;
        }
        if (@available(iOS 11.0, *)) {
            self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        
        _PopDeBtn = [[UIButton alloc] init];
        [_PopDeBtn setTitle:Localized(@"bookshelfshanchu", nil) forState:UIControlStateNormal];
        _PopDeBtn.titleLabel.font = kFont(16);
        [_PopDeBtn setTitleColor:HexStringColor(@"#BEBEBE") forState:UIControlStateNormal];
        [_PopDeBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        _PopDeBtn.frame = CGRectMake(0, LL_ScreenHeight-158-40-LL_TabbarSafeBottomMargin, LL_ScreenWidth, 40);
        [_PopDeBtn addTarget:self action:@selector(PopDeClick) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:_PopDeBtn];
        _PopDeBtn.hidden = YES;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [PopTabLeftBtn setImage:[UIImage imageNamed:@"Listen_icon_PopViewLeftBtn_Dark"] forState:UIControlStateNormal];
            TCRightimgV.image = [UIImage imageNamed:@"ListenMyDownload_icon_popRight_Dark"];
            _bottomView.backgroundColor = HexStringColor(@"#1F1F1F");
            _TableBookNameL.textColor = HexStringColor(@"#FFFFFF");
            _TableBookNumL.textColor = HexStringColor(@"#707070");
            PBLview.backgroundColor = HexStringColor(@"#111111");
            _YuYinTypeScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
            _PopTableYXZNumL.textColor = HexStringColor(@"#707070");
            [_PopPXBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [_PopPXBtn setImage:[UIImage imageNamed:@"ListenMyDownload_icon_PopZX_Dark"] forState:UIControlStateNormal];
            [_PopPXBtn setImage:[UIImage imageNamed:@"ListenMyDownload_icon_PopDX_Dark"] forState:UIControlStateSelected];
            [_PopBJBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
            [_PopBJBtn setImage:[UIImage imageNamed:@"ListenMyDownload_icon_PopBJ_Dark"] forState:UIControlStateNormal];
            self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        }
    }
    return _bottomView;
}

- (void)ClickPB{
    NSArray * chapters = self.YuYinShowArr;
    NSArray * sortedchapters = [[chapters reverseObjectEnumerator] allObjects];
    [self.YuYinShowArr removeAllObjects];
    [self.YuYinShowArr addObjectsFromArray:sortedchapters];
    [self.MainTableView reloadData];
    _PopPXBtn.selected = !_PopPXBtn.selected;
}

- (void)ClickTS{
    if (_editType == 4) {
        [self setEditType:5];
    }else if (_editType == 5){
        [self setEditType:4];
    }
}

- (void)PopDeClick{
    if (self.SelectTableAry.count>0) {
        NSArray * NewArr = self.SelectTableAry;
        for (int i = 0; i<NewArr.count; i++) {
            NSDictionary * Dic = NewArr[i];
            NSString * path = Dic[@"CharpterPath"];
            NSFileManager *fileManager = [NSFileManager defaultManager];
            [fileManager removeItemAtPath:path error:nil];
            
            BOOL isSuccess = [fileManager removeItemAtPath:path error:nil];
            if (isSuccess) {
                [self.SelectTableAry removeObject:Dic];
                NSLog(@"delete success");
            }else{
                NSLog(@"delete fail");
            }
        }

        [MBProgressHUD an_showMessage:Localized(@"CacheDelSuccessTitle", nil) toView:self.view];

        NSMutableArray * TTsArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppListenTTSPer]]];
        NSDictionary *FitstDic = TTsArr[self.Titlenum];
        _YuYinShowArr = [[NSMutableArray alloc]init];
        NSArray *WJPaths;
        NSFileManager *fm = [NSFileManager defaultManager];
        WJPaths = [fm contentsOfDirectoryAtPath:[NSString stringWithFormat:@"%@/%@",self.SelectGLDic[@"BookCache"],[NSString stringWithFormat:@"%@",FitstDic[@"per"]]] error:nil];
        
        for (NSString *file in WJPaths) {
            NSString *YYWJPa = [[NSString stringWithFormat:@"%@/%@",self.SelectGLDic[@"BookCache"],[NSString stringWithFormat:@"%@",FitstDic[@"name"]]] stringByAppendingPathComponent:file];
            if (file.length >4) {
                NSString * YYChapterID = [file substringWithRange:NSMakeRange(0, file.length-4)];
                BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookID"]] AndChapterID:YYChapterID];
                if (ChapterDBModel != nil) {
                    NSDictionary * BoDic = @{@"CharpterName":ChapterDBModel.chaptersName,
                                             @"CharpterID":ChapterDBModel.chaptersid,
                                             @"CharpterPath":YYWJPa,
                                             @"BookName":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookName"]],
                                             @"BookID":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookID"]],
                                             @"BookCache":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookCache"]],
                                             @"BookCover":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookCover"]],
                                             @"BookCacheSize":[NSString stringWithFormat:@"%@",self.SelectGLDic[@"BookCacheSize"]],
                    };
                    [self.YuYinShowArr addObject:BoDic];
                }
            }
        }
        
        [_MainTableView reloadData];
    }

}

// 已下载显示无数据提示
- (void)showNoDataView
{
    if (!_Nodataview) {
        _Nodataview = [[UIView alloc]initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight+165, LL_ScreenWidth, 250)];
        _Nodataview.backgroundColor = [UIColor clearColor];
        [self.DynamicTableView addSubview:_Nodataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"ListenTable_icon_ND"];
        [self.Nodataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.Nodataview addSubview:lab];
        
        lab.text = Localized(@"暂无内容", nil);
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
            make.width.equalTo(281);
            make.height.equalTo(181);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.Nodataview);
            make.top.equalTo(nodataimg.bottom).offset(16);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(45);
        }];
    }
}

// 下载中显示无数据提示
- (void)showXZZNoDataView
{
    if (!_NoXXZdataview) {
        _NoXXZdataview = [[UIView alloc]initWithFrame:CGRectMake(0, 165, LL_ScreenWidth, 250)];
        _NoXXZdataview.backgroundColor = [UIColor clearColor];
        [self.MessageTableView addSubview:_NoXXZdataview];
        
        UIImageView *nodataimg = [[UIImageView alloc]init];
        nodataimg.image = [UIImage imageNamed:@"ListenTable_icon_ND"];
        [self.NoXXZdataview addSubview:nodataimg];
        
        UILabel *lab = [[UILabel alloc]init];
        [self.NoXXZdataview addSubview:lab];
        
        lab.text = Localized(@"暂无内容", nil);
        lab.textColor = HexStringColor(@"#9C9C9C");
        lab.font = kFont(18);
        lab.textAlignment = NSTextAlignmentCenter;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _Nodataview.backgroundColor = [UIColor clearColor];
            lab.textColor = HexStringColor(@"#626262");
        }
        
        [nodataimg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.NoXXZdataview);
            make.top.equalTo(self.NoXXZdataview).offset(40);
            make.width.equalTo(281);
            make.height.equalTo(181);
        }];
        
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.NoXXZdataview);
            make.top.equalTo(nodataimg.bottom).offset(16);
            make.width.equalTo(LL_ScreenWidth);
            make.height.equalTo(45);
        }];
    }
}



//计算整个文件夹中所有文件大小
- (unsigned long long)folderSizeAtPath:(NSString*)folderPath{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL isExist = [fileManager fileExistsAtPath:folderPath];
    if (isExist){
        NSEnumerator *childFileEnumerator = [[fileManager subpathsAtPath:folderPath] objectEnumerator];
        unsigned long long folderSize = 0;
        NSString *fileName = @"";
        while ((fileName = [childFileEnumerator nextObject]) != nil){
            NSString* fileAbsolutePath = [folderPath stringByAppendingPathComponent:fileName];
            folderSize += [self fileSizeAtPath:fileAbsolutePath];
        }
        return folderSize / (1024.0);
    } else {
        NSLog(@"file is not exist");
        return 0;
    }
}
//计算文件大小
- (unsigned long long)fileSizeAtPath:(NSString *)filePath{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL isExist = [fileManager fileExistsAtPath:filePath];
    if (isExist){
        unsigned long long fileSize = [[fileManager attributesOfItemAtPath:filePath error:nil] fileSize];
        return fileSize;
    } else {
        NSLog(@"file is not exist");
        return 0;
    }
}


@end
