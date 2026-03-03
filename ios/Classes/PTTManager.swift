//
//  Delegate.swift
//  PTTAudioActivationTest
//
//  Created by Peter Verhage on 13/01/2026.
//

import PushToTalk
import AVFoundation

@available(iOS 16.0, *)
class PTTManager: NSObject {
    static let shared = PTTManager()
    
    private var channelManager: PTChannelManager?
    private var delegate:PTTDelegate?
    
    
    
    func create(delegate:PTTDelegate,completionHandler: @escaping @Sendable (PTInstantiationError.Code?) -> Void) {
        
        if(self.channelManager != nil){
            completionHandler(nil)
            return
        }
        PTChannelManager.channelManager(delegate: self, restorationDelegate: self) { channelManager, error in
            if(channelManager != nil){
                self.channelManager = channelManager
                self.delegate = delegate
                completionHandler(nil)
            }else if(error != nil){
                completionHandler((error as! PTInstantiationError).code)
            }
        }
    }
    
    func requestJoinChannel(uuid:UUID,name:String,image:UIImage?) {
        channelManager?.requestJoinChannel(channelUUID: uuid, descriptor: PTChannelDescriptor(name: name, image: image))
    }
    
    func leaveChannel(uuid:UUID) {
        channelManager?.leaveChannel(channelUUID: uuid)
    }
    
    func requestBeginTransmitting(uuid:UUID){
        channelManager?.requestBeginTransmitting(channelUUID: uuid)
    }
    
    func stopTransmitting(uuid:UUID){
        channelManager?.stopTransmitting(channelUUID: uuid)
    }
    
    func setChannelDescriptor(uuid:UUID,name:String,image:UIImage?){
        channelManager?.setChannelDescriptor(PTChannelDescriptor(name: name, image: image), channelUUID: uuid)
    }
    
    
    func setActiveRemoteParticipant(uuid:UUID,name:String?,image:UIImage?){
        channelManager?.setActiveRemoteParticipant(name == nil ? nil: PTParticipant(name: name!, image: image), channelUUID: uuid)
    }
    
    
    func setServiceStatus(uuid:UUID,status:PTServiceStatus){
        channelManager?.setServiceStatus(status, channelUUID: uuid)
    }
    
    func setTransmissionMode(uuid:UUID,mode:PTTransmissionMode){
        channelManager?.setTransmissionMode(mode, channelUUID: uuid)
    }
    
    
    
    func destroy(){
        if(channelManager != nil && channelManager?.activeChannelUUID != nil){
            channelManager?.leaveChannel(channelUUID: channelManager!.activeChannelUUID!)
        }
        channelManager = nil
    }
    
    func activeChannelUUID() ->UUID?{
        return channelManager?.activeChannelUUID
    }
    
}

@available(iOS 16.0, *)
extension PTTManager: PTChannelManagerDelegate {
    func channelManager(_ channelManager: PTChannelManager, didJoinChannel channelUUID: UUID, reason: PTChannelJoinReason) {
        self.delegate?.didJoinChannel(reason: reason)
        UserDefaults.standard.setValue(nil, forKey: "")
    }
    
    func channelManager(_ channelManager: PTChannelManager, didLeaveChannel channelUUID: UUID, reason: PTChannelLeaveReason) {
        self.delegate?.didLeaveChannel(reason: reason)
    }
    
    func channelManager(_ channelManager: PTChannelManager, failedToJoinChannel channelUUID: UUID, error: any Error) {
        self.delegate?.failedToJoinChannel(error: (error as! PTChannelError).code)
    }
    
    func channelManager(_ channelManager: PTChannelManager, failedToLeaveChannel channelUUID: UUID, error: any Error) {
        self.delegate?.failedToLeaveChannel(error: (error as! PTChannelError).code)
    }
    func channelManager(_ channelManager: PTChannelManager, failedToStopTransmittingInChannel channelUUID: UUID, error: any Error) {
        self.delegate?.failedToStopTransmittingInChannel(error: (error as! PTChannelError).code)
    }
    func channelManager(_ channelManager: PTChannelManager, failedToBeginTransmittingInChannel channelUUID: UUID, error: any Error) {
        self.delegate?.failedToBeginTransmittingInChannel(error: (error as! PTChannelError).code)
    }
    
    func channelManager(_ channelManager: PTChannelManager, channelUUID: UUID, didBeginTransmittingFrom source: PTChannelTransmitRequestSource) {
        self.delegate?.didBeginTransmitting(source: source)
    }
    
    func channelManager(_ channelManager: PTChannelManager, channelUUID: UUID, didEndTransmittingFrom source: PTChannelTransmitRequestSource) {
        self.delegate?.didEndTransmitting(source: source)
    }
    
    func channelManager(_ channelManager: PTChannelManager, receivedEphemeralPushToken pushToken: Data) {
        self.delegate?.receivedEphemeralPushToken(pushToken: pushToken)
    }
    
    func incomingPushResult(channelManager: PTChannelManager, channelUUID: UUID, pushPayload: [String : Any]) -> PTPushResult {
        return .leaveChannel
    }
    
    func channelManager(_ channelManager: PTChannelManager, didActivate audioSession: AVAudioSession) {
        self.delegate?.didActivate()
    }
    
    func channelManager(_ channelManager: PTChannelManager, didDeactivate audioSession: AVAudioSession) {
        self.delegate?.didDeactivate()
    }
    
}

@available(iOS 16.0, *)
extension PTTManager: PTChannelRestorationDelegate {
    @available(iOS 16.0, *)
    func channelDescriptor(restoredChannelUUID channelUUID: UUID) -> PTChannelDescriptor {
        return PTChannelDescriptor(name: "", image: nil)
    }
}

@available(iOS 16.0, *)
protocol PTTDelegate{
    func didJoinChannel(reason:PTChannelJoinReason)
    func didLeaveChannel(reason:PTChannelLeaveReason)
    func failedToJoinChannel(error:PTChannelError.Code)
    func failedToLeaveChannel(error:PTChannelError.Code)
    func failedToStopTransmittingInChannel(error:PTChannelError.Code)
    func failedToBeginTransmittingInChannel(error:PTChannelError.Code)
    func didBeginTransmitting(source: PTChannelTransmitRequestSource)
    func didEndTransmitting(source: PTChannelTransmitRequestSource)
    func didActivate()
    func didDeactivate()
    func receivedEphemeralPushToken(pushToken: Data)
}



