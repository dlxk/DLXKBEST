//
//  BookDetailsPicCommentTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/7/18.
//

#import "BookDetailsPicCommentTableViewCell.h"
#import "UserInformationViewController.h"
#import "CommentDetailsViewController.h"
#import "UILabel+YBAttributeTextTapAction.h"

@implementation BookDetailsPicCommentTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = HexStringColor(@"#F5F5F5");
        
        _avatarImageView = [[UIImageView alloc]init];
        _avatarImageView.layer.cornerRadius = 19;
        _avatarImageView.layer.masksToBounds = YES;
        [self.contentView addSubview:_avatarImageView];
        
        _GJImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:_GJImgView];
        
        [self.GJImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.avatarImageView);
            make.width.equalTo(38.0/54.0*106.0);
            make.height.equalTo(38.0/54.0*106.0);
        }];
        
        _nicknameLabel = [[UILabel alloc]init];
        _nicknameLabel.font = BoldFont(20);
        _nicknameLabel.textColor = HexStringColor(@"#333333");
        _nicknameLabel.textAlignment = 0;
        [self.contentView addSubview:_nicknameLabel];
        
        _TimeLab = [[UILabel alloc]init];
        _TimeLab.font = kFont(13);
        _TimeLab.textColor = HexStringColor(@"#AAAAAA");
        _TimeLab.textAlignment = 0;
        [self.contentView addSubview:_TimeLab];
        
        _DingImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:_DingImgView];
        
        _VipImgView = [[UIImageView alloc]init];
        [self.contentView addSubview:_VipImgView];
        
        _TwoImageView = [[UIImageView alloc]init];
        [self.contentView addSubview:_TwoImageView];
        
        _ThreeImageView = [[UIImageView alloc]init];
        [self.contentView addSubview:_ThreeImageView];
        
//        _BookBQView = [[UIView alloc]init];
//        [_CellMainView addSubview:_BookBQView];
//
//        UIView * FirstView = [[UIView alloc]init];
//        FirstView.frame = CGRectMake(24, 151, LL_ScreenWidth-88, 1);
//        [FirstView drawLineOfDashByCAShapeLayer:FirstView lineLength:3 lineSpacing:3 lineColor:HexStringColor(@"#AAAAAA") lineDirection:YES];
//        [_CellMainView addSubview:FirstView];
//
//        _JRSJBtn = [[UIButton alloc]init];
//        _JRSJBtn.frame = CGRectMake(35, 291, LL_ScreenWidth-106, 46);
//        [_JRSJBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
//        [_JRSJBtn setTitle:Localized(@"bookJoinBookcase", nil) forState:UIControlStateNormal];
//        _JRSJBtn.titleLabel.font = kFont(16);
//        [_JRSJBtn addTarget:self action:@selector(JoinSJ:) forControlEvents:UIControlEventTouchUpInside];
//        [_CellMainView addSubview:_JRSJBtn];
    }
    return self;
    
}

- (void)layoutSubviews{
    [super layoutSubviews];
    self.avatarImageView.frame = CGRectMake(18, 53, 38, 38);
    
    self.GJImgView.frame = CGRectMake(18, 53, 38.0/54.0*106.0, 38.0/54.0*106.0);
    
    self.nicknameLabel.frame = CGRectMake(42, 24, 84, 113);
    
    self.TimeLab.frame = CGRectMake(124, 30, LL_ScreenWidth-142-18, 28);
    
}
- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
