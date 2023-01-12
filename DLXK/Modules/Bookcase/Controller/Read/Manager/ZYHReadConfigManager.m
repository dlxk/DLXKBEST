//
//  ZYHReadConfigManager.m
//  DLXK
//
//  Created by dlxk on 2021/6/11.
//

#import "ZYHReadConfigManager.h"

#import "UIColor+ToImage.h"
@implementation ZYHReadConfigManager
+ (ZYHReadConfigManager *)sharedInstance {
    static ZYHReadConfigManager *sharedInstance = nil;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        NSData *ReadConfigData = [UserDefaults objectForKey:kAppReadConfigData];
        if (ReadConfigData != nil) {
            NSDictionary * ReadConfigDic = [NSKeyedUnarchiver unarchiveObjectWithData:ReadConfigData];
            sharedInstance = [[self alloc] init];
            sharedInstance.fontSize = [ReadConfigDic[@"fontSize"] floatValue];
            sharedInstance.lineSpace = [ReadConfigDic[@"lineSpace"] floatValue];
            sharedInstance.fontName = [NSString stringWithFormat:@"%@",ReadConfigDic[@"fontName"]];
            sharedInstance.LookfontName = [NSString stringWithFormat:@"%@",ReadConfigDic[@"LookfontName"]];
            if ([ReadConfigDic[@"theme"] intValue] == 1) {
                sharedInstance.theme = ZYHWhiteTheme;
            }else if ([ReadConfigDic[@"theme"] intValue] == 2) {
                sharedInstance.theme = ZYHBrownTheme;
            }else if ([ReadConfigDic[@"theme"] intValue] == 3) {
                sharedInstance.theme = ZYHYellowTheme;
            }else if ([ReadConfigDic[@"theme"] intValue] == 4) {
                sharedInstance.theme = ZYHBlueTheme;
            }else if ([ReadConfigDic[@"theme"] intValue] == 5) {
                sharedInstance.theme = ZYHGreenTheme;
            }else {
                sharedInstance.theme = ZYHPurpleTheme;
            }
            
            if ([ReadConfigDic[@"pageType"] intValue] == 1) {
                sharedInstance.pageType = ZYHRealTypePage;
            }else if ([ReadConfigDic[@"pageType"] intValue] == 2) {
                sharedInstance.pageType = ZYHCoverPage;
            }else if ([ReadConfigDic[@"pageType"] intValue] == 3) {
                sharedInstance.pageType = ZYHSliderPage;
            }else {
                sharedInstance.pageType = ZYHScrollPage;
            }
            
            sharedInstance.OpenDarkstyle = [ReadConfigDic[@"OpenDarkstyle"] boolValue];
            sharedInstance.OpenZZYHS = [ReadConfigDic[@"OpenZZYHS"] boolValue];
            sharedInstance.OpenDuanPing = [ReadConfigDic[@"OpenDuanPing"] boolValue];
        }else{
            sharedInstance = [[self alloc] init];
            sharedInstance.fontSize = 20;
            sharedInstance.lineSpace = 1;
            sharedInstance.fontName = @"";
            sharedInstance.LookfontName = @"";
            sharedInstance.backgroundImg = [UIImage stretchableImageNamed:@"ReadBrownPaperBgImg"];
//            sharedInstance.firstLineHeadIndent = sharedInstance.fontSize * 2;
            sharedInstance.brightness = kConfigMaxBrightnessValue;
            sharedInstance.theme = ZYHYellowTheme;
            sharedInstance.pageType = ZYHRealTypePage;
            sharedInstance.OpenDarkstyle = NO;
            sharedInstance.OpenZZYHS = NO;
            sharedInstance.OpenDuanPing = NO;
            NSDictionary * MRConfigDic = @{@"fontSize":@"20",
                                           @"lineSpace":@"1",
                                           @"fontName":@"",
                                           @"LookfontName":@"",
                                           @"theme":@"2",
                                           @"pageType":@"1",
                                           @"OpenDarkstyle":@"NO",
                                           @"OpenZZYHS":@"NO",
                                           @"OpenDuanPing":@"NO",
            };
            NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:MRConfigDic];
            [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppReadConfigData];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    });

    return sharedInstance;
}

-(CGFloat)chapterFontSize
{
    return self.fontSize+8;
}

-(CGFloat)chapterLineSpace
{
//    return self.chapterFontSize*self.lineSpace-self.chapterFontSize;
    return self.chapterFontSize*self.lineSpace;
}

