//
//  ReleaseTheDynamicViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/16.
//

#import "ReleaseTheDynamicViewController.h"
#import "DynamicImagesPickView.h"
#import "HPGrowingTextView.h"

#import "DynamicChooseBookViewController.h"
#import "DynamicChooseFriendViewController.h"
#import "DynamicChooseTopicViewController.h"

#import "ReleaseTheDynamicDXBookTableViewCell.h"
@interface ReleaseTheDynamicViewController ()<ImagePickerViewDelegate,HPGrowingTextViewDelegate,UITableViewDelegate,UITableViewDataSource>

@property (nonatomic ,strong) UIScrollView *mainScrollView;

@property (nonatomic ,strong) UIView *HeadGrayView;

@property (nonatomic,strong) HPGrowingTextView * ContentTextView;

@property (nonatomic,strong) DynamicImagesPickView *imageP;

@property (nonatomic,strong) UILabel * TextViewPlaceholderLabel;

@property (nonatomic,copy) NSArray * imagearr;
@property (nonatomic,copy) NSArray * imgnamearr;

@property (nonatomic,strong) NSMutableDictionary * TopicDic;

@property (nonatomic,strong) NSMutableDictionary * UserDic;

@property (nonatomic ,strong) UIView *BookView;
@property (nonatomic ,strong) UIImageView *BookCoverImgView;
@property (nonatomic ,strong) UILabel *BookNameLab;
@property (nonatomic ,strong) UILabel *BookRemakeLab;
@property (nonatomic ,strong) NSString * BookID;

@property (nonatomic ,strong) UITableView *DXBookTableView;
@property (nonatomic, strong) NSMutableArray *DXBookAry;

@property (nonatomic ,strong) UIView *ZFView;
@property (nonatomic ,strong) UIImageView *ZFBookImgView;
@property (nonatomic ,strong) UIImageView *ZFPicImgView;
@property (nonatomic ,strong) UILabel *ZFTopLab;
@property (nonatomic ,strong) UILabel *ZFBoLab;
@end

@implementation ReleaseTheDynamicViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:animated];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
}


- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.BookID = @"";
    self.UserDic = [[NSMutableDictionary alloc]init];
    self.TopicDic = [[NSMutableDictionary alloc]init];
    self.DXBookAry = [[NSMutableArray alloc]init];
    
    UILabel * TopTitleLab = [[UILabel alloc]init];
    TopTitleLab.text = Localized(@"发布动态", nil);
    TopTitleLab.font = BoldFont(18);
    TopTitleLab.frame = CGRectMake(0, LL_StatusBarHeight, LL_ScreenWidth, 44);
    TopTitleLab.textAlignment = 1;
    [self.view addSubview:TopTitleLab];
    if ([self.ZFJRStr isEqualToString:@"Yes"]) {//转发动态
        TopTitleLab.text = Localized(@"转发动态", nil);
    }
    
    UIButton * TopLeftBtn = [[UIButton alloc]init];
    [TopLeftBtn setTitle:Localized(@"ReadingRecordcancel", nil) forState:UIControlStateNormal];
    [TopLeftBtn setTitleColor:HexStringColor(@"#6C6C6C") forState:UIControlStateNormal];
    TopLeftBtn.titleLabel.font = kFont(18);
    TopLeftBtn.frame = CGRectMake(16, LL_StatusBarHeight+2, 40, 40);
    [TopLeftBtn addTarget:self action:@selector(ClickGoBack) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:TopLeftBtn];
    
    UIButton * TopRightBtn = [[UIButton alloc]init];
    [TopRightBtn setTitle:Localized(@"发布", nil) forState:UIControlStateNormal];
    [TopRightBtn setTitleColor:HexStringColor(@"#FB5B5B") forState:UIControlStateNormal];
    TopRightBtn.titleLabel.font = kFont(18);
    TopRightBtn.frame = CGRectMake(LL_ScreenWidth-40-16, LL_StatusBarHeight+2, 40, 40);
    [TopRightBtn addTarget:self action:@selector(ClickRelease) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:TopRightBtn];
    
    UIView * linefourView = [[UIView alloc]init];
    linefourView.frame = CGRectMake(0, 43+LL_StatusBarHeight, LL_ScreenWidth, 1);
    linefourView.backgroundColor = HexStringColor(@"#F5F5F5");
    [self.view addSubview:linefourView];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        [TopLeftBtn setTitleColor:HexStringColor(@"#686868") forState:UIControlStateNormal];
        TopTitleLab.textColor = HexStringColor(@"#FFFFFF");
        [TopRightBtn setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
        linefourView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    [self buildUI];
    // Do any additional setup after loading the view.
}

