//
//  NoLoginRechargeViewController.m
//  DLXK
//
//  Created by dlxk on 2021/12/14.
//

#import "NoLoginRechargeViewController.h"

#import "RechargeCollectionViewCell.h"

#import "UserProtocolViewController.h"

#import <StoreKit/StoreKit.h>

@interface NoLoginRechargeViewController ()<UICollectionViewDataSource,UICollectionViewDelegate,UICollectionViewDelegateFlowLayout,SKPaymentTransactionObserver,SKProductsRequestDelegate>

@property (nonatomic,strong) NSMutableDictionary * DataMutDic;

@property (nonatomic,strong) UICollectionView * mainCollectionView;
@property (nonatomic,assign) NSInteger mainCollectionPage;
@property (nonatomic,strong) NSMutableArray * Goodslistarr;
@property (nonatomic, assign) CGSize itemSize;
@property (nonatomic, assign) CGSize itemHSize;
@property (nonatomic, assign) NSInteger selectedIndex;

@property (nonatomic,strong) UILabel * MyBlanceLab;

@property (nonatomic,strong) UILabel * YHJLab;

@property (nonatomic,strong) UIButton * LeftSelectBtn;
@property (nonatomic,strong) UIButton * XieYiBtn;

@property (nonatomic,strong) UIButton * rechargeBtn;

@property (nonatomic,copy) NSString * productId;

@end

@implementation NoLoginRechargeViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = HexStringColor(@"#FFFFFF");
    self.navigationItem.title = Localized(@"MyChongZhiTitle", nil);
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.DataMutDic = [[NSMutableDictionary alloc]init];
    self.Goodslistarr = [[NSMutableArray alloc]init];
    
    
    NSArray *transactions = [SKPaymentQueue defaultQueue].transactions;
    NSLog(@"未完成的交易数量为%lu",(unsigned long)transactions.count);
    if (transactions.count > 0) {
        // 检测是否有未完成的交易
        SKPaymentTransaction *transaction = [transactions firstObject];
        if (transaction.transactionState == SKPaymentTransactionStatePurchased) {//交易完成
            NSString *receiptString = nil;
            NSURL *rereceiptURL = [[NSBundle mainBundle] appStoreReceiptURL];
            if ([[NSFileManager defaultManager] fileExistsAtPath:[rereceiptURL path]]) {
                NSData *receiptData = [NSData dataWithContentsOfURL:rereceiptURL];
                receiptString = [receiptData base64EncodedStringWithOptions:0];
            }
            if (receiptString) {
                NSLog(@"OldLastReceipt:  %@",receiptString);
                [HttpTools POSTiOSpayVerifyNewWithParams:@{@"receipt_data":receiptString} success:^(id  _Nonnull json) {
                    NSDictionary * DataDic = json;
                    if ([DataDic[@"st"] intValue] == 200) {
                        [[SKPaymentQueue defaultQueue] finishTransaction:transaction];
                    }
                } failure:^(NSError * _Nonnull error) {
                }];
            }
            return;
        }
    }

    
    [self buildUI];
    [self loadData];
    // Do any additional setup after loading the view.
}

