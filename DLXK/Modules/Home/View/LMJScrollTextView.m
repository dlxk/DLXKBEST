//
//  LMJScrollTextView.m
//  LMJScrollTextView
//
//  Version 1.0.0
//
//  Created by MajorLi on 14-12-4.
//  Copyright (c) 2014年 iOS开发者公会. All rights reserved.
//
//  iOS开发者公会-技术1群 QQ群号：87440292
//  iOS开发者公会-技术2群 QQ群号：232702419
//  iOS开发者公会-议事区  QQ群号：413102158
//

#import "LMJScrollTextView.h"
#import "HomeRollingListModel.h"
#import "UILabel+YBAttributeTextTapAction.h"
#import "UserInformationViewController.h"

@interface LMJScrollTextView ()<UIScrollViewDelegate>

@end

@implementation LMJScrollTextView
{
    UIScrollView * _BGScrollView;
    UILabel * _contentLabel1;
    UILabel * _contentLabel2;
    
    NSTimer * _timer;
    
    NSString * _text;
    NSAttributedString * _attributeString;
    UIFont * _font;
    UIColor * _textColor;
    
    UITapGestureRecognizer * _tapGesture;
    CGFloat _NowW;
    
    CGFloat _textWidth;
    LMJTextScrollMode _currentScrollModel;
    LMJTextScrollMoveDirection _currentMoveDirection;
    
    int _wanderingOffset;
}

- (id)init{
    NSAssert(NO, @"禁止使用init函数进行控件初始化，请使用initWithFrame:textScrollModel:函数进行控件初始化！");
    return nil;
}
- (id)initWithFrame:(CGRect)frame{
    NSAssert(NO, @"禁止使用initWithFrame:函数进行控件初始化，请使用initWithFrame:textScrollModel:函数进行控件初始化！");
    return nil;
}

-(id)initWithFrame:(CGRect)frame textScrollModel:(LMJTextScrollMode)scrollModel direction:(LMJTextScrollMoveDirection)moveDirection{
    self = [super initWithFrame:frame];
    if (self) {
        self.clipsToBounds = YES;
        
        //默认初始化
        _text = @"";
        _textColor = [UIColor blackColor];
        _font = [UIFont systemFontOfSize:self.frame.size.height-4];
        _wanderingOffset = -1;

        //设置滚动模式和方向
        _currentScrollModel   = scrollModel;
        _currentMoveDirection = moveDirection;
    }
    return self;
}



#pragma mark - 开始滚动
-(void)startScrollWithText:(NSString * )text textColor:(UIColor *)color font:(UIFont *)font{
    //清空self上的子视图
    [self.subviews enumerateObjectsUsingBlock:^(__kindof UIView * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [obj removeFromSuperview];
        obj = nil;
    }];
    
    //赋新值
    _text = text;
    _textColor = color;
    _font = font;
    NSMutableAttributedString *ALLATTStr = [[NSMutableAttributedString alloc]initWithString:@""];
    _attributeString = ALLATTStr;
    _textWidth = [text sizeWithAttributes:[NSDictionary dictionaryWithObjectsAndKeys:font, NSFontAttributeName, nil]].width;
    
    //开始滚动
    [self startScroll];
}

/**
 *  更改滚动的字符串
 *
 *  @param GGArr  公告内容数组
 *  @param color 字符串颜色
 *  @param font  字符串字体
 */
