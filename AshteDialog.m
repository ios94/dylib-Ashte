#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreGraphics/CoreGraphics.h>
#import <objc/runtime.h>

static NSString *const kAshteBannerName = @"ashtemobile_banner.png";
static NSString *const kAshteBannerURL  = @"https://github.com/ios94/dylib-Ashte/releases/download/assets/ashtemobile_banner.png";
static NSString *const kAshteTelegramURL = @"https://t.me/ashtemobile";

@interface AshteDialogCard : UIView
@property (nonatomic, strong) UIImageView *bgImage;
@property (nonatomic, strong) UIView *scrimView;
@property (nonatomic, strong) CAGradientLayer *scrimGrad;
@end

@implementation AshteDialogCard

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.clipsToBounds = YES;
        self.layer.cornerRadius = 24.0f;
        self.layer.borderWidth = 1.2f;
        self.layer.borderColor = [UIColor colorWithRed:0.12f green:0.39f blue:0.91f alpha:0.9f].CGColor;
        self.backgroundColor = [UIColor colorWithRed:0.03f green:0.04f blue:0.08f alpha:1.0f];

        _bgImage = [[UIImageView alloc] init];
        _bgImage.contentMode = UIViewContentModeScaleAspectFill;
        _bgImage.clipsToBounds = YES;
        [self addSubview:_bgImage];

        _scrimView = [[UIView alloc] init];
        _scrimView.userInteractionEnabled = NO;
        [self addSubview:_scrimView];

        _scrimGrad = [CAGradientLayer layer];
        _scrimGrad.colors = @[
            (id)[UIColor colorWithRed:0.02f green:0.03f blue:0.06f alpha:0.20f].CGColor,
            (id)[UIColor colorWithRed:0.02f green:0.03f blue:0.06f alpha:0.75f].CGColor,
            (id)[UIColor colorWithRed:0.01f green:0.02f blue:0.05f alpha:0.96f].CGColor
        ];
        _scrimGrad.locations = @[@0.0f, @0.52f, @1.0f];
        [_scrimView.layer addSublayer:_scrimGrad];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.bgImage.frame = self.bounds;
    self.scrimView.frame = self.bounds;
    self.scrimGrad.frame = self.bounds;
    [self sendSubviewToBack:self.scrimView];
    [self sendSubviewToBack:self.bgImage];
}

@end

@interface AshteDialogOverlay : UIView
@property (nonatomic, strong) AshteDialogCard *card;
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

    UIView *dim = [[UIView alloc] initWithFrame:self.bounds];
    dim.backgroundColor = [UIColor colorWithWhite:0.0f alpha:0.68f];
    dim.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addSubview:dim];

    CGFloat w = MIN(self.bounds.size.width - 32.0f, 390.0f);
    self.card = [[AshteDialogCard alloc] init];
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
    subtitle.textColor = [UIColor colorWithWhite:0.90f alpha:1.0f];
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
    [closeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    closeBtn.titleLabel.font = [UIFont boldSystemFontOfSize:14.0f];
    closeBtn.backgroundColor = [UIColor colorWithWhite:0.12f alpha:0.80f];
    closeBtn.layer.cornerRadius = 14.0f;
    closeBtn.layer.borderWidth = 1.0f;
    closeBtn.layer.borderColor = [UIColor colorWithWhite:1.0f alpha:0.22f].CGColor;
    [closeBtn addTarget:self action:@selector(closeDialog) forControlEvents:UIControlEventTouchUpInside];
    [self.card addSubview:closeBtn];

    [NSLayoutConstraint activateConstraints:@[
        [self.card.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [self.card.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [self.card.widthAnchor constraintEqualToConstant:w],
        [self.card.heightAnchor constraintGreaterThanOrEqualToConstant:315.0f],

        [title.leadingAnchor constraintEqualToAnchor:self.card.leadingAnchor constant:18.0f],
        [title.trailingAnchor constraintEqualToAnchor:self.card.trailingAnchor constant:-18.0f],
        [title.bottomAnchor constraintEqualToAnchor:subtitle.topAnchor constant:-6.0f],

        [subtitle.leadingAnchor constraintEqualToAnchor:self.card.leadingAnchor constant:18.0f],
        [subtitle.trailingAnchor constraintEqualToAnchor:self.card.trailingAnchor constant:-18.0f],
        [subtitle.bottomAnchor constraintEqualToAnchor:tgBtn.topAnchor constant:-16.0f],

        [tgBtn.leadingAnchor constraintEqualToAnchor:self.card.leadingAnchor constant:18.0f],
        [tgBtn.heightAnchor constraintEqualToConstant:44.0f],
        [tgBtn.bottomAnchor constraintEqualToAnchor:self.card.bottomAnchor constant:-18.0f],

        [closeBtn.leadingAnchor constraintEqualToAnchor:tgBtn.trailingAnchor constant:10.0f],
        [closeBtn.trailingAnchor constraintEqualToAnchor:self.card.trailingAnchor constant:-18.0f],
        [closeBtn.widthAnchor constraintEqualToConstant:92.0f],
        [closeBtn.heightAnchor constraintEqualToConstant:44.0f],
        [closeBtn.centerYAnchor constraintEqualToAnchor:tgBtn.centerYAnchor]
    ]];

    [self loadImage];
}

- (void)loadImage {
    UIImage *local = [UIImage imageNamed:kAshteBannerName];
    if (local) {
        self.card.bgImage.image = local;
        return;
    }

    NSURL *url = [NSURL URLWithString:kAshteBannerURL];
    if (!url) return;

    [[[NSURLSession sharedSession] dataTaskWithURL:url completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        if (err || !data.length) return;
        UIImage *img = [UIImage imageWithData:data];
        if (!img) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            self.card.bgImage.image = img;
        });
    }] resume];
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