- (void)buildUI{
    UIView * BoView  = [[UIView alloc]init];
    BoView.frame = CGRectMake(0, LL_ScreenHeight-173-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, 273);
    BoView.backgroundColor = HexStringColor(@"#FFFFFF");
    BoView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
    BoView.layer.shadowOffset = CGSizeMake(0,-3);
    BoView.layer.shadowRadius = 8;
    BoView.layer.shadowOpacity = 1;
    BoView.layer.cornerRadius = 15;
    [self.view addSubview:BoView];
    
    _rechargeBtn = [[UIButton alloc]init];
    _rechargeBtn.frame = CGRectMake(36, 48, LL_ScreenWidth-72, 47);
    _rechargeBtn.titleLabel.font = BoldFont(18);
    _rechargeBtn.layer.cornerRadius = 23.5;
    _rechargeBtn.layer.masksToBounds = YES;
    [_rechargeBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    [_rechargeBtn setTitle:Localized(@"PaySureCZTitle", nil) forState:UIControlStateNormal];
    [_rechargeBtn addTarget:self action:@selector(ClickSureBtn:) forControlEvents:UIControlEventTouchUpInside];
    [BoView addSubview:_rechargeBtn];
    [_rechargeBtn setBackgroundImage:[UIColorFromRGB(0xCCCCCC) createImage] forState:UIControlStateNormal];
    [_rechargeBtn setEnabled:NO];
    
    _LeftSelectBtn = [[UIButton alloc]init];
    [_LeftSelectBtn setImage:[UIImage imageNamed:@"CZ_checkbox"] forState:UIControlStateNormal];
    [_LeftSelectBtn setImage:[UIImage imageNamed:@"CZ_checkboxselected"] forState:UIControlStateSelected];
    _LeftSelectBtn.frame = CGRectMake(LL_ScreenWidth/2.0-92, 109, 28, 28);
    [_LeftSelectBtn addTarget:self action:@selector(agreeBtnClick:) forControlEvents:UIControlEventTouchUpInside];
    [BoView addSubview:_LeftSelectBtn];
    
    _XieYiBtn = [[UIButton alloc]init];
    _XieYiBtn.frame = CGRectMake(LL_ScreenWidth/2.0-92+28, 109, 200, 28);
    _XieYiBtn.titleLabel.font = kFont(12);
    [_XieYiBtn setTitleColor:HexStringColor(@"#212121") forState:UIControlStateNormal];
    self.XieYiBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:Localized(@"PayXieYiTitle", nil)];
    [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(5,Localized(@"PayXieYiTitle", nil).length-5)];
    [_XieYiBtn setAttributedTitle:Availatt forState:UIControlStateNormal];
    [_XieYiBtn addTarget:self action:@selector(XieBtn) forControlEvents:UIControlEventTouchUpInside];
    [BoView addSubview:_XieYiBtn];
    
    CGFloat itemW = floor((screenWidth - 20 - 21 * 2) / 2.0);
    _itemSize = CGSizeMake(itemW, 98);
    _itemHSize = CGSizeMake(itemW, 110);
    
    //1.初始化layout
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    //该方法也可以设置itemSize
    layout.itemSize =CGSizeMake(itemW, 98);
    
    //2.初始化collectionView
    self.mainCollectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_TabbarSafeBottomMargin-50) collectionViewLayout:layout];
//    self.mainCollectionView.scrollEnabled = NO;
    [self.view addSubview:self.mainCollectionView];

    [self.mainCollectionView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view);
        make.top.equalTo(self.view).offset(0);
        make.width.equalTo(LL_ScreenWidth);
        make.height.equalTo(LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-173-0-20);
    }];
    self.mainCollectionView.backgroundColor = HexStringColor(@"#FFFFFF");
    //3.注册collectionViewCell
    //注意，此处的ReuseIdentifier 必须和 cellForItemAtIndexPath 方法中 一致 均为 cellId
    [self.mainCollectionView registerNib:[UINib nibWithNibName:NSStringFromClass([RechargeCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([RechargeCollectionViewCell class])];
    
    //注册headerView  此处的ReuseIdentifier 必须和 cellForItemAtIndexPath 方法中 一致  均为reusableView
    [self.mainCollectionView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"reusableView"];
    self.mainCollectionView.delegate = self;
    self.mainCollectionView.dataSource = self;
    
    self.mainCollectionView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        [self loadData];
    }];

    _selectedIndex = 0;
    [self agreeBtnClick:self.LeftSelectBtn];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {

        BoView.backgroundColor = [UIColor colorWithRed:31/255.0 green:31/255.0 blue:31/255.0 alpha:1.0];
        BoView.layer.shadowColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.1400].CGColor;
        [_XieYiBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
        self.mainCollectionView.backgroundColor = HexStringColor(@"#1F1F1F");
        
        [_LeftSelectBtn setImage:[UIImage imageNamed:@"Listen_icon_CellDowloadxz_Dark"] forState:UIControlStateNormal];
        [_LeftSelectBtn setImage:[UIImage imageNamed:@"Listen_icon_CellDowloadxz_pre_Dark"] forState:UIControlStateSelected];
    }
}

