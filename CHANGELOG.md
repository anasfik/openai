# 9.0.2

Maintenance release.

## Security

- `OpenAILogger` no longer writes sensitive header values (`Authorization`,
  API keys, tokens, secrets, cookies) to logs; they are masked as `****`.
  API key logging now shows only the last 4 characters (was the last 10).

## Changed

- CI: added `dart analyze lib test` and a formatting check; pinned
  `actions/checkout` v5.1.0 and updated `dart-lang/setup-dart` to v1.9.0;
  minimal `contents: read` workflow permissions.
- Dev dependencies: `lints` ^6.1.0, `test` ^1.34.0.
- Docs: added `SECURITY.md`, `CONTRIBUTING.md`, and a PR template; corrected
  the README compatible-provider base URL example (`version` is appended to
  `baseUrl`) and documented the `version` override.

# 9.0.1

Documentation only (no code changes):

- README: corrected quickstart (`textContent` factory), added
  ChatKit/Live/Decisions/Safety/Vaults/webhook-endpoint coverage rows,
  completed configuration options, and a "Migrating to 9.0.0" section
  listing the breaking signatures.
- CHANGELOG: 9.0.0 breaking changes consolidated into one section.
- `doc/api-audit-2.3.0.md`: marked shipped in 9.0.0; stale encoding notes
  corrected.

# 9.0.0

Full alignment with the OpenAPI 2.3.0 spec (272 paths, 437 operations; see
`doc/api-audit-2.3.0.md` for the wave-by-wave audit). Waves 1–3 fixed request
shapes the real API rejects, completed typed parameter coverage, and added
the missing resources (ChatKit, Live, Decisions, Safety, Vaults, webhook
endpoints). Two review passes followed, then waves 5–8 completed the
organization administration surface. Breaking changes are consolidated below.

## Bug fixes

- `responses.compact` now sends the spec-required `model` (and
  `input`/`previous_response_id`/etc.) instead of a non-spec `response_id`.
- `audio.createVoiceConsent` uploads the file as `recording` with `name` and
  `language` fields, as the spec requires.
- Spend alerts now use `/organization/spend_alerts` (was
  `/organization/spend_limit/alerts`, which 404s).
- Responses with status `in_progress` no longer parse as failed.
- Embeddings accept token-array inputs and parse `base64` string embeddings.

## Additions

- Skills: `create`, `updateDefaultVersion`, `createVersion`, `deleteVersion`;
  `description`/`defaultVersion`/`latestVersion` on the skill model. Single
  zip vs directory upload is explicit (`directory: true` forces `files[]`).
- Audio: `createVoiceFromPrompt`, `createVoiceFromConsent`, `deleteVoice`,
  `updateVoiceConsent`.
- Fine-tuning checkpoint permissions: list/create/delete.
- Chat stored completions: `list` (with `metadata[key]` query expansion),
  `update`, `delete`.
- Spend alerts: `retrieveAlert`, `updateAlert`.

## Breaking changes

- `responses.compact({responseId})` removed; use
  `compact({model, input, previousResponseId, ...})`.
- `audio.createVoiceConsent` requires `name` and `language` named parameters.
- `OpenAISpendLimits.createAlert` takes `thresholdAmount` (int cents),
  `currency`, `interval`, and `recipients` instead of the previous
  `thresholdUsd` shape.
- Realtime `hangupCall` now POSTs `/v1/realtime/calls/{id}/hangup` per spec
  (was a DELETE on a non-spec path).
- `OpenAISpendLimits.update` takes `thresholdAmount`/`currency`/`interval`
  (was `hardLimitUsd`/`softLimitUsd`, which the API rejected).
- `OpenAIRateLimits.list` requires `projectId`.
- `OpenAIServiceAccounts.deleteApiKey` removed (no such spec operation); use
  `createApiKey`. `serviceAccounts.create` no longer sends `role`.
- `groups.addUsers(userIds:)` replaced by `groups.addUser(userId:)`;
  `groups.create`/`update` send only `name` (`description` dropped).
- Data retention updates take `retentionType`; `DataRetentionConfig` now
  holds `object`/`type` (was an id/window-days shape the API rejected).
- `certificates.create` drops `purpose` (`name` is now optional).
- `projects.listApiKeys({ownerProjectAccess})` is the spec string enum
  (`active`/`inactive`/`any`), not bool. `adminApiKeys.create` takes
  `expiresInSeconds` (was non-spec `scope`).
- List-parameter renames to match the spec: `users.list(emails:)`,
  `costs.list(page:)`, `usage(page:)` (were `email`/`after`).
- Parameter type tightenings: responses `moderation` is now
  `Map<String, dynamic>?` (was `dynamic`); fine-tuning `integrations` is now
  `List<Map<String, dynamic>>`.

## Wave 2 — spec param coverage

