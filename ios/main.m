#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <CoreMIDI/CoreMIDI.h>
#import <AVFoundation/AVFoundation.h>
static NSString *shim = @"const mh=window.webkit.messageHandlers.midi;"
 "navigator.requestMIDIAccess=async()=>{const n=await mh.postMessage({cmd:'list'});"
 "const inp={name:'piano',onmidimessage:null};window._midiIn=d=>inp.onmidimessage&&inp.onmidimessage({data:d});"
 "return{inputs:new Map([[0,inp]]),outputs:new Map(n.map((name,i)=>[i,{name,send:d=>mh.postMessage({cmd:'send',i,data:Array.from(d)})}]))}};";

@interface VC : UIViewController <WKScriptMessageHandlerWithReply> { MIDIClientRef client; MIDIPortRef port, inport; WKWebView *web; }
@end
@implementation VC
- (UIStatusBarStyle)preferredStatusBarStyle { return UIStatusBarStyleLightContent; }
- (void)viewDidLoad {
  [super viewDidLoad];
  MIDIClientCreate(CFSTR("PianoRoll"), NULL, NULL, &client);
  MIDIOutputPortCreate(client, CFSTR("out"), &port);
  [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayback error:nil];
  [AVAudioSession.sharedInstance setActive:YES error:nil];
  __weak VC *me = self;
  MIDIInputPortCreateWithBlock(client, CFSTR("in"), &inport, ^(const MIDIPacketList *l, void *ref) {
    NSMutableArray *a = [NSMutableArray array];
    const MIDIPacket *pk = &l->packet[0];
    for (UInt32 i = 0; i < l->numPackets; i++, pk = MIDIPacketNext(pk))
      for (UInt16 j = 0; j < pk->length; j++) if (pk->data[j] < 0xF8) [a addObject:@(pk->data[j])];
    if (a.count) dispatch_async(dispatch_get_main_queue(), ^{ [me midiIn:a]; });
  });
  WKWebViewConfiguration *c = [WKWebViewConfiguration new];
  [c.userContentController addUserScript:[[WKUserScript alloc] initWithSource:shim injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES]];
  [c.userContentController addScriptMessageHandlerWithReply:self contentWorld:WKContentWorld.pageWorld name:@"midi"];
  web = [[WKWebView alloc] initWithFrame:self.view.bounds configuration:c];
  web.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  web.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
  web.scrollView.scrollEnabled = NO;
  [self.view addSubview:web];
  NSURL *u = [NSBundle.mainBundle URLForResource:@"index" withExtension:@"html"];
  [web loadFileURL:u allowingReadAccessToURL:u.URLByDeletingLastPathComponent];
  UIApplication.sharedApplication.idleTimerDisabled = YES;
}
- (void)midiIn:(NSArray *)a {
  [web evaluateJavaScript:[NSString stringWithFormat:@"window._midiIn&&_midiIn([%@])", [a componentsJoinedByString:@","]] completionHandler:nil];
}
- (void)userContentController:(WKUserContentController *)cc didReceiveScriptMessage:(WKScriptMessage *)m replyHandler:(void (^)(id, NSString *))reply {
  NSDictionary *b = m.body; NSString *cmd = b[@"cmd"];
  NSMutableData *data = [NSMutableData data];
  for (NSNumber *n in b[@"data"]) { uint8_t x = n.intValue; [data appendBytes:&x length:1]; }
  if ([cmd isEqual:@"list"]) {
    NSMutableArray *names = [NSMutableArray array];
    for (ItemCount i = 0; i < MIDIGetNumberOfDestinations(); i++) {
      CFStringRef s = NULL;
      MIDIObjectGetStringProperty(MIDIGetDestination(i), kMIDIPropertyDisplayName, &s);
      [names addObject:s ? (NSString *)CFBridgingRelease(s) : @"MIDI"];
    }
    for (ItemCount i = 0; i < MIDIGetNumberOfSources(); i++) { MIDIEndpointRef src = MIDIGetSource(i); MIDIPortDisconnectSource(inport, src); MIDIPortConnectSource(inport, src, NULL); }
    reply(names, nil); return;
  }
  if ([cmd isEqual:@"send"] && data.length && data.length <= 256) {
    MIDIPacketList list; MIDIPacket *p = MIDIPacketListInit(&list);
    if (MIDIPacketListAdd(&list, sizeof(list), p, 0, data.length, data.bytes))
      MIDISend(port, MIDIGetDestination([b[@"i"] intValue]), &list);
  }
  if ([cmd isEqual:@"save"]) {
    NSURL *u = [[NSURL fileURLWithPath:NSTemporaryDirectory()] URLByAppendingPathComponent:b[@"name"] ?: @"song.mid"];
    [data writeToURL:u atomically:YES];
    UIActivityViewController *a = [[UIActivityViewController alloc] initWithActivityItems:@[u] applicationActivities:nil];
    a.popoverPresentationController.sourceView = self.view;
    [self presentViewController:a animated:YES completion:nil];
  }
  reply(nil, nil);
}
@end
@interface AD : UIResponder <UIApplicationDelegate>
@property (strong, nonatomic) UIWindow *window;
@end
@implementation AD
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o {
  self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
  self.window.rootViewController = [VC new];
  [self.window makeKeyAndVisible];
  return YES;
}
@end
int main(int c, char **v) { @autoreleasepool { return UIApplicationMain(c, v, nil, @"AD"); } }
