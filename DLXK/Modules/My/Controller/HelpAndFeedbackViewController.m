//
//  HelpAndFeedbackViewController.m
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import "HelpAndFeedbackViewController.h"
#import "DynamicImagesPickView.h"
@interface HelpAndFeedbackViewController ()<ImagePickerViewDelegate,UITextViewDelegate>

@property (nonatomic, strong) UIScrollView *mainScrollView;

@property (nonatomic,strong) UITextField * FeedbackTitletextF;

@property (nonatomic,strong) UITextView * FeedbackContentTextView;

@property (nonatomic,strong) UILabel * TextViewPlaceholderLabel;

@property (nonatomic, strong) UILabel *SizeLab;

@property (nonatomic,strong) UIImageView * WXImageView;

@property (nonatomic,strong) UILabel * WXNameLabel;

@property (nonatomic,strong) UIImagePickerController *imagePicker;

@property (nonatomic,strong) UIImage * Certificationimage;

@property (nonatomic,strong) UIButton *ChooseBtn;

@property (nonatomic,copy) NSString *QiniuToken;

@property (nonatomic,strong) DynamicImagesPickView *imageP;
@property (nonatomic, strong) UILabel *ImgCountLab;
@property (nonatomic,copy) NSArray * imagearr;

@property (nonatomic,copy) NSArray * imgnamearr;

@property (nonatomic,strong) NSMutableArray * imgKeyArr;

@end

@implementation HelpAndFeedbackViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationItem.title = Localized(@"意见反馈",nil);
    self.view.backgroundColor = [UIColor colorWithHexString:@"FFFFFF"];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    [self buildUI];

}

- (void) buildUI{
    
    self.mainScrollView = [[UIScrollView alloc]init];
    self.mainScrollView.backgroundColor = [UIColor colorWithHexString:@"FFFFFF"];
    self.mainScrollView.contentSize = CGSizeMake(LL_ScreenWidth, 730);
    self.mainScrollView.contentOffset = CGPointMake(0, 0);
    self.mainScrollView.frame = CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight - LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight);
    if (@available(iOS 11.0, *)) {
        //新属性，不加会导致位置向下偏移
        self.mainScrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
        // Fallback on earlier versions
    }
    [self.view addSubview:self.mainScrollView];
    
    UILabel *feedbacktitlelabel = [[UILabel alloc]init];
    feedbacktitlelabel.text = Localized(@"问题和意见：",nil);
    feedbacktitlelabel.frame = CGRectMake(18, 18, 300, 22);
    feedbacktitlelabel.textColor = HexStringColor(@"#222222");
    feedbacktitlelabel.font = kFont(16);
    [self.mainScrollView addSubview:feedbacktitlelabel];
    
