//
//  MyDressUpViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/25.
//

#import "MyDressUpViewController.h"
#import "DressUpCollectionViewCell.h"

#import "TZImagePickerController.h"
#import <Photos/Photos.h>
#import "TZImageManager.h"
#import "TZVideoPlayerController.h"
#import "TZPhotoPreviewController.h"
#import "TZGifPhotoPreviewController.h"
#import "TZLocationManager.h"
#import "TZAssetCell.h"
#import <MobileCoreServices/MobileCoreServices.h>
#import "FLAnimatedImage.h"
@interface MyDressUpViewController ()<UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout,UIImagePickerControllerDelegate,UINavigationControllerDelegate,TZImagePickerControllerDelegate>

@property (nonatomic, strong) UIImageView *UserHeadImgV;
@property (nonatomic, strong) UIImageView *DressUPImgV;

@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) NSMutableArray *dataMArray;

@property (nonatomic, assign) CGSize BookCaseItemSize;

@property (nonatomic, copy) NSString *IsXZStr;
@property (nonatomic, copy) NSDictionary *SelectDic;

@property (strong, nonatomic) CLLocation *location;
@property (nonatomic, strong) UIImagePickerController *imagePickerVc;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIView *bottomView;

@property (nonatomic, strong) UILabel *DressNameLab;

@property (nonatomic, strong) UILabel *DressNumLab;

@property (nonatomic, strong) UILabel *DressSXLab;
@property (nonatomic,strong) UILabel * MyBlanceLab;


@end

@implementation MyDressUpViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    [self loadData];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.navigationItem.title = Localized(@"我的装扮", nil);
    
    self.UserHeadImgV = [[UIImageView alloc]init];
    self.UserHeadImgV.frame = CGRectMake(LL_ScreenWidth/2.0-38, 66, 76, 76);
    self.UserHeadImgV.layer.cornerRadius = 38;
    self.UserHeadImgV.layer.masksToBounds = YES;
    [self.view addSubview:self.UserHeadImgV];
    [self.UserHeadImgV  loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
    
    self.DressUPImgV = [[UIImageView alloc]init];
    [self.view addSubview:self.DressUPImgV];
    [self.DressUPImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.UserHeadImgV);
        make.width.equalTo(106.0*76.0/54.0);
        make.height.equalTo(106.0*76.0/54.0);
    }];
    
    if ([UserModel sharedUserModel].headdress.length>0) {
        self.IsXZStr = @"HMZ";
        [self.DressUPImgV  loadImageWithUrl:[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].headdress] placeHolder:nil];
    }else{
        self.IsXZStr = @"MoRen";
        self.DressUPImgV.image = nil;
    }

    UIButton * ChangeBtn = [[UIButton alloc]init];
    ChangeBtn.frame = CGRectMake(LL_ScreenWidth/2.0-38, 66, 76, 76);
    [ChangeBtn addTarget:self action:@selector(ClickHTX) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:ChangeBtn];
    
    
    CGFloat width = floor((screenWidth - 36 - 42) / 3.0);
    CGFloat height = floor((width) * 109.0/99.0)+32+17+10;
    _BookCaseItemSize = CGSizeMake(width, height);

    
    [self.view addSubview:self.collectionView];
    [self.collectionView registerClass:[DressUpCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
    
    UIView *Boview = [[UIView alloc] init];
    Boview.frame = CGRectMake(0,LL_ScreenHeight-70-LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight,LL_ScreenWidth,1);
    Boview.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:Boview];
    
    UIButton * BOLBtn = [[UIButton alloc]init];
    BOLBtn.frame = CGRectMake(18, LL_ScreenHeight-55-LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth/2.0-18-17.5, 40);
    [BOLBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    BOLBtn.titleLabel.font = kFont(16);
    [BOLBtn setTitle:Localized(@"星空币兑换", nil) forState:UIControlStateNormal];
    BOLBtn.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    BOLBtn.layer.borderWidth = 1;
    BOLBtn.layer.cornerRadius = 20;
    [BOLBtn addTarget:self action:@selector(ClickBoLBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:BOLBtn];
    
    UIButton * BORBtn = [[UIButton alloc]init];
    BORBtn.frame = CGRectMake(LL_ScreenWidth/2.0+17.5, LL_ScreenHeight-55-LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth/2.0-18-17.5, 40);
    [BORBtn setTitle:Localized(@"设为头像挂件", nil) forState:UIControlStateNormal];
    [BORBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    BORBtn.backgroundColor = HexStringColor(@"#FF544C");
    BORBtn.layer.cornerRadius = 20;
    BORBtn.layer.masksToBounds = YES;
    BORBtn.titleLabel.font = kFont(16);
    [BORBtn addTarget:self action:@selector(ClickBoRBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:BORBtn];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.collectionView.backgroundColor = HexStringColor(@"#1F1F1F");
        Boview.backgroundColor = HexStringColor(@"#282828");
    }
    // Do any additional setup after loading the view.
}

- (void)ClickBoLBtn{
    if ([self.IsXZStr isEqualToString:@"HMZ"]) {
        
    }else if ([self.IsXZStr isEqualToString:@"MoRen"]){
        
    }else{
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.bottomView];
        
        self.DressNameLab.text = [NSString stringWithFormat:@"%@",self.SelectDic[@"name"]];
        
        NSString * SXStr = [NSString stringWithFormat:@"%@: %@%@",Localized(@"所需", nil),self.SelectDic[@"price"],Localized(@"rechargeXingKongBiTitle", nil)];
        NSMutableAttributedString *SXAtt = [[NSMutableAttributedString alloc]initWithString:SXStr];
        [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,SXStr.length-6)];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FFFFFF") range:NSMakeRange(SXStr.length-3,3)];
        }else{
            [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#333333") range:NSMakeRange(SXStr.length-3,3)];
        }
        self.DressSXLab.attributedText = SXAtt;

        NSString * BLStr = [NSString stringWithFormat:@"%@: %@%@",Localized(@"现有", nil),[UserModel sharedUserModel].money,Localized(@"rechargeXingKongBiTitle", nil)];
        NSMutableAttributedString *BlanceAtt = [[NSMutableAttributedString alloc]initWithString:BLStr];
        [BlanceAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,BLStr.length-6)];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            [BlanceAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FFFFFF") range:NSMakeRange(BLStr.length-3,3)];
        }else{
            [BlanceAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#333333") range:NSMakeRange(BLStr.length-3,3)];
        }
        self.MyBlanceLab.attributedText = BlanceAtt;
        
        [UIView animateWithDuration:0.3 animations:^{
            self.bottomView.frame = CGRectMake(0, screenHeight -308, screenWidth, 308);
        } completion:^(BOOL finished) {
            
        }];
        
        [self findUserFinance];
    }
}

- (void)ClickBoRBtn{
    if ([self.IsXZStr isEqualToString:@"HMZ"]) {
        
    }else if ([self.IsXZStr isEqualToString:@"MoRen"]){
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools HeaddressSetWithParams:@{@"hid":@"9999"} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
           
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:self.view];
            } else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
        }];
    }else{
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools HeaddressSetWithParams:@{@"hid":[NSString stringWithFormat:@"%@",self.SelectDic[@"hid"]]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
           
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:self.view];
            } else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
        }];
    }
}

