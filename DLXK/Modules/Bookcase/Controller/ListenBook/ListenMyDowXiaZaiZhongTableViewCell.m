//
//  ListenMyDowXiaZaiZhongTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import "ListenMyDowXiaZaiZhongTableViewCell.h"

@implementation ListenMyDowXiaZaiZhongTableViewCell


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _BookNameLab = [[UILabel alloc]init];
        _BookNameLab.font = kFont(16);
        _BookNameLab.textColor = HexStringColor(@"#333333");
        [self.contentView addSubview:_BookNameLab];
        
        _StateLab = [[UILabel alloc]init];
        _StateLab.font = kFont(12);
        _StateLab.textColor = HexStringColor(@"#B3B3B3");
        [self.contentView addSubview:_StateLab];
        
        _LeftTableImage = [[UIImageView alloc]init];
        _LeftTableImage.image = [UIImage imageNamed:@"ListenXZZ_icon_LeftEJ"];
        [self.contentView addSubview:_LeftTableImage];
        
        _RightChooseImage = [[UIImageView alloc]init];
        [self.contentView addSubview:_RightChooseImage];
        
        _ChooseBtn = [[UIButton alloc]init];
        [_ChooseBtn addTarget:self action:@selector(ClickChooseBtn) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_ChooseBtn];
        
        _ProgressView = [[ListenBookDownloadProgressIconView alloc]initWithFrame:CGRectMake(LL_ScreenWidth-18-22, 25, 22, 22)];
        [self.contentView addSubview:_ProgressView];
        
        UIButton * JDBTn = [[UIButton alloc]init];
        JDBTn.frame = CGRectMake(LL_ScreenWidth-8-42, 15, 42, 42);
        [JDBTn addTarget:self action:@selector(ClickJDBtn) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:JDBTn];
        
        UIView *lineLab = [[UIView alloc]init];
        lineLab.frame = CGRectMake(18, 69, LL_ScreenWidth-36, 1);
        lineLab.backgroundColor = [UIColor colorWithHexString:@"#F4F4F4"];
        [self.contentView addSubview:lineLab];
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _BookNameLab.textColor = HexStringColor(@"#FFFFFF");
            _StateLab.textColor = HexStringColor(@"#707070");
            lineLab.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.BookNameLab.frame = CGRectMake(40, 12, LL_ScreenWidth-40-53, 22);
        
    self.StateLab.frame = CGRectMake(40, 40, LL_ScreenWidth-40-53, 17);
    
    self.LeftTableImage.frame = CGRectMake(18, 15, 16, 16);
    
    self.RightChooseImage.frame = CGRectMake(18, 27, 16, 16);
    
    self.ChooseBtn.frame = CGRectMake(8, 17, 36, 36);
}
//2下载中普通状态、3下载中编辑状态
- (void)setModel:(GKDownloadModel *)model {
    _model = model;
    self.BookNameLab.text = model.fileListTitle;
    
    if (self.editType == 2) {
        self.RightChooseImage.hidden = YES;
        self.ChooseBtn.hidden = YES;
        self.LeftTableImage.hidden = NO;
    }else{
        self.RightChooseImage.hidden = NO;
        self.ChooseBtn.hidden = NO;
        self.LeftTableImage.hidden = YES;
    }
    
    if (model.state == GKDownloadManagerStateDownloading) {//下载中
        self.ProgressView.hidden = NO;
        self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
        self.StateLab.text = Localized(@"下载中", nil);
    }else if(model.state == GKDownloadManagerStateNone||model.state == GKDownloadManagerStateWaiting){//未开始 等待
        self.ProgressView.hidden = NO;
        self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
        self.ProgressView.progressValue = 0;
        self.StateLab.text = Localized(@"等待下载", nil);
    }else if(model.state == GKDownloadManagerStatePaused){//暂停
        self.ProgressView.hidden = NO;
        self.ProgressView.ImageName = @"ListenXZZ_icon_CellXZ";
        self.ProgressView.progressValue = 1;
        self.StateLab.text = Localized(@"暂停", nil);
    }else if(model.state == GKDownloadManagerStateFailed){//失败
        self.ProgressView.hidden = NO;
        self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
        self.ProgressView.progressValue = 0;
        self.StateLab.text = Localized(@"下载失败", nil);
    }else if(model.state == GKDownloadManagerStateFileFoesNotExist){//不存在
        self.ProgressView.hidden = NO;
        self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
        self.ProgressView.progressValue = 0;
        self.StateLab.text = Localized(@"暂无语音", nil);
    }else if(model.state == GKDownloadManagerStateFinished){//下载完成
        self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
        self.ProgressView.progressValue = 0;
        self.ProgressView.hidden = YES;
        self.StateLab.text = Localized(@"下载完成", nil);
    }
}

- (void)ClickChooseBtn{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ListenMyDowXiaZaiZhongTableViewCellClickCellmodel:WithBtnType:)]) {
        [self.delegate ListenMyDowXiaZaiZhongTableViewCellClickCellmodel:_model WithBtnType:@"Choose"];
    }
}

- (void)ClickJDBtn{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ListenMyDowXiaZaiZhongTableViewCellClickCellmodel:WithBtnType:)]) {
        [self.delegate ListenMyDowXiaZaiZhongTableViewCellClickCellmodel:_model WithBtnType:@"JD"];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
