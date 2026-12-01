#import <XCTest/XCTest.h>
#import "KCVisualizer.h"
#import "KCKeystroke.h"

@interface SvelteVisualizerTests : XCTestCase
@property (nonatomic, strong) id<KCVisualizer> visualizer;
@property (nonatomic, strong) NSDictionary *savedDefaults;
@end

@implementation SvelteVisualizerTests

- (NSArray<NSString *> *)preferenceKeys {
    return @[@"svelte.displayAll", @"svelte.modifiersOnly", @"svelte.autoHide", @"svelte.hideDelay"];
}

- (void)setUp {
    [super setUp];
    NSMutableDictionary *saved = [NSMutableDictionary dictionary];
    for (NSString *key in self.preferenceKeys) {
        saved[key] = [NSUserDefaults.standardUserDefaults objectForKey:key] ?: NSNull.null;
    }
    self.savedDefaults = saved;
    NSDictionary *defaults = @{@"svelte.displayAll": @YES, @"svelte.modifiersOnly": @NO,
                               @"svelte.autoHide": @NO, @"svelte.hideDelay": @0.5};
    for (NSString *key in defaults) [NSUserDefaults.standardUserDefaults setObject:defaults[key] forKey:key];
    [KCVisualizer loadPluginsFromDirectory:[[NSBundle bundleForClass:self.class] builtInPlugInsPath]];
    self.visualizer = [KCVisualizer visualizerWithName:@"Svelte"];
    XCTAssertNotNil(self.visualizer);
    [self.visualizer showVisualizer:nil];
}

- (void)tearDown {
    [self.visualizer deactivateVisualizer:nil];
    self.visualizer = nil;
    [KCVisualizer unloadPlugins];
    for (NSString *key in self.savedDefaults) {
        id value = self.savedDefaults[key];
        if (value == NSNull.null) [NSUserDefaults.standardUserDefaults removeObjectForKey:key];
        else [NSUserDefaults.standardUserDefaults setObject:value forKey:key];
    }
    [super tearDown];
}

- (NSWindow *)window {
    return [(id)self.visualizer valueForKey:@"visualizerWindow"];
}

- (NSView *)overlay {
    return [(id)self.visualizer valueForKey:@"visualizerView"];
}

- (void)setPreference:(NSString *)key value:(id)value {
    [NSUserDefaults.standardUserDefaults setObject:value forKey:key];
    [[NSNotificationCenter defaultCenter] postNotificationName:NSUserDefaultsDidChangeNotification
                                                      object:NSUserDefaults.standardUserDefaults];
}

- (void)waitForInterval:(NSTimeInterval)interval {
    XCTestExpectation *expectation = [self expectationWithDescription:@"Run the main loop"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(interval * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [expectation fulfill];
    });
    [self waitForExpectations:@[expectation] timeout:interval + 2.0];
}

- (void)waitUntilHidden {
    NSPredicate *predicate = [NSPredicate predicateWithBlock:^BOOL(NSWindow *window, NSDictionary *bindings) {
        return !window.isVisible;
    }];
    XCTNSPredicateExpectation *expectation = [[XCTNSPredicateExpectation alloc] initWithPredicate:predicate object:self.window];
    [self waitForExpectations:@[expectation] timeout:2.5];
}

- (void)typeKey {
    NSEvent *event = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0
                                   timestamp:0 windowNumber:0 context:nil characters:@"a"
                  charactersIgnoringModifiers:@"a" isARepeat:NO keyCode:0];
    [self.visualizer noteKeyEvent:[KCKeystroke eventWithNSEvent:event]];
}

- (void)testDefaultPanelRemainsVisible {
    XCTAssertEqualWithAccuracy(self.window.frame.size.height, 100, 0.1);
    [self typeKey];
    [self waitForInterval:0.9];
    XCTAssertTrue(self.window.isVisible);
}

