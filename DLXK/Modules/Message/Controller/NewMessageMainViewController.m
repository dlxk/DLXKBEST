//
//  NewMessageMainViewController.m
//  DLXK
//
//  Created by dlxk on 2021/10/29.
//

#import "NewMessageMainViewController.h"
#import <UserNotifications/UserNotifications.h>

#import "NewFocusOnViewController.h"
#import "GiveLikeAndAtViewController.h"

#import "CreateNewSessionViewController.h"

#import "MessageListTableViewCell.h"
#import "NewMessageDetailViewController.h"

#import "WebSocketManager.h"
#import "UITabBar+badge.h"
#define WEAKSELF typeof(self) __weak weakSelf = self
#define STRONGSELF typeof(weakSelf) __strong strongSelf = weakSelf
@interface NewMessageMainViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UIButton *NAddMessageBtn;
@property (nonatomic, strong) UIButton *NCleanBtn;

@property (nonatomic, strong) UIView *MessageTableHeadView;
@property (nonatomic, strong) UIView *OpenTZView;
@property (nonatomic, strong) UILabel *ZanNumLab;
@property (nonatomic, strong) UILabel *HuiFuNumLab;
@property (nonatomic, strong) UILabel *ATNumLab;
@property (nonatomic, strong) UITableView *MessageTableView;
@property (nonatomic, strong) NSMutableArray *MessageDataArr;
@property (nonatomic, assign) NSInteger MessageTablePage;

@property (nonatomic, strong) UIView *ZanView;
@property (nonatomic, strong) UIView *HuiFuView;
@property (nonatomic, strong) UIView *ATNumView;

@property (nonatomic, strong) UIButton *maskBtn;
@property (nonatomic, assign) int IsNight;
@end

@implementation NewMessageMainViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [(NavigationViewController *)(self.navigationController) UpdateColor];
    [self ChangeLanguage];
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        self.MessageDataArr = [[NSMutableArray alloc]init];
        [self.MessageTableView reloadData];
    }else{
        [self loadRecordData];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
//    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)PushOpenXiaoxi:(NSNotification *)noti{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        self.MessageDataArr = [[NSMutableArray alloc]init];
        [self.MessageTableView reloadData];
        [self presentPopupWindowLoginPage];
    }else{
        [self loadRecordData];
    }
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
        NewTab.selectedIndex = 3;
        [UIApplication sharedApplication].delegate.window.rootViewController = NewTab;
    }
}
- (void)viewDidLoad {
    [super viewDidLoad];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(PushOpenXiaoxi:) name:@"PushOpenXiaoxi" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(WebSocketXiaoxi:) name:@"PushWebSocketXiaoxi" object:nil];
    self.view.backgroundColor = [UIColor whiteColor];
    
    UILabel * XXLab = [[UILabel alloc]init];
    XXLab.frame = CGRectMake(18, LL_StatusBarHeight, 100, 44);
    XXLab.font = BoldFont(20);
    XXLab.textColor = HexStringColor(@"#333333");
    XXLab.text = Localized(@"tabbarXiaoXi", nil);
    [self.view addSubview:XXLab];
    
    self.NCleanBtn = [[UIButton alloc]init];
    self.NCleanBtn.frame = CGRectMake(LL_ScreenWidth-28-55, LL_StatusBarHeight+8, 28, 28);
    [self.NCleanBtn setImage:[UIImage imageNamed:@"Message_icon_NClean"] forState:UIControlStateNormal];
    [self.NCleanBtn addTarget:self action:@selector(ClickCleanBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NCleanBtn];
    
    self.NAddMessageBtn = [[UIButton alloc]init];
    self.NAddMessageBtn.frame = CGRectMake(LL_ScreenWidth-28-18, LL_StatusBarHeight+8, 28, 28);
    [self.NAddMessageBtn setImage:[UIImage imageNamed:@"Message_icon_XZHH"] forState:UIControlStateNormal];
    [self.NAddMessageBtn addTarget:self action:@selector(ClickCreateNewBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.NAddMessageBtn];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        XXLab.textColor = HexStringColor(@"#FFFFFF");
        [self.NCleanBtn setImage:[UIImage imageNamed:@"Message_icon_NClean_Dark"] forState:UIControlStateNormal];
        [self.NAddMessageBtn setImage:[UIImage imageNamed:@"Message_icon_XZHH_Dark"] forState:UIControlStateNormal];
        self.IsNight = 1;
    }else{
        self.IsNight = 0;
    }
    [self buildUI];
    [self seeCurrentNotificationStatus];

    // Do any additional setup after loading the view.
}

