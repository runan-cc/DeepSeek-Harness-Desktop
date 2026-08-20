#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>

static NSString *runDir(void) {
    return [NSHomeDirectory() stringByAppendingPathComponent:@".local/share/deepseek-harness-desktop"];
}

static void logMsg(NSString *msg) {
    NSString *logPath = [runDir() stringByAppendingPathComponent:@"app-native.log"];
    NSString *line = [NSString stringWithFormat:@"%@ %@\n", [NSDate date], msg];
    NSFileHandle *fh = [NSFileHandle fileHandleForWritingAtPath:logPath];
    if (!fh) {
        [[NSFileManager defaultManager] createFileAtPath:logPath contents:nil attributes:nil];
        fh = [NSFileHandle fileHandleForWritingAtPath:logPath];
    }
    if (fh) {
        [fh seekToEndOfFile];
        [fh writeData:[line dataUsingEncoding:NSUTF8StringEncoding]];
        [fh closeFile];
    }
}

@interface AppDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate, WKNavigationDelegate>
@property (strong) NSWindow *window;
@property (strong) WKWebView *webView;
@property (assign) int retryCount;
@end

@implementation AppDelegate

- (void)startServer {
    NSString *res = [[NSBundle mainBundle] resourcePath];
    NSString *start = [res stringByAppendingPathComponent:@"deepseek-harness-desktop/bin/start-headless.sh"];
    // Fresh start: drop stale url/pid files so we never load an old port.
    [[NSFileManager defaultManager] removeItemAtPath:[runDir() stringByAppendingPathComponent:@"dsh-web.url"] error:nil];
    [[NSFileManager defaultManager] removeItemAtPath:[runDir() stringByAppendingPathComponent:@"dsh-web.pid"] error:nil];
    NSTask *task = [[NSTask alloc] init];
    task.executableURL = [NSURL fileURLWithPath:@"/bin/bash"];
    task.arguments = @[start];
    @try {
        [task launch];
        logMsg(@"server task launched (headless)");
    } @catch (NSException *e) {
        logMsg([NSString stringWithFormat:@"start failed: %@", e]);
    }
}

- (void)applicationDidFinishLaunching:(NSNotification *)note {
    NSRect frame = NSMakeRect(0, 0, 1280, 800);
    self.window = [[NSWindow alloc] initWithContentRect:frame
        styleMask:(NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable|NSWindowStyleMaskResizable)
        backing:NSBackingStoreBuffered defer:NO];
    self.window.title = @"DeepSeek Harness 桌面版";
    self.window.delegate = self;
    [self.window center];
    [self.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
    [self startServer];

    NSString *urlFile = [runDir() stringByAppendingPathComponent:@"dsh-web.url"];
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        for (int i = 0; i < 120; i++) {
            usleep(500000);
            NSString *u = [NSString stringWithContentsOfFile:urlFile encoding:NSUTF8StringEncoding error:nil];
            u = [u stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (u.length > 0) {
                dispatch_async(dispatch_get_main_queue(), ^{ [self showUI:u]; });
                return;
            }
        }
        logMsg(@"timed out waiting for dsh-web.url");
    });
}

- (void)showUI:(NSString *)url {
    logMsg([NSString stringWithFormat:@"loading %@", url]);
    self.retryCount = 0;
    self.webView = [[WKWebView alloc] initWithFrame:self.window.contentView.bounds];
    self.webView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.webView.navigationDelegate = self;
    [self.window.contentView addSubview:self.webView];
    NSURLRequest *req = [NSURLRequest requestWithURL:[NSURL URLWithString:url]];
    [self.webView loadRequest:req];
}

- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    logMsg([NSString stringWithFormat:@"load fail: %@", error.localizedDescription]);
    if (self.retryCount < 5) {
        self.retryCount++;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            logMsg(@"retrying load");
            [self.webView reload];
        });
    }
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
    logMsg([NSString stringWithFormat:@"nav fail: %@", error.localizedDescription]);
}

- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    logMsg(@"navigation finished");
}

// Never hand new-window / target=_blank requests to the system browser:
// load them in the same view instead.
- (WKWebView *)webView:(WKWebView *)webView createWebViewWithConfiguration:(WKWebViewConfiguration *)configuration
   forNavigationAction:(WKNavigationAction *)navigationAction windowFeatures:(WKWindowFeatures *)windowFeatures {
    if (navigationAction.targetFrame == nil) {
        logMsg([NSString stringWithFormat:@"in-app open: %@", navigationAction.request.URL.absoluteString]);
        [webView loadRequest:navigationAction.request];
    }
    return nil;
}

- (void)applicationWillTerminate:(NSNotification *)note {
    NSString *res = [[NSBundle mainBundle] resourcePath];
    NSString *stop = [res stringByAppendingPathComponent:@"deepseek-harness-desktop/bin/stop.sh"];
    NSTask *t = [[NSTask alloc] init];
    t.executableURL = [NSURL fileURLWithPath:@"/bin/bash"];
    t.arguments = @[stop];
    @try { [t launch]; } @catch (NSException *e) {}
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        AppDelegate *delegate = [[AppDelegate alloc] init];
        app.delegate = delegate;
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        [app run];
    }
    return 0;
}
