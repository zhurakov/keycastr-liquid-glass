//	Copyright (c) 2009 Stephen Deken
//	Copyright (c) 2014-2024 Andrew Kitchen
//
//	All rights reserved.
//
//	Redistribution and use in source and binary forms, with or without modification,
//	are permitted provided that the following conditions are met:
//
//	*	Redistributions of source code must retain the above copyright notice, this
//		list of conditions and the following disclaimer.
//	*	Redistributions in binary form must reproduce the above copyright notice,
//		this list of conditions and the following disclaimer in the documentation
//		and/or other materials provided with the distribution.
//	*	Neither the name KeyCastr nor the names of its contributors may be used to
//		endorse or promote products derived from this software without specific
//		prior written permission.
//
//	THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
//	AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
//	WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
//	IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT,
//	INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
//	BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
//	DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF
//	LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
//	OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF
//	ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

#if !__has_feature(objc_arc)
#error "ARC is required for this file -- enable with -fobjc-arc"
#endif

#import "KCDefaultVisualizer.h"
#import "KCKeystroke.h"
#import "KCMouseEvent.h"
#import "NSBezierPath+RoundedRect.h"
#import "NSUserDefaults+Utility.h"


// TODO: seems this should be based on the font height, or shouldn't be needed at all
static const CGFloat kKCDefaultBezelHeight = 32.0;
static const CGFloat kKCDefaultBezelPadding = 10.0;

@interface KCDefaultVisualizerBezelView (GlassContent)
- (void)drawTextInRect:(NSRect)rect;
@end

@interface KCDefaultVisualizerWindow (GlassContent)
- (NSView *)bezelContentView;
@end

/// NSGlassEffectView owns the visual treatment. Keeping custom text drawing in
/// its content view preserves the visualizer's existing text layout while
/// allowing the system to place that text correctly inside the glass.
@interface KCDefaultVisualizerBezelContentView : NSView
@property (nonatomic, weak) KCDefaultVisualizerBezelView *bezelView;
@end

@implementation KCDefaultVisualizerBezelContentView

- (void)drawRect:(NSRect)rect
{
    [self.bezelView drawTextInRect:self.bounds];
}

@end


@implementation KCDefaultVisualizerFactory

-(NSString*) visualizerNibName
{
	return @"KCDefaultVisualizer";
}

-(Class) visualizerClass
{
	return [KCDefaultVisualizer class];
}

-(NSString*) visualizerName
{
	return @"Default";
}

@end


@implementation KCDefaultVisualizerPreferencesView

@synthesize commandKeysOnlyButton, allModifiedKeysButton, allKeysButton;

@end


@implementation KCDefaultVisualizer

@dynamic preferencesView;

- (instancetype)init
{
    if (!(self = [super init]))
        return nil;

    visualizerWindow = [[KCDefaultVisualizerWindow alloc] init];

    return self;
}

-(NSString*) visualizerName
{
	return @"Default";
}

-(void) awakeFromNib
{
    [super awakeFromNib];
    [self configureDisplayModeWithDefaults:NSUserDefaults.standardUserDefaults];
}

- (void)configureDisplayModeWithDefaults:(NSUserDefaults *)userDefaults
{
    if ([userDefaults boolForKey:@"default.commandKeysOnly"]) {
        _displayMode = KCDefaultVisualizerDisplayOptionCommandKeysOnly;
    } else if ([userDefaults boolForKey:@"default.allModifiedKeys"]) {
        _displayMode = KCDefaultVisualizerDisplayOptionAllModifiedKeys;
    } else {
        _displayMode = KCDefaultVisualizerDisplayOptionAllKeys;
    }
}

- (IBAction)preferencesViewDidSelectDisplayOption:(id)sender
{
    KCDefaultVisualizerDisplayOption mode = KCDefaultVisualizerDisplayOptionDefault;
    if (sender == self.preferencesView.commandKeysOnlyButton) {
        mode = KCDefaultVisualizerDisplayOptionCommandKeysOnly;
    }
    else if (sender == self.preferencesView.allModifiedKeysButton) {
        mode = KCDefaultVisualizerDisplayOptionAllModifiedKeys;
    }
    else if (sender == self.preferencesView.allKeysButton) {
        mode = KCDefaultVisualizerDisplayOptionAllKeys;
    }
    
    [self setDisplayMode:mode];
}

