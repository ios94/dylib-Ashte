#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/runtime.h>

static NSString *const kAshteTelegramURL = @"https://t.me/ashtemobile";

@interface AshteBlackCard : UIView
@property (nonatomic, strong) CAGradientLayer *bgGrad;
@end

@implementation AshteBlackCard

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.clipsToBounds = YES;
        self.layer.cornerRadius = 24.0f;
        self.layer.borderWidth = 1.2f;
        self.layer.borderColor = [UIColor colorWithRed:0.12f green:0.39f blue:0.91f alpha:0.85f].CGColor;
        self.backgroundColor = [UIColor colorWithRed:0.02f green:0.02f blue:0.03f alpha:1.0f];

        _bgGrad = [CAGradientLayer layer];
        _bgGrad.colors = @[
            (id)[UIColor colorWithRed:0.08f green:0.09f blue:0.12f alpha:1.0f].CGColor,
            (id)[UIColor colorWithRed:0.02f green:0.02f blue:0.03f alpha:1.0f].CGColor,
            (id)[UIColor blackColor].CGColor
        ];
        _bgGrad.locations = @[@0.0f, @0.55f, @1.0f];
        [self.layer insertSublayer:_bgGrad atIndex:0];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.bgGrad.frame = self.bounds;
}

@end

@interface AshteDialogOverlay : UIView
@property (nonatomic, strong) AshteBlackCard *card;
@end

@implementation AshteDialogOverlay

+ (void)showOnWindow:(UIWindow *)window {
    if (!window) return;
    static BOOL didShow = NO;
    if (didShow) return;
    didShow = YES;

    dispatch_async(dispatch_get_main_queue(), ^{
        AshteDialogOverlay *overlay = [[AshteDialogOverlay alloc] initWithFrame:window.bounds];
        overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [overlay buildUI];
        [window addSubview:overlay];

        overlay.alpha = 0.0f;
        overlay.card.transform = CGAffineTransformMakeScale(0.92f, 0.92f);
        [UIView animateWithDuration:0.25f animations:^{
            overlay.alpha = 1.0f;
            overlay.card.transform = CGAffineTransformIdentity;
        }];
    });
}

