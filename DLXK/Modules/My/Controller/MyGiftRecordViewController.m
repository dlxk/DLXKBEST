//
//  MyGiftRecordViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/26.
//

#import "MyGiftRecordViewController.h"
#import "GiftsViewController.h"
#import "TicketsViewController.h"
@interface MyGiftRecordViewController ()

@end

@implementation MyGiftRecordViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];

}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = Localized(@"赠礼记录", nil);
    self.view.backgroundColor = [UIColor whiteColor];
    
    UILabel *HeadNavigationTitleLab = [[UILabel alloc]init];
    HeadNavigationTitleLab.font = kFont(18);
    HeadNavigationTitleLab.textColor = HexStringColor(@"222222");
    HeadNavigationTitleLab.frame = CGRectMake(18, 18, LL_ScreenWidth-36, 25);
    HeadNavigationTitleLab.text = Localized(@"ticketsRecordsTitle", nil);
    [self.view addSubview:HeadNavigationTitleLab];
    
    UIView* markLabel = [[UIView alloc]initWithFrame:CGRectMake(16,  61, LL_ScreenWidth-32, 1)];
    markLabel.backgroundColor = HexStringColor(@"#F7F7F7");
    [self.view addSubview:markLabel];
    
    UILabel *LWJLLab = [[UILabel alloc]init];
    LWJLLab.font = kFont(18);
    LWJLLab.textColor = HexStringColor(@"222222");
    LWJLLab.frame = CGRectMake(18, 79, LL_ScreenWidth-36, 25);
    LWJLLab.text = Localized(@"MyLiWuJiLuTitle", nil);
    [self.view addSubview:LWJLLab];
    
    UIButton * TJPBtn = [[UIButton alloc]init];
    TJPBtn.frame = CGRectMake(0, 0, LL_ScreenWidth, 61);
    [TJPBtn addTarget:self action:@selector(ClickTjpBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:TJPBtn];
    
    UIButton * LWBtn = [[UIButton alloc]init];
    LWBtn.frame = CGRectMake(0, 61, LL_ScreenWidth, 61);
    [LWBtn addTarget:self action:@selector(ClickLWBtn) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:LWBtn];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        
        HeadNavigationTitleLab.textColor = HexStringColor(@"#FFFFFF");
        LWJLLab.textColor = HexStringColor(@"#FFFFFF");
        markLabel.backgroundColor = HexStringColor(@"#313131");

    }
    // Do any additional setup after loading the view.
}

- (void)ClickTjpBtn{
    TicketsViewController *VC = [[TicketsViewController alloc]init];
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)ClickLWBtn{
    GiftsViewController *VC = [[GiftsViewController alloc]init];
    [self.navigationController pushViewController:VC animated:YES];
}
@end
