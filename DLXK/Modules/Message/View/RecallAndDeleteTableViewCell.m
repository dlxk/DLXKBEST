//
//  RecallAndDeleteTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/11/23.
//

#import "RecallAndDeleteTableViewCell.h"

@implementation RecallAndDeleteTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor clearColor];
        
        _headTimeLab = [[UILabel alloc]init];
        _headTimeLab.font = kFont(13);
        _headTimeLab.textColor = HexStringColor(@"#9C9C9C");
        _headTimeLab.textAlignment = 1;
        [self.contentView addSubview:_headTimeLab];

        _headTimeLab.userInteractionEnabled = YES;
        UITapGestureRecognizer *textMessageTap =
            [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapTextMessage:)];
        textMessageTap.numberOfTapsRequired = 1;
        textMessageTap.numberOfTouchesRequired = 1;
        [self.headTimeLab addGestureRecognizer:textMessageTap];
    }
    return self;
    
}

- (void)tapTextMessage:(UIGestureRecognizer *)gestureRecognizer {
    if ([self.delegate respondsToSelector:@selector(didTapMessageCell:)]) {
        [self.delegate didTapMessageCell:self.DataDic];
    }
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
}

- (void)setDataDic:(NSDictionary *)DataDic{
    _DataDic = DataDic;
    
    self.headTimeLab.text = [NSString stringWithFormat:@"%@",_DataDic[@"content"]];
    [self.headTimeLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(15);
        make.left.equalTo(self.contentView);
        make.width.equalTo(LL_ScreenWidth);
        make.height.equalTo(18);
    }];
    
    if ([[NSString stringWithFormat:@"%@",_DataDic[@"extra"]] isEqualToString:@"你撤回了一条消息  重新编辑"]) {
        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:[NSString stringWithFormat:@"%@",_DataDic[@"extra"]]];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#5194EF") range:NSMakeRange(Availatt.length-4,4)];
        self.headTimeLab.attributedText = Availatt;
    }
}


- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

//{
//content = "\U5df2\U64a4\U56de\U4e00\U6761\U6d88\U606f";
//extra = "";
//isread = 0;
//messid = 87019;
//mine = 1;
//posted = 1637650267;
//type = "-1";
//}
@end