- (void)WebSocketXiaoxi:(NSNotification *)noti{
    NSString * string = noti.object;
    NSData *jsonData = [string dataUsingEncoding:NSUTF8StringEncoding];
    NSError *error;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&error];
    if (error) {
      //解析出错
    }else{
        if ([dic[@"type"] isEqualToString:@"detail"]) {
            NSLog(@"ListVC    NewMessageDetail%@",dic);
            [self.tabBarController.tabBar showBadgeOnItemIndex:3];
            NSDictionary * MessaDic = dic[@"message"];
            
            NSMutableArray * NewZDListArr = [[NSMutableArray alloc]init];
            NSMutableArray * NewListArr = [[NSMutableArray alloc]init];
            NSMutableDictionary * newDic = [[NSMutableDictionary alloc]init];
            
            for (int i = 0; i<self.MessageDataArr.count; i++) {
                NSDictionary * MessageListDic = self.MessageDataArr[i];
                if ([[NSString stringWithFormat:@"%@",MessaDic[@"fid"]] isEqualToString:[NSString stringWithFormat:@"%@",MessageListDic[@"tid"]]]) {
                    newDic = [[NSMutableDictionary alloc]initWithDictionary:MessageListDic];
                    [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"avatar"]] forKey:@"avatar"];
                    if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"-1"]) {//撤回
                        [newDic setValue:@"撤回了一条消息" forKey:@"content"];
                    }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"1"]) {//pic
                        [newDic setValue:@"[图片]" forKey:@"content"];
                    }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"2"]) {//录音
                        [newDic setValue:@"[语音]" forKey:@"content"];
                    }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"3"]) {//video
                        [newDic setValue:@"[视频]" forKey:@"content"];
                    }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"4"]) {//book
                        [newDic setValue:[NSString stringWithFormat:@"[推荐好书%@]",MessaDic[@"binfo"][@"title"]] forKey:@"content"];
                    }else {
                        [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"content"]] forKey:@"content"];
                    }
                    [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"listid"]] forKey:@"id"];
                    [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"isremind"]] forKey:@"isremind"];
                    [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"istop"]] forKey:@"istop"];
                    [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"nick"]] forKey:@"nick"];
                    [newDic setValue:[[NSString stringWithFormat:@"%@",MessaDic[@"posted"]] getShowStrFromTimeStamp] forKey:@"posted"];
                    [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"fid"]] forKey:@"tid"];
                    
                    [newDic setValue:[NSString stringWithFormat:@"%d",[MessageListDic[@"new"] intValue]+1] forKey:@"new"];
                }else{
                    if ([MessageListDic[@"istop"] intValue]==1) {
                        [NewZDListArr addObject:MessageListDic];
                    }else{
                        [NewListArr addObject:MessageListDic];
                    }
                }
            }
            if ([newDic allKeys].count>0) {
                //原列表有
                self.MessageDataArr = [[NSMutableArray alloc]init];
                if ([newDic[@"istop"] intValue]==1) {
                    [self.MessageDataArr addObject:newDic];
                    [self.MessageDataArr addObjectsFromArray:NewZDListArr];
                    [self.MessageDataArr addObjectsFromArray:NewListArr];
                }else{
                    [self.MessageDataArr addObjectsFromArray:NewZDListArr];
                    [self.MessageDataArr addObject:newDic];
                    [self.MessageDataArr addObjectsFromArray:NewListArr];
                }
                [self.MessageTableView reloadData];
            }else{
                //原列表没有
                [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"avatar"]] forKey:@"avatar"];
                
                if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"-1"]) {//撤回
                    [newDic setValue:@"撤回了一条消息" forKey:@"content"];
                }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"1"]) {//pic
                    [newDic setValue:@"[图片]" forKey:@"content"];
                }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"2"]) {//录音
                    [newDic setValue:@"[语音]" forKey:@"content"];
                }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"3"]) {//video
                    [newDic setValue:@"[视频]" forKey:@"content"];
                }else if ([[NSString stringWithFormat:@"%@",MessaDic[@"type"]] isEqualToString:@"4"]) {//book
                    [newDic setValue:[NSString stringWithFormat:@"[推荐好书%@]",MessaDic[@"binfo"][@"title"]] forKey:@"content"];
                }else {
                    [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"content"]] forKey:@"content"];
                }
                [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"listid"]] forKey:@"id"];
                [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"isremind"]] forKey:@"isremind"];
                [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"istop"]] forKey:@"istop"];
                [newDic setValue:@"1" forKey:@"new"];
                [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"nick"]] forKey:@"nick"];
                [newDic setValue:[[NSString stringWithFormat:@"%@",MessaDic[@"posted"]] getShowStrFromTimeStamp] forKey:@"posted"];
                [newDic setValue:[NSString stringWithFormat:@"%@",MessaDic[@"fid"]] forKey:@"tid"];
                
                self.MessageDataArr = [[NSMutableArray alloc]init];
                if ([newDic[@"istop"] intValue]==1) {
                    [self.MessageDataArr addObject:newDic];
                    [self.MessageDataArr addObjectsFromArray:NewZDListArr];
                    [self.MessageDataArr addObjectsFromArray:NewListArr];
                }else{
                    [self.MessageDataArr addObjectsFromArray:NewZDListArr];
                    [self.MessageDataArr addObject:newDic];
                    [self.MessageDataArr addObjectsFromArray:NewListArr];
                }
                [self.MessageTableView reloadData];
            }

        }
    }
}

