//
//  NewMessageDetailViewController.m
//  DLXK
//
//  Created by dlxk on 2021/11/10.
//

#import "NewMessageDetailViewController.h"

#import "MessageDetailTableViewCell.h"
#import "MessageDetailBookTableViewCell.h"
#import "MessageDetailPicTableViewCell.h"
#import "MessageDetailVoiceTableViewCell.h"
#import "RecallAndDeleteTableViewCell.h"

#import "MessageDetailMoreViewController.h"

#import "DynamicChooseBookViewController.h"

#import "LookPicOrVideoViewController.h"

#import "WebSocketManager.h"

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
#import "UIImage+GIF.h"
#import "UIImageView+Extension.h"

#import "ChatToolBarAudioButton.h"
#import "DPAudioPlayer.h"
#import "AudioModel.h"

#import "VLPhotoView.h"
#import "JCVideoRecordView.h"

#import <IQKeyboardManager/IQKeyboardManager.h>

@interface NewMessageDetailViewController ()<UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate,UIImagePickerControllerDelegate,UINavigationControllerDelegate,TZImagePickerControllerDelegate,DPChatToolBarAudioDelegate,MessageDetailTableViewCellDelegate>

@property (nonatomic, strong) UIImageView *TableBgImgView;

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;

@property (nonatomic, copy) NSDictionary *MessDic;
@property (nonatomic, copy) NSString *messurl;

@property (nonatomic, strong) UIView *bottomView;

@property (nonatomic, strong) UIButton *VoiceButton;
@property (nonatomic, strong) UIView *TexBgview;
@property (nonatomic, strong) UITextField *NametextF;
@property (nonatomic, strong) UIButton *composeButton;

@property (nonatomic, strong) UIView *YuYingBgview;

@property (nonatomic, strong) UIView *BoToolBarView;

@property (strong, nonatomic) CLLocation *location;
@property (nonatomic, strong) UIImagePickerController *imagePickerVc;

@property (nonatomic, strong) JCVideoRecordView *recordView;

@property (nonatomic, strong) UIView *LuYinView;
@property (nonatomic, strong) UIImageView *LuYinImgView;
@property (nonatomic, strong) UILabel *LuYinSCLab;
@property (nonatomic, strong) UILabel *LuYinTipsLab;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic, assign) CGFloat LuYinTime;                              //录制时间
@property (nonatomic, strong) UIImageView * BFGifImgView;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, strong) UIView *PopTanChuView;
@property (nonatomic, strong) UIImageView *PopTanChuBGImgView;
@property (nonatomic, strong) UIView *PopYSQBFView;
@property (nonatomic, strong) UIView *PopTingTongBFView;
@property (nonatomic, strong) UIView *PopFuZhiView;
@property (nonatomic, strong) UIView *PopShuanChuView;
@property (nonatomic, strong) UIView *PopCheHuiView;

@property (nonatomic, copy) NSDictionary *SelectDic;
@property (nonatomic, copy) NSDictionary *SelectLongDic;
@end

@implementation NewMessageDetailViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    [[IQKeyboardManager sharedManager] setEnable:NO];
    [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
    NSString *ChatBGPath = getChatBgImgPath;
    if (ChatBGPath != nil) {
        if ([ChatBGPath isEqualToString:@"无"]) {
            self.MainTableView.backgroundView = nil;
        }else{
            self.TableBgImgView = [[UIImageView alloc]init];
            self.TableBgImgView.contentMode = UIViewContentModeScaleAspectFill;
            NSData *data = [NSData dataWithContentsOfFile:ChatBGPath];
            self.TableBgImgView.image = [UIImage imageWithData:data];
            self.MainTableView.backgroundView = self.TableBgImgView;
        }
    }
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(WebSocketXiaoxi:) name:@"PushWebSocketXiaoxi" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewDidAppear:animated];
    [IQKeyboardManager sharedManager].enableAutoToolbar = YES; // 控制是否显示键盘上的工具条
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.title = self.userName;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#363636");
    }
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(0, 0, 36, 36);
    [btn setImage:[UIImage imageNamed:@"Mess_icon_TopRMore"] forState:UIControlStateNormal];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        [btn setImage:[UIImage imageNamed:@"Mess_icon_TopRMore_Dark"] forState:UIControlStateNormal];
    }
    [btn addTarget:self action:@selector(ToprightBtnClick) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:btn];
    
    [self BuildUI];
    [self loadRecordData];
    
    // Do any additional setup after loading the view.
}

- (void)ToprightBtnClick{
    MessageDetailMoreViewController *BookVC = [[MessageDetailMoreViewController alloc]init];
    BookVC.userId = self.userId;
    [self.navigationController pushViewController:BookVC animated:YES];
}

- (void)BuildUI{
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-49-SAFEAREABOTTOMHEIGHT) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F4F4F5");
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.MainTableView.backgroundColor = HexStringColor(@"#363636");
    }
    [self.view addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    _MainTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        [self loadMoreData];
    }];
//    _MainTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
//        [self loadMoreData];
//    }];

    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:self.bottomView];
}

