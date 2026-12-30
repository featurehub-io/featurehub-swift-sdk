# TodoServerTests

End-to-end tests of a todo server that uses a FeatureHub SDK, in any language. They change features in FeatureHub with this
SDK's `FeatureUpdater`, watch for each change with this SDK, and then check what the server does. The scenarios are in the
FeatureHub SDK specifications (`todo-server-tests.yaml`).

The environment needs the features listed in [the todo server's README](../TodoServer/README.md), and the API key's service
account needs permission to read, lock, unlock and change them.

```bash
export APP_SERVER_URL=http://localhost:8099
export FEATUREHUB_EDGE_URL=http://localhost:8085
export FEATUREHUB_CLIENT_API_KEY='default/...*...'
swift test
```

If the todo server polls, set `FEATUREHUB_CONNECT_INTERVAL` to its interval (`5s`, for example), and these will poll too.

* `TodoApiTests` test the server: `swift test --filter TodoApiTests`
* `FeatureHubOnlyTests` don't use the server, only FeatureHub and this SDK

Without `APP_SERVER_URL` they are skipped.
