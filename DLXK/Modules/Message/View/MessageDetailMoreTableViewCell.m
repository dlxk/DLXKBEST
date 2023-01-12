//
//  MessageDetailMoreTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/19.
//

#import "MessageDetailMoreTableViewCell.h"

@implementation MessageDetailMoreTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];

        self.BookZZL = [[UILabel alloc] init];
        self.BookZZL.textColor = HexStringColor(@"#212121");
        self.BookZZL.font = kFont(16);
        [self.contentView addSubview:self.BookZZL];
        
        self.RightZDGMBtn = [[UIButton alloc] init];
        [self.RightZDGMBtn setImage:[UIImage imageNamed:@"My_ZDJY_Switch"] forState:UIControlStateNormal];
        [self.RightZDGMBtn setImage:[UIImage imageNamed:@"My_ZDJY_SwOpen"] forState:UIControlStateSelected];
        [self.RightZDGMBtn addTarget:self action:@selector(ClickZDGM) forControlEvents:UIControlEventTouchUpInside];
        self.RightZDGMBtn.selected = YES;
        [self.contentView addSubview:self.RightZDGMBtn];
        
        self.CelllineView = [[UIView alloc] init];
        self.CelllineView.backgroundColor = HexStringColor(@"#F5F5F5");
        [self.contentView addSubview:self.CelllineView];
        
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.BookZZL.frame = CGRectMake(16, 16, LL_ScreenWidth-75, 22);
    
    self.RightZDGMBtn.frame = CGRectMake(LL_ScreenWidth-16-41, 15, 41, 24);
    
    self.CelllineView.frame = CGRectMake(16, 54, LL_ScreenWidth-16, 1);
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setCellStateDic:(NSDictionary *)CellStateDic{
    _CellStateDic = CellStateDic;
    
    if ([self.BookZZL.text isEqualToString:Localized(@"消息免打扰", nil)]) {
        if ([[NSString stringWithFormat:@"%@",_CellStateDic[@"isremind"]] isEqualToString:@"1"]) {
            self.RightZDGMBtn.selected = YES;
        }else{
            self.RightZDGMBtn.selected = NO;
        }
    }else{
        if ([[NSString stringWithFormat:@"%@",_CellStateDic[@"istop"]] isEqualToString:@"1"]) {
            self.RightZDGMBtn.selected = YES;
        }else{
            self.RightZDGMBtn.selected = NO;
        }
    }
}

- (void)ClickZDGM{
    if ([self.BookZZL.text isEqualToString:Localized(@"消息免打扰", nil)]) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools MessRemindWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.CelluserId]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                if ([resDic[@"isremind"] intValue]==1) {
                    self.RightZDGMBtn.selected = YES;
                }else{
                    self.RightZDGMBtn.selected = NO;
                }
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }else{
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools MessTopWithParams:@{@"id":[NSString stringWithFormat:@"%@",self.CelluserId]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                if ([resDic[@"istop"] intValue]==1) {
                    self.RightZDGMBtn.selected = YES;
                }else{
                    self.RightZDGMBtn.selected = NO;
                }
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }
}

@end