- (void)ClickCleanBtn{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentLoginPage];
        return;
    }
    UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
    [keyWin addSubview:self.maskBtn];
    
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"确定清除所有未读消息？", nil) message:nil preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        [self maskBtnDidClick];
    }];
    [cancel setValue:HexStringColor(@"#333333") forKey:@"titleTextColor"];

    UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        [self maskBtnDidClick];
        [HttpTools POSTRemindClearWithParams:@{} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                self.ZanView.hidden = YES;
                self.ATNumView.hidden = YES;
                self.HuiFuView.hidden = YES;
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }];
    [ok setValue:HexStringColor(@"#FF544C") forKey:@"titleTextColor"];
    
    [alertController addAction:ok];
    [alertController addAction:cancel];
    [self presentViewController:alertController animated:YES completion:nil];
}

- (void)ClickCreateNewBtn{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentLoginPage];
        return;
    }
    CreateNewSessionViewController *centerVc = [[CreateNewSessionViewController alloc] init];
    [self.navigationController pushViewController:centerVc animated:YES];
}

- (void)buildUI{
    self.MessageTableHeadView = [[UIView alloc]init];//153 40 113
    self.MessageTableHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 153);
    self.MessageTableHeadView.backgroundColor = [UIColor whiteColor];
    
    self.OpenTZView = [[UIView alloc]init];
    self.OpenTZView.backgroundColor = [UIColor colorWithRed:255/255.0 green:84/255.0 blue:76/255.0 alpha:0.06];
    self.OpenTZView.frame = CGRectMake(0, 0, LL_ScreenWidth, 40);
    [self.MessageTableHeadView addSubview:self.OpenTZView];
    
    UILabel * kqtipsLab = [[UILabel alloc]init];
    kqtipsLab.frame = CGRectMake(18, 0, LL_ScreenWidth, 40);
    kqtipsLab.textColor = HexStringColor(@"#FF544C");
    kqtipsLab.text = Localized(@"开启推送通知，及时查收消息", nil);
    kqtipsLab.font = kFont(12);
    [self.OpenTZView addSubview:kqtipsLab];
    
    UIButton * OpenBtn = [[UIButton alloc]init];
    OpenBtn.frame = CGRectMake(LL_ScreenWidth-40-43, 9, 40, 22);
    [OpenBtn setTitle:Localized(@"开启", nil) forState:UIControlStateNormal];
    [OpenBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    OpenBtn.titleLabel.font = kFont(11);
    OpenBtn.backgroundColor = HexStringColor(@"#FF544C");
    OpenBtn.layer.cornerRadius = 11;
    OpenBtn.layer.masksToBounds = YES;
    [OpenBtn addTarget:self action:@selector(ClickOpenTZ) forControlEvents:UIControlEventTouchUpInside];
    [self.OpenTZView addSubview:OpenBtn];
    
    UIButton *closeOpenBtn = [[UIButton alloc]init];
    closeOpenBtn.frame = CGRectMake(LL_ScreenWidth-18-17, 11.5, 17, 17);
    [closeOpenBtn setImage:[UIImage imageNamed:@"Message_icon_CloseOpenTZView"] forState:UIControlStateNormal];
    [closeOpenBtn addTarget:self action:@selector(ClickcloseOpen) forControlEvents:UIControlEventTouchUpInside];
    [self.OpenTZView addSubview:closeOpenBtn];
    
    UIView * KJView = [[UIView alloc]init];
    [self.MessageTableHeadView addSubview:KJView];
    [KJView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.OpenTZView.bottom);
        make.left.equalTo(self.OpenTZView);
        make.width.equalTo(LL_ScreenWidth);
        make.height.equalTo(113);
    }];
    
    NSArray *imgnamearr1 = @[@"Message_icon_DZ",@"Message_icon_XZGZ",@"Message_icon_AT",@"Message_icon_HFWD"];
    
    NSArray *labelnamearr1 = @[Localized(@"赞", nil),Localized(@"新增关注", nil),Localized(@"@我的", nil),Localized(@"回复我的", nil)];

    for (int i = 0; i<4; i++) {
        UIView * GNView = [[UIView alloc]init];
        GNView.frame = CGRectMake(i*(LL_ScreenWidth/4.0-7.5)+15, 0, LL_ScreenWidth/4.0-7.5, 113);
        [KJView addSubview:GNView];
        
        UIImageView * GNImgV = [[UIImageView alloc]init];
        GNImgV.contentMode = UIViewContentModeScaleAspectFit;
        GNImgV.image = [UIImage imageNamed:imgnamearr1[i]];
        [GNView addSubview:GNImgV];
        [GNImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(GNView).offset(22);
            make.centerX.equalTo(GNView);
            make.height.equalTo(46);
            make.width.equalTo(46);
        }];
        
        UILabel * CYGNLab = [[UILabel alloc]init];
        CYGNLab.frame = CGRectMake(0, 78, LL_ScreenWidth/4.0-7.5, 20);
        CYGNLab.text = labelnamearr1[i];
        CYGNLab.textColor = HexStringColor(@"#3C3C3C");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            CYGNLab.textColor = HexStringColor(@"#FFFFFF");
        }
        CYGNLab.font = kFont(14);
        CYGNLab.textAlignment = 1;
        [GNView addSubview:CYGNLab];
        
        if (i == 0) {
            self.ZanView = [[UIView alloc]init];
            self.ZanView.backgroundColor = [UIColor whiteColor];
//            self.ZanView.layer.cornerRadius = 6.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                self.ZanView.backgroundColor = HexStringColor(@"#1F1F1F");
//            }
            [GNView addSubview:self.ZanView];
            [self.ZanView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(17);
                make.left.equalTo(GNImgV).offset(33);
                make.height.equalTo(15);
                make.width.equalTo(25);
            }];
            UIBezierPath *ViewPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 25, 15)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(7.5, 7.5)];
            CAShapeLayer *ViewLayer = [[CAShapeLayer alloc] init];
            ViewLayer.frame = CGRectMake(0, 0, 25, 15);
            ViewLayer.path = ViewPath.CGPath;
            self.ZanView.layer.mask = ViewLayer;
            
            UIView * ZHEBGView = [[UIView alloc]init];
            ZHEBGView.backgroundColor = HexStringColor(@"#FF544C");
            ZHEBGView.frame = CGRectMake(1, 1, 23, 13);
            [self.ZanView addSubview:ZHEBGView];
            UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 23, 13)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(6.5, 6.5)];
            CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
            maskLayer.frame = CGRectMake(0, 0, 23, 13);
            maskLayer.path = maskPath.CGPath;
            ZHEBGView.layer.mask = maskLayer;
            
            self.ZanNumLab = [[UILabel alloc]init];
            self.ZanNumLab.textColor = HexStringColor(@"#FFFFFF");
            self.ZanNumLab.font = BoldFont(12);
            self.ZanNumLab.textAlignment = 1;
            self.ZanNumLab.frame = CGRectMake(0, 0, 25, 15);
            [self.ZanView addSubview:self.ZanNumLab];
            self.ZanNumLab.adjustsFontSizeToFitWidth = YES;
            
            self.ZanView.hidden = YES;
        }
        
        if (i == 2) {
            self.ATNumView = [[UIView alloc]init];
            self.ATNumView.backgroundColor = [UIColor whiteColor];
//            self.ATNumView.layer.cornerRadius = 6.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                self.ATNumView.backgroundColor = HexStringColor(@"#1F1F1F");
//            }
            [GNView addSubview:self.ATNumView];
            [self.ATNumView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(17);
                make.left.equalTo(GNImgV).offset(33);
                make.height.equalTo(15);
                make.width.equalTo(25);
            }];
            UIBezierPath *ViewPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 25, 15)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(7.5, 7.5)];
            CAShapeLayer *ViewLayer = [[CAShapeLayer alloc] init];
            ViewLayer.frame = CGRectMake(0, 0, 25, 15);
            ViewLayer.path = ViewPath.CGPath;
            self.ATNumView.layer.mask = ViewLayer;
            
            UIView * ZHEBGView = [[UIView alloc]init];
            ZHEBGView.backgroundColor = HexStringColor(@"#FF544C");
            ZHEBGView.frame = CGRectMake(1, 1, 23, 13);
            [self.ATNumView addSubview:ZHEBGView];
            UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 23, 13)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(6.5, 6.5)];
            CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
            maskLayer.frame = CGRectMake(0, 0, 23, 13);
            maskLayer.path = maskPath.CGPath;
            ZHEBGView.layer.mask = maskLayer;
            
            self.ATNumLab = [[UILabel alloc]init];
            self.ATNumLab.textColor = HexStringColor(@"#FFFFFF");
            self.ATNumLab.font = BoldFont(12);
            self.ATNumLab.textAlignment = 1;
            self.ATNumLab.frame = CGRectMake(0, 0, 25, 15);
            [self.ATNumView addSubview:self.ATNumLab];
            self.ATNumView.hidden = YES;
            self.ATNumLab.adjustsFontSizeToFitWidth = YES;
        }
        
        if (i == 3) {
            self.HuiFuView = [[UIView alloc]init];
            self.HuiFuView.backgroundColor = [UIColor whiteColor];
//            self.HuiFuView.layer.cornerRadius = 6.5;
//            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
//                self.HuiFuView.backgroundColor = HexStringColor(@"#1F1F1F");
//            }
            [GNView addSubview:self.HuiFuView];
            [self.HuiFuView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(GNView).offset(17);
                make.left.equalTo(GNImgV).offset(33);
                make.height.equalTo(15);
                make.width.equalTo(25);
            }];
            UIBezierPath *ViewPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 25, 15)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(7.5, 7.5)];
            CAShapeLayer *ViewLayer = [[CAShapeLayer alloc] init];
            ViewLayer.frame = CGRectMake(0, 0, 25, 15);
            ViewLayer.path = ViewPath.CGPath;
            self.HuiFuView.layer.mask = ViewLayer;
            
            UIView * ZHEBGView = [[UIView alloc]init];
            ZHEBGView.backgroundColor = HexStringColor(@"#FF544C");
            ZHEBGView.frame = CGRectMake(1, 1, 23, 13);
            [self.HuiFuView addSubview:ZHEBGView];
            UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 23, 13)   byRoundingCorners:UIRectCornerTopLeft|UIRectCornerTopRight|UIRectCornerBottomRight    cornerRadii:CGSizeMake(6.5, 6.5)];
            CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
            maskLayer.frame = CGRectMake(0, 0, 23, 13);
            maskLayer.path = maskPath.CGPath;
            ZHEBGView.layer.mask = maskLayer;
            
            self.HuiFuNumLab = [[UILabel alloc]init];
            self.HuiFuNumLab.textColor = HexStringColor(@"#FFFFFF");
            self.HuiFuNumLab.font = BoldFont(12);
            self.HuiFuNumLab.textAlignment = 1;
            self.HuiFuNumLab.frame = CGRectMake(0, 0, 25, 15);
            [self.HuiFuView addSubview:self.HuiFuNumLab];
            self.HuiFuView.hidden = YES;
            self.HuiFuNumLab.adjustsFontSizeToFitWidth = YES;
        }

        UIButton * ClickGNBtn = [[UIButton alloc]init];
        ClickGNBtn.frame = CGRectMake(0, 0, LL_ScreenWidth/4.0-7.5, 126);
        ClickGNBtn.tag = i;
        [ClickGNBtn addTarget:self action:@selector(ClickCY:) forControlEvents:UIControlEventTouchUpInside];
        [GNView addSubview:ClickGNBtn];
    }
    
    self.MessageTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight-kTabBarHeight) style:UITableViewStylePlain];
    self.MessageTableView.delegate = self;
    self.MessageTableView.dataSource = self;
    self.MessageTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MessageTableView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.MessageTableView];
    if (@available(iOS 15.0, *)) {
        _MessageTableView.sectionHeaderTopPadding = 0;
    }
    _MessageTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MessageTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MessageTableView.mj_footer resetNoMoreData];
        }
        [self loadRecordData];
    }];
