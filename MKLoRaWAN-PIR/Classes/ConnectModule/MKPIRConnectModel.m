//
//  MKPIRConnectModel.m
//  MKLoRaWAN-PIR_Example
//
//  Created by aa on 2021/12/22.
//  Copyright © 2021 aadyx2007@163.com. All rights reserved.
//

#import "MKPIRConnectModel.h"

#import <CoreBluetooth/CoreBluetooth.h>

#import "MKMacroDefines.h"

#import "MKPIRSDK.h"

@interface MKPIRConnectModel ()

@property (nonatomic, strong)dispatch_queue_t connectQueue;

@property (nonatomic, strong)dispatch_semaphore_t semaphore;

/// 设备连接的时候是否需要密码
@property (nonatomic, assign)BOOL hasPassword;

@property (nonatomic, copy)NSString *macAddress;

@property (nonatomic, assign)NSInteger deviceType;

@property (nonatomic, assign)BOOL isV130;

@end

@implementation MKPIRConnectModel

+ (MKPIRConnectModel *)shared {
    static MKPIRConnectModel *connectModel = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        if (!connectModel) {
            connectModel = [MKPIRConnectModel new];
        }
    });
    return connectModel;
}

- (void)connectDevice:(CBPeripheral *)peripheral
           deviceType:(NSString *)deviceType
             password:(NSString *)password
           macAddress:(NSString *)macAddress
             sucBlock:(void (^)(void))sucBlock
          failedBlock:(void (^)(NSError *error))failedBlock {
    dispatch_async(self.connectQueue, ^{
        NSDictionary *dic = @{};
        if (ValidStr(password) && password.length == 8) {
            //有密码登录
            dic = [self connectDevice:peripheral password:password];
            self.hasPassword = YES;
        }else {
            //免密登录
            dic = [self connectDevice:peripheral];
            self.hasPassword = NO;
        }
         
        if (![dic[@"success"] boolValue]) {
            [self operationFailedMsg:dic[@"msg"] completeBlock:failedBlock];
            return ;
        }
        if (![self configDate]) {
            [self operationFailedMsg:@"Config Date Error" completeBlock:failedBlock];
            return;
        }
        if (![self readFirmware]) {
            [self operationFailedMsg:@"Read Firmware Error" completeBlock:failedBlock];
            return;
        }
        self.macAddress = macAddress;
        self.deviceType = [deviceType integerValue];
        moko_dispatch_main_safe(^{
            if (sucBlock) {
                sucBlock();
            }
        });
    });
}

#pragma mark - interface
- (NSDictionary *)connectDevice:(CBPeripheral *)peripheral password:(NSString *)password {
    __block NSDictionary *connectResult = @{};
    [[MKPIRCentralManager shared] connectPeripheral:peripheral password:password sucBlock:^(CBPeripheral * _Nonnull peripheral) {
        connectResult = @{
            @"success":@(YES),
        };
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        connectResult = @{
            @"success":@(NO),
            @"msg":SafeStr(error.userInfo[@"errorInfo"]),
        };
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return connectResult;
}

- (NSDictionary *)connectDevice:(CBPeripheral *)peripheral {
    __block NSDictionary *connectResult = @{};
    [[MKPIRCentralManager shared] connectPeripheral:peripheral sucBlock:^(CBPeripheral * _Nonnull peripheral) {
        connectResult = @{
            @"success":@(YES),
        };
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        connectResult = @{
            @"success":@(NO),
            @"msg":SafeStr(error.userInfo[@"errorInfo"]),
        };
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return connectResult;
}

- (BOOL)configDate {
    __block BOOL success = NO;
    long long recordTime = [[NSDate date] timeIntervalSince1970];
    [MKPIRInterface pir_configDeviceTime:recordTime sucBlock:^{
        success = YES;
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

- (BOOL)readFirmware {
    __block BOOL success = NO;
    [MKPIRInterface pir_readFirmwareWithSucBlock:^(id  _Nonnull returnData) {
        success = YES;
        self.isV130 = [self isSupportNewFeatureWithFirmwareVersion:returnData[@"result"][@"firmware"]];
        dispatch_semaphore_signal(self.semaphore);
    } failedBlock:^(NSError * _Nonnull error) {
        dispatch_semaphore_signal(self.semaphore);
    }];
    dispatch_semaphore_wait(self.semaphore, DISPATCH_TIME_FOREVER);
    return success;
}

#pragma mark - private method
- (void)operationFailedMsg:(NSString *)msg completeBlock:(void (^)(NSError *error))block {
    moko_dispatch_main_safe(^{
        [[MKPIRCentralManager shared] disconnect];
        if (block) {
            NSError *error = [[NSError alloc] initWithDomain:@"connectDevice"
                                                        code:-999
                                                    userInfo:@{@"errorInfo":SafeStr(msg)}];
            block(error);
        }
    });
}

/// 判断固件版本是否支持新功能（大于等于 1.3.0）
/// @param firmwareVersion 固件版本号，格式如 "V1.0.30" 或 "1.0.30"
/// @return YES: 支持新功能（版本 >= 1.3.0）, NO: 不支持
- (BOOL)isSupportNewFeatureWithFirmwareVersion:(NSString *)firmwareVersion {
    if (!firmwareVersion || firmwareVersion.length == 0) {
        return NO;
    }
    
    // 移除开头的 'V' 或 'v'
    NSString *versionStr = firmwareVersion;
    if ([versionStr hasPrefix:@"V"] || [versionStr hasPrefix:@"v"]) {
        versionStr = [versionStr substringFromIndex:1];
    }
    
    // 分割版本号
    NSArray *components = [versionStr componentsSeparatedByString:@"."];
    if (components.count < 2) {
        return NO;
    }
    
    // 获取主要版本
    NSInteger major = [components[0] integerValue];
    NSInteger minor = [components[1] integerValue];
    
    // 获取补丁版本（可选，如果有第三位）
    NSInteger patch = 0;
    if (components.count >= 3) {
        patch = [components[2] integerValue];
    }
    
    // 版本比较：大于等于 1.3.0
    if (major > 1) {
        return YES;
    } else if (major == 1) {
        if (minor > 3) {
            return YES;
        } else if (minor == 3) {
            return patch >= 0;  // 1.3.x 都支持（包括 1.3.0）
        }
    }
    
    return NO;
}

#pragma mark - getter
- (dispatch_queue_t)connectQueue {
    if (!_connectQueue) {
        _connectQueue = dispatch_queue_create("com.moko.connectQueue", DISPATCH_QUEUE_SERIAL);
    }
    return _connectQueue;
}

- (dispatch_semaphore_t)semaphore {
    if (!_semaphore) {
        _semaphore = dispatch_semaphore_create(0);
    }
    return _semaphore;
}

@end