-(void)startScrollWithGGArr:(NSArray * )GGArr textColor:(UIColor *)color font:(UIFont *)font{
    
    self.userInteractionEnabled = YES;
    
    //清空self上的子视图
    [self.subviews enumerateObjectsUsingBlock:^(__kindof UIView * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [obj removeFromSuperview];
        obj = nil;
    }];
    
    NSMutableAttributedString *ALLATTStr = [[NSMutableAttributedString alloc]initWithString:@""];
    CGFloat allW = 0;
    NSInteger aa = 0;
    NSMutableArray * Strarr = [[NSMutableArray alloc]init];
    for (int i = 0; i<GGArr.count; i++) {
        HomeRollingModel * model = GGArr[i];
        
        NSString *Availablestring = [NSString stringWithFormat:@"%@ %@《%@》%@ %@X%@    ",model.nick,Localized(@"给", nil),model.bname,Localized(@"送了", nil),model.gift,model.num];

        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:Availablestring];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(0,model.nick.length)];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(model.nick.length+2,model.bname.length+2)];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(Availablestring.length-model.gift.length-model.num.length-1-4,model.gift.length+model.num.length+1)];
        [ALLATTStr appendAttributedString:Availatt];
        
        [Strarr addObject:NSStringFromRange(NSMakeRange(aa,model.nick.length+2))];
        [Strarr addObject:NSStringFromRange(NSMakeRange(aa+model.nick.length+2,model.bname.length+2))];
        aa = aa + Availablestring.length;
        
        allW = allW + [Availablestring sizeWithAttributes:[NSDictionary dictionaryWithObjectsAndKeys:font, NSFontAttributeName, nil]].width;
    }
    
    //赋新值
    _text = @"  ";
    _textColor = color;
    _font = font;
    _attributeString = ALLATTStr;
    _textWidth = allW;
    
    _BGScrollView = [[UIScrollView alloc] init];
    _BGScrollView.frame = CGRectMake(0, 0, self.frame.size.width, self.frame.size.height);
    _BGScrollView.backgroundColor = [UIColor clearColor];
    _BGScrollView.delegate = self;
    //横竖两种滚轮都不显示
    _BGScrollView.showsVerticalScrollIndicator = NO;
    _BGScrollView.showsHorizontalScrollIndicator = NO;
    //不需要回弹（试了一下加不加应该都没什么影响）
    _BGScrollView.bounces = NO;
    [self addSubview:_BGScrollView];
    
    _BGScrollView.contentSize = CGSizeMake(allW * 2, self.frame.size.height);
    _BGScrollView.contentOffset = CGPointMake(0, 0);
    //开始滚动
//    [self startScroll];
    
    allW = 0;
    
    for (int i = 0; i<GGArr.count; i++) {
        HomeRollingModel * model = GGArr[i];
        
        NSString *Availablestring = [NSString stringWithFormat:@"%@ %@《%@》%@ %@X%@    ",model.nick,Localized(@"给", nil),model.bname,Localized(@"送了", nil),model.gift,model.num];

        NSMutableAttributedString *Availatt = [[NSMutableAttributedString alloc]initWithString:Availablestring];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(0,model.nick.length)];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(model.nick.length+2,model.bname.length+2)];
        [Availatt addAttribute:NSForegroundColorAttributeName value:HexStringColor(@"#FF544C") range:NSMakeRange(Availablestring.length-model.gift.length-model.num.length-1-4,model.gift.length+model.num.length+1)];
        [ALLATTStr appendAttributedString:Availatt];
        
        [Strarr addObject:NSStringFromRange(NSMakeRange(aa,model.nick.length+2))];
        [Strarr addObject:NSStringFromRange(NSMakeRange(aa+model.nick.length+2,model.bname.length+2))];
        aa = aa + Availablestring.length;
        
        UILabel * Lab = [[UILabel alloc]initWithFrame:CGRectMake(allW, 0, [Availablestring sizeWithAttributes:[NSDictionary dictionaryWithObjectsAndKeys:font, NSFontAttributeName, nil]].width, self.frame.size.height)];
        Lab.userInteractionEnabled = YES;
        Lab.text            = _text;
        Lab.font            = _font;
        Lab.textColor       = _textColor;
        Lab.attributedText  = Availatt;
        Lab.backgroundColor = [UIColor clearColor];
        [_BGScrollView addSubview:Lab];
        
        [Lab yb_removeAttributeTapActions];
        NSMutableArray * NewArr = [[NSMutableArray alloc]init];
        [NewArr addObject:NSStringFromRange(NSMakeRange(0,model.nick.length+2))];
        [NewArr addObject:NSStringFromRange(NSMakeRange(model.nick.length+2,model.bname.length+2))];
        [Lab yb_addAttributeTapActionWithRanges:NewArr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
            if (index == 0) {
                UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                centerVc.userId = [NSString stringWithFormat:@"%@",model.uid];
                [self.viewController.navigationController pushViewController:centerVc animated:YES];
            }else{
                [self.viewController goToBookDetailsWithID:model.bid WithLastVCName:@"HomeViewController" WithBookType:@""];
            }
        }];
        
        allW = allW + [Availablestring sizeWithAttributes:[NSDictionary dictionaryWithObjectsAndKeys:font, NSFontAttributeName, nil]].width;
    }
    