- (void)loadRecordData{
    _mainTablePage = 1;
    [HttpTools MessDetailNewWithParams:@{@"id":self.userId,@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSLog(@"resDic:%@",resDic);
            self.MessDic = resDic;
            NSArray * DataArr = resDic[@"data"];
            self.messurl = [NSString stringWithFormat:@"%@",resDic[@"messurl"]];
            if (DataArr.count>0) {
                self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                self.mainTablePage += 1;
            }else{
                [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
            }
            [self.MainTableView reloadData];
            //自动滚到最后一行
            if (self.MainDataArr.count >0) {
                NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:NO];
            }
        }else {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MainTableView.mj_header isRefreshing]) {
            [self.MainTableView.mj_header endRefreshing];
        }
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)loadMoreData {
    [HttpTools MessDetailNewWithParams:@{@"id":self.userId,@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [self.MainTableView.mj_header endRefreshing];
            NSArray * DataArr = resDic[@"data"];
            NSMutableArray * NewArr = [[NSMutableArray alloc]initWithArray:DataArr];
            [NewArr addObjectsFromArray:self.MainDataArr];
            self.MainDataArr = [[NSMutableArray alloc]initWithArray:NewArr];

            [self.MainTableView reloadData];

            if (DataArr.count == 0) {
                
            } else {
                self.mainTablePage += 1;
                if (self.MainDataArr.count > DataArr.count) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:DataArr.count inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionMiddle animated:NO];
                }
            }
        } else {
            !self.MainTableView.mj_header.isRefreshing?:[self.MainTableView.mj_header endRefreshing];
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
    }];
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MainDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *Dic = self.MainDataArr[indexPath.row];
    if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"-1"]) {
        RecallAndDeleteTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"Recall"];
        if (cell==nil) {
            cell=[[RecallAndDeleteTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Recall"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        cell.mineDic = self.MessDic[@"mine"];
        cell.receiverDic = self.MessDic[@"receiver"];
        cell.CelluserId = self.userId;
        cell.DataDic = Dic;
        cell.delegate = self;
        return cell;
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"1"]) {
        MessageDetailPicTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"pic"];
        if (cell==nil) {
            cell=[[MessageDetailPicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"pic"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        cell.mineDic = self.MessDic[@"mine"];
        cell.receiverDic = self.MessDic[@"receiver"];
        cell.CelluserId = self.userId;
        cell.messurl = self.messurl;
        cell.DataDic = Dic;
        cell.delegate = self;
        return cell;
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"2"]) {
        MessageDetailVoiceTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"voice"];
        if (cell==nil) {
            cell=[[MessageDetailVoiceTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"voice"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        cell.mineDic = self.MessDic[@"mine"];
        cell.receiverDic = self.MessDic[@"receiver"];
        cell.CelluserId = self.userId;
        cell.messurl = self.messurl;
        cell.DataDic = Dic;
        cell.delegate = self;
        cell.CellBFGifImgView.hidden = YES;
        if ([[NSString stringWithFormat:@"%@",self.SelectDic[@"messid"]] isEqualToString:[NSString stringWithFormat:@"%@",Dic[@"messid"]]]) {
            cell.CellBFGifImgView.hidden = NO;
            if ([Dic[@"mine"] intValue]==0) {//对方的消息
                cell.CellBFImgView.hidden = YES;
            }else{
                cell.CellBFImgView.hidden = YES;
            }
            [cell StatGif];
        }else{
            cell.CellBFImgView.hidden = NO;
            cell.CellBFGifImgView.hidden = YES;
        }
        
        return cell;
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"3"]) {
        MessageDetailPicTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"vid"];
        if (cell==nil) {
            cell=[[MessageDetailPicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"vid"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        cell.mineDic = self.MessDic[@"mine"];
        cell.receiverDic = self.MessDic[@"receiver"];
        cell.CelluserId = self.userId;
        cell.messurl = self.messurl;
        cell.DataDic = Dic;
        cell.delegate = self;
        return cell;
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"4"]) {
        MessageDetailBookTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"book"];
        if (cell==nil) {
            cell=[[MessageDetailBookTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"book"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        cell.mineDic = self.MessDic[@"mine"];
        cell.receiverDic = self.MessDic[@"receiver"];
        cell.CelluserId = self.userId;
        cell.messurl = self.messurl;
        cell.DataDic = Dic;
        cell.delegate = self;
        return cell;
    }else {
        MessageDetailTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[MessageDetailTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor clearColor];
        cell.mineDic = self.MessDic[@"mine"];
        cell.receiverDic = self.MessDic[@"receiver"];
        cell.CelluserId = self.userId;
        cell.DataDic = Dic;
        cell.delegate = self;
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *Dic = self.MainDataArr[indexPath.row];
    if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"-1"]) {//撤回
        return 50;
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"1"]) {//pic
        int a = 0;
        if (![[Dic[@"posted"] stringValue] isEqualToString:@"刚刚"]) {
            a = 17;
        }else{
            a = 0;
        }
        NSString * extraStr = [NSString stringWithFormat:@"%@",Dic[@"extra"]];
        NSArray *array = [extraStr componentsSeparatedByString:@","];
        if (array.count>1) {
            double ImgW = [NSString stringWithFormat:@"%@",array[0]].doubleValue;
            double ImgH = [NSString stringWithFormat:@"%@",array[1]].doubleValue;
            double MaxH = (LL_ScreenWidth/3.0)*ImgH/ImgW;
            if (ImgW>LL_ScreenWidth/3.0) {
                return  17+a+8+MaxH+17;
            }else{
                return  17+a+8+ImgH+17;
            }
        }else{
            return  17+a+8+148+17;
        }
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"2"]) {//录音
        int a = 0;
        if (![[Dic[@"posted"] stringValue] isEqualToString:@"刚刚"]) {
            a = 17;
        }else{
            a = 0;
        }
        return  17+a+8+40+17;
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"3"]) {//video
        int a = 0;
        if (![[Dic[@"posted"] stringValue] isEqualToString:@"刚刚"]) {
            a = 17;
        }else{
            a = 0;
        }
        NSString * extraStr = [NSString stringWithFormat:@"%@",Dic[@"extra"]];
        NSArray *array = [extraStr componentsSeparatedByString:@","];
        if (array.count>1) {
            double ImgW = [NSString stringWithFormat:@"%@",array[0]].doubleValue;
            double ImgH = [NSString stringWithFormat:@"%@",array[1]].doubleValue;
            double MaxH = (LL_ScreenWidth/3.0)*ImgH/ImgW;
            if (ImgW>LL_ScreenWidth/3.0) {
                return  17+a+8+MaxH+17;
            }else{
                return  17+a+8+ImgH+17;
            }
        }else{
            return  17+a+8+148+17;
        }
    }else if ([[NSString stringWithFormat:@"%@",Dic[@"type"]] isEqualToString:@"4"]) {//book
        int a = 0;
        if (![[Dic[@"posted"] stringValue] isEqualToString:@"刚刚"]) {
            a = 17;
        }else{
            a = 0;
        }
        return  17+a+8+96+17;
    }else {
        return UITableViewAutomaticDimension;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    _composeButton.selected = NO;
    [self.NametextF endEditing:YES];
    _BoToolBarView.hidden = YES;
    _bottomView.frame = CGRectMake(0, screenHeight - NavigationHeight - 49 - SAFEAREABOTTOMHEIGHT, screenWidth, 49+SAFEAREABOTTOMHEIGHT);
    self.MainTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-49-SAFEAREABOTTOMHEIGHT);
}

- (void)didTapMessageCell:(NSDictionary *)DataDic{
    if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"-1"]) {//撤回
        if ([[NSString stringWithFormat:@"%@",DataDic[@"extra"]] isEqualToString:@"你撤回了一条消息  重新编辑"]) {
            self.NametextF.text = [NSString stringWithFormat:@"%@",DataDic[@"content"]];
            [self.NametextF becomeFirstResponder];
        }
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"1"]) {//pic
        LookPicOrVideoViewController *VC = [[LookPicOrVideoViewController alloc]init];
        VC.messurl = self.messurl;
        VC.DataDic = DataDic;
        [self.navigationController pushViewController:VC animated:YES];
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"2"]) {//录音
        //播放url
        self.SelectDic = DataDic;
        [[DPAudioPlayer sharedInstance] startPlayWithURL:[NSString stringWithFormat:@"%@%@",self.messurl,DataDic[@"content"]]];
        [self.MainTableView reloadData];
        [DPAudioPlayer sharedInstance].playComplete = ^{
            NSLog(@"播放完成");
            self.SelectDic = nil;
            [self.MainTableView reloadData];
        };
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"3"]) {//video
        LookPicOrVideoViewController *VC = [[LookPicOrVideoViewController alloc]init];
        VC.messurl = self.messurl;
        VC.DataDic = DataDic;
        [self.navigationController pushViewController:VC animated:YES];
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"4"]) {//book
        [self goToBookDetailsWithID:[NSString stringWithFormat:@"%@",DataDic[@"binfo"][@"_id"]] WithLastVCName:@"NewMessageDetailViewController" WithBookType:[NSString stringWithFormat:@"%@",DataDic[@"binfo"][@"zt"]]];
    }else {
        
    }
}

