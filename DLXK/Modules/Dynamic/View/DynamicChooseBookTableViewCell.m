//
//  DynamicChooseBookTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/8/20.
//

#import "DynamicChooseBookTableViewCell.h"
#import "BookReadRecordDBRLMObject.h"

@implementation DynamicChooseBookTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _LeftUserHeadImgView = [[UIImageView alloc]init];
        _LeftUserHeadImgView.layer.cornerRadius = 4;
        _LeftUserHeadImgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_LeftUserHeadImgView];
        
        _LeftTopLab = [[UILabel alloc]init];
        _LeftTopLab.font = BoldFont(16);
        _LeftTopLab.textColor = HexStringColor(@"#333333");
        [self.contentView addSubview:_LeftTopLab];
        
        _LeftBottomLab = [[UILabel alloc]init];
        _LeftBottomLab.font = kFont(13);
        _LeftBottomLab.textColor = HexStringColor(@"#AAAAAA");
        [self.contentView addSubview:_LeftBottomLab];
        
        _LeftReadLab = [[UILabel alloc]init];
        _LeftReadLab.font = kFont(13);
        _LeftReadLab.textColor = HexStringColor(@"#AAAAAA");
        [self.contentView addSubview:_LeftReadLab];
        
        _RightChooseImage = [[UIImageView alloc]init];
        [self.contentView addSubview:_RightChooseImage];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
            _LeftBottomLab.textColor = HexStringColor(@"#707070");
            _LeftReadLab.textColor = HexStringColor(@"#707070");
        }

    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.LeftUserHeadImgView.frame = CGRectMake(18, 8, 55, 74);
    
    self.LeftTopLab.frame = CGRectMake(89, 14, LL_ScreenWidth-127, 22);
    
    self.LeftBottomLab.frame = CGRectMake(89, 38, LL_ScreenWidth-127, 18);
    
    self.LeftReadLab.frame = CGRectMake(89, 58, LL_ScreenWidth-127, 18);
    
    self.RightChooseImage.frame = CGRectMake(LL_ScreenWidth-18-16, 37, 16, 16);
}

- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) return;
    
    if (_model._id.integerValue == 0) {
        return;
    }
    
    _LeftTopLab.text = _model.title;
    _LeftBottomLab.text = _model.author;
    [_LeftUserHeadImgView loadImageWithUrl:_model.cover placeHolder:nil];
    
    BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:_model._id];
    if (!readRecordModel) {
        self.LeftReadLab.text = NSLocalizedStringForKey(@"bookshelfUnReadTitle", nil);
    } else {
        NSString *JDStr = NSLocalizedStringForKey(@"bookshelfHasReadTitle", nil);
        if (![[NSString stringWithFormat:@"%@",readRecordModel.lastReadChaptersName] isEqualToString:@"(null)"]) {
            self.LeftReadLab.text = [NSString stringWithFormat:@"%@到:%@", JDStr,readRecordModel.lastReadChaptersName];
        }else{
            self.LeftReadLab.text = JDStr;
        }
        
    }

}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
