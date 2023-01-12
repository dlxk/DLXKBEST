//
//  MessageDetailMoreViewController.m
//  DLXK
//
//  Created by dlxk on 2021/11/18.
//

#import "MessageDetailMoreViewController.h"
#import "MessageChatBackgroundTableViewCell.h"
#import "MessageDetailMoreTableViewCell.h"
#import "UserInformationViewController.h"
#import "MessChatBackgroundViewController.h"
@interface MessageDetailMoreViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UIImageView *UserHeadImgView;
@property (nonatomic, strong) UIImageView *GJImgView;
@property (nonatomic, strong) UILabel *UserNameLab;
@property (nonatomic, strong) UIImageView *VipImgView;
@property (nonatomic, strong) UILabel *TimeLab;

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;

@property (nonatomic, copy) NSDictionary *ZDStateDic;
@end

@implementation MessageDetailMoreViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    [self loadRecordData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = Localized(@"聊天详情", nil);
    self.ZDStateDic = @{};
    [self BuildUI];
    
    // Do any additional setup after loading the view.
}

- (void)BuildUI{
    UIView *headView = [[UIView alloc]init];
    headView.frame = CGRectMake(0, 0, LL_ScreenWidth, 80);
    headView.backgroundColor = [UIColor whiteColor];
    
    _UserHeadImgView = [[UIImageView alloc]init];
    _UserHeadImgView.layer.cornerRadius = 24;
    _UserHeadImgView.layer.masksToBounds = YES;
    self.UserHeadImgView.frame = CGRectMake(16, 16, 48, 48);
    [headView addSubview:_UserHeadImgView];
    
    self.GJImgView = [[UIImageView alloc]init];
    [headView addSubview:self.GJImgView];
    [self.GJImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.UserHeadImgView);
        make.width.equalTo(106.0*48.0/54.0);
        make.height.equalTo(106.0*48.0/54.0);
    }];
    
    _UserNameLab = [[UILabel alloc]init];
    _UserNameLab.font = kFont(16);
    _UserNameLab.textColor = HexStringColor(@"#212121");
    [headView addSubview:_UserNameLab];
    
    [self.UserNameLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headView).offset(16);
        make.left.equalTo(headView).offset(80);
        make.height.equalTo(22);
    }];
    
    _VipImgView = [[UIImageView alloc]init];
    [headView addSubview:_VipImgView];
    
    [self.VipImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.UserNameLab);
        make.left.equalTo(self.UserNameLab.right).offset(6);
        make.width.equalTo(16);
        make.height.equalTo(16);
    }];
    
    _TimeLab = [[UILabel alloc]init];
    _TimeLab.font = kFont(14);
    _TimeLab.textColor = HexStringColor(@"#666666");
    self.TimeLab.frame = CGRectMake(80, 44, LL_ScreenWidth-80-16-26, 20);
    [headView addSubview:_TimeLab];
    
    UIImageView * QTrightImg = [[UIImageView alloc]init];
    QTrightImg.frame = CGRectMake(LL_ScreenWidth-16-26, 27, 26, 26);
    QTrightImg.image = [UIImage imageNamed:@"My_icon_Right26"];
    [headView addSubview:QTrightImg];
    
    UIButton * UserClickBtn = [[UIButton alloc]init];
    UserClickBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, 80);
    [UserClickBtn addTarget:self action:@selector(ClickUserInfo) forControlEvents:UIControlEventTouchUpInside];
    [headView addSubview:UserClickBtn];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F7F7F7");
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        QTrightImg.image = [UIImage imageNamed:@"My_icon_Right26_Dark"];
        headView.backgroundColor = HexStringColor(@"#1F1F1F");
        _UserNameLab.textColor = HexStringColor(@"#FFFFFF");
        _TimeLab.textColor = HexStringColor(@"#666666");
    }
    [self.view addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    self.MainTableView.tableHeaderView = headView;
    
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
}

- (void)ClickUserInfo{
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = [NSString stringWithFormat:@"%@",self.userId];
    [self.navigationController pushViewController:centerVc animated:YES];
}

