# TodoServer

A todo server, built with the Vapor web framework, that uses the FeatureHub SDK in this repository. The titles of the
todos change with the features. The end-to-end tests (`../TodoServerTests`, and `.github/workflows/e2e-tests.yaml`) run
against it.

## Getting Started

It needs a FeatureHub, and a client evaluated API key (one with a `*` in it), as it has many users.

```bash
export FEATUREHUB_EDGE_URL=http://localhost:8085
export FEATUREHUB_CLIENT_API_KEY='default/...*...'
swift run
```

It listens on port 8099, or `TODO_PORT`. It streams its features, unless one of these is set:

| Variable | |
|---|---|
| `FEATUREHUB_CONNECT_TYPE` | `streaming`, `active` (polling) or `passive` (polling when a feature is used) |
| `FEATUREHUB_CONNECT_INTERVAL` | how often to poll, such as `30s`. It is at least 5 seconds, or `0` to only ask once |

Both kinds of polling need an interval, and with only an interval the polling is active:

```bash
FEATUREHUB_CONNECT_TYPE=passive FEATUREHUB_CONNECT_INTERVAL=30s swift run
```

These are read by the example, not by the SDK.

## The API

| Request | |
|---|---|
| `GET /todo/{user}` | the user's todos |
| `POST /todo/{user}` | adds a todo, `{"id": "1", "title": "buy"}` |
| `PUT /todo/{user}/{id}/resolve` | marks a todo as done |
| `DELETE /todo/{user}/{id}` | removes a todo |
| `DELETE /todo/{user}` | removes all of them |
| `GET /health/readiness` | 200 once there are features |

## The features

| Feature | Type | |
|---|---|---|
| `FEATURE_TITLE_TO_UPPERCASE` | flag | titles are in upper case |
| `FEATURE_STRING` | string | is added to the title `buy` |
| `FEATURE_NUMBER` | number | is added to the title `pay` |
| `FEATURE_JSON` | JSON | its `foo` is added to the title `find` |

## Tests and Docker

```bash
swift test
```

The image has to be built from the root of the repository, as it includes the SDK:

```bash
docker build -t todo-server -f examples/TodoServer/Dockerfile .
```

### See more

- [Vapor Website](https://vapor.codes)
- [Vapor Documentation](https://docs.vapor.codes)
- [Vapor GitHub](https://github.com/vapor)
- [Vapor Community maintained packages](https://github.com/vapor-community)
