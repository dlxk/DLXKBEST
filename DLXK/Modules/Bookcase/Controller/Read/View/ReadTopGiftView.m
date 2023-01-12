//
//  ReadTopGiftView.m
//  DLXK
//
//  Created by dlxk on 2021/7/23.
//

#import "ReadTopGiftView.h"
#import "GiftsModel.h"
#import "GiftCollectionViewCell.h"
#import "RechargeViewController.h"
#import "FansGiftRankView.h"

@interface ReadTopGiftView()
@property (weak, nonatomic) IBOutlet UILabel *GZZDDSLLab;
@property (weak, nonatomic) IBOutlet UIView *LineView;

@property (weak, nonatomic) IBOutlet UIButton *giveButton;
@property (weak, nonatomic) IBOutlet UICollectionViewFlowLayout *Layout;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionView;

@property (weak, nonatomic) IBOutlet UIView *AllBgView;

@property (weak, nonatomic) IBOutlet UIView *bgView;

@property (weak, nonatomic) IBOutlet UILabel *extraLabel;
@property (weak, nonatomic) IBOutlet UITextField *countTextField;

@property (weak, nonatomic) IBOutlet UITextField *GiftFSTextField;

@property (weak, nonatomic) IBOutlet UIView *GiftFSTBGView;

@property (weak, nonatomic) IBOutlet UIView *BtnView;
@property (weak, nonatomic) IBOutlet UIView *numView;
@property (weak, nonatomic) IBOutlet UIView *NumShuRuView;


@property (nonatomic, assign) CGFloat itemW;
@property (nonatomic, assign) NSInteger count;
@property (nonatomic, assign) NSInteger index;
@property (nonatomic, assign) NSInteger price;
@property (nonatomic, copy) NSString *gid;
@end
@implementation ReadTopGiftView

- (void)awakeFromNib
{
    [super awakeFromNib];
    self.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.52];
    
    UIWindow *window = [[[UIApplication sharedApplication] delegate] window];
    self.frame = window.bounds;
    [window addSubview:self];
    
    self.countTextField.userInteractionEnabled = NO;
    
    self.gifts = @[];
    
    _GiftFSTBGView.layer.borderWidth = 1;
    _GiftFSTBGView.layer.cornerRadius = 19;
    
    self.bgView.layer.cornerRadius = 12;
    
    _giveButton.layer.masksToBounds = YES;
    _giveButton.layer.cornerRadius = 23.f;
    
    
    [_collectionView registerNib:[UINib nibWithNibName:NSStringFromClass([GiftCollectionViewCell class]) bundle:nil] forCellWithReuseIdentifier:NSStringFromClass([GiftCollectionViewCell class])];
    
    self.Layout.scrollDirection = UICollectionViewScrollDirectionVertical;
    self.Layout.minimumLineSpacing      = 0;
    self.Layout.minimumInteritemSpacing = 0;
    
    _countTextField.layer.borderWidth = 1;
    _countTextField.layer.cornerRadius = 4;
    _countTextField.layer.masksToBounds = YES;
    

    _count = 1;
    _index = 0;
    _itemW = floor((screenWidth - 24) / 3);
    
    
    
    [_countTextField addTarget:self action:@selector(textChanged:) forControlEvents:UIControlEventEditingChanged];
    
    [self updateGiveButtonStatus];
    
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        self.bgView.backgroundColor = HexStringColor(@"#252727");
        self.AllBgView.backgroundColor = HexStringColor(@"#252727");
        self.GZZDDSLLab.textColor = HexStringColor(@"#909393");
        self.LineView.backgroundColor = HexStringColor(@"#303030");
        _GiftFSTBGView.layer.borderColor = HexStringColor(@"#303030").CGColor;
        self.GiftFSTextField.textColor = HexStringColor(@"#909393");
        _countTextField.layer.borderColor = HexStringColor(@"#303030").CGColor;
        self.countTextField.textColor = HexStringColor(@"#7C7C7C");
        
        self.collectionView.backgroundColor = HexStringColor(@"#252727");
        self.GiftFSTBGView.backgroundColor = HexStringColor(@"#252727");
        self.NumShuRuView.backgroundColor = HexStringColor(@"#252727");
        self.GiftFSTextField.backgroundColor = HexStringColor(@"#252727");
        self.BtnView.backgroundColor = HexStringColor(@"#252727");
        self.numView.backgroundColor = HexStringColor(@"#252727");
        [self.giveButton setTitleColor:HexStringColor(@"#FF544C") forState:UIControlStateNormal];
    }else{
        self.bgView.backgroundColor = [UIColor whiteColor];
        self.AllBgView.backgroundColor = [UIColor whiteColor];
        self.GZZDDSLLab.textColor = HexStringColor(@"#333333");
        self.LineView.backgroundColor = HexStringColor(@"#F1F1F1");
        _GiftFSTBGView.layer.borderColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0].CGColor;
        self.GiftFSTextField.textColor = HexStringColor(@"#333333");
        _countTextField.layer.borderColor = UIColorFromRGB(0xcccccc).CGColor;
        self.countTextField.textColor = HexStringColor(@"#333333");
        
        self.collectionView.backgroundColor = [UIColor whiteColor];
        self.GiftFSTBGView.backgroundColor = [UIColor whiteColor];
        self.NumShuRuView.backgroundColor = [UIColor whiteColor];
        self.GiftFSTextField.backgroundColor = [UIColor whiteColor];
        self.BtnView.backgroundColor = [UIColor whiteColor];
        self.numView.backgroundColor = [UIColor whiteColor];
        [self.giveButton setTitleColor:HexStringColor(@"#FFFFFF") forState:UIControlStateNormal];
    }

}

