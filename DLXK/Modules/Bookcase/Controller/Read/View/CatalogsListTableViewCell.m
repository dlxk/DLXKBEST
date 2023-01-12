//
//  CatalogsListTableViewCell.m
//  DuLeXingKong
//
//  Created by Peter on 2020/2/12.
//  Copyright © 2020 武汉书⾕⽹络科技有限公司. All rights reserved.
//

#import "CatalogsListTableViewCell.h"
#import "BookChapterDBRLMObject.h"
#import "BookReadRecordDBRLMObject.h"
@interface CatalogsListTableViewCell()

@property (weak, nonatomic) IBOutlet UILabel *chapterNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *wordsLabel;

@property (weak, nonatomic) IBOutlet UIImageView *lockImageView;

@end

@implementation CatalogsListTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        _wordsLabel.textColor = HexStringColor(@"#6B6B6B");
    }
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setModel:(BookChapterDetailsModel *)model {
    _model = model;
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        _wordsLabel.textColor = HexStringColor(@"#6B6B6B");
    }else{
        self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
        _wordsLabel.textColor = HexStringColor(@"#A3A3A3");
    }
    _chapterNameLabel.text = _model.title;
    _wordsLabel.text = [NSString stringWithFormat:@"%@ | %@字", [[NSString stringWithFormat:@"%ld",(long)model.timestamp] getShowStrFromTimeStamp], _model.size];
    
    if (_model.isvip) {
        _chapterNameLabel.textColor = HexStringColor(@"#A3A3A3");
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            _chapterNameLabel.textColor = HexStringColor(@"#6B6B6B");
        }
        _lockImageView.image = [UIImage imageNamed:@"ml_btn_lock"];
    } else {
        BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:_BookID AndChapterID:_model.chapterid];
        if (ChapterDBModel != nil) {
            //文件地址
            NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
            NSFileManager *fileManager = [NSFileManager defaultManager];
            //bookid chapterid time时间戳
            NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",_BookID,_model.chapterid,(long)ChapterDBModel.upTimestamp]];
            BOOL isDirExist= [fileManager fileExistsAtPath:filePath];
            //判断文件夹是否存在
            if (isDirExist) {
//                NSLog(@"文件夹存在");
                _chapterNameLabel.textColor = HexStringColor(@"#333333");
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    _chapterNameLabel.textColor = HexStringColor(@"#FFFFFF");
                }
                _lockImageView.image = nil;
            }else{
                _chapterNameLabel.textColor = HexStringColor(@"#A3A3A3");
                if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                    _chapterNameLabel.textColor = HexStringColor(@"#6B6B6B");
                }
                _lockImageView.image = [UIImage imageNamed:@"ml_btn_download"];
            }
        }else{
            _chapterNameLabel.textColor = HexStringColor(@"#A3A3A3");
            if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
                _chapterNameLabel.textColor = HexStringColor(@"#6B6B6B");
            }
            _lockImageView.image = [UIImage imageNamed:@"ml_btn_ulcok"];
        }
    }
    
    BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:_BookID];
    if (!readRecordModel || (readRecordModel.lastReadChaptersID.intValue == 0&&readRecordModel.endChapters.intValue == 0)) {
        //未看过
    }else{
        //看过
        //获取阅读记录的章节id
        if (!readRecordModel.lastReadChaptersID) {
            //为空
        }else{
            if ([_model.chapterid isEqualToString:readRecordModel.lastReadChaptersID]) {
                _chapterNameLabel.textColor = UIColorFromRGB(0xFF544C);
            }
        }
    }
}

@end
