// MARK: - Mocks generated from file: Sources/featurehub_swift_sdk/config.swift at 2026-12-22 07:45:59 +0000


import Cuckoo
@testable import featurehub_swift_sdk

import Foundation






public class MockFeatureHubConfig: FeatureHubConfig, Cuckoo.ProtocolMock {
    
    public typealias MocksType = FeatureHubConfig
    
    public typealias Stubbing = __StubbingProxy_FeatureHubConfig
    public typealias Verification = __VerificationProxy_FeatureHubConfig

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: FeatureHubConfig?

    public func enableDefaultImplementation(_ stub: FeatureHubConfig) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
    public var apiKeys: [String] {
        get {
            return cuckoo_manager.getter("apiKeys",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.apiKeys)
        }
        
    }
    
    
    
    
    
    public var baseUrl: String {
        get {
            return cuckoo_manager.getter("baseUrl",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.baseUrl)
        }
        
    }
    
    
    
    
    
    public var featuresUrl: String {
        get {
            return cuckoo_manager.getter("featuresUrl",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.featuresUrl)
        }
        
    }
    
    
    
    
    
    public var repository: FeatureRepository {
        get {
            return cuckoo_manager.getter("repository",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.repository)
        }
        
    }
    
    
    
    
    
    public var clientEval: Bool {
        get {
            return cuckoo_manager.getter("clientEval",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.clientEval)
        }
        
    }
    
    

    

    
    
    
    