- (void)didLongTouchMessageCell:(NSDictionary *)DataDic inView:(UIView *)view{
    if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"-1"]) {//撤回
        
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"1"]) {//pic
        self.SelectLongDic = DataDic;
        [self maskBtnDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.PopTanChuView];
        UIWindow * window=[[[UIApplication sharedApplication] delegate] window];
        CGRect rect=[view convertRect:view.bounds toView:window];
        _PopYSQBFView.hidden = YES;
        _PopTingTongBFView.hidden = YES;
        _PopFuZhiView.hidden = YES;
        _PopShuanChuView.hidden = NO;
        int ZongW = 0;
        int CheHui = 0;
        if ([[[NSString stringWithFormat:@"%@",DataDic[@"posted"]] getShowStrFromTimeStamp] isEqualToString:@"刚刚"]&&[DataDic[@"mine"] intValue]==1) {
            //可以撤回
            _PopCheHuiView.hidden = NO;
            CheHui = 12+38;
        }else{
            _PopCheHuiView.hidden = YES;
            CheHui = 0;
        }
        ZongW = 17+38+17+CheHui;
        self.PopTanChuView.frame = CGRectMake(rect.origin.x-41, rect.origin.y-74, ZongW, 74);
        _PopTanChuBGImgView.frame = CGRectMake(0 - (ZongW/172.0*190.0 - ZongW)/2.0, -6, ZongW/172.0*190.0, 86);
        
        _PopYSQBFView.frame = CGRectMake(0, 2, 74, 64);
        _PopTingTongBFView.frame = CGRectMake(0, 2, 68, 64);
        _PopFuZhiView.frame = CGRectMake(0, 2, 38, 64);
        _PopShuanChuView.frame = CGRectMake(17, 2, 38, 64);
        _PopCheHuiView.frame = CGRectMake(17+CheHui, 2, 38, 64);
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"2"]) {//录音
        self.SelectLongDic = DataDic;
        [self maskBtnDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.PopTanChuView];
        UIWindow * window=[[[UIApplication sharedApplication] delegate] window];
        CGRect rect=[view convertRect:view.bounds toView:window];
        _PopYSQBFView.hidden = YES;
        _PopTingTongBFView.hidden = YES;
        _PopFuZhiView.hidden = YES;
        _PopShuanChuView.hidden = NO;
        int ZongW = 0;
        int CheHui = 0;
        if ([[[NSString stringWithFormat:@"%@",DataDic[@"posted"]] getShowStrFromTimeStamp] isEqualToString:@"刚刚"]&&[DataDic[@"mine"] intValue]==1) {
            //可以撤回
            _PopCheHuiView.hidden = NO;
            CheHui = 12+38;
        }else{
            _PopCheHuiView.hidden = YES;
            CheHui = 0;
        }
        if ([UserDefaults boolForKey:KAVAudioSessionStyle]==YES) {//Yes听筒
            ZongW = 11+74+38+17+CheHui;
            self.PopTanChuView.frame = CGRectMake(rect.origin.x-41, rect.origin.y-74, ZongW, 74);
            _PopTanChuBGImgView.frame = CGRectMake(0 - (ZongW/172.0*190.0 - ZongW)/2.0, -6, ZongW/172.0*190.0, 86);
            _PopYSQBFView.hidden = NO;
            _PopYSQBFView.frame = CGRectMake(11, 2, 74, 64);
            _PopTingTongBFView.frame = CGRectMake(0, 2, 68, 64);
            _PopFuZhiView.frame = CGRectMake(0, 2, 38, 64);
            _PopShuanChuView.frame = CGRectMake(11+74, 2, 38, 64);
            _PopCheHuiView.frame = CGRectMake(11+74+CheHui, 2, 38, 64);
        }else {
            ZongW = 14+68+3+38+17+CheHui;
            self.PopTanChuView.frame = CGRectMake(rect.origin.x-41, rect.origin.y-74, ZongW, 74);
            _PopTanChuBGImgView.frame = CGRectMake(0 - (ZongW/172.0*190.0 - ZongW)/2.0, -6, ZongW/172.0*190.0, 86);
            _PopTingTongBFView.hidden = NO;
            _PopYSQBFView.frame = CGRectMake(0, 2, 74, 64);
            _PopTingTongBFView.frame = CGRectMake(14, 2, 68, 64);
            _PopFuZhiView.frame = CGRectMake(0, 2, 38, 64);
            _PopShuanChuView.frame = CGRectMake(14+68+3, 2, 38, 64);
            _PopCheHuiView.frame = CGRectMake(14+68+3+CheHui, 2, 38, 64);
        }
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"3"]) {//video
        self.SelectLongDic = DataDic;
        [self maskBtnDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.PopTanChuView];
        UIWindow * window=[[[UIApplication sharedApplication] delegate] window];
        CGRect rect=[view convertRect:view.bounds toView:window];
        _PopYSQBFView.hidden = YES;
        _PopTingTongBFView.hidden = YES;
        _PopFuZhiView.hidden = YES;
        _PopShuanChuView.hidden = NO;
        int ZongW = 0;
        int CheHui = 0;
        if ([[[NSString stringWithFormat:@"%@",DataDic[@"posted"]] getShowStrFromTimeStamp] isEqualToString:@"刚刚"]&&[DataDic[@"mine"] intValue]==1) {
            //可以撤回
            _PopCheHuiView.hidden = NO;
            CheHui = 12+38;
        }else{
            _PopCheHuiView.hidden = YES;
            CheHui = 0;
        }
        ZongW = 17+38+17+CheHui;
        self.PopTanChuView.frame = CGRectMake(rect.origin.x-41, rect.origin.y-74, ZongW, 74);
        _PopTanChuBGImgView.frame = CGRectMake(0 - (ZongW/172.0*190.0 - ZongW)/2.0, -6, ZongW/172.0*190.0, 86);
        
        _PopYSQBFView.frame = CGRectMake(0, 2, 74, 64);
        _PopTingTongBFView.frame = CGRectMake(0, 2, 68, 64);
        _PopFuZhiView.frame = CGRectMake(0, 2, 38, 64);
        _PopShuanChuView.frame = CGRectMake(17, 2, 38, 64);
        _PopCheHuiView.frame = CGRectMake(17+CheHui, 2, 38, 64);
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"4"]) {//book
        self.SelectLongDic = DataDic;
        [self maskBtnDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.PopTanChuView];
        UIWindow * window=[[[UIApplication sharedApplication] delegate] window];
        CGRect rect=[view convertRect:view.bounds toView:window];
        _PopYSQBFView.hidden = YES;
        _PopTingTongBFView.hidden = YES;
        _PopFuZhiView.hidden = YES;
        _PopShuanChuView.hidden = NO;
        int ZongW = 0;
        int CheHui = 0;
        if ([[[NSString stringWithFormat:@"%@",DataDic[@"posted"]] getShowStrFromTimeStamp] isEqualToString:@"刚刚"]&&[DataDic[@"mine"] intValue]==1) {
            //可以撤回
            _PopCheHuiView.hidden = NO;
            CheHui = 12+38;
        }else{
            _PopCheHuiView.hidden = YES;
            CheHui = 0;
        }
        ZongW = 17+38+17+CheHui;
        self.PopTanChuView.frame = CGRectMake(rect.origin.x-41, rect.origin.y-74, ZongW, 74);
        _PopTanChuBGImgView.frame = CGRectMake(0 - (ZongW/172.0*190.0 - ZongW)/2.0, -6, ZongW/172.0*190.0, 86);
        
        _PopYSQBFView.frame = CGRectMake(0, 2, 74, 64);
        _PopTingTongBFView.frame = CGRectMake(0, 2, 68, 64);
        _PopFuZhiView.frame = CGRectMake(0, 2, 38, 64);
        _PopShuanChuView.frame = CGRectMake(17, 2, 38, 64);
        _PopCheHuiView.frame = CGRectMake(17+CheHui, 2, 38, 64);
    }else {
        self.SelectLongDic = DataDic;
        [self maskBtnDidClick];
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        [keyWin addSubview:self.maskBtn];
        [self.maskBtn addSubview:self.PopTanChuView];
        UIWindow * window=[[[UIApplication sharedApplication] delegate] window];
        CGRect rect=[view convertRect:view.bounds toView:window];
        _PopYSQBFView.hidden = YES;
        _PopTingTongBFView.hidden = YES;
        _PopFuZhiView.hidden = NO;
        _PopShuanChuView.hidden = NO;
        int ZongW = 0;
        int CheHui = 0;
        if ([[[NSString stringWithFormat:@"%@",DataDic[@"posted"]] getShowStrFromTimeStamp] isEqualToString:@"刚刚"]&&[DataDic[@"mine"] intValue]==1) {
            //可以撤回
            _PopCheHuiView.hidden = NO;
            CheHui = 12+38;
        }else{
            _PopCheHuiView.hidden = YES;
            CheHui = 0;
        }
        ZongW = 17+38+12+38+17+CheHui;
        self.PopTanChuView.frame = CGRectMake(rect.origin.x-41, rect.origin.y-74, ZongW, 74);
        _PopTanChuBGImgView.frame = CGRectMake(0 - (ZongW/172.0*190.0 - ZongW)/2.0, -6, ZongW/172.0*190.0, 86);
        
        _PopYSQBFView.frame = CGRectMake(0, 2, 74, 64);
        _PopTingTongBFView.frame = CGRectMake(0, 2, 68, 64);
        _PopFuZhiView.frame = CGRectMake(17, 2, 38, 64);
        _PopShuanChuView.frame = CGRectMake(17+12+38, 2, 38, 64);
        _PopCheHuiView.frame = CGRectMake(17+12+38+CheHui, 2, 38, 64);
    }
    
}

- (void)didCXFSMessageCell:(NSDictionary *)DataDic{
    if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"-1"]) {//撤回
        
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"1"]) {//pic
        
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"2"]) {//录音
        
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"3"]) {//video
       
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"4"]) {//book
        
    }else if ([[NSString stringWithFormat:@"%@",DataDic[@"type"]] isEqualToString:@"0"]) {
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        NSMutableDictionary * CXFSDic = [[NSMutableDictionary alloc]initWithDictionary:DataDic];
        [CXFSDic setValue:NowtimeStr forKey:@"posted"];
        [CXFSDic setValue:@"缓存临时id" forKey:@"fid"];
        [CXFSDic setValue:@"缓存临时id" forKey:@"listid"];
        [CXFSDic setValue:@"缓存临时id" forKey:@"messid"];
        [self.MainDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if ([DataDic isEqual:obj]) {
                [self.MainDataArr replaceObjectAtIndex:idx withObject:CXFSDic];
                *stop = YES;
            }
        }];
        [self.MainTableView reloadData];
        if (self.MainDataArr.count >0) {
            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
            [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        }
        [HttpTools MessSendtoWithParams:@{@"tid":self.userId, @"content":[NSString stringWithFormat:@"%@",DataDic[@"content"]]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
                NSError *error;
                NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                if (error) {
                  //解析出错
                }else{
                    NSDictionary * MessaDic = resultdic[@"message"];
                    NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                    [NewDic setValue:@"1" forKey:@"mine"];
                    
                    [self.MainDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        if ([CXFSDic isEqual:obj]) {
                            [self.MainDataArr replaceObjectAtIndex:idx withObject:NewDic];
                            *stop = YES;
                        }
                    }];
                
//                    [self.MainDataArr addObject:NewDic];
                    [self.MainTableView reloadData];
                    if (self.MainDataArr.count >0) {
                        NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                        [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                    }
                }
            } else {
                [MBProgressHUD an_showMessage:Localized(@"MessageFaSongShiBaiTitle", nil) toView:self.view];
                NSMutableDictionary * SBDic = [[NSMutableDictionary alloc]initWithDictionary:CXFSDic];
                [SBDic setValue:@"发送失败临时id" forKey:@"fid"];
                [SBDic setValue:@"发送失败临时id" forKey:@"listid"];
                [SBDic setValue:@"发送失败临时id" forKey:@"messid"];
                [self.MainDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    if ([CXFSDic isEqual:obj]) {
                        [self.MainDataArr replaceObjectAtIndex:idx withObject:SBDic];
                        *stop = YES;
                    }
                }];
                [self.MainTableView reloadData];
                if (self.MainDataArr.count >0) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                }
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
            NSMutableDictionary * SBDic = [[NSMutableDictionary alloc]initWithDictionary:CXFSDic];
            [SBDic setValue:@"发送失败临时id" forKey:@"fid"];
            [SBDic setValue:@"发送失败临时id" forKey:@"listid"];
            [SBDic setValue:@"发送失败临时id" forKey:@"messid"];
            [self.MainDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([CXFSDic isEqual:obj]) {
                    [self.MainDataArr replaceObjectAtIndex:idx withObject:SBDic];
                    *stop = YES;
                }
            }];
            [self.MainTableView reloadData];
            if (self.MainDataArr.count >0) {
                NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
            }
        }];
    }
}

