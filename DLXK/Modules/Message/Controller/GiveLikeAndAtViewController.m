//
//  GiveLikeAndAtViewController.m
//  DLXK
//
//  Created by dlxk on 2021/11/1.
//

#import "GiveLikeAndAtViewController.h"
#import "ATYuanDynamicTableViewCell.h"
#import "ATForwardingDynamicTableViewCell.h"

#import "BookDetailsAddCommentView.h"
#import "DynamicDetailsViewController.h"
#import "CommentDetailsViewController.h"
#import "CommentListModel.h"
@interface GiveLikeAndAtViewController ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *MainTableView;
@property (nonatomic, strong) NSMutableArray *MainDataArr;
@property (nonatomic, assign) NSInteger mainTablePage;

@end

@implementation GiveLikeAndAtViewController

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:animated];
    [self loadRecordData];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    if ([self.VCType isEqualToString:@"赞"]) {
        self.navigationItem.title = Localized(@"赞", nil);
    }else if ([self.VCType isEqualToString:@"@我的"]) {
        self.navigationItem.title = Localized(@"@我的", nil);
    }else if ([self.VCType isEqualToString:@"回复我的"]) {
        self.navigationItem.title = Localized(@"回复我的", nil);
    }else if ([self.VCType isEqualToString:@"我的评论"]) {
        self.navigationItem.title = Localized(@"我的评论", nil);
    }
    [self BuildUI];
    
    // Do any additional setup after loading the view.
}

- (void)BuildUI{
    self.MainTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, LL_ScreenHeight-LL_StatusBarAndNavigationBarHeight) style:UITableViewStylePlain];
    self.MainTableView.delegate = self;
    self.MainTableView.dataSource = self;
    self.MainTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.MainTableView.backgroundColor = [UIColor whiteColor];
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.view.backgroundColor = HexStringColor(@"#1F1F1F");
        self.MainTableView.backgroundColor = HexStringColor(@"#1F1F1F");
    }
    [self.view addSubview:self.MainTableView];
    if (@available(iOS 15.0, *)) {
        _MainTableView.sectionHeaderTopPadding = 0;
    }
    _MainTableView.mj_header = [MJRefreshNormalHeader headerWithRefreshingBlock:^{
        if (self.MainTableView.mj_footer.state == MJRefreshStateNoMoreData) {
            [self.MainTableView.mj_footer resetNoMoreData];
        }
        [self loadRecordData];
    }];
    _MainTableView.mj_footer = [MJRefreshBackNormalFooter footerWithRefreshingBlock:^{
        [self loadMoreData];
    }];
//    MJRefreshAutoNormalFooter *Mainfooter = [[MJRefreshAutoNormalFooter alloc] init];
//    Mainfooter.triggerAutomaticallyRefreshPercent = -20;
//    [Mainfooter setRefreshingBlock:^{
//        [self loadMoreData];
//    }];
//    _MainTableView.mj_footer = Mainfooter;
    self.MainTableView.rowHeight = 70;
//    [self.MainTableView setEditing:YES animated:YES];
    if (@available(iOS 11.0, *)) {
        self.MainTableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    } else {
        self.automaticallyAdjustsScrollViewInsets = NO;
    }
}

