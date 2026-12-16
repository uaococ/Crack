#import "StatusBar.h"
#import "Hotd0gShim.h"
#import "../Gestalt/bad_query.h"
#import "../Gestalt/worse_query.h"
#import "../Gestalt/pathleak.h"
#import "../Gestalt/CSStoreResolver.h"
#import "../Gestalt/MGImageReader.h"
#import <Foundation/Foundation.h>
#import <CoreFoundation/CoreFoundation.h>

typedef struct CF_BRIDGED_TYPE(id) __SecTask *SecTaskRef;

SecTaskRef _Nullable SecTaskCreateFromSelf(CFAllocatorRef _Nullable allocator) CF_RETURNS_RETAINED;

CFTypeRef _Nullable SecTaskCopyValueForEntitlement(SecTaskRef _Nonnull task, CFStringRef _Nonnull entitlement, CFErrorRef _Nullable * _Nullable error) CF_RETURNS_RETAINED;

@interface LSApplicationWorkspace : NSObject
+ (instancetype)defaultWorkspace;
- (bool)openApplicationWithBundleID:(NSString*)bundleID;
@end
