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


#import "SvelteVisualizer.h"
#import "NSBezierPath+RoundedRect.h"
#import "KCKeycastrEvent.h"
#import "KCKeystroke.h"
#import "KCMouseEvent.h"
#import <math.h>

static const NSEventModifierFlags kSvelteModifiers = NSEventModifierFlagShift | NSEventModifierFlagControl | NSEventModifierFlagOption | NSEventModifierFlagCommand;

@implementation SvelteVisualizerFactory

-(NSString*) visualizerNibName
{
	return @"Svelte";
}

-(Class) visualizerClass
{
	return [SvelteVisualizer class];
}

-(NSString*) visualizerName
{
	return @"Svelte";
}

@end

@implementation SvelteVisualizerView {
    NSEventModifierFlags _flags;
	NSString *_displayedString;
	BOOL _usesGlass;
}

@synthesize usesGlass = _usesGlass;

-(void) drawRect:(NSRect)rect
{
	NSRect frame = self.bounds;
	[[NSColor clearColor] setFill];
	NSRectFill(frame);

	float oneQuarter = floorf(frame.size.width / 4);
    CGFloat modifierHeight = self.modifiersOnly ? frame.size.height : 30.0;

	if (_usesGlass) {
		// The system glass provides the surface; retain only subtle semantic
		// separators so modifier states remain easy to scan.
		[[[NSColor separatorColor] colorWithAlphaComponent:0.55] setStroke];
		NSBezierPath* separators = [NSBezierPath bezierPath];
		if (!self.modifiersOnly) {
            [separators moveToPoint:NSMakePoint(0, modifierHeight)];
            [separators lineToPoint:NSMakePoint(frame.size.width, modifierHeight)];
        }
		for (NSInteger column = 1; column < 4; column++) {
			[separators moveToPoint:NSMakePoint(oneQuarter * column, 0)];
			[separators lineToPoint:NSMakePoint(oneQuarter * column, modifierHeight)];
		}
		separators.lineWidth = 0.5;
		[separators stroke];
	} else {
		[[NSColor colorWithCalibratedWhite:0 alpha:0.85] setFill];
		NSBezierPath* bp = [NSBezierPath bezierPath];
		[bp appendRoundedRect:frame radius:16];
		[bp fill];
	}
	
	NSMutableParagraphStyle* ps = [[NSMutableParagraphStyle alloc] init];
    [ps setAlignment:NSTextAlignmentCenter];
	
	NSString* shiftKeyString = [NSString stringWithUTF8String:"\xe2\x87\xa7\x01"];
	NSString* controlKeyString = [NSString stringWithUTF8String:"\xe2\x8c\x83\x01"];
	NSString* altKeyString = [NSString stringWithUTF8String:"\xe2\x8c\xa5\x01"];
	NSString* commandKeyString = [NSString stringWithUTF8String:"\xe2\x8c\x98\x01"];
	NSColor *activeColor = _usesGlass ? NSColor.labelColor : NSColor.whiteColor;
	NSColor *inactiveColor = _usesGlass
		? [NSColor.secondaryLabelColor colorWithAlphaComponent:0.75]
		: [NSColor colorWithCalibratedWhite:1 alpha:0.5];

	NSSize size;
	NSMutableDictionary* attr = [NSMutableDictionary dictionaryWithObjectsAndKeys:
		(_usesGlass ? [NSFont systemFontOfSize:16 weight:NSFontWeightSemibold] : [NSFont boldSystemFontOfSize:16]), NSFontAttributeName,
		activeColor, NSForegroundColorAttributeName,
		[ps autorelease], NSParagraphStyleAttributeName,
        nil];
	// Give both the modifier row and typed characters a small amount of lift.
	// `shadowColor` adapts to the current appearance, keeping the text legible
	// over either light or dark system glass.
	NSShadow* shadow = [[[NSShadow alloc] init] autorelease];
	[shadow setShadowColor:(_usesGlass
		? [NSColor.shadowColor colorWithAlphaComponent:0.42]
		: NSColor.blackColor)];
	[shadow setShadowBlurRadius:(_usesGlass ? 2.5 : 2.0)];
	[shadow setShadowOffset:(_usesGlass ? NSMakeSize(0, -1) : NSMakeSize(2, -2))];
	[attr setObject:shadow forKey:NSShadowAttributeName];

    if (_flags & NSEventModifierFlagShift)
		[attr setObject:activeColor forKey:NSForegroundColorAttributeName];
	else
		[attr setObject:inactiveColor forKey:NSForegroundColorAttributeName];
	size = [shiftKeyString sizeWithAttributes:attr];
	[shiftKeyString drawInRect:NSMakeRect(0,(modifierHeight - size.height) / 2.0,oneQuarter,size.height) withAttributes:attr];

    if (_flags & NSEventModifierFlagControl)
		[attr setObject:activeColor forKey:NSForegroundColorAttributeName];
	else
		[attr setObject:inactiveColor forKey:NSForegroundColorAttributeName];
	size = [controlKeyString sizeWithAttributes:attr];
	[controlKeyString drawInRect:NSMakeRect(oneQuarter,(modifierHeight - size.height) / 2.0,oneQuarter,size.height) withAttributes:attr];

    if (_flags & NSEventModifierFlagOption)
		[attr setObject:activeColor forKey:NSForegroundColorAttributeName];
	else
		[attr setObject:inactiveColor forKey:NSForegroundColorAttributeName];
	size = [altKeyString sizeWithAttributes:attr];
	[altKeyString drawInRect:NSMakeRect(oneQuarter*2,(modifierHeight - size.height) / 2.0,oneQuarter,size.height) withAttributes:attr];

    if (_flags & NSEventModifierFlagCommand)
		[attr setObject:activeColor forKey:NSForegroundColorAttributeName];
	else
		[attr setObject:inactiveColor forKey:NSForegroundColorAttributeName];
	size = [commandKeyString sizeWithAttributes:attr];
	[commandKeyString drawInRect:NSMakeRect(oneQuarter*3,(modifierHeight - size.height) / 2.0,oneQuarter,size.height) withAttributes:attr];
	
	if (!self.modifiersOnly && _displayedString != nil)
	{
		[attr setObject:activeColor forKey:NSForegroundColorAttributeName];
		float fontSize = 48;
		[attr setObject:(_usesGlass ? [NSFont systemFontOfSize:fontSize weight:NSFontWeightMedium] : [NSFont systemFontOfSize:fontSize]) forKey:NSFontAttributeName];
		
		size = [_displayedString sizeWithAttributes:attr];
		while (size.width > frame.size.width - 10)
		{
			fontSize -= 1.0;
			[attr setObject:(_usesGlass ? [NSFont systemFontOfSize:fontSize weight:NSFontWeightMedium] : [NSFont systemFontOfSize:fontSize]) forKey:NSFontAttributeName];
			size = [_displayedString sizeWithAttributes:attr];
		}
		[_displayedString drawInRect:NSMakeRect(0,30+(frame.size.height-30 - size.height)/2.0,frame.size.width,size.height) withAttributes:attr];
	}
}