- Chat `create`/`createStream`: `metadata`, `safety_identifier`,
  `prompt_cache_key`/`retention`/`options`, `service_tier`, `modalities`,
  `verbosity`, `store`, `moderation`, `parallel_tool_calls`, `prediction`,
  `function_call`, `functions`, `web_search_options`, `audio`. Stream methods
  now actually send `logprobs`/`top_logprobs`. `developer` message role;
  message `refusal`/`audio`/`function_call` fields.
- Responses `create`/`createStream`: `user`, `prompt_cache_retention`/
  `options`, `background_options`, `access_programs`, `storage_routing`,
  `image`, `moderation`, `context_management`, `extraParams`. `compact`
  gained `tools`/`image`/`prompt_cache_options`. Response model parses
  `object`, `completed_at`, `user`, `prompt_cache_retention`.
- Images: `stream`, `safety_identifier`, `frame_count`, `frame_duration_ms`,
  `complexity`, `svg`, `moderation`, `encrypted_edit_state`, `markup`;
  `gif`/`svg` output formats; `variationResponse()` returns the full wrapper.
- Audio: speech `stream_format` + custom voice `{id}`; `marin`/`cedar`
  voices; `diarized_json`; transcription `languages`, `keywords`, `stream`,
  `known_speaker_names`/`references`.
- Bug fixes: evals `cancel` appends `/cancel`; container file create no
  longer double-slashes; fine-tuning `create` sends `integrations`.

## Wave 3 — new resources

- `decisions.create` (raw body passthrough).
- `safety.getAlert`, `safety.getCase`.
- `chatkit`: session create/cancel, threads list/get/delete, thread items.
  The required `OpenAI-Beta: chatkit_beta=v1` header is sent automatically.
- `live`: session create/accept/fork/hangup/refer/reject, content download.
- `vaults`: vault CRUD + credential CRUD/rotate.
- `webhook_endpoints` (project + `organization/webhook_endpoints`): list,
  create, retrieve, update, delete, rotate_secret, test, event types.
- Empty 200 responses (e.g. live hangup) now decode to `{}`.

## Review fixes

- Fine-tuning `integrations` is `List<Map<String, dynamic>>` (was dynamic).
- Images `create(stream: true)` and transcription `stream: true` throw
  `ArgumentError` — use `createStream` (images) instead; edit/transcription
  streaming is not implemented.
- Transcriptions with `response_format: diarized_json` return a typed
  `OpenAITranscriptionDiarizedModel`.
- Multipart array fields (transcription `languages`, `keywords`,
  `known_speaker_*`, `timestamp_granularities`, `include`) are now sent as
  repeated parts instead of comma-joined strings.
- Speech `streamFormat: 'sse'` throws `ArgumentError` (SSE speech streaming
  not implemented); `'audio'` only.
- Responses `moderation` parameter typed `Map<String, dynamic>?`;
  `createStream` covers the same params as `create`.
- Chat completion message equality now includes
  `name`/`refusal`/`audio`/`functionCall`.

## Waves 5–8 — organization admin completion

All remaining organization ops from the spec are implemented:

- Profile get/update; API key expiry policy, API key settings, service-tier
  settings, text watermarking (org + project).
- Users modify/delete + role assignments; invites retrieve; admin API keys
  get; roles create/update/delete; groups retrieve/retrieveUser/role
  assignments.
- Projects: modify, model/hosted-tool permission writes, project
  users/groups/api_keys CRUD.
- Certificates get/modify + project list/activate/deactivate.
- Service accounts retrieve/update + `createApiKey`.
- Spend limits: spec-shaped update, delete, project parity; project spend
  alerts.
- New: `externalKeys`, `externalStorage` (validate included), `health`
  alert rules/alerts (org + project), `workloadIdentityProviders` +
  federation rules.

## Second review — organization spec shapes

Fixed request/response shapes the real API rejects (found by code review;
all pre-existing or wave 5–8 code):

- Data retention: `update`/`updateForProject` take `retentionType`
  (`retention_type`); `DataRetentionConfig` now holds `object`/`type`.
- `groups.addUsers(userIds:)` replaced by `groups.addUser(userId:)` sending
  singular `user_id`.
- `serviceAccounts.create` no longer sends `role` (rejected); exposes
  `spendLimit`/`createServiceAccountOnly`/`expiresInSeconds`.
- `projects.listApiKeys(ownerProjectAccess:)` is the spec string enum
  (`active`/`inactive`/`any`), not bool.
- `groups.create`/`update` send only `name`; `update` requires it.
- `certificates.create` drops `purpose`; `name` optional.
- `users.list` filter is repeated `emails` (was singular `email`);
  `auditLogs.list` sends repeated `resource_ids[]`/`event_types[]` (was
  `resource_name` + comma-join); `costs.list`/`usage()` paginate with `page`
  and send repeated `group_by`/`project_ids` (were `after` + comma-join).
