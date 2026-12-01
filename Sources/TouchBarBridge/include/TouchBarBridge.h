#import <AppKit/AppKit.h>
BOOL QBPresent(NSTouchBar *bar, NSString *identifier);
void QBDismiss(NSTouchBar *bar);
BOOL QBInstallTray(NSTouchBarItem *item, NSString *identifier);
void QBRemoveTray(NSTouchBarItem *item, NSString *identifier);
