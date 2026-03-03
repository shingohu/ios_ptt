import Flutter
import PushToTalk
import UIKit

@available(iOS 16.0, *)
public class IOSPTTPlugin: NSObject, FlutterPlugin,PTTDelegate {
    func receivedEphemeralPushToken(pushToken: Data) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("receivedEphemeralPushToken", arguments: pushToken)
        }
    }
    
    func didJoinChannel(reason:PTChannelJoinReason) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("didJoinChannel", arguments: reason.rawValue)
        }
    }
    
    func didLeaveChannel(reason:PTChannelLeaveReason) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("didLeaveChannel", arguments: reason.rawValue)
        }
        
    }
    
    func failedToJoinChannel(error:PTChannelError.Code) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("failedToJoinChannel", arguments: error.rawValue)
        }
        
    }
    
    func failedToLeaveChannel(error:PTChannelError.Code) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("failedToLeaveChannel", arguments:  error.rawValue)
        }
        
    }
    
    func failedToStopTransmittingInChannel(error:PTChannelError.Code) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("failedToStopTransmitting", arguments:  error.rawValue)
        }
        
    }
    
    func failedToBeginTransmittingInChannel(error:PTChannelError.Code) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("failedToBeginTransmitting", arguments:  error.rawValue)
        }
        
    }
    
    func didBeginTransmitting(source:PTChannelTransmitRequestSource) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("didBeginTransmitting", arguments: source.rawValue)
        }
        
    }
    
    func didEndTransmitting(source:PTChannelTransmitRequestSource) {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("didEndTransmitting", arguments: source.rawValue)
        }
        
    }
    
    func didActivate() {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("didActivate", arguments: nil)
        }
        
    }
    
    func didDeactivate() {
        DispatchQueue.main.async {
            self.channel?.invokeMethod("didDeactivate", arguments: nil)
        }
    }
    
    var channel:FlutterMethodChannel?
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "ios_ptt", binaryMessenger: registrar.messenger())
        let instance = IOSPTTPlugin()
        instance.channel = channel
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let method = call.method
        if(method == "create"){
            PTTManager.shared.create(delegate: self) { error in
                if(error != nil){
                    result((error! as PTInstantiationError.Code).rawValue)
                }else{
                    result(nil)
                }
            }
        }else if(method == "requestJoinChannel"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let name = (call.arguments as! Dictionary<String, Any>)["name"] as! String
            let imageData = (call.arguments as! Dictionary<String, Any>)["image"] as? FlutterStandardTypedData
            let uuid = UUID(uuidString: uuidStr)!
            var image:UIImage?
            if(imageData != nil){
                image  = UIImage(data: imageData!.data)
            }
            PTTManager.shared.requestJoinChannel(uuid: uuid, name: name, image: image)
            result(nil)
        }else if(method == "setChannelDescriptor"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let name = (call.arguments as! Dictionary<String, Any>)["name"] as! String
            let imageData = (call.arguments as! Dictionary<String, Any>)["image"] as? FlutterStandardTypedData
            let uuid = UUID(uuidString: uuidStr)!
            var image:UIImage?
            if(imageData != nil){
                image = UIImage(data: imageData!.data)
            }
            PTTManager.shared.setChannelDescriptor(uuid: uuid, name: name, image: image)
            result(nil)
        }else if(method == "leaveChannel"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let uuid = UUID(uuidString: uuidStr)!
            PTTManager.shared.leaveChannel(uuid: uuid)
            result(nil)
        }else if(method == "requestBeginTransmitting"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let uuid = UUID(uuidString: uuidStr)!
            PTTManager.shared.requestBeginTransmitting(uuid: uuid)
            result(nil)
        }else if(method == "stopTransmitting"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let uuid = UUID(uuidString: uuidStr)!
            PTTManager.shared.stopTransmitting(uuid: uuid)
            result(nil)
        }else if(method == "activeChannelUUID"){
            result(PTTManager.shared.activeChannelUUID()?.uuidString)
        }else if(method == "setServiceStatus"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let uuid = UUID(uuidString: uuidStr)!
            let statusInt = (call.arguments as! Dictionary<String, Any>)["status"] as! Int
            var status = PTServiceStatus.ready
            if(statusInt == 1){
                status = PTServiceStatus.connecting
            }else if(statusInt == 2){
                status = PTServiceStatus.unavailable
            }
        
            PTTManager.shared.setServiceStatus(uuid: uuid, status: status)
            result(nil)
        }else if(method == "setTransmissionMode"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let uuid = UUID(uuidString: uuidStr)!
            let modeInt = (call.arguments as! Dictionary<String, Any>)["mode"] as! Int
            var mode = PTTransmissionMode.halfDuplex
            if(modeInt == 0){
                mode = PTTransmissionMode.fullDuplex
            }else if(modeInt == 2){
                mode = PTTransmissionMode.listenOnly
            }
            PTTManager.shared.setTransmissionMode(uuid: uuid, mode: mode)
            result(nil)
        }else if(method == "setActiveRemoteParticipant"){
            let uuidStr = (call.arguments as! Dictionary<String, Any>)["uuid"] as! String
            let uuid = UUID(uuidString: uuidStr)!
            
            let name = (call.arguments as! Dictionary<String, Any>)["name"] as? String
            let imageData = (call.arguments as! Dictionary<String, Any>)["image"] as? FlutterStandardTypedData
            var image:UIImage?
            if(imageData != nil){
                image = UIImage(data: imageData!.data)
            }
            PTTManager.shared.setActiveRemoteParticipant(uuid: uuid, name: name, image: image)
            result(nil)
        }else if(method == "destroy"){
            PTTManager.shared.destroy()
            result(nil)
        }
        
    }
    
    public func detachFromEngine(for registrar: any FlutterPluginRegistrar) {
        
    }
    
}