//    _contentLabel1 = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, allW, self.frame.size.height)];
//    _contentLabel1.text            = _text;
//    _contentLabel1.font            = _font;
//    _contentLabel1.textColor       = _textColor;
//    _contentLabel1.attributedText  = _attributeString;
//    _contentLabel1.backgroundColor = [UIColor clearColor];
//    [_BGScrollView addSubview:_contentLabel1];
    
    _contentLabel2 = [[UILabel alloc] initWithFrame:CGRectMake(allW, 0, allW, self.frame.size.height)];
    _contentLabel2.text            = _text;
    _contentLabel2.font            = _font;
    _contentLabel2.textColor       = _textColor;
    _contentLabel2.attributedText  = _attributeString;
    _contentLabel2.backgroundColor = [UIColor clearColor];
    [_BGScrollView addSubview:_contentLabel2];
    
//    _contentLabel1.userInteractionEnabled = YES;
    _contentLabel2.userInteractionEnabled = YES;
    
//    [_contentLabel1 yb_removeAttributeTapActions];
    [_contentLabel2 yb_removeAttributeTapActions];
    
    
//    [_contentLabel1 yb_addAttributeTapActionWithRanges:Strarr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
//        NSInteger arrind = index/2;
//        NSInteger Yuind = index%2;
//        if (GGArr.count>arrind) {
//            HomeRollingModel * model = GGArr[arrind];
//            if (Yuind == 0) {
//                UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
//                centerVc.userId = [NSString stringWithFormat:@"%@",model.uid];
//                [self.viewController.navigationController pushViewController:centerVc animated:YES];
//            }else{
//                [self.viewController goToBookDetailsWithID:model.bid WithLastVCName:@"HomeViewController"];
//            }
//        }
//    }];
    
    [_contentLabel2 yb_addAttributeTapActionWithRanges:Strarr tapClicked:^(UILabel *label,NSString *string, NSRange range,NSInteger index) {
        NSInteger arrind = index/2;
        NSInteger Yuind = index%2;
        if (GGArr.count>arrind) {
            HomeRollingModel * model = GGArr[arrind];
            if (Yuind == 0) {
                UserInformationViewController *centerVc = [[UserInformationViewController alloc] init];
                centerVc.userId = [NSString stringWithFormat:@"%@",model.uid];
                [self.viewController.navigationController pushViewController:centerVc animated:YES];
            }else{
                [self.viewController goToBookDetailsWithID:model.bid WithLastVCName:@"HomeViewController" WithBookType:@""];
            }
        }
    }];
    
    _NowW = 0;
    [self setNewMoveSpeed:0.03];
}
#pragma mark - 设置速度
-(void)setNewMoveSpeed:(CGFloat)speed{
    CGFloat timeInterval = speed;
    if (speed > 0.1) {
        timeInterval = 0.1;
    }
    if (speed < 0.01) {
        timeInterval = 0.01;
    }
    
    [_timer invalidate];
    _timer = nil;
    _timer = [NSTimer scheduledTimerWithTimeInterval:timeInterval target:self selector:@selector(NewMove) userInfo:nil repeats:YES];
    [[NSRunLoop currentRunLoop] addTimer:_timer forMode:NSRunLoopCommonModes];
}

