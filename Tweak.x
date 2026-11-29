#import <UIKit/UIKit.h>
#import <UIKit/UIGestureRecognizerSubclass.h>

@interface SBLockScreenManager : NSObject
+ (instancetype)sharedInstance;
- (void)lockScreenViewControllerRequestsUnlock;
- (BOOL)unlockUIFromSource:(int)arg1 withOptions:(id)arg2;
- (BOOL)isUILocked;
@end

@interface CSMainPageView : UIView <UIGestureRecognizerDelegate>
@end

@interface SBUICallToActionLabel : UIView
@end

// Sukuriame nuosavą lėto dvigubo paspaudimo atpažintuvą
@interface SlowDoubleTapGestureRecognizer : UIGestureRecognizer
@property (nonatomic, assign) NSTimeInterval maxTapInterval;
@property (nonatomic, assign) CGFloat maxTapDistance;
@end

@implementation SlowDoubleTapGestureRecognizer {
    NSTimeInterval _lastTapTime;
    CGPoint _lastTapLocation;
    CGPoint _touchStartLocation;
}

- (instancetype)initWithTarget:(id)target action:(SEL)action {
    self = [super initWithTarget:target action:action];
    if (self) {
        _maxTapInterval = 0.8; // Maksimalus laikas tarp paspaudimų (sekundėmis)
        _maxTapDistance = 45.0; // Maksimalus atstumas tarp paspaudimų (pikseliais)
        self.cancelsTouchesInView = NO;
        self.delaysTouchesBegan = NO;
        self.delaysTouchesEnded = NO;
    }
    return self;
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [super touchesBegan:touches withEvent:event];
    if (touches.count != 1) {
        self.state = UIGestureRecognizerStateFailed;
        return;
    }
    UITouch *touch = [touches anyObject];
    _touchStartLocation = [touch locationInView:self.view];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [super touchesEnded:touches withEvent:event];
    if (touches.count != 1) return;

    UITouch *touch = [touches anyObject];
    CGPoint currentLocation = [touch locationInView:self.view];

    // Patikriname, ar pirštas nepajudėjo per daug (kad nesuveiktų braukiant/swipe)
    CGFloat moveDistance = hypot(currentLocation.x - _touchStartLocation.x, currentLocation.y - _touchStartLocation.y);
    if (moveDistance > 15.0) {
        _lastTapTime = 0;
        self.state = UIGestureRecognizerStateFailed;
        return;
    }

    NSTimeInterval currentTime = touch.timestamp;
    NSTimeInterval timeDiff = currentTime - _lastTapTime;
    CGFloat tapDistance = hypot(currentLocation.x - _lastTapLocation.x, currentLocation.y - _lastTapLocation.y);

    if (timeDiff > 0 && timeDiff <= self.maxTapInterval && tapDistance <= self.maxTapDistance) {
        _lastTapTime = 0;
        self.state = UIGestureRecognizerStateRecognized; // Suveikė!
    } else {
        _lastTapTime = currentTime;
        _lastTapLocation = currentLocation;
        self.state = UIGestureRecognizerStateFailed; // Laukiame antro paspaudimo
    }
}

@end

%hook CSMainPageView

- (void)didMoveToWindow {
    %orig;

    UIWindow *window = self.window;
    if (!window) return;

    BOOL hasDoubleTap = NO;
    for (UIGestureRecognizer *gr in window.gestureRecognizers) {
        if ([gr isKindOfClass:[SlowDoubleTapGestureRecognizer class]]) {
            hasDoubleTap = YES;
            break;
        }
    }

    if (!hasDoubleTap) {
        SlowDoubleTapGestureRecognizer *doubleTap =
            [[SlowDoubleTapGestureRecognizer alloc] initWithTarget:self
                                                            action:@selector(handleDoubleTapUnlock:)];
        doubleTap.delegate = (id<UIGestureRecognizerDelegate>)self;
        [window addGestureRecognizer:doubleTap];
    }
}

%new
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES;
}

%new
- (void)handleDoubleTapUnlock:(SlowDoubleTapGestureRecognizer *)sender {
    if (sender.state != UIGestureRecognizerStateRecognized) return;

    SBLockScreenManager *manager = [%c(SBLockScreenManager) sharedInstance];
    if (!manager) return;

    if ([manager respondsToSelector:@selector(isUILocked)] && ![manager isUILocked]) {
        return;
    }

    if ([manager respondsToSelector:@selector(lockScreenViewControllerRequestsUnlock)]) {
        [manager lockScreenViewControllerRequestsUnlock];
    } else {
        [manager unlockUIFromSource:0 withOptions:nil];
    }
}

%end

%hook SBUICallToActionLabel

- (void)didMoveToWindow {
    %orig;
    self.hidden = YES;
}

- (void)layoutSubviews {
    %orig;
    self.hidden = YES;
}

%end