- (void)loadRecordData{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    [HttpTools MessStatusWithParams:@{@"tid":self.userId} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            self.ZDStateDic = resDic;
            [self.MainTableView reloadData];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
    }];
    
    [HttpTools getOtherUserInfoWithParams:@{@"_id":_userId} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:self.view];
        OtherUserModel *model = json;
        if (model.success) {
            [self.UserHeadImgView loadAvatarImageWithUrl:[NSString stringWithFormat:@"%@",model.avatar] placeHolder:nil];
            if ([NSString stringWithFormat:@"%@",model.headdress].length>0&&![[NSString stringWithFormat:@"%@",model.headdress] isEqualToString:@"(null)"]&&model.headdress!=nil) {
                [self.GJImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",model.headdress] placeHolder:nil];
            }else{
                self.GJImgView.image = nil;
            }
            self.UserNameLab.text = [NSString stringWithFormat:@"%@",model.nick];
            if ([[NSString stringWithFormat:@"%@",model.vip] isEqualToString:@"0"]) {
                self.VipImgView.hidden = YES;
                self.UserNameLab.textColor = HexStringColor(@"#212121");
            }else{
                self.UserNameLab.textColor = HexStringColor(@"#FF544C");
                self.VipImgView.hidden = NO;
                self.VipImgView.image = [UIImage imageNamed:[NSString stringWithFormat:@"Vip_icon_LV%@",model.vip]];
            }
            self.TimeLab.text = [NSString stringWithFormat:@"%@",model.sign];
            [self.MainTableView reloadData];
        } else {
            [MBProgressHUD an_showMessage:model.msg toView:self.view];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:self.view];
        [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
    }];
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 4;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return 2;
    }else {
        return 1;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        MessageDetailMoreTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"xz"];
        if (cell==nil) {
            cell=[[MessageDetailMoreTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"xz"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.CelluserId = self.userId;
        if (indexPath.row == 1) {
            cell.BookZZL.text = Localized(@"消息免打扰", nil);
            cell.CelllineView.hidden = YES;
        }else{
            cell.BookZZL.text = Localized(@"置顶聊天", nil);
            cell.CelllineView.hidden = NO;
        }
        cell.CellStateDic = self.ZDStateDic;
        return cell;
    }else{
        MessageChatBackgroundTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[MessageChatBackgroundTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        if (indexPath.section == 1) {
            cell.NameLab.text = Localized(@"设置当前聊天背景", nil);
            cell.RightImage.image = [UIImage imageNamed:@"My_icon_Right26"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                cell.RightImage.image = [UIImage imageNamed:@"My_icon_Right26_Dark"];
            }
        }else if (indexPath.section == 2) {
            cell.NameLab.text = Localized(@"清空聊天记录", nil);
            cell.RightImage.image = nil;
        }else{
            cell.NameLab.text = Localized(@"投诉", nil);
            cell.RightImage.image = [UIImage imageNamed:@"My_icon_Right26"];
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
                cell.RightImage.image = [UIImage imageNamed:@"My_icon_Right26_Dark"];
            }
        }
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        return 55;
    }else {
        return 52;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 8;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 8);
    sectionHeaderView.backgroundColor = HexStringColor(@"#F7F7F7");
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 1) {
        MessChatBackgroundViewController *centerVc = [[MessChatBackgroundViewController alloc] init];
        [self.navigationController pushViewController:centerVc animated:YES];
    }
    if (indexPath.section == 2) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"是否删除聊天记录", nil) preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

        UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools MessDeloneWithParams:@{@"clear":@"1",@"id":[NSString stringWithFormat:@"%@",self.userId]} success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    [MBProgressHUD an_showMessage:Localized(@"聊天记录删除成功", nil) toView:nil];
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
            }];
        }];
        [alertController addAction:ok];
        [alertController addAction:cancel];
        [self presentViewController:alertController animated:YES completion:nil];
    }
    if (indexPath.section == 3) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"是否投诉此条评论", nil) preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

        UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools DynamicFlowAddblacklistWithParams:@{@"did":[NSString stringWithFormat:@"%@",self.userId]} success:^(id  _Nonnull json) {
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    [MBProgressHUD an_showMessage:Localized(@"投诉成功", nil) toView:nil];
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
            }];
        }];
        [alertController addAction:ok];
        [alertController addAction:cancel];
        [self presentViewController:alertController animated:YES completion:nil];
    }
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [NSMutableArray array];
    }
    return _MainDataArr;
}



@end
