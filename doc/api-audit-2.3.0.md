# API surface audit — OpenAPI 2.3.0 (2026-12-21)

Source of truth: official OpenAPI spec (`info.version` 2.3.0, 437 operations,
272 paths). Plugin audited per-resource: path, method, request shape, response
model.

## Wave 1 — done (shipped in 9.0.0)

### P0 bug fixes (requests the real API would reject)
- `responses.compact`: sent `{response_id}`; spec requires `model`. Rewritten:
  `compact({required model, input?, previousResponseId?, instructions?, ...})`
  returns raw `Map<String, dynamic>`. **Breaking signature change.**
- `audio.createVoiceConsent`: uploaded field `audio`; spec requires
  `recording` + `name` + `language`. **Breaking signature change.**
- Spend alerts hit `/organization/spend_limit/alerts` (404). Spec path is
  `/organization/spend_alerts`. **Breaking**: `createAlert` now takes
  `thresholdAmount` (int cents), `currency`, `interval`, `recipients`.
- Responses status `in_progress` never matched enum `inProgress`; parsed as
  failed. Fixed parser normalization.
- `embedding.create`: assert rejected token arrays; fixed. Response parser
  crashed on `encoding_format: base64` (string embedding); fixed via
  `embeddingBase64`.

### P1 missing operations added
- Skills: `create` (single zip or `files[]` directory upload),
  `updateDefaultVersion`, `createVersion`, `deleteVersion`; model fields
  `description`/`defaultVersion`/`latestVersion`; `+OpenAISkillVersionModel`.
- Audio: `createVoiceFromPrompt`, `createVoiceFromConsent`, `deleteVoice`,
  `updateVoiceConsent`.
- Fine-tuning checkpoint permissions: list/create/delete.
- Chat stored completions: `list`, `update`, `delete` (retrieve/listMessages
  already existed).
- Spend alerts: `retrieveAlert`, `updateAlert` added alongside path fix.

Decision kept for compat: `audio.listVoices` (GET /audio/voices) does not exist
in the spec (only POST/DELETE). Kept through 9.0.0 for backward compatibility;
remove in the next major bump.

## Wave 2 — done (shipped in 9.0.0)

Implemented + tested (`test/api_audit_wave2_test.dart`, 20 tests):

- Chat `create`/`createStream`: all missing typed params (`metadata`,
  `safety_identifier`, `prompt_cache_key`/`retention`/`options`,
  `service_tier`, `modalities`, `verbosity`, `store`, `moderation`,
  `parallel_tool_calls`, `prediction`, `function_call`, `functions`,
  `web_search_options`, `audio`). Bug fix: `createStream` and
  `createRemoteFunctionStream` accepted `logprobs`/`topLogprobs` but never
  sent them; now sent. `developer` role added; message model parses/serializes
  `refusal`, `audio`, `function_call`.
- Responses `create`/`createStream`: `user`, `prompt_cache_retention`,
  `prompt_cache_options`, `background_options`, `access_programs`,
  `storage_routing`, `image`, `moderation`, `context_management`,
  `extraParams` escape hatch; `createStream` brought to parity with `create`.
  `compact` gained `tools`, `image`, `prompt_cache_options`. Response model
  parses `object`, `completed_at`, `user`, `prompt_cache_retention`.
- Images `create`/`edit`: `stream`, `safety_identifier`, `frame_count`,
  `frame_duration_ms`, `complexity`, `svg` (object; flattened to `svg[key]` multipart fields on edit — see second review),
  `moderation`, `encrypted_edit_state`, `markup`; `output_format` enum gained
  `gif`/`svg`. New `variationResponse()` returns the full `OpenAIImageModel`
  wrapper; `variation()` signature unchanged (delegates, returns `data`).
- Audio speech: `stream_format`, `customVoiceId` (sends voice as `{id}`);
  `marin`/`cedar` voices; `diarized_json` response format. Transcription:
  `languages`, `keywords`, `stream`, `known_speaker_names`,
  `known_speaker_references` (encoded as repeated multipart parts — see review
  fixes below).
- Path/method bug fixes found by re-audit: realtime `hangupCall` now
  `POST /v1/realtime/calls/{id}/hangup` (was DELETE on wrong path);
  evals `cancel` now appends `/cancel`; container file create no longer
  double-slashes the path; fine-tuning `create` now sends declared
  `integrations`. Tolerant-parse guards: stream choice `delta`, eval run
  `data_source` default to `{}` when absent.

Residual wave-2 gaps (not done): chat usage `prompt_tokens_details`/
`completion_tokens_details` typed fields; `max_tokens` sent only as
`max_completion_tokens` (spec alias accepted server-side); images edit
JSON/array variant; responses response-model `prompt_cache_options`/
`moderation` typed fields (request-side done).

## Wave 2 gaps (original findings, for reference)

### Chat create (`POST /chat/completions`)
Missing typed params: `metadata`, `safety_identifier`, `prompt_cache_key`,
`prompt_cache_retention`, `service_tier`, `modalities`, `verbosity`, `store`,
`moderation`, `parallel_tool_calls`, `prediction`, `function_call`,
`functions`, `max_tokens`. Developer role missing. Message models missing
`refusal`, `audio`, `function_call` fields. Usage model missing detail fields
(prompt/completion token details). Stream chunks missing fields.

