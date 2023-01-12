//
//  ListenMyDowYXZTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/12/28.
//

#import "ListenMyDowYXZTableViewCell.h"

@implementation ListenMyDowYXZTableViewCell


- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        _BookCvoerImageV = [[UIImageView alloc]init];
        _BookCvoerImageV.layer.shadowColor = [UIColor colorWithRed:0/255.0 green:0/255.0 blue:0/255.0 alpha:0.06].CGColor;
        _BookCvoerImageV.layer.shadowOffset = CGSizeMake(0,0);
        _BookCvoerImageV.layer.shadowRadius = 12;
        _BookCvoerImageV.layer.shadowOpacity = 1;
        _BookCvoerImageV.layer.cornerRadius = 5;
        [self.contentView addSubview:_BookCvoerImageV];
        
        _BookNameLab = [[UILabel alloc]init];
        _BookNameLab.font = kFont(18);
        _BookNameLab.textColor = HexStringColor(@"#212121");
        [self.contentView addSubview:_BookNameLab];
        
        _NumAndSizeLab = [[UILabel alloc]init];
        _NumAndSizeLab.font = kFont(14);
        _NumAndSizeLab.textColor = HexStringColor(@"#6C6C6C");
        [self.contentView addSubview:_NumAndSizeLab];
        
        _GuanLiBtn = [[UIButton alloc]init];
        _GuanLiBtn.backgroundColor = HexStringColor(@"#F7F7F7");
        [_GuanLiBtn setTitleColor:HexStringColor(@"#6C6C6C") forState:UIControlStateNormal];
        [_GuanLiBtn setTitle:Localized(@"管理", nil) forState:UIControlStateNormal];
        _GuanLiBtn.titleLabel.font = kFont(14);
        _GuanLiBtn.layer.cornerRadius = 12.5;
        _GuanLiBtn.layer.masksToBounds = YES;
        [_GuanLiBtn addTarget:self action:@selector(ClickGuanLiBtn) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_GuanLiBtn];
        
        _ChooseBtn = [[UIButton alloc]init];
        [_ChooseBtn addTarget:self action:@selector(ClickChooseBtn) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_ChooseBtn];
        
        _RightChooseImage = [[UIImageView alloc]init];
        [self.contentView addSubview:_RightChooseImage];
        _BookCvoerImageV.layer.masksToBounds = YES;
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            _BookNameLab.textColor = HexStringColor(@"#FFFFFF");
            _NumAndSizeLab.textColor = HexStringColor(@"#707070");
            _GuanLiBtn.backgroundColor = HexStringColor(@"#313131");
            [_GuanLiBtn setTitleColor:HexStringColor(@"#727272") forState:UIControlStateNormal];
            
        }
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.BookCvoerImageV.frame = CGRectMake(18, 16, 68, 91);
        
    self.BookNameLab.frame = CGRectMake(98, 16+20, LL_ScreenWidth-51-18-98, 22);
    
    self.NumAndSizeLab.frame = CGRectMake(98, 16+52, LL_ScreenWidth-51-18-98, 20);
    
    self.GuanLiBtn.frame = CGRectMake(LL_ScreenWidth-51-18, 16+33, 51, 25);
    
    self.RightChooseImage.frame = CGRectMake(LL_ScreenWidth-18-16, 38+16, 16, 16);
    
    self.ChooseBtn.frame = CGRectMake(LL_ScreenWidth-14-56, 18+16, 56, 56);
}

- (void)setCellDic:(NSDictionary *)CellDic{
    _CellDic = CellDic;
    
    [self.BookCvoerImageV loadImageWithUrl:[NSString stringWithFormat:@"%@",CellDic[@"BookCover"]] placeHolder:nil];
    
    self.BookNameLab.text = [NSString stringWithFormat:@"%@",CellDic[@"BookName"]];
    
    self.NumAndSizeLab.text = [NSString stringWithFormat:@"%@K",CellDic[@"BookCacheSize"]];
    
    if (self.editType == 0) {
        self.RightChooseImage.hidden = YES;
        self.ChooseBtn.hidden = YES;
        self.GuanLiBtn.hidden = NO;
    }else{
        self.RightChooseImage.hidden = NO;
        self.ChooseBtn.hidden = NO;
        self.GuanLiBtn.hidden = YES;
    }
}

- (void)ClickChooseBtn{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ListenMyDowYXZTableViewCellClickCellmodel:WithBtnType:)]) {
        [self.delegate ListenMyDowYXZTableViewCellClickCellmodel:_CellDic WithBtnType:@"Choose"];
    }
}

- (void)ClickGuanLiBtn{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ListenMyDowYXZTableViewCellClickCellmodel:WithBtnType:)]) {
        [self.delegate ListenMyDowYXZTableViewCellClickCellmodel:_CellDic WithBtnType:@"GuanLi"];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
