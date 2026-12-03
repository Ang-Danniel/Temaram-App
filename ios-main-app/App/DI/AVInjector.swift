//
//  AVInjector.swift
//  ios-main-app
//
//  Created by Danniel on 16/11/26.
//

import Swinject

struct AVInjector: Assembly {
    func assemble(container: Container) {
        container.register(MicrophoneCaptureProtocol.self) { resolver in
            MicrophoneCapture()
        }.inObjectScope(.container)

        // One service for the app, so the language model is checked and downloaded only once.
        container.register((any SpeechTranscribing).self) { resolver in
            SpeechAnalyzerTranscriber(capture: resolver.resolve(MicrophoneCaptureProtocol.self)!)
        }.inObjectScope(.container)
    }
}
