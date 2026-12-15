// DLRedirect.m — original URL redirection dylib for Dragalia-style CDN.
// Pure Objective-C, ARC, zero third-party dependencies (Foundation + objc/runtime).
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <dispatch/dispatch.h>

static NSString *DLMapHost(NSString *host) {
    if (host.length == 0) return nil;
    NSString *h = [host lowercaseString];
    if ([h isEqualToString:@"minty.sbs"] ||
        [h isEqualToString:@"cdn.minty.sbs"] ||
        [h isEqualToString:@"dragalialost.akamaized.net"]) return @"dlcdn.821891.xyz";
    if ([h isEqualToString:@"baas.lukefz.xyz"]) return @"baas.821891.xyz";
    return nil;
}

static NSURL *DLRewriteURL(NSURL *url) {
    if (url == nil || url.host.length == 0) return url;
    NSString *nh = DLMapHost(url.host);
    if (nh == nil) return url;                       // miss -> same pointer, zero cost
    NSURLComponents *c = [NSURLComponents componentsWithURL:url resolvingAgainstBaseURL:YES];
    if (c == nil) return url;
    c.scheme = @"https";
    c.host = nh;
    return c.URL ?: url;
}

static NSURLRequest *DLRewriteRequest(NSURLRequest *req) {
    if (req == nil) return req;
    NSURL *nu = DLRewriteURL(req.URL);
    if (nu == req.URL) return req;                    // miss -> same pointer
    NSMutableURLRequest *m = [req mutableCopy];
    m.URL = nu;
    [m setValue:nil forHTTPHeaderField:@"Host"];      // drop stale Host header
    return m;
}

// Claim each Method pointer exactly once -> no double-swizzle, no infinite recursion.
static BOOL DLClaimMethod(Method m) {
    static NSMutableSet *seen;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ seen = [NSMutableSet set]; });
    if (m == NULL) return NO;
    NSValue *v = [NSValue valueWithPointer:m];
    if ([seen containsObject:v]) return NO;
    [seen addObject:v];
    return YES;
}

