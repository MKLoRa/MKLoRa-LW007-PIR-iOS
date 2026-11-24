//
//  MKPIRDebuggerModel.m
//  MKLoRaWAN-PIR
//

#import "MKPIRDebuggerModel.h"

#import "MKPIRDatabaseManager.h"
#import "MKPIRCentralManager.h"

@interface MKPIRDebuggerModel ()<mk_pir_centralManagerLogDelegate>

@property (nonatomic, copy)void (^logBlock)(NSString *log);

@end

@implementation MKPIRDebuggerModel

#pragma mark - MKLoRaDebuggerPageProtocol
- (void)fetchLogDataWithSucBlock:(void (^)(NSArray<NSDictionary *> * _Nonnull))sucBlock
                     failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKPIRDatabaseManager readLocalLogsWithMacAddress:self.macAddress
                                             sucBlock:sucBlock
                                          failedBlock:failedBlock];
}

- (void)deleteAllLogsWithSucBlock:(void (^)(void))sucBlock
                      failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKPIRDatabaseManager deleteDatasWithMacAddress:self.macAddress
                                           sucBlock:sucBlock
                                        failedBlock:failedBlock];
}

- (void)insertLogDatas:(NSArray<NSDictionary *> *)logList
            macAddress:(NSString *)macAddress
             sucBlock:(void (^)(void))sucBlock
          failedBlock:(void (^)(NSError * _Nonnull))failedBlock {
    [MKPIRDatabaseManager insertLogDatas:logList
                              macAddress:macAddress
                                sucBlock:sucBlock
                             failedBlock:failedBlock];
}

- (void)startDebuggerModeWithLogBlock:(void (^)(NSString * _Nonnull))logBlock {
    self.logBlock = logBlock;
    [MKPIRCentralManager shared].logDelegate = self;
    [[MKPIRCentralManager shared] notifyLogData:YES];
}

- (void)stopDebuggerMode {
    self.logBlock = nil;
    [[MKPIRCentralManager shared] notifyLogData:NO];
}

#pragma mark - mk_pir_centralManagerLogDelegate
- (void)mk_pir_receiveLog:(NSString *)deviceLog {
    if (!self.logBlock || deviceLog.length == 0) {
        return;
    }
    self.logBlock(deviceLog);
}

- (BOOL)isDeviceConnected {
    return ([MKPIRCentralManager shared].connectStatus == mk_pir_centralConnectStatusConnected);
}

#pragma mark - MKLoRaDebuggerPageProtocol optional
- (NSString *)debuggerModeStartNotificationName {
    return @"mk_pir_startDebuggerMode";
}

- (NSString *)debuggerModeStopNotificationName {
    return @"mk_pir_stopDebuggerMode";
}

- (NSString *)popToRootViewControllerNotificationName {
    return @"mk_pir_popToRootViewControllerNotification";
}

- (NSString *)peripheralConnectStateChangedNotificationName {
    return mk_pir_peripheralConnectStateChangedNotification;
}

@end
