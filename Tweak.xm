#import <UIKit/UIKit.h>

@interface SBUIController : NSObject
+ (id)sharedInstance;
- (BOOL)clickedMenuButton;
- (void)handleMenuDoubleTap;
@end

@interface HBWindow : UIWindow
@end
@implementation HBWindow
- (UIView *)hitTest:(CGPoint)p withEvent:(UIEvent *)e {
    UIView *v = [super hitTest:p withEvent:e];
    return (v == self || v == self.rootViewController.view) ? nil : v;
}
@end

static HBWindow *hbWindow;

@interface HBHandler : NSObject
+ (void)home;
+ (void)switcher;
@end
@implementation HBHandler
+ (void)home { [[%c(SBUIController) sharedInstance] clickedMenuButton]; }
+ (void)switcher { [[%c(SBUIController) sharedInstance] handleMenuDoubleTap]; }
@end

static void showBar() {
    CGRect s = [UIScreen mainScreen].bounds;
    hbWindow = [[HBWindow alloc] initWithFrame:s];
    hbWindow.windowLevel = UIWindowLevelAlert + 100;
    hbWindow.backgroundColor = [UIColor clearColor];
    hbWindow.rootViewController = [[UIViewController alloc] init];
    hbWindow.rootViewController.view.backgroundColor = [UIColor clearColor];

    UIView *touch = [[UIView alloc] initWithFrame:CGRectMake((s.size.width-160)/2, s.size.height-24, 160, 24)];
    UIView *bar = [[UIView alloc] initWithFrame:CGRectMake(13, 12, 134, 5)];
    bar.backgroundColor = [UIColor colorWithWhite:1 alpha:0.9];
    bar.layer.cornerRadius = 2.5;
    bar.layer.shadowColor = [UIColor blackColor].CGColor;
    bar.layer.shadowOpacity = 0.4;
    bar.layer.shadowRadius = 2;
    bar.layer.shadowOffset = CGSizeZero;
    [touch addSubview:bar];

    UITapGestureRecognizer *t1 = [[UITapGestureRecognizer alloc] initWithTarget:[HBHandler class] action:@selector(home)];
    UITapGestureRecognizer *t2 = [[UITapGestureRecognizer alloc] initWithTarget:[HBHandler class] action:@selector(switcher)];
    t2.numberOfTapsRequired = 2;
    [t1 requireGestureRecognizerToFail:t2];
    UISwipeGestureRecognizer *sw = [[UISwipeGestureRecognizer alloc] initWithTarget:[HBHandler class] action:@selector(home)];
    sw.direction = UISwipeGestureRecognizerDirectionUp;

    [touch addGestureRecognizer:t1];
    [touch addGestureRecognizer:t2];
    [touch addGestureRecognizer:sw];
    [hbWindow.rootViewController.view addSubview:touch];
    hbWindow.hidden = NO;
}

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)app {
    %orig;
    dispatch_async(dispatch_get_main_queue(), ^{ showBar(); });
}
%end