- (void)buildUI{
    
    self.mainScrollView = [[UIScrollView alloc]init];
    self.mainScrollView.backgroundColor = [UIColor whiteColor];
    self.mainScrollView.contentSize = CGSizeMake(LL_ScreenWidth, 667);
    self.mainScrollView.contentOffset = CGPointMake(0, 0);
    self.mainScrollView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight, LL_ScreenWidth, LL_ScreenHeight - LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight-41);
    if (@available(iOS 11.0, *)) {
        self.mainScrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
    [self.view addSubview:self.mainScrollView];
    
    self.ContentTextView = [[HPGrowingTextView alloc] initWithFrame:CGRectMake(18, 16, LL_ScreenWidth-36, 85)];
    self.ContentTextView.delegate = self;
    self.ContentTextView.font = kFont(18);
    self.ContentTextView.textColor = HexStringColor(@"#222222");
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.ContentTextView.textColor = HexStringColor(@"#FFFFFF");
    }
    self.ContentTextView.placeholderColor = HexStringColor(@"#9A9A9A");
    self.ContentTextView.minNumberOfLines = 1;
    self.ContentTextView.maxNumberOfLines = 1000;
    self.ContentTextView.placeholder = Localized(@"说点什么吧…", nil);
    self.ContentTextView.returnKeyType = UIReturnKeySend;
    self.ContentTextView.enablesReturnKeyAutomatically = YES;
    self.ContentTextView.backgroundColor = [UIColor whiteColor];
    [self.mainScrollView addSubview:self.ContentTextView];
    
    self.imageP = [[DynamicImagesPickView alloc]initWithFrame:CGRectMake(18, 150, LL_ScreenWidth-36, 100) andMaxImages:6 imagesNumPerRow:3];
    self.imageP.QQType = @"Dynamic";
    self.imageP.delegate = self;
    self.imageP.backgroundColor = [UIColor clearColor];
    [self.mainScrollView addSubview:self.imageP];
    
    [self.imageP mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.ContentTextView.mas_bottom).offset(63);
        make.left.equalTo(self.view).offset(18);
        make.width.equalTo(LL_ScreenWidth-36);
        make.height.equalTo(92);
    }];
    self.imageP.hidden = YES;
    
    self.BookView = [[UIView alloc]init];
    self.BookView.backgroundColor = HexStringColor(@"#F5F5F5");
    self.BookView.layer.cornerRadius = 4;
    self.BookView.frame = CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-50, LL_ScreenWidth, 50);
    [self.mainScrollView addSubview:self.BookView];
    [self.BookView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.ContentTextView.mas_bottom).offset(100);
        make.left.equalTo(self.view).offset(18);
        make.width.equalTo(LL_ScreenWidth-36);
        make.height.equalTo(75);
    }];
    self.BookView.hidden = YES;
    
    self.DXBookTableView = [[UITableView alloc]init];
    self.DXBookTableView.delegate = self;
    self.DXBookTableView.dataSource = self;
    self.DXBookTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.DXBookTableView.backgroundColor = [UIColor whiteColor];
    if (@available(iOS 15.0, *)) {
        self.DXBookTableView.sectionHeaderTopPadding = 0;
    }
    [self.mainScrollView addSubview:self.DXBookTableView];
    [self.DXBookTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.ContentTextView.mas_bottom).offset(100);
        make.left.equalTo(self.view).offset(18);
        make.width.equalTo(LL_ScreenWidth-36);
        make.height.equalTo(75);
    }];
    self.DXBookTableView.hidden = YES;
    
    UIView *BKCoverBgView = [[UIView alloc]init];
    BKCoverBgView.frame = CGRectMake(6, 6, 47, 63);
    BKCoverBgView.backgroundColor = [UIColor whiteColor];
    BKCoverBgView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.16].CGColor;
    BKCoverBgView.layer.shadowOffset = CGSizeMake(0,0);
    BKCoverBgView.layer.shadowRadius = 3;
    BKCoverBgView.layer.shadowOpacity = 1;
    BKCoverBgView.layer.cornerRadius = 2;
    [self.BookView addSubview:BKCoverBgView];
    
    self.BookCoverImgView = [[UIImageView alloc]init];
    self.BookCoverImgView.frame = CGRectMake(6, 6, 47, 63);
    self.BookCoverImgView.layer.cornerRadius = 2;
    self.BookCoverImgView.layer.masksToBounds = YES;
    [self.BookView addSubview:self.BookCoverImgView];
    
    self.BookNameLab = [[UILabel alloc]init];
    self.BookNameLab.textColor = HexStringColor(@"#333333");
    self.BookNameLab.font = kFont(14);
    self.BookNameLab.frame = CGRectMake(63, 9, LL_ScreenWidth-145, 20);
    [self.BookView addSubview:self.BookNameLab];
    
    self.BookRemakeLab = [[UILabel alloc]init];
    self.BookRemakeLab.textColor = HexStringColor(@"#9A9A9A");
    self.BookRemakeLab.font = kFont(12);
    self.BookRemakeLab.numberOfLines = 2;
    self.BookRemakeLab.frame = CGRectMake(63, 32, LL_ScreenWidth-145, 35);
    [self.BookView addSubview:self.BookRemakeLab];
    
    UIButton * BookCloseBtn = [[UIButton alloc]init];
    BookCloseBtn.frame = CGRectMake(LL_ScreenWidth-12-20-36, 9, 20, 20);
    [BookCloseBtn setImage:[UIImage imageNamed:@"ReleaseDynamicChooseBook_colsed"] forState:UIControlStateNormal];
    [BookCloseBtn addTarget:self action:@selector(ClickHidBookView) forControlEvents:UIControlEventTouchUpInside];
    [self.BookView addSubview:BookCloseBtn];
    
    self.ZFView = [[UIView alloc]init];
    self.ZFView.backgroundColor = HexStringColor(@"#F5F5F5");
    self.ZFView.layer.cornerRadius = 4;
    self.ZFView.frame = CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-50, LL_ScreenWidth, 50);
    [self.mainScrollView addSubview:self.ZFView];
    [self.ZFView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.ContentTextView.mas_bottom).offset(100);
        make.left.equalTo(self.view).offset(18);
        make.width.equalTo(LL_ScreenWidth-36);
        make.height.equalTo(75);
    }];
    self.ZFView.hidden = YES;
    
    self.ZFBookImgView = [[UIImageView alloc]init];
    self.ZFBookImgView.frame = CGRectMake(6, 6, 47, 63);
    self.ZFBookImgView.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.16].CGColor;
    self.ZFBookImgView.layer.shadowOffset = CGSizeMake(0,0);
    self.ZFBookImgView.layer.shadowRadius = 3;
    self.ZFBookImgView.layer.shadowOpacity = 1;
    self.ZFBookImgView.layer.cornerRadius = 4;
    self.ZFBookImgView.layer.masksToBounds = YES;
    [self.ZFView addSubview:self.ZFBookImgView];
    self.ZFBookImgView.hidden = YES;
    
    self.ZFPicImgView = [[UIImageView alloc]init];
    self.ZFPicImgView.frame = CGRectMake(6, 9, 57, 57);
    [self.ZFView addSubview:self.ZFPicImgView];
    self.ZFPicImgView.hidden = YES;
