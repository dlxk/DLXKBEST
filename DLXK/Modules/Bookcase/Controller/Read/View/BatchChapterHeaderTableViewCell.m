//
//  BatchChapterHeaderTableViewCell.m
//  DuLeXingKong
//
//  Created by HE XIN on 2020/7/6.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import "BatchChapterHeaderTableViewCell.h"
#import "ZYHCharpterManager.h"
@implementation BatchChapterHeaderTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = HexStringColor(@"#F8F8F8");

        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = kFont(16);
        _titleLabel.textColor = HexStringColor(@"#333333");
        _titleLabel.frame = CGRectMake(40, 13, screenWidth-40-18-16-10, 22);
        [self.contentView addSubview:_titleLabel];
        
        _descLabel = [[UILabel alloc] init];
        _descLabel.font = kFont(12);
        _descLabel.textColor = UIColorFromRGB(0xB1B1B1);
        _descLabel.frame = CGRectMake(screenWidth - 118, 13, 100, 22);
        _descLabel.textAlignment = 2;
        _descLabel.text = Localized(@"已下载", nil);
        _descLabel.hidden = YES;
        [self.contentView addSubview:_descLabel];
        
        _expansionImg = [[UIImageView alloc]init];
        _expansionImg.frame = CGRectMake(18, 15, 18, 18);
        [self.contentView addSubview:_expansionImg];
        
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.frame = CGRectMake(0, 5, 150, 38);
        [self.contentView addSubview:btn];
        _expansionBtn = btn;
        
        _RightSelectBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _RightSelectBtn.frame = CGRectMake(LL_ScreenWidth-18-26, 6, 36, 36);
        [_RightSelectBtn setImage:[UIImage imageNamed:@"at_icon_xz"] forState:0];
        [_RightSelectBtn setImage:[UIImage imageNamed:@"at_icon_xz_checked"] forState:UIControlStateSelected];
        [self.contentView addSubview:_RightSelectBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#191919");
            _titleLabel.textColor = HexStringColor(@"#FFFFFF");
            _descLabel.textColor = HexStringColor(@"#484848");
        }
        
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
}

- (void)setFZArr:(NSArray *)FZArr{
    _FZArr = FZArr;
    int aa = 0;
    for (int i = 0; i<FZArr.count; i++) {
        BookChapterDetailsModel *model = FZArr[i];
        if ([[ZYHCharpterManager sharedInstance] checkDownloadWithBookId:self.BookMessageModel._id charpterId:model.chapterid]) {
            aa = 1;
            _RightSelectBtn.hidden = YES;
            _descLabel.hidden = NO;
        }else{
            
        }
    }
    
    if (aa == 0) {
        _RightSelectBtn.hidden = NO;
        _descLabel.hidden = YES;
    }else{
        _RightSelectBtn.hidden = YES;
        _descLabel.hidden = NO;
    }
}

- (void)setListenBookArr:(NSArray *)ListenBookArr{
    _ListenBookArr = ListenBookArr;
    
    int aa = 0;
    int bb = 0;
    for (int i = 0; i<ListenBookArr.count; i++) {
        BookChapterDetailsModel *model = ListenBookArr[i];
        if ([GKWYMusicTool JudgeBookCharpter:model.chapterid AndBookid:self.BookMessageModel._id AndPer:self.currentPerId]) {
            bb = bb+1;
        }else{
            GKDownloadModel *dModel = [KDownloadManager modelWithID:[NSString stringWithFormat:@"%@-%@-%@",self.BookMessageModel._id,model.chapterid,self.currentPerId]];
            if (dModel) {
                aa = aa+1;
            }else{
                
            }
        }
    }
    
    if (bb == ListenBookArr.count) {
        _RightSelectBtn.hidden = YES;
        _descLabel.hidden = NO;
        _descLabel.text = Localized(@"已下载", nil);
    }else if (aa > 0) {
        _RightSelectBtn.hidden = YES;
        _descLabel.hidden = NO;
        _descLabel.text = Localized(@"下载中", nil);
    }else{
        _RightSelectBtn.hidden = NO;
        _descLabel.hidden = YES;
    }
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