- (void)setDisplayMode:(KCDefaultVisualizerDisplayOption)mode
{
    _displayMode = mode;
    
    NSUserDefaults *userDefaults = [NSUserDefaults standardUserDefaults];
    [userDefaults setBool:(mode == KCDefaultVisualizerDisplayOptionCommandKeysOnly) forKey:@"default.commandKeysOnly"];
    [userDefaults setBool:(mode == KCDefaultVisualizerDisplayOptionAllModifiedKeys) forKey:@"default.allModifiedKeys"];
    [userDefaults setBool:(mode == KCDefaultVisualizerDisplayOptionAllKeys) forKey:@"default.allKeys"];
}

-(void) showVisualizer:(id)sender
{
	[visualizerWindow orderFront:self];
}

-(void) hideVisualizer:(id)sender
{
	[visualizerWindow orderOut:self];
}

-(void) deactivateVisualizer:(id)sender
{
	[visualizerWindow orderOut:self];
}

- (BOOL)shouldOnlyDisplayCommandKeys
{
    return _displayMode == KCDefaultVisualizerDisplayOptionCommandKeysOnly;
}

- (BOOL)shouldOnlyDisplayModifiedKeys
{
    return _displayMode == KCDefaultVisualizerDisplayOptionAllModifiedKeys;
}

- (void)noteKeyEvent:(KCKeystroke *)keystroke
{
    if (![keystroke isCommand] && [self shouldOnlyDisplayCommandKeys]) {
        return;
    }
    
    if (![keystroke isModified] && [self shouldOnlyDisplayModifiedKeys]) {
        return;
    }
    
    [visualizerWindow addKeystroke:keystroke];
}

- (void)noteMouseEvent:(KCMouseEvent *)mouseEvent
{
    [visualizerWindow addMouseEvent:mouseEvent];
}

- (void)noteFlagsChanged:(NSEventModifierFlags)flags
{
    // no-op; future option to display or otherwise react to bare modifier keypresses
}

+ (NSDictionary<NSString *, NSObject *> *)visualizerDefaults
{
    return @{ @"default.commandKeysOnly": @YES,
              @"default.fadeDelay": @2.0,
              @"default.fadeDuration": @0.2,
              @"default.fontSize": @16.0,
              @"default.keystrokeDelay": @0.5,
              @"default.bezelColor": [NSKeyedArchiver archivedDataWithRootObject:[NSColor colorWithCalibratedWhite:0 alpha:0.8]
                                                           requiringSecureCoding:NO
                                                                           error:NULL],
              @"default.textColor": [NSKeyedArchiver archivedDataWithRootObject:[NSColor colorWithCalibratedWhite:1 alpha:1]
                                                          requiringSecureCoding:NO
                                                                          error:NULL],
              @"default_displayModifiedCharacters": @NO,
    };
}

@end

static NSRect KC_defaultFrame(void) {
    CGFloat width = NSWidth(NSScreen.mainScreen.frame) - 2 * kKCDefaultBezelPadding;
    return NSMakeRect(kKCDefaultBezelPadding, kKCDefaultBezelPadding, width, kKCDefaultBezelHeight);
}

@implementation KCDefaultVisualizerWindow {
	BOOL _shouldResize;
	BOOL _dragging;
	NSView *_bezelContentView;
}

- (instancetype)init
{
    return [self initWithContentRect:KC_defaultFrame()
                           styleMask:NSWindowStyleMaskBorderless
                             backing:NSBackingStoreBuffered
                               defer:NO];
}

- (instancetype)initWithContentRect:(NSRect)contentRect styleMask:(NSWindowStyleMask)styleMask backing:(NSBackingStoreType)backing defer:(BOOL)defer
{
    if (!(self = [super initWithContentRect:contentRect styleMask:styleMask backing:backing defer:defer]))
        return nil;
    
    _runningAnimations = [[NSMutableArray alloc] init];

    // The container lets multiple fading keystroke cards blend as one system
    // glass group rather than as independent, competing effects.
    if (@available(macOS 26.0, *)) {
        NSGlassEffectContainerView *glassContainer = [[NSGlassEffectContainerView alloc] initWithFrame:self.contentView.bounds];
        glassContainer.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;

        _bezelContentView = [[NSView alloc] initWithFrame:glassContainer.bounds];
        _bezelContentView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        glassContainer.contentView = _bezelContentView;
        self.contentView = glassContainer;
    } else {
        _bezelContentView = self.contentView;
    }

    [self setFrameUsingName:@"KCBezelWindow default.bezelWindow" force:YES];
    [self setFrameAutosaveName:@"KCBezelWindow default.bezelWindow"];
    [self resizePreservingHeight:NO];
    
    CGFloat padding = 10;
    NSRect boundingRect = NSInsetRect([NSScreen mainScreen].frame, padding, padding);
    if (!NSPointInRect(self.frame.origin, boundingRect)) {
        NSLog(@"================> Out of range: %@", NSStringFromRect(self.frame));

        [self resetFrame];
    }
    
    [self setLevel:NSScreenSaverWindowLevel];
    [self setOpaque:NO];

    [self setBackgroundColor:[NSColor clearColor]];
    [self setAlphaValue:1];

    [self setMovableByWindowBackground:YES];
    [self setCollectionBehavior:NSWindowCollectionBehaviorCanJoinAllSpaces];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(applicationWillTerminate:)
                                                 name:NSApplicationWillTerminateNotification
                                               object:nil];
    return self;
}

