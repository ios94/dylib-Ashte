#import <UIKit/UIKit.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static NSString *const kAshteBrandTitle = @"AshteMobile";
static NSString *const kAshteTelegramURL = @"https://t.me/ashtemobile";

static BOOL gAshteAutoOpened = NO;
static NSTimer *gAshteWatchTimer = nil;

@interface AshteModPatcher : NSObject
+ (instancetype)shared;
- (void)openTelegramAuto;
- (void)triggerStartupTelegram;
- (void)startFastWatcher;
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

- (void)startFastWatcher {
    if (gAshteWatchTimer) return;
    __block int ticks = 0;
    gAshteWatchTimer = [NSTimer scheduledTimerWithTimeInterval:0.2 repeats:YES block:^(NSTimer * _Nonnull timer) {
        ticks++;
        [[AshteModPatcher shared] applyVisualPatch];
        if (ticks >= 90) {
            [timer invalidate];
            gAshteWatchTimer = nil;
        }
    }];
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

- (BOOL)isModMenuContainer:(UIView *)view {
    if ([view isKindOfClass:[UILabel class]]) {
        NSString *t = [[((UILabel *)view).text ?: @""] lowercaseString];
        if ([t containsString:@"one-tap enable"] ||
            [t containsString:@"stop writing"] ||
            [t containsString:@"all currency"] ||
            [t containsString:@"enter your main city"]) {
            return YES;
        }
    }
    for (UIView *sub in view.subviews) {
        if ([self isModMenuContainer:sub]) return YES;
    }
    return NO;
}

- (BOOL)viewContainsKukaBadgeText:(UIView *)view {
    if ([view isKindOfClass:[UILabel class]]) {
        NSString *rawText = ((UILabel *)view).text;
        NSString *t = rawText ? [rawText lowercaseString] : @"";
        if ([t isEqualToString:@"kuka"] || [t containsString:@"kuka"]) return YES;
    }
    for (UIView *sub in view.subviews) {
        if ([self viewContainsKukaBadgeText:sub]) return YES;
    }
    return NO;
}

- (void)replaceKukaBadgeOnView:(UIView *)view withLogo:(UIImage *)logo {
    if (!view || !logo) return;

    if ([view isKindOfClass:[UIButton class]]) {
        UIButton *btn = (UIButton *)view;
        [btn setImage:logo forState:UIControlStateNormal];
        [btn setImage:logo forState:UIControlStateHighlighted];
        [btn setTitle:@"" forState:UIControlStateNormal];
        btn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        btn.clipsToBounds = YES;
        btn.layer.cornerRadius = MIN(btn.bounds.size.width, btn.bounds.size.height) / 2.0;
        [btn removeTarget:nil action:NULL forControlEvents:UIControlEventAllEvents];
        [btn addTarget:self action:@selector(openTelegramAuto) forControlEvents:UIControlEventTouchUpInside];
        return;
    }

    if ([view isKindOfClass:[UIImageView class]]) {
        UIImageView *iv = (UIImageView *)view;
        iv.image = logo;
        iv.contentMode = UIViewContentModeScaleAspectFill;
        iv.clipsToBounds = YES;
        iv.layer.cornerRadius = MIN(iv.bounds.size.width, iv.bounds.size.height) / 2.0;
        return;
    }

    for (UIView *sub in view.subviews) {
        if ([sub isKindOfClass:[UILabel class]]) {
            sub.hidden = YES;
            sub.alpha = 0.0;
        } else if ([sub isKindOfClass:[UIImageView class]]) {
            UIImageView *iv = (UIImageView *)sub;
            iv.image = logo;
            iv.contentMode = UIViewContentModeScaleAspectFill;
            iv.clipsToBounds = YES;
            iv.layer.cornerRadius = MIN(iv.bounds.size.width, iv.bounds.size.height) / 2.0;
        }
    }

    UIImageView *overlay = [view viewWithTag:949494];
    if (!overlay) {
        overlay = [[UIImageView alloc] initWithFrame:view.bounds];
        overlay.tag = 949494;
        overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        overlay.contentMode = UIViewContentModeScaleAspectFill;
        overlay.clipsToBounds = YES;
        overlay.layer.cornerRadius = MIN(view.bounds.size.width, view.bounds.size.height) / 2.0;
        overlay.userInteractionEnabled = NO;
        [view addSubview:overlay];
    }
    overlay.image = logo;
    [view bringSubviewToFront:overlay];
}

- (void)patchView:(UIView *)view withLogo:(UIImage *)logo {
    if (!view || [view isKindOfClass:[UIWindow class]]) {
        for (UIView *sub in [view.subviews copy]) {
            [self patchView:sub withLogo:logo];
        }
        return;
    }

    // هەرگیز مینیوی سەرەکیی هاک مەشارەوە یان مەیگۆڕە
    BOOL insideModMenu = [self isModMenuContainer:view];

    if (!insideModMenu) {
        BOOL isSmallCircle = view.bounds.size.width >= 38 && view.bounds.size.width <= 96 &&
                             fabs(view.bounds.size.width - view.bounds.size.height) <= 12;
        if (isSmallCircle && ([self viewContainsKukaBadgeText:view] || view.layer.cornerRadius >= (view.bounds.size.width * 0.42))) {
            if (logo) {
                [self replaceKukaBadgeOnView:view withLogo:logo];
                return;
            }
        }
    }

    if ([view isKindOfClass:[UIButton class]]) {
        UIButton *btn = (UIButton *)view;
        NSString *rawTitle = [btn titleForState:UIControlStateNormal];
        NSString *t = rawTitle ? [rawTitle lowercaseString] : @"";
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
    }

    for (UIView *sub in [view.subviews copy]) {
        [self patchView:sub withLogo:logo];
    }
}

- (void)applyVisualPatch {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIImage *logo = [self loadAshteLogo];
        UIApplication *app = [UIApplication sharedApplication];
        for (UIScene *s in app.connectedScenes) {
            if ([s isKindOfClass:[UIWindowScene class]]) {
                for (UIWindow *w in ((UIWindowScene *)s).windows) {
                    [self patchView:w withLogo:logo];
                }
            }
        }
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
- (void)ashte_willAppear:(BOOL)animated;
- (void)ashte_didAppear:(BOOL)animated;
@end

@implementation UIViewController (AshtePatch)
- (void)ashte_willAppear:(BOOL)animated {
    [self ashte_willAppear:animated];
    [[AshteModPatcher shared] applyVisualPatch];
}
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
    if (now - last > 0.45) {
        last = now;
        [[AshteModPatcher shared] applyVisualPatch];
    }
}
@end

__attribute__((constructor))
static void AshteInit(void) {
    AshteSwizzleIMP([UIViewController class], @selector(viewWillAppear:), @selector(ashte_willAppear:));
    AshteSwizzleIMP([UIViewController class], @selector(viewDidAppear:), @selector(ashte_didAppear:));
    AshteSwizzleIMP([UIApplication class], @selector(sendEvent:), @selector(ashte_sendEvent:));
    dispatch_async(dispatch_get_main_queue(), ^{
        [[AshteModPatcher shared] startFastWatcher];
        [[AshteModPatcher shared] applyVisualPatch];
        [[AshteModPatcher shared] triggerStartupTelegram];
    });
}