- (void)loadFansGiftData {
    [HttpTools getGiftsListWithParams:@{} success:^(id  _Nonnull json) {
        GiftsModel *model = json;
        if (model.success) {
            self.gifts = model.gift;
            
            if (self.gifts.count == 0) return;
            
            GiftModel *model = self.gifts.firstObject;
            self.price = model.money.integerValue;
            self.gid = model.gid;
            [self updateGiveButtonStatus];
            
            [self.collectionView reloadData];
        }
    } failure:^(NSError * _Nonnull error) {

    }];
}

- (IBAction)ClickCloseBtn:(UIButton *)sender {
    [self removeFromSuperview];
}

- (void)textChanged:(UITextField *)textField {
    [self updateGiveButtonStatus];
}

- (IBAction)ClickZSPHBtn:(UIButton *)sender {
    [self removeFromSuperview];
    FansGiftRankView *RankView = [[NSBundle mainBundle]loadNibNamed:@"FansGiftRankView" owner:self options:nil].lastObject;
    RankView.BookFansId = self.bookId;
    [RankView loadFansGiftRankData];
}

- (IBAction)reduceCount:(id)sender {
    if (_count == 0) {
        return;
    }
    _count --;
    _countTextField.text = [NSString stringWithFormat:@"%zd", _count];
    [self updateGiveButtonStatus];
}

- (IBAction)increaceCount:(id)sender {
    _count ++;
    _countTextField.text = [NSString stringWithFormat:@"%zd", _count];
    [self updateGiveButtonStatus];
}

- (IBAction)giveGift:(id)sender {
    
    NSInteger count = _countTextField.text.integerValue;
    NSInteger integral = _price * count;
    if (integral < [UserModel sharedUserModel].money.integerValue) {
        if (_count == 0) {
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"giveGiftsZeroCheckTitle", nil) toView:self.viewController.view];
            return;
        }
        [MBProgressHUD an_showIndicatorAndMessage:@"" andtoView:self.viewController.view];
        [HttpTools giveGiftsWithParams:@{@"_id":[NSString stringWithFormat:@"%@",_bookId], @"num":[NSString stringWithFormat:@"%ld",(long)_count], @"gid":[NSString stringWithFormat:@"%@",_gid],@"cid":[NSString stringWithFormat:@"%@",_cid],@"did":[NSString stringWithFormat:@"%@",_did]} success:^(id  _Nonnull json) {
            [MBProgressHUD an_hideHudForView:self.viewController.view];
            BaseModel *model = json;
            if (model.success) {
                [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"giveGiftsSuccessTitle", nil) toView:self.viewController.view];

                NSInteger money = [UserModel sharedUserModel].money.integerValue;
                money -= self.price * self.count;
                [UserModel sharedUserModel].money = [NSString stringWithFormat:@"%zd", money];
                
                [UserDefaults setObject:[UserModel sharedUserModel].mj_JSONString forKey:kUserInfoKey];
                [UserDefaults synchronize];
                
            } else {
                [MBProgressHUD an_showMessage:model.msg toView:self.viewController.view];
            }
        } failure:^(NSError * _Nonnull error) {
            [MBProgressHUD an_hideHudForView:self.viewController.view];
            [MBProgressHUD an_showMessage:NSLocalizedStringForKey(@"requestErrorTitle", nil) toView:self.viewController.view];
        }];
    }else{
        RechargeViewController *centerVc = [[RechargeViewController alloc] init];
        [self.viewController.navigationController pushViewController:centerVc animated:YES];
    }
}

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
//    return  0;
    return self.gifts.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GiftCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([GiftCollectionViewCell class]) forIndexPath:indexPath];
    cell.model = _gifts[indexPath.row];
    cell.cellSelected = (indexPath.row == _index);

    return cell;
}

//- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
//    return 0;
//}
//
//- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
//    return 0;
//}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 0, 0, 0);
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    return CGSizeMake(_itemW, 80);
}

////headerview的size
//- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
//    return CGSizeMake(0, 0);
//}
////footer的size
//- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section{
//    return CGSizeMake(0, 0);
//}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    _index = indexPath.row;
    [self.collectionView reloadData];
    
    GiftModel *model = _gifts[_index];
    _price = model.money.integerValue;
    _gid = model.gid;
    
    [self updateGiveButtonStatus];
}

- (void)updateGiveButtonStatus {
    if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
        if ([UserModel sharedUserModel].money.length > 0) {
            NSString *scoreDesc = [NSString stringWithFormat:NSLocalizedStringForKey(@"extraIntegralTitle", nil), [UserModel sharedUserModel].money];
            NSMutableAttributedString *scoreMDesc = [[NSMutableAttributedString alloc] initWithString:scoreDesc];
            [scoreMDesc addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x7C7C7C) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFB5B5B) range:[scoreDesc rangeOfString:[UserModel sharedUserModel].money]];
            _extraLabel.attributedText = scoreMDesc;
        }
        _giveButton.backgroundColor = HexStringColor(@"#252727");
        NSInteger count = _countTextField.text.integerValue;
        NSInteger integral = _price * count;
        if (integral < [UserModel sharedUserModel].money.integerValue) {
            _giveButton.layer.borderWidth = 1;
            _giveButton.layer.borderColor = UIColorFromRGB(0xFF6464).CGColor;
            [_giveButton setTitle:NSLocalizedStringForKey(@"DashangTitle", nil) forState:UIControlStateNormal];
        } else {
            _giveButton.layer.borderWidth = 1;
            _giveButton.layer.borderColor = UIColorFromRGB(0xcccccc).CGColor;
            [_giveButton setTitle:NSLocalizedStringForKey(@"extraNoEnoughTitle", nil) forState:UIControlStateNormal];
        }
    }else{
        if ([UserModel sharedUserModel].money.length > 0) {
            NSString *scoreDesc = [NSString stringWithFormat:NSLocalizedStringForKey(@"extraIntegralTitle", nil), [UserModel sharedUserModel].money];
            NSMutableAttributedString *scoreMDesc = [[NSMutableAttributedString alloc] initWithString:scoreDesc];
            [scoreMDesc addAttribute:NSFontAttributeName value:kFont(16) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0x212121) range:NSMakeRange(0, scoreMDesc.length)];
            [scoreMDesc addAttribute:NSForegroundColorAttributeName value:UIColorFromRGB(0xFB5B5B) range:[scoreDesc rangeOfString:[UserModel sharedUserModel].money]];
            _extraLabel.attributedText = scoreMDesc;
        }
        
        NSInteger count = _countTextField.text.integerValue;
        NSInteger integral = _price * count;
        if (integral < [UserModel sharedUserModel].money.integerValue) {
            _giveButton.backgroundColor = UIColorFromRGB(0xFF6464);
            [_giveButton setTitle:NSLocalizedStringForKey(@"DashangTitle", nil) forState:UIControlStateNormal];
        } else {
            _giveButton.backgroundColor = UIColorFromRGB(0xcccccc);
            [_giveButton setTitle:NSLocalizedStringForKey(@"extraNoEnoughTitle", nil) forState:UIControlStateNormal];
        }
    }
}

@end
