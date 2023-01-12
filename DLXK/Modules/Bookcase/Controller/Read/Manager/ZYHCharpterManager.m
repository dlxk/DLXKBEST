//
//  ZYHCharpterManager.m
//  DLXK
//
//  Created by dlxk on 2021/6/11.
//

#import "ZYHCharpterManager.h"

@implementation ZYHCharpterManager
//根据bookid返回这本书的第一章
+(void)getCharpterWithBookId:(NSString *)bookId complete:(void(^)(BOOL success,BookChapterDetailsModel *model))complete
{
    RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:[NSString stringWithFormat:@"%ld",(long)bookId]];
    if (results.count == 0) {
        
    }else{
        BookChapterDBRLMObject * FirstChapterDBRLMObj = results.firstObject;
        [self getCharpterWithBookId:bookId charpterId:FirstChapterDBRLMObj.chaptersid complete:complete];
    }
}

//理论上 进入这方法的id都是有章节数据库的
+(void)getCharpterWithBookId:(NSString *)bookId charpterId:(NSString *)charpterId complete:(void(^)(BOOL success,BookChapterDetailsModel *model))complete
{
    BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterId];
    
    if (ChapterDBModel != nil) {
        if ([ChapterDBModel.isUnlock isEqualToString:@"1"]) {
            //文件地址
            NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
            NSFileManager *fileManager = [NSFileManager defaultManager];
            
            //bookid chapterid time时间戳
            NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterId,(long)ChapterDBModel.upTimestamp]];
            NSLog(@"filePath: %@",filePath);
            NSString *dirPath = [filePath stringByDeletingLastPathComponent];
            BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
            //判断文件夹是否存在
            if (isDirExist) {
//                NSLog(@"文件夹存在");
            }else{
                NSLog(@"文件夹不存在");
                NSError *createrror;
                BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&createrror];
                if (createrror) {
                    NSLog(@"creat File Failed:%@",[createrror localizedDescription]);
                }
                if (iscreatSuccess) {
                    NSLog(@"创建目录成功");
                }else{
                    NSLog(@"创建目录失败");
                }
            }
            BOOL isExist = [fileManager fileExistsAtPath:filePath];

            //判断文件是否存在
            if (isExist) {
                //读取文件内容
                NSString *content = [NSString stringWithContentsOfFile:filePath encoding:NSUTF8StringEncoding error:nil];
    //            NSLog(@"read success: %@",content);
                if (content.length>0) {
                    BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
                    [model configWithBookChapterDBRLMObj:ChapterDBModel];
                    NSDictionary * BoDic = [NSString JSONStringToDictionary:content];
                    NSArray *BoArr = BoDic[@"body"];
                    NSString *BoSay = [NSString stringWithFormat:@"%@",BoDic[@"say"]];
                    model.say = BoSay;
//                    NSArray *BoArr = [NSString JSONStringToArray:content];
                    model.body = BoArr;
                    if (complete) {
                        complete(YES,model);
                    }
                }else{
                    BOOL isremoveSuccess = [fileManager removeItemAtPath:filePath error:nil];
                    if (isremoveSuccess) {
                        NSLog(@"delete success");
                    }else{
                        NSLog(@"delete fail");
                    }
                    //不存在章节信息 进行网络请求
                    [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",bookId], @"cid":[NSString stringWithFormat:@"%@",charpterId]} success:^(id  _Nonnull json) {
                        BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
                        if (Remodel.success) {
                            NSArray *BoArr = Remodel.body;
                            if (BoArr.count>0) {
                                NSDictionary * Dic = json;
                                NSString *content = [NSString dictionaryToJSONString:Dic];

                                BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                                if (iscreateSuccess) {
                                    NSLog(@"create success");
                                }else{
                                    NSLog(@"create fail");
                                }
                                BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                if (isSuccess) {
                                    NSLog(@"write success");
                                } else {
                                    NSLog(@"write fail");
                                }
                                if (complete) {
                                    complete(YES,Remodel);
                                }
                            }else{
                                if (complete) {
                                    complete(NO,nil);
                                }
                            }
                        }else{
                            if (complete) {
                                complete(NO,nil);
                            }
                        }
                    } failure:^(NSError * _Nonnull error) {
                        if (complete) {
                            complete(NO,nil);
                        }
                    }];
                }
            }else{
                if ([ChapterDBModel.type isEqualToString:@"1"]) {
                    BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
                    [model configWithBookChapterDBRLMObj:ChapterDBModel];
                    NSArray *BoArr = @[@{@"content":@"",@"id":@"1"}];
                    model.say = @"";
                    model.body = BoArr;
                    if (complete) {
                        complete(YES,model);
                    }
                    return;
                }
                //不存在章节信息 进行网络请求
                [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",bookId], @"cid":[NSString stringWithFormat:@"%@",charpterId]} success:^(id  _Nonnull json) {
                    BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
                    if (Remodel.success) {
                        NSArray *BoArr = Remodel.body;
                        if (BoArr.count>0) {
                            NSDictionary * Dic = json;
                            NSString *content = [NSString dictionaryToJSONString:Dic];
                            BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                            if (iscreateSuccess) {
                                NSLog(@"create success");
                            }else{
                                NSLog(@"create fail");
                            }
                            BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                            if (isSuccess) {
                                NSLog(@"write success");
                            } else {
                                NSLog(@"write fail");
                            }
                            if (complete) {
                                complete(YES,Remodel);
                            }
                        }else{
                            if (complete) {
                                complete(NO,nil);
                            }
                        }
                    }else{
                        if (complete) {
                            complete(NO,nil);
                        }
                    }
                } failure:^(NSError * _Nonnull error) {
                    if (complete) {
                        complete(NO,nil);
                    }
                }];
            }
        }else{
            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
            [model configWithBookChapterDBRLMObj:ChapterDBModel];
            NSArray *BoArr = @[@{@"content":@"接下来还有更多精彩情节，订阅后即可阅读哦～",@"id":@"1"}];
            model.say = @"";
            model.body = BoArr;
            if (complete) {
                complete(YES,model);
            }
            //未解锁章节 进行网络请求
//            [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",bookId], @"cid":[NSString stringWithFormat:@"%@",charpterId]} success:^(id  _Nonnull json) {
//                BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
//                if (Remodel.success) {
//                    BookChapterDBRLMObject *NewCDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterId];
//                    [NewCDBModel updateChapterMessage:^{
//                        NewCDBModel.isUnlock = Remodel.isvip?@"0":@"1";
//                        NewCDBModel.price = [Remodel.price intValue];
//                    }];
//
//                    if (complete) {
//                        complete(YES,Remodel);
//                    }
//                    if ([NewCDBModel.isUnlock isEqualToString:@"1"]) {
//                        //文件地址
//                        NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
//                        NSFileManager *fileManager = [NSFileManager defaultManager];
//                        //bookid chapterid time时间戳
//                        NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterId,(long)NewCDBModel.upTimestamp]];
//                        NSString *dirPath = [filePath stringByDeletingLastPathComponent];
//                        BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
//                        //判断文件夹是否存在
//                        if (isDirExist) {
////                            NSLog(@"文件夹存在");
//                        }else{
//                            NSLog(@"文件夹不存在");
//                            NSError *createrror;
//                            BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&createrror];
//                            if (createrror) {
//                                NSLog(@"creat File Failed:%@",[createrror localizedDescription]);
//                            }
//                            if (iscreatSuccess) {
//                                NSLog(@"创建目录成功");
//                            }else{
//                                NSLog(@"创建目录失败");
//                            }
//                        }
//                        BOOL isExist = [fileManager fileExistsAtPath:filePath];
//                        //判断文件是否存在
//                        if (isExist) {
//                            BOOL isremoveSuccess = [fileManager removeItemAtPath:filePath error:nil];
//                            if (isremoveSuccess) {
//                                NSLog(@"delete success");
//                            }else{
//                                NSLog(@"delete fail");
//                            }
//                            BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
//                            if (iscreateSuccess) {
//                                NSLog(@"create success");
//                            }else{
//                                NSLog(@"create fail");
//                            }
////                            NSArray *BoArr = Remodel.body;
////                            NSString *content = [NSString arrayToJSONString:BoArr];
//                            NSDictionary * Dic = json;
//                            NSString *content = [NSString dictionaryToJSONString:Dic];
//                            BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
//                            if (isSuccess) {
//                                NSLog(@"write success");
//                            } else {
//                                NSLog(@"write fail");
//                            }
//
//                        }else{
////                            NSArray *BoArr = Remodel.body;
////                            NSString *content = [NSString arrayToJSONString:BoArr];
//                            NSDictionary * Dic = json;
//                            NSString *content = [NSString dictionaryToJSONString:Dic];
//                            BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
//                            if (iscreateSuccess) {
//                                NSLog(@"create success");
//                            }else{
//                                NSLog(@"create fail");
//                            }
//                            BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
//                            if (isSuccess) {
//                                NSLog(@"write success");
//                            } else {
//                                NSLog(@"write fail");
//                            }
//                        }
//                    }
//                }else{
//
//                }
//            } failure:^(NSError * _Nonnull error) {
//
//            }];
        }
    }else{
        //不存在章节信息 进行网络请求
        [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",bookId], @"cid":[NSString stringWithFormat:@"%@",charpterId]} success:^(id  _Nonnull json) {
            BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
            if (Remodel.success) {

                
                BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                
                bookRLMModel.chaptersid = Remodel.chapterid;
                bookRLMModel.bookid = bookId;
                bookRLMModel.chaptersName = Remodel.title;
                bookRLMModel.chaptersSize = [Remodel.size intValue];
                bookRLMModel.isUnlock = Remodel.isvip?@"0":@"1";
                bookRLMModel.orderId = [Remodel.ordernum intValue];
                bookRLMModel.upDateTime = Remodel.uptime;
                bookRLMModel.price = [Remodel.price intValue];
                bookRLMModel.upTimestamp = Remodel.timestamp;
                bookRLMModel.type = Remodel.type;
                [bookRLMModel joinChapterMessage];
                
                if ([bookRLMModel.isUnlock isEqualToString:@"1"]) {
                    //文件地址
                    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
                    NSFileManager *fileManager = [NSFileManager defaultManager];
                    
                    //bookid chapterid time时间戳
                    NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterId,(long)ChapterDBModel.upTimestamp]];
                    NSString *dirPath = [filePath stringByDeletingLastPathComponent];
                    BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                    //判断文件夹是否存在
                    if (isDirExist) {
//                        NSLog(@"文件夹存在");
                    }else{
                        NSLog(@"文件夹不存在");
                        NSError *createrror;
                        BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&createrror];
                        if (createrror) {
                            NSLog(@"creat File Failed:%@",[createrror localizedDescription]);
                        }
                        if (iscreatSuccess) {
                            NSLog(@"创建目录成功");
                        }else{
                            NSLog(@"创建目录失败");
                        }
                    }
                    BOOL isExist = [fileManager fileExistsAtPath:filePath];
                    //判断文件是否存在
                    if (isExist) {
                        BOOL isremoveSuccess = [fileManager removeItemAtPath:filePath error:nil];
                        if (isremoveSuccess) {
                            NSLog(@"delete success");
                        }else{
                            NSLog(@"delete fail");
                        }
                        BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                        if (iscreateSuccess) {
                            NSLog(@"create success");
                        }else{
                            NSLog(@"create fail");
                        }
//                        NSArray *BoArr = Remodel.body;
//                        NSString *content = [NSString arrayToJSONString:BoArr];
                        NSDictionary * Dic = json;
                        NSString *content = [NSString dictionaryToJSONString:Dic];
                        BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                        if (isSuccess) {
                            NSLog(@"write success");
                        } else {
                            NSLog(@"write fail");
                        }
                        if (complete) {
                            complete(YES,Remodel);
                        }
                    }else{
//                        NSArray *BoArr = Remodel.body;
//                        NSString *content = [NSString arrayToJSONString:BoArr];
                        NSDictionary * Dic = json;
                        NSString *content = [NSString dictionaryToJSONString:Dic];
                        BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                        if (iscreateSuccess) {
                            NSLog(@"create success");
                        }else{
                            NSLog(@"create fail");
                        }
                        BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                        if (isSuccess) {
                            NSLog(@"write success");
                        } else {
                            NSLog(@"write fail");
                        }
                        if (complete) {
                            complete(YES,Remodel);
                        }
                    }
                }else{
                    if (complete) {
                        complete(YES,Remodel);
                    }
                }
            }else{
                if (complete) {
                    complete(NO,nil);
                }
            }
        } failure:^(NSError * _Nonnull error) {
            if (complete) {
                complete(NO,nil);
            }
        }];
    }
}

