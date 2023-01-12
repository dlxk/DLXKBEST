//
//  BookCaseListCollectionViewCell.m
//  DLXK
//
//  Created by dlxk on 2021/9/15.
//

#import "BookCaseListCollectionViewCell.h"
#import "BookReadRecordDBRLMObject.h"
#import "BookcaseGroupDBRLMObject.h"
@implementation BookCaseListCollectionViewCell

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self)
    {
        self.contentView.backgroundColor = [UIColor whiteColor];
    
        self.CoverBGView = [[UIView alloc]init];
        self.CoverBGView.frame = CGRectMake(18, 0, 55, 74);
        self.CoverBGView.backgroundColor = HexStringColor(@"#F4F5F6");
        self.CoverBGView.layer.cornerRadius = 3.1;
        [self.contentView addSubview:self.CoverBGView];
        
        self.FBImageV = [[UIImageView alloc] initWithFrame:CGRectMake(5, 6, 21, 28)];
        self.FBImageV.layer.cornerRadius = 1.19;
        self.FBImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.FBImageV];
        
        self.SBImageV = [[UIImageView alloc] initWithFrame:CGRectMake(29, 6, 21, 28)];
        self.SBImageV.layer.cornerRadius = 1.19;
        self.SBImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.SBImageV];
        
        self.TBImageV = [[UIImageView alloc] initWithFrame:CGRectMake(5, 39, 21, 28)];
        self.TBImageV.layer.cornerRadius = 1.19;
        self.TBImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.TBImageV];
        
        self.FourBImageV = [[UIImageView alloc] initWithFrame:CGRectMake(29, 39, 21, 28)];
        self.FourBImageV.layer.cornerRadius = 1.19;
        self.FourBImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.FourBImageV];
        
        self.CoverImageV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 55, 74)];
        self.CoverImageV.layer.cornerRadius = 3.1;
        self.CoverImageV.layer.masksToBounds = YES;
        [_CoverBGView addSubview:self.CoverImageV];
        
        self.selectedImageView = [[UIImageView alloc] initWithFrame:CGRectMake(18, 29, 16, 16)];
        self.selectedImageView.contentMode = UIViewContentModeCenter;
        self.selectedImageView.hidden = YES;
        [self.contentView addSubview:self.selectedImageView];
        
        self.ZDImageV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 21, 20)];
        self.ZDImageV.image = [UIImage imageNamed:@"sj_icon_NewBook"];
        [_CoverBGView addSubview:self.ZDImageV];
        
        self.BookNameL = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 70, 25)];
        self.BookNameL.textColor = HexStringColor(@"#222222");
        self.BookNameL.font = BoldFont(18);
        [self.contentView addSubview:self.BookNameL];
        
        [self.BookNameL mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(6);
            make.left.equalTo(self.CoverBGView.mas_right).offset(16);
            make.height.equalTo(22);
        }];
        
        self.RedDianView = [[UIView alloc] init];
        self.RedDianView.frame = CGRectMake(270,207,6,6);
        self.RedDianView.alpha = 1.0;
        self.RedDianView.backgroundColor = [UIColor colorWithRed:255/255.0 green:100/255.0 blue:100/255.0 alpha:1.0];
        self.RedDianView.layer.cornerRadius = 3;
        [self.contentView addSubview:self.RedDianView];
        [self.RedDianView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.BookNameL);
            make.left.equalTo(self.BookNameL.mas_right).offset(4);
            make.width.equalTo(6);
            make.height.equalTo(6);
        }];
        
        
        self.BookBQL = [[UILabel alloc] initWithFrame:CGRectMake(102, 40, LL_ScreenWidth-102-16-26, 20)];
        self.BookBQL.textColor = HexStringColor(@"#AAAAAA");
        self.BookBQL.font = kFont(13);
        [self.contentView addSubview:self.BookBQL];
        
        [self.BookBQL mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(30);
            make.left.equalTo(self.CoverBGView.mas_right).offset(16);
            make.right.equalTo(self.contentView).offset(-18);
            make.height.equalTo(18);
        }];

        self.BookUpdateL = [[UILabel alloc] initWithFrame:CGRectMake(102, 72, LL_ScreenWidth-102-16-26, 20)];
        self.BookUpdateL.textColor = HexStringColor(@"#AAAAAA");
        self.BookUpdateL.font = kFont(13);
        [self.contentView addSubview:self.BookUpdateL];
        
        [self.BookUpdateL mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(50);
            make.left.equalTo(self.CoverBGView.mas_right).offset(16);
            make.right.equalTo(self.contentView).offset(-18);
            make.height.equalTo(18);
        }];
        
        self.MoreBtn = [[UIButton alloc]init];
        self.MoreBtn.frame = CGRectMake(LL_ScreenWidth-34-10, 0, 34, 34);
        [self.MoreBtn setImage:[UIImage imageNamed:@"sj_ListCell_RightMore"] forState:UIControlStateNormal];
        [self.MoreBtn addTarget:self action:@selector(ClickMore) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:self.MoreBtn];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.CoverBGView.backgroundColor = HexStringColor(@"#373737");
            self.BookNameL.textColor = HexStringColor(@"#FFFFFF");
            self.BookBQL.textColor = HexStringColor(@"#707070");
            self.BookUpdateL.textColor = HexStringColor(@"#707070");

        }
    }
    
    return self;
}