- (void)ClickYSQBFBtn{
    [self maskBtnDidClick];
    [UserDefaults setBool:YES forKey:KAVAudioSessionStyle];
    [UserDefaults synchronize];
    //播放url
    self.SelectDic = self.SelectLongDic;
    [[DPAudioPlayer sharedInstance] startPlayWithURL:[NSString stringWithFormat:@"%@%@",self.messurl,self.SelectDic[@"content"]]];
    [self.MainTableView reloadData];
    [DPAudioPlayer sharedInstance].playComplete = ^{
        NSLog(@"播放完成");
        self.SelectDic = nil;
        [self.MainTableView reloadData];
    };
}

- (void)ClickTingTongBFBtn{
    [self maskBtnDidClick];
    [UserDefaults setBool:NO forKey:KAVAudioSessionStyle];
    [UserDefaults synchronize];
    //播放url
    self.SelectDic = self.SelectLongDic;
    [[DPAudioPlayer sharedInstance] startPlayWithURL:[NSString stringWithFormat:@"%@%@",self.messurl,self.SelectDic[@"content"]]];
    [self.MainTableView reloadData];
    [DPAudioPlayer sharedInstance].playComplete = ^{
        NSLog(@"播放完成");
        self.SelectDic = nil;
        [self.MainTableView reloadData];
    };
}

- (void)ClickFuZhiBtn{
    [self maskBtnDidClick];
    NSString *str = [NSString stringWithFormat:@"%@",self.SelectLongDic[@"content"]];
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    pasteboard.string = str;
    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"复制成功", nil) toView:self.view];
}

- (void)ClickShuanChuBtn{
    [self maskBtnDidClick];
    [self.MainDataArr removeObject:self.SelectLongDic];
    [self.MainTableView reloadData];
    [self DeleteMessWithMessid:[NSString stringWithFormat:@"%@",self.SelectLongDic[@"messid"]]];
}

- (void)ClickCheHuiBtn{
    [self maskBtnDidClick];
    if ([self.MainDataArr containsObject:self.SelectLongDic]) {
        NSInteger index = [self.MainDataArr indexOfObject:self.SelectLongDic];
        NSMutableDictionary * newDic = [[NSMutableDictionary alloc]initWithDictionary:self.SelectLongDic];
        if ([[NSString stringWithFormat:@"%@",self.SelectLongDic[@"type"]] isEqualToString:@"0"]) {
            [newDic setValue:@"-1" forKey:@"type"];
            [newDic setValue:@"你撤回了一条消息  重新编辑" forKey:@"extra"];
        }else{
            [newDic setValue:@"-1" forKey:@"type"];
            [newDic setValue:@"你撤回了一条消息" forKey:@"content"];
        }
        [self.MainDataArr replaceObjectAtIndex:index withObject:newDic];
    }
    [self RecallMessWithMessid:[NSString stringWithFormat:@"%@",self.SelectLongDic[@"messid"]]];
}

#pragma mark -

- (void)clickCompose {
    [self.view endEditing:YES];
    
    [HttpTools MessSendtoWithParams:@{@"tid":self.userId, @"content": _NametextF.text} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@成功", NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil)] toView:self.view];
            self.NametextF.text = @"";
            
            [self loadRecordData];
        } else {
            [MBProgressHUD an_showMessage:Localized(@"MessageFaSongShiBaiTitle", nil) toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}


- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, screenHeight - NavigationHeight - 49 - SAFEAREABOTTOMHEIGHT, screenWidth, 49+SAFEAREABOTTOMHEIGHT)];
        _bottomView.backgroundColor = HexStringColor(@"F4F4F5");
//        _bottomView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.04].CGColor;
//        _bottomView.layer.shadowOffset = CGSizeMake(0,-3);
//        _bottomView.layer.shadowRadius = 12;
//        _bottomView.layer.shadowOpacity = 1;
        
        _VoiceButton = [[UIButton alloc]init];
        _VoiceButton.frame = CGRectMake(0, 1, 48, 48);
        [_VoiceButton setImage:[UIImage imageNamed:@"Mess_icon_YuYing"] forState:UIControlStateNormal];
        [_VoiceButton setImage:[UIImage imageNamed:@"Mess_icon_JianPan"] forState:UIControlStateSelected];
        [_VoiceButton addTarget:self action:@selector(clickVoice:) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:_VoiceButton];
        _VoiceButton.selected = NO;
        
        _TexBgview = [[UIView alloc]init];
        _TexBgview.frame = CGRectMake(48, 5.5, LL_ScreenWidth-96, 38);
        _TexBgview.layer.cornerRadius = 19;
        _TexBgview.backgroundColor = HexStringColor(@"#FFFFFF");
        _TexBgview.layer.masksToBounds = YES;
        [_bottomView addSubview:_TexBgview];
        
        _NametextF = [[UITextField alloc]init];
        _NametextF.textColor = HexStringColor(@"#212121");
        _NametextF.font = kFont(15);
        _NametextF.placeholder = Localized(@"MessageFGXXLLBTitle", nil);
        _NametextF.userInteractionEnabled = YES;
        _NametextF.frame = CGRectMake(20, 0, LL_ScreenWidth-40-96, 38);
        _NametextF.returnKeyType = UIReturnKeySend;
        _NametextF.delegate = self;
        [_TexBgview addSubview:_NametextF];
        
        _YuYingBgview = [[UIView alloc]init];
        _YuYingBgview.frame = CGRectMake(48, 5.5, LL_ScreenWidth-96, 38);
        _YuYingBgview.layer.cornerRadius = 19;
        _YuYingBgview.backgroundColor = [UIColor whiteColor];
        _YuYingBgview.layer.masksToBounds = YES;
        [_bottomView addSubview:_YuYingBgview];
        _YuYingBgview.hidden = YES;
        //发送语音按钮
        ChatToolBarAudioButton *audioButton = [[ChatToolBarAudioButton alloc]init];
        audioButton.frame = CGRectMake(0, 0, LL_ScreenWidth-96, 38);
        audioButton.delegate = self;
        [_YuYingBgview addSubview:audioButton];
        
        
        UIButton *composeButton = [[UIButton alloc]init];
        composeButton.frame = CGRectMake(LL_ScreenWidth-48, 1, 48, 48);
        [composeButton setImage:[UIImage imageNamed:@"Mess_icon_MoreToolBar"] forState:UIControlStateNormal];
        [composeButton addTarget:self action:@selector(clickOpenMore:) forControlEvents:UIControlEventTouchUpInside];
        [_bottomView addSubview:composeButton];
        _composeButton = composeButton;
        _composeButton.selected = NO;
        
        _BoToolBarView = [[UIView alloc]init];
        _BoToolBarView.frame = CGRectMake(0, 48, LL_ScreenWidth, 123+LL_TabbarSafeBottomMargin);
        _BoToolBarView.backgroundColor = HexStringColor(@"#F5F5F5");
        [_bottomView addSubview:_BoToolBarView];
        _BoToolBarView.hidden = YES;
        
        NSArray *imgnamearr1 = @[@"Mess_icon_ChoosePic",@"Mess_icon_LZVideo",@"Mess_icon_ChooseBook"];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            imgnamearr1 = @[@"Mess_icon_ChoosePic_Dark",@"Mess_icon_LZVideo_Dark",@"Mess_icon_ChooseBook_Dark"];
        }
        NSArray *labelnamearr1 = @[Localized(@"照片", nil),Localized(@"拍摄", nil),Localized(@"推书", nil)];

        for (int i = 0; i<3; i++) {
            UIView * GNView = [[UIView alloc]init];
            GNView.frame = CGRectMake(i*(LL_ScreenWidth/4.0-3.5)+7, 0, LL_ScreenWidth/4.0-3.5, 123);
            [_BoToolBarView addSubview:GNView];
            
            UIView * WGView = [[UIImageView alloc]init];
            WGView.backgroundColor = [UIColor clearColor];
            WGView.layer.cornerRadius = 10;
            WGView.layer.masksToBounds = YES;
            [GNView addSubview:WGView];
            [WGView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(18);
                make.centerX.equalTo(GNView);
                make.height.equalTo(58);
                make.width.equalTo(58);
            }];
            
            UIImageView * GNImgV = [[UIImageView alloc]init];
            GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
            [GNView addSubview:GNImgV];
            if (i == 0) {
                [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.center.equalTo(WGView);
                    make.height.equalTo(58);
                    make.width.equalTo(58);
                    
                }];
            }
            if (i == 1) {
                [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.center.equalTo(WGView);
                    make.height.equalTo(58);
                    make.width.equalTo(58);
                }];
            }
            if (i == 2) {
                [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.center.equalTo(WGView);
                    make.height.equalTo(58);
                    make.width.equalTo(58);
                }];
            }
            UILabel * CYGNLab = [[UILabel alloc]init];
            CYGNLab.frame = CGRectMake(0, 80, LL_ScreenWidth/4.0-3.5, 27);
            CYGNLab.text = labelnamearr1[i];
            CYGNLab.textColor = HexStringColor(@"#6F6F6F");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                CYGNLab.textColor = HexStringColor(@"#FFFFFF");
            }
            CYGNLab.font = kFont(12);
            CYGNLab.textAlignment = 1;
            [GNView addSubview:CYGNLab];

            UIButton * ClickGNBtn = [[UIButton alloc]init];
            ClickGNBtn.frame = CGRectMake(0, 0, LL_ScreenWidth/4.0-3.5, 123);
            ClickGNBtn.tag = i;
            [ClickGNBtn addTarget:self action:@selector(ClickCY:) forControlEvents:UIControlEventTouchUpInside];
            [GNView addSubview:ClickGNBtn];
        }
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _bottomView.backgroundColor = HexStringColor(@"#363636");
            [_VoiceButton setImage:[UIImage imageNamed:@"Mess_icon_YuYing_Dark"] forState:UIControlStateNormal];
            [_VoiceButton setImage:[UIImage imageNamed:@"Mess_icon_JianPan_Dark"] forState:UIControlStateSelected];
            _TexBgview.backgroundColor = HexStringColor(@"#2F2F2F");

            _NametextF.keyboardAppearance = UIKeyboardAppearanceDark;
            _NametextF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:Localized(@"MessageFGXXLLBTitle", nil) attributes:@{NSForegroundColorAttributeName: HexStringColor(@"#5B5B5B")}];
            _NametextF.textColor = HexStringColor(@"#FFFFFF");
            _YuYingBgview.backgroundColor = HexStringColor(@"#2F2F2F");
            [composeButton setImage:[UIImage imageNamed:@"Mess_icon_MoreToolBar_Dark"] forState:UIControlStateNormal];
            _BoToolBarView.backgroundColor = HexStringColor(@"#363636");
        }
    }
    return _bottomView;
}