- (void)clearText
{
    [_displayedString release];
    _displayedString = nil;
    [self setNeedsDisplay:YES];
}

- (void)dealloc
{
    [_displayedString release];
    [super dealloc];
}

- (void)noteKeyEvent:(KCKeycastrEvent *)event
{
    if (self.modifiersOnly) return;
    if (_displayedString) {
        [_displayedString autorelease];
        _displayedString = [[_displayedString stringByAppendingString:[event convertToString]] retain];


        if (_displayedString.length > 6) {
            NSRange range = NSMakeRange(_displayedString.length - 6, 6);
            [_displayedString autorelease];
            _displayedString = [[_displayedString substringWithRange:range] retain];
        }
    }
    else {
        _displayedString = [[event convertToString] retain];
    }
	[self setNeedsDisplay:YES];
}

-(void) noteFlagsChanged:(NSEventModifierFlags)flags
{
    [_displayedString autorelease];
    _displayedString = nil;
    _flags = flags;
	[self setNeedsDisplay:YES];
}

@end


@interface SvelteVisualizer ()
- (void)readPreferences;
- (void)cancelPendingHide;
- (void)scheduleHide;
- (void)showForActivity;
- (void)fadeOutIfIdle;
@end

@implementation SvelteVisualizer {
    NSWindow *_visualizerWindow;
    SvelteVisualizerView *_visualizerView;
    id _preferencesObserver;
    NSTimer *_hideTimer;
    BOOL _displayAll;
    BOOL _modifiersOnly;
    BOOL _autoHide;
    BOOL _active;
    NSTimeInterval _hideDelay;
    NSEventModifierFlags _heldModifiers;
    NSEventMask _heldMouseButtons;
    NSUInteger _visibilityGeneration;
}

- (NSString *)visualizerName
{
    return @"Svelte";
}