- (void)loadData {
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools GetHeaddressWithParams:@{} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
       
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [self.dataMArray removeAllObjects];
            NSArray * headdressArr = resDic[@"headdress"];
            self.dataMArray = [[NSMutableArray alloc]initWithArray:headdressArr];
            [self.collectionView reloadData];
            !self.collectionView.mj_header.isRefreshing?:[self.collectionView.mj_header endRefreshing];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

#pragma mark 查询我的余额
-(void)findUserFinance{
    [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
//        UserModel *model = json;
        UserModel *model = [UserModel mj_objectWithKeyValues:json];
        if (model.success) {
            NSString * BLStr = [NSString stringWithFormat:@"%@: %@%@",Localized(@"现有", nil),[UserModel sharedUserModel].money,Localized(@"rechargeXingKongBiTitle", nil)];
            NSMutableAttributedString *BlanceAtt = [[NSMutableAttributedString alloc]initWithString:BLStr];
            [BlanceAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,BLStr.length-6)];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                [BlanceAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FFFFFF") range:NSMakeRange(BLStr.length-3,3)];
            }else{
                [BlanceAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#333333") range:NSMakeRange(BLStr.length-3,3)];
            }
            self.MyBlanceLab.attributedText = BlanceAtt;
        }
        
    } failure:^(NSError * _Nonnull error) {
    }];
}


- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataMArray.count+1;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    

    DressUpCollectionViewCell *cell = (DressUpCollectionViewCell *)[collectionView dequeueReusableCellWithReuseIdentifier:@"cellId" forIndexPath:indexPath];
    if (indexPath.row == 0) {
        [cell.UserImageV  loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
        cell.CoverImageV.image = nil;
        cell.BookNameL.text = Localized(@"默认", nil);
        cell.BookBQL.text = @"";
        if ([self.IsXZStr isEqualToString:@"HMZ"]) {
            cell.CoverBGView.layer.borderWidth = 1;
            cell.CoverBGView.layer.borderColor = HexStringColor(@"#F7F7F7").CGColor;
            cell.CoverBGView.layer.masksToBounds = YES;
            cell.CoverBGView.backgroundColor = HexStringColor(@"#F7F7F7");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                cell.CoverBGView.layer.borderColor = HexStringColor(@"#282828").CGColor;
                cell.CoverBGView.backgroundColor = HexStringColor(@"#282828");
            }
        }else if ([self.IsXZStr isEqualToString:@"MoRen"]){
            cell.CoverBGView.layer.borderWidth = 1;
            cell.CoverBGView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            cell.CoverBGView.layer.masksToBounds = YES;
            cell.CoverBGView.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.06];
        }else{
            cell.CoverBGView.layer.borderWidth = 1;
            cell.CoverBGView.layer.borderColor = HexStringColor(@"#F7F7F7").CGColor;
            cell.CoverBGView.layer.masksToBounds = YES;
            cell.CoverBGView.backgroundColor = HexStringColor(@"#F7F7F7");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                cell.CoverBGView.layer.borderColor = HexStringColor(@"#282828").CGColor;
                cell.CoverBGView.backgroundColor = HexStringColor(@"#282828");
            }
        }
    }else{
        NSDictionary * dic = self.dataMArray[indexPath.row-1];
        cell.DressDic = dic;
        if ([self.IsXZStr isEqualToString:@"HMZ"]) {
            if ([dic[@"isused"] intValue]==1) {
                cell.CoverBGView.layer.borderWidth = 1;
                cell.CoverBGView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
                cell.CoverBGView.layer.masksToBounds = YES;
                cell.CoverBGView.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.06];
            }else{
                cell.CoverBGView.layer.borderWidth = 1;
                cell.CoverBGView.layer.borderColor = HexStringColor(@"#F7F7F7").CGColor;
                cell.CoverBGView.layer.masksToBounds = YES;
                cell.CoverBGView.backgroundColor = HexStringColor(@"#F7F7F7");
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                    cell.CoverBGView.layer.borderColor = HexStringColor(@"#282828").CGColor;
                    cell.CoverBGView.backgroundColor = HexStringColor(@"#282828");
                }
            }
        }else if ([self.IsXZStr isEqualToString:@"MoRen"]){
            cell.CoverBGView.layer.borderWidth = 1;
            cell.CoverBGView.layer.borderColor = HexStringColor(@"#F7F7F7").CGColor;
            cell.CoverBGView.layer.masksToBounds = YES;
            cell.CoverBGView.backgroundColor = HexStringColor(@"#F7F7F7");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                cell.CoverBGView.layer.borderColor = HexStringColor(@"#282828").CGColor;
                cell.CoverBGView.backgroundColor = HexStringColor(@"#282828");
            }
        }else{
            if ([dic[@"hid"] intValue]==[self.SelectDic[@"hid"] intValue]) {
                cell.CoverBGView.layer.borderWidth = 1;
                cell.CoverBGView.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
                cell.CoverBGView.layer.masksToBounds = YES;
                cell.CoverBGView.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.06];
            }else{
                cell.CoverBGView.layer.borderWidth = 1;
                cell.CoverBGView.layer.borderColor = HexStringColor(@"#F7F7F7").CGColor;
                cell.CoverBGView.layer.masksToBounds = YES;
                cell.CoverBGView.backgroundColor = HexStringColor(@"#F7F7F7");
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                    cell.CoverBGView.layer.borderColor = HexStringColor(@"#282828").CGColor;
                    cell.CoverBGView.backgroundColor = HexStringColor(@"#282828");
                }
            }
        }
    }
    
    return cell;
}
//设置每行之间的距离
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
    return 20;
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
    return 21;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    return _BookCaseItemSize;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 0, 0, 0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    
    if (indexPath.row == 0) {
        self.IsXZStr = @"MoRen";
        self.DressUPImgV.image = nil;
    }else{
        self.IsXZStr = @"xzl";
        NSDictionary * dic = self.dataMArray[indexPath.row-1];
        self.SelectDic = dic;
        [self.DressUPImgV  loadImageWithUrl:[NSString stringWithFormat:@"%@",dic[@"url"]] placeHolder:nil];
        
    }
    [self.collectionView reloadData];
}

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(18, 170, screenWidth-36, screenHeight - LL_StatusBarAndNavigationBarHeight - LL_TabbarSafeBottomMargin - 170-70) collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.backgroundColor = [UIColor whiteColor];
//        [_collectionView registerNib:[UINib nibWithNibName:NSStringFromClass([DressUpCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([DressUpCollectionViewCell class])];
        [self.collectionView registerClass:[DressUpCollectionViewCell class] forCellWithReuseIdentifier:@"cellId"];
        
        _collectionView.mj_header = [RefreshHeader headerWithRefreshingTarget:self refreshingAction:@selector(loadData)];
        
        _collectionView.dataSource = self;
        _collectionView.delegate = self;
    }
    return _collectionView;
}