//    [self.ZFPicImgView loadImageWithUrl:@"https://groupimg.dlxk.com/83/94/fe/8394feec824b9e5b4a594e99f485e2c0.jpg" placeHolder:nil];
    
    
    self.ZFTopLab = [[UILabel alloc]init];
    self.ZFTopLab.textColor = HexStringColor(@"#222222");
    self.ZFTopLab.font = kFont(14);
    [self.ZFView addSubview:self.ZFTopLab];
    
    self.ZFBoLab = [[UILabel alloc]init];
    self.ZFBoLab.textColor = HexStringColor(@"#9A9A9A");
    self.ZFBoLab.font = kFont(12);
    [self.ZFView addSubview:self.ZFBoLab];
    
    if ([self.ZFJRStr isEqualToString:@"Yes"]) {//转发动态
        //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"
        if (_SelectModel.type == 1) {
            [self.UserDic setObject:[NSString stringWithFormat:@"%ld",(long)self.SelectModel.uinfo._id] forKey:[NSString stringWithFormat:@"%@",self.SelectModel.uinfo.nick]];
            _ContentTextView.text = [NSString stringWithFormat:@"//@%@ :%@",_SelectModel.uinfo.nick,_SelectModel.cinfo.contentAttributedStr.string];
            
        } else if(_SelectModel.type == 2){
            NSString *ticketsCountDesc = [NSString stringWithFormat:@"%@%@X%@",NSLocalizedStringForKey(@"songleTitle", nil), _SelectModel.cinfo.name,_SelectModel.cinfo.num];
            [self.UserDic setObject:[NSString stringWithFormat:@"%ld",(long)self.SelectModel.uinfo._id] forKey:[NSString stringWithFormat:@"%@",self.SelectModel.uinfo.nick]];
            _ContentTextView.text = [NSString stringWithFormat:@"//@%@ :%@",_SelectModel.uinfo.nick,ticketsCountDesc];
            
        } else{
            NSString * ShowC = [NSString stringWithFormat:@"%@",_SelectDic[@"content"]];
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            if (ShowC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                NSString *TiHuanWanStr = ShowC;
                NSMutableDictionary * TiHuanDic = [[NSMutableDictionary alloc]init];
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];

                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"href=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];

                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-5)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+15, Uidch.range.length-16)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [TiHuanDic setObject:UidStr forKey:[NSString stringWithFormat:@"@%@ ",NameStr]];
                        [self.UserDic setObject:UidStr forKey:NameStr];
                    }
                }
                NSRegularExpression *TopicGex = [NSRegularExpression regularExpressionWithPattern:@"<em class=\"(.*?)\".*?>(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *TopicMas = [TopicGex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                for (NSTextCheckingResult *match in TopicMas)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    
                    NSRegularExpression *NameRe = [NSRegularExpression regularExpressionWithPattern:@">(.*?)</em>" options:NSRegularExpressionCaseInsensitive error:nil];
                    NSRegularExpression *UidRe = [NSRegularExpression regularExpressionWithPattern:@"data-id=\"(.*?)\"" options:NSRegularExpressionCaseInsensitive error:nil];
                    
                    NSArray *NameMa = [NameRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    NSArray *UidMa = [UidRe matchesInString:sub options:NSMatchingReportProgress range:NSMakeRange(0, [sub length])];
                    if (NameMa.count > 0&&UidMa.count > 0) {
                        NSTextCheckingResult *Namech = NameMa[0];
                        NSTextCheckingResult *Uidch = UidMa[0];
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        NSString *UidStr = [sub substringWithRange:NSMakeRange(Uidch.range.location+9, Uidch.range.length-10)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                        [self.TopicDic setObject:UidStr forKey:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }

                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"//@%@ %@",_SelectModel.uinfo.nick,TiHuanWanStr]];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }else{
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                [self.UserDic setObject:[NSString stringWithFormat:@"%ld",(long)self.SelectModel.uinfo._id] forKey:[NSString stringWithFormat:@"%@",self.SelectModel.uinfo.nick]];
                _ContentTextView.text = [NSString stringWithFormat:@"//@%@ :%@",_SelectModel.uinfo.nick,TiHuanWanStr];

            }
        }

        //0普通，1评论，2送礼物,5图片,6分享好书,7转发" //，3发布新章节，4分享订阅章节
        
        if ([_SelectDic[@"type"] intValue] == 0) {
            self.ZFView.hidden = YES;
            self.ZFBookImgView.hidden = YES;
            self.ZFPicImgView.hidden = YES;
            self.ZFTopLab.hidden = YES;
            self.ZFBoLab.hidden = YES;
        }else if ([_SelectDic[@"type"] intValue] == 5){//转发的图片
            self.ZFView.hidden = NO;
            self.ZFBookImgView.hidden = YES;
            self.ZFPicImgView.hidden = NO;
            self.ZFTopLab.hidden = NO;
            self.ZFBoLab.hidden = YES;
            NSArray *PicArr = _SelectDic[@"cinfo"];
            NSDictionary * TimeDic = PicArr[0];
            NSString *UrlStr = @"";
            if ([[NSString stringWithFormat:@"%@%@",_SelectDic[@"domain"],TimeDic[@"path"]] containsString:@"_s"]) {
                UrlStr = [[NSString stringWithFormat:@"%@%@",_SelectDic[@"domain"],TimeDic[@"path"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""];
            }
            [self.ZFPicImgView loadImageWithUrl:UrlStr placeHolder:nil];
            self.ZFTopLab.text = @"转发图片";
            self.ZFTopLab.frame = CGRectMake(73, 12, LL_ScreenWidth-125, 20);
            self.ZFBoLab.frame = CGRectMake(73, 35, LL_ScreenWidth-125, 17);
        }else if ([_SelectDic[@"type"] intValue] == 7){
            NSDictionary *Cindit = _SelectDic[@"cinfo"];
            if ([Cindit[@"type"] intValue] == 0) {
                self.ZFView.hidden = YES;
                self.ZFBookImgView.hidden = YES;
                self.ZFPicImgView.hidden = YES;
                self.ZFTopLab.hidden = YES;
                self.ZFBoLab.hidden = YES;
            } else if ([Cindit[@"type"] intValue] == 5) {
                self.ZFView.hidden = NO;
                self.ZFBookImgView.hidden = YES;
                self.ZFPicImgView.hidden = NO;
                self.ZFTopLab.hidden = NO;
                self.ZFBoLab.hidden = YES;
                NSArray *PicArr = Cindit[@"cinfo"];
                NSDictionary * TimeDic = PicArr[0];
                NSString *UrlStr = @"";
                if ([[NSString stringWithFormat:@"%@%@",_SelectDic[@"domain"],TimeDic[@"path"]] containsString:@"_s"]) {
                    UrlStr = [[NSString stringWithFormat:@"%@%@",_SelectDic[@"domain"],TimeDic[@"path"]] stringByReplacingOccurrencesOfString:@"_s" withString:@""];
                }
                [self.ZFPicImgView loadImageWithUrl:UrlStr placeHolder:nil];
                self.ZFTopLab.text = @"转发图片";
                self.ZFTopLab.frame = CGRectMake(73, 12, LL_ScreenWidth-125, 20);
                self.ZFBoLab.frame = CGRectMake(73, 35, LL_ScreenWidth-125, 17);
            } else {
                self.ZFView.hidden = NO;
                self.ZFBookImgView.hidden = NO;
                self.ZFPicImgView.hidden = YES;
                self.ZFTopLab.hidden = NO;
                self.ZFBoLab.hidden = NO;
                NSDictionary *Cbinfodit = Cindit[@"binfo"];
                [self.ZFBookImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",Cbinfodit[@"pic"]] placeHolder:nil];
                self.ZFTopLab.text = [NSString stringWithFormat:@"%@",Cbinfodit[@"name"]];
                self.ZFBoLab.text = [NSString stringWithFormat:@"%@",Cbinfodit[@"remark"]];
                self.ZFTopLab.frame = CGRectMake(63, 12, LL_ScreenWidth-115, 20);
                self.ZFBoLab.frame = CGRectMake(63, 35, LL_ScreenWidth-115, 17);
            }
        }else{
            self.ZFView.hidden = NO;
            self.ZFBookImgView.hidden = NO;
            self.ZFPicImgView.hidden = YES;
            self.ZFTopLab.hidden = NO;
            self.ZFBoLab.hidden = NO;
            NSDictionary *Cbinfodit = _SelectDic[@"binfo"];
            [self.ZFBookImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",Cbinfodit[@"pic"]] placeHolder:nil];
            self.ZFTopLab.text = [NSString stringWithFormat:@"%@",Cbinfodit[@"name"]];
            self.ZFBoLab.text = [NSString stringWithFormat:@"%@",Cbinfodit[@"remark"]];
            self.ZFTopLab.frame = CGRectMake(63, 12, LL_ScreenWidth-115, 20);
            self.ZFBoLab.frame = CGRectMake(63, 35, LL_ScreenWidth-115, 17);
        }
    }else{
        
    }
    
    
    self.HeadGrayView = [[UIView alloc]init];
    self.HeadGrayView.backgroundColor = HexStringColor(@"#F5F5F5");
    self.HeadGrayView.frame = CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-41, LL_ScreenWidth, 41+LL_TabbarSafeBottomMargin);
    [self.view addSubview:self.HeadGrayView];
    

    
    UIButton * PicBtn = [[UIButton alloc]init];
    PicBtn.frame = CGRectMake(10, 0, 40, 40);
    [PicBtn setImage:[UIImage imageNamed:@"Dynamic_ChoosePic"] forState:UIControlStateNormal];
    [PicBtn addTarget:self action:@selector(ClickChoosePic) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadGrayView addSubview:PicBtn];
    
    UIButton * FriendBtn = [[UIButton alloc]init];
    FriendBtn.frame = CGRectMake(58, 0, 40, 40);
    [FriendBtn setImage:[UIImage imageNamed:@"Dynamic_ChooseFriend"] forState:UIControlStateNormal];
    [FriendBtn addTarget:self action:@selector(ClickChooseFriend) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadGrayView addSubview:FriendBtn];
    
    UIButton * TopicBtn = [[UIButton alloc]init];
    TopicBtn.frame = CGRectMake(106, 0, 40, 40);
    [TopicBtn setImage:[UIImage imageNamed:@"Dynamic_ChooseTopic"] forState:UIControlStateNormal];
    [TopicBtn addTarget:self action:@selector(ClickChooseTopic) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadGrayView addSubview:TopicBtn];
    
    UIButton * BookBtn = [[UIButton alloc]init];
    BookBtn.frame = CGRectMake(154, 0, 40, 40);
    [BookBtn setImage:[UIImage imageNamed:@"Dynamic_ChooseBook"] forState:UIControlStateNormal];
    [BookBtn addTarget:self action:@selector(ClickChooseBook) forControlEvents:UIControlEventTouchUpInside];
    [self.HeadGrayView addSubview:BookBtn];
    
    if ([self.ZFJRStr isEqualToString:@"Yes"]) {//转发动态
        PicBtn.hidden = YES;
        BookBtn.hidden = YES;
        FriendBtn.frame = CGRectMake(10, 0, 40, 40);
        TopicBtn.frame = CGRectMake(58, 0, 40, 40);
        [self.ContentTextView becomeFirstResponder];
        self.ContentTextView .selectedRange = NSMakeRange(0, 0);
    }else{
        
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        
        UIView * LineView = [[UIView alloc]init];
        LineView.frame = CGRectMake(0, 0, LL_ScreenWidth, 1);
        LineView.backgroundColor = HexStringColor(@"#656565");
        [self.HeadGrayView addSubview:LineView];
        
        self.mainScrollView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.ContentTextView.backgroundColor = HexStringColor(@"#1F1F1F");
        
        self.ContentTextView.placeholderColor = HexStringColor(@"#9A9A9A");
        
        self.ContentTextView.internalTextView.keyboardAppearance = UIKeyboardAppearanceDark;
        
        self.DXBookTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        
        self.BookView.backgroundColor = HexStringColor(@"#282828");
        BKCoverBgView.backgroundColor = HexStringColor(@"#282828");
        self.BookNameLab.textColor = HexStringColor(@"#FFFFFF");
        self.BookRemakeLab.textColor = HexStringColor(@"#848484");
        [BookCloseBtn setImage:[UIImage imageNamed:@"ReleaseDynamicChooseBook_colsed_Dark"] forState:UIControlStateNormal];
        
        self.ZFView.backgroundColor = HexStringColor(@"#282828");
        self.ZFTopLab.textColor = HexStringColor(@"#FFFFFF");
        self.ZFBoLab.textColor = HexStringColor(@"#848484");
        
        self.HeadGrayView.backgroundColor = HexStringColor(@"#303030");
        [PicBtn setImage:[UIImage imageNamed:@"Dynamic_ChoosePic_Dark"] forState:UIControlStateNormal];
        [FriendBtn setImage:[UIImage imageNamed:@"Dynamic_ChooseFriend_Dark"] forState:UIControlStateNormal];
        [TopicBtn setImage:[UIImage imageNamed:@"Dynamic_ChooseTopic_Dark"] forState:UIControlStateNormal];
        [BookBtn setImage:[UIImage imageNamed:@"Dynamic_ChooseBook_Dark"] forState:UIControlStateNormal];
    }
}

#pragma mark -
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.DXBookAry.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ReleaseTheDynamicDXBookTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
    if (cell==nil) {
        cell=[[ReleaseTheDynamicDXBookTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    BookModel * model = self.DXBookAry[indexPath.row];
    cell.model = model;
    @weakify(self);
    cell.clickDelBlock = ^{
        [weak_self.DXBookAry removeObject:model];
        [weak_self.DXBookTableView reloadData];
    };
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 75+16;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

}

#pragma mark - Push
- (void)ClickChoosePic{
    if (self.BookView.hidden == YES) {
        [self.imageP ClickChooseArrLastBtn];
    }else{
        [MBProgressHUD an_showMessage:Localized(@"书籍删除掉才可以选择图片哦～", nil) toView:self.view];
    }
}

- (void)ClickHidBookView{
    self.BookView.hidden = YES;
}

- (void)ClickChooseFriend{
    // 去选择@的人
    [self.ContentTextView.internalTextView unmarkText];
    NSInteger index = self.ContentTextView.text.length;

    if (self.ContentTextView.isFirstResponder)
    {
        index = self.ContentTextView.selectedRange.location + self.ContentTextView.selectedRange.length;
        [self.ContentTextView resignFirstResponder];
    }
    
    DynamicChooseFriendViewController *atVC = [[DynamicChooseFriendViewController alloc]init];
    atVC.selectBlock = ^(NSDictionary * _Nonnull FriendMsgDic)
    {
        UITextView *textView = self.ContentTextView.internalTextView;

        NSString *insertString = [NSString stringWithFormat:kATFormat,FriendMsgDic[@"UserName"]];
        NSMutableString *string = [NSMutableString stringWithString:textView.text];
        [string insertString:insertString atIndex:index];
        [self.UserDic setObject:[NSString stringWithFormat:@"%@",FriendMsgDic[@"Uid"]] forKey:[NSString stringWithFormat:@"%@",FriendMsgDic[@"UserName"]]];
        self.ContentTextView.text = string;
        
        
        [self.ContentTextView becomeFirstResponder];
        textView.selectedRange = NSMakeRange(index + insertString.length, 0);
    };
    [self.navigationController pushViewController:atVC animated:YES];
}

- (void)ClickChooseBook{
    if (self.imagearr.count>0) {
        [MBProgressHUD an_showMessage:Localized(@"图片删除掉才可以选择书籍哦～", nil) toView:self.view];
    }else{
        DynamicChooseBookViewController *BookVC = [[DynamicChooseBookViewController alloc]init];
        BookVC.ChooseBookArr = self.DXBookAry;
        BookVC.ChooseBookType = @"DX";
        BookVC.clickSelectBookBlock = ^(NSDictionary * _Nonnull BookDic) {
            self.BookView.hidden = NO;
            
            self.BookID = [NSString stringWithFormat:@"%@",BookDic[@"BookId"]];
            self.BookNameLab.text = [NSString stringWithFormat:@"%@",BookDic[@"BookName"]];
            self.BookRemakeLab.text = [NSString stringWithFormat:@"%@",BookDic[@"BookRemark"]];
            [self.BookCoverImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",BookDic[@"BookCover"]] placeHolder:nil];
        };
        BookVC.clickDXBookBlock = ^(NSArray * _Nonnull BookArr) {
            if (BookArr.count>1) {
                self.BookView.hidden = YES;
                self.DXBookTableView.hidden = NO;
                self.DXBookAry = [[NSMutableArray alloc]initWithArray:BookArr];
                [self.DXBookTableView mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.ContentTextView.mas_bottom).offset(100);
                    make.left.equalTo(self.view);
                    make.width.equalTo(LL_ScreenWidth);
                    make.height.equalTo(91*BookArr.count);
                    make.bottom.equalTo(self.mainScrollView.mas_bottom);
                }];
//                self.mainScrollView.contentSize = CGSizeMake(LL_ScreenWidth, 667);
                [self.DXBookTableView reloadData];
            } else {
                self.BookView.hidden = NO;
                self.DXBookTableView.hidden = YES;
                BookModel *model = BookArr[0];
                self.BookID = [NSString stringWithFormat:@"%@",model._id];
                self.BookNameLab.text = [NSString stringWithFormat:@"%@",model.title];
                self.BookRemakeLab.text = [NSString stringWithFormat:@"%@",model.remark];
                [self.BookCoverImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",model.cover] placeHolder:nil];
            }
        };
        [self.navigationController pushViewController:BookVC animated:YES];
    }
}


//{
//id = 2;
//name = "\U65b0\U624b";
//pic = "https://groupimg.dlxk.com/topic_2.png";
//total = 0;
//},
- (void)ClickChooseTopic{
    // 去选择话题
    [self.ContentTextView.internalTextView unmarkText];
    NSInteger index = self.ContentTextView.text.length;

    if (self.ContentTextView.isFirstResponder)
    {
        index = self.ContentTextView.selectedRange.location + self.ContentTextView.selectedRange.length;
        [self.ContentTextView resignFirstResponder];
    }
    
    DynamicChooseTopicViewController *atVC = [[DynamicChooseTopicViewController alloc]init];
    atVC.clickSelectTopicBlock = ^(NSDictionary * _Nonnull TopicDic) {
        UITextView *textView = self.ContentTextView.internalTextView;

        NSString *insertString = [NSString stringWithFormat:@"#%@#",TopicDic[@"name"]];
        NSMutableString *string = [NSMutableString stringWithString:textView.text];
        [string insertString:insertString atIndex:index];
        self.ContentTextView.text = string;
        [self.TopicDic setObject:[NSString stringWithFormat:@"%@",TopicDic[@"id"]] forKey:[NSString stringWithFormat:@"#%@#",TopicDic[@"name"]]];

        [self.ContentTextView becomeFirstResponder];
        textView.selectedRange = NSMakeRange(index + insertString.length, 0);
    };
    [self.navigationController pushViewController:atVC animated:YES];
}

#pragma mark - UIKeyboardNotification

- (void)keyboardWillShow:(NSNotification *)notification
{
    CGRect endRect = [[notification.userInfo objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    
    [UIView animateWithDuration:0.25 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        self.HeadGrayView.frame = CGRectMake(0, LL_ScreenHeight-41-endRect.size.height, LL_ScreenWidth, 41);
        [self.view layoutIfNeeded];
    } completion:nil];
}

- (void)keyboardWillHide:(NSNotification *)notification
{
    [UIView animateWithDuration:0.25 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        self.HeadGrayView.frame = CGRectMake(0, LL_ScreenHeight-LL_TabbarSafeBottomMargin-41, LL_ScreenWidth, 41+LL_TabbarSafeBottomMargin);
        [self.view layoutIfNeeded];
    } completion:nil];
}

#pragma mark - UITextViewDelegate

- (void)growingTextView:(HPGrowingTextView *)growingTextView willChangeHeight:(float)height
{
    if ((height + 14)>85) {
        self.ContentTextView.frame = CGRectMake(18, 16, LL_ScreenWidth-36, height + 14);
        
    }else{
        self.ContentTextView.frame = CGRectMake(18, 16, LL_ScreenWidth-36, 85);
    }
}

- (BOOL)growingTextViewShouldReturn:(HPGrowingTextView *)growingTextView
{
    [self.ContentTextView resignFirstResponder];
    return YES;
}

- (BOOL)growingTextView:(HPGrowingTextView *)growingTextView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text
{
    if ([text isEqualToString:@""])
    {
        NSRange selectRange = growingTextView.selectedRange;
        if (selectRange.length > 0)
        {
            //用户长按选择文本时不处理
            return YES;
        }
        
        // 判断删除的是一个@中间的字符就整体删除
        NSMutableString *string = [NSMutableString stringWithString:growingTextView.text];
        NSArray *matches = [self findAllAt];

        BOOL inAt = NO;
        NSInteger index = range.location;
        for (NSTextCheckingResult *match in matches)
        {
            NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
            if (NSLocationInRange(range.location, newRange))
            {
                inAt = YES;
                index = match.range.location;
                [string replaceCharactersInRange:match.range withString:@""];
                break;
            }
        }

        if (inAt)
        {
            growingTextView.text = string;
            growingTextView.selectedRange = NSMakeRange(index, 0);
            return NO;
        }
        
        // 判断删除的是话题就整体删除
        NSMutableString *Topstring = [NSMutableString stringWithString:growingTextView.text];
        NSArray *TopMas = [self findAllTopic];
        
        BOOL inTopic = NO;
        NSInteger Topindex = range.location;
        for (NSTextCheckingResult *match in TopMas)
        {
            NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
            if (NSLocationInRange(range.location, newRange))
            {
                inTopic = YES;
                Topindex = match.range.location;
                [Topstring replaceCharactersInRange:match.range withString:@""];
                break;
            }
        }
        
        if (inTopic)
        {
            growingTextView.text = Topstring;
            growingTextView.selectedRange = NSMakeRange(Topindex, 0);
            return NO;
        }
    }
    
    //判断是回车键就发送出去
    if ([text isEqualToString:@"\n"])
    {
        //growingTextView.text
        [self.ContentTextView resignFirstResponder];

        return NO;
    }
    
    return YES;
}

- (void)growingTextViewDidChange:(HPGrowingTextView *)growingTextView
{
    UITextRange *selectedRange = growingTextView.internalTextView.markedTextRange;
    NSString *newText = [growingTextView.internalTextView textInRange:selectedRange];

    if (newText.length < 1)
    {
        // 高亮输入框中的@
        UITextView *textView = self.ContentTextView.internalTextView;
        NSRange range = textView.selectedRange;
        
        NSMutableAttributedString *string = [[NSMutableAttributedString alloc] initWithString:textView.text];
        [string addAttribute:NSFontAttributeName value:kFont(18) range:NSMakeRange(0, string.string.length)];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            [string addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:NSMakeRange(0, string.string.length)];
        }else{
            [string addAttribute:NSForegroundColorAttributeName value:[UIColor blackColor] range:NSMakeRange(0, string.string.length)];
        }
        NSArray *matches = [self findAllAt];
        
        for (NSTextCheckingResult *match in matches)
        {
            [string addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(match.range.location, match.range.length - 1)];
        }
        
        NSArray *TopMas = [self findAllTopic];
        for (NSTextCheckingResult *match in TopMas)
        {
            [string addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(match.range.location, match.range.length)];
        }
        
        textView.attributedText = string;
        textView.selectedRange = range;
        
//        CGRect frame = textView.frame;
//        CGSize constraintSize = CGSizeMake(frame.size.width, MAXFLOAT);
//        CGSize size = [textView sizeThatFits:constraintSize];
//
//        if (size.height>78) {
//            textView.frame = CGRectMake(frame.origin.x, frame.origin.y, frame.size.width, size.height);
//            [self.ZPTJYtextView mas_remakeConstraints:^(MASConstraintMaker *make) {
//                make.left.equalTo(self.headTagTitleScrollV).offset(18);
//                make.top.equalTo(self.JianJietextView.mas_bottom).offset(60);
//                make.width.equalTo(LL_ScreenWidth-36);
//                make.height.equalTo(size.height);
//                make.bottom.equalTo(self.headTagTitleScrollV.bottom).offset(-18);
//            }];
//        }
    }
}

- (void)growingTextViewDidChangeSelection:(HPGrowingTextView *)growingTextView
{
    // 光标不能点落在@词中间
    NSRange range = growingTextView.selectedRange;
    if (range.length > 0)
    {
        // 选择文本时可以
        return;
    }
    
    NSArray *matches = [self findAllAt];
    
    for (NSTextCheckingResult *match in matches)
    {
        NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
        if (NSLocationInRange(range.location, newRange))
        {
            growingTextView.internalTextView.selectedRange = NSMakeRange(match.range.location + match.range.length, 0);
            break;
        }
    }
    
    NSArray *TopMas = [self findAllTopic];
    
    for (NSTextCheckingResult *match in TopMas)
    {
        NSRange newRange = NSMakeRange(match.range.location + 1, match.range.length - 1);
        if (NSLocationInRange(range.location, newRange))
        {
            growingTextView.internalTextView.selectedRange = NSMakeRange(match.range.location + match.range.length, 0);
            break;
        }
    }
}

- (NSArray<NSTextCheckingResult *> *)findAllAt
{
    // 找到文本中所有的@
    NSString *string = self.ContentTextView.text;
    
    NSArray * NameKeyArr = [self.UserDic allKeys];
    if (NameKeyArr.count>0) {
        NSMutableArray * AllArr = [[NSMutableArray alloc]init];
        for (int i = 0; i<NameKeyArr.count; i++) {
            NSString *insertString = [NSString stringWithFormat:kATFormat,NameKeyArr[i]];
            NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:insertString options:NSRegularExpressionCaseInsensitive error:nil];
            NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
            [AllArr addObjectsFromArray:matches];
        }
        NSArray *matches = AllArr;
        return matches;
    } else {
        NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:kATRegular options:NSRegularExpressionCaseInsensitive error:nil];
        NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
        
        return matches;
    }
}