- (void)UPDateChapterListWithBookId:(NSString *)bookId complete:(void(^)(BOOL success,BookChapterDetailsModel *model))complete{
    BookDBRLMObject *bookRLMObj = [BookDBRLMObject bookMessageWithBookID:bookId];
    if (bookRLMObj.needupDate) {

        [HttpTools getBookChaptersListWithParams:@{@"id":[NSString stringWithFormat:@"%@",bookId]} success:^(id  _Nonnull json) {

            BookChapterListModel *model = json;
            if (model.success) {
                if (model.chapters != nil) {
                    [BookChapterDBRLMObject removeAllChapterWithBookID:[NSString stringWithFormat:@"%@",bookId]];
                    
                    for (BookChapterDetailsModel *chapterDetailsModel in model.chapters) {
                        BookChapterDBRLMObject *bookRLMModel = [[BookChapterDBRLMObject alloc] init];
                        
                        bookRLMModel.chaptersid = chapterDetailsModel.chapterid;
                        bookRLMModel.bookid = bookId;
                        bookRLMModel.author = bookRLMObj.author;
                        bookRLMModel.chaptersName = chapterDetailsModel.title;
                        bookRLMModel.chaptersSize = [chapterDetailsModel.size intValue];
                        bookRLMModel.isUnlock = chapterDetailsModel.isvip?@"0":@"1";
                        bookRLMModel.orderId = [chapterDetailsModel.ordernum intValue];
                        bookRLMModel.upDateTime = chapterDetailsModel.uptime;
                        bookRLMModel.price = [chapterDetailsModel.price intValue];
                        bookRLMModel.upTimestamp = chapterDetailsModel.timestamp;
                        bookRLMModel.type = chapterDetailsModel.type;
                        [bookRLMModel joinChapterMessage];
                    }
                }
                
            } else {

                if (complete) {
                    complete(NO,nil);
                }
            }
        } failure:^(NSError * _Nonnull error) {

            if (complete) {
                complete(NO,nil);
            }
        }];
    }else{
        RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:bookId];
        if (results.count == 0) {
            return;
        }
        NSMutableArray * MutArr = [[NSMutableArray alloc]init];
        for (BookChapterDBRLMObject *bookChapterRLMObj in results) {
            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
            [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
            [MutArr addObject:model];
        }
    }
}



