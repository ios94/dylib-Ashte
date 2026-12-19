#import <UIKit/UIKit.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static NSString *const kAshteBrandTitle = @"AshteMobile";
static NSString *const kAshteTelegramURL = @"https://t.me/ashtemobile";
static NSString *const kAshteGamesCountKey = @"AshteMobile_GamesCount";
static NSInteger const kAshteGamesThreshold = 3;

static BOOL gAshteAutoOpened = NO;
static UIButton *gAshteLogoBtn = nil;

@interface AshteModPatcher : NSObject
+ (instancetype)shared;
- (void)openTelegramAuto;
- (void)triggerStartupTelegram;
- (void)countGameAndMaybeOpenTelegram;
- (void)applyVisualPatch;
@end

@implementation AshteModPatcher

+ (instancetype)shared {
    static AshteModPatcher *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[AshteModPatcher alloc] init];
    });
    return instance;
}

- (void)openTelegramAuto {
    NSURL *url = [NSURL URLWithString:kAshteTelegramURL];
    if (!url) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        UIApplication *app = [UIApplication sharedApplication];
        if (!app) return;
        if ([app respondsToSelector:@selector(openURL:options:completionHandler:)]) {
            [app openURL:url options:@{} completionHandler:nil];
        } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
            [app openURL:url];
#pragma clang diagnostic pop
        }
    });
}

- (void)triggerStartupTelegram {
    if (gAshteAutoOpened) return;
    gAshteAutoOpened = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self openTelegramAuto];
    });
}

- (void)countGameAndMaybeOpenTelegram {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSInteger c = [ud integerForKey:kAshteGamesCountKey] + 1;
    if (c >= kAshteGamesThreshold) {
        [ud setInteger:0 forKey:kAshteGamesCountKey];
        [ud synchronize];
        [self openTelegramAuto];
    } else {
        [ud setInteger:c forKey:kAshteGamesCountKey];
        [ud synchronize];
    }
}

- (UIImage *)loadAshteLogo {
    NSBundle *b = [NSBundle mainBundle];
    NSArray<NSString *> *paths = @[
        [b pathForResource:@"ashte_logo" ofType:@"png"],
        [[b.bundlePath stringByAppendingPathComponent:@"Frameworks"] stringByAppendingPathComponent:@"ashte_logo.png"],
        [b.bundlePath stringByAppendingPathComponent:@"ashte_logo.png"]
    ];
    for (NSString *p in paths) {
        if (p && [[NSFileManager defaultManager] fileExistsAtPath:p]) {
            UIImage *img = [UIImage imageWithContentsOfFile:p];
            if (img) return img;
        }
    }
    return nil;
}