- (NSArray<NSTextCheckingResult *> *)findAllTopic
{
    // 找到文本中所有的@
    NSString *string = self.ContentTextView.text;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:kTopicRegular options:NSRegularExpressionCaseInsensitive error:nil];
    NSArray *matches = [regex matchesInString:string options:NSMatchingReportProgress range:NSMakeRange(0, [string length])];
    return matches;
}



#pragma mark - Private

- (void)imagePickerView:(UIView *)view didFinishPickPhoto:(NSArray<UIImage *> *)photos {
    NSLog(@"%@",photos);
    self.imagearr = photos;
    if (self.imagearr.count>0) {
        self.imageP.hidden = NO;
    }else{
        self.imageP.hidden = YES;
    }
}

- (void)imagePickerView:(UIView *)view didFinishPickPhoto:(NSArray<UIImage *> *)photos withpicname:(NSArray<NSString *> *)PicNames{
    self.imagearr = photos;
    self.imgnamearr = PicNames;
}


- (void)ClickGoBack{
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"退出后,内容不可以保存哦～", nil) preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"退出" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        [self.navigationController popViewControllerAnimated:YES];
    }];
    [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

    UIAlertAction *ok = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        
    }];
    
    [alertController addAction:cancel];
    [alertController addAction:ok];
    
    [self presentViewController:alertController animated:YES completion:nil];
}

