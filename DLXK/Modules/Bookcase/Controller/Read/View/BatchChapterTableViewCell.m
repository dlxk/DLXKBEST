//
//  BatchChapterTableViewCell.m
//  DuLeXingKong
//
//  Created by HE XIN on 2020/7/6.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import "BatchChapterTableViewCell.h"
#import "ZYHCharpterManager.h"
@implementation BatchChapterTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = HexStringColor(@"#F8F8F8");

        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = kFont(16);
        _titleLabel.textColor = HexStringColor(@"#333333");
        _titleLabel.frame = CGRectMake(65, 7, screenWidth-65-18-36, 22);
        [self.contentView addSubview:_titleLabel];
        
        _priceLabel = [[UILabel alloc] init];
        _priceLabel.font = kFont(10);
        _priceLabel.textColor = HexStringColor(@"#333333");
        _priceLabel.frame = CGRectMake(65, 30, screenWidth-102, 14);
        [self.contentView addSubview:_priceLabel];
        
        _RightStateLabel = [[UILabel alloc] init];
        _RightStateLabel.font = kFont(12);
        _RightStateLabel.textColor = UIColorFromRGB(0xB1B1B1);
        _RightStateLabel.frame = CGRectMake(screenWidth - 118, 13, 100, 22);
        _RightStateLabel.textAlignment = 2;
        _RightStateLabel.text = Localized(@"已下载", nil);
        _RightStateLabel.hidden = YES;
        [self.contentView addSubview:_RightStateLabel];
        
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(LL_ScreenWidth-18-26, 6, 36, 36);
        [btn setImage:[UIImage imageNamed:@"at_icon_xz"] forState:0];
        [btn setImage:[UIImage imageNamed:@"at_icon_xz_checked"] forState:UIControlStateSelected];
        [self.contentView addSubview:btn];
        _RightSelectBtn = btn;
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#191919");
            _titleLabel.textColor = HexStringColor(@"#FFFFFF");
            _priceLabel.textColor = HexStringColor(@"#FFFFFF");
            _RightStateLabel.textColor = HexStringColor(@"#484848");
        }
        
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
}

- (void)setBookChapterMessageModel:(BookChapterDetailsModel *)BookChapterMessageModel{
    _BookChapterMessageModel = BookChapterMessageModel;
    
    if ([[ZYHCharpterManager sharedInstance] checkDownloadWithBookId:self.BookMessageModel._id charpterId:self.BookChapterMessageModel.chapterid]) {
        _RightSelectBtn.hidden = YES;
        _RightStateLabel.hidden = NO;
    }else{
        _RightSelectBtn.hidden = NO;
        _RightStateLabel.hidden = YES;
    }
}

- (void)setListenBookChapterModel:(BookChapterDetailsModel *)ListenBookChapterModel{
    _ListenBookChapterModel = ListenBookChapterModel;
    
    _RightStateLabel.text = Localized(@"已下载", nil);
    
    if ([GKWYMusicTool JudgeBookCharpter:ListenBookChapterModel.chapterid AndBookid:self.BookMessageModel._id AndPer:self.currentPerId]) {
        //已下载
        _RightSelectBtn.hidden = YES;
        _RightStateLabel.hidden = NO;
    }else{
        
        GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.BookMessageModel._id,ListenBookChapterModel.chapterid,self.currentPerId]];
        if (dModel) {
            _RightSelectBtn.hidden = YES;
            _RightStateLabel.hidden = NO;
            if (dModel.state == GKDownloadManagerStateDownloading) {//下载中
                _RightStateLabel.text = Localized(@"下载中", nil);
            }else if(dModel.state == GKDownloadManagerStateNone||dModel.state == GKDownloadManagerStateWaiting){//未开始 等待
                _RightStateLabel.text = Localized(@"队列中", nil);
            }else if(dModel.state == GKDownloadManagerStatePaused){//暂停
                _RightStateLabel.text = Localized(@"暂停", nil);
            }else if(dModel.state == GKDownloadManagerStateFailed){//失败
                _RightSelectBtn.hidden = NO;
                _RightStateLabel.hidden = YES;
            }else if(dModel.state == GKDownloadManagerStateFileFoesNotExist){//不存在
                _RightSelectBtn.hidden = NO;
                _RightStateLabel.hidden = YES;
            }else if(dModel.state == GKDownloadManagerStateFinished){//下载完成

            }
        }else{
            _RightSelectBtn.hidden = NO;
            _RightStateLabel.hidden = YES;
        }
    }
}

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