+(void)slientDownWithBookId:(NSString *)bookId charpterIds:(NSArray *)charpters
{
//    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        //判断章节是否存在，如果存在不下载
//        NSMutableArray *downloads = [NSMutableArray array];
        for (NSString *charpterid in charpters) {
            BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterid];
            if ([ChapterDBModel.isUnlock isEqualToString:@"0"]) {
                return;
            }
            //文件地址
            NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
            NSFileManager *fileManager = [NSFileManager defaultManager];
            //bookid chapterid time时间戳
            NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterid,(long)ChapterDBModel.upTimestamp]];
            NSString *dirPath = [filePath stringByDeletingLastPathComponent];
            BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
            //判断文件夹是否存在
            if (isDirExist) {
//                NSLog(@"文件夹存在");
            }else{
                NSLog(@"文件夹不存在");
                NSError *createrror;
                BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&createrror];
                if (createrror) {
                    NSLog(@"creat File Failed:%@",[createrror localizedDescription]);
                }
                if (iscreatSuccess) {
                    NSLog(@"创建目录成功");
                }else{
                    NSLog(@"创建目录失败");
                }
            }
            BOOL isExist = [fileManager fileExistsAtPath:filePath];
            //判断文件是否存在
            if (isExist) {

            }else{
                //文件不存在章节信息 进行网络请求
                [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",bookId], @"cid":[NSString stringWithFormat:@"%@",charpterid]} success:^(id  _Nonnull json) {
                    BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
                    if (Remodel.success) {
                        BookChapterDBRLMObject *ChapterAAModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterid];
                        [ChapterAAModel updateChapterMessage:^{
                            ChapterAAModel.isUnlock = Remodel.isvip?@"0":@"1";
                            ChapterAAModel.price = [Remodel.price intValue];
                        }];
                        
                        if ([ChapterAAModel.isUnlock isEqualToString:@"1"]) {
                            //文件地址
                            NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
                            NSFileManager *fileManager = [NSFileManager defaultManager];
                            //bookid chapterid time时间戳
                            NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterid,(long)ChapterAAModel.upTimestamp]];
                            NSString *dirPath = [filePath stringByDeletingLastPathComponent];
                            BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                            //判断文件夹是否存在
                            if (isDirExist) {
//                                NSLog(@"文件夹存在dirPath:%@",dirPath);
                            }else{
                                NSLog(@"文件夹不存在");
                                NSError *createrror;
                                BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&createrror];
                                if (createrror) {
                                    NSLog(@"creat File Failed:%@",[createrror localizedDescription]);
                                }
                                if (iscreatSuccess) {
                                    NSLog(@"创建目录成功");
                                }else{
                                    NSLog(@"创建目录失败");
                                }
                            }
                            BOOL isExist = [fileManager fileExistsAtPath:filePath];
                            //判断文件是否存在
                            if (isExist) {
                                BOOL isremoveSuccess = [fileManager removeItemAtPath:filePath error:nil];
                                if (isremoveSuccess) {
                                    NSLog(@"delete success");
                                }else{
                                    NSLog(@"delete fail");
                                }
                                BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                                if (iscreateSuccess) {
                                    NSLog(@"create success");
                                }else{
                                    NSLog(@"create fail");
                                }
//                                NSArray *BoArr = Remodel.body;
//                                NSString *content = [NSString arrayToJSONString:BoArr];
                                NSDictionary * Dic = json;
                                NSString *content = [NSString dictionaryToJSONString:Dic];
                                BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                if (isSuccess) {
                                    NSLog(@"write success");
                                } else {
                                    NSLog(@"write fail");
                                }

                            }else{
//                                NSArray *BoArr = Remodel.body;
//                                NSString *content = [NSString arrayToJSONString:BoArr];
                                NSDictionary * Dic = json;
                                NSString *content = [NSString dictionaryToJSONString:Dic];
                                BOOL iscreateSuccess = [fileManager createFileAtPath:filePath contents:nil attributes:nil];
                                if (iscreateSuccess) {
                                    NSLog(@"create success");
                                }else{
                                    NSLog(@"create fail");
                                }
                                BOOL isSuccess = [content writeToFile:filePath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                if (isSuccess) {
                                    NSLog(@"write success");
                                } else {
                                    NSLog(@"write fail");
                                }
                            }
                        }
                    }else{

                    }
                } failure:^(NSError * _Nonnull error) {

                }];
            }
        }