- (void)clickVoice:(UIButton *)Btn{
    if (Btn.selected==YES) {
        Btn.selected = NO;
        _YuYingBgview.hidden = YES;
    }else{
        Btn.selected = YES;
        _YuYingBgview.hidden = NO;
    }
}

- (void)clickOpenMore:(UIButton *)Btn{
    if (Btn.selected==YES) {
        Btn.selected = NO;
        [self.NametextF endEditing:YES];
        _BoToolBarView.hidden = YES;
        _bottomView.frame = CGRectMake(0, screenHeight - NavigationHeight - 49 - SAFEAREABOTTOMHEIGHT, screenWidth, 49+SAFEAREABOTTOMHEIGHT);
        self.MainTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-49-SAFEAREABOTTOMHEIGHT);
    }else{
        [self.NametextF endEditing:YES];
        Btn.selected = YES;
        _BoToolBarView.hidden = NO;
        _bottomView.frame = CGRectMake(0, screenHeight - NavigationHeight - 49 - SAFEAREABOTTOMHEIGHT-123, screenWidth, 49+123+SAFEAREABOTTOMHEIGHT);
        self.MainTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-49-SAFEAREABOTTOMHEIGHT-123);
        if (self.MainDataArr.count >0) {
            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
            [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        }
    }
}

- (void)keyboardWillShow:(NSNotification *)notification {
    CGRect keyboardFrame = [[notification.userInfo valueForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    _composeButton.selected = NO;
    _BoToolBarView.hidden = YES;
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
        self.bottomView.frame = CGRectMake(0, screenHeight - NavigationHeight - 49 - SAFEAREABOTTOMHEIGHT, screenWidth, 49+SAFEAREABOTTOMHEIGHT);
        CGRect frame = self.bottomView.frame;
        frame.origin.y = screenHeight - keyboardFrame.size.height - frame.size.height - NavigationHeight;
        self.bottomView.frame = frame;
        self.MainTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-49- keyboardFrame.size.height-SAFEAREABOTTOMHEIGHT);
        if (self.MainDataArr.count >0) {
            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
            [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:NO];
        }
    }];
}

- (void)keyboardWillHide:(NSNotification *)notification {
    CGFloat duration = [[notification.userInfo valueForKey:UIKeyboardAnimationDurationUserInfoKey] floatValue];
    [UIView animateWithDuration:((duration == 0) ? 0.2 : duration) animations:^{
        CGRect frame = self.bottomView.frame;
        frame.origin.y = screenHeight - frame.size.height - NavigationHeight;
        self.bottomView.frame = frame;
        self.MainTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-49-SAFEAREABOTTOMHEIGHT);
        if (self.MainDataArr.count >0) {
            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
            [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:NO];
        }
    }];
}


- (void)ClickCY:(UIButton *)Btn{
    if (Btn.tag == 0) {//照片
        [self pushTZImagePickerController:@"YuanTu"];
    }else if (Btn.tag == 1){//拍摄
        _recordView = [[JCVideoRecordView alloc]initWithFrame:[UIScreen mainScreen].bounds];
        _recordView.cancelBlock = ^{

        };
        __weak typeof(self) weakSelf = self;
        _recordView.ChooseImgBlock = ^(NSURL *fileUrl) {
            UIImage * coverImage = [weakSelf BenDiShahe_getVideoThumbnail:fileUrl.path];
            NSMutableDictionary *params = [NSMutableDictionary dictionary];
            [params setObject:coverImage forKey:@"image"];
            [params setObject:weakSelf.userId forKey:@"id"];
            [HttpTools MessPicWithParams:params success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
                    NSError *error;
                    NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                    if (error) {
                      //解析出错
                    }else{
                        NSDictionary * MessaDic = resultdic[@"message"];
                        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                        [NewDic setValue:@"1" forKey:@"mine"];
                        [weakSelf.MainDataArr addObject:NewDic];
                        [weakSelf.MainTableView reloadData];
                        if (weakSelf.MainDataArr.count >0) {
                            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:weakSelf.MainDataArr.count - 1 inSection:0];
                            [weakSelf.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                        }
                    }
                }else {
                    [MBProgressHUD an_showMessage:resDic[@"res"] toView:weakSelf.view];
                }
            } failure:^(NSError * _Nonnull error) {
            }];
        };
        _recordView.completionBlock = ^(NSURL *fileUrl) {
            NSData *vidDa = [NSData dataWithContentsOfURL:fileUrl];
            UIImage * coverImage = [weakSelf BenDiShahe_getVideoThumbnail:fileUrl.path];
            NSMutableDictionary *params = [NSMutableDictionary dictionary];
            [params setObject:vidDa forKey:@"vidDa"];
            [params setObject:coverImage forKey:@"coverImage"];
            [params setObject:weakSelf.userId forKey:@"id"];
            [HttpTools MessVideoWithParams:params success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
                    NSError *error;
                    NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                    if (error) {
                      //解析出错
                    }else{
                        NSDictionary * MessaDic = resultdic[@"message"];
                        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                        [NewDic setValue:@"1" forKey:@"mine"];
                        [weakSelf.MainDataArr addObject:NewDic];
                        [weakSelf.MainTableView reloadData];
                        if (weakSelf.MainDataArr.count >0) {
                            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:weakSelf.MainDataArr.count - 1 inSection:0];
                            [weakSelf.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                        }
                    }
                }else {
                    [MBProgressHUD an_showMessage:resDic[@"res"] toView:weakSelf.view];
                }
            } failure:^(NSError * _Nonnull error) {
            }];
        };
        [_recordView present];
    }else if (Btn.tag == 2){//推书
        DynamicChooseBookViewController *BookVC = [[DynamicChooseBookViewController alloc]init];
        BookVC.ChooseBookType = @"One";
        BookVC.clickSelectBookBlock = ^(NSDictionary * _Nonnull BookDic) {
//            self.BookView.hidden = NO;
//
//            self.BookID = [NSString stringWithFormat:@"%@",BookDic[@"BookId"]];
//            self.BookNameLab.text = [NSString stringWithFormat:@"%@",BookDic[@"BookName"]];
//            self.BookRemakeLab.text = [NSString stringWithFormat:@"%@",BookDic[@"BookRemark"]];
//            [self.BookCoverImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",BookDic[@"BookCover"]] placeHolder:nil];
            
            [HttpTools MessBookWithParams:@{@"id":self.userId, @"bid":[NSString stringWithFormat:@"%@",BookDic[@"BookId"]]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
                    NSError *error;
                    NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                    if (error) {
                      //解析出错
                    }else{
                        NSDictionary * MessaDic = resultdic[@"message"];
                        NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                        [NewDic setValue:@"1" forKey:@"mine"];
                        [self.MainDataArr addObject:NewDic];
                        [self.MainTableView reloadData];
                        if (self.MainDataArr.count >0) {
                            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                            [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                        }
                    }
                } else {
                    [MBProgressHUD an_showMessage:Localized(@"MessageFaSongShiBaiTitle", nil) toView:self.view];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
            }];
        };
        [self.navigationController pushViewController:BookVC animated:YES];
    }else if (Btn.tag == 3){
        
    }
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    if (self.NametextF.text.length>0) {
        NSString * Text = self.NametextF.text;
        self.NametextF.text = @"";
        
        NSTimeInterval Nowtime = [[NSDate date] timeIntervalSince1970];// *1000 是精确到毫秒，不乘就是精确到秒
        NSString *NowtimeStr = [NSString stringWithFormat:@"%.0f", Nowtime];
        NSDictionary * NewSendDic = @{@"avatar":[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].avatar],
                                      @"content":Text,
                                      @"extra":@"",
                                      @"fid":@"缓存临时id",
                                      @"isremind":@"0",
                                      @"istop":@"0",
                                      @"listid":@"缓存临时id",
                                      @"messid":@"缓存临时id",
                                      @"messurl":@"https://mess.dlxk.com/",
                                      @"nick":[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].nick],
                                      @"posted":NowtimeStr,
                                      @"type":@"0",
                                      @"mine":@"1"
        };
        [self.MainDataArr addObject:NewSendDic];
        [self.MainTableView reloadData];
        if (self.MainDataArr.count >0) {
            NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
            [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        }
        
        [HttpTools MessSendtoWithParams:@{@"tid":self.userId, @"content":Text} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
//                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@成功", NSLocalizedStringForKey(@"commentDetailsComposeTitle", nil)] toView:self.view];
                NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
                NSError *error;
                NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                if (error) {
                  //解析出错
                }else{
                    NSDictionary * MessaDic = resultdic[@"message"];
                    NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                    [NewDic setValue:@"1" forKey:@"mine"];
                    
                    [self.MainDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                        if ([NewSendDic isEqual:obj]) {
                            [self.MainDataArr replaceObjectAtIndex:idx withObject:NewDic];
                            *stop = YES;
                        }
                    }];
                
//                    [self.MainDataArr addObject:NewDic];
                    [self.MainTableView reloadData];
                    if (self.MainDataArr.count >0) {
                        NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                        [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                    }
                }
            } else {
                [MBProgressHUD an_showMessage:Localized(@"MessageFaSongShiBaiTitle", nil) toView:self.view];
                NSMutableDictionary * SBDic = [[NSMutableDictionary alloc]initWithDictionary:NewSendDic];
                [SBDic setValue:@"发送失败临时id" forKey:@"fid"];
                [SBDic setValue:@"发送失败临时id" forKey:@"listid"];
                [SBDic setValue:@"发送失败临时id" forKey:@"messid"];
                [self.MainDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                    if ([NewSendDic isEqual:obj]) {
                        [self.MainDataArr replaceObjectAtIndex:idx withObject:SBDic];
                        *stop = YES;
                    }
                }];
                [self.MainTableView reloadData];
                if (self.MainDataArr.count >0) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                }
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
            NSMutableDictionary * SBDic = [[NSMutableDictionary alloc]initWithDictionary:NewSendDic];
            [SBDic setValue:@"发送失败临时id" forKey:@"fid"];
            [SBDic setValue:@"发送失败临时id" forKey:@"listid"];
            [SBDic setValue:@"发送失败临时id" forKey:@"messid"];
            [self.MainDataArr enumerateObjectsUsingBlock:^(NSDictionary * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if ([NewSendDic isEqual:obj]) {
                    [self.MainDataArr replaceObjectAtIndex:idx withObject:SBDic];
                    *stop = YES;
                }
            }];
            [self.MainTableView reloadData];
            if (self.MainDataArr.count >0) {
                NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
            }
        }];
    }
    return YES;
}

