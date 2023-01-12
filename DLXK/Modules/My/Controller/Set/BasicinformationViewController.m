//
//  BasicinformationViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/23.
//

#import "BasicinformationViewController.h"
#import "BasicinformationTableViewCell.h"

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

#import "ModifyingBasicInformationViewController.h"
@interface BasicinformationViewController ()<UITableViewDelegate,UITableViewDataSource,UIImagePickerControllerDelegate,UINavigationControllerDelegate,TZImagePickerControllerDelegate>

@property (nonatomic, strong) UITableView *MainTableView;

@property (nonatomic, strong) UIButton *tcbtn;

@property (nonatomic, copy) NSString *sex;
@property (nonatomic, copy) NSString *year;
@property (nonatomic, copy) NSString *month;
@property (nonatomic, copy) NSString *day;

@property (nonatomic,strong) UIDatePicker * datePicker;
@property (nonatomic,strong) UIView * zheZhaoView;

@property (strong, nonatomic) CLLocation *location;
@property (nonatomic, strong) UIImagePickerController *imagePickerVc;
@end

@implementation BasicinformationViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:YES];
    self.navigationItem.title = Localized(@"基本信息", nil);
    [self.MainTableView reloadData];
    [_tcbtn setTitle:Localized(@"settingsLogoutTitle",nil) forState:UIControlStateNormal];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    
    UIView * FootView = [[UIView alloc]init];
    FootView.backgroundColor  = [UIColor whiteColor];
    FootView.frame = CGRectMake(0, 0, LL_ScreenWidth, 68);
    
    UIView *lab = [[UIView alloc]init];
    lab.backgroundColor = HexStringColor(@"#F7F7F7");
    lab.frame = CGRectMake(0, 0, LL_ScreenWidth, 6);
    [FootView addSubview:lab];
    
    UILabel * GYWMLeftLab = [[UILabel alloc]init];
    GYWMLeftLab.font = BoldFont(18);
    GYWMLeftLab.textColor = HexStringColor(@"#222222");
    GYWMLeftLab.adjustsFontSizeToFitWidth = YES;
    GYWMLeftLab.frame = CGRectMake(16, 6, 100, 62);
    GYWMLeftLab.text = Localized(@"账号", nil);
    [FootView addSubview:GYWMLeftLab];
    
    UILabel * footRightLab = [[UILabel alloc]init];
    footRightLab.font = kFont(18);
    footRightLab.textColor = HexStringColor(@"#6C6C6C");
    footRightLab.textAlignment = 2;
    footRightLab.frame = CGRectMake(LL_ScreenWidth-218, 6, 200, 62);
    footRightLab.text = [NSString stringWithFormat:@"%@", [UserModel sharedUserModel].uid];
    [FootView addSubview:footRightLab];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#111111");
        self.MainTableView.backgroundColor = HexStringColor(@"#111111");
        FootView.backgroundColor  = HexStringColor(@"#1F1F1F");
        lab.backgroundColor = HexStringColor(@"#111111");
        GYWMLeftLab.textColor = HexStringColor(@"#FFFFFF");
        footRightLab.textColor = HexStringColor(@"#9E9E9E");
    }
    self.MainTableView.tableFooterView = FootView;
}


#pragma mark tableview
//返回列表分组数，默认为1
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 6;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == 5) {
        return 61;
    }else{
        return 62;
    }
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}

- (nullable UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    UIView *view = [[UIView alloc]init];
    view.backgroundColor = [UIColor whiteColor];
    
    return view;
}

-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *labelnamearr;
    labelnamearr = @[Localized(@"头像", nil),Localized(@"昵称", nil),Localized(@"签名", nil),Localized(@"性别", nil),Localized(@"生日", nil),Localized(@"城市", nil)];
    
    BasicinformationTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[BasicinformationTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    
    cell.NameLab.text = labelnamearr[indexPath.row];
    cell.RightImage.image = [UIImage imageNamed:@"Home_RightArrow_28"];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        cell.RightImage.image = [UIImage imageNamed:@"Home_icon_RightMore12_Dark"];
    }
    cell.TXImage.hidden = YES;
    if (indexPath.row == 0) {
        cell.RightLab.text = @"";
        cell.TXImage.hidden = NO;
        [cell.TXImage loadImageWithUrl:[UserModel sharedUserModel].avatar placeHolder:nil];
    }else if (indexPath.row == 1) {
        cell.RightLab.text = [UserModel sharedUserModel].nick;
    }else if (indexPath.row == 2) {
        if ([UserModel sharedUserModel].sign.length > 0) {
            cell.RightLab.text = [UserModel sharedUserModel].sign;
        } else {
            cell.RightLab.text = @"个性签名在这里输入";
        }
    }else if (indexPath.row == 3) {
        if ([UserModel sharedUserModel].sex.integerValue == 1) {
            cell.RightLab.text = @"男";
            self.sex = @"1";
        } else if ([UserModel sharedUserModel].sex.integerValue == 2) {
            cell.RightLab.text = @"女";
            self.sex = @"2";
        } else {
            cell.RightLab.text = @"保密";
            self.sex = @"0";
        }
    }else if (indexPath.row == 4) {
        if ([UserModel sharedUserModel].year.integerValue > 0) {
            cell.RightLab.text = [NSString stringWithFormat:@"%@-%@-%@",[UserModel sharedUserModel].year,[UserModel sharedUserModel].month,[UserModel sharedUserModel].day];
        }else{
            cell.RightLab.text = @"";
        }
    }else {
        if ([UserModel sharedUserModel].city.length > 0) {
            cell.RightLab.text = [UserModel sharedUserModel].city;
        } else {
            cell.RightLab.text = @"";
        }
    }
    
    return cell;
}

