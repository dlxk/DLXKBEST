//
//  TestGGViewController.m
//  DLXK
//
//  Created by dlxk on 2021/9/24.
//

#import "TestGGViewController.h"
#import "GADTMediumTemplateView.h"
#import "GADTTemplateView.h"
#import <AdSupport/AdSupport.h>
@import GoogleMobileAds;
@interface TestGGViewController ()<GADNativeAdLoaderDelegate, GADVideoControllerDelegate,GADNativeAdDelegate>

@property(nonatomic, strong) GADAdLoader *adLoader;
@property(nonatomic, strong) GADTMediumTemplateView *nativeAdView;

@property(nonatomic, strong) GADBannerView *bannerView;
@end

@implementation TestGGViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
//    NSString * idfa = [ASIdentifierManager.sharedManager advertisingIdentifier].UUIDString;
    
    self.bannerView = [[GADBannerView alloc]
          initWithAdSize:GADAdSizeBanner];
    [self addBannerViewToView:self.bannerView];
    
    self.bannerView.adUnitID = @"ca-app-pub-3940256099942544/3986624511";
    self.bannerView.rootViewController = self;
//     Step 1: Create an inline adaptive banner ad size. This size is used to
//     request your adaptive banner. You can pass in the width of the device, or set
//     your own width. This example sets a static width.
//    GADAdSize *adSize = GADCurrentOrientationInlineAdaptiveBannerAdSizeWithWidth(320);
//     Step 2: Create banner with the inline size and set ad unit ID.
//    GADBannerView bannerView = [[GADBannerView alloc] initWithAdSize:adSize];
    
//    UIView * TopView = [[UIView alloc]init];
//    TopView.frame = CGRectMake(0, LL_StatusBarAndNavigationBarHeight+70, LL_ScreenWidth, 70);
//    [self.view addSubview:TopView];
//    [TopView addSubview:self.bannerView];
    

    
    
    GADTMediumTemplateView *templateView = [[GADTMediumTemplateView alloc] initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, 450)];
    _nativeAdView = templateView;
//    nativeAd.delegate = self;
    
    UIView * BoView = [[UIView alloc]init];
    BoView.frame = CGRectMake(0, LL_ScreenHeight-550, LL_ScreenWidth, 450);
    [self.view addSubview:BoView];
    [BoView addSubview:templateView];
    
    NSString *myBlueColor = @"#FF544C";
    NSDictionary *styles = @{
        GADTNativeTemplateStyleKeyCallToActionFont : [UIFont systemFontOfSize:14.0],
        GADTNativeTemplateStyleKeyCallToActionFontColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyCallToActionBackgroundColor :
            [GADTTemplateView colorFromHexString:myBlueColor],
        GADTNativeTemplateStyleKeySecondaryFont : [UIFont systemFontOfSize:12.0],
        GADTNativeTemplateStyleKeySecondaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeySecondaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyPrimaryFont : [UIFont systemFontOfSize:16],
        GADTNativeTemplateStyleKeyPrimaryFontColor : HexStringColor(@"#212121"),
        GADTNativeTemplateStyleKeyPrimaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyTertiaryFont : [UIFont systemFontOfSize:12],
        GADTNativeTemplateStyleKeyTertiaryFontColor : HexStringColor(@"#9C9C9C"),
        GADTNativeTemplateStyleKeyTertiaryBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyMainBackgroundColor : UIColor.whiteColor,
        GADTNativeTemplateStyleKeyCornerRadius : [NSNumber numberWithFloat:4.0],
    };

    templateView.styles = styles;

    // STEP 6: Set the ad for your template to render.