//    });
}

+(void)getAllNoConetntCharpterWithBookId:(NSString *)bookId complete:(void(^)(NSArray <BookChapterDetailsModel *>*charpters))complete
{
    RLMResults *results = [BookChapterDBRLMObject allBookChaptersWithBookID:bookId];
    if (results.count == 0) {
        
    }else{
        NSMutableArray * MutArr = [[NSMutableArray alloc]init];
        for (BookChapterDBRLMObject *bookChapterRLMObj in results) {
            BookChapterDetailsModel *model = [[BookChapterDetailsModel alloc] init];
            [model configWithBookChapterDBRLMObj:bookChapterRLMObj];
            [MutArr addObject:model];
        }
        if (complete) {
            complete(MutArr);
        }
    }
}

#pragma mark - filepath

+ (ZYHCharpterManager *)sharedInstance {
    static ZYHCharpterManager *_gcdTimerManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _gcdTimerManager = [[self alloc] init];
    });
    return _gcdTimerManager;
}

- (BOOL)ifHasHistory{
    NSMutableArray * DicArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppPLDYDownloadArr]]];
    if (DicArr.count>0) {
        return YES;
    }else{
        return NO;
    }
}

/** 根据id判断文件是否下载完成 */
- (BOOL)checkDownloadWithBookId:(NSString *)bookId charpterId:(NSString *)charpterId{
    BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterId];
    //文件地址
    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
    NSFileManager *fileManager = [NSFileManager defaultManager];
    //bookid chapterid time时间戳
    NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterId,(long)ChapterDBModel.upTimestamp]];
    NSString *dirPath = [filePath stringByDeletingLastPathComponent];//获取文件路径（不带文件）
    BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
    //判断文件夹 文件路径（不带文件）是否存在
    if (isDirExist) {

    }else{
        NSError *createrror;
        BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:&createrror];
        if (createrror) {
            NSLog(@"creat File Failed:%@",[createrror localizedDescription]);
        }
        if (iscreatSuccess) {
            NSLog(@"创建目录成功");
        }else{
            NSLog(@"创建目录失败");
        }
    }
    BOOL isExist = [fileManager fileExistsAtPath:filePath];
    //判断文件是否存在
    if (isExist) {
        return YES;
    }else{
        return NO;
    }
}

