//
//  MyHelpCenterViewController.m
//  DLXK
//
//  Created by dlxk on 2021/8/26.
//

#import "MyHelpCenterViewController.h"
#import <WebKit/WebKit.h>
#import "NewMessageDetailViewController.h"
#import "HelpAndFeedbackViewController.h"
@interface MyHelpCenterViewController ()<WKNavigationDelegate>
@property (nonatomic, strong) WKWebView *webView;
@end

@implementation MyHelpCenterViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = NSLocalizedStringForKey(@"MyHelpZXTitle", nil);
    self.view.backgroundColor =  [UIColor whiteColor];
    
    UIButton *backButton = [[UIButton alloc]init];
    backButton.frame = CGRectMake(0, 0, 44, 44);//上边界、左边界、下边界、右边界
    [backButton setImageEdgeInsets:UIEdgeInsetsMake(13,3,13,23)];
    [backButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateNormal];
    [backButton setImage:[UIImage imageNamed:@"nav_back_black"] forState:UIControlStateHighlighted];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        [backButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateNormal];
        [backButton setImage:[UIImage imageNamed:@"nav_back_black_Dark"] forState:UIControlStateHighlighted];
    }
    [backButton addTarget:self action:@selector(LgoBack) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:backButton];
    
    
    [self.view addSubview:self.webView];
    
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/help/", NSLocalizedStringForKey(@"requestDomain", nil)]] cachePolicy:NSURLRequestReloadIgnoringCacheData timeoutInterval:20];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.webView.backgroundColor = HexStringColor(@"#1F1F1F");
        request = [NSURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/help/?type=night", NSLocalizedStringForKey(@"requestDomain", nil)]] cachePolicy:NSURLRequestReloadIgnoringCacheData timeoutInterval:20];
    }
    [self.webView loadRequest:request];
    
    UIView *boview = [[UIView alloc] init];
    boview.frame = CGRectMake(LL_ScreenWidth/2.0-110.5,LL_ScreenHeight-44-LL_TabbarSafeBottomMargin-LL_StatusBarAndNavigationBarHeight,221,44);
    boview.alpha = 1.0;
    boview.layer.cornerRadius = 22;
    boview.layer.masksToBounds = YES;
    boview.backgroundColor = HexStringColor(@"#FF544C");
    [self.view addSubview:boview];
    
    UIButton * yjfkbtn = [[UIButton alloc]init];
    yjfkbtn.frame = CGRectMake(0, 0, 110.5, 44);
    [yjfkbtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    [yjfkbtn setTitle:Localized(@"意见反馈", nil) forState:UIControlStateNormal];
    yjfkbtn.titleLabel.font = kFont(16);
    [yjfkbtn addTarget:self action:@selector(ClickYJFK) forControlEvents:UIControlEventTouchUpInside];
    [boview addSubview:yjfkbtn];
    
    UIButton * zxkfbtn = [[UIButton alloc]init];
    zxkfbtn.frame = CGRectMake(110.5, 0, 110.5, 44);
    [zxkfbtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    [zxkfbtn setTitle:Localized(@"在线客服", nil) forState:UIControlStateNormal];
    zxkfbtn.titleLabel.font = kFont(16);
    [zxkfbtn addTarget:self action:@selector(ClickZXKF) forControlEvents:UIControlEventTouchUpInside];
    [boview addSubview:zxkfbtn];
    
    UIView * lineView = [[UIView alloc]init];
    lineView.frame = CGRectMake(110.5-0.5, 14, 1, 16);
    lineView.backgroundColor = HexStringColor(@"#FFFFFF");
    [boview addSubview:lineView];
    
}

- (void)ClickYJFK{
    HelpAndFeedbackViewController *centerVc = [[HelpAndFeedbackViewController alloc] init];
    [self.navigationController pushViewController:centerVc animated:YES];
}

- (void)ClickZXKF{
    NewMessageDetailViewController *centerVc = [[NewMessageDetailViewController alloc] init];
    centerVc.userId = @"0";
    centerVc.userName = @"读乐";
    [self.navigationController pushViewController:centerVc animated:YES];
}

- (void)LgoBack{
    if (_webView.canGoBack == YES) {
        [_webView goBack];
    }else{
        [self.navigationController popViewControllerAnimated:YES];
    }
    
}

- (WKWebView *)webView {
    if (!_webView) {
        _webView = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, screenWidth, screenHeight - NavigationHeight-LL_TabbarSafeBottomMargin-49) configuration:[[WKWebViewConfiguration alloc] init]];
        // 导航代理
        _webView.navigationDelegate = self;
        // 是否允许手势左滑返回上一级, 类似导航控制的左滑返回
        _webView.allowsBackForwardNavigationGestures = YES;
    }
    return _webView;
}

@end