// ---- request-arg swizzlers -------------------------------------------------
static void DLSwizzleReq1(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURLRequest *r) {
        return ((id (*)(id, SEL, NSURLRequest *))orig)(s, sel, DLRewriteRequest(r));
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleReqData1(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURLRequest *r, NSData *d) {
        return ((id (*)(id, SEL, NSURLRequest *, NSData *))orig)(s, sel, DLRewriteRequest(r), d);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleReqFile1(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURLRequest *r, NSURL *f) {
        return ((id (*)(id, SEL, NSURLRequest *, NSURL *))orig)(s, sel, DLRewriteRequest(r), f);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleReqData2(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURLRequest *r, NSData *d, void (^h)(NSData *, NSURLResponse *, NSError *)) {
        return ((id (*)(id, SEL, NSURLRequest *, NSData *, void (^)(NSData *, NSURLResponse *, NSError *)))orig)(s, sel, DLRewriteRequest(r), d, h);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleReqFile2(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURLRequest *r, NSURL *f, void (^h)(NSData *, NSURLResponse *, NSError *)) {
        return ((id (*)(id, SEL, NSURLRequest *, NSURL *, void (^)(NSData *, NSURLResponse *, NSError *)))orig)(s, sel, DLRewriteRequest(r), f, h);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleReqCbData(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURLRequest *r, void (^h)(NSData *, NSURLResponse *, NSError *)) {
        return ((id (*)(id, SEL, NSURLRequest *, void (^)(NSData *, NSURLResponse *, NSError *)))orig)(s, sel, DLRewriteRequest(r), h);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleReqCbDown(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURLRequest *r, void (^h)(NSURL *, NSURLResponse *, NSError *)) {
        return ((id (*)(id, SEL, NSURLRequest *, void (^)(NSURL *, NSURLResponse *, NSError *)))orig)(s, sel, DLRewriteRequest(r), h);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}

// ---- url-arg swizzlers -----------------------------------------------------
static void DLSwizzleURL1(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURL *u) {
        return ((id (*)(id, SEL, NSURL *))orig)(s, sel, DLRewriteURL(u));
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleURLCbData(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURL *u, void (^h)(NSData *, NSURLResponse *, NSError *)) {
        return ((id (*)(id, SEL, NSURL *, void (^)(NSData *, NSURLResponse *, NSError *)))orig)(s, sel, DLRewriteURL(u), h);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleURLCbDown(Class cls, SEL sel) {
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURL *u, void (^h)(NSURL *, NSURLResponse *, NSError *)) {
        return ((id (*)(id, SEL, NSURL *, void (^)(NSURL *, NSURLResponse *, NSError *)))orig)(s, sel, DLRewriteURL(u), h);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}

// ---- NSURLRequest class factories + NSMutableURLRequest ----
// NOTE: never swizzle init* methods with imp_implementationWithBlock under ARC:
// they follow the ns_consumes_self / +1 return convention which a plain block
// does not honour -> over-release / crash. Class factory methods return +0 and
// are fully block-compatible, so we redirect them instead.
static void DLSwizzleClassReq1(Class cls, SEL sel) {
    if (cls == Nil) return;
    Method m = class_getClassMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURL *u) {
        return ((id (*)(id, SEL, NSURL *))orig)(s, sel, DLRewriteURL(u));
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleClassReq3(Class cls, SEL sel) {
    if (cls == Nil) return;
    Method m = class_getClassMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^id(id s, NSURL *u, NSURLRequestCachePolicy p, NSTimeInterval t) {
        return ((id (*)(id, SEL, NSURL *, NSURLRequestCachePolicy, NSTimeInterval))orig)(s, sel, DLRewriteURL(u), p, t);
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}
static void DLSwizzleSetURL(Class cls) {
    if (cls == Nil) return;
    SEL sel = @selector(setURL:);
    Method m = class_getInstanceMethod(cls, sel); if (!DLClaimMethod(m)) return;
    IMP orig = method_getImplementation(m);
    id blk = ^void(id s, NSURL *u) {
        ((void (*)(id, SEL, NSURL *))orig)(s, sel, DLRewriteURL(u));
    };
    method_setImplementation(m, imp_implementationWithBlock(blk));
}

__attribute__((constructor)) static void DLRedirectInit(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSLog(@"[DLRedirect] loaded -> cdn=dlcdn.821891.xyz baas=baas.821891.xyz");
        Class classes[2]; int n = 0;
        Class c1 = objc_getClass("NSURLSession");          if (c1) classes[n++] = c1;
        Class c2 = objc_getClass("__NSURLSessionLocal");   if (c2) classes[n++] = c2;
        for (int i = 0; i < n; i++) {
            Class c = classes[i];
            DLSwizzleReq1(c, @selector(dataTaskWithRequest:));
            DLSwizzleReqCbData(c, @selector(dataTaskWithRequest:completionHandler:));
            DLSwizzleReq1(c, @selector(downloadTaskWithRequest:));
            DLSwizzleReqCbDown(c, @selector(downloadTaskWithRequest:completionHandler:));
            DLSwizzleReqData1(c, @selector(uploadTaskWithRequest:fromData:));
            DLSwizzleReqData2(c, @selector(uploadTaskWithRequest:fromData:completionHandler:));
            DLSwizzleReqFile1(c, @selector(uploadTaskWithRequest:fromFile:));
            DLSwizzleReqFile2(c, @selector(uploadTaskWithRequest:fromFile:completionHandler:));
            DLSwizzleReq1(c, @selector(uploadTaskWithStreamedRequest:));
            DLSwizzleURL1(c, @selector(dataTaskWithURL:));
            DLSwizzleURLCbData(c, @selector(dataTaskWithURL:completionHandler:));
            DLSwizzleURL1(c, @selector(downloadTaskWithURL:));
            DLSwizzleURLCbDown(c, @selector(downloadTaskWithURL:completionHandler:));
        }
        Class reqCls = objc_getClass("NSURLRequest");
        DLSwizzleClassReq1(reqCls, @selector(requestWithURL:));
        DLSwizzleClassReq3(reqCls, @selector(requestWithURL:cachePolicy:timeoutInterval:));
        DLSwizzleSetURL(objc_getClass("NSMutableURLRequest"));
    });
}