- (NSMutableArray *)dataMArray {
    if (!_dataMArray) {
        _dataMArray = [NSMutableArray array];
    }
    return _dataMArray;
}

#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    [UIView animateWithDuration:0.3 animations:^{
        self.bottomView.frame = CGRectMake(0, screenHeight, screenWidth, 308);

    } completion:^(BOOL finished) {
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
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight, screenWidth, 308)];
        _bottomView.backgroundColor = [UIColor whiteColor];
        _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.05].CGColor;
        _bottomView.layer.shadowOffset = CGSizeMake(0,-3);
        _bottomView.layer.shadowRadius = 6;
        _bottomView.layer.shadowOpacity = 1;
        _bottomView.layer.cornerRadius = 12;
        
        UILabel *qxLab = [[UILabel alloc]init];
        qxLab.frame = CGRectMake(0, 14, LL_ScreenWidth, 25);
        qxLab.textColor = HexStringColor(@"#333333");
        qxLab.font = BoldFont(18);
        qxLab.text = Localized(@"兑换挂件", nil);
        qxLab.textAlignment = 1;
        [_bottomView addSubview:qxLab];
        
        UIButton *QXGZBtn = [[UIButton alloc]init];
        QXGZBtn.frame = CGRectMake(LL_ScreenWidth-8-38, 8, 38, 38);
        [QXGZBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close"] forState:UIControlStateNormal];
        [QXGZBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:QXGZBtn];
        
        UIView * TLview = [[UIView alloc]init];
        TLview.frame = CGRectMake(0, 53, LL_ScreenWidth, 1);
        TLview.backgroundColor = HexStringColor(@"#F1F1F1");
        [_bottomView addSubview:TLview];
        
        self.DressNameLab = [[UILabel alloc]init];
        self.DressNameLab.frame = CGRectMake(18, 80, 300, 25);
        self.DressNameLab.textColor = HexStringColor(@"#333333");
        self.DressNameLab.font = BoldFont(18);
        [_bottomView addSubview:self.DressNameLab];
        
        UILabel *gmyfLab = [[UILabel alloc]init];
        gmyfLab.frame = CGRectMake(18, 137, 300, 25);
        gmyfLab.textColor = HexStringColor(@"#333333");
        gmyfLab.font = kFont(18);
        gmyfLab.text = Localized(@"购买月份", nil);
        [_bottomView addSubview:gmyfLab];
        
        UIButton *ADDBtn = [[UIButton alloc]init];
        ADDBtn.frame = CGRectMake(LL_ScreenWidth-14-18-7.5, 135, 29, 29);
        [ADDBtn setImage:[UIImage imageNamed:@"Dress_icon_add"] forState:UIControlStateNormal];
        [ADDBtn addTarget:self action:@selector(ClickAddBtn) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:ADDBtn];
        
        self.DressNumLab = [[UILabel alloc]init];
        self.DressNumLab.frame = CGRectMake(LL_ScreenWidth-56-54, 135, 54, 29);
        self.DressNumLab.textColor = HexStringColor(@"#333333");
        self.DressNumLab.font = kFont(16);
        self.DressNumLab.text = @"1";
        self.DressNumLab.textAlignment = 1;
        self.DressNumLab.layer.borderColor = HexStringColor(@"#F1F1F1").CGColor;
        self.DressNumLab.layer.borderWidth = 1;
        self.DressNumLab.layer.cornerRadius = 4;
        self.DressNumLab.layer.masksToBounds = YES;
        [_bottomView addSubview:self.DressNumLab];
        
        UIButton *DelBtn = [[UIButton alloc]init];
        DelBtn.frame = CGRectMake(LL_ScreenWidth-14-134-7.5, 135, 29, 29);
        [DelBtn setImage:[UIImage imageNamed:@"Dress_icon_del"] forState:UIControlStateNormal];
        [DelBtn addTarget:self action:@selector(ClickDelBtn) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:DelBtn];
        
        self.DressSXLab = [[UILabel alloc]init];
        self.DressSXLab.frame = CGRectMake(18, 188, LL_ScreenWidth-36, 20);
        self.DressSXLab.textColor = HexStringColor(@"#333333");
        self.DressSXLab.font = kFont(14);
        [_bottomView addSubview:self.DressSXLab];
        
        self.MyBlanceLab = [[UILabel alloc]init];
        self.MyBlanceLab.frame = CGRectMake(18, 188, LL_ScreenWidth-36, 20);
        self.MyBlanceLab.textColor = HexStringColor(@"#333333");
        self.MyBlanceLab.font = kFont(14);
        self.MyBlanceLab.textAlignment = 2;
        [_bottomView addSubview:self.MyBlanceLab];
        
        UIButton *CloseBtn = [[UIButton alloc]init];
        CloseBtn.frame = CGRectMake(18, 232, LL_ScreenWidth-36, 42);
        [CloseBtn setTitle:Localized(@"立即购买", nil) forState:UIControlStateNormal];
        [CloseBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        CloseBtn.titleLabel.font = kFont(18);
        CloseBtn.backgroundColor = HexStringColor(@"#FF544C");
        CloseBtn.layer.cornerRadius = 21;
        CloseBtn.layer.masksToBounds = YES;
        [CloseBtn addTarget:self action:@selector(ClickGM) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:CloseBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            _bottomView.backgroundColor = HexStringColor(@"#1F1F1F");
            qxLab.textColor = HexStringColor(@"#FFFFFF");
            [QXGZBtn setImage:[UIImage imageNamed:@"YDZFZChoose_icon_Close_night"] forState:UIControlStateNormal];
            TLview.backgroundColor = HexStringColor(@"#313131");
            self.DressNameLab.textColor = HexStringColor(@"#FFFFFF");
            gmyfLab.textColor = HexStringColor(@"#FFFFFF");
            self.DressNumLab.textColor = HexStringColor(@"#FFFFFF");
            self.DressNumLab.layer.borderColor = HexStringColor(@"#FFFFFF").CGColor;
            self.DressSXLab.textColor = HexStringColor(@"#FFFFFF");
            self.MyBlanceLab.textColor = HexStringColor(@"#FFFFFF");
        }
    }
    return _bottomView;
}