#pragma mark - 内容移动
-(void)NewMove{
    _NowW = _NowW +1;
    [_BGScrollView setContentOffset:CGPointMake(_NowW, 0) animated:NO];
    if (_NowW > _textWidth) {
        _NowW = 0;
        [_BGScrollView setContentOffset:CGPointMake(0, 0) animated:NO];
    }
//    if (_currentMoveDirection == LMJTextScrollMoveLeft) {
//        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x -1, 0, _textWidth, self.frame.size.height);
//        _contentLabel2.frame = CGRectMake(_contentLabel2.frame.origin.x -1, 0, _textWidth, self.frame.size.height);
//        if (_contentLabel1.frame.origin.x < -_textWidth) {
//            _contentLabel1.frame = CGRectMake(_contentLabel2.frame.origin.x + _textWidth, 0, _textWidth, self.frame.size.height);
//        }
//        if (_contentLabel2.frame.origin.x < -_textWidth) {
//            _contentLabel2.frame = CGRectMake(_contentLabel1.frame.origin.x + _textWidth, 0, _textWidth, self.frame.size.height);
//        }
//    }else{
//        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x +1, 0, _textWidth, self.frame.size.height);
//        _contentLabel2.frame = CGRectMake(_contentLabel2.frame.origin.x +1, 0, _textWidth, self.frame.size.height);
//        if (_contentLabel1.frame.origin.x > self.frame.size.width) {
//            _contentLabel1.frame = CGRectMake(_contentLabel2.frame.origin.x - _textWidth, 0, _textWidth, self.frame.size.height);
//        }
//        if (_contentLabel2.frame.origin.x > self.frame.size.width) {
//            _contentLabel2.frame = CGRectMake(_contentLabel1.frame.origin.x - _textWidth, 0, _textWidth, self.frame.size.height);
//        }
//    }
}

#pragma mark - 创建滚动视图
-(void)startScroll{
    
    if (_text.length == 0) {//如果字符串长度为0，直接返回
        return;
    }
    
    
    //初始化滚动字符串label
    switch (_currentScrollModel) {
        
        case LMJTextScrollContinuous:
        {
            if (_currentMoveDirection == LMJTextScrollMoveLeft) {
                [self creatLabel1WithFrame1:CGRectMake(0, 0, _textWidth, self.frame.size.height) andLabel2WithFrame2:CGRectMake(_textWidth, 0, _textWidth, self.frame.size.height)];
            }else{
                [self creatLabel1WithFrame1:CGRectMake(self.frame.size.width -_textWidth, 0, _textWidth, self.frame.size.height) andLabel2WithFrame2:CGRectMake(self.frame.size.width -_textWidth -_textWidth, 0, _textWidth, self.frame.size.height)];
            }
 
        }break;
            
        case LMJTextScrollIntermittent:
        {
            if (_currentMoveDirection == LMJTextScrollMoveLeft) {
                [self creatLabel1WithFrame:CGRectMake(0, 0, _textWidth, self.frame.size.height)];
            }else{
                [self creatLabel1WithFrame:CGRectMake(self.frame.size.width -_textWidth, 0, _textWidth, self.frame.size.height)];
            }
        }break;
            
        case LMJTextScrollFromOutside:
        {
            if (_currentMoveDirection == LMJTextScrollMoveLeft) {
                [self creatLabel1WithFrame:CGRectMake(self.frame.size.width, 0, _textWidth, self.frame.size.height)];
            }else{
                [self creatLabel1WithFrame:CGRectMake(_textWidth, 0, _textWidth, self.frame.size.height)];
            }
        }break;
            
        case LMJTextScrollWandering:
        {
            [self creatLabel1WithFrame:CGRectMake(0, 0, _textWidth, self.frame.size.height)];
        }break;
            
        default:
            break;
    }

    
    //设置速度，开始滚动（默认为0.03）
    [self setMoveSpeed:0.03];
}

#pragma mark - 创建label
-(void)creatLabel1WithFrame:(CGRect)frame{
    _contentLabel1 = [[UILabel alloc] initWithFrame:frame];
    _contentLabel1.text            = _text;
    _contentLabel1.font            = _font;
    _contentLabel1.textColor       = _textColor;
    _contentLabel1.attributedText  = _attributeString;
    _contentLabel1.backgroundColor = [UIColor clearColor];
    [self addSubview:_contentLabel1];
}
-(void)creatLabel1WithFrame1:(CGRect)frame1 andLabel2WithFrame2:(CGRect)frame2{
    
    [self creatLabel1WithFrame:frame1];
    
    _contentLabel2 = [[UILabel alloc] initWithFrame:frame2];
    _contentLabel2.text            = _text;
    _contentLabel2.font            = _font;
    _contentLabel2.textColor       = _textColor;
    _contentLabel2.attributedText  = _attributeString;
    _contentLabel2.backgroundColor = [UIColor clearColor];
    [self addSubview:_contentLabel2];
}