#pragma mark 跳转

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == 0) {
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
    } else if (indexPath.row == 1) {
        ModifyingBasicInformationViewController *VC = [[ModifyingBasicInformationViewController alloc]init];
        VC.ModifyingType = @"1";
        VC.SetStr = [UserModel sharedUserModel].nick;
        [self.navigationController pushViewController:VC animated:YES];
    } else if (indexPath.row == 2) {
        ModifyingBasicInformationViewController *VC = [[ModifyingBasicInformationViewController alloc]init];
        VC.ModifyingType = @"2";
        if ([UserModel sharedUserModel].sign.length > 0) {
            VC.SetStr = [UserModel sharedUserModel].sign;
        } else {
            VC.SetStr = @"个性签名在这里输入";
        }
        [self.navigationController pushViewController:VC animated:YES];
    } else if (indexPath.row == 3) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:nil message:@"请选择您的性别" preferredStyle:UIAlertControllerStyleActionSheet];
        [alertController addAction:[UIAlertAction actionWithTitle:@"男" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            self.sex = @"1";
            NSMutableDictionary *params = [NSMutableDictionary dictionary];
            if (self.sex.length > 0) {
                [params setObject:self.sex forKey:@"sex"];
            }
            [params setObject:[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].nick] forKey:@"nick"];
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools updateUserInfoWithParams:params success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                BaseModel *model = json;
                if (model.success) {
                    [self UpdateUserInfo];
                } else {
                   [MBProgressHUD an_showMessage:model.msg toView:self.view];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
            }];
        }]];
        [alertController addAction:[UIAlertAction actionWithTitle:@"女" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            self.sex = @"2";
            NSMutableDictionary *params = [NSMutableDictionary dictionary];
            if (self.sex.length > 0) {
                [params setObject:self.sex forKey:@"sex"];
            }
            [params setObject:[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].nick] forKey:@"nick"];
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools updateUserInfoWithParams:params success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                BaseModel *model = json;
                if (model.success) {
                    [self UpdateUserInfo];
                } else {
                   [MBProgressHUD an_showMessage:model.msg toView:self.view];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
            }];
        }]];
        [alertController addAction:[UIAlertAction actionWithTitle:@"保密" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
            self.sex = @"0";
            NSMutableDictionary *params = [NSMutableDictionary dictionary];
            if (self.sex.length > 0) {
                [params setObject:self.sex forKey:@"sex"];
            }
            [params setObject:[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].nick] forKey:@"nick"];
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools updateUserInfoWithParams:params success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                BaseModel *model = json;
                if (model.success) {
                    [self UpdateUserInfo];
                } else {
                   [MBProgressHUD an_showMessage:model.msg toView:self.view];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
            }];
        }]];
        
        [alertController addAction:[UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:nil]];
        if (IS_PAD) {
            if ([alertController respondsToSelector:@selector(popoverPresentationController)]) {
                alertController.popoverPresentationController.sourceView = self.view; //必须加
                alertController.popoverPresentationController.sourceRect = CGRectMake(0, LL_ScreenHeight, LL_ScreenWidth, LL_ScreenHeight);//可选，我这里加这句代码是为了调整到合适的位置
            }
        }
        [self presentViewController:alertController animated:YES completion:nil];
    } else if (indexPath.row == 4) {
        [self selectTime];
    } else if (indexPath.row == 5) {
        ModifyingBasicInformationViewController *VC = [[ModifyingBasicInformationViewController alloc]init];
        VC.ModifyingType = @"3";
        if ([UserModel sharedUserModel].city.length > 0) {
            VC.SetStr = [UserModel sharedUserModel].city;
        } else {
            VC.SetStr = @"";
        }
        [self.navigationController pushViewController:VC animated:YES];
    } else {
        
    }
}

-(void)UpdateUserInfo{
    [HttpTools getUserInfoWithParams:@{} success:^(id  _Nonnull json) {
        UserModel *model = [UserModel mj_objectWithKeyValues:json];
//        UserModel *model = json;
        if (model.success) {
            [MBProgressHUD an_showMessage:@"修改成功！" toView:self.view];
            [self.MainTableView reloadData];
        }
    } failure:^(NSError * _Nonnull error) {
    }];
}