- (void)SendBooKMessage:(NSDictionary *)BookDic{
    
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [NSMutableArray array];
    }
    return _MainDataArr;
}

- (UIView *)LuYinView {
    if (!_LuYinView) {
        _LuYinView = [[UIView alloc] initWithFrame:CGRectMake(LL_ScreenWidth/2.0-75, screenHeight/2.0 - 75, 150, 150)];
        _LuYinView.alpha = 0.8;
        _LuYinView.backgroundColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:1.0];
        _LuYinView.layer.cornerRadius = 10;
        _LuYinView.layer.masksToBounds = YES;
        
        _LuYinImgView = [[UIImageView alloc]init];
        _LuYinImgView.frame = CGRectMake(57, 23, 36, 55);
        [_LuYinView addSubview:_LuYinImgView];
        
        _LuYinSCLab = [[UILabel alloc]init];
        _LuYinSCLab.frame = CGRectMake(0, 90, 150, 20);
        _LuYinSCLab.textAlignment = 1;
        _LuYinSCLab.textColor = [UIColor whiteColor];
        _LuYinSCLab.font = kFont(14);
        [_LuYinView addSubview:_LuYinSCLab];
        
        _LuYinTipsLab= [[UILabel alloc]init];
        _LuYinTipsLab.frame = CGRectMake(0, 116, 150, 20);
        _LuYinTipsLab.textAlignment = 1;
        _LuYinTipsLab.textColor = [UIColor whiteColor];
        _LuYinTipsLab.font = kFont(14);
        [_LuYinView addSubview:_LuYinTipsLab];
    }
    return _LuYinView;
}

#pragma mark 计时器相关
- (NSTimer *)timer{
    if (!_timer){
        _timer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(fire:) userInfo:nil repeats:YES];
    }
    return _timer;
}

- (void)fire:(NSTimer *)timer{
    self.LuYinTime += 1;
//    if(_LuYinTime >= 30){
//        [self stopTimer];
//    }
    if(_LuYinTime < 10){
        self.LuYinSCLab.text = [NSString stringWithFormat:@"0:0%.0f",_LuYinTime];
    }else if(_LuYinTime < 60){
        self.LuYinSCLab.text = [NSString stringWithFormat:@"0:%.0f",_LuYinTime];
    }else {
        self.LuYinSCLab.text = [NSString stringWithFormat:@"%d:%d",(int)_LuYinTime/60,(int)_LuYinTime%60];
    }
    
}

- (void)startTimer{
    [self.timer invalidate];
    self.timer = nil;
    self.LuYinTime = 0;
    [self.timer fire];
}

- (void)stopTimer{
    [self.timer invalidate];
    self.timer = nil;
}


- (UIButton *)maskBtn {
    if (_maskBtn == nil) {
        _maskBtn = [[UIButton alloc] init];
        _maskBtn.alpha = 1;
        _maskBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight);
        [_maskBtn addTarget:self action:@selector(maskBtnDidClick) forControlEvents:UIControlEventTouchUpInside];
    }
    return _maskBtn;
}

- (void)maskBtnDidClick {
    [self.maskBtn removeFromSuperview];
    [self.PopTanChuView removeFromSuperview];
}


