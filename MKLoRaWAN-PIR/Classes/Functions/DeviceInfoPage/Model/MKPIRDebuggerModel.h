//
//  MKPIRDebuggerModel.h
//  MKLoRaWAN-PIR
//

#import <Foundation/Foundation.h>

#import "MKLoRaDebuggerPageProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface MKPIRDebuggerModel : NSObject<MKLoRaDebuggerPageProtocol>

/// 设备mac地址，由控制器赋值
@property (nonatomic, copy)NSString *macAddress;

@end

NS_ASSUME_NONNULL_END