- (NSView *)bezelContentView
{
    return _bezelContentView;
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    [self _suspendAnimations];
    [self resizePreservingHeight:NO];
    [self saveFrameUsingName:self.frameAutosaveName];
}

- (void)resizePreservingHeight:(BOOL)keepHeight {
    NSRect screenRect = self.screen ? self.screen.frame : NSScreen.mainScreen.frame;

    // Need to calculate a different width if our origin is dragged to a screen to the left
    CGFloat optimalWidth;
    if (NSMinX(self.frame) < NSMinX(self.screen.frame)) {
        optimalWidth = NSMinX(self.screen.frame) - NSMinX(self.frame) - kKCDefaultBezelPadding;
    } else {
        optimalWidth = fabs(NSMaxX(screenRect) - NSMinX(self.frame)) - kKCDefaultBezelPadding;
    }

    CGFloat height;
    if (keepHeight) {
        height = fmaxf(kKCDefaultBezelHeight, NSHeight(self.frame));
    } else {
        height = kKCDefaultBezelHeight;
    }

    NSRect frame = NSMakeRect(NSMinX(self.frame), NSMinY(self.frame), optimalWidth, height);
	[self setFrame:frame display:NO];
}

- (void)resetFrame {
    [self setFrame:KC_defaultFrame() display:NO];
}

- (void)abandonCurrentBezelView {
	_currentBezelView = nil;
}

-(void) _cancelLineBreak
{
	[NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(abandonCurrentBezelView) object:nil];
}

-(void) _scheduleLineBreak
{
	[self performSelector:@selector(abandonCurrentBezelView)
			   withObject:nil
			   afterDelay:[[NSUserDefaults standardUserDefaults] floatForKey:@"default.keystrokeDelay"]];
}

- (void)addMouseEvent:(KCMouseEvent *)mouseEvent
{
    if (NSEventMaskFromType(mouseEvent.type) & (NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown | NSEventMaskOtherMouseDown)) {
        [self abandonCurrentBezelView];
        [self appendString:[mouseEvent convertToString]];
    }
}

- (void)addKeystroke:(KCKeystroke *)keystroke
{
    [self _cancelLineBreak];

    if ([keystroke isCommand])
    {
        [self abandonCurrentBezelView];
    }

    [self appendString:[keystroke convertToString]];
}

- (void)appendString:(NSString *)string
{
	if (_currentBezelView == nil)
	{
        if (!(NSWidth(self.frame) > 0)) {
            NSLog(@"Fixing frame; width not greater than 0: %@", NSStringFromRect(self.frame));
            [self resetFrame];
        }

		NSColor *backgroundColor = [[NSUserDefaults standardUserDefaults] colorForKey:@"default.bezelColor"];
		_currentBezelView = [[KCDefaultVisualizerBezelView alloc] initWithMaxWidth:NSWidth(self.frame)
																			  text:string
																   backgroundColor:backgroundColor];
		[_currentBezelView setAutoresizingMask:NSViewMinYMargin];

        NSRect frame = self.frame;
        frame.size.height += 10 + _currentBezelView.frame.size.height;
		[self setFrame:frame display:YES animate:NO];

		[[self bezelContentView] addSubview:_currentBezelView];
	}
	else
	{
		[_currentBezelView appendString:string];
	}
    [self _scheduleLineBreak];
}

-(void) addRunningAnimation:(KCBezelAnimation*)animation
{
    [_runningAnimations addObject:animation];
    [self saveFrameUsingName:self.frameAutosaveName];

    if (_dragging)
		[animation stopAnimation];
}

