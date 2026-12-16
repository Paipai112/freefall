import Foundation
import FreefallClient
import FreefallCore
import Testing
@testable import FreefallApp

@MainActor
@Test func liveKeyCheckRespectsExternalBrainsAndInheritedKeys() {
    let state = onboardingState()
    state.liveProvider = LiveProviders.appDefault
    #expect(state.missingLiveKey(managed: true, environment: [:])?.contains("Gemini") == true)
    #expect(state.missingLiveKey(managed: false, environment: [:]) == nil)
    #expect(state.missingLiveKey(managed: true, environment: ["GOOGLE_API_KEY": "test"]) == nil)
    state.liveProvider = "openai-realtime:test"
    #expect(state.missingLiveKey(managed: true, environment: [:])?.contains("OpenAI") == true)
    state.keyIsSaved = { $0 == "OPENAI_API_KEY" }
    #expect(state.missingLiveKey(managed: true, environment: [:]) == nil)
}

@MainActor
@Test func liveFailureSurvivesMicShutdown() throws {
    let state = onboardingState()
    let session = ClientSession(config: SessionConfig())
    state.session = session
    state.wire(session)
    state.live = true
    let payload = #"{"on":false,"error":"ProviderError: no Gemini API key (set GEMINI_API_KEY)"}"#
    session.events.liveState(try JSONDecoder().decode(LiveState.self, from: Data(payload.utf8)))
    #expect(!state.live)
    #expect(state.liveDetail == nil)
    #expect(state.liveProblem?.contains("Gemini") == true)
    #expect(!AppState.liveFailure("secret example").contains("secret example"))
}

@MainActor
@Test func captureRequiresPermissionAndDisclosure() {
    let state = onboardingState()
    state.quietSessions = false
    state.provider = "OpenAI"
    state.consent = Disclosure.Consent(accepted: [])
    var config = SessionConfig()
    state.configureCapture(&config, permitted: true)
    #expect(!config.captureEnabled)
    state.consent.accept(state.shownRecipients)
    state.configureCapture(&config, permitted: false)
    #expect(!config.captureEnabled && state.needsScreenPermission)
    state.configureCapture(&config, permitted: true)
    #expect(config.captureEnabled && !state.needsScreenPermission)
    state.quietSessions = true
    state.configureCapture(&config, permitted: true)
    #expect(!config.captureEnabled)
}