//    _MessageTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
//        [self loadMoreRecordData];
//    }];
    MJRefreshAutoNormalFooter *Messagefooter = [[MJRefreshAutoNormalFooter alloc] init];
    Messagefooter.triggerAutomaticallyRefreshPercent = -20;
    [Messagefooter setRefreshingBlock:^{
        [self loadMoreRecordData];
    }];
    _MessageTableView.mj_footer = Messagefooter;
    self.MessageTableView.rowHeight = 73;
//    [self.MessageTableView setEditing:YES animated:YES];
    if (@available(iOS 11.0, *)) {
        self.MessageTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    // 1.调整(iOS7以上)表格分隔线边距
    if ([self.MessageTableView respondsToSelector:@selector(setSeparatorInset:)]) {
        self.MessageTableView.separatorInset = UIEdgeInsetsZero;
    }
    // 2.调整(iOS8以上)view边距(或者在cell中设置preservesSuperviewLayoutMargins,二者等效)
    if ([self.MessageTableView respondsToSelector:@selector(setLayoutMargins:)]) {
        self.MessageTableView.layoutMargins = UIEdgeInsetsZero;
    }
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.MessageTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MessageTableHeadView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    self.MessageTableView.tableHeaderView = self.MessageTableHeadView;
}

- (void)ClickOpenTZ{
    UIApplication *application = [UIApplication sharedApplication];
    
    if (@available(iOS 15.4, *)) {
        NSURL *url = [NSURL URLWithString:UIApplicationOpenNotificationSettingsURLString];
        if ([application canOpenURL:url]) {
            if ([application respondsToSelector:@selector(openURL:options:completionHandler:)]) {
                [application openURL:url options:@{} completionHandler:nil];
            } else {

            }
        }
    } else {
        NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        if ([application canOpenURL:url]) {
            if ([application respondsToSelector:@selector(openURL:options:completionHandler:)]) {
                [application openURL:url options:@{} completionHandler:nil];
            } else {
                
            }
        }
    }
}