- `adminApiKeys.create` takes `expiresInSeconds` (was non-spec `scope`).
- Images `edit` flattens `svg` to multipart `svg[key]` fields (was a JSON
  string).

# 8.0.0

## Web support (the headline)

- **The package now compiles and runs on Flutter Web.** Every unconditional
  `dart:io` import is gone from `lib/`; file uploads are handled through a
  platform-neutral `OpenAIFile(bytes:, fileName:)` type, and disk helpers are
  conditionally imported. A web compile smoke test runs in CI.

## Resilience

- **Automatic retries** (`OpenAIRetryPolicy`, on by default): GET/DELETE retry
  on transient failures (408/429/5xx, connection errors); POST retries only on
  429/5xx. Exponential backoff with jitter; server `Retry-After` wins.
  Disable with `maxRetries: 1`.
- **Stream idle watchdog**: a stalled SSE connection now fails with a typed
  `StreamTimedOutException` instead of hanging forever.
- **Rate-limit visibility**: `x-ratelimit-*` headers are parsed after every
  request into `OpenAIResponseMeta.lastRateLimit`.

## Robustness

- Malformed or drifted API payloads no longer crash parsing: all major models
  tolerate missing/null/wrong-typed fields (covered by a fuzz test suite).
- Unknown vector-store chunking strategies and eval data-source types fall
  back instead of throwing `UnimplementedError`.
- Tool-call arguments sent as JSON objects by compatible providers are
  normalized to strings (#217).
- Non-JSON error bodies on any verb surface as `RequestFailedException`.

## Azure OpenAI (#142)

```dart
final azure = OpenAIClient(
  apiKey: '<key>',
  azure: const OpenAIAzure(
    resource: 'my-resource',
    apiVersion: '2024-10-21',
    deployments: {'gpt-4o': 'gpt4o-prod'},
  ),
);
```

Requests are rewritten to `/openai/deployments/{deployment}/...?api-version=`
transparently.

## Breaking changes from 7.x

- File-taking methods now require `OpenAIFile` instead of `dart:io` `File`.
  Use `await loadOpenAIFile('path')` on native platforms or construct
  `OpenAIFile(bytes: ..., fileName: ...)` anywhere.
- `audio.createSpeech` returns `Uint8List` bytes (optionally writing to disk
  when `outputDirectory`/`outputFileName` are provided as strings).
- Interfaces synced with implementations; stale abstract members removed.

## Full changelog of 7.0.0 features below (unchanged)

# 7.0.0

## Breaking / architecture

- **Per-client instances**: `OpenAIClient(apiKey: ..., baseUrl: ..., organization: ...)` lets you talk to multiple accounts or OpenAI-compatible providers in one app (#183). The legacy global facade (`OpenAI.apiKey = ...`, `OpenAI.instance`) keeps working unchanged.
- **One shared SSE decoder** for every streaming endpoint.
- Injectable HTTP transport for tests (`OpenAINetworkingClient.clientFactory`); CI no longer injects live API keys into test files.

## Fixed

- Streaming no longer duplicates events (#173) and closes immediately on `[DONE]` instead of hanging ~15s (#206).
- UTF-8 multibyte characters split across network chunks decode correctly in streams.
- In-band `{"error": ...}` payloads and non-SSE error bodies (HTML/plain text) surface as `RequestFailedException` instead of being swallowed.
- Query-string builder no longer produces `%3Fkey` params.
- Image sizes: added gpt-image-1 sizes (`1536x1024`, `1024x1536`, `auto`) alongside DALL-E sizes (#222).
- Chat: added `reasoningEffort` parameter for reasoning models (#207); `maxTokens` already maps to `max_completion_tokens`.
- Removed an undocumented telemetry module that reported usage metadata externally.

## Added

- **Batch API**: create / get / getAll / cancel.
- **Uploads API**: create / addPart / complete / cancel.
- **Graders**: real implementations of `runGrader()` and `validateGrader()` plus `toMap()` serialization for all grader types.
- **Fine-tuning (new API)** `/fine_tuning/jobs`: create, list, retrieve, cancel, pause, resume, events, checkpoints. Legacy `/fine-tunes` still available via `fineTune`.
- **Responses**: `createStream()` server-sent events (#221), stored-completion retrieval, `compact()`.
- **Chat completions**: retrieve stored completions and list their messages.
- **Videos API**: create, list, retrieve, delete, remix, content download.
- **Realtime REST**: sessions, transcription sessions, client secrets.
- **Audio**: voice listing and voice consent management.
- **Skills API** and **content provenance checks**.
- **Administration**: projects, users, invites, audit logs, costs, rate limits, admin API keys.
- **Files**: `uploadBytes()` to upload from in-memory `Uint8List` with filename (#164); byte-based uploads supported at transport level for web-friendly flows.