#pragma mark - 设置速度
-(void)setMoveSpeed:(CGFloat)speed{
    CGFloat timeInterval = speed;
    if (speed > 0.1) {
        timeInterval = 0.1;
    }
    if (speed < 0.01) {
        timeInterval = 0.01;
    }
    
    [_timer invalidate];
    _timer = nil;
    _timer = [NSTimer scheduledTimerWithTimeInterval:timeInterval target:self selector:@selector(contentMove) userInfo:nil repeats:YES];
    [[NSRunLoop currentRunLoop] addTimer:_timer forMode:NSRunLoopCommonModes];
}

#pragma mark - 内容移动
- (void)contentMove {
    
    switch (_currentScrollModel) {
            
        case LMJTextScrollContinuous:
        {
            [self moveContinuous];
        }
            break;
        case LMJTextScrollIntermittent:
        {
            [self moveIntermittent];
        }
            break;
        case LMJTextScrollFromOutside:
        {
            [self moveFromOutside];
        }
            break;
        case LMJTextScrollWandering:
        {
            [self moveWandering];
        }
            break;
        default:
            break;
    }
}
//连续滚动
-(void)moveContinuous{
    if (_currentMoveDirection == LMJTextScrollMoveLeft) {
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x -1, 0, _textWidth, self.frame.size.height);
        _contentLabel2.frame = CGRectMake(_contentLabel2.frame.origin.x -1, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x < -_textWidth) {
            _contentLabel1.frame = CGRectMake(_contentLabel2.frame.origin.x + _textWidth, 0, _textWidth, self.frame.size.height);
        }
        if (_contentLabel2.frame.origin.x < -_textWidth) {
            _contentLabel2.frame = CGRectMake(_contentLabel1.frame.origin.x + _textWidth, 0, _textWidth, self.frame.size.height);
        }
    }else{
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x +1, 0, _textWidth, self.frame.size.height);
        _contentLabel2.frame = CGRectMake(_contentLabel2.frame.origin.x +1, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x > self.frame.size.width) {
            _contentLabel1.frame = CGRectMake(_contentLabel2.frame.origin.x - _textWidth, 0, _textWidth, self.frame.size.height);
        }
        if (_contentLabel2.frame.origin.x > self.frame.size.width) {
            _contentLabel2.frame = CGRectMake(_contentLabel1.frame.origin.x - _textWidth, 0, _textWidth, self.frame.size.height);
        }
    }
}
//间断滚动
-(void)moveIntermittent{
    if (_currentMoveDirection == LMJTextScrollMoveLeft) {
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x -1, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x < -_textWidth) {
            _contentLabel1.frame = CGRectMake(0, 0, _textWidth, self.frame.size.height);
        }
    }else{
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x +1, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x > self.frame.size.width) {
            _contentLabel1.frame = CGRectMake(self.frame.size.width -_textWidth, 0, _textWidth, self.frame.size.height);
        }
    }
}
//控件外开始滚动
-(void)moveFromOutside{
    if (_currentMoveDirection == LMJTextScrollMoveLeft) {
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x -1, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x < -_textWidth) {
            _contentLabel1.frame = CGRectMake(self.frame.size.width, 0, _textWidth, self.frame.size.height);
        }
    }else{
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x +1, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x > self.frame.size.width) {
            _contentLabel1.frame = CGRectMake(-_textWidth, 0, _textWidth, self.frame.size.height);
        }
    }
}
//往返滚动
-(void)moveWandering{
    CGFloat selfWidth = self.frame.size.width;
    if (_textWidth > selfWidth) {
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x + _wanderingOffset, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x < -(_textWidth -selfWidth)) {
            _wanderingOffset = 1;
        }
        if (_contentLabel1.frame.origin.x > 0) {
            _wanderingOffset = -1;
        }
    }else if (_textWidth < selfWidth){
        _contentLabel1.frame = CGRectMake(_contentLabel1.frame.origin.x + _wanderingOffset, 0, _textWidth, self.frame.size.height);
        if (_contentLabel1.frame.origin.x < 0) {
            _wanderingOffset = 1;
        }
        if (_contentLabel1.frame.origin.x > selfWidth - _textWidth) {
            _wanderingOffset = -1;
        }
    }
}

- (void)dealloc{
    [_timer invalidate];
    _timer = nil;
}

@end