//    UIView *whiteView = [[UIView alloc]initWithFrame:CGRectMake(0, 61, LL_ScreenWidth, 100)];
//    whiteView.backgroundColor = [UIColor whiteColor];
//    [self.mainScrollView addSubview:whiteView];
//
//
//    _FeedbackTitletextF = [[UITextField alloc]init];
//    _FeedbackTitletextF.placeholder = Localized(@"请输入您要反馈的问题",nil);
//    _FeedbackTitletextF.userInteractionEnabled = YES;
//    _FeedbackTitletextF.textColor = HexStringColor(@"#222222");
//    _FeedbackTitletextF.font = kFont(18);
//    [whiteView addSubview:_FeedbackTitletextF];
//
//    [_FeedbackTitletextF mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(whiteView);
//        make.right.equalTo(whiteView).offset(15);
//        make.left.equalTo(whiteView).offset(15);
//        make.height.equalTo(50);
//    }];
    
    UIView *whiteView2 = [[UIView alloc]initWithFrame:CGRectMake(0, 48, LL_ScreenWidth, 150+30)];
    whiteView2.backgroundColor = [UIColor whiteColor];
    [self.mainScrollView addSubview:whiteView2];
    
    self.FeedbackContentTextView = [[UITextView alloc] initWithFrame:CGRectMake(15, 2, LL_ScreenWidth-30, 130)];
    self.FeedbackContentTextView.backgroundColor = [UIColor whiteColor];
    //字体
    self.FeedbackContentTextView.font = kFont(18);
    //    //对齐
    //    textView.textAlignment = NSTextAlignmentCenter;
    //字体颜色
    self.FeedbackContentTextView.textColor = HexStringColor(@"#222222");
    //允许编辑
    self.FeedbackContentTextView.editable = YES;
    //用户交互     ///////若想有滚动条 不能交互 上为No，下为Yes
    self.FeedbackContentTextView.userInteractionEnabled = YES; ///
    self.FeedbackContentTextView.delegate = self;
    [whiteView2 addSubview:self.FeedbackContentTextView];
    
    self.TextViewPlaceholderLabel = [[UILabel alloc]init];
    self.TextViewPlaceholderLabel.text = Localized(@"请输入您要反馈的问题及意见",nil);
    self.TextViewPlaceholderLabel.frame = CGRectMake(18, 10, LL_ScreenWidth-36, 22);
    self.TextViewPlaceholderLabel.textColor = HexStringColor(@"#6C6C6C");
    self.TextViewPlaceholderLabel.numberOfLines = 0;
    self.TextViewPlaceholderLabel.font = kFont(16);
    [whiteView2 addSubview:self.TextViewPlaceholderLabel];
    
    
    
    _SizeLab = [[UILabel alloc]init];
    _SizeLab.textColor = HexStringColor(@"#9C9C9C");
    _SizeLab.font = kFont(14);
    _SizeLab.frame  = CGRectMake(16, 148, LL_ScreenWidth-32, 20);
    _SizeLab.text = @"0/200";
    _SizeLab.textAlignment = 2;
    [self.mainScrollView addSubview:_SizeLab];
    
    UIView *whiteView3 = [[UIView alloc]initWithFrame:CGRectMake(0, 178, LL_ScreenWidth, 1)];
    whiteView3.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.mainScrollView addSubview:whiteView3];
    
    UILabel *feedbacklabel = [[UILabel alloc]init];
    feedbacklabel.text = Localized(@"图片（选填，提供问题截图）：",nil);
    feedbacklabel.frame = CGRectMake(16, 197, LL_ScreenWidth-32, 22);
    feedbacklabel.textColor = [UIColor colorWithHexString:@"222222"];
    feedbacklabel.font = kFont(16);
    [self.mainScrollView addSubview:feedbacklabel];
    
    self.imageP = [[DynamicImagesPickView alloc]initWithFrame:CGRectMake(16, 197+22+18, LL_ScreenWidth-32, 118) andMaxImages:3 imagesNumPerRow:3];
    self.imageP.QQType = @"Help";
    self.imageP.delegate = self;
    self.imageP.backgroundColor = [UIColor clearColor];
    [self.mainScrollView addSubview:self.imageP];
    
    CGFloat imgItemWidth = (LL_ScreenWidth-32 - 4 * 14) / 3;
    
    _ImgCountLab = [[UILabel alloc]init];
    _ImgCountLab.textColor = HexStringColor(@"#9C9C9C");
    _ImgCountLab.font = kFont(14);
    _ImgCountLab.frame  = CGRectMake(16, 198, LL_ScreenWidth-32, 20);
    _ImgCountLab.text = @"0/3";
    _ImgCountLab.textAlignment = 2;
    [self.mainScrollView addSubview:_ImgCountLab];
    
