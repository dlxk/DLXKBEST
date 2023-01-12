//
//  BookDetailsZZMessageTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/12/6.
//

#import "BookDetailsZZMessageTableViewCell.h"
#import "UserInformationViewController.h"
@interface BookDetailsZZMessageTableViewCell()
@property (weak, nonatomic) IBOutlet UIImageView *authorImageView;
@property (weak, nonatomic) IBOutlet UILabel *ZJZJShowLab;

@property (weak, nonatomic) IBOutlet UILabel *authorNameLabel;
@property (weak, nonatomic) IBOutlet UILabel *authorSignLabel;//作者个性签名
@property (weak, nonatomic) IBOutlet UIButton *followButton;

@property (weak, nonatomic) IBOutlet UIView *LineView;


- (IBAction)clickAuthor:(id)sender;
- (IBAction)clickFollow:(id)sender;
@end

@implementation BookDetailsZZMessageTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    _followButton.layer.masksToBounds = YES;
    _followButton.layer.cornerRadius = 14;
    _followButton.layer.borderWidth = 1;
    _followButton.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.authorNameLabel.textColor = HexStringColor(@"#FFFFFF");
        self.ZJZJShowLab.textColor = HexStringColor(@"#FFFFFF");
        self.LineView.backgroundColor = HexStringColor(@"#111111");
    }else{
        self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
        self.authorNameLabel.textColor = HexStringColor(@"#333333");
        self.ZJZJShowLab.textColor = HexStringColor(@"#333333");
        self.LineView.backgroundColor = HexStringColor(@"#F4F4F5");
    }
    // Initialization code
}

- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) {
        return;
    }
//    if (_model.sign.length > 0) {
//        _authorSignLabel.text = _model.sign;
//    }
    
    [_authorImageView loadAvatarImageWithUrl:_model.avatar placeHolder:@"avatar_default"];
    _authorNameLabel.text = _model.author;
    if ([_model.authorid isEqualToString:[UserModel sharedUserModel].uid]) {
        _followButton.hidden = YES;
    } else {
        _followButton.hidden = NO;
        
        if (_model.isfollow == 0) {
            _followButton.selected = NO;
            _followButton.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
            [_followButton setBackgroundImage:[UIColorFromRGB(0xFF544C) createImage] forState:UIControlStateNormal];
            [_followButton setImage:[UIImage imageNamed:@"User_Head_JiaHao"] forState:UIControlStateNormal];
            [_followButton setImage:[UIImage imageNamed:@"User_Head_JiaHao"] forState:UIControlStateSelected];
        } else {
            _followButton.hidden = YES;
            _followButton.selected = YES;
            _followButton.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
            [_followButton setBackgroundImage:[UIColorFromRGB(0xCCCCCC) createImage] forState:UIControlStateNormal];
            [_followButton setImage:nil forState:UIControlStateNormal];
            [_followButton setImage:nil forState:UIControlStateSelected];
        }
    }
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
        self.authorNameLabel.textColor = HexStringColor(@"#FFFFFF");
        self.ZJZJShowLab.textColor = HexStringColor(@"#FFFFFF");
        self.LineView.backgroundColor = HexStringColor(@"#111111");
    }else{
        self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
        self.authorNameLabel.textColor = HexStringColor(@"#333333");
        self.ZJZJShowLab.textColor = HexStringColor(@"#333333");
        self.LineView.backgroundColor = HexStringColor(@"#F4F4F5");
    }
}

- (IBAction)clickAuthor:(UIButton *)sender {
    UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
    centerVc.userId = _model.authorid;
    [self.viewController.navigationController pushViewController:centerVc animated:YES];
}

- (IBAction)clickFollow:(id)sender {
    if (_followButton.selected) {
        [HttpTools cancelAttentionWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_model.authorid]} success:^(id  _Nonnull json) {
            BaseModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:@"已取消" toView:self.viewController.view];
                self.followButton.selected = NO;
                self.followButton.layer.borderColor = HexStringColor(@"#FF544C").CGColor;
                [self.followButton setBackgroundImage:[UIColorFromRGB(0xFF544C) createImage] forState:UIControlStateNormal];
                [self.followButton setImage:[UIImage imageNamed:@"User_Head_JiaHao"] forState:UIControlStateNormal];
                [self.followButton setImage:[UIImage imageNamed:@"User_Head_JiaHao"] forState:UIControlStateSelected];
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
        }];
    } else {
        [HttpTools addAttentionWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_model.authorid]} success:^(id  _Nonnull json) {
            BaseModel *model = [BaseModel mj_objectWithKeyValues:json];
            if (model.success) {
                [MBProgressHUD an_showMessage:[NSString stringWithFormat:@"已%@", NSLocalizedStringForKey(@"followTitle", nil)] toView:self.viewController.view];
                self.followButton.selected = YES;
                self.followButton.layer.borderColor = HexStringColor(@"#CCCCCC").CGColor;
                [self.followButton setBackgroundImage:[UIColorFromRGB(0xCCCCCC) createImage] forState:UIControlStateNormal];
                [self.followButton setImage:nil forState:UIControlStateNormal];
                [self.followButton setImage:nil forState:UIControlStateSelected];
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
        }];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