// 遍历文件（全部）
- (NSMutableArray *)downloadFileList{
    if ([self ifHasHistory]) {
        NSMutableArray * DicArr = [[NSMutableArray alloc]initWithArray:[NSKeyedUnarchiver unarchiveObjectWithData:[[NSUserDefaults standardUserDefaults] objectForKey:kAppPLDYDownloadArr]]];
        return DicArr;
    }
    return nil;
}

// 遍历文件（已下载）
- (NSMutableArray *)downloadedFileList{
    if ([self ifHasHistory]) {
        NSMutableArray *downloadArr = [self downloadFileList];
        __block NSMutableArray *downloadedArr = [NSMutableArray new];
        
        for (int i = 0; i<downloadArr.count; i++) {
            NSDictionary * Dic = downloadArr[i];
            if ([self checkDownloadWithBookId:[NSString stringWithFormat:@"%@",Dic[@"BookID"]] charpterId:[NSString stringWithFormat:@"%@",Dic[@"CharpterID"]]]) {
                [downloadedArr addObject:Dic];
            }
        }
        return downloadedArr;
    }
    return nil;
}

// 遍历文件（未下载）
- (NSMutableArray *)NodownFileList{
    if ([self ifHasHistory]) {
        NSMutableArray *downloadArr = [self downloadFileList];
        __block NSMutableArray *downloadedArr = [NSMutableArray new];
        
        for (int i = 0; i<downloadArr.count; i++) {
            NSDictionary * Dic = downloadArr[i];
            if (![self checkDownloadWithBookId:[NSString stringWithFormat:@"%@",Dic[@"BookID"]] charpterId:[NSString stringWithFormat:@"%@",Dic[@"CharpterID"]]]) {
                [downloadedArr addObject:Dic];
            }
        }
        return downloadedArr;
    }
    return nil;
}

// 添加下载
- (void)addDownloadWithBookId:(NSString *)bookId charpterIds:(NSArray *)charpters{
    // 创建下载文件的临时保存路径
    [self createDirWithPath:ZYHCharpterDownloadCachePath];
    
    NSMutableArray *downloadedArr = [[NSMutableArray alloc]init];
    for (NSString *charpterid in charpters) {
        NSDictionary * Dic = @{@"BookID":bookId,
                               @"CharpterID":charpterid,
                               @"DownloadState":charpterid
        };
        [downloadedArr addObject:Dic];
    }
    NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:downloadedArr];
    [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppPLDYDownloadArr];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self StartDownloadList];
}