-(void) removeRunningAnimation:(KCBezelAnimation*)animation
{
	[_runningAnimations removeObject:animation];
    [self saveFrameUsingName:self.frameAutosaveName];

    if (_runningAnimations.count == 0) {
        if (_shouldResize) {
            _shouldResize = NO;
            [self resizePreservingHeight:YES];
        }
    }
}

- (void)_suspendAnimations
{
	NSUInteger vc = [_runningAnimations count];
	int i;
	for (i = 0; i < vc; ++i)
	{
		NSAnimation* anim = [_runningAnimations objectAtIndex:i];
		[anim stopAnimation];
	}
}

- (void)_resumeAnimations
{
	NSUInteger vc = [_runningAnimations count];
	int i;
	for (i = 0; i < vc; ++i)
	{
		NSAnimation* anim = [_runningAnimations objectAtIndex:i];
		[anim startAnimation];
	}
}

- (void)mouseDown:(NSEvent*)theEvent
{
    _dragging = YES;
    [self _suspendAnimations];

    [super mouseDown:theEvent];
}

- (void)mouseUp:(NSEvent*)theEvent
{
    _dragging = NO;
    _shouldResize = YES;
    [self _resumeAnimations];

    [super mouseUp:theEvent];
}

@end


@implementation KCBezelAnimation

- (KCBezelAnimation *)initWithBezelView:(KCDefaultVisualizerBezelView*)bezelView
{
	if (!(self = [super init]))
		return nil;

    _bezelView = bezelView;

	return self;
}

-(void) fadeOutOverDuration:(NSTimeInterval)duration
{
	if ([self isAnimating])
		return;

	if (duration < 0.01)
	{
		// just do it immediately
		[self animationDidEnd:self];
		return;
	}

	[self setDelegate:self];
	[self setDuration:duration];
	[self setFrameRate:30];
	[self setAnimationCurve:NSAnimationLinear];
	[self setAnimationBlockingMode:NSAnimationNonblocking];
	[self startAnimation];
}

-(void) setCurrentProgress:(NSAnimationProgress)progress
{
	[super setCurrentProgress:progress];

	[_bezelView setAlphaValue:(1 - progress)];
	[_bezelView setNeedsDisplay:YES];
}

-(void) animationDidEnd:(NSAnimation*)anim
{
	CGFloat deltaY = [_bezelView frame].size.height + 10;
	KCDefaultVisualizerWindow* w = (KCDefaultVisualizerWindow*)[_bezelView window];
	[w removeRunningAnimation:self];
	[_bezelView removeFromSuperview];

	NSArray* a = [[w bezelContentView] subviews];
	NSUInteger vc = [a count];
	int i;
	for (i = 0; i < vc; ++i)
	{
		NSView* v = [a objectAtIndex:i];
		NSRect r = [v frame];
		r.origin.y += deltaY;
		[v setFrame:r];
	}

	NSRect r = [w frame];
	r.size.height -= deltaY;
	if (r.size.height < 0)
		r.size.height = 0;
	[w setFrame:r display:YES animate:NO];
}

@end


@implementation KCDefaultVisualizerBezelView

static const int kKCBezelBorder = 6;

- (id)initWithMaxWidth:(CGFloat)maxWidth text:(NSString *)string backgroundColor:(NSColor *)color
{
	if (!(self = [super initWithFrame:NSMakeRect(0, 0, maxWidth, kKCDefaultBezelHeight)]))
		return nil;

	_opacity = 1.0;

	_maxWidth = maxWidth;
	_backgroundColor = color;

    // macOS 26 supplies the real Liquid Glass material. The old custom bezel
    // remains as a fallback for installations running an earlier macOS.
    if (@available(macOS 26.0, *)) {
        NSGlassEffectView *glassView = [[NSGlassEffectView alloc] initWithFrame:self.bounds];
        glassView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        glassView.cornerRadius = 16.0;
        glassView.style = NSGlassEffectViewStyleRegular;

        KCDefaultVisualizerBezelContentView *contentView = [[KCDefaultVisualizerBezelContentView alloc] initWithFrame:glassView.bounds];
        contentView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        contentView.bezelView = self;
        glassView.contentView = contentView;

        _usesGlass = YES;
        _glassView = glassView;
        _glassContentView = contentView;
        [self addSubview:glassView];
    }

	_textStorage = [[NSTextStorage alloc] initWithString:string];
	_textContainer = [[NSTextContainer alloc] initWithContainerSize:NSMakeSize(_maxWidth-kKCBezelBorder*2, FLT_MAX)];
	_layoutManager = [[NSLayoutManager alloc] init];
	[_layoutManager addTextContainer:_textContainer];
	[_textStorage addLayoutManager:_layoutManager];
	[_textStorage setAttributes:[self attributes] range:NSMakeRange(0, [_textStorage length])];

	[self setAutoresizingMask:NSViewMinYMargin];

	[self maybeResize];
	[self scheduleFadeOut];

	return self;
}

