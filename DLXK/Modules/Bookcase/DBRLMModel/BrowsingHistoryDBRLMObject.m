//
//  BrowsingHistoryDBRLMObject.m
//  DLXK
//
//  Created by dlxk on 2022/5/13.
//

#import "BrowsingHistoryDBRLMObject.h"
#import "RealmManager.h"
@implementation BrowsingHistoryDBRLMObject

+ (NSString *)primaryKey {
    return @"_id";
}

//  添加索引
+ (NSArray *)indexedProperties {
    return @[@"bookid"];
}

/**
 添加浏览历史
 */
- (void)joinToBrowsingHistory{
    RLMResults * students = [BrowsingHistoryDBRLMObject allObjects];
    RLMResults * soreStudents = [students sortedResultsUsingKeyPath:@"_id" ascending:false];
    if (soreStudents.count == 0) {
        self._id = 1;
    }else{
        BrowsingHistoryDBRLMObject * MaxObj = soreStudents.firstObject;
        self._id = MaxObj._id+1;
    }
    RealmManager *manager = [[RealmManager alloc] init];
    [manager saveObject:self];
}

/**
 移除浏览历史
 */
+ (void)removeBrowsingHistory:(BrowsingHistoryDBRLMObject *)recordDBRLMObject{
    
    RealmManager *manager = [[RealmManager alloc] init];
    [manager deleteObject:recordDBRLMObject];
}

/**
 修改浏览历史
 */
- (void)updateBrowsingHistory: (RealmTransactionBlock) block{
    RealmManager *manager = [[RealmManager alloc] init];
    [manager updateRealm:block];
    NSLog(@"修改浏览历史后%@",self);
}

/**
 查询书籍信息
 */
+ (BrowsingHistoryDBRLMObject *)BookcaseHistoryMessageWithHistoryID: (NSString *)historyId{
    NSString * queryText = [NSString stringWithFormat:@"bookid = '%@'", historyId];
    return [BrowsingHistoryDBRLMObject objectsWhere:queryText].firstObject;
    NSLog(@"查询到的书籍信息为%@",[BrowsingHistoryDBRLMObject objectsWhere:queryText].firstObject);
}

/**
 * 所有的浏览历史，按照 endTime 这个key来降序排列
 */
+ (RLMResults <BrowsingHistoryDBRLMObject *> *)allBrowsingHistory{
    RLMResults<BrowsingHistoryDBRLMObject *> *ReadRecords = [BrowsingHistoryDBRLMObject allObjects];
    return [ReadRecords sortedResultsUsingKeyPath:@"endTime" ascending:false];
}

@end