- (void)loadData {
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools POSTiOSpayMulitlistWithParams:@{} success:^(id  _Nonnull json) {
        !self.mainCollectionView.mj_header.isRefreshing?:[self.mainCollectionView.mj_header endRefreshing];
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * DataDic = json;
        if ([DataDic[@"st"] intValue] == 200) {
            self.DataMutDic = [[NSMutableDictionary alloc]initWithDictionary:DataDic];
            
            NSArray * Dataarr = DataDic[@"data"][@"0"];
            self.Goodslistarr = [[NSMutableArray alloc]initWithArray:Dataarr];
            
            [self.mainCollectionView reloadData];
            
        }else{
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",DataDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        !self.mainCollectionView.mj_header.isRefreshing?:[self.mainCollectionView.mj_header endRefreshing];
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

#pragma mark collectionView代理方法
//返回section个数
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}

//每个section的item个数
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.Goodslistarr.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    RechargeCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([RechargeCollectionViewCell class]) forIndexPath:indexPath];
    cell.CellDic = self.Goodslistarr[indexPath.row];
    cell.cellSelected = (_selectedIndex == indexPath.row);
    
    return cell;
}

//设置每个item的尺寸
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary * dic = self.Goodslistarr[indexPath.row];
    if ([dic[@"bonus"] intValue] > 0) {
        return _itemHSize;
    }else{
        return _itemSize;
    }
    
}

//footer的size
//- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section
//{
//    return CGSizeMake(10, 10);
//}

//header的size
- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section
{
    return CGSizeMake(LL_ScreenWidth, 0);
    
}

//设置每个item的UIEdgeInsets 该方法是设置内容上左下右内边距
- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section
{
    return UIEdgeInsetsMake(22, 20, 20, 20);
}

//设置每个item水平间距
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section
{
    return 20;
}


//设置每个item垂直间距
- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section
{
    return 20;
}


//通过设置SupplementaryViewOfKind 来设置头部或者底部的view，其中 ReuseIdentifier 的值必须和 注册是填写的一致
- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath
{
    UICollectionReusableView *headerView = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"reusableView" forIndexPath:indexPath];
    headerView.backgroundColor =[UIColor whiteColor];
    
    for (UIView *view in headerView.subviews) {
        [view removeFromSuperview];
    }
    return headerView;
}

//点击item方法
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    _selectedIndex = indexPath.row;
    [self.mainCollectionView reloadData];
    NSDictionary * dic = self.Goodslistarr[indexPath.row];
    self.productId =[NSString stringWithFormat:@"%@",dic[@"id"]];

}

- (void)ClickSureBtn:(UIButton *)sender{
    if (self.Goodslistarr.count>_selectedIndex) {
        [MBProgressHUD an_showIndicatorAndMessage:@"正在购买" andtoView:self.view infinite:YES];
        NSDictionary * dic = self.Goodslistarr[_selectedIndex];
        self.productId =[NSString stringWithFormat:@"%@",dic[@"id"]];
        [self IAP];
    }
    
}

- (void)agreeBtnClick:(UIButton *)sender{
    [sender setSelected:!sender.isSelected];
    
    if (sender.selected) {
        [_rechargeBtn setEnabled:YES];
        [_rechargeBtn setBackgroundImage:[UIColorFromRGB(0xFF6464) createImage] forState:UIControlStateNormal];
//        [_rechargeBtn setBackgroundImage:[UIImage imageWithGradientColors:@[UIColorFromRGB(0xFF9393),UIColorFromRGB(0xFF5C5C)] gradientType:GradientTypeTopToBottom imgSize:CGSizeMake(screenWidth - 120, 40)] forState:UIControlStateNormal];
    }else{
        [_rechargeBtn setBackgroundImage:[UIColorFromRGB(0xCCCCCC) createImage] forState:UIControlStateNormal];
        [_rechargeBtn setEnabled:NO];
    }

}

