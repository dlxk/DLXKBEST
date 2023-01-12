//
//  RedEnvelopePopView.m
//  DLXK
//
//  Created by dlxk on 2022/1/11.
//

#import "RedEnvelopePopView.h"
#import "UIImage+GIF.h"
#import "SVGA.h"
@interface RedEnvelopePopView ()

@property (nonatomic, strong) SVGAPlayer *player;

@end

@implementation RedEnvelopePopView

- (instancetype)initWithType:(NSString *)type AndHBDic:(NSDictionary *)dic{
    self = [super init];
    if (self) {
        self.HBViewType = type;
        self.HBMessageDic = [[NSMutableDictionary alloc]initWithDictionary:dic];
        
        if ([_HBViewType isEqualToString:@"Bottom"]) {
            self.SendHbNameLab.text = [NSString stringWithFormat:@"%@送了%@",dic[@"message"][@"uinfo"][@"nick"],dic[@"message"][@"ginfo"][@"name"]];
            self.BookNameLab.text = [NSString stringWithFormat:@"%@",dic[@"message"][@"binfo"][@"name"]];
        }else{
//            self.player.frame = CGRectMake(0, 16, 64, 64);
            self.BookCoverImgView.frame = CGRectMake(0, 16, 64, 64);
            self.CloseBtn.frame = CGRectMake(48, -10, 36, 36);
            self.SendHbNameLab.hidden = YES;
            self.BookNameLab.hidden = YES;
            self.QiangHBBtn.hidden = YES;
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            NSData *gifData = [NSData dataWithContentsOfURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",dic[@"message"][@"ginfo"][@"pic"]]]];
            self.BookCoverImgView.image = [UIImage sd_animatedGIFWithData:gifData];

//            NSString *path = [[NSBundle mainBundle] pathForResource:@"LWDX" ofType:@"gif"];
//            NSData *gifData = [NSData dataWithContentsOfFile:path];
//            self.BookCoverImgView.image = [UIImage sd_animatedGIFWithData:gifData];
        });
        
//        SVGAParser *parser = [[SVGAParser alloc] init];
//        [parser parseWithURL:[NSURL URLWithString:@"https://img.dlxk.com/posche.svga"] completionBlock:^(SVGAVideoEntity * _Nullable videoItem) {
//            if (videoItem != nil) {
//                self.player.videoItem = videoItem;
//                [self.player startAnimation];
//            }
//        } failureBlock:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(ClickCloseQHB) name:@"RemoveHBPopView" object:nil];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self removeFromSuperview];
        });
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)aDecoder
{
    if (self = [super initWithCoder:aDecoder]) {
        [self setUp];
    }
    return self;
}
- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame])
    {
        [self setUp];
    }
    return self;
    
}

//初始化创建图层
- (void)setUp
{
    self.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
    self.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.08].CGColor;
    self.layer.shadowOffset = CGSizeMake(0,0);
    self.layer.shadowRadius = 15;
    self.layer.shadowOpacity = 1;
    self.layer.cornerRadius = 6;
//    self.layer.masksToBounds = YES;
    
//    self.player = [[SVGAPlayer alloc] initWithFrame:CGRectMake(10, 10, 50, 50)];
//    [self addSubview:self.player];
//
//    self.player.userInteractionEnabled = YES;
//    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickHBBook)];
//    [self.player addGestureRecognizer:tap];

    _BookCoverImgView = [[UIImageView alloc]init];
    _BookCoverImgView.frame = CGRectMake(10, 10, 50, 50);
    _BookCoverImgView.userInteractionEnabled = YES;
    [self addSubview:_BookCoverImgView];
    _BookCoverImgView.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(ClickHBBook)];
    [_BookCoverImgView addGestureRecognizer:tap];
    
    _SendHbNameLab = [[UILabel alloc]init];
    _SendHbNameLab.font = BoldFont(14);
    _SendHbNameLab.textColor = HexStringColor(@"#212121");
    _SendHbNameLab.frame = CGRectMake(70,14,LL_ScreenWidth-208,20);
    [self addSubview:_SendHbNameLab];
    
    _BookNameLab = [[UILabel alloc]init];
    _BookNameLab.font = kFont(12);
    _BookNameLab.textColor = HexStringColor(@"#6C6C6C");
    _BookNameLab.frame = CGRectMake(70,39,LL_ScreenWidth-208,17);
    [self addSubview:_BookNameLab];
    
    _QiangHBBtn = [[UIButton alloc]init];
    [_QiangHBBtn setTitle:[NSString stringWithFormat:@"%@",Localized(@"抢红包", nil)] forState:UIControlStateNormal];
    [_QiangHBBtn setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    _QiangHBBtn.frame = CGRectMake(LL_ScreenWidth-32-78-34,20,78,30);
    _QiangHBBtn.titleLabel.font = BoldFont(13);
    _QiangHBBtn.backgroundColor = HexStringColor(@"#FF544C");
    [_QiangHBBtn addTarget:self action:@selector(ClickQHB) forControlEvents:UIControlEventTouchUpInside];
    _QiangHBBtn.layer.cornerRadius = 15;
    _QiangHBBtn.layer.masksToBounds = YES;
    [self addSubview:_QiangHBBtn];
    
    _CloseBtn = [[UIButton alloc]init];
    [_CloseBtn setImage:[UIImage imageNamed:@"Home_icon_JXYDClose"] forState:UIControlStateNormal];
    _CloseBtn.frame = CGRectMake(LL_ScreenWidth-32-34, 18, 34, 34);
    [_CloseBtn addTarget:self action:@selector(ClickCloseQHB) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_CloseBtn];

}

#pragma mark -子控件约束
-(void)layoutSubviews {
    [super layoutSubviews];
}

- (void)ClickHBBook{
    if ([_HBViewType isEqualToString:@"Bottom"]) {
        
    }else{
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools HongbaoDrawWithParams:@{@"hid":[NSString stringWithFormat:@"%@",self.HBMessageDic[@"message"][@"hid"]]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:nil];
            } else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
        }];
    }
}

- (void)ClickQHB{
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
    [HttpTools HongbaoDrawWithParams:@{@"hid":[NSString stringWithFormat:@"%@",self.HBMessageDic[@"message"][@"hid"]]} success:^(id  _Nonnull json) {
        [MBProgressHUD an_hideHudForView:nil];
        NSDictionary * resDic = json;
        if ([resDic[@"st"] intValue]==200) {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"result"]] toView:nil];
        } else {
            [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
        }
    } failure:^(NSError * _Nonnull error) {
        [MBProgressHUD an_hideHudForView:nil];
    }];
}

- (void)ClickCloseQHB{
    [self removeFromSuperview];
}
@end
