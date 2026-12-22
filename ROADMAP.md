# Roadmap

Where patternmesh is going, release by release. Items are **directional, not commitments**: priorities, designs and order can change. For what has shipped, see [CHANGELOG.md](./CHANGELOG.md).

**Latest published version:** `0.9.1` of `@patternmeshjs/core`, `@patternmeshjs/aws-sdk-v3` and `@patternmeshjs/streams`.

## What patternmesh is for

You declare your entities and the access patterns your application needs, once. From that one declaration you get:

- **Typed repositories**, so application code never builds a key or an expression by hand.
- **A plan for every operation** (`explain`), so a reviewer can see what a change sends to DynamoDB before it runs.
- **Everything else that can be derived from a model**: tests, migrations, documentation, table definitions, IAM policies, and a description an AI coding agent can read.

The library stays DynamoDB-only and access-pattern-first. It does not hide the table: keys, indexes and item collections stay visible and explicit.

## Where 0.9 falls short

The first releases built the model and the runtime. Some of what the documentation promises is not true yet, and the next release exists to make it true:

- Repositories are not typed from the schema: a wrong field name or a wrong key compiles.
- The quick start does not compile under `strict`.
- `explain` and execution are built by separate code, and differ for some operations.
- An update to a field does not rebuild the index keys derived from it.
- `update` on a missing item creates a partial item.
- Key attribute names are not escaped, and key parts are not escaped against the separator.
- Sort-key conditions cover equality, prefix and range only; filters and conditions lack several operators.

## 0.10: typed and true

Everything the README says is checked by the compiler and by CI.

- **A typed surface.** Items, create inputs, keys, pattern inputs and results, updates, conditions and transactions are inferred from the schema, with no annotation in user code. `find.<name>` exists exactly for the patterns declared.
- **An identity-first builder.** `entity().inTable().identity().keys().index().accessPatterns()`, with key and index functions typed from the fields they read.
- **Typed ids.** `id("usr")` is `` `usr_${string}` `` in the type and is checked when written.
- **Typed relations, read bundles and write recipes.**
- **One compile path.** Every operation compiles to one `CompiledOperation`, which is what the adapter sends and what `explain` returns. `toSdkCommand(compiled)` exposes it for SDK options the library does not model.
- **Write integrity.** Index keys are rebuilt when an update changes a field they read. `update` refuses a missing item unless asked to upsert. Every attribute name is escaped. A user filter is kept apart from the entity filter. Key parts are escaped.
- **Sparse indexes by declaration.** An item without the fields an index reads is not in that index.
- **Documentation that compiles.** Every example in a README or a guide is compiled under `strict` in CI, and the packed packages are consumed by a TypeScript project in the smoke test.
- **Current toolchain.** Node 22 and later, current TypeScript and test tooling, and a dependency tree with no known advisory.

  0.10 changes the builder's order and so breaks 0.9 code. The release notes list each change.

## 0.11: real tables

What a production table needs, including a table the library did not create.

