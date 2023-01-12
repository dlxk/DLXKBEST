//
//  DynamicChooseTopicTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/6/23.
//

#import "DynamicChooseTopicTableViewCell.h"

@implementation DynamicChooseTopicTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _LeftUserHeadImgView = [[UIImageView alloc]init];
//        _LeftUserHeadImgView.layer.cornerRadius = 4;
//        _LeftUserHeadImgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_LeftUserHeadImgView];
        
        _LeftTopLab = [[UILabel alloc]init];
        _LeftTopLab.font = kFont(14);
        _LeftTopLab.textColor = HexStringColor(@"#333333");
        [self.contentView addSubview:_LeftTopLab];
        
        _LeftBottomLab = [[UILabel alloc]init];
        _LeftBottomLab.font = kFont(12);
        _LeftBottomLab.textColor = HexStringColor(@"#808080");
        [self.contentView addSubview:_LeftBottomLab];

        _CellLineView = [[UIView alloc]init];
        _CellLineView.backgroundColor = HexStringColor(@"#F3F3F3");
        [self.contentView addSubview:_CellLineView];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
            _LeftBottomLab.textColor = HexStringColor(@"#808080");
            _CellLineView.backgroundColor = HexStringColor(@"#313131");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.LeftUserHeadImgView.frame = CGRectMake(18, 12, 40, 40);
    
    self.LeftTopLab.frame = CGRectMake(66, 13, LL_ScreenWidth-127, 20);
    
    self.LeftBottomLab.frame = CGRectMake(66, 35, LL_ScreenWidth-127, 17);
    
    self.CellLineView.frame = CGRectMake(18, 64, LL_ScreenWidth-36, 1);
}
//{
//id = 2;
//name = "\U65b0\U624b";
//pic = "https://groupimg.dlxk.com/topic_2.png";
//total = 0;
//},
- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    [_LeftUserHeadImgView loadImageWithUrl:[NSString stringWithFormat:@"%@",CellDic[@"pic"]] placeHolder:nil];
    _LeftTopLab.text = [NSString stringWithFormat:@"#%@#",CellDic[@"name"]];
    _LeftBottomLab.text = [NSString stringWithFormat:@"讨论%@",CellDic[@"total"]];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