- (void)ClickAddBtn{
    self.DressNumLab.text = [NSString stringWithFormat:@"%d",[self.DressNumLab.text intValue]+1];
    
    NSString * SXStr = [NSString stringWithFormat:@"%@: %d%@",Localized(@"所需", nil),[self.SelectDic[@"price"] intValue]*[self.DressNumLab.text intValue],Localized(@"rechargeXingKongBiTitle", nil)];
    NSMutableAttributedString *SXAtt = [[NSMutableAttributedString alloc]initWithString:SXStr];
    [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,SXStr.length-6)];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FFFFFF") range:NSMakeRange(SXStr.length-3,3)];
    }else{
        [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#333333") range:NSMakeRange(SXStr.length-3,3)];
    }
    self.DressSXLab.attributedText = SXAtt;
}

- (void)ClickDelBtn{
    if ([self.DressNumLab.text intValue] == 1) {
        
    }else{
        self.DressNumLab.text = [NSString stringWithFormat:@"%d",[self.DressNumLab.text intValue]-1];
        NSString * SXStr = [NSString stringWithFormat:@"%@: %d%@",Localized(@"所需", nil),[self.SelectDic[@"price"] intValue]*[self.DressNumLab.text intValue],Localized(@"rechargeXingKongBiTitle", nil)];
        NSMutableAttributedString *SXAtt = [[NSMutableAttributedString alloc]initWithString:SXStr];
        [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(3,SXStr.length-6)];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FFFFFF") range:NSMakeRange(SXStr.length-3,3)];
        }else{
            [SXAtt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#333333") range:NSMakeRange(SXStr.length-3,3)];
        }
        self.DressSXLab.attributedText = SXAtt;
    }
}

- (void)ClickGM{
    [self maskBtnDidClick];
    
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools HeaddressExchangeWithParams:@{@"hid":[NSString stringWithFormat:@"%@",self.SelectDic[@"hid"]],@"month":self.DressNumLab.text} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
       
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:self.view];
            [self loadData];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
}

- (void)ClickHTX{
    UIAlertController *alertVc = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    UIAlertAction *takePhotoAction = [UIAlertAction actionWithTitle:Localized(@"选择原图片",nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self pushTZImagePickerController:@"YuanTu"];
    }];
    [alertVc addAction:takePhotoAction];
    UIAlertAction *imagePickerAction = [UIAlertAction actionWithTitle:Localized(@"选择可裁剪图片",nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [self pushTZImagePickerController:@"CaiJian"];
    }];
    [alertVc addAction:imagePickerAction];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel",nil) style:UIAlertActionStyleCancel handler:nil];
    [alertVc addAction:cancelAction];
    if (IS_PAD) {
        if ([alertVc respondsToSelector:@selector(popoverPresentationController)]) {
            alertVc.popoverPresentationController.sourceView = self.view; //必须加
            alertVc.popoverPresentationController.sourceRect = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight);//可选，我这里加这句代码是为了调整到合适的位置
        }
    }
    [self presentViewController:alertVc animated:YES completion:nil];
}