- (UIWindow *)currentWindow {
    UIApplication *app = [UIApplication sharedApplication];
    for (UIScene *s in app.connectedScenes) {
        if ([s isKindOfClass:[UIWindowScene class]]) {
            UIWindowScene *ws = (UIWindowScene *)s;
            for (UIWindow *w in ws.windows) {
                if (w.isKeyWindow) return w;
            }
            if (ws.windows.firstObject) return ws.windows.firstObject;
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return app.keyWindow ?: app.windows.firstObject;
#pragma clang diagnostic pop
}

- (void)patchView:(UIView *)view {
    if (!view || view == gAshteLogoBtn) return;

    if ([view isKindOfClass:[UIButton class]]) {
        UIButton *btn = (UIButton *)view;
        NSString *t = [[btn titleForState:UIControlStateNormal] lowercaseString] ?: @"";
        if ([t containsString:@"join channel"] ||
            [t containsString:@"join group"] ||
            [t containsString:@"kuka website"] ||
            [t containsString:@"buy certificate"]) {
            btn.hidden = YES;
            btn.alpha = 0.0;
            btn.userInteractionEnabled = NO;
            CGRect f = btn.frame;
            f.size.height = 0;
            btn.frame = f;
        }
    } else if ([view isKindOfClass:[UILabel class]]) {
        UILabel *lbl = (UILabel *)view;
        NSString *txt = lbl.text ?: @"";
        if ([txt containsString:@"SimCity 1.86.1"] || [txt containsString:@"KAlert"] || [txt containsString:@"KUKA"]) {
            lbl.text = kAshteBrandTitle;
        }
    } else if ([view isKindOfClass:[UIImageView class]]) {
        UIImageView *iv = (UIImageView *)view;
        if (iv.bounds.size.width > 36 && iv.bounds.size.height > 36 &&
            fabs(iv.bounds.size.width - iv.bounds.size.height) < 12 &&
            iv.layer.cornerRadius >= (iv.bounds.size.width * 0.4)) {
            UIImage *logo = [self loadAshteLogo];
            if (logo) {
                iv.image = logo;
                iv.contentMode = UIViewContentModeScaleAspectFill;
            }
        }
    }

    for (UIView *sub in [view.subviews copy]) {
        [self patchView:sub];
    }
}

- (void)ensureFloatingLogoInWindow:(UIWindow *)win {
    if (!win) return;
    if (!gAshteLogoBtn) {
        CGFloat size = 64.0;
        gAshteLogoBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        gAshteLogoBtn.frame = CGRectMake(win.bounds.size.width - size - 24.0, 120.0, size, size);
        gAshteLogoBtn.layer.cornerRadius = size / 2.0;
        gAshteLogoBtn.clipsToBounds = YES;
        gAshteLogoBtn.backgroundColor = [UIColor blackColor];
        UIImage *logo = [self loadAshteLogo];
        if (logo) {
            [gAshteLogoBtn setImage:logo forState:UIControlStateNormal];
            gAshteLogoBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        }
        [gAshteLogoBtn addTarget:self action:@selector(openTelegramAuto) forControlEvents:UIControlEventTouchUpInside];
        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragLogo:)];
        [gAshteLogoBtn addGestureRecognizer:pan];
    }
    if (gAshteLogoBtn.superview != win) {
        [gAshteLogoBtn removeFromSuperview];
        [win addSubview:gAshteLogoBtn];
    }
    [win bringSubviewToFront:gAshteLogoBtn];
}

- (void)dragLogo:(UIPanGestureRecognizer *)pan {
    UIView *v = pan.view;
    UIView *win = v.superview;
    if (!win) return;
    CGPoint d = [pan translationInView:win];
    v.center = CGPointMake(v.center.x + d.x, v.center.y + d.y);
    [pan setTranslation:CGPointMake(0, 0) inView:win];
}

- (void)applyVisualPatch {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *win = [self currentWindow];
        if (!win) return;
        [self patchView:win];
        [self ensureFloatingLogoInWindow:win];
    });
}

@end

static void AshteSwizzleIMP(Class cls, SEL orig, SEL repl) {
    Method m1 = class_getInstanceMethod(cls, orig);
    Method m2 = class_getInstanceMethod(cls, repl);
    if (!m1 || !m2) return;
    if (class_addMethod(cls, orig, method_getImplementation(m2), method_getTypeEncoding(m2))) {
        class_replaceMethod(cls, repl, method_getImplementation(m1), method_getTypeEncoding(m1));
    } else {
        method_exchangeImplementations(m1, m2);
    }
}

@interface UIViewController (AshtePatch)
- (void)ashte_didAppear:(BOOL)animated;
@end

@implementation UIViewController (AshtePatch)
- (void)ashte_didAppear:(BOOL)animated {
    [self ashte_didAppear:animated];
    [[AshteModPatcher shared] applyVisualPatch];
    [[AshteModPatcher shared] triggerStartupTelegram];
}
@end

@interface UIApplication (AshtePatch)
- (void)ashte_sendEvent:(UIEvent *)event;
@end

@implementation UIApplication (AshtePatch)
- (void)ashte_sendEvent:(UIEvent *)event {
    [self ashte_sendEvent:event];
    static CFTimeInterval last = 0;
    CFTimeInterval now = CACurrentMediaTime();
    if (now - last > 1.2) {
        last = now;
        [[AshteModPatcher shared] applyVisualPatch];
    }
}
@end

__attribute__((constructor))
static void AshteInit(void) {
    AshteSwizzleIMP([UIViewController class], @selector(viewDidAppear:), @selector(ashte_didAppear:));
    AshteSwizzleIMP([UIApplication class], @selector(sendEvent:), @selector(ashte_sendEvent:));
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[AshteModPatcher shared] applyVisualPatch];
        [[AshteModPatcher shared] triggerStartupTelegram];
    });
}