- (UIView *)PopTanChuView {
    if (!_PopTanChuView) {
        _PopTanChuView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 240, 74)];
        _PopTanChuView.backgroundColor = [UIColor clearColor];

        _PopTanChuBGImgView = [[UIImageView alloc]init];
        _PopTanChuBGImgView.image = [UIImage imageNamed:@"Mess_bg_CellClickBg"];
        _PopTanChuBGImgView.frame = CGRectMake(0, 12, 240, 74);
        [_PopTanChuView addSubview:_PopTanChuBGImgView];
        
        _PopYSQBFView = [[UIView alloc]init];
        _PopYSQBFView.frame = CGRectMake(0, 12, 74, 44);
        [_PopTanChuView addSubview:_PopYSQBFView];
        
        UIImageView * Icon = [[UIImageView alloc]init];
        Icon.frame = CGRectMake(25, 10, 24, 24);
        Icon.image = [UIImage imageNamed:@"Mess_icon_YangShenQiBoFang"];
        [_PopYSQBFView addSubview:Icon];
        
        UILabel * TLab = [[UILabel alloc]init];
        TLab.text = Localized(@"扬声器播放", nil);
        TLab.textAlignment = 1;
        TLab.frame = CGRectMake(0, 37, 74, 17);
        TLab.font = kFont(12);
        TLab.textColor = [UIColor whiteColor];
        [_PopYSQBFView addSubview:TLab];
        
        UIButton *ClickBtn = [[UIButton alloc]init];
        ClickBtn.frame = CGRectMake(0, 0, 74, 64);
        [ClickBtn addTarget:self action:@selector(ClickYSQBFBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopYSQBFView addSubview:ClickBtn];
        
        _PopTingTongBFView = [[UIView alloc]init];
        _PopTingTongBFView.frame = CGRectMake(0, 12, 68, 44);
        [_PopTanChuView addSubview:_PopTingTongBFView];
        
        UIImageView * Icon2 = [[UIImageView alloc]init];
        Icon2.frame = CGRectMake(22, 10, 24, 24);
        Icon2.image = [UIImage imageNamed:@"Mess_icon_TingTongBoFang"];
        [_PopTingTongBFView addSubview:Icon2];
        
        UILabel * TLab2 = [[UILabel alloc]init];
        TLab2.text = Localized(@"听筒播放", nil);
        TLab2.textAlignment = 1;
        TLab2.frame = CGRectMake(0, 37, 68, 17);
        TLab2.font = kFont(12);
        TLab2.textColor = [UIColor whiteColor];
        [_PopTingTongBFView addSubview:TLab2];
        
        UIButton *ClickBtn2 = [[UIButton alloc]init];
        ClickBtn2.frame = CGRectMake(0, 0, 68, 64);
        [ClickBtn2 addTarget:self action:@selector(ClickTingTongBFBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopTingTongBFView addSubview:ClickBtn2];
        
        _PopFuZhiView = [[UIView alloc]init];
        _PopFuZhiView.frame = CGRectMake(0, 12, 38, 44);
        [_PopTanChuView addSubview:_PopFuZhiView];
        
        UIImageView * Icon3 = [[UIImageView alloc]init];
        Icon3.frame = CGRectMake(7, 10, 24, 24);
        Icon3.image = [UIImage imageNamed:@"Mess_icon_FuZhi"];
        [_PopFuZhiView addSubview:Icon3];
        
        UILabel * TLab3 = [[UILabel alloc]init];
        TLab3.text = Localized(@"复制", nil);
        TLab3.textAlignment = 1;
        TLab3.frame = CGRectMake(0, 37, 38, 17);
        TLab3.font = kFont(12);
        TLab3.textColor = [UIColor whiteColor];
        [_PopFuZhiView addSubview:TLab3];
        
        UIButton *ClickBtn3 = [[UIButton alloc]init];
        ClickBtn3.frame = CGRectMake(0, 0, 38, 64);
        [ClickBtn3 addTarget:self action:@selector(ClickFuZhiBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopFuZhiView addSubview:ClickBtn3];
        
        _PopShuanChuView = [[UIView alloc]init];
        _PopShuanChuView.frame = CGRectMake(0, 12, 38, 44);
        [_PopTanChuView addSubview:_PopShuanChuView];
        
        UIImageView * Icon4 = [[UIImageView alloc]init];
        Icon4.frame = CGRectMake(7, 10, 24, 24);
        Icon4.image = [UIImage imageNamed:@"Mess_icon_dele"];
        [_PopShuanChuView addSubview:Icon4];
        
        UILabel * TLab4 = [[UILabel alloc]init];
        TLab4.text = Localized(@"bookshelfshanchu", nil);
        TLab4.textAlignment = 1;
        TLab4.frame = CGRectMake(0, 37, 38, 17);
        TLab4.font = kFont(12);
        TLab4.textColor = [UIColor whiteColor];
        [_PopShuanChuView addSubview:TLab4];
    
        UIButton *ClickBtn4 = [[UIButton alloc]init];
        ClickBtn4.frame = CGRectMake(0, 0, 38, 64);
        [ClickBtn4 addTarget:self action:@selector(ClickShuanChuBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopShuanChuView addSubview:ClickBtn4];
        
        _PopCheHuiView = [[UIView alloc]init];
        _PopCheHuiView.frame = CGRectMake(0, 12, 38, 44);
        [_PopTanChuView addSubview:_PopCheHuiView];
        
        UIImageView * Icon5 = [[UIImageView alloc]init];
        Icon5.frame = CGRectMake(7, 10, 24, 24);
        Icon5.image = [UIImage imageNamed:@"Mess_icon_Chehui"];
        [_PopCheHuiView addSubview:Icon5];
        
        UILabel * TLab5 = [[UILabel alloc]init];
        TLab5.text = Localized(@"撤回", nil);
        TLab5.textAlignment = 1;
        TLab5.frame = CGRectMake(0, 37, 38, 17);
        TLab5.font = kFont(12);
        TLab5.textColor = [UIColor whiteColor];
        [_PopCheHuiView addSubview:TLab5];
        
        UIButton *ClickBtn5 = [[UIButton alloc]init];
        ClickBtn5.frame = CGRectMake(0, 0, 38, 64);
        [ClickBtn5 addTarget:self action:@selector(ClickCheHuiBtn) forControlEvents:UIControlEventTouchUpInside];
        [_PopCheHuiView addSubview:ClickBtn5];
    }
    return _PopTanChuView;
}

#pragma mark - WebSocketManagerDelegate
- (void)WebSocketXiaoxi:(NSNotification *)noti{
    NSString * string = noti.object;
    NSData *jsonData = [string dataUsingEncoding:NSUTF8StringEncoding];
    NSError *error;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
    if (error) {
      //解析出错
    }else{
        if ([dic[@"type"] isEqualToString:@"detail"]) {
            NSLog(@"Detail   NewMessageDetail%@",dic);
            NSDictionary * MessaDic = dic[@"message"];
            if ([[NSString stringWithFormat:@"%@",MessaDic[@"fid"]] isEqualToString:self.userId]) {
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                [NewDic setValue:@"0" forKey:@"mine"];
                [self.MainDataArr addObject:NewDic];
                [self.MainTableView reloadData];
                if (self.MainDataArr.count >0) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                }
                NSError *error = nil;
                NSData *jsonData = [NSJSONSerialization dataWithJSONObject:@{@"tid":[NSString stringWithFormat:@"%@",MessaDic[@"fid"]]} options:NSJSONWritingPrettyPrinted error:&error];
                NSString *jsonString = @"";
                if (!jsonData) {
                    NSLog(@"%@",error);
                }else{
                    jsonString = [[NSString alloc]initWithData:jsonData encoding:NSUTF8StringEncoding];
                }
                [[WebSocketManager shared] sendDataToServer:jsonString];
            }
        }
    }
}

#pragma mark - ChatToolBarAudioDelegate
- (void)DPAudioRecordingFinishWithData:(NSData *)audioData withBodyString:(NSString *)body
{
    [self stopTimer];
    [self.LuYinView removeFromSuperview];
//    alertLabel.text = @"等待开始";
//    AudioModel *model = [[AudioModel alloc]init];
//    model.audioData = audioData;
//    model.duration = body;
//    [dataSource addObject:model];
//    [myTableView reloadData];
    NSLog(@"发送amr格式的data数据%@给服务器或存储,以及消息内容,可以是音频时长",audioData);
    NSMutableDictionary *params = [NSMutableDictionary dictionary];
    [params setObject:audioData forKey:@"vidDa"];
    [params setObject:body forKey:@"extar"];
    [params setObject:self.userId forKey:@"id"];
    [HttpTools MessVoiceWithParams:params success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
            NSError *error;
            NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
            if (error) {
              //解析出错
            }else{
                NSDictionary * MessaDic = resultdic[@"message"];
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                [NewDic setValue:@"1" forKey:@"mine"];
                [self.MainDataArr addObject:NewDic];
                [self.MainTableView reloadData];
                if (self.MainDataArr.count >0) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                }
            }
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}
- (void)DPAudiogestureRecognizer:(NSString *)reason
{
    if ([reason isEqualToString:@"划到界面内"]) {
        _LuYinImgView.frame = CGRectMake(57, 23, 36, 55);
        _LuYinSCLab.frame = CGRectMake(0, 90, 150, 20);
        _LuYinTipsLab.frame = CGRectMake(0, 116, 150, 20);
        _LuYinImgView.image = [UIImage imageNamed:@"Mess_icon_LZVoice"];
        _LuYinTipsLab.text = Localized(@"手指上滑，取消发送", nil);
        _LuYinTipsLab.textColor = [UIColor whiteColor];
        _LuYinSCLab.hidden = NO;
    }else{
        _LuYinImgView.frame = CGRectMake(45, 27, 60, 60);
        _LuYinSCLab.frame = CGRectMake(0, 90, 150, 20);
        _LuYinTipsLab.frame = CGRectMake(0, 116, 150, 20);
        _LuYinImgView.image = [UIImage imageNamed:@"Mess_icon_YuyingQuXiao"];
        _LuYinTipsLab.text = Localized(@"松开手指，取消发送", nil);
        _LuYinTipsLab.textColor = HexStringColor(@"#FF5252");
        _LuYinSCLab.hidden = YES;
    }
}
//开始录音
- (void)DPAudioStartRecording:(BOOL)isRecording
{
//    alertLabel.text = @"语音录入中";
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.LuYinView];
    self.LuYinView.frame = CGRectMake(LL_ScreenWidth/2.0-75, screenHeight/2.0 - 75, 150, 150);
    _LuYinImgView.frame = CGRectMake(57, 23, 36, 55);
    _LuYinSCLab.frame = CGRectMake(0, 90, 150, 20);
    _LuYinTipsLab.frame = CGRectMake(0, 116, 150, 20);
    _LuYinImgView.image = [UIImage imageNamed:@"Mess_icon_LZVoice"];
    _LuYinTipsLab.text = Localized(@"手指上滑，取消发送", nil);
    _LuYinTipsLab.textColor = [UIColor whiteColor];
    _LuYinSCLab.hidden = NO;
    [self startTimer];
}

- (void)DPAudioRecordingFail:(NSString *)reason
{
    [self stopTimer];
    [self.LuYinView removeFromSuperview];
    if ([reason isEqualToString:@"用户取消发送"]) {
        
    }

}