- (id)init
{
    if (!(self = [super init])) return nil;

    NSRect r = NSMakeRect(10, 10, 200, 100);
    _visualizerWindow = [[NSWindow alloc] initWithContentRect:r
                                                    styleMask:NSWindowStyleMaskBorderless
                                                      backing:NSBackingStoreBuffered
                                                        defer:NO];
    _visualizerWindow.level = NSScreenSaverWindowLevel;
    _visualizerWindow.backgroundColor = NSColor.clearColor;
    _visualizerWindow.movableByWindowBackground = YES;
    [_visualizerWindow setFrameAutosaveName:@"svelte visualizerFrame"];
    [_visualizerWindow setFrameUsingName:@"svelte visualizerFrame"];
    _visualizerWindow.opaque = NO;
    _visualizerWindow.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces;

    _visualizerView = [[SvelteVisualizerView alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)];
    _visualizerView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    if (@available(macOS 26.0, *)) {
        NSGlassEffectView *glassView = [[[NSGlassEffectView alloc] initWithFrame:_visualizerView.bounds] autorelease];
        glassView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        glassView.style = NSGlassEffectViewStyleRegular;
        _visualizerView.usesGlass = YES;
        glassView.contentView = _visualizerView;
        _visualizerWindow.contentView = glassView;
    } else {
        _visualizerWindow.contentView = _visualizerView;
    }

    [self readPreferences];
    __weak typeof(self) weakSelf = self;
    _preferencesObserver = [[[NSNotificationCenter defaultCenter]
        addObserverForName:NSUserDefaultsDidChangeNotification
                    object:NSUserDefaults.standardUserDefaults
                     queue:NSOperationQueue.mainQueue
                usingBlock:^(NSNotification *notification) {
                    [weakSelf readPreferences];
                }] retain];
    return self;
}

- (void)dealloc
{
    if (_preferencesObserver) {
        [[NSNotificationCenter defaultCenter] removeObserver:_preferencesObserver];
        [_preferencesObserver release];
    }
    [self cancelPendingHide];
    [_visualizerWindow release];
    [_visualizerView release];
    [super dealloc];
}

- (void)readPreferences
{
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    BOOL displayAll = [defaults boolForKey:@"svelte.displayAll"];
    BOOL modifiersOnly = [defaults boolForKey:@"svelte.modifiersOnly"];
    BOOL autoHide = [defaults boolForKey:@"svelte.autoHide"];
    NSTimeInterval delay = [defaults doubleForKey:@"svelte.hideDelay"];
    delay = isfinite(delay) && delay > 0 ? MIN(10.0, MAX(0.5, delay)) : 2.0;
    BOOL changed = modifiersOnly != _modifiersOnly || autoHide != _autoHide || delay != _hideDelay;
    _displayAll = displayAll;
    if (modifiersOnly != _modifiersOnly) _heldMouseButtons = 0;
    _modifiersOnly = modifiersOnly;
    _autoHide = autoHide;
    _hideDelay = delay;
    _visualizerView.modifiersOnly = modifiersOnly;

    // Keep the top edge in place when collapsing or restoring the text area.
    NSRect frame = _visualizerWindow.frame;
    CGFloat height = modifiersOnly ? 36.0 : 100.0;
    frame.origin.y += frame.size.height - height;
    frame.size.height = height;
    if (!NSEqualRects(frame, _visualizerWindow.frame)) {
        [_visualizerWindow setFrame:frame display:YES];
    }
    if (@available(macOS 26.0, *)) {
        ((NSGlassEffectView *)_visualizerWindow.contentView).cornerRadius = modifiersOnly ? 18.0 : 22.0;
    }
    [_visualizerView setNeedsDisplay:YES];
    if (changed) {
        [_visualizerView clearText];
        if (_active) [self showForActivity];
    }
}

- (void)cancelPendingHide
{
    _visibilityGeneration++;
    [_hideTimer invalidate];
    [_hideTimer release];
    _hideTimer = nil;
}

- (void)scheduleHide
{
    [self cancelPendingHide];
    if (!_active || !_autoHide || _heldModifiers || (!_modifiersOnly && _heldMouseButtons)) return;
    __weak typeof(self) weakSelf = self;
    _hideTimer = [[NSTimer timerWithTimeInterval:_hideDelay repeats:NO block:^(NSTimer *timer) {
        [weakSelf fadeOutIfIdle];
    }] retain];
    [[NSRunLoop mainRunLoop] addTimer:_hideTimer forMode:NSRunLoopCommonModes];
}

- (void)showForActivity
{
    if (!_active) return;
    [self cancelPendingHide];
    _visualizerWindow.alphaValue = 1.0;
    _visualizerWindow.ignoresMouseEvents = NO;
    [_visualizerWindow orderFront:self];
    [self scheduleHide];
}