- (void)testCompactModePreservesTopEdgeAndClearsText {
    [self typeKey];
    CGFloat top = NSMaxY(self.window.frame);
    [self setPreference:@"svelte.modifiersOnly" value:@YES];
    XCTAssertEqualWithAccuracy(self.window.frame.size.height, 36, 0.1);
    XCTAssertEqualWithAccuracy(NSMaxY(self.window.frame), top, 0.1);
    [self typeKey];
    XCTAssertNil([self.overlay valueForKey:@"displayedString"]);
    [self setPreference:@"svelte.modifiersOnly" value:@NO];
    XCTAssertEqualWithAccuracy(self.window.frame.size.height, 100, 0.1);
    XCTAssertEqualWithAccuracy(NSMaxY(self.window.frame), top, 0.1);
}

- (void)testAutoHideClearsTextAndTypingShowsPanelAgain {
    [self setPreference:@"svelte.autoHide" value:@YES];
    [self typeKey];
    XCTAssertTrue(self.window.isVisible);
    [self waitUntilHidden];
    XCTAssertNil([self.overlay valueForKey:@"displayedString"]);
    [self typeKey];
    XCTAssertTrue(self.window.isVisible);
    XCTAssertEqualWithAccuracy(self.window.alphaValue, 1, 0.01);
    XCTAssertFalse(self.window.ignoresMouseEvents);
}

- (void)testCompactPanelWaitsForModifierAndStaysVisibleWhileHeld {
    [self setPreference:@"svelte.modifiersOnly" value:@YES];
    [self setPreference:@"svelte.autoHide" value:@YES];
    [self.visualizer showVisualizer:nil];
    XCTAssertFalse(self.window.isVisible);
    [self typeKey];
    XCTAssertFalse(self.window.isVisible);
    [self.visualizer noteFlagsChanged:NSEventModifierFlagOption];
    [self waitForInterval:0.9];
    XCTAssertTrue(self.window.isVisible);
    [self.visualizer noteFlagsChanged:0];
    [self waitUntilHidden];
}

- (void)testFurtherInputRestartsHideDelay {
    [self setPreference:@"svelte.autoHide" value:@YES];
    [self typeKey];
    [self waitForInterval:0.35];
    [self typeKey];
    [self waitForInterval:0.35];
    XCTAssertTrue(self.window.isVisible);
    XCTAssertEqualWithAccuracy(self.window.alphaValue, 1, 0.01);
    [self waitUntilHidden];
}

- (void)testInputDuringFadeCancelsHiding {
    [self setPreference:@"svelte.autoHide" value:@YES];
    [self typeKey];
    [self waitForInterval:0.55];
    [self typeKey];
    [self waitForInterval:0.25];
    XCTAssertTrue(self.window.isVisible);
    XCTAssertEqualWithAccuracy(self.window.alphaValue, 1, 0.01);
    XCTAssertFalse(self.window.ignoresMouseEvents);
}

- (void)testDisablingAutoHideCancelsPendingHide {
    [self setPreference:@"svelte.autoHide" value:@YES];
    [self typeKey];
    [self setPreference:@"svelte.autoHide" value:@NO];
    [self waitForInterval:0.9];
    XCTAssertTrue(self.window.isVisible);
}

- (void)testDeactivationPreventsInputAndTimersFromReopeningPanel {
    [self setPreference:@"svelte.autoHide" value:@YES];
    [self typeKey];
    [self.visualizer deactivateVisualizer:nil];
    [self typeKey];
    [self.visualizer noteFlagsChanged:NSEventModifierFlagCommand];
    [self waitForInterval:0.9];
    XCTAssertFalse(self.window.isVisible);
}

- (void)testPreferencesBindingsUpdateCompactMode {
    NSButton *compact = nil;
    for (NSView *view in self.visualizer.preferencesView.subviews) {
        if ([view isKindOfClass:NSButton.class] && [((NSButton *)view).title hasPrefix:@"Modifiers only"]) {
            compact = (NSButton *)view;
        }
    }
    XCTAssertNotNil(compact);
    [compact performClick:nil];
    [self waitForInterval:0.1];
    XCTAssertTrue([NSUserDefaults.standardUserDefaults boolForKey:@"svelte.modifiersOnly"]);
    XCTAssertEqualWithAccuracy(self.window.frame.size.height, 36, 0.1);
}

@end
