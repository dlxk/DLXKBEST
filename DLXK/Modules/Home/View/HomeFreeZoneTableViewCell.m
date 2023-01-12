//
//  HomeFreeZoneTableViewCell.m
//  DLXK
//
//  Created by dlxk on 2022/4/28.
//

#import "HomeFreeZoneTableViewCell.h"
#import "HomeBookListTableViewCell.h"
@interface HomeFreeZoneTableViewCell ()<UITableViewDelegate,UITableViewDataSource>

@end

@implementation HomeFreeZoneTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        self.DynamicTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, 0, LL_ScreenWidth, 351) style:UITableViewStylePlain];
        self.DynamicTableView.delegate = self;
        self.DynamicTableView.dataSource = self;
        self.DynamicTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        if (@available(iOS 15.0, *)) {
            _DynamicTableView.sectionHeaderTopPadding = 0;
        }
        self.DynamicTableView.scrollEnabled = NO;
        [self.DynamicTableView registerNib:[UINib nibWithNibName:NSStringFromClass([HomeBookListTableViewCell class]) bundle:nil] forCellReuseIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
        [self.contentView addSubview:self.DynamicTableView];
        
        if ([ZYHReadConfigManager sharedInstance].OpenDarkstyle == YES) {//夜间
            self.contentView.backgroundColor = HexStringColor(@"#1F1F1F");
            self.DynamicTableView.backgroundColor = HexStringColor(@"#1F1F1F");
        }else{
            self.contentView.backgroundColor = HexStringColor(@"#FFFFFF");
            self.DynamicTableView.backgroundColor = HexStringColor(@"#FFFFFF");
        }
    }
    return self;
}

- (void)layoutSubviews{
    [super layoutSubviews];
    
    self.DynamicTableView.frame = CGRectMake(0, 0, LL_ScreenWidth, 351);
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArray.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 117.f;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    HomeBookListTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([HomeBookListTableViewCell class])];
    cell.model = self.dataArray[indexPath.row];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    BookModel *model = self.dataArray[indexPath.row];
    [self.viewController goToBookDetailsWithID:model._id WithLastVCName:@"HomeFreeZoneTableViewCell" WithBookType:model.zt];
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
