//
//  ReleaseTheDynamicDXBookTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2023/1/10.
//

#import "ReleaseTheDynamicDXBookTableViewCell.h"

@implementation ReleaseTheDynamicDXBookTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _MainView = [[UIView alloc]init];
        _MainView.backgroundColor = HexStringColor(@"#F5F5F5");
        _MainView.layer.cornerRadius = 4;
        _MainView.layer.masksToBounds = YES;
        [self.contentView addSubview:_MainView];
        
        _LeftUserHeadImgView = [[UIImageView alloc]init];
        _LeftUserHeadImgView.layer.cornerRadius = 4;
        _LeftUserHeadImgView.layer.masksToBounds = YES;
        [self.contentView addSubview:_LeftUserHeadImgView];
        
        _LeftTopLab = [[UILabel alloc]init];
        _LeftTopLab.font = kFont(14);
        _LeftTopLab.textColor = HexStringColor(@"#333333");
        [self.contentView addSubview:_LeftTopLab];
        
        _LeftBottomLab = [[UILabel alloc]init];
        _LeftBottomLab.font = kFont(12);
        _LeftBottomLab.textColor = HexStringColor(@"#848484");
        _LeftBottomLab.numberOfLines = 0;
        [self.contentView addSubview:_LeftBottomLab];
        
        _DelBtn = [[UIButton alloc]init];
        [_DelBtn setImage:[UIImage imageNamed:@"ReleaseDynamicChooseBook_colsed"] forState:UIControlStateNormal];
        [_DelBtn addTarget:self action:@selector(ClickDelBtn) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_DelBtn];

        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _MainView.backgroundColor = HexStringColor(@"#282828");
            _LeftTopLab.textColor = HexStringColor(@"#FFFFFF");
            _LeftBottomLab.textColor = HexStringColor(@"#848484");
            [_DelBtn setImage:[UIImage imageNamed:@"ReleaseDynamicChooseBook_colsed_Dark"] forState:UIControlStateNormal];
        }

    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.MainView.frame = CGRectMake(18, 0, LL_ScreenWidth-36, 75);
    
    self.LeftUserHeadImgView.frame = CGRectMake(24, 6, 47, 63);
    
    self.LeftTopLab.frame = CGRectMake(81, 9, LL_ScreenWidth-127, 22);
    
    self.LeftBottomLab.frame = CGRectMake(81, 32, LL_ScreenWidth-64-81, 34);
    
    self.DelBtn.frame = CGRectMake(LL_ScreenWidth-18-3-38, 0, 38, 38);
}

- (void)ClickDelBtn{
    if (_clickDelBlock) {
        _clickDelBlock();
    }
}

- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) return;
    
    if (_model._id.integerValue == 0) {
        return;
    }
    
    _LeftTopLab.text = _model.title;
    _LeftBottomLab.text = _model.remark;
    [_LeftUserHeadImgView loadImageWithUrl:_model.cover placeHolder:nil];
    
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
