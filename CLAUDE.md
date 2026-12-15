# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repository is

Centralized contract repository (contract-first development) — the single source of truth for the APIs shared by all backend services: OpenAPI contracts for REST (public APIs, consumed by BFFs and API gateways) and protobuf contracts for gRPC (service-to-service RPCs and streaming only). It contains **only** contracts and the Go code generated from them. Never add business logic, service implementations, or database code here.

## Commands

```sh
buf lint                                      # lint (STANDARD rule set)
buf format -w                                 # format protos in place
buf generate                                  # regenerate gen/go (always commit the result)
buf breaking --against '.git#branch=main'     # breaking-change check vs main
buf dep update                                # refresh googleapis dep in buf.lock
scripts/generate-rest.sh                      # regenerate gen/rest from openapi/ (always commit the result)
scripts/openapi-breaking.sh [base-ref]        # OpenAPI breaking-change check (default origin/main)
go build ./...                                # verify generated code compiles
```

There are no tests; verification is `buf lint` + `buf build` + `scripts/generate-rest.sh` + `go build ./...`. CI (`.github/workflows/ci.yaml`) fails on lint, format, breaking changes (proto and OpenAPI), or a stale `gen/go` or `gen/rest` directory.

## Architecture

- `openapi/<domain>/v<N>/openapi.yaml` — REST contracts (OpenAPI 3.0.3), one directory per domain per major version, with an `oapi-codegen.yaml` beside each. Current: `auth` (Authentication Module), `example` (template reference).
- `proto/probopass/<domain>/v<N>/` — gRPC contracts, only for service-to-service RPCs and streaming. Current: `common` (pagination, metadata, errors), `identity` (IdentityService), `example` (template reference).
- `gen/go/` — committed output of `buf generate` (go and grpc plugins, remote, `paths=source_relative`). Package naming mirrors the path: `probopass.<domain>.v<N>`.
- `gen/rest/<domain>/v<N>/` — committed output of `scripts/generate-rest.sh` (oapi-codegen v2.9.0: models, chi-server, strict-server). Package `<domain>restv<N>`. `buf generate` cleans `gen/go` only, so the two never collide.
- Go module: `github.com/kurnhyalcantara/probopass`.
- `go_package` is set by Buf managed mode (`buf.gen.yaml`); never hand-write `option go_package` in protos.
- `common/v1` is the only proto package other domains may import. Domains must not import each other.

## Transport rules

- Public operations (consumed by BFFs and API gateways) are REST only: define them in `openapi/`, never in `.proto`.
- Service-to-service unary calls are gRPC only, in an internal `service` (e.g. `InternalAuthService`). Service-to-service REST is not allowed; do not publish REST clients.
- Protos carry no `google.api.http` annotations and there is no grpc-gateway plugin.

## REST contract conventions

- Every success response is HTTP 200 with the envelope `code`, `code_client` ("00"), `title`, `detail`, and the payload under `data` (`{}` when there is none). Model it as `allOf: [Envelope, {data: <Payload>}]`; the server (kingler `httpapi`) fills the envelope fields.
- Business errors are HTTP 200 with `application/problem+json` (`Problem`); add `401`/`403`/`429` entries only for codes that keep a real status, and a `default` `SystemError`.
- Every scalar field is a `string`.
- `operationId` is the Go method name; request and payload schemas are dedicated per operation.
- Document every operation, schema, and field. Mark operations the PRD has not fully specified with `x-draft: true`.
- Breaking changes to a released `v<N>` are forbidden; create `v<N+1>` (`/api/v<N+1>/...`) alongside. `scripts/openapi-breaking.sh` enforces this in CI.
- After any spec change, run `scripts/generate-rest.sh && go build ./...` and commit `gen/rest/` in the same commit as the spec.

## Proto contract conventions

- Every RPC takes/returns dedicated messages named `<Rpc>Request` / `<Rpc>Response` — never share or reuse request/response messages across RPCs.
- Document every service, RPC, message, and field with comments — they are the API documentation consumers see.
- Breaking changes to a released `vN` package are forbidden. Evolve by adding fields/RPCs, or create `v(N+1)` alongside the old version. `buf breaking` enforces this in CI.
- After any proto change, run `buf format -w && buf lint && buf generate` and commit `gen/go/` in the same commit as the protos.