- **A typed expression builder** for filters, conditions and projections: comparison, `between`, `in`, `not`, `size`, `attribute_type`, nested paths, and projections that narrow the result type.
- **All sort-key conditions**: `<`, `<=`, `>`, `>=` beside equality, prefix and range.
- **Multi-attribute index keys.** Global secondary indexes with up to four partition and four sort attributes, declared from fields with no string joining, and queried with typed left-to-right conditions.
- **Existing tables.** The discriminator's attribute name and values set by the model; items written before the library, with no discriminator; attribute name mapping; a guide and a recipe for adopting a table in place.
- **Conditional writes as first-class calls.** `put` with a condition, create-if-absent, and typed access to the item returned when a condition fails.
- **Optimistic locking.** A `version()` field that is checked and incremented on every write unless the call opts out.
- **Uniqueness constraints.** `unique()` on a field or a set of fields, kept by guard items in the same transaction as the write.
- **Managed fields.** `createdAt()`, `updatedAt()`, generated ids (`ulid`, `ksuid`, `uuid v7`) and `ifNotExists` defaults.
- **Collections.** One query over an item collection that returns several entity types, each typed, grouped or as a stream.
- **Pagination helpers.** `for await` over pages or items, a total limit across pages, parallel scan with merge, and cursors that are signed or encrypted for an untrusted boundary.
- **Batch that scales.** Automatic chunking past the service limits, retry of unprocessed items with backoff and jitter, and one `BatchGetItem` across entities.
- **Transactions.** Typed cancellation reasons that name the participant, idempotency token helpers, and a guard on the 100-item and 4 MB limits before the request is sent.
- **Key helpers.** Zero-padded numbers, sortable dates, descending order, explicit write shards with scatter-gather reads, and bounded prefixes.
- **Size and limit guards.** An estimate of an item's size before it is written, with a warning near 400 KB.
- **Consistency per call**, abort signals and per-call timeouts.
- **Tenant scope.** A connection bound to one tenant, whose keys cannot leave the tenant's prefix.

## 0.12: test and evolve

Two packages that every adopter otherwise builds alone.

### `@patternmeshjs/testing`

- **An in-memory adapter** with DynamoDB's semantics for keys, conditions, updates, indexes, transactions, pagination and TTL. It passes the same contract suite the AWS adapter passes against DynamoDB Local, so the fake cannot drift.
- **A DynamoDB Local harness**: start, create the table from `defineTable`, seed, reset between tests.
- **Plan assertions**: `expectPlan(...)`, plan snapshots, and a failure when a pattern starts to scan or to filter.
- **Generators**: valid items for any entity from its schema, for property tests and fixtures.
- **A clock** for TTL and timestamps.

### `@patternmeshjs/migrations`

- **Schema versions.** A version on each item, upgrade on read, and write-time upgrade.
- **Versioned transforms** with a dry run and a report of what would change.
- **A backfill runner** with parallel segments, checkpoints that survive a restart, a rate limit, and a verification pass.
- **Index rollout.** Add an index, backfill its keys, switch the pattern, remove the old one, each step reversible.
- **Dual write and cut-over** helpers for changing a key design.
- **Adoption.** Stamp an existing table's items with the discriminator and the derived keys the model declares.

## 0.13: describe

The model as data, for other tools.

- **Standard Schema.** Entities are Standard Schema validators, and a field can take one, so Zod, Valibot and ArkType work without an adapter package.
- **JSON Schema export** for entities and pattern inputs, for API frameworks and structured output.
- **A model manifest.** One JSON document with entities, keys, indexes, patterns and relations, versioned, with a published schema.
- **A CLI**, `patternmesh`:
  - `docs` writes the access-pattern table, the key layout and an entity diagram as Markdown;
  - `plan` writes the plans a pull request changes, as a report;
  - `diff` compares two versions of a model and names what breaks stored data;
  - `lint` runs the checks of the next release.
- **NoSQL Workbench** import and export of the data model.
- **An explain visualizer** (`@patternmeshjs/devtools`): plans, index routing and filter warnings in a page.

## 0.14: operate

- **Lint.** A filter on a hot path, an unbounded query, a scan, an index projection that does not cover a pattern, an item collection near 10 GB on a table with a local index, a hot partition key, a fan-out.
- **Estimates.** Read and write capacity units in every plan, and a cost estimate per pattern from a declared workload.
- **Observability.** OpenTelemetry spans and metrics named by access pattern: consumed capacity, items scanned against items returned, retries, throttles. Redaction hooks for logs.
- **Table definitions** from `defineTable`: CloudFormation, CDK, Pulumi, SST and Terraform, and a drift check against a deployed table.
- **IAM.** A least-privilege policy from the declared patterns, with `dynamodb:LeadingKeys` conditions for a tenant scope. Reviewed by a person, never applied.
- **Retries.** A documented retry policy with the error taxonomy, and middleware interop tests with the AWS SDK.
- **A DAX adapter** (exploring).