- (void)ClickcloseOpen{
    self.MessageTableHeadView.frame = CGRectMake(0, 0, LL_ScreenWidth, 113);

    self.OpenTZView.frame = CGRectMake(0, 0, LL_ScreenWidth, 0);
    self.OpenTZView.hidden = YES;
    
    [self.MessageTableView reloadData];
}

#pragma mark ==========YES有权限  NO无权限==========
-(void)seeCurrentNotificationStatus{
    WEAKSELF;
     [[UNUserNotificationCenter currentNotificationCenter] getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings * _Nonnull settings) {
         STRONGSELF;
        if (settings.authorizationStatus == UNAuthorizationStatusDenied){
            // 没权限
            NSLog(@"无推送权限，弹窗处理");
            
        }else{
            [strongSelf pushNotifcationView];
        }
    }];
}
     
-(void)pushNotifcationView{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self ClickcloseOpen];
    });
}

- (void)ClickCY:(UIButton *)Btn{
    NSString *token = [UserDefaults objectForKey:kTokenKey];
    if (token.length == 0) {
        [self presentLoginPage];
        return;
    }
    if (Btn.tag == 0) {//点赞
        GiveLikeAndAtViewController *VC = [[GiveLikeAndAtViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        VC.VCType = @"赞";
        [self.navigationController pushViewController:VC animated:YES];
    }else if (Btn.tag == 1){//新增关注
        NewFocusOnViewController *VC = [[NewFocusOnViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        [self.navigationController pushViewController:VC animated:YES];
    }else if (Btn.tag == 2){//@我的
        GiveLikeAndAtViewController *VC = [[GiveLikeAndAtViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        VC.VCType = @"@我的";
        [self.navigationController pushViewController:VC animated:YES];
    }else if (Btn.tag == 3){//回复我的
        GiveLikeAndAtViewController *VC = [[GiveLikeAndAtViewController alloc]init];
        VC.hidesBottomBarWhenPushed = YES;
        VC.VCType = @"回复我的";
        [self.navigationController pushViewController:VC animated:YES];
    }
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if ([cell respondsToSelector:@selector(setLayoutMargins:)]) {
        [cell setLayoutMargins:UIEdgeInsetsZero];
    }
}

- (void)GetHeadNum{
    [HttpTools POSTRemindNewsWithParams:@{} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            if ([resDic[@"at"] intValue]>0) {
                self.ATNumLab.text = [NSString stringWithFormat:@"%@",resDic[@"at"]];
                self.ATNumView.hidden = NO;
            }else{
                self.ATNumView.hidden = YES;
            }
            if ([resDic[@"liked"] intValue]>0) {
                self.ZanNumLab.text = [NSString stringWithFormat:@"%@",resDic[@"liked"]];
                self.ZanView.hidden = NO;
            }else{
                self.ZanView.hidden = YES;
            }
            if ([resDic[@"reply"] intValue]>0) {
                self.HuiFuNumLab.text = [NSString stringWithFormat:@"%@",resDic[@"reply"]];
                self.HuiFuView.hidden = NO;
            }else{
                self.HuiFuView.hidden = YES;
            }
            if (([resDic[@"at"] intValue]+[resDic[@"liked"] intValue]+[resDic[@"reply"] intValue])>0) {
                [self.tabBarController.tabBar showBadgeOnItemIndex:3];
            }else{
                int XXnum = 0;
                for (int i = 0; i<self.MessageDataArr.count; i++) {
                    NSDictionary * MessageListDic = self.MessageDataArr[i];
                    if ([[NSString stringWithFormat:@"%@",MessageListDic[@"isremind"]] isEqualToString:@"1"]) {
                        
                    }else{
                        XXnum = XXnum + [MessageListDic[@"new"] intValue];
                    }
                }
                if (XXnum>0) {
                    [self.tabBarController.tabBar showBadgeOnItemIndex:3];
                }else{
                    [self.tabBarController.tabBar hideBadgeOnItemIndex:3];
                }
            }
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
    }];
}

- (void)loadRecordData{
    _MessageTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools MessListWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"data"];
            if (DataArr.count>0) {
                self.MessageDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                self.MessageTablePage += 1;
            }else{
                [self.MessageTableView.mj_footer endRefreshingWithNoMoreData];
            }
            [self.MessageTableView reloadData];
        }else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
        [self GetHeadNum];
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        if ([self.MessageTableView.mj_header isRefreshing]) {
            [self.MessageTableView.mj_header endRefreshing];
        }
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
    }];
}

- (void)loadMoreRecordData {
    //获取消息
    [HttpTools MessListWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_MessageTablePage]} success:^(id  _Nonnull json) {
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            NSArray * DataArr = resDic[@"data"];
            if (DataArr.count>0) {
                [self.MessageDataArr addObjectsFromArray:DataArr];
            }else{
                [self.MessageTableView.mj_footer endRefreshingWithNoMoreData];
            }
            [self.MessageTableView reloadData];
            if (DataArr.count == 0) {
                [self.MessageTableView.mj_footer endRefreshingWithNoMoreData];
            } else {
                self.MessageTablePage += 1;
                !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
            }
        } else {
            !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        !self.MessageTableView.mj_footer.isRefreshing?:[self.MessageTableView.mj_footer endRefreshing];
    }];
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MessageDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    MessageListTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[MessageListTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary *Dic = self.MessageDataArr[indexPath.row];
    cell.DataDic = Dic;
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 73;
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
    NSDictionary *Dic = self.MessageDataArr[indexPath.row];
    NewMessageDetailViewController *centerVc = [[NewMessageDetailViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",Dic[@"tid"]];
    centerVc.userName = [NSString stringWithFormat:@"%@",Dic[@"nick"]];
    [self.navigationController pushViewController:centerVc animated:YES];
}


//先要设Cell可编辑
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}
//设置进入编辑状态时，Cell不会缩进
- (BOOL)tableView: (UITableView *)tableView shouldIndentWhileEditingRowAtIndexPath:(NSIndexPath *)indexPath {
    return NO;
}
// 定义编辑样式
- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewCellEditingStyleDelete;
}
// 修改编辑按钮文字
- (NSString *)tableView:(UITableView *)tableView titleForDeleteConfirmationButtonForRowAtIndexPath:(NSIndexPath *)indexPath {
    return Localized(@"bookshelfshanchu", nil);
}
// 进入编辑模式，按下出现的编辑按钮后,进行删除操作
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {

    if (editingStyle == UITableViewCellEditingStyleDelete) {

    }
}