-(void)setTheme:(ZYHThemeType)theme
{
    if (_OpenDarkstyle == YES) {
        self.fontColor = HexStringColor(@"#9699A0");
        self.samllCharpterColor = UIColorFromRGBALPHA(0x7B7D82,1.0);
        self.backgroundImg = [HexStringColor(@"#1D1F1F") createImage];
        self.toolColor = HexStringColor(@"#1D1F1F");
        self.ZZYHSColor = UIColorFromRGBALPHA(0x898989,0.2);
        self.BuyBtnBgColor = HexStringColor(@"#9699A0");
        self.TCBGColor = HexStringColor(@"#262727");
        self.JRSJBtnBgColor = HexStringColor(@"#6C6E75");
        self.SetViewTextColor = HexStringColor(@"#7F8188");
        self.SliderLeftColor = HexStringColor(@"#555555");
        self.SliderRightColor = HexStringColor(@"#343535");
        self.BKWXZColor = HexStringColor(@"#424242");
    }else{
        switch (theme) {
            case ZYHWhiteTheme:
                self.fontColor = HexStringColor(@"#333333");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x868686,1.0);
                self.backgroundImg = [HexStringColor(@"#F7F7F7") createImage];
                self.toolColor = HexStringColor(@"#F7F7F7");
                self.ZZYHSColor = UIColorFromRGBALPHA(0x727272,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#6A6565");
                self.TCBGColor = HexStringColor(@"#E6E6E6");
                self.JRSJBtnBgColor = HexStringColor(@"#5F5E5E");
                self.SetViewTextColor = HexStringColor(@"#707070");
                self.SliderLeftColor = HexStringColor(@"#BEBEBE");
                self.SliderRightColor = HexStringColor(@"#F1F1F1");
                self.BKWXZColor = HexStringColor(@"#C8C8C8");
                break;
            case ZYHBrownTheme://褐色
//                self.fontColor = HexStringColor(@"#27231B");
//                self.samllCharpterColor = UIColorFromRGBALPHA(0xA29474,1.0);
//                self.backgroundImg = [UIImage imageNamed:@"ReadBrownPaperBgImg"];
//                self.toolColor = HexStringColor(@"#FAEED6");
//                self.ZZYHSColor = UIColorFromRGBALPHA(0xD5AB55,0.2);
//                self.BuyBtnBgColor = HexStringColor(@"#9D8659");
                self.fontColor = HexStringColor(@"#27231B");
                self.samllCharpterColor = UIColorFromRGBALPHA(0xA29474,1.0);
                self.backgroundImg = [HexStringColor(@"#FAEED6") createImage];
                self.toolColor = HexStringColor(@"#FAEED6");
                self.ZZYHSColor = UIColorFromRGBALPHA(0xD5AB55,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#9D8659");
                self.TCBGColor = HexStringColor(@"#EADBBE");
                self.JRSJBtnBgColor = HexStringColor(@"#846A38");
                self.SetViewTextColor = HexStringColor(@"#9A7D44");
                self.SliderLeftColor = HexStringColor(@"#DAC190");
                self.SliderRightColor = HexStringColor(@"#F4E6CB");
                self.BKWXZColor = HexStringColor(@"#DAC396");
                break;
            case ZYHYellowTheme:
                self.fontColor = HexStringColor(@"#27231B");
                self.samllCharpterColor = UIColorFromRGBALPHA(0xA29474,1.0);
                self.backgroundImg = [HexStringColor(@"#FAEED6") createImage];
                self.toolColor = HexStringColor(@"#FAEED6");
                self.ZZYHSColor = UIColorFromRGBALPHA(0xD5AB55,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#9D8659");
                self.TCBGColor = HexStringColor(@"#EADBBE");
                self.JRSJBtnBgColor = HexStringColor(@"#846A38");
                self.SetViewTextColor = HexStringColor(@"#9A7D44");
                self.SliderLeftColor = HexStringColor(@"#DAC190");
                self.SliderRightColor = HexStringColor(@"#F4E6CB");
                self.BKWXZColor = HexStringColor(@"#DAC396");
                break;
            case ZYHBlueTheme:
                self.fontColor = HexStringColor(@"#242C39");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x79808F,1.0);
                self.backgroundImg = [HexStringColor(@"#E8F3FF") createImage];
                self.toolColor = HexStringColor(@"#E8F3FF");
                self.ZZYHSColor = UIColorFromRGBALPHA(0x557FAD,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#3E6994");
                self.TCBGColor = HexStringColor(@"#D0E1F3");
                self.JRSJBtnBgColor = HexStringColor(@"#5383B6");
                self.SetViewTextColor = HexStringColor(@"#6387AD");
                self.SliderLeftColor = HexStringColor(@"#9CBBDD");
                self.SliderRightColor = HexStringColor(@"#DCEBFB");
                self.BKWXZColor = HexStringColor(@"#B9D0E9");
                break;
            case ZYHGreenTheme:
                self.fontColor = HexStringColor(@"#243933");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x808C80,1.0);
                self.backgroundImg = [HexStringColor(@"#CFDFCC") createImage];
                self.toolColor = HexStringColor(@"#CFDFCC");
                self.ZZYHSColor = UIColorFromRGBALPHA(0x4D9D48,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#458C6E");
                self.TCBGColor = HexStringColor(@"#DEEADC");
                self.JRSJBtnBgColor = HexStringColor(@"#61855B");
                self.SetViewTextColor = HexStringColor(@"#778E73");
                self.SliderLeftColor = HexStringColor(@"#A1C79A");
                self.SliderRightColor = HexStringColor(@"#CCE1C8");
                self.BKWXZColor = HexStringColor(@"#B3D3AC");
                break;
            case ZYHPurpleTheme://紫色粉色
                self.fontColor = HexStringColor(@"#392434");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x715E61,1.0);
                self.backgroundImg = [HexStringColor(@"#FFE4E6") createImage];
                self.toolColor = HexStringColor(@"#FFE4E6");
                self.ZZYHSColor = UIColorFromRGBALPHA(0xB5585E,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#965476");
                self.TCBGColor = HexStringColor(@"#FFF3F4");
                self.JRSJBtnBgColor = HexStringColor(@"#9A686C");
                self.SetViewTextColor = HexStringColor(@"#9F7477");
                self.SliderLeftColor = HexStringColor(@"#E7BEBE");
                self.SliderRightColor = HexStringColor(@"#F7E7E7");
                self.BKWXZColor = HexStringColor(@"#F4E3E5");
                
                break;
        }
    }
    _theme = theme;
}

- (void)setOpenDarkstyle:(BOOL)OpenDarkstyle{
    _OpenDarkstyle = OpenDarkstyle;
    if (_OpenDarkstyle == YES) {
        self.fontColor = HexStringColor(@"#9699A0");
        self.samllCharpterColor = UIColorFromRGBALPHA(0x7B7D82,1.0);
        self.backgroundImg = [HexStringColor(@"#1D1F1F") createImage];
        self.toolColor = HexStringColor(@"#1D1F1F");
        self.ZZYHSColor = UIColorFromRGBALPHA(0x898989,0.2);
        self.BuyBtnBgColor = HexStringColor(@"#9699A0");
        self.TCBGColor = HexStringColor(@"#262727");
        self.JRSJBtnBgColor = HexStringColor(@"#6C6E75");
        self.SetViewTextColor = HexStringColor(@"#7F8188");
        self.SliderLeftColor = HexStringColor(@"#555555");
        self.SliderRightColor = HexStringColor(@"#343535");
        self.BKWXZColor = HexStringColor(@"#424242");
    }else{
        switch (_theme) {
            case ZYHWhiteTheme:
                self.fontColor = HexStringColor(@"#333333");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x868686,1.0);
                self.backgroundImg = [HexStringColor(@"#F7F7F7") createImage];
                self.toolColor = HexStringColor(@"#F7F7F7");
                self.ZZYHSColor = UIColorFromRGBALPHA(0x727272,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#6A6565");
                self.TCBGColor = HexStringColor(@"#E6E6E6");
                self.JRSJBtnBgColor = HexStringColor(@"#5F5E5E");
                self.SetViewTextColor = HexStringColor(@"#707070");
                self.SliderLeftColor = HexStringColor(@"#BEBEBE");
                self.SliderRightColor = HexStringColor(@"#F1F1F1");
                self.BKWXZColor = HexStringColor(@"#C8C8C8");
                break;
            case ZYHBrownTheme://褐色
//                self.fontColor = HexStringColor(@"#27231B");
//                self.samllCharpterColor = UIColorFromRGBALPHA(0xA29474,1.0);
//                self.backgroundImg = [UIImage imageNamed:@"ReadBrownPaperBgImg"];
//                self.toolColor = HexStringColor(@"#FAEED6");
//                self.ZZYHSColor = UIColorFromRGBALPHA(0xD5AB55,0.2);
//                self.BuyBtnBgColor = HexStringColor(@"#9D8659");
                self.fontColor = HexStringColor(@"#27231B");
                self.samllCharpterColor = UIColorFromRGBALPHA(0xA29474,1.0);
                self.backgroundImg = [HexStringColor(@"#FAEED6") createImage];
                self.toolColor = HexStringColor(@"#FAEED6");
                self.ZZYHSColor = UIColorFromRGBALPHA(0xD5AB55,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#9D8659");
                self.TCBGColor = HexStringColor(@"#EADBBE");
                self.JRSJBtnBgColor = HexStringColor(@"#846A38");
                self.SetViewTextColor = HexStringColor(@"#9A7D44");
                self.SliderLeftColor = HexStringColor(@"#DAC190");
                self.SliderRightColor = HexStringColor(@"#F4E6CB");
                self.BKWXZColor = HexStringColor(@"#DAC396");
                break;
            case ZYHYellowTheme:
                self.fontColor = HexStringColor(@"#27231B");
                self.samllCharpterColor = UIColorFromRGBALPHA(0xA29474,1.0);
                self.backgroundImg = [HexStringColor(@"#FAEED6") createImage];
                self.toolColor = HexStringColor(@"#FAEED6");
                self.ZZYHSColor = UIColorFromRGBALPHA(0xD5AB55,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#9D8659");
                self.TCBGColor = HexStringColor(@"#EADBBE");
                self.JRSJBtnBgColor = HexStringColor(@"#846A38");
                self.SetViewTextColor = HexStringColor(@"#9A7D44");
                self.SliderLeftColor = HexStringColor(@"#DAC190");
                self.SliderRightColor = HexStringColor(@"#F4E6CB");
                self.BKWXZColor = HexStringColor(@"#DAC396");
                break;
            case ZYHBlueTheme:
                self.fontColor = HexStringColor(@"#242C39");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x79808F,1.0);
                self.backgroundImg = [HexStringColor(@"#E8F3FF") createImage];
                self.toolColor = HexStringColor(@"#E8F3FF");
                self.ZZYHSColor = UIColorFromRGBALPHA(0x557FAD,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#3E6994");
                self.TCBGColor = HexStringColor(@"#D0E1F3");
                self.JRSJBtnBgColor = HexStringColor(@"#5383B6");
                self.SetViewTextColor = HexStringColor(@"#6387AD");
                self.SliderLeftColor = HexStringColor(@"#9CBBDD");
                self.SliderRightColor = HexStringColor(@"#DCEBFB");
                self.BKWXZColor = HexStringColor(@"#B9D0E9");
                break;
            case ZYHGreenTheme:
                self.fontColor = HexStringColor(@"#243933");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x808C80,1.0);
                self.backgroundImg = [HexStringColor(@"#CFDFCC") createImage];
                self.toolColor = HexStringColor(@"#CFDFCC");
                self.ZZYHSColor = UIColorFromRGBALPHA(0x4D9D48,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#458C6E");
                self.TCBGColor = HexStringColor(@"#DEEADC");
                self.JRSJBtnBgColor = HexStringColor(@"#61855B");
                self.SetViewTextColor = HexStringColor(@"#778E73");
                self.SliderLeftColor = HexStringColor(@"#A1C79A");
                self.SliderRightColor = HexStringColor(@"#CCE1C8");
                self.BKWXZColor = HexStringColor(@"#B3D3AC");
                break;
            case ZYHPurpleTheme://紫色粉色
                self.fontColor = HexStringColor(@"#392434");
                self.samllCharpterColor = UIColorFromRGBALPHA(0x715E61,1.0);
                self.backgroundImg = [HexStringColor(@"#FFE4E6") createImage];
                self.toolColor = HexStringColor(@"#FFE4E6");
                self.ZZYHSColor = UIColorFromRGBALPHA(0xB5585E,0.2);
                self.BuyBtnBgColor = HexStringColor(@"#965476");
                self.TCBGColor = HexStringColor(@"#FFF3F4");
                self.JRSJBtnBgColor = HexStringColor(@"#9A686C");
                self.SetViewTextColor = HexStringColor(@"#9F7477");
                self.SliderLeftColor = HexStringColor(@"#E7BEBE");
                self.SliderRightColor = HexStringColor(@"#F7E7E7");
                self.BKWXZColor = HexStringColor(@"#F4E3E5");
                
                break;
        }
    }
}
@end
