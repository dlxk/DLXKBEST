//
//  MyFCRedPacketsTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/1/11.
//

#import "MyFCRedPacketsTableViewCell.h"

@implementation MyFCRedPacketsTableViewCell


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _LeftTopLab = [[UILabel alloc]init];
        _LeftTopLab.font = BoldFont(16);
        _LeftTopLab.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_LeftTopLab];
        
        _LeftNumLab= [[UILabel alloc]init];
        _LeftNumLab.font = kFont(14);
        _LeftNumLab.textColor = HexStringColor(@"#6C6C6C");
        [self.contentView addSubview:_LeftNumLab];
        
        _LeftBottomLab = [[UILabel alloc]init];
        _LeftBottomLab.font = kFont(12);
        _LeftBottomLab.textColor = HexStringColor(@"#9C9C9C");
        [self.contentView addSubview:_LeftBottomLab];
        
        _RightTextLab = [[UILabel alloc]init];
        _RightTextLab.font = kFont(16);
        _RightTextLab.textColor = HexStringColor(@"#FF544C");
        _RightTextLab.textAlignment = 2;
        _RightTextLab.numberOfLines = 0;
        [self.contentView addSubview:_RightTextLab];
        
        _CelllineView = [[UIView alloc]init];
        _CelllineView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
        [self.contentView addSubview:_CelllineView];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
            _LeftBottomLab.textColor = HexStringColor(@"#707070");
            _RightTextLab.textColor = HexStringColor(@"#FF544C");
            _LeftNumLab.textColor = HexStringColor(@"#A2A2A2");
            _CelllineView.backgroundColor = [UIColor colorWithHexString:@"#313131"];
        }

    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.LeftTopLab.frame = CGRectMake(16, 16, LL_ScreenWidth-102, 22);
    
    self.LeftNumLab.frame = CGRectMake(16, 46, LL_ScreenWidth-102, 20);
    
    self.LeftBottomLab.frame = CGRectMake(16, 74, LL_ScreenWidth-102, 17);
    
    self.RightTextLab.frame = CGRectMake(LL_ScreenWidth-86,0,70,107);
        
    self.CelllineView.frame = CGRectMake(0, 107, LL_ScreenWidth, 1);
}

- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    
    _LeftTopLab.text = [NSString stringWithFormat:@"%@", CellDic[@"binfo"][@"title"]];
    
    _LeftNumLab.text =[NSString stringWithFormat:@"已领取 %@/%@", CellDic[@"draw"],CellDic[@"num"]];
    
    _LeftBottomLab.text = [NSString stringWithFormat:@"%@·%@", CellDic[@"tname"],CellDic[@"addtime"]];

    _RightTextLab.text = [NSString stringWithFormat:@"%@", CellDic[@"money"]];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