#pragma mark  选时间
-(void)selectTime{
    
    _zheZhaoView = [[UIView alloc]initWithFrame:self.view.bounds];
    [self.view addSubview:_zheZhaoView];
    
    UIView * bgView = [[UIView alloc]initWithFrame:self.view.bounds];
    UITapGestureRecognizer * tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(removeChangeView)];
    [bgView addGestureRecognizer:tap];
    bgView.alpha = 0.3;
    bgView.backgroundColor = [UIColor blackColor];
    [_zheZhaoView addSubview:bgView];
    
    _datePicker = [[UIDatePicker alloc]initWithFrame:CGRectMake(0, LL_ScreenHeight-230-LL_TabbarSafeBottomMargin, LL_ScreenWidth, 230)];
    _datePicker.datePickerMode = UIDatePickerModeDate;
    if (@available(iOS 13.4, *)) {
        _datePicker.preferredDatePickerStyle = UIDatePickerStyleWheels;
    } else {
        // Fallback on earlier versions
    }
    NSLocale *locale = [[NSLocale alloc] initWithLocaleIdentifier:@"zh_CN"];//设置为中
    _datePicker.locale = locale;
    _datePicker.maximumDate = [NSDate date];
    [self.datePicker setFrame:CGRectMake(0, LL_ScreenHeight-350-LL_TabbarSafeBottomMargin, LL_ScreenWidth, 350)];
    _datePicker.frame = CGRectMake(0, LL_ScreenHeight-350-LL_TabbarSafeBottomMargin, LL_ScreenWidth, 350);
    _datePicker.backgroundColor = [UIColor whiteColor];
    [_zheZhaoView addSubview:_datePicker];
    
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"beijing"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    
    UIView * view = [[UIView alloc]initWithFrame:CGRectMake(0, LL_ScreenHeight-350-LL_TabbarSafeBottomMargin, LL_ScreenWidth, 40)];
    view.backgroundColor = [UIColor whiteColor];
    [_zheZhaoView addSubview:view];
    
    UIButton * quxiaoButton = [UIButton buttonWithType:UIButtonTypeCustom];
    quxiaoButton.frame = CGRectMake(0,0, LL_ScreenWidth/2, 40);
    [quxiaoButton setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateNormal];
    [quxiaoButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [quxiaoButton addTarget:self action:@selector(removeChangeView) forControlEvents:UIControlEventTouchUpInside];
    [view addSubview:quxiaoButton];
    
    UIButton * confirmButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [confirmButton addTarget:self action:@selector(confirm) forControlEvents:UIControlEventTouchUpInside];
    [confirmButton setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    [confirmButton setTitle:@"确定" forState:UIControlStateNormal];
    confirmButton.frame = CGRectMake(LL_ScreenWidth/2, 0, LL_ScreenWidth/2, 40);
    [view addSubview:confirmButton];
    
}
-(void)confirm{
    [_zheZhaoView removeFromSuperview];
    
    NSDateFormatter* formatter = [[NSDateFormatter alloc] init];
    formatter.timeZone = [NSTimeZone timeZoneWithName:@"beijing"];
    [formatter setDateStyle:NSDateFormatterMediumStyle];
    [formatter setTimeStyle:NSDateFormatterShortStyle];
    [formatter setDateFormat:@"yyyy-MM-dd"];
    // 毫秒值转化为秒
    //    NSDate* date = [NSDate dateWithTimeIntervalSince1970:[dicc[@"enteredStartTime"] doubleValue]/1000];
    NSString* dateString = [formatter stringFromDate:_datePicker.date];

    //    NSString * temp = [NSString stringWithFormat:@"%@",_datePicker.date];
    
    NSString *timeSp = [NSString stringWithFormat:@"%ld",(long)[_datePicker.date timeIntervalSince1970]];
//    _realModel.interviewTime = timeSp;
    NSLog(@"timeSp : %@", timeSp);
    
//    NSString *dateString = [NSString stringWithFormat:@"%ld-%ld-%ld",(long)dateComponents.year,(long)dateComponents.month,(long)dateComponents.day];
//    NSLog(@"---%@", dateString);
    
    if (dateString.length > 0) {
        NSArray *components = [dateString componentsSeparatedByString:@"-"];
        self.year = components[0];
        self.month = components[1];
        self.day = components[2];
        
        NSMutableDictionary *params = [NSMutableDictionary dictionary];
        if (self.year.length > 0 && self.month.length > 0 && self.day.length > 0) {
            [params setObject:self.year forKey:@"year"];
            [params setObject:self.month forKey:@"month"];
            [params setObject:self.day forKey:@"day"];
        }
        [params setObject:[NSString stringWithFormat:@"%@",[UserModel sharedUserModel].nick] forKey:@"nick"];
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools updateUserInfoWithParams:params success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            BaseModel *model = json;
            if (model.success) {
                [self UpdateUserInfo];
            } else {
               [MBProgressHUD an_showMessage:model.msg toView:self.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
        }];
    }

}
-(void)removeChangeView{
    [_zheZhaoView removeFromSuperview];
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
            [self.MainTableView reloadData];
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
            [self.MainTableView reloadData];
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
            [self.MainTableView reloadData];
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