#pragma mark - TZImagePickerController
- (void)pushTZImagePickerController:(NSString *)Str{
    TZImagePickerController *imagePickerVc = [[TZImagePickerController alloc] initWithMaxImagesCount:1 columnNumber:4 delegate:self pushPhotoPickerVc:YES];
    imagePickerVc.isSelectOriginalPhoto = YES;
    imagePickerVc.allowTakePicture = YES; // 在内部显示拍照按钮
    imagePickerVc.allowTakeVideo = NO;   // 在内部显示拍视频按
    imagePickerVc.videoMaximumDuration = 10; // 视频最大拍摄时间
    [imagePickerVc setUiImagePickerControllerSettingBlock:^(UIImagePickerController *imagePickerController) {
        imagePickerController.videoQuality = UIImagePickerControllerQualityTypeHigh;
    }];
    imagePickerVc.iconThemeColor = [UIColor colorWithRed:31 / 255.0 green:185 / 255.0 blue:34 / 255.0 alpha:1.0];
    imagePickerVc.showPhotoCannotSelectLayer = YES;
    imagePickerVc.cannotSelectLayerColor = [[UIColor whiteColor] colorWithAlphaComponent:0.8];
    // 3. 设置是否可以选择视频/图片/原图
    imagePickerVc.allowPickingVideo = NO;
    imagePickerVc.allowPickingImage = YES;
    imagePickerVc.allowPickingOriginalPhoto = YES;
    imagePickerVc.allowPickingGif = YES;
    imagePickerVc.allowPickingMultipleVideo = NO; // 是否可以多选视频
    // 4. 照片排列按修改时间升序
    imagePickerVc.sortAscendingByModificationDate = YES;
    /// 5. Single selection mode, valid when maxImagesCount = 1
    /// 5. 单选模式,maxImagesCount为1时才生效
    imagePickerVc.showSelectBtn = NO;
    if ([Str isEqual:@"YuanTu"]) {
        imagePickerVc.allowCrop = NO;
        imagePickerVc.needCircleCrop = NO;
        imagePickerVc.scaleAspectFillCrop = NO;
    }else{
        imagePickerVc.allowCrop = YES;
        imagePickerVc.needCircleCrop = NO;
        imagePickerVc.scaleAspectFillCrop = NO;
    }
    // imagePickerVc.isStatusBarDefault = NO;
    imagePickerVc.statusBarStyle = UIStatusBarStyleLightContent;
    // 设置是否显示图片序号
    imagePickerVc.showSelectedIndex = NO;
    // 设置拍照时是否需要定位，仅对选择器内部拍照有效，外部拍照的，请拷贝demo时手动把pushImagePickerController里定位方法的调用删掉
     imagePickerVc.allowCameraLocation = NO;
    // 自定义gif播放方案
    [[TZImagePickerConfig sharedInstance] setGifImagePlayBlock:^(TZPhotoPreviewView *view, UIImageView *imageView, NSData *gifData, NSDictionary *info) {
        FLAnimatedImage *animatedImage = [FLAnimatedImage animatedImageWithGIFData:gifData];
        FLAnimatedImageView *animatedImageView;
        for (UIView *subview in imageView.subviews) {
            if ([subview isKindOfClass:[FLAnimatedImageView class]]) {
                animatedImageView = (FLAnimatedImageView *)subview;
                animatedImageView.frame = imageView.bounds;
                animatedImageView.animatedImage = nil;
            }
        }
        if (!animatedImageView) {
            animatedImageView = [[FLAnimatedImageView alloc] initWithFrame:imageView.bounds];
            animatedImageView.runLoopMode = NSDefaultRunLoopMode;
            [imageView addSubview:animatedImageView];
        }
        animatedImageView.animatedImage = animatedImage;
    }];
    
    // 设置首选语言 / Set preferred language
     imagePickerVc.preferredLanguage = @"zh-Hans";
    
    // You can get the photos by block, the same as by delegate.
    // 你可以通过block或者代理，来得到用户选择的照片.
    [imagePickerVc setDidFinishPickingPhotosHandle:^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isSelectOriginalPhoto) {
        NSLog(@"pushVideoController选择视频返回");
    }];
    imagePickerVc.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:imagePickerVc animated:YES completion:nil];
}
#pragma mark - UIImagePickerController
- (void)takePhoto {
    AVAuthorizationStatus authStatus = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (authStatus == AVAuthorizationStatusRestricted || authStatus == AVAuthorizationStatusDenied) {
        // 无相机权限 做一个友好的提示
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"userCenterWFSYXJTitle",nil) message:Localized(@"userCenterYXSYXJTitle",nil) preferredStyle:UIAlertControllerStyleAlert];
        [alertController addAction:[UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel",nil) style:UIAlertActionStyleCancel handler:nil]];
        [alertController addAction:[UIAlertAction actionWithTitle:Localized(@"settingsTitle",nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:^(BOOL success) {
            }];
        }]];
        [self presentViewController:alertController animated:YES completion:nil];
    } else if (authStatus == AVAuthorizationStatusNotDetermined) {
        // fix issue 466, 防止用户首次拍照拒绝授权时相机页黑屏
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if (granted) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [self takePhoto];
                });
            }
        }];
        // 拍照之前还需要检查相册权限
    } else if ([PHPhotoLibrary authorizationStatus] == 2) { // 已被拒绝，没有相册权限，将无法保存拍的照片
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"userCenterWFSYXJTitle",nil) message:Localized(@"userCenterYXSYXJTitle",nil) preferredStyle:UIAlertControllerStyleAlert];
        [alertController addAction:[UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel",nil) style:UIAlertActionStyleCancel handler:nil]];
        [alertController addAction:[UIAlertAction actionWithTitle:Localized(@"settingsTitle",nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:^(BOOL success) {
            }];
        }]];
        [self presentViewController:alertController animated:YES completion:nil];
    } else if ([PHPhotoLibrary authorizationStatus] == 0) { // 未请求过相册权限
        [[TZImageManager manager] requestAuthorizationWithCompletion:^{
            [self takePhoto];
        }];
    } else {
        [self pushImagePickerController];
    }
}

