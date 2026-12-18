#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static NSString *const kAshteTelegramURL = @"https://t.me/ashtemobile";

static void ashte_open_telegram(void) {
    NSURL *url = [NSURL URLWithString:kAshteTelegramURL];
    if (!url) return;

    dispatch_async(dispatch_get_main_queue(), ^{
        UIApplication *app = [UIApplication sharedApplication];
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

static UIViewController *ashte_top_vc(void) {
    UIWindow *win = nil;
    if (@available(iOS 13.0, *)) {
        for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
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
    if (!win) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        win = [UIApplication sharedApplication].keyWindow;
#pragma clang diagnostic pop
    }
    UIViewController *vc = win.rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    return vc;
}

static void ashte_show_auto_telegram_dialog(void) {
    static BOOL shown = NO;
    if (shown) return;
    shown = YES;

    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *top = ashte_top_vc();
        if (!top) {
            ashte_open_telegram();
            return;
        }

        UIAlertController *alert = [UIAlertController
            alertControllerWithTitle:@"AshteMobile"
                           message:@"خۆکارانە دەبرێیتە تێلیگرام..."
                    preferredStyle:UIAlertControllerStyleAlert];

        UIAlertAction *openAction = [UIAlertAction
            actionWithTitle:@"کردنەوەی تێلیگرام"
                      style:UIAlertActionStyleDefault
                    handler:^(UIAlertAction * _Nonnull action) {
                        ashte_open_telegram();
                    }];

        [alert addAction:openAction];
        [top presentViewController:alert animated:YES completion:nil];

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            ashte_open_telegram();
        });
    });
}

static void (*orig_didBecomeActive)(id, SEL, UIApplication *);
static void hooked_didBecomeActive(id self, SEL _cmd, UIApplication *app) {
    orig_didBecomeActive(self, _cmd, app);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        ashte_show_auto_telegram_dialog();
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