- (void)buildUI {
    UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    UIVisualEffectView *blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
    blurView.frame = self.bounds;
    blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:blurView];

    UIView *blackDim = [[UIView alloc] initWithFrame:self.bounds];
    blackDim.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.78f];
    blackDim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:blackDim];

    CGFloat w = MIN(self.bounds.size.width - 32.0f, 380.0f);
    self.card = [[AshteBlackCard alloc] init];
    self.card.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:self.card];

    UILabel *title = [[UILabel alloc] init];
    title.translatesAutoresizingMaskIntoConstraints = NO;
    title.text = @"AshteMobile";
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont boldSystemFontOfSize:22.0f];
    title.textAlignment = NSTextAlignmentCenter;
    [self.card addSubview:title];

    UILabel *subtitle = [[UILabel alloc] init];
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.text = @"@AshteMobile — نوێترین وەشان و پەچەکان";
    subtitle.textColor = [UIColor colorWithWhite:0.78f alpha:1.0f];
    subtitle.font = [UIFont systemFontOfSize:13.5f];
    subtitle.textAlignment = NSTextAlignmentCenter;
    subtitle.numberOfLines = 0;
    [self.card addSubview:subtitle];

    UIButton *tgBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    tgBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [tgBtn setTitle:@"تێلیگرام" forState:UIControlStateNormal];
    [tgBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    tgBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14.5f];
    tgBtn.backgroundColor = [UIColor colorWithRed:0.12f green:0.39f blue:0.91f alpha:0.95f];
    tgBtn.layer.cornerRadius = 14.0f;
    [tgBtn addTarget:self action:@selector(openTelegram) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:tgBtn];

    UIButton *closeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    closeBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [closeBtn setTitle:@"داخستن" forState:UIControlStateNormal];
    [closeBtn setTitleColor:[UIColor colorWithWhite:0.88f alpha:1.0f] forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14.0f];
    closeBtn.backgroundColor = [UIColor colorWithWhite:1.0f alpha:0.08f];
    closeBtn.layer.cornerRadius = 14.0f;
    closeBtn.layer.borderWidth = 1.0f;
    closeBtn.layer.borderColor = [UIColor colorWithWhite:1.0f alpha:0.16f].CGColor;
    [closeBtn addTarget:self action:@selector(closeDialog) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:closeBtn];

    [NSLayoutConstraint activateConstraints:@[
        [self.card.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.card.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.card.widthAnchor constraintEqualToConstant:w],
        [self.card.heightAnchor constraintGreaterThanOrEqualToConstant:230.0f],

        [title.topAnchor constraintEqualToAnchor:self.card.topAnchor constant:26.0f],
        [title.leadingAnchor constraintEqualToAnchor:self.card.leadingAnchor constant:18.0f],
        [title.trailingAnchor constraintEqualToAnchor:self.card.trailingAnchor constant:-18.0f],

        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:8.0f],
        [subtitle.leadingAnchor constraintEqualToAnchor:self.card.leadingAnchor constant:18.0f],
        [subtitle.trailingAnchor constraintEqualToAnchor:self.card.trailingAnchor constant:-18.0f],

        [tgBtn.topAnchor constraintEqualToAnchor:subtitle.bottomAnchor constant:22.0f],
        [tgBtn.leadingAnchor constraintEqualToAnchor:self.card.leadingAnchor constant:18.0f],
        [tgBtn.heightAnchor constraintEqualToConstant:44.0f],
        [tgBtn.bottomAnchor constraintEqualToAnchor:self.card.bottomAnchor constant:-20.0f],

        [closeBtn.leadingAnchor constraintEqualToAnchor:tgBtn.trailingAnchor constant:10.0f],
        [closeBtn.trailingAnchor constraintEqualToAnchor:self.card.trailingAnchor constant:-18.0f],
        [closeBtn.widthAnchor constraintEqualToConstant:92.0f],
        [closeBtn.heightAnchor constraintEqualToConstant:44.0f],
        [closeBtn.centerYAnchor constraintEqualToAnchor:tgBtn.centerYAnchor]
    ]];
}

- (void)openTelegram {
    NSURL *url = [NSURL URLWithString:kAshteTelegramURL];
    if (url) [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
}

- (void)closeDialog {
    [UIView animateWithDuration:0.18f animations:^{
        self.alpha = 0.0f;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

@end

static void (*orig_didBecomeActive)(id, SEL, UIApplication *);
static void hooked_didBecomeActive(id self, SEL _cmd, UIApplication *app) {
    orig_didBecomeActive(self, _cmd, app);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *win = nil;
        if (@available(iOS 13.0, *)) {
            for (UIScene *s in app.connectedScenes) {
                if (s.activationState == UISceneActivationStateForegroundActive &&
                    [s isKindOfClass:[UIWindowScene class]]) {
                    UIWindowScene *ws = (UIWindowScene *)s;
                    for (UIWindow *w in ws.windows) {
                        if (w.isKeyWindow) { win = w; break; }
                    }
                    if (!win) win = ws.windows.firstObject;
                    break;
                }
            }
        }
        [AshteDialogOverlay showOnWindow:win];
    });
}

__attribute__((constructor))
static void ashte_init(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        id del = [UIApplication sharedApplication].delegate;
        if (!del) return;
        Method m = class_getInstanceMethod([del class], @selector(applicationDidBecomeActive:));
        if (m) {
            orig_didBecomeActive = (void (*)(id, SEL, UIApplication *))method_getImplementation(m);
            method_setImplementation(m, (IMP)hooked_didBecomeActive);
        }
    });
}
