// Render an app's icon with macOS IconServices (private API), 1024x1024 PNG.
// Usage: ./isicon <App.app> <out.png> <appearance 0=light 1=dark> [variant 2=tinted 3=clear] [tint r g b, 0-1]
// Build: clang -fobjc-arc -framework AppKit isicon.m -o isicon
#import <AppKit/AppKit.h>
#import <dlfcn.h>
#import <objc/message.h>
int main(int argc, const char **argv){ @autoreleasepool {
  dlopen("/System/Library/PrivateFrameworks/IconServices.framework/IconServices", RTLD_NOW);
  Class ISIcon=NSClassFromString(@"ISIcon"), ISDesc=NSClassFromString(@"ISImageDescriptor");
  if(!ISIcon||!ISDesc){printf("no classes\n");return 1;}
  id icon=((id(*)(id,SEL,id))objc_msgSend)([ISIcon alloc], sel_getUid("initWithURL:"), [NSURL fileURLWithPath:@(argv[1])]);
  id desc=((id(*)(id,SEL,CGSize,CGFloat))objc_msgSend)([ISDesc alloc], sel_getUid("initWithSize:scale:"), CGSizeMake(512,512), 2.0);
  [desc setValue:@(atoi(argv[3])) forKey:@"appearance"];
  if(argc>4) [desc setValue:@(atoi(argv[4])) forKey:@"appearanceVariant"];
  if(argc>7){ id col=((id(*)(id,SEL,double,double,double,double))objc_msgSend)([NSClassFromString(@"IFColor") alloc], sel_getUid("initWithRed:green:blue:alpha:"), atof(argv[5]),atof(argv[6]),atof(argv[7]),1.0); [desc setValue:col forKey:@"tintColor"]; }
  printf("appearance=%s\n", [[[desc valueForKey:@"appearance"] description] UTF8String]);
  id img=((id(*)(id,SEL,id))objc_msgSend)(icon, sel_getUid("prepareImageForDescriptor:"), desc);
  CGImageRef cg=((CGImageRef(*)(id,SEL))objc_msgSend)(img, sel_getUid("CGImage"));
  if(!cg){printf("no image\n");return 1;}
  NSBitmapImageRep *rep=[[NSBitmapImageRep alloc] initWithCGImage:cg];
  [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:@(argv[2]) atomically:YES];
  printf("wrote %zux%zu\n", CGImageGetWidth(cg), CGImageGetHeight(cg));
}}
