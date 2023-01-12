/*
 * Copyright 2019 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#import "GADTTemplateView.h"

/// A template for medium sized views. Renders a roughly square view with a call to action on the
/// bottom and a horizontal image in the middle.
@interface GADTMediumTemplateView : GADTTemplateView

@property (strong, nonatomic) IBOutlet UIView *BackMainView;
@property (weak, nonatomic) IBOutlet UIView *FView;
@property (weak, nonatomic) IBOutlet UIView *TView;
@property (weak, nonatomic) IBOutlet UIStackView *VVVView;
@property (weak, nonatomic) IBOutlet UIView *OView;
@property (weak, nonatomic) IBOutlet UILabel *ADlab;


@property (weak, nonatomic) IBOutlet NSLayoutConstraint *TopHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *BHeight;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *ZJHeight;

- (void)ChangeDarkStyle;
- (void)ChangeWhiteStyle;

- (void)ChangeHeight;
@end
