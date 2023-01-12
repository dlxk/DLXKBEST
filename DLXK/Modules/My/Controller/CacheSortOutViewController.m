//
//  CacheSortOutViewController.m
//  DLXK
//
//  Created by dlxk on 2021/9/7.
//

#import "CacheSortOutViewController.h"
#import "CacheManagementViewController.h"
#import "ListenMyDownloadViewController.h"

#import <SDWebImage/SDImageCache.h>
@interface CacheSortOutViewController ()
@property (nonatomic, strong) UILabel *QTHCSizeLab;

@property (nonatomic, strong) UILabel *ChapterSizeLab;

@property (nonatomic, strong) UILabel *ListenSizeLab;
@end

@implementation CacheSortOutViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    
    
    float tmpSize = [[SDImageCache sharedImageCache] getSize]/1024.0/1024.0;
    _QTHCSizeLab.text = [NSString stringWithFormat:@"%.2fM",tmpSize];
    
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSString *dirPath = [docPath stringByAppendingPathComponent:@"/BookChapterCacheNew"];
    NSLog(@"dirPath = %@",dirPath);
    BOOL isDirExist= [fm fileExistsAtPath:dirPath];
    //判断文件夹是否存在
    if (isDirExist) {
//        NSLog(@"文件夹存在");
        _ChapterSizeLab.text = [NSString stringWithFormat:@"%lluK",[self folderSizeAtPath:dirPath]];
    }else{
        NSLog(@"文件夹不存在");
        _ChapterSizeLab.text = @"0.00M";
    }

    
    NSFileManager *MMM = [NSFileManager defaultManager];
    NSString *MMMPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSString *YYMPath = [MMMPath stringByAppendingPathComponent:@"/BookChapterListenBookCache"];
    BOOL isMMMExist= [MMM fileExistsAtPath:YYMPath];
    //判断文件夹是否存在
    if (isMMMExist) {
//        NSLog(@"文件夹存在");
        _ListenSizeLab.text = [NSString stringWithFormat:@"%lluK",[self folderSizeAtPath:YYMPath]];
    }else{
        _ListenSizeLab.text = @"0.00M";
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

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = Localized(@"缓存整理", nil);
    self.view.backgroundColor = [UIColor whiteColor];
    
    UILabel *HeadNavigationTitleLab = [[UILabel alloc]init];
    HeadNavigationTitleLab.font = kFont(18);
    HeadNavigationTitleLab.textColor = HexStringColor(@"222222");
    HeadNavigationTitleLab.frame = CGRectMake(16, 18, LL_ScreenWidth, 25);
    HeadNavigationTitleLab.text = Localized(@"清除其他缓存", nil);
    [self.view addSubview:HeadNavigationTitleLab];
    
    _QTHCSizeLab = [[UILabel alloc]init];
    _QTHCSizeLab.textColor = HexStringColor(@"#9C9C9C");
    _QTHCSizeLab.textAlignment = 2;
    _QTHCSizeLab.font = kFont(16);
    _QTHCSizeLab.frame = CGRectMake(0, 18, LL_ScreenWidth-42, 25);
    [self.view addSubview:_QTHCSizeLab];
    
    UIImageView * QTrightImg = [[UIImageView alloc]init];
    QTrightImg.frame = CGRectMake(LL_ScreenWidth-12-18, 19+6, 12, 12);
    QTrightImg.image = [UIImage imageNamed:@"My_icon_Right26"];
    [self.view addSubview:QTrightImg];
    
    UIView* markLabel = [[UIView alloc]initWithFrame:CGRectMake(18,  61, LL_ScreenWidth-36, 1)];
    markLabel.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:markLabel];
    
    UILabel *LWJLLab = [[UILabel alloc]init];
    LWJLLab.font = kFont(18);
    LWJLLab.textColor = HexStringColor(@"222222");
    LWJLLab.frame = CGRectMake(16, 79, LL_ScreenWidth, 25);
    LWJLLab.text = Localized(@"清除已下载章节", nil);
    [self.view addSubview:LWJLLab];
    
    _ChapterSizeLab = [[UILabel alloc]init];
    _ChapterSizeLab.textColor = HexStringColor(@"#9C9C9C");
    _ChapterSizeLab.textAlignment = 2;
    _ChapterSizeLab.font = kFont(16);
    _ChapterSizeLab.frame = CGRectMake(0, 79, LL_ScreenWidth-42, 25);
    [self.view addSubview:_ChapterSizeLab];
    
    UIImageView * CHrightImg = [[UIImageView alloc]init];
    CHrightImg.frame = CGRectMake(LL_ScreenWidth-12-18, 79+6, 12, 12);
    CHrightImg.image = [UIImage imageNamed:@"My_icon_Right26"];
    [self.view addSubview:CHrightImg];
    
    UIView* markLabel222 = [[UIView alloc]initWithFrame:CGRectMake(18,  122, LL_ScreenWidth-36, 1)];
    markLabel222.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:markLabel222];
    
    UILabel *YPWJLab = [[UILabel alloc]init];
    YPWJLab.font = kFont(18);
    YPWJLab.textColor = HexStringColor(@"222222");
    YPWJLab.frame = CGRectMake(16, 140, LL_ScreenWidth, 25);
    YPWJLab.text = Localized(@"清除已下载音频文件", nil);
    [self.view addSubview:YPWJLab];
    
    _ListenSizeLab = [[UILabel alloc]init];
    _ListenSizeLab.textColor = HexStringColor(@"#9C9C9C");
    _ListenSizeLab.textAlignment = 2;
    _ListenSizeLab.font = kFont(16);
    _ListenSizeLab.frame = CGRectMake(0, 140, LL_ScreenWidth-42, 25);
    [self.view addSubview:_ListenSizeLab];
    
    UIImageView * LIsrightImg = [[UIImageView alloc]init];
    LIsrightImg.frame = CGRectMake(LL_ScreenWidth-12-18, 140+6, 12, 12);
    LIsrightImg.image = [UIImage imageNamed:@"My_icon_Right26"];
    [self.view addSubview:LIsrightImg];
    
    UIView* markLabel333 = [[UIView alloc]initWithFrame:CGRectMake(18,  183, LL_ScreenWidth-36, 1)];
    markLabel333.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:markLabel333];
    
    UIButton * TJPBtn = [[UIButton alloc]init];
    TJPBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, 61);
    [TJPBtn addTarget:self action:@selector(ClickTjpBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:TJPBtn];
    
    UIButton * LWBtn = [[UIButton alloc]init];
    LWBtn.frame = CGRectMake(0, 61, LL_ScreenWidth, 61);
    [LWBtn addTarget:self action:@selector(ClickLWBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:LWBtn];
    
    UIButton * YYBtn = [[UIButton alloc]init];
    YYBtn.frame = CGRectMake(0, 122, LL_ScreenWidth, 61);
    [YYBtn addTarget:self action:@selector(ClickYYBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:YYBtn];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        
        HeadNavigationTitleLab.textColor = HexStringColor(@"#FFFFFF");
        _QTHCSizeLab.textColor = HexStringColor(@"#9E9E9E");
        QTrightImg.image = [UIImage imageNamed:@"My_icon_Right26_Dark"];
        markLabel.backgroundColor = HexStringColor(@"#313131");
        
        LWJLLab.textColor = HexStringColor(@"FFFFFF");
        _ChapterSizeLab.textColor = HexStringColor(@"#9E9E9E");
        CHrightImg.image = [UIImage imageNamed:@"My_icon_Right26_Dark"];
        markLabel222.backgroundColor = HexStringColor(@"#313131");
        
        YPWJLab.textColor = HexStringColor(@"FFFFFF");
        _ListenSizeLab.textColor = HexStringColor(@"#9E9E9E");
        LIsrightImg.image = [UIImage imageNamed:@"My_icon_Right26_Dark"];
        markLabel333.backgroundColor = HexStringColor(@"#313131");
    }
    // Do any additional setup after loading the view.
}

- (void)ClickTjpBtn{
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"提示",nil)message:Localized(@"确定清除本地缓存吗？",nil) preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:Localized(@"确定",nil) style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [[SDImageCache sharedImageCache] clearDiskOnCompletion:^{
            float tmpSize = [[SDImageCache sharedImageCache] getSize]/1024.0/1024.0;
            self.QTHCSizeLab.text = [NSString stringWithFormat:@"%.2fM",tmpSize];
        }];

    }];
    UIAlertAction *okAction = [UIAlertAction actionWithTitle:Localized(@"取消",nil) style:UIAlertActionStyleDefault handler:nil];
    [alertController addAction:okAction];
    [alertController addAction:cancelAction];
    [self presentViewController:alertController animated:YES completion:nil];
}

- (void)ClickLWBtn{
    CacheManagementViewController *VC = [[CacheManagementViewController alloc]init];
    VC.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)ClickYYBtn{
    ListenMyDownloadViewController *vc = [[ListenMyDownloadViewController alloc] init];
    vc.hidesBottomBarWhenPushed = YES;
    [self.navigationController pushViewController:vc animated:YES];
}
@end