- (void)ClickRelease{
    if ([self.ZFJRStr isEqualToString:@"Yes"]) {//转发动态
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        NSArray *matches = [self findAllAt];
        
        NSString * ShowC = [NSString stringWithFormat:@"%@",self.ContentTextView.text];
        NSString * TiHuanWanStr = [self SendHuaTi];
        NSArray * NameKeyArr = [self.UserDic allKeys];
        if (matches.count>0) {
            for (NSTextCheckingResult *match in matches)
            {
                //根据下标一个取出@字符串
                NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location+1, match.range.length-2)];
                NSString *YBSTr = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                if ([NameKeyArr containsObject:sub]) {
                    NSString * PPUidS = [self.UserDic objectForKey:sub];
                    NSString * THStr = [NSString stringWithFormat:@"<a href=\"/profile/%@\" class=\"icon icon-at\" data-id=\"%@\">%@</a>",PPUidS,PPUidS,sub];
                    //这里就是替换字符串
                    TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:YBSTr withString:THStr];
                }
            }
        }
        NSString * DTID = [NSString stringWithFormat:@"%@",self.SelectModel.Dynamicid];
        [HttpTools DynamicFlowAddWithParams:@{@"content":TiHuanWanStr,@"tid":DTID} success:^(id  _Nonnull json) {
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
        if (self.BookView.hidden == NO) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            NSArray *matches = [self findAllAt];
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",self.ContentTextView.text];
            NSString * TiHuanWanStr = [self SendHuaTi];
            NSArray * NameKeyArr = [self.UserDic allKeys];
            if (matches.count>0) {
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location+1, match.range.length-2)];
                    NSString *YBSTr = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    if ([NameKeyArr containsObject:sub]) {
                        NSString * PPUidS = [self.UserDic objectForKey:sub];
                        NSString * THStr = [NSString stringWithFormat:@"<a href=\"/profile/%@\" class=\"icon icon-at\" data-id=\"%@\">%@</a>",PPUidS,PPUidS,sub];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:YBSTr withString:THStr];
                    }
                }
            }
            [HttpTools DynamicFlowAddWithParams:@{@"content":TiHuanWanStr,@"bid":[NSString stringWithFormat:@"%@",self.BookID]} success:^(id  _Nonnull json) {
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
        }else if (self.DXBookTableView.hidden == NO){
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
            NSArray *matches = [self findAllAt];
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",self.ContentTextView.text];
            NSString * TiHuanWanStr = [self SendHuaTi];
            NSArray * NameKeyArr = [self.UserDic allKeys];
            if (matches.count>0) {
                for (NSTextCheckingResult *match in matches)
                {
                    //根据下标一个取出@字符串
                    NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location+1, match.range.length-2)];
                    NSString *YBSTr = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                    if ([NameKeyArr containsObject:sub]) {
                        NSString * PPUidS = [self.UserDic objectForKey:sub];
                        NSString * THStr = [NSString stringWithFormat:@"<a href=\"/profile/%@\" class=\"icon icon-at\" data-id=\"%@\">%@</a>",PPUidS,PPUidS,sub];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:YBSTr withString:THStr];
                    }
                }
            }
            NSString * BIDStr = @"";
            for (int i = 0; i<self.DXBookAry.count; i++) {
                BookModel * model = self.DXBookAry[i];
                if (i == 0) {
                    BIDStr = [NSString stringWithFormat:@"%@",model._id];
                } else {
                    BIDStr = [NSString stringWithFormat:@"%@,%@",BIDStr,model._id];
                }
            }
            [HttpTools DynamicFlowAddWithParams:@{@"content":TiHuanWanStr,@"bid":BIDStr} success:^(id  _Nonnull json) {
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
            if (self.imageP.hidden == NO) {//图片动态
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
                    NSArray *matches = [self findAllAt];
                    
                    NSString * ShowC = [NSString stringWithFormat:@"%@",self.ContentTextView.text];
                    NSString * TiHuanWanStr = [self SendHuaTi];
                    NSArray * NameKeyArr = [self.UserDic allKeys];
                    if (matches.count>0) {
                        for (NSTextCheckingResult *match in matches)
                        {
                            //根据下标一个取出@字符串
                            NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location+1, match.range.length-2)];
                            NSString *YBSTr = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                            if ([NameKeyArr containsObject:sub]) {
                                NSString * PPUidS = [self.UserDic objectForKey:sub];
                                NSString * THStr = [NSString stringWithFormat:@"<a href=\"/profile/%@\" class=\"icon icon-at\" data-id=\"%@\">%@</a>",PPUidS,PPUidS,sub];
                                //这里就是替换字符串
                                TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:YBSTr withString:THStr];
                            }
                        }
                    }
                    [HttpTools DynamicFlowAddWithParams:@{@"content":TiHuanWanStr,@"urls":ShowStr} success:^(id  _Nonnull json) {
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
            }else{//纯文本动态
                [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
                NSArray *matches = [self findAllAt];//获取带@ 的数组下标
                
                NSString * ShowC = [NSString stringWithFormat:@"%@",self.ContentTextView.text];
                NSString * TiHuanWanStr = [self SendHuaTi];
                NSArray * NameKeyArr = [self.UserDic allKeys];
                if (matches.count>0) {
                    for (NSTextCheckingResult *match in matches)
                    {
                        //根据下标一个取出@字符串
                        NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location+1, match.range.length-2)];
                        NSString *YBSTr = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                        if ([NameKeyArr containsObject:sub]) {
                            NSString * PPUidS = [self.UserDic objectForKey:sub];
                            NSString * THStr = [NSString stringWithFormat:@"<a href=\"/profile/%@\" class=\"icon icon-at\" data-id=\"%@\">%@</a>",PPUidS,PPUidS,sub];
                            //这里就是替换字符串
                            TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:YBSTr withString:THStr];
                        }
                    }
                }
                [HttpTools DynamicFlowAddWithParams:@{@"content":TiHuanWanStr} success:^(id  _Nonnull json) {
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
        }
    }
}

