//
//  MyAutomaticPurchaseTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/2.
//

#import "MyAutomaticPurchaseTableViewCell.h"

@implementation MyAutomaticPurchaseTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
    
        self.CoverBGView = [[UIView alloc]init];
        self.CoverBGView.backgroundColor = [UIColor whiteColor];
        self.CoverBGView.layer.cornerRadius = 4;
        [self.contentView addSubview:self.CoverBGView];
        
        self.CoverImageV = [[UIImageView alloc] init];
        self.CoverImageV.layer.cornerRadius = 4;
        self.CoverImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.CoverImageV];

        self.BookNameL = [[UILabel alloc] init];
        self.BookNameL.textColor = HexStringColor(@"#333333");
        self.BookNameL.font = BoldFont(16);
        [self.contentView addSubview:self.BookNameL];
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), 0, LL_ScaleWidth(130), LL_ScaleWidth(64))];
        self.BookBQL.textColor = HexStringColor(@"#AAAAAA");
        self.BookBQL.font = kFont(13);
        [self.contentView addSubview:self.BookBQL];
        
        self.BookZZL = [[UILabel alloc] initWithFrame:CGRectMake(LL_ScaleWidth(74), LL_ScaleWidth(64)-18, LL_ScaleWidth(130), 18)];
        self.BookZZL.textColor = HexStringColor(@"#AAAAAA");
        self.BookZZL.font = kFont(13);
        [self.contentView addSubview:self.BookZZL];
        
        self.RightZDGMBtn = [[UIButton alloc] init];
        [self.RightZDGMBtn setImage:[UIImage imageNamed:@"My_ZDJY_Switch"] forState:UIControlStateNormal];
        [self.RightZDGMBtn setImage:[UIImage imageNamed:@"My_ZDJY_SwOpen"] forState:UIControlStateSelected];
        [self.RightZDGMBtn addTarget:self action:@selector(ClickZDGM) forControlEvents:UIControlEventTouchUpInside];
        self.RightZDGMBtn.selected = YES;
        [self.contentView addSubview:self.RightZDGMBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.CoverBGView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
            self.BookBQL.textColor = HexStringColor(@"#707070");
            self.BookZZL.textColor = HexStringColor(@"#707070");
            [self.RightZDGMBtn setImage:[UIImage imageNamed:@"My_ZDJY_Switch_Dark"] forState:UIControlStateNormal];
            [self.RightZDGMBtn setImage:[UIImage imageNamed:@"My_ZDJY_SwOpen"] forState:UIControlStateSelected];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.CoverBGView.frame = CGRectMake(18, 16, 55, 74);
    
    self.CoverImageV.frame = CGRectMake(0, 0, 55, 74);
    
    self.BookNameL.frame = CGRectMake(89, 16+6, LL_ScreenWidth-151, 22);
    
    self.BookBQL.frame = CGRectMake(89, 16+30, LL_ScreenWidth-151, 18);
    
    self.BookZZL.frame = CGRectMake(89, 16+50, LL_ScreenWidth-151, 18);
    
    self.RightZDGMBtn.frame = CGRectMake(LL_ScreenWidth-34-18, 16+27.5, 34, 19);
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)ClickZDGM{
    if (self.RightZDGMBtn.selected == YES) {
        UIAlertController *alertController = [UIAlertController alertControllerWithTitle:Localized(@"PopTiptishiTitle", nil) message:NSLocalizedStringForKey(@"SureQXZDDYTitle", nil) preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction *cancel = [UIAlertAction actionWithTitle:Localized(@"ReadingRecordcancel", nil) style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
            
        }];
        [cancel setValue:HexStringColor(@"#9A9A9A") forKey:@"titleTextColor"];

        UIAlertAction *ok = [UIAlertAction actionWithTitle:Localized(@"settingsLogoutConfirmTitle", nil) style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
            [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
            [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.model._id]} success:^(id  _Nonnull json) {
                [MBProgressHUD an_hideHudForView:nil];
                NSDictionary * resDic = json;
                if ([resDic[@"st"] intValue]==200) {
        //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                    if ([resDic[@"status"] intValue]==1) {
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.model._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = YES;
                        }];
                        self.RightZDGMBtn.selected = YES;
                    }else{
                        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.model._id]];
                        [bookRLMObj updateBookMessage:^{
                            bookRLMObj.AutoOpen = NO;
                        }];
                        self.RightZDGMBtn.selected = NO;
                    }
                }else {
                    [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
                }
            } failure:^(NSError * _Nonnull error) {
                [MBProgressHUD an_hideHudForView:nil];
                [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
            }];
        }];
        [alertController addAction:ok];
        [alertController addAction:cancel];
        [self.viewController presentViewController:alertController animated:YES completion:nil];
    }else{
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:nil];
        [HttpTools AutosubscribeSetWithParams:@{@"_id":[NSString stringWithFormat:@"%@",self.model._id]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:nil];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
    //            "status": "string,1为已经自动订阅，2为已经取消自动订阅"
                if ([resDic[@"status"] intValue]==1) {
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.model._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = YES;
                    }];
                    self.RightZDGMBtn.selected = YES;
                }else{
                    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.model._id]];
                    [bookRLMObj updateBookMessage:^{
                        bookRLMObj.AutoOpen = NO;
                    }];
                    self.RightZDGMBtn.selected = NO;
                }
            }else {
                [MBProgressHUD an_hideHudForView:nil];
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:nil];
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }
}

- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) return;
    
    [_CoverImageV loadImageWithUrl:_model.cover placeHolder:nil];
    _BookNameL.text = _model.title;
    
    _BookBQL.text = _model.author;
    
    _BookZZL.text = _model.updated;
}

@end
