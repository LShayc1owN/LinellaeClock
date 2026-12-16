// Isolated to the extension process. Based on the descriptor technique described by
// https://github.com/pookjw/ClearAndBlurredWidgets . No system files are modified.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <os/log.h>

@protocol LinellaeClockDescriptor <NSObject>
@property (nonatomic, readonly) NSString *kind;
@property (nonatomic) BOOL backgroundRemovable;
@property (nonatomic) BOOL transparent;
@property (nonatomic) BOOL supportsVibrantContent;
@property (nonatomic) NSUInteger preferredBackgroundStyle;
@end

// Replace just our descriptor while preserving all other WidgetKit fields, including
// the AppIntent configuration. Don't assume a fixed list of keys in the result.
@interface LinellaeClockBlur : NSObject <NSKeyedArchiverDelegate>
@property (nonatomic) BOOL replaced;
@end

typedef void (^DescriptorReply)(id);
static void (*fetchOriginal)(id, SEL, DescriptorReply);

@implementation LinellaeClockBlur

- (id)archiver:(NSKeyedArchiver *)archiver willEncodeObject:(id)object {
    Class descriptorClass = NSClassFromString(@"CHSWidgetDescriptor");
    if (self.replaced || !descriptorClass || ![object isKindOfClass:descriptorClass] ||
        ![object respondsToSelector:@selector(kind)] ||
        ![[(id<LinellaeClockDescriptor>)object kind] isEqualToString:@"LinellaeClock"] ||
        ![object respondsToSelector:@selector(mutableCopyWithZone:)]) {
        return object;
    }
    id<LinellaeClockDescriptor> copy = [object mutableCopy];
    if (!copy || ![copy respondsToSelector:@selector(setPreferredBackgroundStyle:)] ||
        ![copy respondsToSelector:@selector(setBackgroundRemovable:)] ||
        ![copy respondsToSelector:@selector(setTransparent:)]) {
        return object;
    }
    copy.backgroundRemovable = YES;
    copy.transparent = YES;
    if ([copy respondsToSelector:@selector(setSupportsVibrantContent:)]) {
        copy.supportsVibrantContent = YES;
    }
    copy.preferredBackgroundStyle = 2; // WidgetBackgroundStyle.blur
    self.replaced = YES;
    return copy;
}

static id resultWithBlur(id result) {
    @try {
        Class cls = NSClassFromString(@"WidgetKit.DescriptorFetchResult");
        if (!cls || ![result isMemberOfClass:cls] ||
            ![result respondsToSelector:@selector(encodeWithCoder:)] ||
            ![cls instancesRespondToSelector:@selector(initWithCoder:)]) return result;

        LinellaeClockBlur *delegate = [LinellaeClockBlur new];
        NSKeyedArchiver *writer = [[NSKeyedArchiver alloc] initRequiringSecureCoding:YES];
        writer.delegate = delegate;
        [result encodeWithCoder:writer];
        [writer finishEncoding];
        if (!delegate.replaced || writer.error) return result;

        NSError *error = nil;
        NSKeyedUnarchiver *reader = [[NSKeyedUnarchiver alloc] initForReadingFromData:writer.encodedData error:&error];
        if (!reader || error) return result;
        reader.requiresSecureCoding = YES;
        reader.decodingFailurePolicy = NSDecodingFailurePolicySetErrorAndReturn;
        id replacement = [[cls alloc] initWithCoder:reader];
        [reader finishDecoding];
        if (reader.error || ![replacement isMemberOfClass:cls]) return result;
        return replacement;
    } @catch (NSException *exception) {
        os_log_error(OS_LOG_DEFAULT, "LinellaeClock: using default background (%{public}@)", exception.name);
        return result;
    }
}

static void fetchWithBlur(id server, SEL selector, DescriptorReply reply) {
    if (!reply) {
        fetchOriginal(server, selector, nil);
        return;
    }
    fetchOriginal(server, selector, ^(id result) {
        reply(resultWithBlur(result));
    });
}

+ (void)load {
    Class server = objc_lookUpClass("_TtCC9WidgetKit24WidgetExtensionXPCServer14ExportedObject");
    if (!server) return;
    SEL selector = NSSelectorFromString(@"getAllCurrentDescriptorsWithCompletion:");
    Method method = class_getInstanceMethod(server, selector);
    if (!method || method_getNumberOfArguments(method) != 3) return;
    char arg[8], ret[8];
    method_getArgumentType(method, 2, arg, sizeof(arg));
    method_getReturnType(method, ret, sizeof(ret));
    if (strcmp(arg, "@?") != 0 || strcmp(ret, "v") != 0) return;
    fetchOriginal = (void (*)(id, SEL, DescriptorReply))method_getImplementation(method);
    if (fetchOriginal) class_replaceMethod(server, selector, (IMP)fetchWithBlur, method_getTypeEncoding(method));
}
@end
