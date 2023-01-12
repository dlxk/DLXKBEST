//
//  FlowReplyModel.h
//  DLXK
//
//  Created by dlxk on 2021/9/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
@class uinfoModel;

@interface FlowReplyModel : NSObject

@property (nonatomic, copy) NSString *addtime;
@property (nonatomic, copy) NSString *content;
@property (nonatomic, copy) NSString *fid;
@property (nonatomic, copy) NSString *isdel;
@property (nonatomic, assign) NSInteger isliked;
@property (nonatomic, copy) NSString *likes;
@property (nonatomic, copy) NSString *rid;
@property (nonatomic, strong) NSArray *rlist;
@property (nonatomic, copy) NSString *uid;
@property (nonatomic, copy) NSDictionary *uinfo;

@end

NS_ASSUME_NONNULL_END