- (BOOL)ifPathExist:(NSString *)path {//判断文件夹是否存在
    return [[NSFileManager defaultManager] fileExistsAtPath:path];
}
// 创建文件的路径
- (BOOL)createDirWithPath:(NSString *)path {
    if (![self ifPathExist:path]) {
        return [[NSFileManager defaultManager] createDirectoryAtPath:path withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return YES;
}
//创建文件
- (BOOL)createFilePathWithPath:(NSString *)path {
    if (![self createDirWithPath:path]) {
        return [[NSFileManager defaultManager] createFileAtPath:path contents:nil attributes:nil];
    }
    return YES;
}

-(void)copyObject:(NSString*)path toPath:(NSString*) path1 {
    /**
     文件夹的拷贝
     @parm  path  要复制的文件夹路径
     @parm  path1  目的文件夹路径
     @parm  error    错误信息
     */
    NSError * error;
    BOOL isFolder = [[NSFileManager defaultManager] copyItemAtPath:path toPath:path1 error:&error];
    if (!isFolder) {
        NSLog(@"文件夹复制失败-%@",error);
        return;
    }
    NSLog(@"复制成功");
}

// 开启下载（开启所有未下载文件）
- (void)StartDownloadList{
    NSMutableArray *downloadArr = [self downloadFileList];
    
    dispatch_semaphore_t sema = dispatch_semaphore_create(3);
//    创建一个并行队列
    dispatch_queue_t queque = dispatch_queue_create("GoyakodCreated", DISPATCH_QUEUE_CONCURRENT);

    dispatch_async(queque, ^{
        for (int i = 0; i<downloadArr.count; i++) {

            NSDictionary * Dic = downloadArr[i];
            if ([self checkDownloadWithBookId:[NSString stringWithFormat:@"%@",Dic[@"BookID"]] charpterId:[NSString stringWithFormat:@"%@",Dic[@"CharpterID"]]]) {
                if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                    [self.delegate ZYHCharpterDownloadManagerStateChanged];
                }
                dispatch_semaphore_signal(sema);
            }else{
                NSString * bookId = [NSString stringWithFormat:@"%@",Dic[@"BookID"]];
                NSString * charpterid = [NSString stringWithFormat:@"%@",Dic[@"CharpterID"]];
                BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterid];
                if (!ChapterDBModel) {
                    if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                        [self.delegate ZYHCharpterDownloadManagerStateChanged];
                    }
                    dispatch_semaphore_signal(sema);
                }else{
                    //文件地址
                    NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
                    //bookid chapterid time时间戳
                    NSString *HCPath = [ZYHCharpterDownloadCachePath stringByAppendingPathComponent:[NSString stringWithFormat:@"/%@/%@-%ld.txt",bookId,charpterid,(long)ChapterDBModel.upTimestamp]];
                    NSString *CacheNewPath = [docPath stringByAppendingPathComponent:@"BookChapterCacheNew"];
                    NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterid,(long)ChapterDBModel.upTimestamp]];
                    NSFileManager *fileManager = [NSFileManager defaultManager];
                    //进行网络请求
                    [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",bookId], @"cid":[NSString stringWithFormat:@"%@",charpterid]} success:^(id  _Nonnull json) {
                        BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
                        if (Remodel.success) {
                            BookChapterDBRLMObject *QQModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterid];
                            [QQModel updateChapterMessage:^{
                                QQModel.isUnlock = Remodel.isvip?@"0":@"1";
                                QQModel.price = [Remodel.price intValue];
                            }];
                            
                            if (Remodel.isvip == NO) {
                                NSString *dirPath = [HCPath stringByDeletingLastPathComponent];
                                BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                                //判断文件夹是否存在
                                if (isDirExist) {
                                    NSLog(@"文件夹存在dirPath:%@",dirPath);
                                }else{
                                    BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:nil];
                                    if (iscreatSuccess) {
                                        NSLog(@"create success");
                                    } else {
                                        NSLog(@"create fail");
                                        if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                            [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                        }
                                    }
                                }
                                BOOL isExist = [fileManager fileExistsAtPath:HCPath];
                                //判断文件是否存在
                                if (isExist) {
                                    if ([fileManager removeItemAtPath:HCPath error:nil]) {
                                        if ([fileManager createFileAtPath:HCPath contents:nil attributes:nil]) {
                                            NSDictionary * Dic = json;
                                            NSString *content = [NSString dictionaryToJSONString:Dic];
                                            BOOL isSuccess = [content writeToFile:HCPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                            if (isSuccess) {
                                                NSLog(@"write success");
                                            } else {
                                                NSLog(@"write fail");
                                                if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                                    [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                                }
                                            }
                                        }else{
                                            if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                                [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                            }
                                        }
                                    }else{
                                        if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                            [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                        }
                                    }
                                }else{
                                    if ([fileManager createFileAtPath:HCPath contents:nil attributes:nil]) {
                                        NSDictionary * Dic = json;
                                        NSString *content = [NSString dictionaryToJSONString:Dic];
                                        BOOL isSuccess = [content writeToFile:HCPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                        if (isSuccess) {
                                            NSLog(@"write success");
                                        } else {
                                            NSLog(@"write fail");
                                            if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                                [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                            }
                                        }
                                    }else{
                                        if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                            [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                        }
                                    }
                                }

                                //文件内容写入成功
                                NSError *error;
                                if ([fileManager moveItemAtPath:HCPath toPath:filePath error:&error] != YES){
                                    //文件移动失败
                                    NSLog(@"move fail");
                                    //显示文件目录的内容
                                    NSLog(@"Unable to move file: %@", [error localizedDescription]);
                                    NSLog(@"ZYHCharpterDownload: %@",[fileManager contentsOfDirectoryAtPath:ZYHCharpterDownloadCachePath error:&error]);
                                    NSLog(@"BookChapterCacheNew: %@",[fileManager contentsOfDirectoryAtPath:CacheNewPath error:&error]);
                                    if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                        [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                    }
                                }else{
                                    //文件移动成功
                                    NSLog(@"move success");
                                    if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                        [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                    }
                                }
                            }
                        }else{
                            if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                [self.delegate ZYHCharpterDownloadManagerStateChanged];
                            }
                        }
                        dispatch_semaphore_signal(sema);
                    } failure:^(NSError * _Nonnull error) {
                        if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                            [self.delegate ZYHCharpterDownloadManagerStateChanged];
                        }
                        dispatch_semaphore_signal(sema);
                    }];
                }
            }
            dispatch_semaphore_wait(sema, DISPATCH_TIME_FOREVER);
        }
    });
    
    self.DownDataArr = [[NSMutableArray alloc]init];
    