## 0.15: agents

AI coding agents write a large share of data-access code. A declared model is something they can read and be checked against.

- **An MCP server** over a project's model: list entities and patterns, explain an operation, check a proposed pattern, read the lint findings. Read-only.
- **Model in, code out.** Generate a patternmesh model from a data-model document produced by a modelling tool or by an agent, and validate it against the access patterns it lists.
- **An agent guide** shipped in the package: how to add an entity, a pattern and a migration, with the commands that check each.
- **`llms.txt`** and a machine-readable API reference.
- **Tool definitions** from patterns: an access pattern exposed as a typed tool with its JSON Schema.

## 0.16: streams and events

- **Typed handlers per entity** generated from the model, with the changed fields named.
- **Recipes**: transactional outbox, materialized aggregates, change fan-out, idempotent consumers.
- **`@patternmeshjs/kinesis`** for Kinesis Data Streams, sharing decoding and routing with `@patternmeshjs/streams`.
- **Shard polling** helpers for consumers outside Lambda, and EventBridge Pipes event shapes.
- **Observability hooks** for decode, unknown-entity and view-type-mismatch events.

## 1.0: stability

- **A recorded public surface**, reviewed, with a check in CI that a change to it is deliberate.
- **Strict SemVer** from here on, and per-package versions.
- **Two reference applications**, one adopted from an existing hand-written table and one built new, kept in step with the library.
- **A documentation site** with a guide per feature, a comparison with the other DynamoDB libraries, and a migration guide from each.
- **Benchmarks** of the overhead over the raw SDK, and a bundle-size budget enforced in CI.

## After 1.0 (exploring)

- **Multi-table `connect`.** One client and several tables, with cross-table transactions where the service allows.
- **Edge runtimes.** A fetch-based adapter for runtimes without the AWS SDK; Bun and Deno in the test matrix.
- **PartiQL** as an optional package, with entity mapping where it is possible.
- **Attribute-level encryption** hooks.
- **Readers for table exports** to S3, typed by the model.
- **New service features** as they arrive, each weighed against the access-pattern-first model.

## Ecosystem

> Adjacent packages reinforce the core; the core compiler stays narrow and owns nothing it can delegate. See [docs/dev/validation-boundary.md](./docs/dev/validation-boundary.md) for the boundary that governs package splits.

### Adjacent packages

| Package                     | Release | What it is                                                 |
| --------------------------- | ------- | ---------------------------------------------------------- |
| `@patternmeshjs/testing`    | 0.12    | In-memory adapter, DynamoDB Local harness, plan assertions |
| `@patternmeshjs/migrations` | 0.12    | Schema versions, transforms, backfills, index rollout      |
| `@patternmeshjs/cli`        | 0.13    | Documentation, plan reports, model diff, lint              |
| `@patternmeshjs/devtools`   | 0.13    | Explain visualizer                                         |
| `@patternmeshjs/otel`       | 0.14    | OpenTelemetry instrumentation                              |
| `@patternmeshjs/iac`        | 0.14    | Table definitions and policies for infrastructure tools    |
| `@patternmeshjs/mcp`        | 0.15    | MCP server over a model                                    |
| `@patternmeshjs/kinesis`    | 0.16    | Kinesis Data Streams consumers                             |

A separate `@patternmeshjs/zod` package is no longer planned: Standard Schema support in `core` covers it without a dependency.

## DynamoDB parity checklist

What the library covers at the SDK level. The parity bar: every data-plane operation is reachable through a typed API or through `toSdkCommand(compiled)`. Control-plane operations are out of scope, apart from generating table definitions.

### Item APIs