//    [_ImgCountLab mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(whiteView);
//        make.right.equalTo(whiteView).offset(15);
//        make.left.equalTo(whiteView).offset(15);
//        make.height.equalTo(50);
//    }];
    
    
    UIButton *SureBtn = [[UIButton alloc]init];
    SureBtn.backgroundColor = HexStringColor(@"#FF544C");
    [SureBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [SureBtn setTitle:Localized(@"提交",nil) forState:UIControlStateNormal];
    SureBtn.titleLabel.font = BoldFont(18);
    SureBtn.layer.cornerRadius = 22;
    SureBtn.layer.masksToBounds = YES;
    [SureBtn addTarget:self action:@selector(SureBtnClick) forControlEvents:UIControlEventTouchUpInside];
    SureBtn.frame = CGRectMake(44, LL_ScreenHeight-98+34-LL_TabbarSafeBottomMargin-44-LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth-88, 44);
    [self.view addSubview:SureBtn];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.mainScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
        feedbacktitlelabel.textColor = HexStringColor(@"#FFFFFF");
        whiteView2.backgroundColor = HexStringColor(@"#1F1F1F");
        self.FeedbackContentTextView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.FeedbackContentTextView.keyboardAppearance = UIKeyboardAppearanceDark;
        self.FeedbackContentTextView.textColor = HexStringColor(@"#FFFFFF");
        self.TextViewPlaceholderLabel.textColor = HexStringColor(@"#919191");
        whiteView3.backgroundColor = HexStringColor(@"#313131");
        _SizeLab.textColor = HexStringColor(@"#919191");
        feedbacklabel.textColor = [UIColor colorWithHexString:@"FFFFFF"];
        _ImgCountLab.textColor = HexStringColor(@"#919191");
    }
}

- (void)imagePickerView:(UIView *)view didFinishPickPhoto:(NSArray<UIImage *> *)photos {
    NSLog(@"%@",photos);
    self.imagearr = photos;
    self.ImgCountLab.text = [NSString stringWithFormat:@"%lu/3",(unsigned long)self.imagearr.count];
}

- (void)imagePickerView:(UIView *)view didFinishPickPhoto:(NSArray<UIImage *> *)photos withpicname:(NSArray<NSString *> *)PicNames{
    self.imagearr = photos;
    self.imgnamearr = PicNames;
}


- (void)SureBtnClick{
    if (self.FeedbackContentTextView.text.length) {
        if (self.imageP.selectedPhotos.count>0) {//图片
            if (self.imageP.UploadPicAdress.count == self.imageP.selectedPhotos.count) {//图片上传完毕
                NSString * ShowStr;
                for (int i = 0; i<self.imageP.UploadPicAdress.count; i++) {
                    if (i == 0) {
                        ShowStr = [NSString stringWithFormat:@"%@",self.imageP.UploadPicAdress[i]];
                    }else{
                        ShowStr = [NSString stringWithFormat:@"%@ %@",ShowStr,self.imageP.UploadPicAdress[i]];
                    }
                }
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                [HttpTools FeedbackAddWithParams:@{@"content":self.FeedbackContentTextView.text,@"urls":ShowStr} success:^(id  _Nonnull json) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    NSDictionary * resDic = json;
                    if ([resDic[@"st"] intValue]==200) {
                        [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:self.view];
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                            [self.navigationController popViewControllerAnimated:YES];
                        });
                    } else {
                        [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                    }
                } failure:^(NSError * _Nonnull error) {
                    [MBProgressHUD an_hideHudForView:self.view];
                    [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
                }];
            }else{
                [MBProgressHUD an_showMessage:@"图片未处理完毕" toView:self.view];
            }
        }else{//纯文本
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            [HttpTools FeedbackAddWithParams:@{@"content":self.FeedbackContentTextView.text} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:self.view];
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:self.view];
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [self.navigationController popViewControllerAnimated:YES];
                    });
                } else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:self.view];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:self.view];
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.view];
            }];
        }
    }else{
        [MBProgressHUD an_showMessage:Localized(@"请输入您要反馈的问题及意见详情",nil) toView:self.view];
    }
}


-(void)textViewDidChange:(UITextView *)textView
{
    if (textView.text.length == 0) {
        self.TextViewPlaceholderLabel.text = Localized(@"请输入您要反馈的问题及意见详情",nil);
        self.SizeLab.text = @"0/200";
    }else{
        self.TextViewPlaceholderLabel.text = @"";
        self.SizeLab.text = [NSString stringWithFormat:@"%lu/200",(unsigned long)textView.text.length];
    }
}

@end