- (NSArray *)tableView:(UITableView *)tableView editActionsForRowAtIndexPath:(NSIndexPath *)indexPath{
    //添加一个删除按钮
    UITableViewRowAction *deleteAction = [UITableViewRowAction rowActionWithStyle:(UITableViewRowActionStyleDestructive) title:Localized(@"bookshelfshanchu", nil) handler:^(UITableViewRowAction *action, NSIndexPath *indexPath) {
        NSDictionary *Dic = self.MessageDataArr[indexPath.row];
        [HttpTools MessDelWithParams:@{@"id":[NSString stringWithFormat:@"%@",Dic[@"id"]]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                //1.更新数据
                [self.MessageDataArr removeObjectAtIndex:indexPath.row];
                //2.更新UI
                [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:(UITableViewRowAnimationAutomatic)];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }];
    //删除按钮颜色
    deleteAction.backgroundColor = HexStringColor(@"FF6464");

    //----------收藏
    UITableViewRowAction *collectRowAction = [UITableViewRowAction rowActionWithStyle:UITableViewRowActionStyleDefault title:Localized(@"MessageBWYDTitle", nil)handler:^(UITableViewRowAction *action,NSIndexPath *indexPath) {
        NSDictionary *Dic = self.MessageDataArr[indexPath.row];
        [HttpTools MessReadWithParams:@{@"id":[NSString stringWithFormat:@"%@",Dic[@"id"]]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                //1.更新数据
                [self loadRecordData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }];
    //收藏按钮颜色
    collectRowAction.backgroundColor = HexStringColor(@"#3786ED");

    //将设置好的按钮方到数组中返回
    return @[deleteAction,collectRowAction];
}

- (UISwipeActionsConfiguration *)tableView:(UITableView *)tableView trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)indexPath  API_AVAILABLE(ios(11.0)){
    if (@available (iOS 11, *)) {
        UIContextualAction *deleteAction = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:Localized(@"bookshelfshanchu", nil) handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
            NSDictionary *Dic = self.MessageDataArr[indexPath.row];
            [HttpTools MessDelWithParams:@{@"id":[NSString stringWithFormat:@"%@",Dic[@"id"]]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    //1.更新数据
                    [self.MessageDataArr removeObjectAtIndex:indexPath.row];
                    //2.更新UI
                    [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:(UITableViewRowAnimationAutomatic)];
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
            }];
            completionHandler(YES);
        }];
        deleteAction.backgroundColor = HexStringColor(@"FF6464");

        UIContextualAction *backAction = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:Localized(@"MessageBWYDTitle", nil) handler:^(UIContextualAction * _Nonnull action, __kindof UIView * _Nonnull sourceView, void (^ _Nonnull completionHandler)(BOOL)) {
            NSDictionary *Dic = self.MessageDataArr[indexPath.row];
            [HttpTools MessReadWithParams:@{@"id":[NSString stringWithFormat:@"%@",Dic[@"id"]]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    [self loadRecordData];
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
            }];
            completionHandler(YES);
        }];
        backAction.backgroundColor = HexStringColor(@"#3786ED");

        UISwipeActionsConfiguration *configuration = [UISwipeActionsConfiguration configurationWithActions:@[deleteAction, backAction]];

        return configuration;
    }
    return nil;
}

- (NSMutableArray *)MessageDataArr {
    if (!_MessageDataArr) {
        _MessageDataArr = [NSMutableArray array];
    }
    return _MessageDataArr;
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

#pragma mark 关闭菜单栏
- (void)maskBtnDidClick {
    [self.maskBtn removeFromSuperview];
}

@end
