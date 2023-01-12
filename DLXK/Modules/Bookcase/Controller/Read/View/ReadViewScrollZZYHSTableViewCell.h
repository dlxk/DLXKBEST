//
//  ReadViewScrollZZYHSTableViewCell.h
//  DLXK
//
//  Created by dlxk on 2021/7/27.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ReadViewScrollZZYHSTableViewCell : UITableViewCell

@property (nonatomic,strong) UIView *AuthorHasSomethingToSayView;//带标题和折角的作者有话说
@property(nonatomic,strong)UIImageView *SayViewLeftImgView;
@property(nonatomic,strong)UIImageView *SayViewRightImgView;
@property(nonatomic,strong)UIImageView *AuthorHeadImgView;
@property(nonatomic,strong)UILabel *AuthorNameLabel;
@property(nonatomic,strong)UILabel *AuthorSayFirstPageLabel;
@property(nonatomic,strong) UIView *AFLineView;
@property(nonatomic,strong) UILabel *AHSTSFirstBZPLLabel;//
@property(nonatomic,strong) UILabel *AHSTSFirstBZPLNumberLabel;
@property(nonatomic,strong) UIImageView *AHSTSFirstBZPLRightImgV;
@property(nonatomic,strong) UIButton *AHSTSFirstBZPLRightBtn;

@property (nonatomic,strong) UIView *ThisChapterReviewsView;//本章评论
@property(nonatomic,strong) UILabel *ReviewsNumberLabel;
@property(nonatomic,strong) UILabel *BZPLLAb;
@property(nonatomic,strong) UIImageView *RightImg;
@property(nonatomic,strong) UIButton *ThisChapterBZPLRightBtn;

@property(nonatomic,copy) NSDictionary *CellMessageDic;
@property (nonatomic, strong) BookModel *CellBookMessageModel;

@end

NS_ASSUME_NONNULL_END