- (NSString *)SendHuaTi{

    NSArray *TopMatches = [self findAllTopic];
    
    NSString * ShowC = [NSString stringWithFormat:@"%@",self.ContentTextView.text];
    NSString * TiHuanWanStr = ShowC;
    NSArray * TopNameKeyArr = [self.TopicDic allKeys];
    if (TopMatches.count>0) {
        if (TopMatches.count == TopNameKeyArr.count) {
            for (NSTextCheckingResult *match in TopMatches)
            {
                //根据下标一个取出@字符串
                NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                NSString *YBSTr = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                if ([TopNameKeyArr containsObject:sub]) {
                    NSString * PPUidS = [self.TopicDic objectForKey:sub];
                    NSString * THStr = [NSString stringWithFormat:@"<em class=\"topic\" data-id=\"%@\">%@</em>",PPUidS,sub];
                    //这里就是替换字符串
                    TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:YBSTr withString:THStr];
                }
            }
        }else{//有重复的话题
            NSMutableArray * NewMutArr = [[NSMutableArray alloc]initWithArray:TopNameKeyArr];
            for (NSTextCheckingResult *match in TopMatches)
            {
                //根据下标一个取出@字符串
                NSString *sub = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                NSString *YBSTr = [ShowC substringWithRange:NSMakeRange(match.range.location, match.range.length)];
                if ([NewMutArr containsObject:sub]) {
                    NSString * PPUidS = [self.TopicDic objectForKey:sub];
                    NSString * THStr = [NSString stringWithFormat:@"<em class=\"topic\" data-id=\"%@\">%@</em>",PPUidS,sub];
                    //这里就是替换字符串
                    TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:YBSTr withString:THStr];
                    [NewMutArr removeObject:sub];
                }
            }
        }
    }
    return TiHuanWanStr;
}

@end