- (void)XieBtn{
    UserProtocolViewController *protocolVc = [[UserProtocolViewController alloc] init];
    protocolVc.url = [NSString stringWithFormat:@"%@/payagreement", NSLocalizedStringForKey(@"requestDomain", nil)];
    protocolVc.navigationItem.title = NSLocalizedStringForKey(@"rechargeUserProtocolTitle", nil);
    [self.navigationController pushViewController:protocolVc animated:YES];
}

- (NSMutableArray *)Goodslistarr {
    if (!_Goodslistarr) {
        _Goodslistarr = [NSMutableArray array];
    }
    return _Goodslistarr;
}

-(void)IAP{
    //添加一个交易队列观察者
    [[SKPaymentQueue defaultQueue] removeTransactionObserver:self];
    [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
    if ([SKPaymentQueue canMakePayments]) {
        [self requestProductData:self.productId];
    }else{
        NSLog(@"不允许程序内付费");
        [MBProgressHUD an_showMessage:@"您的手机没有打开程序内付费购买" toView:self.view];
    }
}

// 去苹果服务器请求产品信息
- (void)requestProductData:(NSString *)productId {

//    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    
    NSArray *productArr = [[NSArray alloc]initWithObjects:productId, nil];
    
    NSSet *productSet = [NSSet setWithArray:productArr];
    
    SKProductsRequest *request = [[SKProductsRequest alloc]initWithProductIdentifiers:productSet];
    
    request.delegate = self;
    [request start];
    
}

// 收到产品返回信息
- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response {
    NSArray *productArr = response.products;
    
    if ([productArr count] == 0) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSLog(@"没有该商品");
        return;
    }
    NSLog(@"productId = %@",response.invalidProductIdentifiers);
    NSLog(@"产品付费数量 = %zd",productArr.count);
    NSLog(@"%@",productArr);
    
    SKProduct *requestProduct = nil;
    
    for (SKProduct *pro in productArr) {
        NSLog(@"description:%@",[pro description]);
        NSLog(@"localizedTitle:%@",[pro localizedTitle]);
        NSLog(@"localizedDescription:%@",[pro localizedDescription]);
        NSLog(@"price:%@",[pro price]);
        NSLog(@"priceLocale:%@",[pro priceLocale]);
        NSLocale * Nowlo = [pro priceLocale];
        if (@available(iOS 10.0, *)) {
            NSLog(@"localeIdentifier:%@",Nowlo.localeIdentifier);
            NSLog(@"localizedStringForLocaleIdentifier:%@",[Nowlo localizedStringForLocaleIdentifier:Nowlo.localeIdentifier]);
            NSLog(@"countryCode:%@",Nowlo.countryCode);
            NSLog(@"localizedStringForCountryCode:%@",[Nowlo localizedStringForCountryCode:Nowlo.countryCode]);
            NSLog(@"currencySymbol:%@",Nowlo.currencySymbol);
            NSLog(@"currencyCode:%@",Nowlo.currencyCode);
            NSLog(@"localizedStringForCurrencyCode:%@",[Nowlo localizedStringForCurrencyCode:Nowlo.currencyCode]);
        } else {

        }
        NSLog(@"productIdentifier:%@",[pro productIdentifier]);
        if ([pro.productIdentifier isEqualToString:self.productId]) {
            requestProduct = pro;
        }
    }
    
    SKPayment *payment = [SKPayment paymentWithProduct:requestProduct];
    [[SKPaymentQueue defaultQueue] removeTransactionObserver:self];
    [[SKPaymentQueue defaultQueue] addTransactionObserver:self];
    [[SKPaymentQueue defaultQueue] addPayment:payment];
}

-(void)requestDidFinish:(SKRequest *)request{
    
}

-(void)request:(SKRequest *)request didFailWithError:(NSError *)error{
    NSLog(@"requestdidFailWithError:%@",error);
}

