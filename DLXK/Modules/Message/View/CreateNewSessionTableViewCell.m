//
//  CreateNewSessionTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/6/14.
//

#import "CreateNewSessionTableViewCell.h"

@implementation CreateNewSessionTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _LeftUserHeadImgView = [[UIImageView alloc]init];
        _LeftUserHeadImgView.layer.cornerRadius = 22;
        _LeftUserHeadImgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_LeftUserHeadImgView];
        
        _LeftTopLab = [[UILabel alloc]init];
        _LeftTopLab.font = kFont(16);
        _LeftTopLab.textColor = HexStringColor(@"#333333");
        [self.contentView addSubview:_LeftTopLab];
        
        _LeftBottomLab = [[UILabel alloc]init];
        _LeftBottomLab.font = kFont(14);
        _LeftBottomLab.textColor = HexStringColor(@"#9A9A9A");
        [self.contentView addSubview:_LeftBottomLab];
        
        _RightRedLab = [[UILabel alloc]init];
        _RightRedLab.font = kFont(12);
        _RightRedLab.textColor = HexStringColor(@"#FF544C");
        _RightRedLab.textAlignment = 1;
        _RightRedLab.text = Localized(@"私信", nil);
        [self.contentView addSubview:_RightRedLab];
        _RightRedLab.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
        _RightRedLab.layer.borderWidth= 1;
        self.RightRedLab.layer.cornerRadius = 12.5;
        self.RightRedLab.layer.masksToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
            _LeftBottomLab.textColor = HexStringColor(@"#4D4D4D");
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.LeftUserHeadImgView.frame = CGRectMake(18, 11, 44, 44);
    
    self.LeftTopLab.frame = CGRectMake(70, 11, LL_ScreenWidth-188, 22);
    
    self.LeftBottomLab.frame = CGRectMake(70, 11+24, LL_ScreenWidth-188, 20);
    
    self.RightRedLab.frame = CGRectMake(LL_ScreenWidth-18-64,11+9.5,64,25);
        
}

- (void)setModel:(OtherUserModel *)model{
    _model = model;
    _LeftTopLab.text = _model.nick;
    _LeftBottomLab.text = [[NSString stringWithFormat:@"%@",_model.addtime] getShowStrFromTimeStamp];
    [_LeftUserHeadImgView loadImageWithUrl:_model.avatar placeHolder:nil];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