// 调用相机
- (void)pushImagePickerController {
    // 提前定位
    __weak typeof(self) weakSelf = self;
    [[TZLocationManager manager] startLocationWithSuccessBlock:^(NSArray<CLLocation *> *locations) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        strongSelf.location = [locations firstObject];
    } failureBlock:^(NSError *error) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        strongSelf.location = nil;
    }];
    
    UIImagePickerControllerSourceType sourceType = UIImagePickerControllerSourceTypeCamera;
    if ([UIImagePickerController isSourceTypeAvailable: UIImagePickerControllerSourceTypeCamera]) {
        self.imagePickerVc.sourceType = sourceType;
        NSMutableArray *mediaTypes = [NSMutableArray array];
        [mediaTypes addObject:(NSString *)kUTTypeMovie];
        [mediaTypes addObject:(NSString *)kUTTypeImage];
        if (mediaTypes.count) {
            _imagePickerVc.mediaTypes = mediaTypes;
        }
        [self presentViewController:_imagePickerVc animated:YES completion:nil];
    } else {
        NSLog(@"模拟器中无法打开照相机,请在真机中使用");
    }
}

- (void)imagePickerController:(UIImagePickerController*)picker didFinishPickingMediaWithInfo:(NSDictionary *)info {
    [picker dismissViewControllerAnimated:YES completion:nil];
    NSString *type = [info objectForKey:UIImagePickerControllerMediaType];
    NSLog(@"拍照返回");
    TZImagePickerController *tzImagePickerVc = [[TZImagePickerController alloc] initWithMaxImagesCount:1 delegate:self];
    tzImagePickerVc.sortAscendingByModificationDate = YES;
    [tzImagePickerVc showProgressHUD];
    if ([type isEqualToString:@"public.image"]) {
        UIImage *image = [info objectForKey:UIImagePickerControllerOriginalImage];
        NSDictionary *meta = [info objectForKey:UIImagePickerControllerMediaMetadata];
        // save photo and get asset / 保存图片，获取到asset
        [[TZImageManager manager] savePhotoWithImage:image meta:meta location:self.location completion:^(PHAsset *asset, NSError *error){
            [tzImagePickerVc hideProgressHUD];
            if (error) {
                NSLog(@"图片保存失败 %@",error);
            } else {
                TZAssetModel *assetModel = [[TZImageManager manager] createModelWithAsset:asset];
                TZImagePickerController *imagePicker = [[TZImagePickerController alloc] initCropTypeWithAsset:assetModel.asset photo:image completion:^(UIImage *cropImage, id asset) {
                    [self refreshCollectionViewWithAddedAsset:asset image:cropImage];
                }];
                imagePicker.allowPickingImage = NO;
                imagePicker.needCircleCrop = NO;
                imagePicker.circleCropRadius = 100;
                [self presentViewController:imagePicker animated:YES completion:nil];
            }
        }];
    } else if ([type isEqualToString:@"public.movie"]) {
        NSURL *videoUrl = [info objectForKey:UIImagePickerControllerMediaURL];
        if (videoUrl) {
            [[TZImageManager manager] saveVideoWithUrl:videoUrl location:self.location completion:^(PHAsset *asset, NSError *error) {
                [tzImagePickerVc hideProgressHUD];
                if (!error) {
                    TZAssetModel *assetModel = [[TZImageManager manager] createModelWithAsset:asset];
                    [[TZImageManager manager] getPhotoWithAsset:assetModel.asset completion:^(UIImage *photo, NSDictionary *info, BOOL isDegraded) {
                        if (!isDegraded && photo) {
                            [self refreshCollectionViewWithAddedAsset:assetModel.asset image:photo];
                        }
                    }];
                }
            }];
        }
    }
}