    public func cacheTimeout(_ timoutInSeconds: Int) -> FeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    cacheTimeout(_: Int) -> FeatureHubConfig
    """,
            parameters: (timoutInSeconds),
            escapingParameters: (timoutInSeconds),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.cacheTimeout(timoutInSeconds))
        
    }
    
    
    
    
    
    public func start() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    start() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.start())
        
    }
    
    
    
    
    
    public func newContext() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    newContext() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.newContext())
        
    }
    
    

    public struct __StubbingProxy_FeatureHubConfig: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var apiKeys: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureHubConfig, [String]> {
            return .init(manager: cuckoo_manager, name: "apiKeys")
        }
        
        
        
        
        var baseUrl: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureHubConfig, String> {
            return .init(manager: cuckoo_manager, name: "baseUrl")
        }
        
        
        
        
        var featuresUrl: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureHubConfig, String> {
            return .init(manager: cuckoo_manager, name: "featuresUrl")
        }
        
        
        
        
        var repository: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureHubConfig, FeatureRepository> {
            return .init(manager: cuckoo_manager, name: "repository")
        }
        
        
        
        
        var clientEval: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureHubConfig, Bool> {
            return .init(manager: cuckoo_manager, name: "clientEval")
        }
        
        
        
        
        
        func cacheTimeout<M1: Cuckoo.Matchable>(_ timoutInSeconds: M1) -> Cuckoo.ProtocolStubFunction<(Int), FeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: timoutInSeconds) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureHubConfig.self, method:
    """
    cacheTimeout(_: Int) -> FeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func start() -> Cuckoo.ProtocolStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureHubConfig.self, method:
    """
    start() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func newContext() -> Cuckoo.ProtocolStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureHubConfig.self, method:
    """
    newContext() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_FeatureHubConfig: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var apiKeys: Cuckoo.VerifyReadOnlyProperty<[String]> {
            return .init(manager: cuckoo_manager, name: "apiKeys", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var baseUrl: Cuckoo.VerifyReadOnlyProperty<String> {
            return .init(manager: cuckoo_manager, name: "baseUrl", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var featuresUrl: Cuckoo.VerifyReadOnlyProperty<String> {
            return .init(manager: cuckoo_manager, name: "featuresUrl", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var repository: Cuckoo.VerifyReadOnlyProperty<FeatureRepository> {
            return .init(manager: cuckoo_manager, name: "repository", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var clientEval: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "clientEval", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func cacheTimeout<M1: Cuckoo.Matchable>(_ timoutInSeconds: M1) -> Cuckoo.__DoNotUse<(Int), FeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: timoutInSeconds) { $0 }]
            return cuckoo_manager.verify(
    """
    cacheTimeout(_: Int) -> FeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func start() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    start() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func newContext() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    newContext() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class FeatureHubConfigStub: FeatureHubConfig {
    
    
    
    
    public var apiKeys: [String] {
        get {
            return DefaultValueRegistry.defaultValue(for: ([String]).self)
        }
        
    }
    
    
    
    
    
    public var baseUrl: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
    }
    
    
    
    
    
    public var featuresUrl: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
    }
    
    
    
    
    
    public var repository: FeatureRepository {
        get {
            return DefaultValueRegistry.defaultValue(for: (FeatureRepository).self)
        }
        
    }
    
    
    
    
    
    public var clientEval: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    

    

    
    
    
    
    public func cacheTimeout(_ timoutInSeconds: Int) -> FeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubConfig).self)
    }
    
    
    
    
    
    public func start() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func newContext() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
}










public class MockEdgeFeatureHubConfig: EdgeFeatureHubConfig, Cuckoo.ClassMock {
    
    public typealias MocksType = EdgeFeatureHubConfig
    
    public typealias Stubbing = __StubbingProxy_EdgeFeatureHubConfig
    public typealias Verification = __VerificationProxy_EdgeFeatureHubConfig

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: true)

    
    private var __defaultImplStub: EdgeFeatureHubConfig?

    public func enableDefaultImplementation(_ stub: EdgeFeatureHubConfig) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
    public override var _apiKeys: [String] {
        get {
            return cuckoo_manager.getter("_apiKeys",
                superclassCall:
                    
                    super._apiKeys
                    ,
                defaultCall: __defaultImplStub!._apiKeys)
        }
        
        set {
            cuckoo_manager.setter("_apiKeys",
                value: newValue,
                superclassCall:
                    
                    super._apiKeys = newValue
                    ,
                defaultCall: __defaultImplStub!._apiKeys = newValue)
        }
        
    }
    
    
    
    
    
    public override var _baseUrl: String {
        get {
            return cuckoo_manager.getter("_baseUrl",
                superclassCall:
                    
                    super._baseUrl
                    ,
                defaultCall: __defaultImplStub!._baseUrl)
        }
        
        set {
            cuckoo_manager.setter("_baseUrl",
                value: newValue,
                superclassCall:
                    
                    super._baseUrl = newValue
                    ,
                defaultCall: __defaultImplStub!._baseUrl = newValue)
        }
        
    }
    
    
    
    
    
    public override var _featuresUrl: String {
        get {
            return cuckoo_manager.getter("_featuresUrl",
                superclassCall:
                    
                    super._featuresUrl
                    ,
                defaultCall: __defaultImplStub!._featuresUrl)
        }
        
        set {
            cuckoo_manager.setter("_featuresUrl",
                value: newValue,
                superclassCall:
                    
                    super._featuresUrl = newValue
                    ,
                defaultCall: __defaultImplStub!._featuresUrl = newValue)
        }
        
    }
    
    
    
    
    
    public override var _repo: Repository? {
        get {
            return cuckoo_manager.getter("_repo",
                superclassCall:
                    
                    super._repo
                    ,
                defaultCall: __defaultImplStub!._repo)
        }
        
        set {
            cuckoo_manager.setter("_repo",
                value: newValue,
                superclassCall:
                    
                    super._repo = newValue
                    ,
                defaultCall: __defaultImplStub!._repo = newValue)
        }
        
    }
    
    
    
    
    
    public override var _serverContext: ClientContext? {
        get {
            return cuckoo_manager.getter("_serverContext",
                superclassCall:
                    
                    super._serverContext
                    ,
                defaultCall: __defaultImplStub!._serverContext)
        }
        
        set {
            cuckoo_manager.setter("_serverContext",
                value: newValue,
                superclassCall:
                    
                    super._serverContext = newValue
                    ,
                defaultCall: __defaultImplStub!._serverContext = newValue)
        }
        
    }
    
    
    
    
    
    public override var _edge: EdgeService? {
        get {
            return cuckoo_manager.getter("_edge",
                superclassCall:
                    
                    super._edge
                    ,
                defaultCall: __defaultImplStub!._edge)
        }
        
        set {
            cuckoo_manager.setter("_edge",
                value: newValue,
                superclassCall:
                    
                    super._edge = newValue
                    ,
                defaultCall: __defaultImplStub!._edge = newValue)
        }
        
    }
    
    
    
    
    
    public override var apiKeys: [String] {
        get {
            return cuckoo_manager.getter("apiKeys",
                superclassCall:
                    
                    super.apiKeys
                    ,
                defaultCall: __defaultImplStub!.apiKeys)
        }
        
    }
    
    
    
    
    
    public override var baseUrl: String {
        get {
            return cuckoo_manager.getter("baseUrl",
                superclassCall:
                    
                    super.baseUrl
                    ,
                defaultCall: __defaultImplStub!.baseUrl)
        }
        
    }
    
    
    
    
    
    public override var featuresUrl: String {
        get {
            return cuckoo_manager.getter("featuresUrl",
                superclassCall:
                    
                    super.featuresUrl
                    ,
                defaultCall: __defaultImplStub!.featuresUrl)
        }
        
    }
    
    
    
    
    
    public override var clientEval: Bool {
        get {
            return cuckoo_manager.getter("clientEval",
                superclassCall:
                    
                    super.clientEval
                    ,
                defaultCall: __defaultImplStub!.clientEval)
        }
        
    }
    
    
    
    
    
    public override var repo: Repository {
        get {
            return cuckoo_manager.getter("repo",
                superclassCall:
                    
                    super.repo
                    ,
                defaultCall: __defaultImplStub!.repo)
        }
        
    }
    
    
    
    
    
    public override var repository: FeatureRepository {
        get {
            return cuckoo_manager.getter("repository",
                superclassCall:
                    
                    super.repository
                    ,
                defaultCall: __defaultImplStub!.repository)
        }
        
    }
    
    

    

    
    
    
    
    public override func cacheTimeout(_ timeoutInSeconds: Int) -> FeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    cacheTimeout(_: Int) -> FeatureHubConfig
    """,
            parameters: (timeoutInSeconds),
            escapingParameters: (timeoutInSeconds),
            superclassCall:
                
                super.cacheTimeout(timeoutInSeconds)
                ,
            defaultCall: __defaultImplStub!.cacheTimeout(timeoutInSeconds))
        
    }
    
    
    
    
    
    public override func passivePolling(_ intervalInSeconds: Int) throws -> EdgeFeatureHubConfig {
        
    return try cuckoo_manager.callThrows(
    """
    passivePolling(_: Int) throws -> EdgeFeatureHubConfig
    """,
            parameters: (intervalInSeconds),
            escapingParameters: (intervalInSeconds),
            superclassCall:
                
                super.passivePolling(intervalInSeconds)
                ,
            defaultCall: __defaultImplStub!.passivePolling(intervalInSeconds))
        
    }
    
    
    
    
    
    public override func activePolling(_ intervalInSeconds: Int) throws -> EdgeFeatureHubConfig {
        
    return try cuckoo_manager.callThrows(
    """
    activePolling(_: Int) throws -> EdgeFeatureHubConfig
    """,
            parameters: (intervalInSeconds),
            escapingParameters: (intervalInSeconds),
            superclassCall:
                
                super.activePolling(intervalInSeconds)
                ,
            defaultCall: __defaultImplStub!.activePolling(intervalInSeconds))
        
    }
    
    
    
    
    
    public override func streaming(reconnectPolicy: ReconnectPolicy, readTimeout: TimeInterval) throws -> EdgeFeatureHubConfig {
        
    return try cuckoo_manager.callThrows(
    """
    streaming(reconnectPolicy: ReconnectPolicy, readTimeout: TimeInterval) throws -> EdgeFeatureHubConfig
    """,
            parameters: (reconnectPolicy, readTimeout),
            escapingParameters: (reconnectPolicy, readTimeout),
            superclassCall:
                
                super.streaming(reconnectPolicy: reconnectPolicy, readTimeout: readTimeout)
                ,
            defaultCall: __defaultImplStub!.streaming(reconnectPolicy: reconnectPolicy, readTimeout: readTimeout))
        
    }
    
    
    
    
    
    public override func useStreaming() -> FeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    useStreaming() -> FeatureHubConfig
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.useStreaming()
                ,
            defaultCall: __defaultImplStub!.useStreaming())
        
    }
    
    
    
    
    
    public override func featureSource(_ source: @escaping (FeatureSourceTarget) -> EdgeService) -> EdgeFeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    featureSource(_: @escaping (FeatureSourceTarget) -> EdgeService) -> EdgeFeatureHubConfig
    """,
            parameters: (source),
            escapingParameters: (source),
            superclassCall:
                
                super.featureSource(source)
                ,
            defaultCall: __defaultImplStub!.featureSource(source))
        
    }
    
    
    
    
    
    public override func headers(_ headers: [String: String]) -> EdgeFeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    headers(_: [String: String]) -> EdgeFeatureHubConfig
    """,
            parameters: (headers),
            escapingParameters: (headers),
            superclassCall:
                
                super.headers(headers)
                ,
            defaultCall: __defaultImplStub!.headers(headers))
        
    }
    
    
    
    
    
    public override func sessionConfiguration(_ configuration: URLSessionConfiguration) -> EdgeFeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    sessionConfiguration(_: URLSessionConfiguration) -> EdgeFeatureHubConfig
    """,
            parameters: (configuration),
            escapingParameters: (configuration),
            superclassCall:
                
                super.sessionConfiguration(configuration)
                ,
            defaultCall: __defaultImplStub!.sessionConfiguration(configuration))
        
    }
    
    
    
    
    
    public override func featureStore(_ store: FeatureStore) -> EdgeFeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    featureStore(_: FeatureStore) -> EdgeFeatureHubConfig
    """,
            parameters: (store),
            escapingParameters: (store),
            superclassCall:
                
                super.featureStore(store)
                ,
            defaultCall: __defaultImplStub!.featureStore(store))
        
    }
    
    
    
    
    
    public override func useRest(_ timeoutInSeconds: Int, requestor: FeatureRequestor, active: Bool)  {
        
    return cuckoo_manager.call(
    """
    useRest(_: Int, requestor: FeatureRequestor, active: Bool)
    """,
            parameters: (timeoutInSeconds, requestor, active),
            escapingParameters: (timeoutInSeconds, requestor, active),
            superclassCall:
                
                super.useRest(timeoutInSeconds, requestor: requestor, active: active)
                ,
            defaultCall: __defaultImplStub!.useRest(timeoutInSeconds, requestor: requestor, active: active))
        
    }
    
    
    
    
    
    public override func usagePlugin(_ plugin: UsagePlugin) -> EdgeFeatureHubConfig {
        
    return cuckoo_manager.call(
    """
    usagePlugin(_: UsagePlugin) -> EdgeFeatureHubConfig
    """,
            parameters: (plugin),
            escapingParameters: (plugin),
            superclassCall:
                
                super.usagePlugin(plugin)
                ,
            defaultCall: __defaultImplStub!.usagePlugin(plugin))
        
    }
    
    
    
    
    
    public override func recordUsage(_ name: String, context: ClientContext, params: [String: Any])  {
        
    return cuckoo_manager.call(
    """
    recordUsage(_: String, context: ClientContext, params: [String: Any])
    """,
            parameters: (name, context, params),
            escapingParameters: (name, context, params),
            superclassCall:
                
                super.recordUsage(name, context: context, params: params)
                ,
            defaultCall: __defaultImplStub!.recordUsage(name, context: context, params: params))
        
    }
    
    
    
    
    
    public override func getEdge() -> EdgeService {
        
    return cuckoo_manager.call(
    """
    getEdge() -> EdgeService
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.getEdge()
                ,
            defaultCall: __defaultImplStub!.getEdge())
        
    }
    
    
    
    
    
    public override func newContext() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    newContext() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.newContext()
                ,
            defaultCall: __defaultImplStub!.newContext())
        
    }
    
    
    
    
    
    public override func start() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    start() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.start()
                ,
            defaultCall: __defaultImplStub!.start())
        
    }
    
    
    
    
    
    public override func waitForReadiness(timeoutInSeconds: TimeInterval) async -> Readiness {
        
    return await cuckoo_manager.call(
    """
    waitForReadiness(timeoutInSeconds: TimeInterval) async -> Readiness
    """,
            parameters: (timeoutInSeconds),
            escapingParameters: (timeoutInSeconds),
            superclassCall:
                
                await super.waitForReadiness(timeoutInSeconds: timeoutInSeconds)
                ,
            defaultCall: await __defaultImplStub!.waitForReadiness(timeoutInSeconds: timeoutInSeconds))
        
    }
    
    
    
    
    
    public override func close()  {
        
    return cuckoo_manager.call(
    """
    close()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.close()
                ,
            defaultCall: __defaultImplStub!.close())
        
    }
    
    

    public struct __StubbingProxy_EdgeFeatureHubConfig: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var _apiKeys: Cuckoo.ClassToBeStubbedProperty<MockEdgeFeatureHubConfig, [String]> {
            return .init(manager: cuckoo_manager, name: "_apiKeys")
        }
        
        
        
        
        var _baseUrl: Cuckoo.ClassToBeStubbedProperty<MockEdgeFeatureHubConfig, String> {
            return .init(manager: cuckoo_manager, name: "_baseUrl")
        }
        
        
        
        
        var _featuresUrl: Cuckoo.ClassToBeStubbedProperty<MockEdgeFeatureHubConfig, String> {
            return .init(manager: cuckoo_manager, name: "_featuresUrl")
        }
        
        
        
        
        var _repo: Cuckoo.ClassToBeStubbedOptionalProperty<MockEdgeFeatureHubConfig, Repository> {
            return .init(manager: cuckoo_manager, name: "_repo")
        }
        
        
        
        
        var _serverContext: Cuckoo.ClassToBeStubbedOptionalProperty<MockEdgeFeatureHubConfig, ClientContext> {
            return .init(manager: cuckoo_manager, name: "_serverContext")
        }
        
        
        
        
        var _edge: Cuckoo.ClassToBeStubbedOptionalProperty<MockEdgeFeatureHubConfig, EdgeService> {
            return .init(manager: cuckoo_manager, name: "_edge")
        }
        
        
        
        
        var apiKeys: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockEdgeFeatureHubConfig, [String]> {
            return .init(manager: cuckoo_manager, name: "apiKeys")
        }
        
        
        
        
        var baseUrl: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockEdgeFeatureHubConfig, String> {
            return .init(manager: cuckoo_manager, name: "baseUrl")
        }
        
        
        
        
        var featuresUrl: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockEdgeFeatureHubConfig, String> {
            return .init(manager: cuckoo_manager, name: "featuresUrl")
        }
        
        
        
        
        var clientEval: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockEdgeFeatureHubConfig, Bool> {
            return .init(manager: cuckoo_manager, name: "clientEval")
        }
        
        
        
        
        var repo: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockEdgeFeatureHubConfig, Repository> {
            return .init(manager: cuckoo_manager, name: "repo")
        }
        
        
        
        
        var repository: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockEdgeFeatureHubConfig, FeatureRepository> {
            return .init(manager: cuckoo_manager, name: "repository")
        }
        
        
        
        
        
        func cacheTimeout<M1: Cuckoo.Matchable>(_ timeoutInSeconds: M1) -> Cuckoo.ClassStubFunction<(Int), FeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: timeoutInSeconds) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    cacheTimeout(_: Int) -> FeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func passivePolling<M1: Cuckoo.Matchable>(_ intervalInSeconds: M1) -> Cuckoo.ClassStubThrowingFunction<(Int), EdgeFeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: intervalInSeconds) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    passivePolling(_: Int) throws -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func activePolling<M1: Cuckoo.Matchable>(_ intervalInSeconds: M1) -> Cuckoo.ClassStubThrowingFunction<(Int), EdgeFeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: intervalInSeconds) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    activePolling(_: Int) throws -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func streaming<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(reconnectPolicy: M1, readTimeout: M2) -> Cuckoo.ClassStubThrowingFunction<(ReconnectPolicy, TimeInterval), EdgeFeatureHubConfig> where M1.MatchedType == ReconnectPolicy, M2.MatchedType == TimeInterval {
            let matchers: [Cuckoo.ParameterMatcher<(ReconnectPolicy, TimeInterval)>] = [wrap(matchable: reconnectPolicy) { $0.0 }, wrap(matchable: readTimeout) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    streaming(reconnectPolicy: ReconnectPolicy, readTimeout: TimeInterval) throws -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func useStreaming() -> Cuckoo.ClassStubFunction<(), FeatureHubConfig> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    useStreaming() -> FeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func featureSource<M1: Cuckoo.Matchable>(_ source: M1) -> Cuckoo.ClassStubFunction<((FeatureSourceTarget) -> EdgeService), EdgeFeatureHubConfig> where M1.MatchedType == (FeatureSourceTarget) -> EdgeService {
            let matchers: [Cuckoo.ParameterMatcher<((FeatureSourceTarget) -> EdgeService)>] = [wrap(matchable: source) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    featureSource(_: @escaping (FeatureSourceTarget) -> EdgeService) -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func headers<M1: Cuckoo.Matchable>(_ headers: M1) -> Cuckoo.ClassStubFunction<([String: String]), EdgeFeatureHubConfig> where M1.MatchedType == [String: String] {
            let matchers: [Cuckoo.ParameterMatcher<([String: String])>] = [wrap(matchable: headers) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    headers(_: [String: String]) -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func sessionConfiguration<M1: Cuckoo.Matchable>(_ configuration: M1) -> Cuckoo.ClassStubFunction<(URLSessionConfiguration), EdgeFeatureHubConfig> where M1.MatchedType == URLSessionConfiguration {
            let matchers: [Cuckoo.ParameterMatcher<(URLSessionConfiguration)>] = [wrap(matchable: configuration) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    sessionConfiguration(_: URLSessionConfiguration) -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func featureStore<M1: Cuckoo.Matchable>(_ store: M1) -> Cuckoo.ClassStubFunction<(FeatureStore), EdgeFeatureHubConfig> where M1.MatchedType == FeatureStore {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureStore)>] = [wrap(matchable: store) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    featureStore(_: FeatureStore) -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func useRest<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable, M3: Cuckoo.Matchable>(_ timeoutInSeconds: M1, requestor: M2, active: M3) -> Cuckoo.ClassStubNoReturnFunction<(Int, FeatureRequestor, Bool)> where M1.MatchedType == Int, M2.MatchedType == FeatureRequestor, M3.MatchedType == Bool {
            let matchers: [Cuckoo.ParameterMatcher<(Int, FeatureRequestor, Bool)>] = [wrap(matchable: timeoutInSeconds) { $0.0 }, wrap(matchable: requestor) { $0.1 }, wrap(matchable: active) { $0.2 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    useRest(_: Int, requestor: FeatureRequestor, active: Bool)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func usagePlugin<M1: Cuckoo.Matchable>(_ plugin: M1) -> Cuckoo.ClassStubFunction<(UsagePlugin), EdgeFeatureHubConfig> where M1.MatchedType == UsagePlugin {
            let matchers: [Cuckoo.ParameterMatcher<(UsagePlugin)>] = [wrap(matchable: plugin) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    usagePlugin(_: UsagePlugin) -> EdgeFeatureHubConfig
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func recordUsage<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable, M3: Cuckoo.Matchable>(_ name: M1, context: M2, params: M3) -> Cuckoo.ClassStubNoReturnFunction<(String, ClientContext, [String: Any])> where M1.MatchedType == String, M2.MatchedType == ClientContext, M3.MatchedType == [String: Any] {
            let matchers: [Cuckoo.ParameterMatcher<(String, ClientContext, [String: Any])>] = [wrap(matchable: name) { $0.0 }, wrap(matchable: context) { $0.1 }, wrap(matchable: params) { $0.2 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    recordUsage(_: String, context: ClientContext, params: [String: Any])
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func getEdge() -> Cuckoo.ClassStubFunction<(), EdgeService> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    getEdge() -> EdgeService
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func newContext() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    newContext() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func start() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    start() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func waitForReadiness<M1: Cuckoo.Matchable>(timeoutInSeconds: M1) -> Cuckoo.ClassStubFunction<(TimeInterval), Readiness> where M1.MatchedType == TimeInterval {
            let matchers: [Cuckoo.ParameterMatcher<(TimeInterval)>] = [wrap(matchable: timeoutInSeconds) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    waitForReadiness(timeoutInSeconds: TimeInterval) async -> Readiness
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func close() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeFeatureHubConfig.self, method:
    """
    close()
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_EdgeFeatureHubConfig: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var _apiKeys: Cuckoo.VerifyProperty<[String]> {
            return .init(manager: cuckoo_manager, name: "_apiKeys", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _baseUrl: Cuckoo.VerifyProperty<String> {
            return .init(manager: cuckoo_manager, name: "_baseUrl", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _featuresUrl: Cuckoo.VerifyProperty<String> {
            return .init(manager: cuckoo_manager, name: "_featuresUrl", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _repo: Cuckoo.VerifyOptionalProperty<Repository> {
            return .init(manager: cuckoo_manager, name: "_repo", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _serverContext: Cuckoo.VerifyOptionalProperty<ClientContext> {
            return .init(manager: cuckoo_manager, name: "_serverContext", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _edge: Cuckoo.VerifyOptionalProperty<EdgeService> {
            return .init(manager: cuckoo_manager, name: "_edge", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var apiKeys: Cuckoo.VerifyReadOnlyProperty<[String]> {
            return .init(manager: cuckoo_manager, name: "apiKeys", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var baseUrl: Cuckoo.VerifyReadOnlyProperty<String> {
            return .init(manager: cuckoo_manager, name: "baseUrl", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var featuresUrl: Cuckoo.VerifyReadOnlyProperty<String> {
            return .init(manager: cuckoo_manager, name: "featuresUrl", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var clientEval: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "clientEval", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var repo: Cuckoo.VerifyReadOnlyProperty<Repository> {
            return .init(manager: cuckoo_manager, name: "repo", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var repository: Cuckoo.VerifyReadOnlyProperty<FeatureRepository> {
            return .init(manager: cuckoo_manager, name: "repository", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func cacheTimeout<M1: Cuckoo.Matchable>(_ timeoutInSeconds: M1) -> Cuckoo.__DoNotUse<(Int), FeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: timeoutInSeconds) { $0 }]
            return cuckoo_manager.verify(
    """
    cacheTimeout(_: Int) -> FeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func passivePolling<M1: Cuckoo.Matchable>(_ intervalInSeconds: M1) -> Cuckoo.__DoNotUse<(Int), EdgeFeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: intervalInSeconds) { $0 }]
            return cuckoo_manager.verify(
    """
    passivePolling(_: Int) throws -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func activePolling<M1: Cuckoo.Matchable>(_ intervalInSeconds: M1) -> Cuckoo.__DoNotUse<(Int), EdgeFeatureHubConfig> where M1.MatchedType == Int {
            let matchers: [Cuckoo.ParameterMatcher<(Int)>] = [wrap(matchable: intervalInSeconds) { $0 }]
            return cuckoo_manager.verify(
    """
    activePolling(_: Int) throws -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func streaming<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(reconnectPolicy: M1, readTimeout: M2) -> Cuckoo.__DoNotUse<(ReconnectPolicy, TimeInterval), EdgeFeatureHubConfig> where M1.MatchedType == ReconnectPolicy, M2.MatchedType == TimeInterval {
            let matchers: [Cuckoo.ParameterMatcher<(ReconnectPolicy, TimeInterval)>] = [wrap(matchable: reconnectPolicy) { $0.0 }, wrap(matchable: readTimeout) { $0.1 }]
            return cuckoo_manager.verify(
    """
    streaming(reconnectPolicy: ReconnectPolicy, readTimeout: TimeInterval) throws -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func useStreaming() -> Cuckoo.__DoNotUse<(), FeatureHubConfig> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    useStreaming() -> FeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func featureSource<M1: Cuckoo.Matchable>(_ source: M1) -> Cuckoo.__DoNotUse<((FeatureSourceTarget) -> EdgeService), EdgeFeatureHubConfig> where M1.MatchedType == (FeatureSourceTarget) -> EdgeService {
            let matchers: [Cuckoo.ParameterMatcher<((FeatureSourceTarget) -> EdgeService)>] = [wrap(matchable: source) { $0 }]
            return cuckoo_manager.verify(
    """
    featureSource(_: @escaping (FeatureSourceTarget) -> EdgeService) -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func headers<M1: Cuckoo.Matchable>(_ headers: M1) -> Cuckoo.__DoNotUse<([String: String]), EdgeFeatureHubConfig> where M1.MatchedType == [String: String] {
            let matchers: [Cuckoo.ParameterMatcher<([String: String])>] = [wrap(matchable: headers) { $0 }]
            return cuckoo_manager.verify(
    """
    headers(_: [String: String]) -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func sessionConfiguration<M1: Cuckoo.Matchable>(_ configuration: M1) -> Cuckoo.__DoNotUse<(URLSessionConfiguration), EdgeFeatureHubConfig> where M1.MatchedType == URLSessionConfiguration {
            let matchers: [Cuckoo.ParameterMatcher<(URLSessionConfiguration)>] = [wrap(matchable: configuration) { $0 }]
            return cuckoo_manager.verify(
    """
    sessionConfiguration(_: URLSessionConfiguration) -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func featureStore<M1: Cuckoo.Matchable>(_ store: M1) -> Cuckoo.__DoNotUse<(FeatureStore), EdgeFeatureHubConfig> where M1.MatchedType == FeatureStore {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureStore)>] = [wrap(matchable: store) { $0 }]
            return cuckoo_manager.verify(
    """
    featureStore(_: FeatureStore) -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func useRest<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable, M3: Cuckoo.Matchable>(_ timeoutInSeconds: M1, requestor: M2, active: M3) -> Cuckoo.__DoNotUse<(Int, FeatureRequestor, Bool), Void> where M1.MatchedType == Int, M2.MatchedType == FeatureRequestor, M3.MatchedType == Bool {
            let matchers: [Cuckoo.ParameterMatcher<(Int, FeatureRequestor, Bool)>] = [wrap(matchable: timeoutInSeconds) { $0.0 }, wrap(matchable: requestor) { $0.1 }, wrap(matchable: active) { $0.2 }]
            return cuckoo_manager.verify(
    """
    useRest(_: Int, requestor: FeatureRequestor, active: Bool)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func usagePlugin<M1: Cuckoo.Matchable>(_ plugin: M1) -> Cuckoo.__DoNotUse<(UsagePlugin), EdgeFeatureHubConfig> where M1.MatchedType == UsagePlugin {
            let matchers: [Cuckoo.ParameterMatcher<(UsagePlugin)>] = [wrap(matchable: plugin) { $0 }]
            return cuckoo_manager.verify(
    """
    usagePlugin(_: UsagePlugin) -> EdgeFeatureHubConfig
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func recordUsage<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable, M3: Cuckoo.Matchable>(_ name: M1, context: M2, params: M3) -> Cuckoo.__DoNotUse<(String, ClientContext, [String: Any]), Void> where M1.MatchedType == String, M2.MatchedType == ClientContext, M3.MatchedType == [String: Any] {
            let matchers: [Cuckoo.ParameterMatcher<(String, ClientContext, [String: Any])>] = [wrap(matchable: name) { $0.0 }, wrap(matchable: context) { $0.1 }, wrap(matchable: params) { $0.2 }]
            return cuckoo_manager.verify(
    """
    recordUsage(_: String, context: ClientContext, params: [String: Any])
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func getEdge() -> Cuckoo.__DoNotUse<(), EdgeService> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    getEdge() -> EdgeService
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func newContext() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    newContext() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func start() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    start() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func waitForReadiness<M1: Cuckoo.Matchable>(timeoutInSeconds: M1) -> Cuckoo.__DoNotUse<(TimeInterval), Readiness> where M1.MatchedType == TimeInterval {
            let matchers: [Cuckoo.ParameterMatcher<(TimeInterval)>] = [wrap(matchable: timeoutInSeconds) { $0 }]
            return cuckoo_manager.verify(
    """
    waitForReadiness(timeoutInSeconds: TimeInterval) async -> Readiness
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func close() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    close()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class EdgeFeatureHubConfigStub: EdgeFeatureHubConfig {
    
    
    
    
    public override var _apiKeys: [String] {
        get {
            return DefaultValueRegistry.defaultValue(for: ([String]).self)
        }
        
        set { }
        
    }
    
    
    
    
    
    public override var _baseUrl: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
        set { }
        
    }
    
    
    
    
    
    public override var _featuresUrl: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
        set { }
        
    }
    
    
    
    
    
    public override var _repo: Repository? {
        get {
            return DefaultValueRegistry.defaultValue(for: (Repository?).self)
        }
        
        set { }
        
    }
    
    
    
    
    
    public override var _serverContext: ClientContext? {
        get {
            return DefaultValueRegistry.defaultValue(for: (ClientContext?).self)
        }
        
        set { }
        
    }
    
    
    
    
    
    public override var _edge: EdgeService? {
        get {
            return DefaultValueRegistry.defaultValue(for: (EdgeService?).self)
        }
        
        set { }
        
    }
    
    
    
    
    
    public override var apiKeys: [String] {
        get {
            return DefaultValueRegistry.defaultValue(for: ([String]).self)
        }
        
    }
    
    
    
    
    
    public override var baseUrl: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
    }
    
    
    
    
    
    public override var featuresUrl: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
    }
    
    
    
    
    
    public override var clientEval: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
    public override var repo: Repository {
        get {
            return DefaultValueRegistry.defaultValue(for: (Repository).self)
        }
        
    }
    
    
    
    
    
    public override var repository: FeatureRepository {
        get {
            return DefaultValueRegistry.defaultValue(for: (FeatureRepository).self)
        }
        
    }
    
    

    

    
    
    
    
    public override func cacheTimeout(_ timeoutInSeconds: Int) -> FeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubConfig).self)
    }
    
    
    
    
    
    public override func passivePolling(_ intervalInSeconds: Int) throws -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func activePolling(_ intervalInSeconds: Int) throws -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func streaming(reconnectPolicy: ReconnectPolicy, readTimeout: TimeInterval) throws -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func useStreaming() -> FeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubConfig).self)
    }
    
    
    
    
    
    public override func featureSource(_ source: @escaping (FeatureSourceTarget) -> EdgeService) -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func headers(_ headers: [String: String]) -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func sessionConfiguration(_ configuration: URLSessionConfiguration) -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func featureStore(_ store: FeatureStore) -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func useRest(_ timeoutInSeconds: Int, requestor: FeatureRequestor, active: Bool)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public override func usagePlugin(_ plugin: UsagePlugin) -> EdgeFeatureHubConfig  {
        return DefaultValueRegistry.defaultValue(for: (EdgeFeatureHubConfig).self)
    }
    
    
    
    
    
    public override func recordUsage(_ name: String, context: ClientContext, params: [String: Any])   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public override func getEdge() -> EdgeService  {
        return DefaultValueRegistry.defaultValue(for: (EdgeService).self)
    }
    
    
    
    
    
    public override func newContext() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func start() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func waitForReadiness(timeoutInSeconds: TimeInterval) async -> Readiness  {
        return DefaultValueRegistry.defaultValue(for: (Readiness).self)
    }
    
    
    
    
    
    public override func close()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
}





// MARK: - Mocks generated from file: Sources/featurehub_swift_sdk/context.swift at 2026-12-22 07:45:59 +0000


import Cuckoo
@testable import featurehub_swift_sdk

import Foundation






public class MockClientContext: ClientContext, Cuckoo.ProtocolMock {
    
    public typealias MocksType = ClientContext
    
    public typealias Stubbing = __StubbingProxy_ClientContext
    public typealias Verification = __VerificationProxy_ClientContext

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: ClientContext?

    public func enableDefaultImplementation(_ stub: ClientContext) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
    public var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    

    

    
    
    
    
    public func user(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    user(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.user(value))
        
    }
    
    
    
    
    
    public func session(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    session(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.session(value))
        
    }
    
    
    
    
    
    public func country(_ value: StrategyAttributeCountryName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.country(value))
        
    }
    
    
    
    
    
    public func device(_ value: StrategyAttributeDeviceName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.device(value))
        
    }
    
    
    
    
    
    public func platform(_ value: StrategyAttributePlatformName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.platform(value))
        
    }
    
    
    
    
    
    public func version(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    version(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.version(value))
        
    }
    
    
    
    
    
    public func attribute(_ key: String, _ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attribute(_: String, _: String) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.attribute(key, value))
        
    }
    
    
    
    
    
    public func attributes(_ key: String, _ value: [String]) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.attributes(key, value))
        
    }
    
    
    
    
    
    public func clear() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    clear() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.clear())
        
    }
    
    
    
    
    
    public func attr(_ key: String) -> [String]? {
        
    return cuckoo_manager.call(
    """
    attr(_: String) -> [String]?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.attr(key))
        
    }
    
    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    
    
    
    
    public func enabled(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    enabled(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.enabled(key))
        
    }
    
    
    
    
    
    public func hasValue(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    hasValue(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.hasValue(key))
        
    }
    
    
    
    
    
    public func number(_ key: String) -> Double? {
        
    return cuckoo_manager.call(
    """
    number(_: String) -> Double?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.number(key))
        
    }
    
    
    
    
    
    public func string(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    string(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.string(key))
        
    }
    
    
    
    
    
    public func json(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    json(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.json(key))
        
    }
    
    
    
    
    
    public func flag(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    flag(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.flag(key))
        
    }
    
    
    
    
    
    public func exists(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    exists(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.exists(key))
        
    }
    
    
    
    
    
    public func build() async -> ClientContext {
        
    return await cuckoo_manager.call(
    """
    build() async -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.build())
        
    }
    
    

    public struct __StubbingProxy_ClientContext: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var readiness: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockClientContext, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    user(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    session(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    version(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ProtocolStubFunction<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    attribute(_: String, _: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ProtocolStubFunction<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func clear() -> Cuckoo.ProtocolStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    clear() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    attr(_: String) -> [String]?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    enabled(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    hasValue(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    number(_: String) -> Double?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    string(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    json(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    flag(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    exists(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func build() -> Cuckoo.ProtocolStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockClientContext.self, method:
    """
    build() async -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_ClientContext: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    user(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    session(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    version(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attribute(_: String, _: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func clear() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    clear() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    attr(_: String) -> [String]?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    enabled(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    hasValue(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    number(_: String) -> Double?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    string(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    json(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    flag(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    exists(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func build() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    build() async -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class ClientContextStub: ClientContext {
    
    
    
    
    public var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    

    

    
    
    
    
    public func user(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func session(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func country(_ value: StrategyAttributeCountryName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func device(_ value: StrategyAttributeDeviceName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func platform(_ value: StrategyAttributePlatformName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func version(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func attribute(_ key: String, _ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func attributes(_ key: String, _ value: [String]) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func clear() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func attr(_ key: String) -> [String]?  {
        return DefaultValueRegistry.defaultValue(for: ([String]?).self)
    }
    
    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
    
    
    
    public func enabled(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public func hasValue(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public func number(_ key: String) -> Double?  {
        return DefaultValueRegistry.defaultValue(for: (Double?).self)
    }
    
    
    
    
    
    public func string(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public func json(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public func flag(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public func exists(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public func build() async -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
}










public class MockBaseClientContext: BaseClientContext, Cuckoo.ClassMock {
    
    public typealias MocksType = BaseClientContext
    
    public typealias Stubbing = __StubbingProxy_BaseClientContext
    public typealias Verification = __VerificationProxy_BaseClientContext

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: true)

    
    private var __defaultImplStub: BaseClientContext?

    public func enableDefaultImplementation(_ stub: BaseClientContext) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
    public override var attributes: [String: [String]] {
        get {
            return cuckoo_manager.getter("attributes",
                superclassCall:
                    
                    super.attributes
                    ,
                defaultCall: __defaultImplStub!.attributes)
        }
        
    }
    
    
    
    
    
    public override var evaluationAttributes: EvaluationAttributes {
        get {
            return cuckoo_manager.getter("evaluationAttributes",
                superclassCall:
                    
                    super.evaluationAttributes
                    ,
                defaultCall: __defaultImplStub!.evaluationAttributes)
        }
        
    }
    
    
    
    
    
    public override var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    super.readiness
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    

    

    
    
    
    
    public override func replaceAttributes(_ attributes: [String: [String]])  {
        
    return cuckoo_manager.call(
    """
    replaceAttributes(_: [String: [String]])
    """,
            parameters: (attributes),
            escapingParameters: (attributes),
            superclassCall:
                
                super.replaceAttributes(attributes)
                ,
            defaultCall: __defaultImplStub!.replaceAttributes(attributes))
        
    }
    
    
    
    
    
    public override func user(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    user(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.user(value)
                ,
            defaultCall: __defaultImplStub!.user(value))
        
    }
    
    
    
    
    
    public override func session(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    session(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.session(value)
                ,
            defaultCall: __defaultImplStub!.session(value))
        
    }
    
    
    
    
    
    public override func country(_ value: StrategyAttributeCountryName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.country(value)
                ,
            defaultCall: __defaultImplStub!.country(value))
        
    }
    
    
    
    
    
    public override func device(_ value: StrategyAttributeDeviceName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.device(value)
                ,
            defaultCall: __defaultImplStub!.device(value))
        
    }
    
    
    
    
    
    public override func platform(_ value: StrategyAttributePlatformName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.platform(value)
                ,
            defaultCall: __defaultImplStub!.platform(value))
        
    }
    
    
    
    
    
    public override func version(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    version(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.version(value)
                ,
            defaultCall: __defaultImplStub!.version(value))
        
    }
    
    
    
    
    
    public override func attribute(_ key: String, _ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attribute(_: String, _: String) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                super.attribute(key, value)
                ,
            defaultCall: __defaultImplStub!.attribute(key, value))
        
    }
    
    
    
    
    
    public override func attributes(_ key: String, _ value: [String]) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                super.attributes(key, value)
                ,
            defaultCall: __defaultImplStub!.attributes(key, value))
        
    }
    
    
    
    
    
    public override func clear() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    clear() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.clear()
                ,
            defaultCall: __defaultImplStub!.clear())
        
    }
    
    
    
    
    
    public override func attr(_ key: String) -> [String]? {
        
    return cuckoo_manager.call(
    """
    attr(_: String) -> [String]?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.attr(key)
                ,
            defaultCall: __defaultImplStub!.attr(key))
        
    }
    
    
    
    
    
    public override func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.feature(key)
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    
    
    
    
    public override func enabled(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    enabled(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.enabled(key)
                ,
            defaultCall: __defaultImplStub!.enabled(key))
        
    }
    
    
    
    
    
    public override func hasValue(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    hasValue(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.hasValue(key)
                ,
            defaultCall: __defaultImplStub!.hasValue(key))
        
    }
    
    
    
    
    
    public override func number(_ key: String) -> Double? {
        
    return cuckoo_manager.call(
    """
    number(_: String) -> Double?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.number(key)
                ,
            defaultCall: __defaultImplStub!.number(key))
        
    }
    
    
    
    
    
    public override func string(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    string(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.string(key)
                ,
            defaultCall: __defaultImplStub!.string(key))
        
    }
    
    
    
    
    
    public override func json(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    json(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.json(key)
                ,
            defaultCall: __defaultImplStub!.json(key))
        
    }
    
    
    
    
    
    public override func flag(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    flag(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.flag(key)
                ,
            defaultCall: __defaultImplStub!.flag(key))
        
    }
    
    
    
    
    
    public override func exists(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    exists(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.exists(key)
                ,
            defaultCall: __defaultImplStub!.exists(key))
        
    }
    
    
    
    
    
    public override func build() async -> ClientContext {
        
    return await cuckoo_manager.call(
    """
    build() async -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                await super.build()
                ,
            defaultCall: await __defaultImplStub!.build())
        
    }
    
    
    
    
    
    public override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async {
        
    return await cuckoo_manager.call(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """,
            parameters: (key, id, val, valueType),
            escapingParameters: (key, id, val, valueType),
            superclassCall:
                
                await super.used(key, id, val, valueType)
                ,
            defaultCall: await __defaultImplStub!.used(key, id, val, valueType))
        
    }
    
    

    public struct __StubbingProxy_BaseClientContext: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var attributes: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockBaseClientContext, [String: [String]]> {
            return .init(manager: cuckoo_manager, name: "attributes")
        }
        
        
        
        
        var evaluationAttributes: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockBaseClientContext, EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes")
        }
        
        
        
        
        var readiness: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockBaseClientContext, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        
        func replaceAttributes<M1: Cuckoo.Matchable>(_ attributes: M1) -> Cuckoo.ClassStubNoReturnFunction<([String: [String]])> where M1.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String: [String]])>] = [wrap(matchable: attributes) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    replaceAttributes(_: [String: [String]])
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    user(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    session(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    version(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ClassStubFunction<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    attribute(_: String, _: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ClassStubFunction<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func clear() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    clear() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    attr(_: String) -> [String]?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    enabled(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    hasValue(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    number(_: String) -> Double?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    string(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    json(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    flag(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    exists(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func build() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    build() async -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.ClassStubNoReturnFunction<(String, UUID?, Any?, FeatureValueType)> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return .init(stub: cuckoo_manager.createStub(for: MockBaseClientContext.self, method:
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_BaseClientContext: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var attributes: Cuckoo.VerifyReadOnlyProperty<[String: [String]]> {
            return .init(manager: cuckoo_manager, name: "attributes", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var evaluationAttributes: Cuckoo.VerifyReadOnlyProperty<EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func replaceAttributes<M1: Cuckoo.Matchable>(_ attributes: M1) -> Cuckoo.__DoNotUse<([String: [String]]), Void> where M1.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String: [String]])>] = [wrap(matchable: attributes) { $0 }]
            return cuckoo_manager.verify(
    """
    replaceAttributes(_: [String: [String]])
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    user(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    session(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    version(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attribute(_: String, _: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func clear() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    clear() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    attr(_: String) -> [String]?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    enabled(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    hasValue(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    number(_: String) -> Double?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    string(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    json(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    flag(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    exists(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func build() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    build() async -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.__DoNotUse<(String, UUID?, Any?, FeatureValueType), Void> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return cuckoo_manager.verify(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class BaseClientContextStub: BaseClientContext {
    
    
    
    
    public override var attributes: [String: [String]] {
        get {
            return DefaultValueRegistry.defaultValue(for: ([String: [String]]).self)
        }
        
    }
    
    
    
    
    
    public override var evaluationAttributes: EvaluationAttributes {
        get {
            return DefaultValueRegistry.defaultValue(for: (EvaluationAttributes).self)
        }
        
    }
    
    
    
    
    
    public override var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    

    

    
    
    
    
    public override func replaceAttributes(_ attributes: [String: [String]])   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public override func user(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func session(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func country(_ value: StrategyAttributeCountryName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func device(_ value: StrategyAttributeDeviceName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func platform(_ value: StrategyAttributePlatformName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func version(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attribute(_ key: String, _ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attributes(_ key: String, _ value: [String]) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func clear() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attr(_ key: String) -> [String]?  {
        return DefaultValueRegistry.defaultValue(for: ([String]?).self)
    }
    
    
    
    
    
    public override func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
    
    
    
    public override func enabled(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public override func hasValue(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public override func number(_ key: String) -> Double?  {
        return DefaultValueRegistry.defaultValue(for: (Double?).self)
    }
    
    
    
    
    
    public override func string(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public override func json(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public override func flag(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public override func exists(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public override func build() async -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
}





// MARK: - Mocks generated from file: Sources/featurehub_swift_sdk/featurehub_swift_sdk.swift at 2026-12-22 07:45:59 +0000


import Cuckoo
@testable import featurehub_swift_sdk

import Foundation






public class MockEdgeService: EdgeService, Cuckoo.ProtocolMock {
    
    public typealias MocksType = EdgeService
    
    public typealias Stubbing = __StubbingProxy_EdgeService
    public typealias Verification = __VerificationProxy_EdgeService

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: EdgeService?

    public func enableDefaultImplementation(_ stub: EdgeService) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    
    
    
    
    public func poll() async {
        
    return await cuckoo_manager.call(
    """
    poll() async
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.poll())
        
    }
    
    
    
    
    
    public func context_change(_ new_header: String) async {
        
    return await cuckoo_manager.call(
    """
    context_change(_: String) async
    """,
            parameters: (new_header),
            escapingParameters: (new_header),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.context_change(new_header))
        
    }
    
    
    
    
    
    public func close()  {
        
    return cuckoo_manager.call(
    """
    close()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.close())
        
    }
    
    

    public struct __StubbingProxy_EdgeService: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        
        func poll() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeService.self, method:
    """
    poll() async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func context_change<M1: Cuckoo.Matchable>(_ new_header: M1) -> Cuckoo.ProtocolStubNoReturnFunction<(String)> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: new_header) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeService.self, method:
    """
    context_change(_: String) async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func close() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockEdgeService.self, method:
    """
    close()
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_EdgeService: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
        
        
        @discardableResult
        func poll() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    poll() async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func context_change<M1: Cuckoo.Matchable>(_ new_header: M1) -> Cuckoo.__DoNotUse<(String), Void> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: new_header) { $0 }]
            return cuckoo_manager.verify(
    """
    context_change(_: String) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func close() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    close()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class EdgeServiceStub: EdgeService {
    

    

    
    
    
    
    public func poll() async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func context_change(_ new_header: String) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func close()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
}










public class MockFeatureRepository: FeatureRepository, Cuckoo.ProtocolMock {
    
    public typealias MocksType = FeatureRepository
    
    public typealias Stubbing = __StubbingProxy_FeatureRepository
    public typealias Verification = __VerificationProxy_FeatureRepository

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: FeatureRepository?

    public func enableDefaultImplementation(_ stub: FeatureRepository) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
    public var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    
    
    
    
    public var connectionFailed: Bool {
        get {
            return cuckoo_manager.getter("connectionFailed",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.connectionFailed)
        }
        
    }
    
    
    
    
    
    public var environmentStale: Bool {
        get {
            return cuckoo_manager.getter("environmentStale",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.environmentStale)
        }
        
    }
    
    

    

    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    
    
    
    
    public func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)  {
        
    return cuckoo_manager.call(
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """,
            parameters: (allowOverrideLock, interceptor),
            escapingParameters: (allowOverrideLock, interceptor),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.registerFeatureValueInterceptor(allowOverrideLock: allowOverrideLock, interceptor: interceptor))
        
    }
    
    
    
    
    
    public func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addReadinessListener(listener))
        
    }
    
    
    
    
    
    public func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addConnectionEventListener(listener))
        
    }
    
    
    
    
    
    public func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addFeaturesChangedListener(listener))
        
    }
    
    
    
    
    
    public func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addRawFeatureUpdateListener(listener))
        
    }
    
    

    public struct __StubbingProxy_FeatureRepository: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var readiness: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureRepository, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        var connectionFailed: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureRepository, Bool> {
            return .init(manager: cuckoo_manager, name: "connectionFailed")
        }
        
        
        
        
        var environmentStale: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockFeatureRepository, Bool> {
            return .init(manager: cuckoo_manager, name: "environmentStale")
        }
        
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureRepository.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func registerFeatureValueInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(allowOverrideLock: M1, interceptor: M2) -> Cuckoo.ProtocolStubNoReturnFunction<(Bool, FeatureValueInterceptor)> where M1.MatchedType == Bool, M2.MatchedType == FeatureValueInterceptor {
            let matchers: [Cuckoo.ParameterMatcher<(Bool, FeatureValueInterceptor)>] = [wrap(matchable: allowOverrideLock) { $0.0 }, wrap(matchable: interceptor) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureRepository.self, method:
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addReadinessListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((Readiness) -> Void), FeatureHubListener> where M1.MatchedType == (Readiness) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Readiness) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureRepository.self, method:
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addConnectionEventListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((ConnectionEvent) -> Void), FeatureHubListener> where M1.MatchedType == (ConnectionEvent) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((ConnectionEvent) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureRepository.self, method:
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addFeaturesChangedListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((Set<String>) -> Void), FeatureHubListener> where M1.MatchedType == (Set<String>) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Set<String>) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureRepository.self, method:
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addRawFeatureUpdateListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((RawFeatureUpdate) -> Void), FeatureHubListener> where M1.MatchedType == (RawFeatureUpdate) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RawFeatureUpdate) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureRepository.self, method:
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_FeatureRepository: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var connectionFailed: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "connectionFailed", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var environmentStale: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "environmentStale", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func registerFeatureValueInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(allowOverrideLock: M1, interceptor: M2) -> Cuckoo.__DoNotUse<(Bool, FeatureValueInterceptor), Void> where M1.MatchedType == Bool, M2.MatchedType == FeatureValueInterceptor {
            let matchers: [Cuckoo.ParameterMatcher<(Bool, FeatureValueInterceptor)>] = [wrap(matchable: allowOverrideLock) { $0.0 }, wrap(matchable: interceptor) { $0.1 }]
            return cuckoo_manager.verify(
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addReadinessListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((Readiness) -> Void), FeatureHubListener> where M1.MatchedType == (Readiness) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Readiness) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addConnectionEventListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((ConnectionEvent) -> Void), FeatureHubListener> where M1.MatchedType == (ConnectionEvent) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((ConnectionEvent) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addFeaturesChangedListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((Set<String>) -> Void), FeatureHubListener> where M1.MatchedType == (Set<String>) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Set<String>) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addRawFeatureUpdateListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((RawFeatureUpdate) -> Void), FeatureHubListener> where M1.MatchedType == (RawFeatureUpdate) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RawFeatureUpdate) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class FeatureRepositoryStub: FeatureRepository {
    
    
    
    
    public var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    
    
    
    
    public var connectionFailed: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
    public var environmentStale: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    

    

    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
    
    
    
    public func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
    public func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
    public func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
    public func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
}





// MARK: - Mocks generated from file: Sources/featurehub_swift_sdk/features.swift at 2026-12-22 07:45:59 +0000


import Cuckoo
@testable import featurehub_swift_sdk

import Foundation






public class MockRepositoryFeatureState: RepositoryFeatureState, Cuckoo.ProtocolMock {
    
    public typealias MocksType = RepositoryFeatureState
    
    public typealias Stubbing = __StubbingProxy_RepositoryFeatureState
    public typealias Verification = __VerificationProxy_RepositoryFeatureState

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: RepositoryFeatureState?

    public func enableDefaultImplementation(_ stub: RepositoryFeatureState) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
    public var key: String {
        get {
            return cuckoo_manager.getter("key",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.key)
        }
        
    }
    
    
    
    
    
    public var exists: Bool {
        get {
            return cuckoo_manager.getter("exists",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.exists)
        }
        
    }
    
    
    
    
    
    public var locked: Bool {
        get {
            return cuckoo_manager.getter("locked",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.locked)
        }
        
    }
    
    
    
    
    
    public var id: UUID? {
        get {
            return cuckoo_manager.getter("id",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.id)
        }
        
    }
    
    
    
    
    
    public var featureType: FeatureValueType? {
        get {
            return cuckoo_manager.getter("featureType",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.featureType)
        }
        
    }
    
    
    
    
    
    public var version: Int64 {
        get {
            return cuckoo_manager.getter("version",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.version)
        }
        
    }
    
    
    
    
    
    public var string: String? {
        get {
            return cuckoo_manager.getter("string",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.string)
        }
        
    }
    
    
    
    
    
    public var number: Double? {
        get {
            return cuckoo_manager.getter("number",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.number)
        }
        
    }
    
    
    
    
    
    public var json: String? {
        get {
            return cuckoo_manager.getter("json",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.json)
        }
        
    }
    
    
    
    
    
    public var flag: Bool? {
        get {
            return cuckoo_manager.getter("flag",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.flag)
        }
        
    }
    
    
    
    
    
    public var enabled: Bool {
        get {
            return cuckoo_manager.getter("enabled",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.enabled)
        }
        
    }
    
    
    
    
    
    public var hasValue: Bool {
        get {
            return cuckoo_manager.getter("hasValue",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.hasValue)
        }
        
    }
    
    

    

    
    
    
    
    public func addListener(_ listener: @escaping (RepositoryFeatureState) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addListener(_: @escaping (RepositoryFeatureState) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addListener(listener))
        
    }
    
    

    public struct __StubbingProxy_RepositoryFeatureState: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var key: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, String> {
            return .init(manager: cuckoo_manager, name: "key")
        }
        
        
        
        
        var exists: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, Bool> {
            return .init(manager: cuckoo_manager, name: "exists")
        }
        
        
        
        
        var locked: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, Bool> {
            return .init(manager: cuckoo_manager, name: "locked")
        }
        
        
        
        
        var id: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, UUID?> {
            return .init(manager: cuckoo_manager, name: "id")
        }
        
        
        
        
        var featureType: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, FeatureValueType?> {
            return .init(manager: cuckoo_manager, name: "featureType")
        }
        
        
        
        
        var version: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, Int64> {
            return .init(manager: cuckoo_manager, name: "version")
        }
        
        
        
        
        var string: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, String?> {
            return .init(manager: cuckoo_manager, name: "string")
        }
        
        
        
        
        var number: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, Double?> {
            return .init(manager: cuckoo_manager, name: "number")
        }
        
        
        
        
        var json: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, String?> {
            return .init(manager: cuckoo_manager, name: "json")
        }
        
        
        
        
        var flag: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, Bool?> {
            return .init(manager: cuckoo_manager, name: "flag")
        }
        
        
        
        
        var enabled: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, Bool> {
            return .init(manager: cuckoo_manager, name: "enabled")
        }
        
        
        
        
        var hasValue: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockRepositoryFeatureState, Bool> {
            return .init(manager: cuckoo_manager, name: "hasValue")
        }
        
        
        
        
        
        func addListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((RepositoryFeatureState) -> Void), FeatureHubListener> where M1.MatchedType == (RepositoryFeatureState) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RepositoryFeatureState) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepositoryFeatureState.self, method:
    """
    addListener(_: @escaping (RepositoryFeatureState) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_RepositoryFeatureState: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var key: Cuckoo.VerifyReadOnlyProperty<String> {
            return .init(manager: cuckoo_manager, name: "key", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var exists: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "exists", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var locked: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "locked", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var id: Cuckoo.VerifyReadOnlyProperty<UUID?> {
            return .init(manager: cuckoo_manager, name: "id", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var featureType: Cuckoo.VerifyReadOnlyProperty<FeatureValueType?> {
            return .init(manager: cuckoo_manager, name: "featureType", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var version: Cuckoo.VerifyReadOnlyProperty<Int64> {
            return .init(manager: cuckoo_manager, name: "version", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var string: Cuckoo.VerifyReadOnlyProperty<String?> {
            return .init(manager: cuckoo_manager, name: "string", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var number: Cuckoo.VerifyReadOnlyProperty<Double?> {
            return .init(manager: cuckoo_manager, name: "number", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var json: Cuckoo.VerifyReadOnlyProperty<String?> {
            return .init(manager: cuckoo_manager, name: "json", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var flag: Cuckoo.VerifyReadOnlyProperty<Bool?> {
            return .init(manager: cuckoo_manager, name: "flag", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var enabled: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "enabled", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var hasValue: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "hasValue", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func addListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((RepositoryFeatureState) -> Void), FeatureHubListener> where M1.MatchedType == (RepositoryFeatureState) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RepositoryFeatureState) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addListener(_: @escaping (RepositoryFeatureState) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class RepositoryFeatureStateStub: RepositoryFeatureState {
    
    
    
    
    public var key: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
    }
    
    
    
    
    
    public var exists: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
    public var locked: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
    public var id: UUID? {
        get {
            return DefaultValueRegistry.defaultValue(for: (UUID?).self)
        }
        
    }
    
    
    
    
    
    public var featureType: FeatureValueType? {
        get {
            return DefaultValueRegistry.defaultValue(for: (FeatureValueType?).self)
        }
        
    }
    
    
    
    
    
    public var version: Int64 {
        get {
            return DefaultValueRegistry.defaultValue(for: (Int64).self)
        }
        
    }
    
    
    
    
    
    public var string: String? {
        get {
            return DefaultValueRegistry.defaultValue(for: (String?).self)
        }
        
    }
    
    
    
    
    
    public var number: Double? {
        get {
            return DefaultValueRegistry.defaultValue(for: (Double?).self)
        }
        
    }
    
    
    
    
    
    public var json: String? {
        get {
            return DefaultValueRegistry.defaultValue(for: (String?).self)
        }
        
    }
    
    
    
    
    
    public var flag: Bool? {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool?).self)
        }
        
    }
    
    
    
    
    
    public var enabled: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
    public var hasValue: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    

    

    
    
    
    
    public func addListener(_ listener: @escaping (RepositoryFeatureState) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
}





// MARK: - Mocks generated from file: Sources/featurehub_swift_sdk/internal/internal_context.swift at 2026-12-22 07:45:59 +0000


import Cuckoo
@testable import featurehub_swift_sdk

import Foundation






 class MockInternalContext: InternalContext, Cuckoo.ProtocolMock {
    
     typealias MocksType = InternalContext
    
     typealias Stubbing = __StubbingProxy_InternalContext
     typealias Verification = __VerificationProxy_InternalContext

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: InternalContext?

     func enableDefaultImplementation(_ stub: InternalContext) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
     var evaluationAttributes: EvaluationAttributes {
        get {
            return cuckoo_manager.getter("evaluationAttributes",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.evaluationAttributes)
        }
        
    }
    
    
    
    
    
    public var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    

    

    
    
    
    
     func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async {
        
    return await cuckoo_manager.call(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """,
            parameters: (key, id, val, valueType),
            escapingParameters: (key, id, val, valueType),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.used(key, id, val, valueType))
        
    }
    
    
    
    
    
    public func user(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    user(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.user(value))
        
    }
    
    
    
    
    
    public func session(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    session(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.session(value))
        
    }
    
    
    
    
    
    public func country(_ value: StrategyAttributeCountryName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.country(value))
        
    }
    
    
    
    
    
    public func device(_ value: StrategyAttributeDeviceName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.device(value))
        
    }
    
    
    
    
    
    public func platform(_ value: StrategyAttributePlatformName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.platform(value))
        
    }
    
    
    
    
    
    public func version(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    version(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.version(value))
        
    }
    
    
    
    
    
    public func attribute(_ key: String, _ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attribute(_: String, _: String) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.attribute(key, value))
        
    }
    
    
    
    
    
    public func attributes(_ key: String, _ value: [String]) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.attributes(key, value))
        
    }
    
    
    
    
    
    public func clear() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    clear() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.clear())
        
    }
    
    
    
    
    
    public func attr(_ key: String) -> [String]? {
        
    return cuckoo_manager.call(
    """
    attr(_: String) -> [String]?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.attr(key))
        
    }
    
    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    
    
    
    
    public func enabled(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    enabled(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.enabled(key))
        
    }
    
    
    
    
    
    public func hasValue(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    hasValue(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.hasValue(key))
        
    }
    
    
    
    
    
    public func number(_ key: String) -> Double? {
        
    return cuckoo_manager.call(
    """
    number(_: String) -> Double?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.number(key))
        
    }
    
    
    
    
    
    public func string(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    string(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.string(key))
        
    }
    
    
    
    
    
    public func json(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    json(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.json(key))
        
    }
    
    
    
    
    
    public func flag(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    flag(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.flag(key))
        
    }
    
    
    
    
    
    public func exists(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    exists(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.exists(key))
        
    }
    
    
    
    
    
    public func build() async -> ClientContext {
        
    return await cuckoo_manager.call(
    """
    build() async -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.build())
        
    }
    
    

     struct __StubbingProxy_InternalContext: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var evaluationAttributes: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockInternalContext, EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes")
        }
        
        
        
        
        var readiness: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockInternalContext, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.ProtocolStubNoReturnFunction<(String, UUID?, Any?, FeatureValueType)> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    user(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    session(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ProtocolStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    version(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ProtocolStubFunction<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    attribute(_: String, _: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ProtocolStubFunction<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func clear() -> Cuckoo.ProtocolStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    clear() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    attr(_: String) -> [String]?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    enabled(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    hasValue(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    number(_: String) -> Double?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    string(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    json(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    flag(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    exists(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func build() -> Cuckoo.ProtocolStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockInternalContext.self, method:
    """
    build() async -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_InternalContext: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var evaluationAttributes: Cuckoo.VerifyReadOnlyProperty<EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.__DoNotUse<(String, UUID?, Any?, FeatureValueType), Void> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return cuckoo_manager.verify(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    user(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    session(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    version(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attribute(_: String, _: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func clear() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    clear() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    attr(_: String) -> [String]?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    enabled(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    hasValue(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    number(_: String) -> Double?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    string(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    json(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    flag(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    exists(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func build() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    build() async -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class InternalContextStub: InternalContext {
    
    
    
    
     var evaluationAttributes: EvaluationAttributes {
        get {
            return DefaultValueRegistry.defaultValue(for: (EvaluationAttributes).self)
        }
        
    }
    
    
    
    
    
    public var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    

    

    
    
    
    
     func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func user(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func session(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func country(_ value: StrategyAttributeCountryName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func device(_ value: StrategyAttributeDeviceName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func platform(_ value: StrategyAttributePlatformName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func version(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func attribute(_ key: String, _ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func attributes(_ key: String, _ value: [String]) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func clear() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public func attr(_ key: String) -> [String]?  {
        return DefaultValueRegistry.defaultValue(for: ([String]?).self)
    }
    
    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
    
    
    
    public func enabled(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public func hasValue(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public func number(_ key: String) -> Double?  {
        return DefaultValueRegistry.defaultValue(for: (Double?).self)
    }
    
    
    
    
    
    public func string(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public func json(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public func flag(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public func exists(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public func build() async -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
}










 class MockContextAttributesAware: ContextAttributesAware, Cuckoo.ProtocolMock {
    
     typealias MocksType = ContextAttributesAware
    
     typealias Stubbing = __StubbingProxy_ContextAttributesAware
     typealias Verification = __VerificationProxy_ContextAttributesAware

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: ContextAttributesAware?

     func enableDefaultImplementation(_ stub: ContextAttributesAware) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    
    
    
    
     func context_change(_ newHeader: String, attributes: [String: [String]]) async {
        
    return await cuckoo_manager.call(
    """
    context_change(_: String, attributes: [String: [String]]) async
    """,
            parameters: (newHeader, attributes),
            escapingParameters: (newHeader, attributes),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.context_change(newHeader, attributes: attributes))
        
    }
    
    

     struct __StubbingProxy_ContextAttributesAware: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        
        func context_change<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ newHeader: M1, attributes: M2) -> Cuckoo.ProtocolStubNoReturnFunction<(String, [String: [String]])> where M1.MatchedType == String, M2.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String: [String]])>] = [wrap(matchable: newHeader) { $0.0 }, wrap(matchable: attributes) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockContextAttributesAware.self, method:
    """
    context_change(_: String, attributes: [String: [String]]) async
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_ContextAttributesAware: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
        
        
        @discardableResult
        func context_change<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ newHeader: M1, attributes: M2) -> Cuckoo.__DoNotUse<(String, [String: [String]]), Void> where M1.MatchedType == String, M2.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String: [String]])>] = [wrap(matchable: newHeader) { $0.0 }, wrap(matchable: attributes) { $0.1 }]
            return cuckoo_manager.verify(
    """
    context_change(_: String, attributes: [String: [String]]) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class ContextAttributesAwareStub: ContextAttributesAware {
    

    

    
    
    
    
     func context_change(_ newHeader: String, attributes: [String: [String]]) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
}










 class MockClientEvalFeatureContext: ClientEvalFeatureContext, Cuckoo.ClassMock {
    
     typealias MocksType = ClientEvalFeatureContext
    
     typealias Stubbing = __StubbingProxy_ClientEvalFeatureContext
     typealias Verification = __VerificationProxy_ClientEvalFeatureContext

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: true)

    
    private var __defaultImplStub: ClientEvalFeatureContext?

     func enableDefaultImplementation(_ stub: ClientEvalFeatureContext) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
     override var attributes: [String: [String]] {
        get {
            return cuckoo_manager.getter("attributes",
                superclassCall:
                    
                    super.attributes
                    ,
                defaultCall: __defaultImplStub!.attributes)
        }
        
    }
    
    
    
    
    
     override var evaluationAttributes: EvaluationAttributes {
        get {
            return cuckoo_manager.getter("evaluationAttributes",
                superclassCall:
                    
                    super.evaluationAttributes
                    ,
                defaultCall: __defaultImplStub!.evaluationAttributes)
        }
        
    }
    
    
    
    
    
    public override var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    super.readiness
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    

    

    
    
    
    
     override func build() async -> ClientContext {
        
    return await cuckoo_manager.call(
    """
    build() async -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                await super.build()
                ,
            defaultCall: await __defaultImplStub!.build())
        
    }
    
    
    
    
    
     override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async {
        
    return await cuckoo_manager.call(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """,
            parameters: (key, id, val, valueType),
            escapingParameters: (key, id, val, valueType),
            superclassCall:
                
                await super.used(key, id, val, valueType)
                ,
            defaultCall: await __defaultImplStub!.used(key, id, val, valueType))
        
    }
    
    
    
    
    
     override func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.feature(key)
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    
    
    
    
     override func replaceAttributes(_ attributes: [String: [String]])  {
        
    return cuckoo_manager.call(
    """
    replaceAttributes(_: [String: [String]])
    """,
            parameters: (attributes),
            escapingParameters: (attributes),
            superclassCall:
                
                super.replaceAttributes(attributes)
                ,
            defaultCall: __defaultImplStub!.replaceAttributes(attributes))
        
    }
    
    
    
    
    
    public override func user(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    user(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.user(value)
                ,
            defaultCall: __defaultImplStub!.user(value))
        
    }
    
    
    
    
    
    public override func session(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    session(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.session(value)
                ,
            defaultCall: __defaultImplStub!.session(value))
        
    }
    
    
    
    
    
    public override func country(_ value: StrategyAttributeCountryName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.country(value)
                ,
            defaultCall: __defaultImplStub!.country(value))
        
    }
    
    
    
    
    
    public override func device(_ value: StrategyAttributeDeviceName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.device(value)
                ,
            defaultCall: __defaultImplStub!.device(value))
        
    }
    
    
    
    
    
    public override func platform(_ value: StrategyAttributePlatformName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.platform(value)
                ,
            defaultCall: __defaultImplStub!.platform(value))
        
    }
    
    
    
    
    
    public override func version(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    version(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.version(value)
                ,
            defaultCall: __defaultImplStub!.version(value))
        
    }
    
    
    
    
    
    public override func attribute(_ key: String, _ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attribute(_: String, _: String) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                super.attribute(key, value)
                ,
            defaultCall: __defaultImplStub!.attribute(key, value))
        
    }
    
    
    
    
    
    public override func attributes(_ key: String, _ value: [String]) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                super.attributes(key, value)
                ,
            defaultCall: __defaultImplStub!.attributes(key, value))
        
    }
    
    
    
    
    
    public override func clear() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    clear() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.clear()
                ,
            defaultCall: __defaultImplStub!.clear())
        
    }
    
    
    
    
    
    public override func attr(_ key: String) -> [String]? {
        
    return cuckoo_manager.call(
    """
    attr(_: String) -> [String]?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.attr(key)
                ,
            defaultCall: __defaultImplStub!.attr(key))
        
    }
    
    
    
    
    
    public override func enabled(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    enabled(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.enabled(key)
                ,
            defaultCall: __defaultImplStub!.enabled(key))
        
    }
    
    
    
    
    
    public override func hasValue(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    hasValue(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.hasValue(key)
                ,
            defaultCall: __defaultImplStub!.hasValue(key))
        
    }
    
    
    
    
    
    public override func number(_ key: String) -> Double? {
        
    return cuckoo_manager.call(
    """
    number(_: String) -> Double?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.number(key)
                ,
            defaultCall: __defaultImplStub!.number(key))
        
    }
    
    
    
    
    
    public override func string(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    string(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.string(key)
                ,
            defaultCall: __defaultImplStub!.string(key))
        
    }
    
    
    
    
    
    public override func json(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    json(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.json(key)
                ,
            defaultCall: __defaultImplStub!.json(key))
        
    }
    
    
    
    
    
    public override func flag(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    flag(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.flag(key)
                ,
            defaultCall: __defaultImplStub!.flag(key))
        
    }
    
    
    
    
    
    public override func exists(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    exists(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.exists(key)
                ,
            defaultCall: __defaultImplStub!.exists(key))
        
    }
    
    

     struct __StubbingProxy_ClientEvalFeatureContext: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var attributes: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockClientEvalFeatureContext, [String: [String]]> {
            return .init(manager: cuckoo_manager, name: "attributes")
        }
        
        
        
        
        var evaluationAttributes: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockClientEvalFeatureContext, EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes")
        }
        
        
        
        
        var readiness: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockClientEvalFeatureContext, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        
        func build() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    build() async -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.ClassStubNoReturnFunction<(String, UUID?, Any?, FeatureValueType)> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func replaceAttributes<M1: Cuckoo.Matchable>(_ attributes: M1) -> Cuckoo.ClassStubNoReturnFunction<([String: [String]])> where M1.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String: [String]])>] = [wrap(matchable: attributes) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    replaceAttributes(_: [String: [String]])
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    user(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    session(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    version(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ClassStubFunction<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    attribute(_: String, _: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ClassStubFunction<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func clear() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    clear() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    attr(_: String) -> [String]?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    enabled(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    hasValue(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    number(_: String) -> Double?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    string(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    json(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    flag(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockClientEvalFeatureContext.self, method:
    """
    exists(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_ClientEvalFeatureContext: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var attributes: Cuckoo.VerifyReadOnlyProperty<[String: [String]]> {
            return .init(manager: cuckoo_manager, name: "attributes", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var evaluationAttributes: Cuckoo.VerifyReadOnlyProperty<EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func build() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    build() async -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.__DoNotUse<(String, UUID?, Any?, FeatureValueType), Void> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return cuckoo_manager.verify(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func replaceAttributes<M1: Cuckoo.Matchable>(_ attributes: M1) -> Cuckoo.__DoNotUse<([String: [String]]), Void> where M1.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String: [String]])>] = [wrap(matchable: attributes) { $0 }]
            return cuckoo_manager.verify(
    """
    replaceAttributes(_: [String: [String]])
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    user(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    session(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    version(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attribute(_: String, _: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func clear() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    clear() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    attr(_: String) -> [String]?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    enabled(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    hasValue(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    number(_: String) -> Double?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    string(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    json(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    flag(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    exists(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class ClientEvalFeatureContextStub: ClientEvalFeatureContext {
    
    
    
    
     override var attributes: [String: [String]] {
        get {
            return DefaultValueRegistry.defaultValue(for: ([String: [String]]).self)
        }
        
    }
    
    
    
    
    
     override var evaluationAttributes: EvaluationAttributes {
        get {
            return DefaultValueRegistry.defaultValue(for: (EvaluationAttributes).self)
        }
        
    }
    
    
    
    
    
    public override var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    

    

    
    
    
    
     override func build() async -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
     override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
    
    
    
     override func replaceAttributes(_ attributes: [String: [String]])   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public override func user(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func session(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func country(_ value: StrategyAttributeCountryName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func device(_ value: StrategyAttributeDeviceName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func platform(_ value: StrategyAttributePlatformName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func version(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attribute(_ key: String, _ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attributes(_ key: String, _ value: [String]) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func clear() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attr(_ key: String) -> [String]?  {
        return DefaultValueRegistry.defaultValue(for: ([String]?).self)
    }
    
    
    
    
    
    public override func enabled(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public override func hasValue(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public override func number(_ key: String) -> Double?  {
        return DefaultValueRegistry.defaultValue(for: (Double?).self)
    }
    
    
    
    
    
    public override func string(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public override func json(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public override func flag(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public override func exists(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
}










 class MockServerEvalFeatureContext: ServerEvalFeatureContext, Cuckoo.ClassMock {
    
     typealias MocksType = ServerEvalFeatureContext
    
     typealias Stubbing = __StubbingProxy_ServerEvalFeatureContext
     typealias Verification = __VerificationProxy_ServerEvalFeatureContext

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: true)

    
    private var __defaultImplStub: ServerEvalFeatureContext?

     func enableDefaultImplementation(_ stub: ServerEvalFeatureContext) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
     override var featuresHeader: String? {
        get {
            return cuckoo_manager.getter("featuresHeader",
                superclassCall:
                    
                    super.featuresHeader
                    ,
                defaultCall: __defaultImplStub!.featuresHeader)
        }
        
    }
    
    
    
    
    
     override var attributes: [String: [String]] {
        get {
            return cuckoo_manager.getter("attributes",
                superclassCall:
                    
                    super.attributes
                    ,
                defaultCall: __defaultImplStub!.attributes)
        }
        
    }
    
    
    
    
    
     override var evaluationAttributes: EvaluationAttributes {
        get {
            return cuckoo_manager.getter("evaluationAttributes",
                superclassCall:
                    
                    super.evaluationAttributes
                    ,
                defaultCall: __defaultImplStub!.evaluationAttributes)
        }
        
    }
    
    
    
    
    
    public override var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    super.readiness
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    

    

    
    
    
    
     override func build() async -> ClientContext {
        
    return await cuckoo_manager.call(
    """
    build() async -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                await super.build()
                ,
            defaultCall: await __defaultImplStub!.build())
        
    }
    
    
    
    
    
     override func queueContextChange() -> Task<Void, Never>? {
        
    return cuckoo_manager.call(
    """
    queueContextChange() -> Task<Void, Never>?
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.queueContextChange()
                ,
            defaultCall: __defaultImplStub!.queueContextChange())
        
    }
    
    
    
    
    
     override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async {
        
    return await cuckoo_manager.call(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """,
            parameters: (key, id, val, valueType),
            escapingParameters: (key, id, val, valueType),
            superclassCall:
                
                await super.used(key, id, val, valueType)
                ,
            defaultCall: await __defaultImplStub!.used(key, id, val, valueType))
        
    }
    
    
    
    
    
     override func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.feature(key)
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    
    
    
    
     override func replaceAttributes(_ attributes: [String: [String]])  {
        
    return cuckoo_manager.call(
    """
    replaceAttributes(_: [String: [String]])
    """,
            parameters: (attributes),
            escapingParameters: (attributes),
            superclassCall:
                
                super.replaceAttributes(attributes)
                ,
            defaultCall: __defaultImplStub!.replaceAttributes(attributes))
        
    }
    
    
    
    
    
    public override func user(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    user(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.user(value)
                ,
            defaultCall: __defaultImplStub!.user(value))
        
    }
    
    
    
    
    
    public override func session(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    session(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.session(value)
                ,
            defaultCall: __defaultImplStub!.session(value))
        
    }
    
    
    
    
    
    public override func country(_ value: StrategyAttributeCountryName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.country(value)
                ,
            defaultCall: __defaultImplStub!.country(value))
        
    }
    
    
    
    
    
    public override func device(_ value: StrategyAttributeDeviceName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.device(value)
                ,
            defaultCall: __defaultImplStub!.device(value))
        
    }
    
    
    
    
    
    public override func platform(_ value: StrategyAttributePlatformName) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.platform(value)
                ,
            defaultCall: __defaultImplStub!.platform(value))
        
    }
    
    
    
    
    
    public override func version(_ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    version(_: String) -> ClientContext
    """,
            parameters: (value),
            escapingParameters: (value),
            superclassCall:
                
                super.version(value)
                ,
            defaultCall: __defaultImplStub!.version(value))
        
    }
    
    
    
    
    
    public override func attribute(_ key: String, _ value: String) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attribute(_: String, _: String) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                super.attribute(key, value)
                ,
            defaultCall: __defaultImplStub!.attribute(key, value))
        
    }
    
    
    
    
    
    public override func attributes(_ key: String, _ value: [String]) -> ClientContext {
        
    return cuckoo_manager.call(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """,
            parameters: (key, value),
            escapingParameters: (key, value),
            superclassCall:
                
                super.attributes(key, value)
                ,
            defaultCall: __defaultImplStub!.attributes(key, value))
        
    }
    
    
    
    
    
    public override func clear() -> ClientContext {
        
    return cuckoo_manager.call(
    """
    clear() -> ClientContext
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.clear()
                ,
            defaultCall: __defaultImplStub!.clear())
        
    }
    
    
    
    
    
    public override func attr(_ key: String) -> [String]? {
        
    return cuckoo_manager.call(
    """
    attr(_: String) -> [String]?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.attr(key)
                ,
            defaultCall: __defaultImplStub!.attr(key))
        
    }
    
    
    
    
    
    public override func enabled(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    enabled(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.enabled(key)
                ,
            defaultCall: __defaultImplStub!.enabled(key))
        
    }
    
    
    
    
    
    public override func hasValue(_ key: String) -> Bool {
        
    return cuckoo_manager.call(
    """
    hasValue(_: String) -> Bool
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.hasValue(key)
                ,
            defaultCall: __defaultImplStub!.hasValue(key))
        
    }
    
    
    
    
    
    public override func number(_ key: String) -> Double? {
        
    return cuckoo_manager.call(
    """
    number(_: String) -> Double?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.number(key)
                ,
            defaultCall: __defaultImplStub!.number(key))
        
    }
    
    
    
    
    
    public override func string(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    string(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.string(key)
                ,
            defaultCall: __defaultImplStub!.string(key))
        
    }
    
    
    
    
    
    public override func json(_ key: String) -> String? {
        
    return cuckoo_manager.call(
    """
    json(_: String) -> String?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.json(key)
                ,
            defaultCall: __defaultImplStub!.json(key))
        
    }
    
    
    
    
    
    public override func flag(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    flag(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.flag(key)
                ,
            defaultCall: __defaultImplStub!.flag(key))
        
    }
    
    
    
    
    
    public override func exists(_ key: String) -> Bool? {
        
    return cuckoo_manager.call(
    """
    exists(_: String) -> Bool?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.exists(key)
                ,
            defaultCall: __defaultImplStub!.exists(key))
        
    }
    
    

     struct __StubbingProxy_ServerEvalFeatureContext: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var featuresHeader: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockServerEvalFeatureContext, String?> {
            return .init(manager: cuckoo_manager, name: "featuresHeader")
        }
        
        
        
        
        var attributes: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockServerEvalFeatureContext, [String: [String]]> {
            return .init(manager: cuckoo_manager, name: "attributes")
        }
        
        
        
        
        var evaluationAttributes: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockServerEvalFeatureContext, EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes")
        }
        
        
        
        
        var readiness: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockServerEvalFeatureContext, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        
        func build() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    build() async -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func queueContextChange() -> Cuckoo.ClassStubFunction<(), Task<Void, Never>?> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    queueContextChange() -> Task<Void, Never>?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.ClassStubNoReturnFunction<(String, UUID?, Any?, FeatureValueType)> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func replaceAttributes<M1: Cuckoo.Matchable>(_ attributes: M1) -> Cuckoo.ClassStubNoReturnFunction<([String: [String]])> where M1.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String: [String]])>] = [wrap(matchable: attributes) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    replaceAttributes(_: [String: [String]])
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    user(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    session(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.ClassStubFunction<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    version(_: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ClassStubFunction<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    attribute(_: String, _: String) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.ClassStubFunction<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func clear() -> Cuckoo.ClassStubFunction<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    clear() -> ClientContext
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    attr(_: String) -> [String]?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    enabled(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    hasValue(_: String) -> Bool
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    number(_: String) -> Double?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    string(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    json(_: String) -> String?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    flag(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockServerEvalFeatureContext.self, method:
    """
    exists(_: String) -> Bool?
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_ServerEvalFeatureContext: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var featuresHeader: Cuckoo.VerifyReadOnlyProperty<String?> {
            return .init(manager: cuckoo_manager, name: "featuresHeader", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var attributes: Cuckoo.VerifyReadOnlyProperty<[String: [String]]> {
            return .init(manager: cuckoo_manager, name: "attributes", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var evaluationAttributes: Cuckoo.VerifyReadOnlyProperty<EvaluationAttributes> {
            return .init(manager: cuckoo_manager, name: "evaluationAttributes", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func build() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    build() async -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func queueContextChange() -> Cuckoo.__DoNotUse<(), Task<Void, Never>?> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    queueContextChange() -> Task<Void, Never>?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func used<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.Matchable>(_ key: M1, _ id: M2, _ val: M3, _ valueType: M4) -> Cuckoo.__DoNotUse<(String, UUID?, Any?, FeatureValueType), Void> where M1.MatchedType == String, M2.OptionalMatchedType == UUID, M3.OptionalMatchedType == Any, M4.MatchedType == FeatureValueType {
            let matchers: [Cuckoo.ParameterMatcher<(String, UUID?, Any?, FeatureValueType)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: id) { $0.1 }, wrap(matchable: val) { $0.2 }, wrap(matchable: valueType) { $0.3 }]
            return cuckoo_manager.verify(
    """
    used(_: String, _: UUID?, _: Any?, _: FeatureValueType) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func replaceAttributes<M1: Cuckoo.Matchable>(_ attributes: M1) -> Cuckoo.__DoNotUse<([String: [String]]), Void> where M1.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String: [String]])>] = [wrap(matchable: attributes) { $0 }]
            return cuckoo_manager.verify(
    """
    replaceAttributes(_: [String: [String]])
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func user<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    user(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func session<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    session(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func country<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeCountryName), ClientContext> where M1.MatchedType == StrategyAttributeCountryName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeCountryName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    country(_: StrategyAttributeCountryName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func device<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributeDeviceName), ClientContext> where M1.MatchedType == StrategyAttributeDeviceName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributeDeviceName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    device(_: StrategyAttributeDeviceName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func platform<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(StrategyAttributePlatformName), ClientContext> where M1.MatchedType == StrategyAttributePlatformName {
            let matchers: [Cuckoo.ParameterMatcher<(StrategyAttributePlatformName)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    platform(_: StrategyAttributePlatformName) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func version<M1: Cuckoo.Matchable>(_ value: M1) -> Cuckoo.__DoNotUse<(String), ClientContext> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: value) { $0 }]
            return cuckoo_manager.verify(
    """
    version(_: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attribute<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, String), ClientContext> where M1.MatchedType == String, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String, String)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attribute(_: String, _: String) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attributes<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, _ value: M2) -> Cuckoo.__DoNotUse<(String, [String]), ClientContext> where M1.MatchedType == String, M2.MatchedType == [String] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String])>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: value) { $0.1 }]
            return cuckoo_manager.verify(
    """
    attributes(_: String, _: [String]) -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func clear() -> Cuckoo.__DoNotUse<(), ClientContext> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    clear() -> ClientContext
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func attr<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), [String]?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    attr(_: String) -> [String]?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func enabled<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    enabled(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func hasValue<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    hasValue(_: String) -> Bool
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func number<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Double?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    number(_: String) -> Double?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func string<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    string(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func json<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), String?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    json(_: String) -> String?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func flag<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    flag(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func exists<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), Bool?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    exists(_: String) -> Bool?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class ServerEvalFeatureContextStub: ServerEvalFeatureContext {
    
    
    
    
     override var featuresHeader: String? {
        get {
            return DefaultValueRegistry.defaultValue(for: (String?).self)
        }
        
    }
    
    
    
    
    
     override var attributes: [String: [String]] {
        get {
            return DefaultValueRegistry.defaultValue(for: ([String: [String]]).self)
        }
        
    }
    
    
    
    
    
     override var evaluationAttributes: EvaluationAttributes {
        get {
            return DefaultValueRegistry.defaultValue(for: (EvaluationAttributes).self)
        }
        
    }
    
    
    
    
    
    public override var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    

    

    
    
    
    
     override func build() async -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
     override func queueContextChange() -> Task<Void, Never>?  {
        return DefaultValueRegistry.defaultValue(for: (Task<Void, Never>?).self)
    }
    
    
    
    
    
     override func used(_ key: String, _ id: UUID?, _ val: Any?, _ valueType: FeatureValueType) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
    
    
    
     override func replaceAttributes(_ attributes: [String: [String]])   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public override func user(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func session(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func country(_ value: StrategyAttributeCountryName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func device(_ value: StrategyAttributeDeviceName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func platform(_ value: StrategyAttributePlatformName) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func version(_ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attribute(_ key: String, _ value: String) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attributes(_ key: String, _ value: [String]) -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func clear() -> ClientContext  {
        return DefaultValueRegistry.defaultValue(for: (ClientContext).self)
    }
    
    
    
    
    
    public override func attr(_ key: String) -> [String]?  {
        return DefaultValueRegistry.defaultValue(for: ([String]?).self)
    }
    
    
    
    
    
    public override func enabled(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public override func hasValue(_ key: String) -> Bool  {
        return DefaultValueRegistry.defaultValue(for: (Bool).self)
    }
    
    
    
    
    
    public override func number(_ key: String) -> Double?  {
        return DefaultValueRegistry.defaultValue(for: (Double?).self)
    }
    
    
    
    
    
    public override func string(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public override func json(_ key: String) -> String?  {
        return DefaultValueRegistry.defaultValue(for: (String?).self)
    }
    
    
    
    
    
    public override func flag(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
    
    
    
    public override func exists(_ key: String) -> Bool?  {
        return DefaultValueRegistry.defaultValue(for: (Bool?).self)
    }
    
    
}





// MARK: - Mocks generated from file: Sources/featurehub_swift_sdk/internal/internal_repository.swift at 2026-12-22 07:45:59 +0000


import Cuckoo
@testable import featurehub_swift_sdk

import AnyCodable
import Foundation






 class MockInternalFeatureRepository: InternalFeatureRepository, Cuckoo.ProtocolMock {
    
     typealias MocksType = InternalFeatureRepository
    
     typealias Stubbing = __StubbingProxy_InternalFeatureRepository
     typealias Verification = __VerificationProxy_InternalFeatureRepository

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: InternalFeatureRepository?

     func enableDefaultImplementation(_ stub: InternalFeatureRepository) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
    public var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    
    
    
    
    public var connectionFailed: Bool {
        get {
            return cuckoo_manager.getter("connectionFailed",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.connectionFailed)
        }
        
    }
    
    
    
    
    
    public var environmentStale: Bool {
        get {
            return cuckoo_manager.getter("environmentStale",
                superclassCall:
                    
                    Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                    ,
                defaultCall: __defaultImplStub!.environmentStale)
        }
        
    }
    
    

    

    
    
    
    
     func empty()  {
        
    return cuckoo_manager.call(
    """
    empty()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.empty())
        
    }
    
    
    
    
    
     func feat(_ key: String) -> FeatureStateHolder {
        
    return cuckoo_manager.call(
    """
    feat(_: String) -> FeatureStateHolder
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.feat(key))
        
    }
    
    
    
    
    
     func findInterceptor(_ key: String, locked: Bool) -> InterceptorValue? {
        
    return cuckoo_manager.call(
    """
    findInterceptor(_: String, locked: Bool) -> InterceptorValue?
    """,
            parameters: (key, locked),
            escapingParameters: (key, locked),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.findInterceptor(key, locked: locked))
        
    }
    
    
    
    
    
     func contextChanging()  {
        
    return cuckoo_manager.call(
    """
    contextChanging()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.contextChanging())
        
    }
    
    
    
    
    
     func updateFeatures(_ features: [FeatureState])  {
        
    return cuckoo_manager.call(
    """
    updateFeatures(_: [FeatureState])
    """,
            parameters: (features),
            escapingParameters: (features),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.updateFeatures(features))
        
    }
    
    
    
    
    
     func updateFeature(_ state: FeatureState)  {
        
    return cuckoo_manager.call(
    """
    updateFeature(_: FeatureState)
    """,
            parameters: (state),
            escapingParameters: (state),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.updateFeature(state))
        
    }
    
    
    
    
    
     func deleteFeature(_ feature: FeatureState)  {
        
    return cuckoo_manager.call(
    """
    deleteFeature(_: FeatureState)
    """,
            parameters: (feature),
            escapingParameters: (feature),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.deleteFeature(feature))
        
    }
    
    
    
    
    
     func notify(status: SSEResultState?)  {
        
    return cuckoo_manager.call(
    """
    notify(status: SSEResultState?)
    """,
            parameters: (status),
            escapingParameters: (status),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.notify(status: status))
        
    }
    
    
    
    
    
     func markEnvironmentStale()  {
        
    return cuckoo_manager.call(
    """
    markEnvironmentStale()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.markEnvironmentStale())
        
    }
    
    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    
    
    
    
    public func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)  {
        
    return cuckoo_manager.call(
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """,
            parameters: (allowOverrideLock, interceptor),
            escapingParameters: (allowOverrideLock, interceptor),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.registerFeatureValueInterceptor(allowOverrideLock: allowOverrideLock, interceptor: interceptor))
        
    }
    
    
    
    
    
    public func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addReadinessListener(listener))
        
    }
    
    
    
    
    
    public func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addConnectionEventListener(listener))
        
    }
    
    
    
    
    
    public func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addFeaturesChangedListener(listener))
        
    }
    
    
    
    
    
    public func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.addRawFeatureUpdateListener(listener))
        
    }
    
    

     struct __StubbingProxy_InternalFeatureRepository: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var readiness: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockInternalFeatureRepository, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        var connectionFailed: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockInternalFeatureRepository, Bool> {
            return .init(manager: cuckoo_manager, name: "connectionFailed")
        }
        
        
        
        
        var environmentStale: Cuckoo.ProtocolToBeStubbedReadOnlyProperty<MockInternalFeatureRepository, Bool> {
            return .init(manager: cuckoo_manager, name: "environmentStale")
        }
        
        
        
        
        
        func empty() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    empty()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feat<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), FeatureStateHolder> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    feat(_: String) -> FeatureStateHolder
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func findInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, locked: M2) -> Cuckoo.ProtocolStubFunction<(String, Bool), InterceptorValue?> where M1.MatchedType == String, M2.MatchedType == Bool {
            let matchers: [Cuckoo.ParameterMatcher<(String, Bool)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: locked) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    findInterceptor(_: String, locked: Bool) -> InterceptorValue?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func contextChanging() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    contextChanging()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func updateFeatures<M1: Cuckoo.Matchable>(_ features: M1) -> Cuckoo.ProtocolStubNoReturnFunction<([FeatureState])> where M1.MatchedType == [FeatureState] {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState])>] = [wrap(matchable: features) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    updateFeatures(_: [FeatureState])
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func updateFeature<M1: Cuckoo.Matchable>(_ state: M1) -> Cuckoo.ProtocolStubNoReturnFunction<(FeatureState)> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: state) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    updateFeature(_: FeatureState)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func deleteFeature<M1: Cuckoo.Matchable>(_ feature: M1) -> Cuckoo.ProtocolStubNoReturnFunction<(FeatureState)> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: feature) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    deleteFeature(_: FeatureState)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func notify<M1: Cuckoo.OptionalMatchable>(status: M1) -> Cuckoo.ProtocolStubNoReturnFunction<(SSEResultState?)> where M1.OptionalMatchedType == SSEResultState {
            let matchers: [Cuckoo.ParameterMatcher<(SSEResultState?)>] = [wrap(matchable: status) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    notify(status: SSEResultState?)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func markEnvironmentStale() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    markEnvironmentStale()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func registerFeatureValueInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(allowOverrideLock: M1, interceptor: M2) -> Cuckoo.ProtocolStubNoReturnFunction<(Bool, FeatureValueInterceptor)> where M1.MatchedType == Bool, M2.MatchedType == FeatureValueInterceptor {
            let matchers: [Cuckoo.ParameterMatcher<(Bool, FeatureValueInterceptor)>] = [wrap(matchable: allowOverrideLock) { $0.0 }, wrap(matchable: interceptor) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addReadinessListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((Readiness) -> Void), FeatureHubListener> where M1.MatchedType == (Readiness) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Readiness) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addConnectionEventListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((ConnectionEvent) -> Void), FeatureHubListener> where M1.MatchedType == (ConnectionEvent) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((ConnectionEvent) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addFeaturesChangedListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((Set<String>) -> Void), FeatureHubListener> where M1.MatchedType == (Set<String>) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Set<String>) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addRawFeatureUpdateListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ProtocolStubFunction<((RawFeatureUpdate) -> Void), FeatureHubListener> where M1.MatchedType == (RawFeatureUpdate) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RawFeatureUpdate) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockInternalFeatureRepository.self, method:
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_InternalFeatureRepository: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var connectionFailed: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "connectionFailed", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var environmentStale: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "environmentStale", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func empty() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    empty()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feat<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), FeatureStateHolder> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feat(_: String) -> FeatureStateHolder
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func findInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, locked: M2) -> Cuckoo.__DoNotUse<(String, Bool), InterceptorValue?> where M1.MatchedType == String, M2.MatchedType == Bool {
            let matchers: [Cuckoo.ParameterMatcher<(String, Bool)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: locked) { $0.1 }]
            return cuckoo_manager.verify(
    """
    findInterceptor(_: String, locked: Bool) -> InterceptorValue?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func contextChanging() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    contextChanging()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func updateFeatures<M1: Cuckoo.Matchable>(_ features: M1) -> Cuckoo.__DoNotUse<([FeatureState]), Void> where M1.MatchedType == [FeatureState] {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState])>] = [wrap(matchable: features) { $0 }]
            return cuckoo_manager.verify(
    """
    updateFeatures(_: [FeatureState])
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func updateFeature<M1: Cuckoo.Matchable>(_ state: M1) -> Cuckoo.__DoNotUse<(FeatureState), Void> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: state) { $0 }]
            return cuckoo_manager.verify(
    """
    updateFeature(_: FeatureState)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func deleteFeature<M1: Cuckoo.Matchable>(_ feature: M1) -> Cuckoo.__DoNotUse<(FeatureState), Void> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: feature) { $0 }]
            return cuckoo_manager.verify(
    """
    deleteFeature(_: FeatureState)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func notify<M1: Cuckoo.OptionalMatchable>(status: M1) -> Cuckoo.__DoNotUse<(SSEResultState?), Void> where M1.OptionalMatchedType == SSEResultState {
            let matchers: [Cuckoo.ParameterMatcher<(SSEResultState?)>] = [wrap(matchable: status) { $0 }]
            return cuckoo_manager.verify(
    """
    notify(status: SSEResultState?)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func markEnvironmentStale() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    markEnvironmentStale()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func registerFeatureValueInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(allowOverrideLock: M1, interceptor: M2) -> Cuckoo.__DoNotUse<(Bool, FeatureValueInterceptor), Void> where M1.MatchedType == Bool, M2.MatchedType == FeatureValueInterceptor {
            let matchers: [Cuckoo.ParameterMatcher<(Bool, FeatureValueInterceptor)>] = [wrap(matchable: allowOverrideLock) { $0.0 }, wrap(matchable: interceptor) { $0.1 }]
            return cuckoo_manager.verify(
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addReadinessListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((Readiness) -> Void), FeatureHubListener> where M1.MatchedType == (Readiness) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Readiness) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addConnectionEventListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((ConnectionEvent) -> Void), FeatureHubListener> where M1.MatchedType == (ConnectionEvent) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((ConnectionEvent) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addFeaturesChangedListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((Set<String>) -> Void), FeatureHubListener> where M1.MatchedType == (Set<String>) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Set<String>) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addRawFeatureUpdateListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((RawFeatureUpdate) -> Void), FeatureHubListener> where M1.MatchedType == (RawFeatureUpdate) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RawFeatureUpdate) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class InternalFeatureRepositoryStub: InternalFeatureRepository {
    
    
    
    
    public var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    
    
    
    
    public var connectionFailed: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
    public var environmentStale: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    

    

    
    
    
    
     func empty()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     func feat(_ key: String) -> FeatureStateHolder  {
        return DefaultValueRegistry.defaultValue(for: (FeatureStateHolder).self)
    }
    
    
    
    
    
     func findInterceptor(_ key: String, locked: Bool) -> InterceptorValue?  {
        return DefaultValueRegistry.defaultValue(for: (InterceptorValue?).self)
    }
    
    
    
    
    
     func contextChanging()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     func updateFeatures(_ features: [FeatureState])   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     func updateFeature(_ state: FeatureState)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     func deleteFeature(_ feature: FeatureState)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     func notify(status: SSEResultState?)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     func markEnvironmentStale()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
    
    
    
    public func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
    public func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
    public func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
    public func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
}










public class MockFeatureReceiver: FeatureReceiver, Cuckoo.ProtocolMock {
    
    public typealias MocksType = FeatureReceiver
    
    public typealias Stubbing = __StubbingProxy_FeatureReceiver
    public typealias Verification = __VerificationProxy_FeatureReceiver

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: FeatureReceiver?

    public func enableDefaultImplementation(_ stub: FeatureReceiver) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    
    
    
    
    public func receive(features: [FeatureState], source: String)  {
        
    return cuckoo_manager.call(
    """
    receive(features: [FeatureState], source: String)
    """,
            parameters: (features, source),
            escapingParameters: (features, source),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.receive(features: features, source: source))
        
    }
    
    
    
    
    
    public func receive(feature: FeatureState, source: String)  {
        
    return cuckoo_manager.call(
    """
    receive(feature: FeatureState, source: String)
    """,
            parameters: (feature, source),
            escapingParameters: (feature, source),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.receive(feature: feature, source: source))
        
    }
    
    
    
    
    
    public func receive(deleted: FeatureState, source: String)  {
        
    return cuckoo_manager.call(
    """
    receive(deleted: FeatureState, source: String)
    """,
            parameters: (deleted, source),
            escapingParameters: (deleted, source),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.receive(deleted: deleted, source: source))
        
    }
    
    
    
    
    
    public func receiveFailure()  {
        
    return cuckoo_manager.call(
    """
    receiveFailure()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.receiveFailure())
        
    }
    
    
    
    
    
    public func markEnvironmentStale()  {
        
    return cuckoo_manager.call(
    """
    markEnvironmentStale()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.markEnvironmentStale())
        
    }
    
    

    public struct __StubbingProxy_FeatureReceiver: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(features: M1, source: M2) -> Cuckoo.ProtocolStubNoReturnFunction<([FeatureState], String)> where M1.MatchedType == [FeatureState], M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState], String)>] = [wrap(matchable: features) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureReceiver.self, method:
    """
    receive(features: [FeatureState], source: String)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(feature: M1, source: M2) -> Cuckoo.ProtocolStubNoReturnFunction<(FeatureState, String)> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: feature) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureReceiver.self, method:
    """
    receive(feature: FeatureState, source: String)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(deleted: M1, source: M2) -> Cuckoo.ProtocolStubNoReturnFunction<(FeatureState, String)> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: deleted) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureReceiver.self, method:
    """
    receive(deleted: FeatureState, source: String)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func receiveFailure() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureReceiver.self, method:
    """
    receiveFailure()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func markEnvironmentStale() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureReceiver.self, method:
    """
    markEnvironmentStale()
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_FeatureReceiver: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
        
        
        @discardableResult
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(features: M1, source: M2) -> Cuckoo.__DoNotUse<([FeatureState], String), Void> where M1.MatchedType == [FeatureState], M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState], String)>] = [wrap(matchable: features) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return cuckoo_manager.verify(
    """
    receive(features: [FeatureState], source: String)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(feature: M1, source: M2) -> Cuckoo.__DoNotUse<(FeatureState, String), Void> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: feature) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return cuckoo_manager.verify(
    """
    receive(feature: FeatureState, source: String)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(deleted: M1, source: M2) -> Cuckoo.__DoNotUse<(FeatureState, String), Void> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: deleted) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return cuckoo_manager.verify(
    """
    receive(deleted: FeatureState, source: String)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func receiveFailure() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    receiveFailure()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func markEnvironmentStale() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    markEnvironmentStale()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class FeatureReceiverStub: FeatureReceiver {
    

    

    
    
    
    
    public func receive(features: [FeatureState], source: String)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func receive(feature: FeatureState, source: String)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func receive(deleted: FeatureState, source: String)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func receiveFailure()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
    public func markEnvironmentStale()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
}










public class MockFeatureValueInterceptor: FeatureValueInterceptor, Cuckoo.ProtocolMock {
    
    public typealias MocksType = FeatureValueInterceptor
    
    public typealias Stubbing = __StubbingProxy_FeatureValueInterceptor
    public typealias Verification = __VerificationProxy_FeatureValueInterceptor

    public let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: FeatureValueInterceptor?

    public func enableDefaultImplementation(_ stub: FeatureValueInterceptor) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    
    
    
    
    public func match(_ key: String) -> InterceptorValue? {
        
    return cuckoo_manager.call(
    """
    match(_: String) -> InterceptorValue?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.match(key))
        
    }
    
    

    public struct __StubbingProxy_FeatureValueInterceptor: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
        public init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        
        func match<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ProtocolStubFunction<(String), InterceptorValue?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureValueInterceptor.self, method:
    """
    match(_: String) -> InterceptorValue?
    """, parameterMatchers: matchers))
        }
        
        
    }

    public struct __VerificationProxy_FeatureValueInterceptor: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
        public init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
        
        
        @discardableResult
        func match<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), InterceptorValue?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    match(_: String) -> InterceptorValue?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


public class FeatureValueInterceptorStub: FeatureValueInterceptor {
    

    

    
    
    
    
    public func match(_ key: String) -> InterceptorValue?  {
        return DefaultValueRegistry.defaultValue(for: (InterceptorValue?).self)
    }
    
    
}










 class MockValueInterceptor: ValueInterceptor, Cuckoo.ClassMock {
    
     typealias MocksType = ValueInterceptor
    
     typealias Stubbing = __StubbingProxy_ValueInterceptor
     typealias Verification = __VerificationProxy_ValueInterceptor

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: true)

    
    private var __defaultImplStub: ValueInterceptor?

     func enableDefaultImplementation(_ stub: ValueInterceptor) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    

     struct __StubbingProxy_ValueInterceptor: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
    }

     struct __VerificationProxy_ValueInterceptor: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
    }
}


 class ValueInterceptorStub: ValueInterceptor {
    

    

    
}










 class MockRepository: Repository, Cuckoo.ClassMock {
    
     typealias MocksType = Repository
    
     typealias Stubbing = __StubbingProxy_Repository
     typealias Verification = __VerificationProxy_Repository

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: true)

    
    private var __defaultImplStub: Repository?

     func enableDefaultImplementation(_ stub: Repository) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
     override var featureStates: [FeatureState] {
        get {
            return cuckoo_manager.getter("featureStates",
                superclassCall:
                    
                    super.featureStates
                    ,
                defaultCall: __defaultImplStub!.featureStates)
        }
        
    }
    
    
    
    
    
     override var readiness: Readiness {
        get {
            return cuckoo_manager.getter("readiness",
                superclassCall:
                    
                    super.readiness
                    ,
                defaultCall: __defaultImplStub!.readiness)
        }
        
    }
    
    
    
    
    
     override var connectionFailed: Bool {
        get {
            return cuckoo_manager.getter("connectionFailed",
                superclassCall:
                    
                    super.connectionFailed
                    ,
                defaultCall: __defaultImplStub!.connectionFailed)
        }
        
    }
    
    
    
    
    
     override var environmentStale: Bool {
        get {
            return cuckoo_manager.getter("environmentStale",
                superclassCall:
                    
                    super.environmentStale
                    ,
                defaultCall: __defaultImplStub!.environmentStale)
        }
        
    }
    
    
    
    
    
     override var featuresAreForContext: Bool {
        get {
            return cuckoo_manager.getter("featuresAreForContext",
                superclassCall:
                    
                    super.featuresAreForContext
                    ,
                defaultCall: __defaultImplStub!.featuresAreForContext)
        }
        
    }
    
    

    

    
    
    
    
     override func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)  {
        
    return cuckoo_manager.call(
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """,
            parameters: (allowOverrideLock, interceptor),
            escapingParameters: (allowOverrideLock, interceptor),
            superclassCall:
                
                super.registerFeatureValueInterceptor(allowOverrideLock: allowOverrideLock, interceptor: interceptor)
                ,
            defaultCall: __defaultImplStub!.registerFeatureValueInterceptor(allowOverrideLock: allowOverrideLock, interceptor: interceptor))
        
    }
    
    
    
    
    
     override func feat(_ key: String) -> FeatureStateHolder {
        
    return cuckoo_manager.call(
    """
    feat(_: String) -> FeatureStateHolder
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.feat(key)
                ,
            defaultCall: __defaultImplStub!.feat(key))
        
    }
    
    
    
    
    
     override func findInterceptor(_ key: String, locked: Bool) -> InterceptorValue? {
        
    return cuckoo_manager.call(
    """
    findInterceptor(_: String, locked: Bool) -> InterceptorValue?
    """,
            parameters: (key, locked),
            escapingParameters: (key, locked),
            superclassCall:
                
                super.findInterceptor(key, locked: locked)
                ,
            defaultCall: __defaultImplStub!.findInterceptor(key, locked: locked))
        
    }
    
    
    
    
    
     override func state(_ key: String) -> FeatureState? {
        
    return cuckoo_manager.call(
    """
    state(_: String) -> FeatureState?
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.state(key)
                ,
            defaultCall: __defaultImplStub!.state(key))
        
    }
    
    
    
    
    
     override func contextChanging()  {
        
    return cuckoo_manager.call(
    """
    contextChanging()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.contextChanging()
                ,
            defaultCall: __defaultImplStub!.contextChanging())
        
    }
    
    
    
    
    
     override func notify(status: SSEResultState?)  {
        
    return cuckoo_manager.call(
    """
    notify(status: SSEResultState?)
    """,
            parameters: (status),
            escapingParameters: (status),
            superclassCall:
                
                super.notify(status: status)
                ,
            defaultCall: __defaultImplStub!.notify(status: status))
        
    }
    
    
    
    
    
     override func receiveFailure()  {
        
    return cuckoo_manager.call(
    """
    receiveFailure()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.receiveFailure()
                ,
            defaultCall: __defaultImplStub!.receiveFailure())
        
    }
    
    
    
    
    
     override func markEnvironmentStale()  {
        
    return cuckoo_manager.call(
    """
    markEnvironmentStale()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.markEnvironmentStale()
                ,
            defaultCall: __defaultImplStub!.markEnvironmentStale())
        
    }
    
    
    
    
    
     override func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                super.addReadinessListener(listener)
                ,
            defaultCall: __defaultImplStub!.addReadinessListener(listener))
        
    }
    
    
    
    
    
     override func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                super.addConnectionEventListener(listener)
                ,
            defaultCall: __defaultImplStub!.addConnectionEventListener(listener))
        
    }
    
    
    
    
    
     override func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                super.addFeaturesChangedListener(listener)
                ,
            defaultCall: __defaultImplStub!.addFeaturesChangedListener(listener))
        
    }
    
    
    
    
    
     override func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener {
        
    return cuckoo_manager.call(
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """,
            parameters: (listener),
            escapingParameters: (listener),
            superclassCall:
                
                super.addRawFeatureUpdateListener(listener)
                ,
            defaultCall: __defaultImplStub!.addRawFeatureUpdateListener(listener))
        
    }
    
    
    
    
    
     override func updateFeatures(_ features: [FeatureState])  {
        
    return cuckoo_manager.call(
    """
    updateFeatures(_: [FeatureState])
    """,
            parameters: (features),
            escapingParameters: (features),
            superclassCall:
                
                super.updateFeatures(features)
                ,
            defaultCall: __defaultImplStub!.updateFeatures(features))
        
    }
    
    
    
    
    
     override func updateFeature(_ state: FeatureState)  {
        
    return cuckoo_manager.call(
    """
    updateFeature(_: FeatureState)
    """,
            parameters: (state),
            escapingParameters: (state),
            superclassCall:
                
                super.updateFeature(state)
                ,
            defaultCall: __defaultImplStub!.updateFeature(state))
        
    }
    
    
    
    
    
     override func deleteFeature(_ feature: FeatureState)  {
        
    return cuckoo_manager.call(
    """
    deleteFeature(_: FeatureState)
    """,
            parameters: (feature),
            escapingParameters: (feature),
            superclassCall:
                
                super.deleteFeature(feature)
                ,
            defaultCall: __defaultImplStub!.deleteFeature(feature))
        
    }
    
    
    
    
    
     override func empty()  {
        
    return cuckoo_manager.call(
    """
    empty()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.empty()
                ,
            defaultCall: __defaultImplStub!.empty())
        
    }
    
    
    
    
    
     override func receive(features: [FeatureState], source: String)  {
        
    return cuckoo_manager.call(
    """
    receive(features: [FeatureState], source: String)
    """,
            parameters: (features, source),
            escapingParameters: (features, source),
            superclassCall:
                
                super.receive(features: features, source: source)
                ,
            defaultCall: __defaultImplStub!.receive(features: features, source: source))
        
    }
    
    
    
    
    
     override func receive(feature: FeatureState, source: String)  {
        
    return cuckoo_manager.call(
    """
    receive(feature: FeatureState, source: String)
    """,
            parameters: (feature, source),
            escapingParameters: (feature, source),
            superclassCall:
                
                super.receive(feature: feature, source: source)
                ,
            defaultCall: __defaultImplStub!.receive(feature: feature, source: source))
        
    }
    
    
    
    
    
     override func receive(deleted feature: FeatureState, source: String)  {
        
    return cuckoo_manager.call(
    """
    receive(deleted: FeatureState, source: String)
    """,
            parameters: (feature, source),
            escapingParameters: (feature, source),
            superclassCall:
                
                super.receive(deleted: feature, source: source)
                ,
            defaultCall: __defaultImplStub!.receive(deleted: feature, source: source))
        
    }
    
    
    
    
    
     override func feature(_ key: String) -> RepositoryFeatureState {
        
    return cuckoo_manager.call(
    """
    feature(_: String) -> RepositoryFeatureState
    """,
            parameters: (key),
            escapingParameters: (key),
            superclassCall:
                
                super.feature(key)
                ,
            defaultCall: __defaultImplStub!.feature(key))
        
    }
    
    

     struct __StubbingProxy_Repository: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var featureStates: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockRepository, [FeatureState]> {
            return .init(manager: cuckoo_manager, name: "featureStates")
        }
        
        
        
        
        var readiness: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockRepository, Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness")
        }
        
        
        
        
        var connectionFailed: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockRepository, Bool> {
            return .init(manager: cuckoo_manager, name: "connectionFailed")
        }
        
        
        
        
        var environmentStale: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockRepository, Bool> {
            return .init(manager: cuckoo_manager, name: "environmentStale")
        }
        
        
        
        
        var featuresAreForContext: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockRepository, Bool> {
            return .init(manager: cuckoo_manager, name: "featuresAreForContext")
        }
        
        
        
        
        
        func registerFeatureValueInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(allowOverrideLock: M1, interceptor: M2) -> Cuckoo.ClassStubNoReturnFunction<(Bool, FeatureValueInterceptor)> where M1.MatchedType == Bool, M2.MatchedType == FeatureValueInterceptor {
            let matchers: [Cuckoo.ParameterMatcher<(Bool, FeatureValueInterceptor)>] = [wrap(matchable: allowOverrideLock) { $0.0 }, wrap(matchable: interceptor) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feat<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), FeatureStateHolder> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    feat(_: String) -> FeatureStateHolder
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func findInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, locked: M2) -> Cuckoo.ClassStubFunction<(String, Bool), InterceptorValue?> where M1.MatchedType == String, M2.MatchedType == Bool {
            let matchers: [Cuckoo.ParameterMatcher<(String, Bool)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: locked) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    findInterceptor(_: String, locked: Bool) -> InterceptorValue?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func state<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), FeatureState?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    state(_: String) -> FeatureState?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func contextChanging() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    contextChanging()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func notify<M1: Cuckoo.OptionalMatchable>(status: M1) -> Cuckoo.ClassStubNoReturnFunction<(SSEResultState?)> where M1.OptionalMatchedType == SSEResultState {
            let matchers: [Cuckoo.ParameterMatcher<(SSEResultState?)>] = [wrap(matchable: status) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    notify(status: SSEResultState?)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func receiveFailure() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    receiveFailure()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func markEnvironmentStale() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    markEnvironmentStale()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addReadinessListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ClassStubFunction<((Readiness) -> Void), FeatureHubListener> where M1.MatchedType == (Readiness) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Readiness) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addConnectionEventListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ClassStubFunction<((ConnectionEvent) -> Void), FeatureHubListener> where M1.MatchedType == (ConnectionEvent) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((ConnectionEvent) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addFeaturesChangedListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ClassStubFunction<((Set<String>) -> Void), FeatureHubListener> where M1.MatchedType == (Set<String>) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Set<String>) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func addRawFeatureUpdateListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.ClassStubFunction<((RawFeatureUpdate) -> Void), FeatureHubListener> where M1.MatchedType == (RawFeatureUpdate) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RawFeatureUpdate) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func updateFeatures<M1: Cuckoo.Matchable>(_ features: M1) -> Cuckoo.ClassStubNoReturnFunction<([FeatureState])> where M1.MatchedType == [FeatureState] {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState])>] = [wrap(matchable: features) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    updateFeatures(_: [FeatureState])
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func updateFeature<M1: Cuckoo.Matchable>(_ state: M1) -> Cuckoo.ClassStubNoReturnFunction<(FeatureState)> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: state) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    updateFeature(_: FeatureState)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func deleteFeature<M1: Cuckoo.Matchable>(_ feature: M1) -> Cuckoo.ClassStubNoReturnFunction<(FeatureState)> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: feature) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    deleteFeature(_: FeatureState)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func empty() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    empty()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(features: M1, source: M2) -> Cuckoo.ClassStubNoReturnFunction<([FeatureState], String)> where M1.MatchedType == [FeatureState], M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState], String)>] = [wrap(matchable: features) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    receive(features: [FeatureState], source: String)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(feature: M1, source: M2) -> Cuckoo.ClassStubNoReturnFunction<(FeatureState, String)> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: feature) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    receive(feature: FeatureState, source: String)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(deleted feature: M1, source: M2) -> Cuckoo.ClassStubNoReturnFunction<(FeatureState, String)> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: feature) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    receive(deleted: FeatureState, source: String)
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.ClassStubFunction<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockRepository.self, method:
    """
    feature(_: String) -> RepositoryFeatureState
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_Repository: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var featureStates: Cuckoo.VerifyReadOnlyProperty<[FeatureState]> {
            return .init(manager: cuckoo_manager, name: "featureStates", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var readiness: Cuckoo.VerifyReadOnlyProperty<Readiness> {
            return .init(manager: cuckoo_manager, name: "readiness", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var connectionFailed: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "connectionFailed", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var environmentStale: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "environmentStale", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var featuresAreForContext: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "featuresAreForContext", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func registerFeatureValueInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(allowOverrideLock: M1, interceptor: M2) -> Cuckoo.__DoNotUse<(Bool, FeatureValueInterceptor), Void> where M1.MatchedType == Bool, M2.MatchedType == FeatureValueInterceptor {
            let matchers: [Cuckoo.ParameterMatcher<(Bool, FeatureValueInterceptor)>] = [wrap(matchable: allowOverrideLock) { $0.0 }, wrap(matchable: interceptor) { $0.1 }]
            return cuckoo_manager.verify(
    """
    registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feat<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), FeatureStateHolder> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feat(_: String) -> FeatureStateHolder
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func findInterceptor<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ key: M1, locked: M2) -> Cuckoo.__DoNotUse<(String, Bool), InterceptorValue?> where M1.MatchedType == String, M2.MatchedType == Bool {
            let matchers: [Cuckoo.ParameterMatcher<(String, Bool)>] = [wrap(matchable: key) { $0.0 }, wrap(matchable: locked) { $0.1 }]
            return cuckoo_manager.verify(
    """
    findInterceptor(_: String, locked: Bool) -> InterceptorValue?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func state<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), FeatureState?> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    state(_: String) -> FeatureState?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func contextChanging() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    contextChanging()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func notify<M1: Cuckoo.OptionalMatchable>(status: M1) -> Cuckoo.__DoNotUse<(SSEResultState?), Void> where M1.OptionalMatchedType == SSEResultState {
            let matchers: [Cuckoo.ParameterMatcher<(SSEResultState?)>] = [wrap(matchable: status) { $0 }]
            return cuckoo_manager.verify(
    """
    notify(status: SSEResultState?)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func receiveFailure() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    receiveFailure()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func markEnvironmentStale() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    markEnvironmentStale()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addReadinessListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((Readiness) -> Void), FeatureHubListener> where M1.MatchedType == (Readiness) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Readiness) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addReadinessListener(_: @escaping (Readiness) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addConnectionEventListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((ConnectionEvent) -> Void), FeatureHubListener> where M1.MatchedType == (ConnectionEvent) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((ConnectionEvent) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addConnectionEventListener(_: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addFeaturesChangedListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((Set<String>) -> Void), FeatureHubListener> where M1.MatchedType == (Set<String>) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((Set<String>) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addFeaturesChangedListener(_: @escaping (Set<String>) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func addRawFeatureUpdateListener<M1: Cuckoo.Matchable>(_ listener: M1) -> Cuckoo.__DoNotUse<((RawFeatureUpdate) -> Void), FeatureHubListener> where M1.MatchedType == (RawFeatureUpdate) -> Void {
            let matchers: [Cuckoo.ParameterMatcher<((RawFeatureUpdate) -> Void)>] = [wrap(matchable: listener) { $0 }]
            return cuckoo_manager.verify(
    """
    addRawFeatureUpdateListener(_: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func updateFeatures<M1: Cuckoo.Matchable>(_ features: M1) -> Cuckoo.__DoNotUse<([FeatureState]), Void> where M1.MatchedType == [FeatureState] {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState])>] = [wrap(matchable: features) { $0 }]
            return cuckoo_manager.verify(
    """
    updateFeatures(_: [FeatureState])
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func updateFeature<M1: Cuckoo.Matchable>(_ state: M1) -> Cuckoo.__DoNotUse<(FeatureState), Void> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: state) { $0 }]
            return cuckoo_manager.verify(
    """
    updateFeature(_: FeatureState)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func deleteFeature<M1: Cuckoo.Matchable>(_ feature: M1) -> Cuckoo.__DoNotUse<(FeatureState), Void> where M1.MatchedType == FeatureState {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState)>] = [wrap(matchable: feature) { $0 }]
            return cuckoo_manager.verify(
    """
    deleteFeature(_: FeatureState)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func empty() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    empty()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(features: M1, source: M2) -> Cuckoo.__DoNotUse<([FeatureState], String), Void> where M1.MatchedType == [FeatureState], M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([FeatureState], String)>] = [wrap(matchable: features) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return cuckoo_manager.verify(
    """
    receive(features: [FeatureState], source: String)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(feature: M1, source: M2) -> Cuckoo.__DoNotUse<(FeatureState, String), Void> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: feature) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return cuckoo_manager.verify(
    """
    receive(feature: FeatureState, source: String)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func receive<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(deleted feature: M1, source: M2) -> Cuckoo.__DoNotUse<(FeatureState, String), Void> where M1.MatchedType == FeatureState, M2.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(FeatureState, String)>] = [wrap(matchable: feature) { $0.0 }, wrap(matchable: source) { $0.1 }]
            return cuckoo_manager.verify(
    """
    receive(deleted: FeatureState, source: String)
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func feature<M1: Cuckoo.Matchable>(_ key: M1) -> Cuckoo.__DoNotUse<(String), RepositoryFeatureState> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: key) { $0 }]
            return cuckoo_manager.verify(
    """
    feature(_: String) -> RepositoryFeatureState
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class RepositoryStub: Repository {
    
    
    
    
     override var featureStates: [FeatureState] {
        get {
            return DefaultValueRegistry.defaultValue(for: ([FeatureState]).self)
        }
        
    }
    
    
    
    
    
     override var readiness: Readiness {
        get {
            return DefaultValueRegistry.defaultValue(for: (Readiness).self)
        }
        
    }
    
    
    
    
    
     override var connectionFailed: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
     override var environmentStale: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
     override var featuresAreForContext: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    

    

    
    
    
    
     override func registerFeatureValueInterceptor(allowOverrideLock: Bool, interceptor: FeatureValueInterceptor)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func feat(_ key: String) -> FeatureStateHolder  {
        return DefaultValueRegistry.defaultValue(for: (FeatureStateHolder).self)
    }
    
    
    
    
    
     override func findInterceptor(_ key: String, locked: Bool) -> InterceptorValue?  {
        return DefaultValueRegistry.defaultValue(for: (InterceptorValue?).self)
    }
    
    
    
    
    
     override func state(_ key: String) -> FeatureState?  {
        return DefaultValueRegistry.defaultValue(for: (FeatureState?).self)
    }
    
    
    
    
    
     override func contextChanging()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func notify(status: SSEResultState?)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func receiveFailure()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func markEnvironmentStale()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func addReadinessListener(_ listener: @escaping (Readiness) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
     override func addConnectionEventListener(_ listener: @escaping (ConnectionEvent) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
     override func addFeaturesChangedListener(_ listener: @escaping (Set<String>) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
     override func addRawFeatureUpdateListener(_ listener: @escaping (RawFeatureUpdate) -> Void) -> FeatureHubListener  {
        return DefaultValueRegistry.defaultValue(for: (FeatureHubListener).self)
    }
    
    
    
    
    
     override func updateFeatures(_ features: [FeatureState])   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func updateFeature(_ state: FeatureState)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func deleteFeature(_ feature: FeatureState)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func empty()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func receive(features: [FeatureState], source: String)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func receive(feature: FeatureState, source: String)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func receive(deleted feature: FeatureState, source: String)   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func feature(_ key: String) -> RepositoryFeatureState  {
        return DefaultValueRegistry.defaultValue(for: (RepositoryFeatureState).self)
    }
    
    
}





// MARK: - Mocks generated from file: Sources/featurehub_swift_sdk/internal/internal_usebase_edge.swift at 2026-12-22 07:45:59 +0000

///
/// FeatureHub: Usage based edge. This service holds an update interval
/// which can be overridden by the server. It requests state by calling the
/// GET api if the interval has expired.
///
/// This concept is based on the same one from the Dart API and is intended for Mobile usage.
///

import Cuckoo
@testable import featurehub_swift_sdk

import AnyCodable
import Foundation






 class MockFeatureRequestor: FeatureRequestor, Cuckoo.ProtocolMock {
    
     typealias MocksType = FeatureRequestor
    
     typealias Stubbing = __StubbingProxy_FeatureRequestor
     typealias Verification = __VerificationProxy_FeatureRequestor

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: FeatureRequestor?

     func enableDefaultImplementation(_ stub: FeatureRequestor) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    
    
    
    
     func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>? {
        
    return await cuckoo_manager.call(
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?
    """,
            parameters: (apiKeys, contextSha, etag, header),
            escapingParameters: (apiKeys, contextSha, etag, header),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.getFeatureStates(apiKeys: apiKeys, contextSha: contextSha, etag: etag, header: header))
        
    }
    
    

     struct __StubbingProxy_FeatureRequestor: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        
        func getFeatureStates<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.OptionalMatchable>(apiKeys: M1, contextSha: M2, etag: M3, header: M4) -> Cuckoo.ProtocolStubFunction<([String], String?, String?, String?), Response<[FeatureEnvironmentCollection]>?> where M1.MatchedType == [String], M2.OptionalMatchedType == String, M3.OptionalMatchedType == String, M4.OptionalMatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([String], String?, String?, String?)>] = [wrap(matchable: apiKeys) { $0.0 }, wrap(matchable: contextSha) { $0.1 }, wrap(matchable: etag) { $0.2 }, wrap(matchable: header) { $0.3 }]
            return .init(stub: cuckoo_manager.createStub(for: MockFeatureRequestor.self, method:
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_FeatureRequestor: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
        
        
        @discardableResult
        func getFeatureStates<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.OptionalMatchable>(apiKeys: M1, contextSha: M2, etag: M3, header: M4) -> Cuckoo.__DoNotUse<([String], String?, String?, String?), Response<[FeatureEnvironmentCollection]>?> where M1.MatchedType == [String], M2.OptionalMatchedType == String, M3.OptionalMatchedType == String, M4.OptionalMatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([String], String?, String?, String?)>] = [wrap(matchable: apiKeys) { $0.0 }, wrap(matchable: contextSha) { $0.1 }, wrap(matchable: etag) { $0.2 }, wrap(matchable: header) { $0.3 }]
            return cuckoo_manager.verify(
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class FeatureRequestorStub: FeatureRequestor {
    

    

    
    
    
    
     func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?  {
        return DefaultValueRegistry.defaultValue(for: (Response<[FeatureEnvironmentCollection]>?).self)
    }
    
    
}










 class MockContextFeatureRequestor: ContextFeatureRequestor, Cuckoo.ProtocolMock {
    
     typealias MocksType = ContextFeatureRequestor
    
     typealias Stubbing = __StubbingProxy_ContextFeatureRequestor
     typealias Verification = __VerificationProxy_ContextFeatureRequestor

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: ContextFeatureRequestor?

     func enableDefaultImplementation(_ stub: ContextFeatureRequestor) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    
    
    
    
     func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?, attributes: [String: [String]]) async -> Response<[FeatureEnvironmentCollection]>? {
        
    return await cuckoo_manager.call(
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?, attributes: [String: [String]]) async -> Response<[FeatureEnvironmentCollection]>?
    """,
            parameters: (apiKeys, contextSha, etag, header, attributes),
            escapingParameters: (apiKeys, contextSha, etag, header, attributes),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.getFeatureStates(apiKeys: apiKeys, contextSha: contextSha, etag: etag, header: header, attributes: attributes))
        
    }
    
    
    
    
    
     func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>? {
        
    return await cuckoo_manager.call(
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?
    """,
            parameters: (apiKeys, contextSha, etag, header),
            escapingParameters: (apiKeys, contextSha, etag, header),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: await __defaultImplStub!.getFeatureStates(apiKeys: apiKeys, contextSha: contextSha, etag: etag, header: header))
        
    }
    
    

     struct __StubbingProxy_ContextFeatureRequestor: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        
        func getFeatureStates<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.OptionalMatchable, M5: Cuckoo.Matchable>(apiKeys: M1, contextSha: M2, etag: M3, header: M4, attributes: M5) -> Cuckoo.ProtocolStubFunction<([String], String?, String?, String?, [String: [String]]), Response<[FeatureEnvironmentCollection]>?> where M1.MatchedType == [String], M2.OptionalMatchedType == String, M3.OptionalMatchedType == String, M4.OptionalMatchedType == String, M5.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String], String?, String?, String?, [String: [String]])>] = [wrap(matchable: apiKeys) { $0.0 }, wrap(matchable: contextSha) { $0.1 }, wrap(matchable: etag) { $0.2 }, wrap(matchable: header) { $0.3 }, wrap(matchable: attributes) { $0.4 }]
            return .init(stub: cuckoo_manager.createStub(for: MockContextFeatureRequestor.self, method:
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?, attributes: [String: [String]]) async -> Response<[FeatureEnvironmentCollection]>?
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func getFeatureStates<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.OptionalMatchable>(apiKeys: M1, contextSha: M2, etag: M3, header: M4) -> Cuckoo.ProtocolStubFunction<([String], String?, String?, String?), Response<[FeatureEnvironmentCollection]>?> where M1.MatchedType == [String], M2.OptionalMatchedType == String, M3.OptionalMatchedType == String, M4.OptionalMatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([String], String?, String?, String?)>] = [wrap(matchable: apiKeys) { $0.0 }, wrap(matchable: contextSha) { $0.1 }, wrap(matchable: etag) { $0.2 }, wrap(matchable: header) { $0.3 }]
            return .init(stub: cuckoo_manager.createStub(for: MockContextFeatureRequestor.self, method:
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_ContextFeatureRequestor: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
        
        
        @discardableResult
        func getFeatureStates<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.OptionalMatchable, M5: Cuckoo.Matchable>(apiKeys: M1, contextSha: M2, etag: M3, header: M4, attributes: M5) -> Cuckoo.__DoNotUse<([String], String?, String?, String?, [String: [String]]), Response<[FeatureEnvironmentCollection]>?> where M1.MatchedType == [String], M2.OptionalMatchedType == String, M3.OptionalMatchedType == String, M4.OptionalMatchedType == String, M5.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<([String], String?, String?, String?, [String: [String]])>] = [wrap(matchable: apiKeys) { $0.0 }, wrap(matchable: contextSha) { $0.1 }, wrap(matchable: etag) { $0.2 }, wrap(matchable: header) { $0.3 }, wrap(matchable: attributes) { $0.4 }]
            return cuckoo_manager.verify(
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?, attributes: [String: [String]]) async -> Response<[FeatureEnvironmentCollection]>?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func getFeatureStates<M1: Cuckoo.Matchable, M2: Cuckoo.OptionalMatchable, M3: Cuckoo.OptionalMatchable, M4: Cuckoo.OptionalMatchable>(apiKeys: M1, contextSha: M2, etag: M3, header: M4) -> Cuckoo.__DoNotUse<([String], String?, String?, String?), Response<[FeatureEnvironmentCollection]>?> where M1.MatchedType == [String], M2.OptionalMatchedType == String, M3.OptionalMatchedType == String, M4.OptionalMatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<([String], String?, String?, String?)>] = [wrap(matchable: apiKeys) { $0.0 }, wrap(matchable: contextSha) { $0.1 }, wrap(matchable: etag) { $0.2 }, wrap(matchable: header) { $0.3 }]
            return cuckoo_manager.verify(
    """
    getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class ContextFeatureRequestorStub: ContextFeatureRequestor {
    

    

    
    
    
    
     func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?, attributes: [String: [String]]) async -> Response<[FeatureEnvironmentCollection]>?  {
        return DefaultValueRegistry.defaultValue(for: (Response<[FeatureEnvironmentCollection]>?).self)
    }
    
    
    
    
    
     func getFeatureStates(apiKeys: [String], contextSha: String?, etag: String?, header: String?) async -> Response<[FeatureEnvironmentCollection]>?  {
        return DefaultValueRegistry.defaultValue(for: (Response<[FeatureEnvironmentCollection]>?).self)
    }
    
    
}










 class MockContextChangeAware: ContextChangeAware, Cuckoo.ProtocolMock {
    
     typealias MocksType = ContextChangeAware
    
     typealias Stubbing = __StubbingProxy_ContextChangeAware
     typealias Verification = __VerificationProxy_ContextChangeAware

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: false)

    
    private var __defaultImplStub: ContextChangeAware?

     func enableDefaultImplementation(_ stub: ContextChangeAware) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    

    

    
    
    
    
     func contextChangeQueued()  {
        
    return cuckoo_manager.call(
    """
    contextChangeQueued()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                Cuckoo.MockManager.crashOnProtocolSuperclassCall()
                ,
            defaultCall: __defaultImplStub!.contextChangeQueued())
        
    }
    
    

     struct __StubbingProxy_ContextChangeAware: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        
        func contextChangeQueued() -> Cuckoo.ProtocolStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockContextChangeAware.self, method:
    """
    contextChangeQueued()
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_ContextChangeAware: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
    
        
        
        
        @discardableResult
        func contextChangeQueued() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    contextChangeQueued()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class ContextChangeAwareStub: ContextChangeAware {
    

    

    
    
    
    
     func contextChangeQueued()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
}










 class MockUseBasedEdge: UseBasedEdge, Cuckoo.ClassMock {
    
     typealias MocksType = UseBasedEdge
    
     typealias Stubbing = __StubbingProxy_UseBasedEdge
     typealias Verification = __VerificationProxy_UseBasedEdge

     let cuckoo_manager = Cuckoo.MockManager.preconfiguredManager ?? Cuckoo.MockManager(hasParent: true)

    
    private var __defaultImplStub: UseBasedEdge?

     func enableDefaultImplementation(_ stub: UseBasedEdge) {
        __defaultImplStub = stub
        cuckoo_manager.enableDefaultStubImplementation()
    }
    

    
    
    
    
     override var _timeoutInSeconds: Double {
        get {
            return cuckoo_manager.getter("_timeoutInSeconds",
                superclassCall:
                    
                    super._timeoutInSeconds
                    ,
                defaultCall: __defaultImplStub!._timeoutInSeconds)
        }
        
        set {
            cuckoo_manager.setter("_timeoutInSeconds",
                value: newValue,
                superclassCall:
                    
                    super._timeoutInSeconds = newValue
                    ,
                defaultCall: __defaultImplStub!._timeoutInSeconds = newValue)
        }
        
    }
    
    
    
    
    
     override var _initialized: Bool {
        get {
            return cuckoo_manager.getter("_initialized",
                superclassCall:
                    
                    super._initialized
                    ,
                defaultCall: __defaultImplStub!._initialized)
        }
        
        set {
            cuckoo_manager.setter("_initialized",
                value: newValue,
                superclassCall:
                    
                    super._initialized = newValue
                    ,
                defaultCall: __defaultImplStub!._initialized = newValue)
        }
        
    }
    
    
    
    
    
     override var _stopped: Bool {
        get {
            return cuckoo_manager.getter("_stopped",
                superclassCall:
                    
                    super._stopped
                    ,
                defaultCall: __defaultImplStub!._stopped)
        }
        
        set {
            cuckoo_manager.setter("_stopped",
                value: newValue,
                superclassCall:
                    
                    super._stopped = newValue
                    ,
                defaultCall: __defaultImplStub!._stopped = newValue)
        }
        
    }
    
    
    
    
    
     override var _header: String? {
        get {
            return cuckoo_manager.getter("_header",
                superclassCall:
                    
                    super._header
                    ,
                defaultCall: __defaultImplStub!._header)
        }
        
        set {
            cuckoo_manager.setter("_header",
                value: newValue,
                superclassCall:
                    
                    super._header = newValue
                    ,
                defaultCall: __defaultImplStub!._header = newValue)
        }
        
    }
    
    
    
    
    
     override var _cacheTimeout: Date {
        get {
            return cuckoo_manager.getter("_cacheTimeout",
                superclassCall:
                    
                    super._cacheTimeout
                    ,
                defaultCall: __defaultImplStub!._cacheTimeout)
        }
        
        set {
            cuckoo_manager.setter("_cacheTimeout",
                value: newValue,
                superclassCall:
                    
                    super._cacheTimeout = newValue
                    ,
                defaultCall: __defaultImplStub!._cacheTimeout = newValue)
        }
        
    }
    
    
    
    
    
     override var _contextSha: String {
        get {
            return cuckoo_manager.getter("_contextSha",
                superclassCall:
                    
                    super._contextSha
                    ,
                defaultCall: __defaultImplStub!._contextSha)
        }
        
        set {
            cuckoo_manager.setter("_contextSha",
                value: newValue,
                superclassCall:
                    
                    super._contextSha = newValue
                    ,
                defaultCall: __defaultImplStub!._contextSha = newValue)
        }
        
    }
    
    
    
    
    
     override var _callActive: Bool {
        get {
            return cuckoo_manager.getter("_callActive",
                superclassCall:
                    
                    super._callActive
                    ,
                defaultCall: __defaultImplStub!._callActive)
        }
        
        set {
            cuckoo_manager.setter("_callActive",
                value: newValue,
                superclassCall:
                    
                    super._callActive = newValue
                    ,
                defaultCall: __defaultImplStub!._callActive = newValue)
        }
        
    }
    
    
    
    
    
     override var _etag: String? {
        get {
            return cuckoo_manager.getter("_etag",
                superclassCall:
                    
                    super._etag
                    ,
                defaultCall: __defaultImplStub!._etag)
        }
        
        set {
            cuckoo_manager.setter("_etag",
                value: newValue,
                superclassCall:
                    
                    super._etag = newValue
                    ,
                defaultCall: __defaultImplStub!._etag = newValue)
        }
        
    }
    
    
    
    
    
     override var canStart: Bool {
        get {
            return cuckoo_manager.getter("canStart",
                superclassCall:
                    
                    super.canStart
                    ,
                defaultCall: __defaultImplStub!.canStart)
        }
        
    }
    
    
    
    
    
     override var timeoutInSeconds: Double {
        get {
            return cuckoo_manager.getter("timeoutInSeconds",
                superclassCall:
                    
                    super.timeoutInSeconds
                    ,
                defaultCall: __defaultImplStub!.timeoutInSeconds)
        }
        
    }
    
    
    
    
    
     override var etag: String? {
        get {
            return cuckoo_manager.getter("etag",
                superclassCall:
                    
                    super.etag
                    ,
                defaultCall: __defaultImplStub!.etag)
        }
        
        set {
            cuckoo_manager.setter("etag",
                value: newValue,
                superclassCall:
                    
                    super.etag = newValue
                    ,
                defaultCall: __defaultImplStub!.etag = newValue)
        }
        
    }
    
    

    

    
    
    
    
     override func ensureCacheExpired()  {
        
    return cuckoo_manager.call(
    """
    ensureCacheExpired()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.ensureCacheExpired()
                ,
            defaultCall: __defaultImplStub!.ensureCacheExpired())
        
    }
    
    
    
    
    
     override func ensureCacheNotExpired()  {
        
    return cuckoo_manager.call(
    """
    ensureCacheNotExpired()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.ensureCacheNotExpired()
                ,
            defaultCall: __defaultImplStub!.ensureCacheNotExpired())
        
    }
    
    
    
    
    
     override func poll() async {
        
    return await cuckoo_manager.call(
    """
    poll() async
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                await super.poll()
                ,
            defaultCall: await __defaultImplStub!.poll())
        
    }
    
    
    
    
    
     override func contextChangeQueued()  {
        
    return cuckoo_manager.call(
    """
    contextChangeQueued()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.contextChangeQueued()
                ,
            defaultCall: __defaultImplStub!.contextChangeQueued())
        
    }
    
    
    
    
    
     override func context_change(_ newHeader: String) async {
        
    return await cuckoo_manager.call(
    """
    context_change(_: String) async
    """,
            parameters: (newHeader),
            escapingParameters: (newHeader),
            superclassCall:
                
                await super.context_change(newHeader)
                ,
            defaultCall: await __defaultImplStub!.context_change(newHeader))
        
    }
    
    
    
    
    
     override func context_change(_ newHeader: String, attributes: [String: [String]]) async {
        
    return await cuckoo_manager.call(
    """
    context_change(_: String, attributes: [String: [String]]) async
    """,
            parameters: (newHeader, attributes),
            escapingParameters: (newHeader, attributes),
            superclassCall:
                
                await super.context_change(newHeader, attributes: attributes)
                ,
            defaultCall: await __defaultImplStub!.context_change(newHeader, attributes: attributes))
        
    }
    
    
    
    
    
     override func close()  {
        
    return cuckoo_manager.call(
    """
    close()
    """,
            parameters: (),
            escapingParameters: (),
            superclassCall:
                
                super.close()
                ,
            defaultCall: __defaultImplStub!.close())
        
    }
    
    

     struct __StubbingProxy_UseBasedEdge: Cuckoo.StubbingProxy {
        private let cuckoo_manager: Cuckoo.MockManager
    
         init(manager: Cuckoo.MockManager) {
            self.cuckoo_manager = manager
        }
        
        
        
        var _timeoutInSeconds: Cuckoo.ClassToBeStubbedProperty<MockUseBasedEdge, Double> {
            return .init(manager: cuckoo_manager, name: "_timeoutInSeconds")
        }
        
        
        
        
        var _initialized: Cuckoo.ClassToBeStubbedProperty<MockUseBasedEdge, Bool> {
            return .init(manager: cuckoo_manager, name: "_initialized")
        }
        
        
        
        
        var _stopped: Cuckoo.ClassToBeStubbedProperty<MockUseBasedEdge, Bool> {
            return .init(manager: cuckoo_manager, name: "_stopped")
        }
        
        
        
        
        var _header: Cuckoo.ClassToBeStubbedOptionalProperty<MockUseBasedEdge, String> {
            return .init(manager: cuckoo_manager, name: "_header")
        }
        
        
        
        
        var _cacheTimeout: Cuckoo.ClassToBeStubbedProperty<MockUseBasedEdge, Date> {
            return .init(manager: cuckoo_manager, name: "_cacheTimeout")
        }
        
        
        
        
        var _contextSha: Cuckoo.ClassToBeStubbedProperty<MockUseBasedEdge, String> {
            return .init(manager: cuckoo_manager, name: "_contextSha")
        }
        
        
        
        
        var _callActive: Cuckoo.ClassToBeStubbedProperty<MockUseBasedEdge, Bool> {
            return .init(manager: cuckoo_manager, name: "_callActive")
        }
        
        
        
        
        var _etag: Cuckoo.ClassToBeStubbedOptionalProperty<MockUseBasedEdge, String> {
            return .init(manager: cuckoo_manager, name: "_etag")
        }
        
        
        
        
        var canStart: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockUseBasedEdge, Bool> {
            return .init(manager: cuckoo_manager, name: "canStart")
        }
        
        
        
        
        var timeoutInSeconds: Cuckoo.ClassToBeStubbedReadOnlyProperty<MockUseBasedEdge, Double> {
            return .init(manager: cuckoo_manager, name: "timeoutInSeconds")
        }
        
        
        
        
        var etag: Cuckoo.ClassToBeStubbedOptionalProperty<MockUseBasedEdge, String> {
            return .init(manager: cuckoo_manager, name: "etag")
        }
        
        
        
        
        
        func ensureCacheExpired() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockUseBasedEdge.self, method:
    """
    ensureCacheExpired()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func ensureCacheNotExpired() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockUseBasedEdge.self, method:
    """
    ensureCacheNotExpired()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func poll() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockUseBasedEdge.self, method:
    """
    poll() async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func contextChangeQueued() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockUseBasedEdge.self, method:
    """
    contextChangeQueued()
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func context_change<M1: Cuckoo.Matchable>(_ newHeader: M1) -> Cuckoo.ClassStubNoReturnFunction<(String)> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: newHeader) { $0 }]
            return .init(stub: cuckoo_manager.createStub(for: MockUseBasedEdge.self, method:
    """
    context_change(_: String) async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func context_change<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ newHeader: M1, attributes: M2) -> Cuckoo.ClassStubNoReturnFunction<(String, [String: [String]])> where M1.MatchedType == String, M2.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String: [String]])>] = [wrap(matchable: newHeader) { $0.0 }, wrap(matchable: attributes) { $0.1 }]
            return .init(stub: cuckoo_manager.createStub(for: MockUseBasedEdge.self, method:
    """
    context_change(_: String, attributes: [String: [String]]) async
    """, parameterMatchers: matchers))
        }
        
        
        
        
        func close() -> Cuckoo.ClassStubNoReturnFunction<()> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return .init(stub: cuckoo_manager.createStub(for: MockUseBasedEdge.self, method:
    """
    close()
    """, parameterMatchers: matchers))
        }
        
        
    }

     struct __VerificationProxy_UseBasedEdge: Cuckoo.VerificationProxy {
        private let cuckoo_manager: Cuckoo.MockManager
        private let callMatcher: Cuckoo.CallMatcher
        private let sourceLocation: Cuckoo.SourceLocation
    
         init(manager: Cuckoo.MockManager, callMatcher: Cuckoo.CallMatcher, sourceLocation: Cuckoo.SourceLocation) {
            self.cuckoo_manager = manager
            self.callMatcher = callMatcher
            self.sourceLocation = sourceLocation
        }
    
        
        
        
        var _timeoutInSeconds: Cuckoo.VerifyProperty<Double> {
            return .init(manager: cuckoo_manager, name: "_timeoutInSeconds", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _initialized: Cuckoo.VerifyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "_initialized", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _stopped: Cuckoo.VerifyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "_stopped", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _header: Cuckoo.VerifyOptionalProperty<String> {
            return .init(manager: cuckoo_manager, name: "_header", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _cacheTimeout: Cuckoo.VerifyProperty<Date> {
            return .init(manager: cuckoo_manager, name: "_cacheTimeout", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _contextSha: Cuckoo.VerifyProperty<String> {
            return .init(manager: cuckoo_manager, name: "_contextSha", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _callActive: Cuckoo.VerifyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "_callActive", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var _etag: Cuckoo.VerifyOptionalProperty<String> {
            return .init(manager: cuckoo_manager, name: "_etag", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var canStart: Cuckoo.VerifyReadOnlyProperty<Bool> {
            return .init(manager: cuckoo_manager, name: "canStart", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var timeoutInSeconds: Cuckoo.VerifyReadOnlyProperty<Double> {
            return .init(manager: cuckoo_manager, name: "timeoutInSeconds", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
        
        
        var etag: Cuckoo.VerifyOptionalProperty<String> {
            return .init(manager: cuckoo_manager, name: "etag", callMatcher: callMatcher, sourceLocation: sourceLocation)
        }
        
        
    
        
        
        
        @discardableResult
        func ensureCacheExpired() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    ensureCacheExpired()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func ensureCacheNotExpired() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    ensureCacheNotExpired()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func poll() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    poll() async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func contextChangeQueued() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    contextChangeQueued()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func context_change<M1: Cuckoo.Matchable>(_ newHeader: M1) -> Cuckoo.__DoNotUse<(String), Void> where M1.MatchedType == String {
            let matchers: [Cuckoo.ParameterMatcher<(String)>] = [wrap(matchable: newHeader) { $0 }]
            return cuckoo_manager.verify(
    """
    context_change(_: String) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func context_change<M1: Cuckoo.Matchable, M2: Cuckoo.Matchable>(_ newHeader: M1, attributes: M2) -> Cuckoo.__DoNotUse<(String, [String: [String]]), Void> where M1.MatchedType == String, M2.MatchedType == [String: [String]] {
            let matchers: [Cuckoo.ParameterMatcher<(String, [String: [String]])>] = [wrap(matchable: newHeader) { $0.0 }, wrap(matchable: attributes) { $0.1 }]
            return cuckoo_manager.verify(
    """
    context_change(_: String, attributes: [String: [String]]) async
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
        
        
        @discardableResult
        func close() -> Cuckoo.__DoNotUse<(), Void> {
            let matchers: [Cuckoo.ParameterMatcher<Void>] = []
            return cuckoo_manager.verify(
    """
    close()
    """, callMatcher: callMatcher, parameterMatchers: matchers, sourceLocation: sourceLocation)
        }
        
        
    }
}


 class UseBasedEdgeStub: UseBasedEdge {
    
    
    
    
     override var _timeoutInSeconds: Double {
        get {
            return DefaultValueRegistry.defaultValue(for: (Double).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var _initialized: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var _stopped: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var _header: String? {
        get {
            return DefaultValueRegistry.defaultValue(for: (String?).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var _cacheTimeout: Date {
        get {
            return DefaultValueRegistry.defaultValue(for: (Date).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var _contextSha: String {
        get {
            return DefaultValueRegistry.defaultValue(for: (String).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var _callActive: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var _etag: String? {
        get {
            return DefaultValueRegistry.defaultValue(for: (String?).self)
        }
        
        set { }
        
    }
    
    
    
    
    
     override var canStart: Bool {
        get {
            return DefaultValueRegistry.defaultValue(for: (Bool).self)
        }
        
    }
    
    
    
    
    
     override var timeoutInSeconds: Double {
        get {
            return DefaultValueRegistry.defaultValue(for: (Double).self)
        }
        
    }
    
    
    
    
    
     override var etag: String? {
        get {
            return DefaultValueRegistry.defaultValue(for: (String?).self)
        }
        
        set { }
        
    }
    
    

    

    
    
    
    
     override func ensureCacheExpired()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func ensureCacheNotExpired()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func poll() async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func contextChangeQueued()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func context_change(_ newHeader: String) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func context_change(_ newHeader: String, attributes: [String: [String]]) async  {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
    
    
    
     override func close()   {
        return DefaultValueRegistry.defaultValue(for: (Void).self)
    }
    
    
}