-(void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)transactions{
    NSLog(@"交易状态监听transactions: %@",transactions);
    
    for (SKPaymentTransaction *tran in transactions) {
        NSLog(@"交易订单号transactions.transactionIdentifier: %@",tran.transactionIdentifier);
        switch (tran.transactionState) {
            case SKPaymentTransactionStatePurchased: //交易完成
                // 发送到苹果服务器验证凭证
                [self verifyPurchaseWithPaymentTrasactionWithSKPaymentTransaction:tran];
                
                break;
            case SKPaymentTransactionStatePurchasing: //连接appStore 商品添加进列表
                
                break;
            case SKPaymentTransactionStateRestored: //购买过 从用户的购买历史中恢复交易。客户应完成交易
                // 发送到苹果服务器验证凭证
                [self verifyPurchaseWithPaymentTrasactionWithSKPaymentTransaction:tran];

                break;
            case SKPaymentTransactionStateFailed: //交易失败
                NSLog(@"%@",tran.error);
                if (tran.error.code == SKErrorPaymentCancelled) {
                    NSLog(@"用户取消了购买请求");
                } else if (tran.error.code == SKErrorCloudServiceNetworkConnectionFailed) {
                    NSLog(@"设备无法链接到网络");
                }else {
                    NSLog(@"交易失败！！！");
                }
                [MBProgressHUD an_hideHudForView:self.view];
                [[SKPaymentQueue defaultQueue]finishTransaction:tran];
                [self.mainCollectionView reloadData];
                break;
            case SKPaymentTransactionStateDeferred://事务在队列中，但其最终状态是等待外部操作。
                NSLog(@"SKPaymentTransactionStateDeferred 事务在队列中等待外部操作");
                break;
            default:
                break;
        }
    }
}

-(void)dealloc{
    [[SKPaymentQueue defaultQueue]removeTransactionObserver:self];
}

//发送网络POST请求，对购买凭据进行验证
//测试验证地址:https://sandbox.itunes.apple.com/verifyReceipt
//正式验证地址:https://buy.itunes.apple.com/verifyReceipt
//也可以选择发送到自己服务器，服务器去验证 推荐发送到自己服务器
-(void)verifyPurchaseWithPaymentTrasactionWithSKPaymentTransaction:(SKPaymentTransaction*)tran{
//    tran.transactionIdentifier 这个就是订单号
//    // 验证凭据，获取到苹果返回的交易凭据
//    // appStoreReceiptURL iOS7.0增加的，购买交易完成后，会将凭据存放在该地址
//    NSURL *receiptURL = [[NSBundle mainBundle] appStoreReceiptURL];
//    // 从沙盒中获取到购买凭据
//    NSData *receiptData = [NSData dataWithContentsOfURL:receiptURL];
//    NSString *receipt_data = [receiptData base64EncodedStringWithOptions:0];
    
    // 从沙盒中获取到购买凭据并传给后台
    NSString *receiptString = nil;
    NSURL *rereceiptURL = [[NSBundle mainBundle] appStoreReceiptURL];
    if ([[NSFileManager defaultManager] fileExistsAtPath:[rereceiptURL path]]) {
        NSData *receiptData = [NSData dataWithContentsOfURL:rereceiptURL];
        receiptString = [receiptData base64EncodedStringWithOptions:0];
    }
    if (receiptString) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools POSTiOSpayVerifyNewWithParams:@{@"receipt_data":receiptString} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * DataDic = json;
            if ([DataDic[@"st"] intValue] == 200) {
                [[SKPaymentQueue defaultQueue] finishTransaction:tran];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"验证订单失败，重新进入充值页面即可进行重新验单", nil) toView:nil];
        }];
    }
    
    [MBProgressHUD an_hideHudForView:self.view];
    NSArray * Dataarr = self.DataMutDic[@"data"][@"0"];
    self.Goodslistarr = [[NSMutableArray alloc]initWithArray:Dataarr];
    [self.mainCollectionView reloadData];
}



@end
