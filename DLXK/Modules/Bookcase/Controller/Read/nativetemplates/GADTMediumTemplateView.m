// Copyright 2019 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
#import "GADTMediumTemplateView.h"

@implementation GADTMediumTemplateView

- (instancetype)initWithFrame:(CGRect)frame {
  if (self = [super initWithFrame:frame]) {
    self.translatesAutoresizingMaskIntoConstraints = NO;
  }
  return self;
}


- (NSString *)getTemplateTypeName {
  return @"medium_template";
}

- (void)ChangeDarkStyle{
    self.backgroundColor = HexStringColor(@"#212121");
    self.BackMainView.backgroundColor = HexStringColor(@"#212121");
    self.FView.backgroundColor = HexStringColor(@"#212121");
    self.TView.backgroundColor = HexStringColor(@"#212121");
    self.VVVView.backgroundColor = HexStringColor(@"#212121");
    self.OView.backgroundColor = HexStringColor(@"#212121");
    self.ADlab.backgroundColor = HexStringColor(@"#212121");
}

- (void)ChangeWhiteStyle{
    self.backgroundColor = [UIColor whiteColor];
    self.BackMainView.backgroundColor = [UIColor whiteColor];
    self.FView.backgroundColor = [UIColor whiteColor];
    self.TView.backgroundColor = [UIColor whiteColor];
    self.VVVView.backgroundColor = [UIColor whiteColor];
    self.OView.backgroundColor = [UIColor whiteColor];
    self.ADlab.backgroundColor = [UIColor whiteColor];
}

- (void)ChangeHeight{
    self.TopHeight.constant = 0;
    self.ZJHeight.constant = 0;
    self.BHeight.constant = 0;
}
@end
