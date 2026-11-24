//
//  MKPIRAboutModel.m
//  MKLoRaWAN-PIR
//

#import "MKPIRAboutModel.h"

#import "MKMacroDefines.h"

@implementation MKPIRAboutModel

@synthesize appName = _appName;

@synthesize appVersionLabel = _appVersionLabel;

@synthesize firmwareLabel = _firmwareLabel;

- (NSString *)appName {
    return @"LW007-PIR";
}

- (NSString *)appVersionLabel {
    return [@"APP Version:" stringByAppendingString:kAppVersion];
}

- (NSString *)firmwareLabel {
    return @"FW Version:V1.0";
}

- (UIImage *)aboutIcon {
    return LOADICON(@"MKLoRaWAN-PIR", @"MKPIRAboutModel", @"pir_aboutIcon.png");
}

- (UIImage *)bottomIcon {
    return LOADICON(@"MKLoRaWAN-PIR", @"MKPIRAboutModel", @"pir_aboutBottomIcon.png");
}

@end