- (void)loadRecordData{
    _mainTablePage = 1;
    [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
    if ([self.VCType isEqualToString:@"赞"]) {
        [HttpTools POSTRemindLikedWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else if ([self.VCType isEqualToString:@"@我的"]) {
        [HttpTools POSTRemindAtWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else if ([self.VCType isEqualToString:@"回复我的"]) {
        [HttpTools POSTRemindReplymeWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }else if ([self.VCType isEqualToString:@"我的评论"]) {
        [HttpTools POSTMeCommentWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
}

- (void)loadMoreData {
    if ([self.VCType isEqualToString:@"赞"]) {
        [HttpTools POSTRemindLikedWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    [self.MainDataArr addObjectsFromArray:DataArr];
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
                if (DataArr.count == 0) {
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                } else {
                    self.mainTablePage += 1;
                    !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
                }
            } else {
                !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
            !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
        }];
    }else if ([self.VCType isEqualToString:@"@我的"]) {
        [HttpTools POSTRemindAtWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    [self.MainDataArr addObjectsFromArray:DataArr];
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
                if (DataArr.count == 0) {
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                } else {
                    self.mainTablePage += 1;
                    !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
                }
            } else {
                !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
            !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
        }];
    }else if ([self.VCType isEqualToString:@"回复我的"]) {
        [HttpTools POSTRemindReplymeWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    [self.MainDataArr addObjectsFromArray:DataArr];
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
                if (DataArr.count == 0) {
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                } else {
                    self.mainTablePage += 1;
                    !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
                }
            } else {
                !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
            !self.MainTableView.mj_footer.isRefreshing?:[self.MainTableView.mj_footer endRefreshing];
        }];
    }else if ([self.VCType isEqualToString:@"我的评论"]) {
        [HttpTools POSTMeCommentWithParams:@{@"page":[NSString stringWithFormat:@"%ld",(long)_mainTablePage]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                NSArray * DataArr = resDic[@"data"];
                if (DataArr.count>0) {
                    self.MainDataArr = [[NSMutableArray alloc]initWithArray:DataArr];
                    self.mainTablePage += 1;
                }else{
                    [self.MainTableView.mj_footer endRefreshingWithNoMoreData];
                }
                [self.MainTableView reloadData];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            if ([self.MainTableView.mj_header isRefreshing]) {
                [self.MainTableView.mj_header endRefreshing];
            }
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:self.view];
        }];
    }
}

#pragma mark -

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.MainDataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *Dic = self.MainDataArr[indexPath.row];
    NSDictionary *detail = Dic[@"detail"];
    if ([detail[@"type"] intValue] == 7) {
        ATForwardingDynamicTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"zf"];
        if (cell==nil) {
            cell=[[ATForwardingDynamicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"zf"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.CellType = self.VCType;
        cell.TaskDic = Dic;
        cell.RightHuiFuBtn.tag = indexPath.row;
        cell.RightHuiFuBtn.userInteractionEnabled = NO;
//        [cell.RightHuiFuBtn addTarget:self action:@selector(ClickRightBtn:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }else{
        ATYuanDynamicTableViewCell *cell=[tableView dequeueReusableCellWithIdentifier:@"hahha"];
        if (cell==nil) {
            cell=[[ATYuanDynamicTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"hahha"];
        }
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.CellType = self.VCType;
        cell.TaskDic = Dic;
        cell.RightHuiFuBtn.tag = indexPath.row;
        cell.RightHuiFuBtn.userInteractionEnabled = NO;
//        [cell.RightHuiFuBtn addTarget:self action:@selector(ClickRightBtn:) forControlEvents:UIControlEventTouchUpInside];
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *sectionHeaderView = [[UIView alloc]init];
    sectionHeaderView.frame = CGRectMake(0, 0, screenWidth, 0);
    return sectionHeaderView;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *TaskDic = self.MainDataArr[indexPath.row];
    if ([TaskDic[@"type"] isEqualToString:@"comment"]) {
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.view];
        [HttpTools POSTCommentDetailWithParams:@{@"_id":[NSString stringWithFormat:@"%@",TaskDic[@"binfo"][@"_id"]],@"cid":[NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"_id"]]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.view];
            NSDictionary * resDic = json;
            if ([resDic[@"st"] intValue]==200) {
                CommentModel *model = [CommentModel mj_objectWithKeyValues:json];
                CommentDetailsViewController *detailsVc = [[CommentDetailsViewController alloc] initWithModel:model];
                [self.navigationController pushViewController:detailsVc animated:YES];
            }else {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"%@",resDic[@"msg"]] toView:nil];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.view];
            [MBProgressHUD an_showMessage:Localized(@"requestErrorTitle", nil) toView:nil];
        }];
    }else{
        DynamicDetailsViewController *listVc = [[DynamicDetailsViewController alloc] init];
        DynamicModel *DyM = [DynamicModel mj_objectWithKeyValues:TaskDic[@"detail"]];
        //0普通，1书籍评论，2送礼物,5图片,6分享好书,7转发"  92=72+14+6
        if (DyM.type == 0) {
            UILabel * SizeLab = [[UILabel alloc]init];
            SizeLab.font = kFont(16);
            SizeLab.numberOfLines = 0;
            SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"content"]];
            if (ShowC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                NSString *TiHuanWanStr = ShowC;
                NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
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
                        NSDictionary * TD =@{@"UserId":UidStr,
                                             @"UserName":NameStr,
                                             @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                        [TiHuanArr addObject:TD];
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
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                SizeLab.attributedText = Fatt;
                [SizeLab sizeToFit];
                DyM.ZDYcontentH = SizeLab.ZH_size.height;

                
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }else{
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                DyM.cinfo.contentAttributedStr = Fatt;
            } else {
                DyM.ZDYcontentH = 22;
            }
        }else if (DyM.type == 1) {
            
        }else if (DyM.type == 2) {
            
        }else if (DyM.type == 5) {
            UILabel * SizeLab = [[UILabel alloc]init];
            SizeLab.font = kFont(16);
            SizeLab.numberOfLines = 0;
            SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"content"]];
            if (ShowC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                NSString *TiHuanWanStr = ShowC;
                NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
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
                        NSDictionary * TD =@{@"UserId":UidStr,
                                             @"UserName":NameStr,
                                             @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                        [TiHuanArr addObject:TD];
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
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                SizeLab.attributedText = Fatt;
                [SizeLab sizeToFit];
                DyM.ZDYcontentH = SizeLab.ZH_size.height;

                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }else{
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                DyM.cinfo.contentAttributedStr = Fatt;
            } else {
                DyM.ZDYcontentH = 22;
            }
        }else if (DyM.type == 6){
            UILabel * SizeLab = [[UILabel alloc]init];
            SizeLab.font = kFont(16);
            SizeLab.numberOfLines = 0;
            SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"content"]];
            if (ShowC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                NSString *TiHuanWanStr = ShowC;
                NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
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
                        NSDictionary * TD =@{@"UserId":UidStr,
                                             @"UserName":NameStr,
                                             @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                        [TiHuanArr addObject:TD];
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
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                SizeLab.attributedText = Fatt;
                [SizeLab sizeToFit];
                DyM.ZDYcontentH = SizeLab.ZH_size.height;

                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }else{
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                DyM.cinfo.contentAttributedStr = Fatt;
            } else {
                DyM.ZDYcontentH = 22;
            }
        }else{
            UILabel * SizeLab = [[UILabel alloc]init];
            SizeLab.font = kFont(16);
            SizeLab.numberOfLines = 0;
            SizeLab.frame = CGRectMake(0, 0, [UIScreen mainScreen].bounds.size.width-32, MAXFLOAT);
            NSMutableParagraphStyle * paragraphStyle = [[NSMutableParagraphStyle alloc] init];
            paragraphStyle.lineSpacing = 8;
            
            NSString * ShowC = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"content"]];
            if (ShowC.length > 0) {
                NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"<a.*?href=\"(.*?)\".*?>(.*?)</a>" options:NSRegularExpressionCaseInsensitive error:nil];
                NSArray *matches = [regex matchesInString:ShowC options:NSMatchingReportProgress range:NSMakeRange(0, [ShowC length])];
                NSString *TiHuanWanStr = ShowC;
                NSMutableArray * TiHuanArr = [[NSMutableArray alloc]init];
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
                        NSDictionary * TD =@{@"UserId":UidStr,
                                             @"UserName":NameStr,
                                             @"PiPeiZFC":[NSString stringWithFormat:@"@%@ ",NameStr]};
                        [TiHuanArr addObject:TD];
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
                        NSString *NameStr = [sub substringWithRange:NSMakeRange(Namech.range.location+1, Namech.range.length-6)];
                        //这里就是替换字符串
                        TiHuanWanStr = [TiHuanWanStr stringByReplacingOccurrencesOfString:sub withString:[NSString stringWithFormat:@"%@",NameStr]];
                    }
                }
                
                NSMutableAttributedString *Fatt = [[NSMutableAttributedString alloc]initWithString:TiHuanWanStr];
                [Fatt addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, TiHuanWanStr.length)];
                SizeLab.frame = CGRectMake(0, 0, screenWidth - 32, MAXFLOAT);
                SizeLab.attributedText = Fatt;
                [SizeLab sizeToFit];
                DyM.ZDYcontentH = SizeLab.ZH_size.height;

                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFFFFFF) range:NSMakeRange(0, TiHuanWanStr.length)];
                }else{
                    [Fatt addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, TiHuanWanStr.length)];
                }
                [Fatt addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, TiHuanWanStr.length)];
                DyM.cinfo.contentAttributedStr = Fatt;
            } else {
                DyM.ZDYcontentH = 22;
            }
        }
        listVc.SelectModel = DyM;
        listVc.SelectDic = TaskDic[@"detail"];
        [self.navigationController pushViewController:listVc animated:YES];
    }
}

