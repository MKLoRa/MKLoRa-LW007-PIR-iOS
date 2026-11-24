//
//  MKPIRUpdateModel.m
//  MKLoRaWAN-PIR
//

#import "MKPIRUpdateModel.h"

#import "MKPIRCentralManager.h"

@implementation MKPIRUpdateModel

- (BOOL)mk_lora_update_useDFUWapper {
    return NO;
}

- (CBPeripheral *)mk_lora_update_peripheral {
    return [MKPIRCentralManager shared].peripheral;
}

- (NSString *)mk_lora_update_startDfuNotificationName {
    return @"mk_pir_startDfuProcessNotification";
}

- (void)mk_lora_update_centralManagerDealloc {
    [MKPIRCentralManager sharedDealloc];
}

- (void)mk_lora_update_cleanUpAfterUpdate {
    [MKPIRCentralManager sharedDealloc];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"mk_pir_centralDeallocNotification" object:nil];
}

@end
