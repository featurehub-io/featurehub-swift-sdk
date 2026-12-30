import Vapor
@preconcurrency import featurehub_swift_sdk

/// configures your application
func configure(_ app: Application) async throws {
    // uncomment to serve files from /Public folder
    // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    guard let edgeUrl = Environment.get("FEATUREHUB_EDGE_URL") else {
        throw MissingEnvironmentVariable(name: "FEATUREHUB_EDGE_URL")
    }

    guard let apiKey = Environment.get("FEATUREHUB_CLIENT_API_KEY") else {
        throw MissingEnvironmentVariable(name: "FEATUREHUB_CLIENT_API_KEY")
    }

    let featureHub = try EdgeFeatureHubConfig(edgeUrl, [apiKey])
    try connect(featureHub, type: Environment.get("FEATUREHUB_CONNECT_TYPE"), interval: Environment.get("FEATUREHUB_CONNECT_INTERVAL"))
    // asking for a context starts getting the features, so that they are here before the first request is
    _ = featureHub.newContext()
    app.lifecycle.use(CloseFeatureHub(config: featureHub))

    // --port wins over this
    app.http.server.configuration.port = Environment.get("TODO_PORT").flatMap(Int.init) ?? 8099

    // every request gets a FeatureHub context in its storage
    app.middleware.use(FeatureHubContextMiddleware(config: featureHub))

    // register routes
    try routes(app, featureHub: featureHub)
}