- (void)fadeOutIfIdle
{
    [self cancelPendingHide];
    if (!_active || !_autoHide || _heldModifiers || (!_modifiersOnly && _heldMouseButtons)) return;
    NSUInteger generation = _visibilityGeneration;
    __weak typeof(self) weakSelf = self;
    _visualizerWindow.ignoresMouseEvents = YES;
    [NSAnimationContext runAnimationGroup:^(NSAnimationContext *context) {
        context.duration = NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion ? 0.0 : 0.2;
        [[_visualizerWindow animator] setAlphaValue:0.0];
    } completionHandler:^{
        SvelteVisualizer *visualizer = weakSelf;
        if (!visualizer) return;
        if (generation != visualizer->_visibilityGeneration) {
            // Input or a preference change interrupted this fade.
            if (visualizer->_active && visualizer->_visualizerWindow.isVisible) {
                visualizer->_visualizerWindow.alphaValue = 1.0;
                visualizer->_visualizerWindow.ignoresMouseEvents = NO;
            }
            return;
        }
        [visualizer->_visualizerWindow orderOut:nil];
        [visualizer->_visualizerView clearText];
    }];
}

- (void)showVisualizer:(id)sender
{
    _active = YES;
    _heldModifiers = 0;
    _heldMouseButtons = 0;
    [_visualizerView noteFlagsChanged:0];
    if (_autoHide) {
        [self cancelPendingHide];
        [_visualizerWindow orderOut:self];
    } else {
        [self showForActivity];
    }
}

- (void)hideVisualizer:(id)sender
{
    _active = NO;
    [self cancelPendingHide];
    _heldModifiers = 0;
    _heldMouseButtons = 0;
    [_visualizerView noteFlagsChanged:0];
    [_visualizerWindow orderOut:self];
}

- (void)deactivateVisualizer:(id)sender
{
    [self hideVisualizer:sender];
}

- (void)noteKeyEvent:(KCKeystroke *)keystroke
{
    if (!_active || _modifiersOnly || (!_displayAll && !keystroke.isCommand)) return;
    _heldModifiers = keystroke.modifierFlags & kSvelteModifiers;
    [_visualizerView noteKeyEvent:keystroke];
    [self showForActivity];
}

- (void)noteKeyUpEvent:(KCKeystroke *)keystroke
{
    if (keystroke != nil) return;
    // The controller sends nil when switching apps to clear potentially stuck state.
    _heldModifiers = 0;
    _heldMouseButtons = 0;
    [_visualizerView noteFlagsChanged:0];
    if (_active && _visualizerWindow.isVisible) [self scheduleHide];
}

- (void)noteMouseEvent:(KCMouseEvent *)mouseEvent
{
    if (!_active || _modifiersOnly) return;
    NSEventMask down = NSEventMaskFromType(mouseEvent.type);
    NSEventMask up = 0;
    switch (mouseEvent.type) {
        case NSEventTypeLeftMouseUp: up = NSEventMaskLeftMouseDown; break;
        case NSEventTypeRightMouseUp: up = NSEventMaskRightMouseDown; break;
        case NSEventTypeOtherMouseUp: up = NSEventMaskOtherMouseDown; break;
        default: break;
    }
    _heldModifiers = mouseEvent.modifierFlags & kSvelteModifiers;
    if (down & (NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown | NSEventMaskOtherMouseDown)) {
        _heldMouseButtons |= down;
        [_visualizerView noteKeyEvent:mouseEvent];
        [self showForActivity];
    } else if (up && (_heldMouseButtons & up)) {
        _heldMouseButtons &= ~up;
        [_visualizerView noteFlagsChanged:mouseEvent.modifierFlags];
        [self scheduleHide];
    }
}

- (void)noteFlagsChanged:(NSEventModifierFlags)flags
{
    NSEventModifierFlags modifiers = flags & kSvelteModifiers;
    BOOL changed = modifiers != _heldModifiers;
    _heldModifiers = modifiers;
    [_visualizerView noteFlagsChanged:flags];
    if (!_active) return;
    if (changed && modifiers) [self showForActivity];
    else if (_visualizerWindow.isVisible) [self scheduleHide];
}

+ (NSDictionary<NSString *, NSObject *> *)visualizerDefaults
{
    return @{ @"svelte.displayAll": @YES,
              @"svelte.modifiersOnly": @NO,
              @"svelte.autoHide": @NO,
              @"svelte.hideDelay": @2.0 };
}

@end