- (void)ClickRightBtn:(UIButton *)Btn{
    NSDictionary *TaskDic = self.MainDataArr[Btn.tag];
    if ([TaskDic[@"type"] isEqualToString:@"comment"]) {
        @weakify(self);
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [weak_self presentPopupWindowLoginPage];
            return;
        }
        
        UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
        coverView.backgroundColor = UIColorFromRGB(0x222222);
        coverView.alpha = 0.1;
        [self.view addSubview:coverView];
        
        BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
        addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
        addCommentView.ID = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"id"]];
        addCommentView.PLType = @"3";
        @weakify(addCommentView);
        @weakify(coverView);
        addCommentView.clickCancelBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
        };
        addCommentView.clickAddSuccessBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
            
            [weak_self loadRecordData];
        };
        [self.view addSubview:addCommentView];
    }else{
        @weakify(self);
        NSString *token = [UserDefaults objectForKey:kTokenKey];
        if (token.length == 0) {
            [weak_self presentPopupWindowLoginPage];
            return;
        }
        
        UIView *coverView = [[UIView alloc] initWithFrame:self.view.bounds];
        coverView.backgroundColor = UIColorFromRGB(0x222222);
        coverView.alpha = 0.1;
        [self.view addSubview:coverView];
        
        BookDetailsAddCommentView *addCommentView = [BookDetailsAddCommentView loadFromXIB];
        addCommentView.frame = CGRectMake(0, screenHeight - NavigationHeight - 410, screenWidth, 410);
        addCommentView.ID = [NSString stringWithFormat:@"%@",TaskDic[@"detail"][@"id"]];
        addCommentView.PLType = @"4";
        @weakify(addCommentView);
        @weakify(coverView);
        addCommentView.clickCancelBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
        };
        addCommentView.clickAddSuccessBlock = ^{
            [weak_addCommentView removeFromSuperview];
            [weak_coverView removeFromSuperview];
            
            [weak_self loadRecordData];
        };
        [self.view addSubview:addCommentView];
    }
}

- (NSMutableArray *)MainDataArr {
    if (!_MainDataArr) {
        _MainDataArr = [NSMutableArray array];
    }
    return _MainDataArr;
}

@end