//    templateView.nativeAd = nativeAd;

    // STEP 7 (Optional): If you'd like your template view to span the width of your
    // superview call this method.
    [templateView addHorizontalConstraintsToSuperviewWidth];
    [templateView addVerticalCenterConstraintToSuperview];

    GADMultipleAdsAdLoaderOptions *multipleAdsOptions =
          [[GADMultipleAdsAdLoaderOptions alloc] init];
    multipleAdsOptions.numberOfAds = 5;

    self.adLoader = [[GADAdLoader alloc] initWithAdUnitID:@"ca-app-pub-2684829581045710/9702337534"
              rootViewController:self
                         adTypes:@[GADAdLoaderAdTypeNative]
                         options:@[multipleAdsOptions]];
    self.adLoader.delegate = self;
    
//    GADMobileAds.sharedInstance.requestConfiguration.testDeviceIdentifiers =
//        @[@"2077ef9a63d2b398840261c8221a0c9b"];
    [self.adLoader loadRequest:[GADRequest request]];
    
    // Do any additional setup after loading the view.
}

- (void)bannerViewDidReceiveAd:(GADBannerView *)bannerView {
  // Add bannerView to view and add constraints as above.
  [self addBannerViewToView:self.bannerView];
}

- (void)addBannerViewToView:(UIView *)bannerView {
  bannerView.translatesAutoresizingMaskIntoConstraints = NO;
  [self.view addSubview:bannerView];
  [self.view addConstraints:@[
    [NSLayoutConstraint constraintWithItem:bannerView
                               attribute:NSLayoutAttributeBottom
                               relatedBy:NSLayoutRelationEqual
                                  toItem:self.bottomLayoutGuide
                               attribute:NSLayoutAttributeTop
                              multiplier:1
                                constant:0],
    [NSLayoutConstraint constraintWithItem:bannerView
                               attribute:NSLayoutAttributeCenterX
                               relatedBy:NSLayoutRelationEqual
                                  toItem:self.view
                               attribute:NSLayoutAttributeCenterX
                              multiplier:1
                                constant:0]
                                ]];
}

//原生广告加载后发送给代理的消息
- (void)adLoader:(GADAdLoader *)adLoader
    didReceiveNativeAd:(GADNativeAd *)nativeAd {
    NSLog(@"请求广告成功");
    nativeAd.delegate = self;
    _nativeAdView.nativeAd = nativeAd;
    [_nativeAdView addHorizontalConstraintsToSuperviewWidth];
    [_nativeAdView addVerticalCenterConstraintToSuperview];
    
   // A native ad has loaded, and can be displayed.
}

//广告加载程序已完成广告加载，针对该请求不会报告任何其他广告或错误。
- (void)adLoaderDidFinishLoading:(GADAdLoader *) adLoader {
    NSLog(@"已完成广告加载");
  // The adLoader has finished loading ads, and a new request can be sent.
}

//无法加载广告时 尽量不要尝试使用 adLoader:didFailToReceiveAdWithError: 代理方法加载新广告。如果您实在是必须使用 adLoader:didFailToReceiveAdWithError: 加载广告，请限制广告加载的重试次数，以免在网络连接受限等情况下连续发生广告请求失败。
- (void)adLoader:(GADAdLoader *)adLoader didFailToReceiveAdWithError:(NSError *)error{
    NSLog(@"无法加载广告%@",error);
}


- (void)nativeAdDidRecordImpression:(GADNativeAd *)nativeAd {
  // The native ad was shown.
}

- (void)nativeAdDidRecordClick:(GADNativeAd *)nativeAd {
  // The native ad was clicked on.
}

- (void)nativeAdWillPresentScreen:(GADNativeAd *)nativeAd {
  // The native ad will present a full screen view.
}

- (void)nativeAdWillDismissScreen:(GADNativeAd *)nativeAd {
  // The native ad will dismiss a full screen view.
}

- (void)nativeAdDidDismissScreen:(GADNativeAd *)nativeAd {
  // The native ad did dismiss a full screen view.
}

- (void)nativeAdWillLeaveApplication:(GADNativeAd *)nativeAd {
  // The native ad will cause the application to become inactive and
  // open a new application.
}

@end