- (void)ClickMore{
    if (self.delegate !=nil&&[self.delegate respondsToSelector:@selector(ListCellClickCellmodel:)]) {
        [self.delegate ListCellClickCellmodel:self.model];
    }
}

- (void)setEditType:(NSInteger)editType {
    if (editType == 2) {
        _selectedImageView.hidden = NO;
        _MoreBtn.hidden = YES;
        _selectedImageView.image = [UIImage imageNamed:@"sj_xz_pre"];
        self.CoverBGView.frame = CGRectMake(51, 0, 55, 74);
    } else if (editType == 1) {
        _selectedImageView.hidden = NO;
        _MoreBtn.hidden = YES;
        _selectedImageView.image = [UIImage imageNamed:@"sj_list_xz"];
        self.CoverBGView.frame = CGRectMake(51, 0, 55, 74);
    } else {
        _selectedImageView.hidden = YES;
        _MoreBtn.hidden = NO;
        self.CoverBGView.frame = CGRectMake(18, 0, 55, 74);
    }
}

- (void)setModel:(BookModel *)model {
    _model = model;
    if (!_model) return;
    
    if (_model._id.integerValue == 0) {
        _RedDianView.hidden = YES;
        _BookBQL.hidden = YES;
        return;
    }
    
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",self.model._id]];
    if (bookRLMObj.bookcaseTop) {
        _ZDImageV.hidden = NO;
    }else{
        _ZDImageV.hidden = YES;
    }
    
    if ([bookRLMObj.booksGrouped intValue]==0 || _IsInGVC==1) {//书
        self.FBImageV.hidden = YES;
        self.SBImageV.hidden = YES;
        self.TBImageV.hidden = YES;
        self.FourBImageV.hidden = YES;
        self.CoverImageV.hidden = NO;
        
        if (bookRLMObj.needupDate) {
            _RedDianView.hidden = NO;
        }else{
            _RedDianView.hidden = YES;
        }
        
        _BookNameL.text = _model.title;
        _BookBQL.text = [NSString stringWithFormat:@"%@", _model.author];
        _BookBQL.hidden = NO;
        _BookUpdateL.hidden = NO;
        [_CoverImageV loadImageWithUrl:_model.cover placeHolder:nil];
    }else{//分组
        self.FBImageV.hidden = NO;
        self.SBImageV.hidden = NO;
        self.TBImageV.hidden = NO;
        self.FourBImageV.hidden = NO;
        self.CoverImageV.hidden = YES;
        
        RLMResults * results = [BookDBRLMObject BookGroupAllBooksWithGroupID:[NSString stringWithFormat:@"%@",bookRLMObj.booksGrouped]];
        BookcaseGroupDBRLMObject *BGDB = [BookcaseGroupDBRLMObject BookcaseGroupMessageWithGroupID:[NSString stringWithFormat:@"%@",bookRLMObj.booksGrouped]];
        _BookNameL.text = [NSString stringWithFormat:@"%@",BGDB.groupName];
        _BookBQL.hidden = NO;
        _BookUpdateL.hidden = YES;
        _BookBQL.text = [NSString stringWithFormat:@"共%lu本",(unsigned long)results.count];
        self.FBImageV.image = nil;
        self.SBImageV.image = nil;
        self.TBImageV.image = nil;
        self.FourBImageV.image = nil;
        
        bool aa = YES;
        for (int i = 0; i<results.count; i++) {
            BookDBRLMObject * BDB = results[i];
            if (i == 0) {
                [_FBImageV loadImageWithUrl:BDB.bookCover placeHolder:nil];
            }
            if (i == 1) {
                [_SBImageV loadImageWithUrl:BDB.bookCover placeHolder:nil];
            }
            if (i == 2) {
                [_TBImageV loadImageWithUrl:BDB.bookCover placeHolder:nil];
            }
            if (i == 3) {
                [_FourBImageV loadImageWithUrl:BDB.bookCover placeHolder:nil];
            }
            if (BDB.needupDate) {
                aa = NO;
            }else{
                aa = YES;
            }
        }
        if (bookRLMObj.needupDate) {
            _RedDianView.hidden = aa;
        }else{
            _RedDianView.hidden = aa;
        }
    }
    
    BookReadRecordDBRLMObject *readRecordModel = [BookReadRecordDBRLMObject bookReadRecordWithBookID:_model._id];
    if (!readRecordModel) {
        self.BookUpdateL.text = NSLocalizedStringForKey(@"bookshelfUnReadTitle", nil);
    } else {
        NSString *JDStr = NSLocalizedStringForKey(@"bookshelfHasReadTitle", nil);
        if (![[NSString stringWithFormat:@"%@",readRecordModel.lastReadChaptersName] isEqualToString:@"(null)"]) {
            self.BookUpdateL.text = [NSString stringWithFormat:@"%@到:%@", JDStr,readRecordModel.lastReadChaptersName];
        }else{
            self.BookUpdateL.text = JDStr;
        }
        
    }
}
@end
