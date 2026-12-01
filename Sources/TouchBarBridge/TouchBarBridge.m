#import "TouchBarBridge.h"
#import <objc/message.h>
#import <dlfcn.h>

static void *framework(void) {
    static void *handle; static dispatch_once_t once;
    dispatch_once(&once, ^{ handle = dlopen("/System/Library/PrivateFrameworks/DFRFoundation.framework/DFRFoundation", RTLD_LAZY); });
    return handle;
}
static void presence(NSString *identifier, BOOL visible) {
    void *handle = framework();
    if (!handle) return;
    void (*fn)(NSString *, BOOL) = dlsym(handle, "DFRElementSetControlStripPresenceForIdentifier");
    if (fn) fn(identifier, visible);
}
BOOL QBPresent(NSTouchBar *bar, NSString *identifier) {
    SEL sel = NSSelectorFromString(@"presentSystemModalTouchBar:systemTrayItemIdentifier:");
    if (![NSTouchBar respondsToSelector:sel]) return NO;
    @try {
        ((void (*)(id, SEL, id, id))objc_msgSend)(NSTouchBar.class, sel, bar, identifier);
        return YES;
    } @catch (NSException *exception) { return NO; }
}
void QBDismiss(NSTouchBar *bar) {
    SEL sel = NSSelectorFromString(@"dismissSystemModalTouchBar:");
    if ([NSTouchBar respondsToSelector:sel])
        ((void (*)(id, SEL, id))objc_msgSend)(NSTouchBar.class, sel, bar);
}
BOOL QBInstallTray(NSTouchBarItem *item, NSString *identifier) {
    SEL sel = NSSelectorFromString(@"addSystemTrayItem:");
    if (!framework() || ![NSTouchBarItem respondsToSelector:sel]) return NO;
    ((void (*)(id, SEL, id))objc_msgSend)(NSTouchBarItem.class, sel, item);
    presence(identifier, YES);
    return YES;
}
void QBRemoveTray(NSTouchBarItem *item, NSString *identifier) {
    presence(identifier, NO);
    SEL sel = NSSelectorFromString(@"removeSystemTrayItem:");
    if ([NSTouchBarItem respondsToSelector:sel])
        ((void (*)(id, SEL, id))objc_msgSend)(NSTouchBarItem.class, sel, item);
}
