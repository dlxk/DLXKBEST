//
//  BookcaseGroupDBRLMObject.m
//  DLXK
//
//  Created by dlxk on 2022/5/13.
//

#import "BookcaseGroupDBRLMObject.h"
#import "RealmManager.h"
#import "NSDate+ANTransform.h"
@implementation BookcaseGroupDBRLMObject

+ (NSString *)primaryKey {
    return @"groupid";
}

//  添加索引
+ (NSArray *)indexedProperties {
    return @[@"uid",@"groupid"];
}

/**
 添加书架分组
 */
- (void)joinToBookcaseGroup{
    NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
    if (userJsonStr.length > 0) {
        UserModel *model = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
        self.uid = model.uid;
    }else{
        self.uid = @"0";
    }
    
    RealmManager *manager = [[RealmManager alloc] init];
    [manager saveObject:self];
}

/**
 移除书架分组
 */
+ (void)removeBookcaseGroup:(BookcaseGroupDBRLMObject *)recordDBRLMObject{
    RLMResults * results = [BookDBRLMObject BookGroupAllBooksWithGroupID:[NSString stringWithFormat:@"%@",recordDBRLMObject.groupid]];
//    for (int i = 0; i<results.count; i++) {
//        BookDBRLMObject * BDB = results[i];
//        [BDB updateBookMessage:^{
//            BDB.booksGrouped = @"0";
//        }];
//    }
    RealmManager *manager = [[RealmManager alloc] init];
    [manager updateRealm:^{
        [results setValue:@"0" forKeyPath:@"booksGrouped"];
    }];
//    for (int i = 0; i<self.selectedMArray.count; i++) {
//        BookModel *model = self.selectedMArray[i];
//        BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:[NSString stringWithFormat:@"%@",model._id]];
//        [bookRLMObj updateBookMessage:^{
//            bookRLMObj.booksGrouped = [NSString stringWithFormat:@"%@",dic[@"gid"]];
//        }];
//    }
//    RealmManager *manager = [[RealmManager alloc] init];
    [manager deleteObject:recordDBRLMObject];
}

/**
 查询书籍信息
 */
+ (BookcaseGroupDBRLMObject *)BookcaseGroupMessageWithGroupID: (NSString *)groupId{
    NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
    NSString *userid;
    if (userJsonStr.length > 0) {
        UserModel *model = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
        userid = model.uid;
    }else{
        userid = @"0";
    }
    NSString * queryText = [NSString stringWithFormat:@"groupid = '%@' AND uid = '%@'", groupId ,userid];
    return [BookcaseGroupDBRLMObject objectsWhere:queryText].firstObject;
    NSLog(@"查询到的书籍信息为%@",[BookcaseGroupDBRLMObject objectsWhere:queryText].firstObject);
}

/**
 修改书架分组
 */
- (void)updateBookcaseGroup: (RealmTransactionBlock) block{
    RealmManager *manager = [[RealmManager alloc] init];
    [manager updateRealm:block];
    NSLog(@"修改书架分组后%@",self);
}

/**
 * 所有的书架分组，按照 addTime 这个key来降序排列/
 */
+ (RLMResults <BookcaseGroupDBRLMObject *> *)allBookcaseGroup{
    NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
    NSString *userid;
    if (userJsonStr.length > 0) {
        UserModel *model = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
        userid = model.uid;
    }else{
        userid = @"0";
    }
    RLMResults<BookcaseGroupDBRLMObject *> *ReadRecords = [BookcaseGroupDBRLMObject objectsWhere:[NSString stringWithFormat:@"uid = '%@'",userid]];
    return [ReadRecords sortedResultsUsingKeyPath:@"addTime" ascending:false];
}

/**
 清空书架分组
 */
+ (void)removeAllBookcaseGroup{
    
    NSString *userJsonStr = [UserDefaults objectForKey:kUserInfoKey];
    NSString *userid;
    if (userJsonStr.length > 0) {
        UserModel *model = [UserModel mj_objectWithKeyValues:userJsonStr.mj_JSONObject];
        userid = model.uid;
    }else{
        userid = @"0";
    }
    RLMResults<BookcaseGroupDBRLMObject *> *ReadRecords = [BookcaseGroupDBRLMObject objectsWhere:[NSString stringWithFormat:@"uid = '%@'",userid]];

    RealmManager *manager = [[RealmManager alloc] init];
    [manager deleteObjects:ReadRecords];
}

/**
 登录同步书架分组
 */
+ (void)LoggingSynchronousBookcaseGroup{
    
}
@end