- [x] `GetItem` (with `ConsistentRead`, `ProjectionExpression`)
- [x] `PutItem` (with `ConditionExpression`, `ReturnValues`)
- [x] `UpdateItem` (with `ReturnValues` variants, `ReturnValuesOnConditionCheckFailure`)
- [x] `DeleteItem` (with condition and return options)
- [ ] `Query`: equality, prefix and range on the sort key today; every comparison in 0.11
- [x] `Scan` (with `Segment` / `TotalSegments`, filters, projection, pagination)
- [x] `BatchGetItem` (with unprocessed retry)
- [x] `BatchWriteItem` (with unprocessed retry)
- [x] `TransactGetItems`
- [x] `TransactWriteItems` (checks, writes, cancellation semantics)
- [ ] Multi-attribute index keys (0.11)
- [ ] `ExecuteStatement` / `BatchExecuteStatement` (PartiQL, optional, after 1.0)

### Cross-cutting options

- [ ] `ExpressionAttributeNames` on every compiled path: key conditions are not escaped today (0.10)
- [x] `ExpressionAttributeValues` on every compiled path
- [x] `ReturnConsumedCapacity` passthrough
- [ ] `ReturnItemCollectionMetrics` (partial)
- [x] `ClientRequestToken` / idempotency for transactional writes
- [x] Error-taxonomy mapping for common AWS exceptions
- [ ] `toSdkCommand(compiled)` (0.10)

### Beyond core item parity

- [x] Streams consumer helpers (`@patternmeshjs/streams`)
- [x] TTL modeling helpers (`ttl()` field and lifecycle recipes)
- [ ] Table definitions for infrastructure tools (0.14)

## Shipped

- **v0.1 – v0.4:** core modeling DSL, repositories, access patterns, transactions, batch, `Scan`, LSI routing, consumed-capacity passthrough.
- **v0.5 – v0.6:** relations DSL, read bundles, orchestration primitive.
- **v0.7:** complex attribute types (`object`, `list`, `stringSet`, `numberSet`, `json`, `pathRef`).
- **v0.8:** `@patternmeshjs/streams`, the `ttl()` field, lifecycle recipes (`softDelete`, `archive`).
- **v0.9:** reserved-attribute guards, strict cursor validation, the `put` and strict `create` split, stricter streams defaults, Apache-2.0 licensing, Changesets releases with npm provenance, `publint` and `attw` gates, the TypeDoc API reference and the docs site, and the tarball smoke test.

## Versioning discipline

- **`0.x` minor** releases may break the API while the surface settles; the release notes list every change a user has to make.
- **`1.0` onwards**: strict SemVer for public types and runtime behavior.
- **Snapshot `explain()` output** in tests whenever compilers are tightened, so a patch release cannot silently change a generated expression. See [docs/dev/testing.md § explain-plan snapshots](./docs/dev/testing.md#explain-plan-snapshots).
- **Snapshot churn requires a changeset.** If a pull request changes an `explain` snapshot, a consumer's request to DynamoDB changed. That is externally visible and needs the right bump.

## Not planned

Items we have decided not to pursue, with reasons.

- **Global Tables / multi-region routing**: consumer-owned. DynamoDB handles the replication.
- **Schema migrations inside `core`**: they belong in `@patternmeshjs/migrations`, with its own cadence.
- **Automatic sharding**: the library offers explicit shard helpers so that the hotspot stays visible; sharding behind the caller's back hides the problem.
- **GraphQL and framework integrations**: consumers can wrap repositories themselves.
- **A generated-code ORM**: opposed to "repositories over generated code". Generating a model from a document is a starting point, not the runtime.
- **A NoSQL Workbench replacement**: `@patternmeshjs/devtools` explains compiled plans and stops there.
- **Other databases**: the point is access-pattern-first DynamoDB design.
- **Public `derived()` / `internal()` field builders**: these stay compiler-internal (see [docs/dev/repo-architecture.md](./docs/dev/repo-architecture.md)).
- **A decorators-based DSL**: the fluent builder expresses the same without coupling to decorator semantics.

## How to influence the roadmap

Open an issue describing your use case, prior art and constraints. See [CONTRIBUTING.md](./CONTRIBUTING.md) for the contribution process and [docs/dev/](./docs/dev/) for the maintainer docs.