-(void) scheduleFadeOut
{
	NSTimeInterval fadeDelay = [[NSUserDefaults standardUserDefaults] floatForKey:@"default.fadeDelay"];
	if (fadeDelay == 0)
		fadeDelay = 2;
	SEL fadeOutSelector = @selector(beginFadeOut:);
	[NSObject cancelPreviousPerformRequestsWithTarget:self selector:fadeOutSelector object:nil];
	[self performSelector:fadeOutSelector withObject:nil afterDelay:fadeDelay];
}

-(void) beginFadeOut:(id)sender
{
	KCDefaultVisualizerWindow *window = (KCDefaultVisualizerWindow *)[self window];
	KCBezelAnimation *animation = [[KCBezelAnimation alloc] initWithBezelView:self];
	[animation fadeOutOverDuration:[[NSUserDefaults standardUserDefaults] floatForKey:@"default.fadeDuration"]];
	[window addRunningAnimation:animation];
}

-(NSDictionary*) attributes
{
	NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
	NSColor* c = _usesGlass ? NSColor.labelColor : [ud colorForKey:@"default.textColor"];
	return [NSDictionary dictionaryWithObjectsAndKeys:
		[NSFont systemFontOfSize:[ud floatForKey:@"default.fontSize"]], NSFontAttributeName,
		[c colorWithAlphaComponent:(_usesGlass ? [c alphaComponent] : _opacity * [c alphaComponent])], NSForegroundColorAttributeName,
		nil];
}

-(void) setAlphaValue:(float)opacity
{
	_opacity = opacity;
	[_textStorage setAttributes:[self attributes] range:NSMakeRange(0, [_textStorage length])];
	if (_usesGlass) {
		_glassView.alphaValue = opacity;
		[_glassContentView setNeedsDisplay:YES];
	}
}

-(void) drawRect:(NSRect)r
{
	NSRect frame = [self bounds];

	if (!_usesGlass) {
		NSBezierPath *bgPath = [NSBezierPath bezierPath];
		[bgPath appendRoundedRect:frame radius:16];

		[[_backgroundColor colorWithAlphaComponent:_opacity * [_backgroundColor alphaComponent]] setFill];
		[bgPath fill];
		[self drawTextInRect:frame];
	}

}


- (void)drawTextInRect:(NSRect)frame
{
	[_layoutManager drawGlyphsForGlyphRange:NSMakeRange(0,[_textStorage length]) atPoint:NSMakePoint(kKCBezelBorder, kKCBezelBorder)];
}

-(void) maybeResize
{
	NSRect frame = [self frame];
	[_layoutManager glyphRangeForTextContainer:_textContainer];
	NSSize size = [_layoutManager usedRectForTextContainer:_textContainer].size;
	size.width += kKCBezelBorder * 2;
	size.height += kKCBezelBorder * 2;
	if (frame.size.width != size.width || frame.size.height != size.height)
	{
		[self setFrameSize:size];
		if (size.height != frame.size.height)
		{
			float deltaY = size.height - frame.size.height;
			KCDefaultVisualizerWindow* w = (KCDefaultVisualizerWindow *)self.window;
			NSArray* a = [[w bezelContentView] subviews];
			NSUInteger vc = [a count];
			int i;
			for (i = 0; i < vc; ++i)
			{
				NSView* v = [a objectAtIndex:i];
				if (v == self) continue;
				NSRect f = [v frame];
				if (f.origin.y > frame.origin.y)
					f.origin.y += deltaY;
			}
			NSRect r = [w frame];
			r.size.height += deltaY;
			[self setAutoresizingMask:NSViewMaxYMargin];
			[w setFrame:r display:YES];
			[self setAutoresizingMask:NSViewMinYMargin];
		}
	}
}

-(void) appendString:(NSString*)t
{
	[self scheduleFadeOut];
	[_textStorage appendAttributedString:[[NSAttributedString alloc] initWithString:t]];
	[_textStorage setAttributes:[self attributes] range:NSMakeRange(0, [_textStorage length])];
	[self maybeResize];
	[_glassContentView setNeedsDisplay:YES];
	[self setNeedsDisplay:YES];
}

-(BOOL) isFlipped
{
	return YES;
}

@end