- (void)refreshCollectionViewWithAddedAsset:(PHAsset *)asset image:(UIImage *)image {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:image forKey:@"image"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools uploadAvatarWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"avatarUpdateSuccessTitle", nil) toView:self.view];
            NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
            if (userJsonStr.length > 0) {
                UserModel *userModel = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
                userModel.avatar = [NSString stringWithFormat:@"%@",resDic[@"url"]];
                [UserDefaults setObject:userModel.mj_JSONString forKey:kUserInfoKey];
                [UserDefaults synchronize];
            }
            [self.UserHeadImgV  loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
            [self.collectionView reloadData];
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    if ([picker isKindOfClass:[UIImagePickerController class]]) {
        [picker dismissViewControllerAnimated:YES completion:nil];
    }
}

#pragma mark - TZImagePickerControllerDelegate
/// User click cancel button
/// 用户点击了取消
- (void)tz_imagePickerControllerDidCancel:(TZImagePickerController *)picker {
    // NSLog(@"cancel");
}

// 这个照片选择器会自己dismiss，当选择器dismiss的时候，会执行下面的代理方法
// 你也可以设置autoDismiss属性为NO，选择器就不会自己dismis了
// 如果isSelectOriginalPhoto为YES，表明用户选择了原图
// 你可以通过一个asset获得原图，通过这个方法：[[TZImageManager manager] getOriginalPhotoWithAsset:completion:]
// photos数组里的UIImage对象，默认是828像素宽，你可以通过设置photoWidth属性的值来改变它
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:photos[0] forKey:@"image"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools uploadAvatarWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"avatarUpdateSuccessTitle", nil) toView:self.view];
            NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
            if (userJsonStr.length > 0) {
                UserModel *userModel = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
                userModel.avatar = [NSString stringWithFormat:@"%@",resDic[@"url"]];
                [UserDefaults setObject:userModel.mj_JSONString forKey:kUserInfoKey];
                [UserDefaults synchronize];
            }
            [self.UserHeadImgV  loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
            [self.collectionView reloadData];
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

// 如果用户选择了一个gif图片且allowPickingMultipleVideo是NO，下面的代理方法会被执行
// 如果allowPickingMultipleVideo是YES，将会调用imagePickerController:didFinishPickingPhotos:sourceAssets:isSelectOriginalPhoto:
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingGifImage:(UIImage *)animatedImage sourceAssets:(PHAsset *)asset {
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:animatedImage forKey:@"image"];
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools uploadAvatarWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"avatarUpdateSuccessTitle", nil) toView:self.view];
            NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
            if (userJsonStr.length > 0) {
                UserModel *userModel = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
                userModel.avatar = [NSString stringWithFormat:@"%@",resDic[@"url"]];
                [UserDefaults setObject:userModel.mj_JSONString forKey:kUserInfoKey];
                [UserDefaults synchronize];
            }
            [self.UserHeadImgV  loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
            [self.collectionView reloadData];
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

// 决定相册显示与否
- (BOOL)isAlbumCanSelect:(NSString *)albumName result:(PHFetchResult *)result {
    return YES;
}

// Decide asset show or not't
// 决定asset显示与否
- (BOOL)isAssetCanBeDisplayed:(PHAsset *)asset {
    return YES;
}


/// 打印图片名字
- (void)printAssetsName:(NSArray *)assets {
    NSString *fileName;
    for (PHAsset *asset in assets) {
        fileName = [asset valueForKey:@"filename"];
        // NSLog(@"图片名字:%@",fileName);
    }
}

- (UIImagePickerController *)imagePickerVc {
    if (_imagePickerVc == nil) {
        _imagePickerVc = [[UIImagePickerController alloc] init];
        _imagePickerVc.delegate = self;
        // set appearance / 改变相册选择页的导航栏外观
        _imagePickerVc.navigationBar.barTintColor = self.navigationController.navigationBar.barTintColor;
        _imagePickerVc.navigationBar.tintColor = self.navigationController.navigationBar.tintColor;
        UIBarButtonItem *tzBarItem, *BarItem;
        tzBarItem = [UIBarButtonItem appearanceWhenContainedInInstancesOfClasses:@[[TZImagePickerController class]]];
        BarItem = [UIBarButtonItem appearanceWhenContainedInInstancesOfClasses:@[[UIImagePickerController class]]];
        NSDictionary *titleTextAttributes = [tzBarItem titleTextAttributesForState:UIControlStateNormal];
        [BarItem setTitleTextAttributes:titleTextAttributes forState:UIControlStateNormal];
    }
    return _imagePickerVc;
}
@end