### Responses create (`POST /responses`)
Missing: `user`, `background_options`, `access_programs`, `storage_routing`,
`image`, `prompt_cache_options`, `moderation`, `stream`, `stream_options`,
`context_management`; no `extraParams` escape hatch; `createStream` lacks many
of the same. Response model drops `object`, `completed_at`, `output_text`, etc.

### Images
Missing: `stream`, `frame_count`, `frame_duration_ms`, `complexity`,
`svg` output, `safety_identifier`; `output_format` enum missing `gif`/`svg`;
variations return `List` dropping the `ImagesResponse` wrapper; edit lacks
array/JSON image variant.

### Audio
Speech: `stream_format` missing; custom voice `{id}` not accepted
(marin/cedar voices missing). Transcription: `languages`, `keywords`,
`stream`, `known_speaker_names`/`known_speaker_references`, `diarized_json`
missing; `timestamp_granularities`/`include` sent as joined-comma multipart —
verify against spec (suspect).

## Waves 5–8 — organization admin, done (shipped in 9.0.0)

All 124 originally-missing org ops now implemented. Drift fixed:
- `OpenAIRateLimits.list` requires `projectId` -> project rate_limits path
  (was non-spec org path). `rateLimits.update` added.
- `OpenAIServiceAccounts.deleteApiKey` removed (no spec op) ->
  `createApiKey` POST. `retrieve`/`update` added.
- Spend: org `spend_limit` get/update (spec body)/delete + project parity;
  org+project spend alerts at spec paths with spec create/update bodies.

Added across waves 5–8 (organization.dart unless noted):
- Profile get/update; api key expiry policy, api key settings,
  service-tier settings, text watermarking (org + project variants).
- Users: modify/delete, role assignments CRUD. Invites: retrieve.
  Admin API keys: get. Roles: create/update/delete (typed). Groups:
  retrieve, retrieveUser, role assignment CRUD.
- Projects: modify, model-permission writes, hosted-tool-permission
  writes; project users/groups/api_keys CRUD (raw maps).
- Certificates: get/modify + project list/activate/deactivate.
- New classes: `externalKeys` (CRUD + validate), `externalStorage`
  (CRUD + validate), `health` (org+project alert rules CRUD + alert get),
  `workloadIdentityProviders` (provider CRUD + federation rules CRUD).

## Code-review fixes (wave 2 follow-up)

- Fine-tuning `integrations` typed `List<Map<String, dynamic>>`.
- Images/transcription `stream: true` throws `ArgumentError` (use the
  dedicated stream methods; edit streaming not implemented).
- `diarized_json` transcriptions route to typed
  `OpenAITranscriptionDiarizedModel`.
- Multipart array fields encoded as repeated parts (spec-correct), not
  comma-joined.
- Speech `streamFormat: 'sse'` throws (SSE speech streaming unimplemented);
  only `'audio'` accepted.
- Responses `moderation` typed `Map<String, dynamic>?`; createStream param
  parity with create.
- Chat message equality includes name/refusal/audio/functionCall.

## Wave 4 — new resources, done (shipped in 9.0.0)

Raw-Map pattern (like the provenance class): `decisions.create`,
`safety.getAlert`/`getCase`, `chatkit` (sessions create/cancel, threads
list/get/delete, thread items), `live` (sessions
create/accept/fork/hangup/refer/reject + content download), `vaults` +
credentials (CRUD, rotate), non-org `webhook_endpoints` (CRUD,
rotate_secret, test, event types), org `organization/webhook_endpoints`
(same). All follow the spec paths/operations exactly; ChatKit automatically
sends the `OpenAI-Beta: chatkit_beta=v1` header the API requires. Empty 200
bodies (live accept/hangup/refer/reject) decode to `{}` instead of crashing.
Still missing by design: `agents` (64 ops, beta), `assistants` + `threads` (23,
deprecated Assistants API — skip unless asked).

## Mock-verification note

All audit tests run against a mock transport (`clientFactory` +
`MockClient`). No live API calls were made; request shapes verified against
the spec text, not against the real service.

## Second code review — organization spec shapes, done

All 6 blocking + 6 minor findings fixed (tests: `test/api_audit_review2_test.dart`, 15 tests):

- Data retention: `retentionType`/`retention_type` body; `DataRetentionConfig{object,type}`.
- `groups.addUser` singular `user_id` (was `addUsers`/`user_ids`).
- `serviceAccounts.create`: no `role`; optional `spend_limit`/`create_service_account_only`/`expires_in_seconds`.
- `listApiKeys(ownerProjectAccess: String)` spec enum `active|inactive|any`.
- `groups.create/update`: name only; update requires name.
- `certificates.create`: no `purpose`; name optional.
- Repeated query params via new `BaseApiUrlBuilder.buildWithQueryAll`:
  `users.list(emails:)`, `auditLogs.list(resourceIds:, eventTypes:)`,
  `costs.list(page:, groupBy:)`, `usage(page:, projectIds:, groupBy:)`
  (were `email`/`resource_name`/`after` + comma-joins).
- `adminApiKeys.create(expiresInSeconds:)`.
- Images `edit`: multipart `svg[key]` flattening.

Verified: 253 mock-transport tests pass (21 files; `openai_test.dart` is
live-API-only and exits silently without `OPEN_AI_API_KEY`),
`dart analyze lib test` clean.