- (void)DPAudioSpeakPower:(float)power
{
    //需要时打开
//    [progressView setProgress:power animated:YES];
    NSLog(@"%f",power);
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
    imagePickerVc.allowPickingVideo = YES;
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
    // 设置竖屏下的裁剪尺寸
    NSInteger left = 0;
    NSInteger widthwidth = self.view.frame.size.width;
    double widthHeight = self.view.frame.size.width/16.0*9.0;
    NSInteger top = (self.view.frame.size.height - widthHeight) / 2;
    imagePickerVc.cropRect = CGRectMake(left, top, widthwidth, widthHeight);
    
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
                imagePicker.allowCrop = YES;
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
    [params setObject:self.userId forKey:@"id"];
    [HttpTools MessPicWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
            NSError *error;
            NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
            if (error) {
              //解析出错
            }else{
                NSDictionary * MessaDic = resultdic[@"message"];
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                [NewDic setValue:@"1" forKey:@"mine"];
                [self.MainDataArr addObject:NewDic];
                [self.MainTableView reloadData];
                if (self.MainDataArr.count >0) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                }
            }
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
    [params setObject:self.userId forKey:@"id"];
    [HttpTools MessPicWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
            NSError *error;
            NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
            if (error) {
              //解析出错
            }else{
                NSDictionary * MessaDic = resultdic[@"message"];
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                [NewDic setValue:@"1" forKey:@"mine"];
                [self.MainDataArr addObject:NewDic];
                [self.MainTableView reloadData];
                if (self.MainDataArr.count >0) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                }
            }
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
    [params setObject:self.userId forKey:@"id"];
    [HttpTools MessPicWithParams:params success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
            NSError *error;
            NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
            if (error) {
              //解析出错
            }else{
                NSDictionary * MessaDic = resultdic[@"message"];
                NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                [NewDic setValue:@"1" forKey:@"mine"];
                [self.MainDataArr addObject:NewDic];
                [self.MainTableView reloadData];
                if (self.MainDataArr.count >0) {
                    NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                    [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                }
            }
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

// 如果用户选择了一个视频且allowPickingMultipleVideo是NO，下面的代理方法会被执行
// 如果allowPickingMultipleVideo是YES，将会调用imagePickerController:didFinishPickingPhotos:sourceAssets:isSelectOriginalPhoto:
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingVideo:(UIImage *)coverImage sourceAssets:(PHAsset *)asset{
    [[TZImageManager manager] getVideoOutputPathWithAsset:asset presetName:AVAssetExportPresetHighestQuality success:^(NSString *outputPath) {
        NSData *vidDa = [NSData dataWithContentsOfURL:[NSURL fileURLWithPath:outputPath]];
        if (vidDa.length/1024/1024 >100) { // video size is more than 100 M
            // code goes here
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"视频超过100M", nil) toView:self.view];
            return;
        }
        if (vidDa == nil){
            return;
        }
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        [params setObject:vidDa forKey:@"vidDa"];
        [params setObject:coverImage forKey:@"coverImage"];
        [params setObject:self.userId forKey:@"id"];
        [HttpTools MessVideoWithParams:params success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
                NSError *error;
                NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                if (error) {
                  //解析出错
                }else{
                    NSDictionary * MessaDic = resultdic[@"message"];
                    NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                    [NewDic setValue:@"1" forKey:@"mine"];
                    [self.MainDataArr addObject:NewDic];
                    [self.MainTableView reloadData];
                    if (self.MainDataArr.count >0) {
                        NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                        [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                    }
                }
            }else {
                [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    } failure:^(NSString *errorMessage, NSError *error) {
            //【再次导出视频】导出视频失败后，再次低质量导出一次，防止出现特殊有毒视频导出失败：AVAssetExportPresetLowQuality
            [[TZImageManager manager] getVideoOutputPathWithAsset:asset presetName:AVAssetExportPresetLowQuality success:^(NSString *outputPath) {
                NSData *vidDa = [NSData dataWithContentsOfURL:[NSURL URLWithString:outputPath]];
                if (vidDa.length/1024/1024 >100) { // video size is more than 100 M
                    // code goes here
                    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"视频超过100M", nil) toView:self.view];
                    return;
                }
                NSMutableDictionary *params = [NSMutableDictionary dictionary];
                [params setObject:vidDa forKey:@"vidDa"];
                [params setObject:coverImage forKey:@"coverImage"];
                [params setObject:self.userId forKey:@"id"];
                [HttpTools MessVideoWithParams:params success:^(id  _Nonnull json) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        NSData *jsonData = [[NSString stringWithFormat:@"%@",resDic[@"result"]] dataUsingEncoding:NSUTF8StringEncoding];
                        NSError *error;
                        NSDictionary *resultdic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
                        if (error) {
                          //解析出错
                        }else{
                            NSDictionary * MessaDic = resultdic[@"message"];
                            NSMutableDictionary * NewDic = [[NSMutableDictionary alloc]initWithDictionary:MessaDic];
                            [NewDic setValue:@"1" forKey:@"mine"];
                            [self.MainDataArr addObject:NewDic];
                            [self.MainTableView reloadData];
                            if (self.MainDataArr.count >0) {
                                NSIndexPath *lastPath = [NSIndexPath indexPathForRow:self.MainDataArr.count - 1 inSection:0];
                                [self.MainTableView scrollToRowAtIndexPath:lastPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
                            }
                        }
                    }else {
                        [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
                }];
             } failure:^(NSString *errorMessage, NSError *error) {
                 [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"视频导出失败", nil) toView:self.view];
           }];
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

#pragma mark - 对文件重命名
/**
 对文件重命名

 @param filePath 旧路径
 @return 新路径
 */
- (NSString *)p_setupFileRename:(NSString *)filePath {
    
    NSString *lastPathComponent = [NSString new];
    //获取文件名： 视频.MP4
    lastPathComponent = [filePath lastPathComponent];
    //获取后缀：MP4
    NSString *pathExtension = [filePath pathExtension];
    //用传过来的路径创建新路径 首先去除文件名
    NSString *pathNew = [filePath stringByReplacingOccurrencesOfString:lastPathComponent withString:@""];
    //然后拼接新文件名：新文件名为当前的：年月日时分秒 yyyyMMddHHmmss
    NSString *moveToPath = [NSString stringWithFormat:@"%@.%@",pathNew,pathExtension];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    //通过移动该文件对文件重命名
    BOOL isSuccess = [fileManager moveItemAtPath:filePath toPath:moveToPath error:nil];
    if (isSuccess) {
        NSLog(@"rename success");
    }else{
        NSLog(@"rename fail");
    }
    
    return moveToPath;
}

#pragma mark - 撤回消息
- (void)RecallMessWithMessid:(NSString *)ID{
    //数据未刷新的情况下 撤回可以重新编辑 退出了就不行
    [HttpTools MessRecallWithParams:@{@"messid":ID} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {

            [self.MainTableView reloadData];
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

#pragma mark - 删除消息
- (void)DeleteMessWithMessid:(NSString *)ID{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools MessDeloneWithParams:@{@"id":ID} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {

            [self.MainTableView reloadData];
        }else {
            [MBProgressHUD an_showMessage:resDic[@"res"] toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}


//{
//    avatar = "https://avatar.dlxk.com/9e/1b/bd/9e1bbda89da498952d805127d8e1651c.jpg";
//    extra = "240,240";
//    messid = 87039;
//    msg = "";
//    result = "{\"type\":\"detail\",\"message\":{\"messid\":\"87039\",\"messurl\":\"https:\\/\\/mess.dlxk.com\\/\",\"fid\":70694,\"listid\":null,\"content\":\"cb\\/6a\\/e1\\/cb6ae13910f1d58b6d5b1c7190101eff.jpg\",\"type\":1,\"istop\":0,\"isremind\":0,\"extra\":\"240,240\",\"posted\":1637654530,\"avatar\":\"https:\\/\\/avatar.dlxk.com\\/9e\\/1b\\/bd\\/9e1bbda89da498952d805127d8e1651c.jpg\",\"nick\":\"lmflmflmflmf\"}}";
//    st = 200;
//    uid = 70694;
//}

//本地url获取第一帧
- (UIImage *)BenDiShahe_getVideoThumbnail:(NSString *)filePath
{
    NSURL *sourceURL = [NSURL fileURLWithPath:filePath];
    AVAsset *asset = [AVAsset assetWithURL:sourceURL];
    AVAssetImageGenerator *imageGenerator = [[AVAssetImageGenerator alloc]initWithAsset:asset];
    imageGenerator.appliesPreferredTrackTransform = YES;
    CMTime time = CMTimeMake(0, 1);
    NSError *error;
    CGImageRef imageRef = [imageGenerator copyCGImageAtTime:time actualTime:NULL error:&error];
    UIImage *thumbnail = [UIImage imageWithCGImage:imageRef];
    CGImageRelease(imageRef);  // CGImageRef won't be released by ARC
    return thumbnail;
}
@end