//    NSUInteger sections = ceil(downloadArr.count/3.0);
//    for (int index = 0; index < sections; index++) {
//        if (index==sections-1) {
//            NSMutableArray * SeArr = [[NSMutableArray alloc]init];
//            NSUInteger ALL = downloadArr.count - 3*index ;
//            for (int i = 0; i<ALL; i++) {
//                [SeArr addObject:downloadArr[i+index*3]];
//            }
//            [self.DownDataArr addObject:SeArr];
//        }else{
//            NSMutableArray * SeArr = [[NSMutableArray alloc]init];
//            for (int i = 0; i<3; i++) {
//                [SeArr addObject:downloadArr[i+index*3]];
//            }
//            [self.DownDataArr addObject:SeArr];
//        }
//    }
//
//    if (self.DownDataArr.count>0) {
//        NSArray * ZuArr = self.DownDataArr[0];
//        [self FZDownloadList:ZuArr];
//        [self.DownDataArr removeObject:ZuArr];
//    }
}

- (void)FZDownloadList:(NSArray *)FZArr{
    dispatch_group_t group = dispatch_group_create();
    
    for (int i = 0; i<FZArr.count; i++) {
        NSDictionary * Dic = FZArr[i];
        dispatch_group_enter(group);
        if ([self checkDownloadWithBookId:[NSString stringWithFormat:@"%@",Dic[@"BookID"]] charpterId:[NSString stringWithFormat:@"%@",Dic[@"CharpterID"]]]) {
            if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                [self.delegate ZYHCharpterDownloadManagerStateChanged];
            }
            dispatch_group_leave(group);
        }else{
            NSString * bookId = [NSString stringWithFormat:@"%@",Dic[@"BookID"]];
            NSString * charpterid = [NSString stringWithFormat:@"%@",Dic[@"CharpterID"]];
            BookChapterDBRLMObject *ChapterDBModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterid];
            if (!ChapterDBModel) {
                if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                    [self.delegate ZYHCharpterDownloadManagerStateChanged];
                }
                dispatch_group_leave(group);
                break;
            }
            //文件地址
            NSString *docPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject];
            //bookid chapterid time时间戳
            NSString *HCPath = [ZYHCharpterDownloadCachePath stringByAppendingPathComponent:[NSString stringWithFormat:@"/%@/%@-%ld.txt",bookId,charpterid,(long)ChapterDBModel.upTimestamp]];
            NSString *CacheNewPath = [docPath stringByAppendingPathComponent:@"BookChapterCacheNew"];
            NSString *filePath = [docPath stringByAppendingPathComponent:[NSString stringWithFormat:@"/BookChapterCacheNew/%@/%@-%ld.txt",bookId,charpterid,(long)ChapterDBModel.upTimestamp]];
            NSFileManager *fileManager = [NSFileManager defaultManager];
            //进行网络请求
            [HttpTools PostNewBookChapterContentWithParams:@{@"bid":[NSString stringWithFormat:@"%@",bookId], @"cid":[NSString stringWithFormat:@"%@",charpterid]} success:^(id  _Nonnull json) {
                BookChapterDetailsModel *Remodel = [BookChapterDetailsModel mj_objectWithKeyValues:json];
                if (Remodel.success) {
                    BookChapterDBRLMObject *QQModel = [BookChapterDBRLMObject bookChapterMessageWithBookID:bookId AndChapterID:charpterid];
                    [QQModel updateChapterMessage:^{
                        QQModel.isUnlock = Remodel.isvip?@"0":@"1";
                        QQModel.price = [Remodel.price intValue];
                    }];
                    if ([ChapterDBModel.isUnlock isEqualToString:@"1"]) {
                        NSString *dirPath = [HCPath stringByDeletingLastPathComponent];
                        BOOL isDirExist= [fileManager fileExistsAtPath:dirPath];
                        //判断文件夹是否存在
                        if (isDirExist) {
                            NSLog(@"文件夹存在dirPath:%@",dirPath);
                        }else{
                            BOOL iscreatSuccess = [fileManager createDirectoryAtPath:dirPath withIntermediateDirectories:YES attributes:nil error:nil];
                            if (iscreatSuccess) {
                                NSLog(@"create success");
                            } else {
                                NSLog(@"create fail");
                                if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                    [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                }
                            }
                        }
                        BOOL isExist = [fileManager fileExistsAtPath:HCPath];
                        //判断文件是否存在
                        if (isExist) {
                            if ([fileManager removeItemAtPath:HCPath error:nil]) {
                                if ([fileManager createFileAtPath:HCPath contents:nil attributes:nil]) {
                                    NSDictionary * Dic = json;
                                    NSString *content = [NSString dictionaryToJSONString:Dic];
                                    BOOL isSuccess = [content writeToFile:HCPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                    if (isSuccess) {
                                        NSLog(@"write success");
                                    } else {
                                        NSLog(@"write fail");
                                        if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                            [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                        }
                                    }
                                }else{
                                    if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                        [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                    }
                                }
                            }else{
                                if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                    [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                }
                            }
                        }else{
                            if ([fileManager createFileAtPath:HCPath contents:nil attributes:nil]) {
                                NSDictionary * Dic = json;
                                NSString *content = [NSString dictionaryToJSONString:Dic];
                                BOOL isSuccess = [content writeToFile:HCPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
                                if (isSuccess) {
                                    NSLog(@"write success");
                                } else {
                                    NSLog(@"write fail");
                                    if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                        [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                    }
                                }
                            }else{
                                if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                    [self.delegate ZYHCharpterDownloadManagerStateChanged];
                                }
                            }
                        }
                        
                        //文件内容写入成功
                        NSError *error;
                        if ([fileManager moveItemAtPath:HCPath toPath:filePath error:&error] != YES){
                            //文件移动失败
                            NSLog(@"move fail");
                            //显示文件目录的内容
                            NSLog(@"Unable to move file: %@", [error localizedDescription]);
                            NSLog(@"ZYHCharpterDownload: %@",[fileManager contentsOfDirectoryAtPath:ZYHCharpterDownloadCachePath error:&error]);
                            NSLog(@"BookChapterCacheNew: %@",[fileManager contentsOfDirectoryAtPath:CacheNewPath error:&error]);
                            if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                [self.delegate ZYHCharpterDownloadManagerStateChanged];
                            }
                        }else{
                            //文件移动成功
                            NSLog(@"move success");
                            if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                                [self.delegate ZYHCharpterDownloadManagerStateChanged];
                            }
                        }
                    }
                }else{
                    if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                        [self.delegate ZYHCharpterDownloadManagerStateChanged];
                    }
                }
                dispatch_group_leave(group);
            } failure:^(NSError * _Nonnull error) {
                if ([self.delegate respondsToSelector:@selector(ZYHCharpterDownloadManagerStateChanged)]) {
                    [self.delegate ZYHCharpterDownloadManagerStateChanged];
                }
                dispatch_group_leave(group);
            }];
        }
    }
    
    //
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        if (self.DownDataArr.count>0) {
            NSArray * ZuArr = self.DownDataArr[0];
            [self FZDownloadList:ZuArr];
            [self.DownDataArr removeObject:ZuArr];
        }
    });
}

// 清除下载（包括下载中和等待下载的）
- (void)clearDownload{
    NSMutableArray *downloadedArr = [[NSMutableArray alloc]init];
    NSData *Bannerdata = [NSKeyedArchiver archivedDataWithRootObject:downloadedArr];
    [[NSUserDefaults standardUserDefaults] setObject:Bannerdata forKey:kAppPLDYDownloadArr];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
