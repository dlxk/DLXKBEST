//
//  ListenDownloadTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import "ListenDownloadTableViewCell.h"

@implementation ListenDownloadTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _NameLab = [[UILabel alloc]init];
        _NameLab.font = kFont(16);
        _NameLab.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_NameLab];
        
        _RightTextLab = [[UILabel alloc]init];
        _RightTextLab.font = kFont(16);
        _RightTextLab.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_RightTextLab];
        
        _LockImageV = [[UIImageView alloc]init];
        _LockImageV.image = [UIImage imageNamed:@"Listen_icon_CellLock"];
        [self.contentView addSubview:_LockImageV];
        
        _RightChooseImage = [[UIImageView alloc]init];
        [self.contentView addSubview:_RightChooseImage];
        
        _ProgressView = [[ListenBookDownloadProgressIconView alloc]initWithFrame:CGRectMake(LL_ScreenWidth-36, 20, 20, 20)];
        [self.contentView addSubview:_ProgressView];
        
        _ChooseBtn = [[UIButton alloc]init];
        [_ChooseBtn addTarget:self action:@selector(ClickChooseBtn) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_ChooseBtn];
        
        UIView *lineLab = [[UIView alloc]init];
        lineLab.frame = CGRectMake(16, 58, LL_ScreenWidth-32, 1);
        lineLab.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
        [self.contentView addSubview:lineLab];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _RightTextLab.textColor = HexStringColor(@"#FFFFFF");
            lineLab.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    [self.NameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView);
        make.left.equalTo(self.contentView).offset(16);
        make.width.lessThanOrEqualTo(LL_ScreenWidth-32-60);
        make.height.mas_equalTo(58.0f);
    }];

    [self.LockImageV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.NameLab);
        make.left.equalTo(self.NameLab.mas_right).offset(6);
        make.width.mas_equalTo(20);
        make.height.mas_equalTo(20);
    }];
    
    self.RightChooseImage.frame = CGRectMake(LL_ScreenWidth-36, 20, 20, 20);
    
    self.ChooseBtn.frame = CGRectMake(LL_ScreenWidth-46, 10, 40, 40);
}

- (void)setModel:(BookChapterDetailsModel *)model {
    _model = model;
    self.NameLab.text = model.title;
    if (model.isvip) {
        self.LockImageV.hidden = NO;
        self.RightChooseImage.hidden = YES;
        self.ProgressView.hidden = YES;
    }else{
        self.LockImageV.hidden = YES;
        GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.bookDetaModel._id,model.chapterid,self.currentPerId]];
        
        if ([GKWYMusicTool JudgeBookCharpter:model.chapterid AndBookid:self.bookDetaModel._id AndPer:self.currentPerId]) {
            //已下载
            self.RightChooseImage.hidden = YES;
            self.ProgressView.hidden = YES;
        }else{
            self.RightChooseImage.hidden = NO;
            self.ProgressView.hidden = YES;
            if (dModel) {
                if (dModel.state == GKDownloadManagerStateDownloading) {//下载中
                    self.RightChooseImage.hidden = YES;
                    self.ProgressView.hidden = NO;
                    self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
                }else if(dModel.state == GKDownloadManagerStateNone||dModel.state == GKDownloadManagerStateWaiting){//未开始 等待
                    self.RightChooseImage.hidden = YES;
                    self.ProgressView.hidden = NO;
                    self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
                    self.ProgressView.progressValue = 0;
                }else if(dModel.state == GKDownloadManagerStatePaused){//暂停
                    self.RightChooseImage.hidden = YES;
                    self.ProgressView.hidden = NO;
                    self.ProgressView.ImageName = @"ListenXZZ_icon_CellXZ";
                    self.ProgressView.progressValue = 1;
                }else if(dModel.state == GKDownloadManagerStateFailed){//失败
                    self.RightChooseImage.hidden = NO;
                    self.ProgressView.hidden = YES;
                    self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
                    self.ProgressView.progressValue = 0;
                }else if(dModel.state == GKDownloadManagerStateFileFoesNotExist){//不存在
                    self.RightChooseImage.hidden = NO;
                    self.ProgressView.hidden = YES;
                    self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
                    self.ProgressView.progressValue = 0;
                }else if(dModel.state == GKDownloadManagerStateFinished){//下载完成
                    self.ProgressView.ImageName = @"ListenXZZ_icon_CellZT";
                    self.ProgressView.progressValue = 0;
                    self.RightChooseImage.hidden = NO;
                    self.ProgressView.hidden = YES;
                }
            }
        }
    }
}
- (void)ClickChooseBtn{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ListenDownloadTableViewCellClickCellmodel:WithBtnType:)]) {
        [self.delegate ListenDownloadTableViewCellClickCellmodel:_model WithBtnType:@"Choose"];
    }
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
