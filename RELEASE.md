# SchneeGlass Release Policy

> **現行配布方針（2026-10-21）:** Developer ID署名とApple notarizationは実施しない。旧Production Release Candidate / Publish Production Release経路は過去の仕様として残し、**現在の公開手順では実行しない**。ad-hoc候補は未公証の検証用artifactであり、GitHub Releaseへの自動公開はしない。将来のad-hoc公開手順には別の設計・実装・QAが必要。判断と制約は [ADR-0011](docs/adr/0011-adhoc-distribution-without-developer-id.md) に従う。

以下のDeveloper ID production要件は**旧経路の技術的な仕様書**として維持する。現在の開発・配布をこれらのcredentialの準備待ちにしない。

This document defines the SchneeGlass release baseline. Unsigned or ad-hoc test artifacts are never public production releases.

## Active v0.2 ad-hoc release path (ADR-0011)

**Current decision: NO-GO for a public v0.2.0 Release until the gates below are verified.** The latest public download is v0.1.1. Source metadata is v0.2.0 / build 3, but it is **not** a published v0.2.0 Release. Developer ID signing, Apple notarization, `production-release` credentials, and the historical signed publication workflows are **not required and must not be dispatched** for the ad-hoc path.

`Ad-Hoc Release Candidate` (`.github/workflows/adhoc-release-candidate.yml`) runs testing-only PR validation on the checked-out PR merge commit and supports manual dispatch from exact `main`. **Only a successful manual exact-main run retains a downloadable candidate artifact** (14 days); PR validation does not retain one. Neither event publishes a GitHub Release. The proposed `Publish Ad-Hoc Release` workflow is on **Draft PR #547, not yet merged into `main`**; do not attempt to dispatch it or substitute the historical `Publish Production Release` workflow.

### Required gates and evidence

| Gate | Owner / status boundary | Required evidence |
| --- | --- | --- |
| R02 / [#519](https://github.com/Lamy210/SchneeGlass/issues/519) | Repository administrator, not a CI workaround | From a clean exact-live-`main` checkout, `Scripts/setup-release-governance.sh Lamy210/SchneeGlass --verify-only` succeeds; canonical branch rules (including both strict GitHub Actions App 15368 checks, no bypass actors), `main.protected=true` and repository-wide Release immutability `enabled=true` are confirmed |
| R03 / [#547](https://github.com/Lamy210/SchneeGlass/pull/547) | Maintainer review, not automatic publication | Publisher is integrated with current `main` and relevant CI/fixture checks pass; the owner approves repository-scoped credential permissions and create-only/no-retry/no-delete/partial-failure reconciliation before merging |
| R04 / [#520](https://github.com/Lamy210/SchneeGlass/issues/520) | Human macOS QA / owner decision | After the final code merge, record exact `main` SHA, candidate run and artifact IDs, outer and inner ZIP digests, version/build, macOS 15/26 installation, Gatekeeper, real codesign/entitlements, File Safety/Recovery and v0.1.1 upgrade results |
| Publish / [#520](https://github.com/Lamy210/SchneeGlass/issues/520) | **Explicit owner-only dispatch**, never a CI approval | A personally authored, unedited, authenticated QA comment on #520 matches the **inner app ZIP** digest; authenticated current-run/main/history/tag/governance checks succeed; publishing uses an approved scoped credential; published Release, tag and all four asset IDs/digests are read back and immutable |

**Safe order:** Resolve and verify #519; review, update and safely merge #547; select and freeze exact `main` after all approved code changes; require Canonical Xcode 26.6 and macOS 15 checks for that source; generate a **fresh manual** ad-hoc candidate; download and verify its exact artifact; perform and record real QA on supported systems; only then have the owner manually post the exact approval and, after revalidation, decide whether to dispatch the newly merged publisher. If `main` changes, regenerate the candidate and repeat source-bound verification and QA; an old passing candidate cannot be silently promoted.

**Read-only helpers** (not publishing authorization): [repository governance](docs/REPOSITORY_GOVERNANCE.md), [candidate provenance](docs/ADHOC_RUN_PROVENANCE.md), [authenticated QA approval](docs/ADHOC_AUTHENTICATED_OWNER_QA.md), [publication preflight](docs/ADHOC_PUBLICATION_PREFLIGHT.md), [Manual QA](docs/MANUAL_QA.md), and [public asset preparation](docs/ADHOC_PUBLIC_ASSET_PREPARATION.md). All sample IDs and digests in these documents are synthetic and **must not** be used for a real approval.

**Failure boundary:** GitHub API writes are not transactional. A created tag/draft, partial upload, lost response or published-but-unverified Release is **not success**. Stop, retain the tag/release/asset identities and audit evidence, perform owner-controlled manual reconciliation, and never blindly retry, delete, overwrite or adopt previously created resources. No global Gatekeeper bypass or removal of quarantine is part of QA.

## Historical Developer ID publication status (inactive)

The following old signed/notarized status report is preserved for audit; it is **not** the current v0.2 release checklist. The shared versioning, ad-hoc candidate, integrity and non-destructive rollback rules elsewhere in this document remain applicable. Sections specifically describing Developer ID production candidate / publication workflows are historical and must not be dispatched.

The production release automation is **code complete**; `v0.2.0 / build 3` is the current production candidate line.

SchneeGlass currently has CI and workflows for:

- unsigned Release Candidate validation
- Developer ID signing in a temporary keychain
- post-sign signature / entitlement / Hardened Runtime verification
- Apple notarization with `notarytool`
- notarization ticket stapling and validation
- Gatekeeper assessment
- signed bundle metadata evidence derived from the final ZIP
- strict `RELEASE_EVIDENCE.txt` schema v1 validation
- exact Production Release Candidate workflow identity validation
- final SHA-256 integrity manifest
- signed/notarized candidate artifact and release evidence
- public build-number monotonicity validation
- source-bound Bootstrap CI governance validation before production publication
- Manual QA-gated promotion to an immutable GitHub Release

The remaining production gates are operational validation: configure the protected release environment and credentials, configure repository release governance, produce a real Developer ID signed/notarized `v0.2.0 / build 3` candidate from current `main`, complete Manual QA, and publish the first Developer ID signed/notarized immutable production Release. These are tracked in Issue #33.

An unsigned CI artifact is for verification only. Do not publish it as a trusted end-user release.

## Versioning

SchneeGlass releases use a strict release version format:

```text
MARKETING_VERSION       = X.Y.Z
CURRENT_PROJECT_VERSION = positive integer
Git tag                 = vX.Y.Z
```

Rules:

1. Debug and Release configurations must use the same `MARKETING_VERSION`.
2. Debug and Release configurations must use the same `CURRENT_PROJECT_VERSION`.
3. A release tag must exactly match `MARKETING_VERSION` after removing the leading `v`.
4. `CURRENT_PROJECT_VERSION` must increase for every newly distributed public build, including later marketing versions.
5. Do not move or reuse a published release tag. A bad release gets a new version/build.

`Scripts/verify-release-metadata.sh` enforces rules 1–3 and validates the bundle identifier.

Rule 4 is enforced automatically during production publication by `Scripts/verify-release-build-history.sh`. The workflow downloads `RELEASE_EVIDENCE.txt` from all existing non-draft Releases, treats prereleases as distribution history, computes the maximum published `bundle_build`, and requires:

```text
first public Release:
  history count == 0 → PASS

subsequent public Release:
  candidate bundle_build > max(published bundle_build)
```

Missing, malformed, or unsupported historical evidence fails closed before Draft Release creation.

### Legacy public release history

Public v0.1.0 and v0.1.1 were published before `RELEASE_EVIDENCE.txt` became the production evidence contract. They remain distribution history and must still participate in the monotonic build-number gate.

Their legacy metadata is pinned in:

`docs/release-history/legacy-public-releases.tsv`

Each accepted legacy row binds the exact:

- release tag
- release target commit SHA
- marketing version
- build number
- distribution type
- SHA-256 digest of the published `BUILD_INFO.txt`

`Scripts/materialize-public-release-build-history.sh` always prefers normal `RELEASE_EVIDENCE.txt`. Only when that asset is unavailable may it fall back to `BUILD_INFO.txt`, and only if `Scripts/verify-legacy-release-build-info.sh` proves that the tag, live release target, file digest, version, build, source commit, distribution type, and unsigned/notarized flags match the pinned legacy record. Unknown legacy Releases or any mismatch fail closed.

The materializer then emits only the minimal schema/build entry needed by the existing monotonic history validator. This compatibility path does not upgrade a legacy unsigned/ad-hoc Release into production evidence and does not weaken the evidence requirements for newer Releases.

## Unsigned release candidate validation

`.github/workflows/release-candidate.yml` runs on:

- release-related Pull Requests
- manual `workflow_dispatch`
- tags matching `v*.*.*`

The workflow:

1. verifies Xcode 26.6
2. validates project version/build metadata
3. verifies a supplied/tag version matches the Xcode project
4. runs Swift Package tests
5. builds the Release app without code signing
6. verifies the app bundle/version/Sandbox baseline
7. packages the app as `SchneeGlass-X.Y.Z-unsigned.zip`
8. creates `SHA256SUMS`
9. verifies the checksum before artifact upload

The workflow has read-only repository permissions and does not create a GitHub Release.

For pull requests, Release Candidate Validation uses PR-scoped concurrency and cancels superseded runs when a newer commit is pushed to the same PR. Tag-triggered and manual validations use a per-run concurrency key, so separate release validations remain independent.

## Ad-hoc release candidate

`.github/workflows/adhoc-release-candidate.yml` produces an **Actions artifact for testing only**. It never creates or modifies a GitHub Release.

The workflow runs on release-related Pull Requests and manual `workflow_dispatch`.

Source rules:

- Pull Requests build and verify the exact checked-out PR merge commit, but do **not** retain a downloadable candidate artifact.
- Manual candidates must run from exact `main`.
- The checked-out `HEAD` must exactly match `GITHUB_SHA`; source ambiguity fails closed.

The workflow:

1. proves the event / ref / checkout SHA source contract
2. resolves the current project `X.Y.Z` version and validates release metadata
3. runs Swift Package tests
4. builds the Release app with normal code signing disabled
5. applies an ad-hoc signature with Hardened Runtime and the checked-in Sandbox entitlements
6. verifies:
   - `Signature=adhoc`
   - no certificate authority is present
   - Hardened Runtime is enabled
   - App Sandbox remains enabled
   - user-selected read/write entitlement remains enabled
   - unexpected network-client entitlement is absent
   - `get-task-allow=true` is absent
7. packages `SchneeGlass-X.Y.Z-adhoc-candidate.zip`
8. creates and self-verifies `SHA256SUMS`
9. records non-production `BUILD_INFO.txt`
10. on manual `main` dispatch only, uploads the candidate as a short-lived Actions artifact

The ad-hoc candidate is useful for Manual QA under the active ADR-0011 distribution policy. It is **not** evidence for the historical Developer ID publication path:

- it is not Developer ID signed
- it is not Apple notarized
- Gatekeeper may block first launch
- it must not be passed to the immutable production publication workflow
- its `BUILD_INFO.txt` does not satisfy the production `RELEASE_EVIDENCE.txt` contract

The active ad-hoc public release path requires the R02/R03/R04/Publish gates at the top of this document, including a fresh manual exact-main ad-hoc candidate, human QA and explicit owner dispatch after #547 is integrated. The following historical Developer ID production path and Issue #33 credential requirements are inactive; do not dispatch those workflows for the current ad-hoc release.


## Historical Developer ID production candidate workflow (inactive)

`.github/workflows/production-release.yml` is the Developer ID / notarization control plane.

The actual signing job only runs when all of the following are true:

- event is manual `workflow_dispatch`
- explicit sign/notarize confirmation is true
- ref is `main`
- credential-free preflight passed
- protected `production-release` environment permits the job

PR validation runs only credential-free checks. It verifies shell syntax, production preflight, fail-closed behavior without credentials, strict evidence-schema fixtures, and unknown-key rejection. PR validation must never produce a signed production artifact.

Production flow:

```text
main source
  ↓
release metadata / credential preflight
  ↓
temporary keychain
  ↓
Developer ID Application identity validation
  ↓
Release archive + Developer ID signing
  ↓
codesign / authority / Team ID / Hardened Runtime / timestamp
  ↓
signed entitlement verification
  ↓
notarytool submit --wait
  ↓
status == Accepted
  ↓
stapler staple + validate
  ↓
Gatekeeper assessment
  ↓
final signed ZIP
  ↓
SHA-256 manifest
  ↓
initialize RELEASE_EVIDENCE.txt schema v1
  ↓
read final signed ZIP Info.plist
  ↓
record bundle identifier / version / build
  ↓
record exact source commit SHA
  ↓
strict complete evidence validation
  ↓
Actions artifact for Manual QA
```

The signed ZIP itself is the authority for:

```text
bundle_identifier=io.github.lamy210.schneeglass
bundle_version=X.Y.Z
bundle_build=<positive integer>
```

Before those bundle metadata keys are appended, the recorder must positively prove each key is absent from the existing evidence. A grep/probe failure is not equivalent to absence and must fail closed before mutating `RELEASE_EVIDENCE.txt`.

### RELEASE_EVIDENCE schema v1

`RELEASE_EVIDENCE.txt` is a strict contract, not a free-form log.

Schema initialization is also fail-closed: an existing `schema_version` is rejected, confirmed absence is required before prepending `schema_version=1`, and a probe failure must leave the evidence unchanged.

Required keys, each exactly once:

```text
schema_version
version
notarization_id
notarization_status
codesign
stapler
gatekeeper
bundle_identifier
bundle_version
bundle_build
commit_sha
```

Required-key occurrence enumeration is fail-closed. A legitimate grep no-match is normalized to zero and rejected by the exactly-once rule; an enumeration error or malformed/non-numeric count is not treated as a trustworthy key count.

Validation rules include:

- `schema_version=1`
- no unknown keys
- no blank or malformed lines
- requested version must match
- notarization ID must have UUID shape
- `notarization_status=Accepted`
- `codesign=verified`
- `stapler=validated`
- `gatekeeper=accepted`
- `bundle_identifier=io.github.lamy210.schneeglass`
- `bundle_version` must equal requested version
- `bundle_build` must be a positive integer
- `commit_sha` must equal the exact candidate workflow head SHA

The candidate is **not** automatically published.

App Sandbox remains enabled even though direct Developer ID distribution does not require it. Hardened Runtime remains mandatory for the notarized production path.

See [`docs/adr/0006-developer-id-direct-distribution.md`](docs/adr/0006-developer-id-direct-distribution.md).

## Historical Developer ID production publication workflow (inactive)

`.github/workflows/publish-release.yml` promotes a successful signed/notarized candidate only after Manual QA.

The publication job is restricted to:

- manual `workflow_dispatch`
- `main`
- explicit Manual QA confirmation
- explicit repository release-immutability confirmation
- explicit release-governance confirmation
- explicit publish confirmation
- protected `production-release` environment

`confirm_release_governance=true` remains a human attestation that release-source governance was reviewed. The workflow additionally performs read-only automatic checks that `main` is protected and that both Bootstrap CI jobs are configured as required status checks from the GitHub Actions App. This does not replace human review of repository settings that are not available through the workflow's non-Administration token, such as the pre-publication release-immutability setting and broader direct-push/bypass policy.

### Required Bootstrap CI governance

Immediately before publication, the workflow reads the current `main` branch summary and active branch rules. It combines classic branch-protection `checks[]` with active ruleset `required_status_checks` and requires these exact contexts:

```text
Canonical / Xcode 26.6 / App Build / Safety Guards
Compatibility / macOS 15 / App Build
```

Both contexts must be explicitly source-bound to the GitHub Actions App (`app_id` / `integration_id` `15368`). Legacy classic `contexts` without an explicit app binding, a ruleset check with no `integration_id`, or a same-named check bound to another App does not satisfy production release governance.

This is deliberately stricter than name-only matching: an unrelated integration must not be able to satisfy the production release gate merely by publishing a check with the expected name.

### Candidate workflow identity

Publication does not trust the display name alone. The selected Actions run must satisfy all of the following:

```text
name        = Production Release Candidate
path        = .github/workflows/production-release.yml
event       = workflow_dispatch
status      = completed
conclusion  = success
branch      = main
head_sha    = 40-character lowercase commit SHA
run_attempt = 1
```

This prevents a lookalike workflow with the same display name from being promoted. The workflow-run metadata is read from one JSON snapshot before artifact download, including `run_attempt`. Only the first attempt is publishable. The run is fetched and validated again immediately after artifact download; if the run was re-run or became ambiguous during that boundary, publication fails before any GitHub Release mutation.

Do not use GitHub Actions **Re-run jobs** for a Manual-QA-bound production candidate. Start a fresh `workflow_dispatch` instead so the new candidate has its own run ID and first attempt.

### Publication revalidation

Before creating a Release it revalidates:

- current `main` reports `protected=true`
- both exact Bootstrap CI job contexts are required and explicitly bound to the GitHub Actions App
- exact candidate workflow identity above
- strict schema v1 `RELEASE_EVIDENCE.txt`
- requested version
- signed bundle identifier
- signed bundle version
- positive signed bundle build
- notarization / codesign / stapler / Gatekeeper state
- evidence commit SHA equals candidate workflow head SHA
- `SHA256SUMS` contains exactly one entry with a 64-hex digest, exactly two separator spaces, and the exact literal candidate archive filename
- SHA-256 self-check passes for that exact candidate archive
- all existing public Release build evidence is readable and valid; schema/build key enumeration failures or malformed counts fail closed
- candidate `bundle_build` is greater than the maximum public Release build when history exists
- candidate commit exists and exactly matches the freshly fetched current `main` commit before Draft creation
- target tag absence is positively established (`git ls-remote --exit-code` status 2); an unavailable/failed tag probe fails closed
- target GitHub Release absence is positively established by a fail-closed paginated API enumeration; an unavailable Release probe fails closed

Publication captures the run-created Draft identity after Draft creation succeeds:

1. create an asset-free Draft Release through the Releases API, targeting the exact candidate SHA, and capture its run-owned `databaseId` from that same create response (never from a follow-up tag lookup)
2. verify `targetCommitish` equals that candidate SHA
3. upload ZIP / `SHA256SUMS` / `RELEASE_EVIDENCE.txt` as raw binary bodies to the captured run-owned Release `databaseId`; never resolve the upload target by tag
4. require the Draft asset set to contain exactly those three assets, with no missing, extra, or duplicate names
5. compute local SHA-256 digests for all three validated candidate files and retain them as the byte-level publication authority
6. re-fetch `origin/main` and require the candidate SHA to still equal the exact current `main` commit
7. fetch one run-owned Release snapshot by captured `databaseId` immediately before publication and, from that single snapshot, require matching ID, Draft=true, prerelease=false, exact candidate target, the exact three-asset set, and exact `assets[].digest == sha256:<local hex>` mapping for every asset; separately re-certify repository immutability/governance, public build history, and tag provenance
8. publish that exact Draft by the captured `databaseId` (not by tag), forcing `draft=false`, `prerelease=false`, and `make_latest=true`
9. fetch one run-owned Release snapshot by captured `databaseId` after publication and, from that single snapshot, require matching ID, Draft=false, immutable=true, exact candidate target, the exact three-asset set, and the same exact SHA-256 digest mapping
10. resolve the final remote release tag and require it to point to the exact candidate SHA
11. re-read the tag-associated public Release `databaseId` and require exact equality with the run-created Draft Release ID

If publication reports `isImmutable=false`, the workflow fails without deleting or editing the remote Release or tag. It emits manual-reconciliation guidance containing the target tag and captured Release ID so an operator can inspect the exact public state before taking any corrective action. Automatic deletion is intentionally prohibited because the mutable-state proof and a later destructive delete cannot be made atomic; the same tag/Release may change between those operations. Pre-existing tag/Release names are still rejected before creation.

Before this run's own publication command succeeds, EXIT cleanup is intentionally non-destructive. It removes only local temporary release data; it may perform read-only diagnostics, but it never deletes or edits a remote GitHub Release or tag. Any failure after this run creates a Draft emits manual-reconciliation guidance containing the target tag and the captured Release ID (or explicitly reports that the ID was unavailable if identity capture itself failed). The operator must inspect and reconcile that remote state before retrying. This avoids relying on a non-atomic gap between "still a mutable Draft" proof and an unconditional Release DELETE.

If final public asset or provenance verification is unavailable or inconsistent after publication, the workflow fails without destructive cleanup and requires manual reconciliation because the public state may already be immutable.

The public Release must contain exactly these three assets and no others:

```text
SchneeGlass-X.Y.Z.zip
SHA256SUMS
RELEASE_EVIDENCE.txt
```

## Integrity

Each release-candidate and production artifact must be distributed with the generated SHA-256 manifest:

```text
SHA256SUMS
```

Verification:

```bash
shasum -a 256 -c SHA256SUMS
```

Production release manifests are a strict one-archive contract. `SHA256SUMS` must contain exactly one entry, and that entry must name the exact literal `SchneeGlass-X.Y.Z.zip` candidate. Filename matching is not regex-based; a lookalike filename must not satisfy archive membership. The checksum self-check runs only after this exact manifest contract passes.

A checksum proves artifact integrity relative to the manifest; it does **not** replace Apple code signing or notarization.

## Historical Developer ID production release gates (inactive)

A production macOS release must not be published until all of the following are green:

- canonical CI and compatibility CI
- current `main` branch protection is enabled
- Canonical and Compatibility Bootstrap CI jobs are required and source-bound to the GitHub Actions App
- release metadata validation
- AddressSanitizer baseline
- scheduled/manual diagnostics appropriate for the release window
- Developer ID Application signing using credentials stored outside the repository
- Hardened Runtime preserved
- App Sandbox entitlements verified after signing
- optional release entitlements are fail-closed: `network.client` must be positively absent, `get-task-allow=true` is rejected, and ambiguous PlistBuddy probe results are not treated as absence
- required plist values are accepted only after PlistBuddy completes successfully; partial expected output followed by probe failure is rejected
- `codesign --verify --deep --strict` PASS
- signed ZIP bundle metadata matches requested version/build/bundle identity
- `RELEASE_EVIDENCE.txt` schema v1 validation PASS
- candidate workflow exact-name/path/event/branch/success identity validation PASS
- Apple notarization status = `Accepted`
- notarization ticket stapled to the distributed app
- `xcrun stapler validate` PASS
- Gatekeeper assessment PASS
- final SHA-256 artifact manifest
- final install/launch Manual QA on the supported macOS baseline
- repository release immutability enabled
- release governance explicitly reviewed
- public build-number monotonicity validation PASS
- publication workflow revalidation PASS, including the final post-Draft current-`main` freshness check
- final GitHub Release reports `isImmutable=true`
- final immutable GitHub Release has exactly the expected three assets
- final public Release target and remote tag both resolve to the exact candidate source commit

Private keys, certificates, passwords, API keys, and notarization credentials must never be committed to this public repository.

## Historical Developer ID credential boundary (inactive)

Signing/notarization credentials come from the protected `production-release` environment. Within the signing job, the Developer ID PKCS#12 material/password and App Store Connect private key are injected only into the single build/sign/notarize step that consumes them; Checkout, Toolchain, evidence, and artifact-upload steps do not receive those credentials through workflow `env`.

`Scripts/verify-production-release-secret-scope.sh` locks that step-level boundary in credential-free PR validation.

The production script copies the three workflow-provided signing secrets into explicitly non-exported private shell variables at entry, unsets the original exported names before the first external subprocess, and re-exposes them only to the credential-input validator through command-scoped environment assignments. It then clears encoded private copies after decode, clears the private PKCS#12 password immediately after certificate/private-key import, and removes temporary credential files/keychain material during job teardown. EXIT cleanup clears both original names and any still-live private copies before invoking cleanup subprocesses.

Repository files may document secret/variable names and required formats, but must never contain actual credential values or encoded certificate/key material.

See [`docs/RELEASE_CREDENTIALS.md`](docs/RELEASE_CREDENTIALS.md).

## Repository governance boundary

The release workflow now automatically verifies the subset of repository governance available through read-only Metadata APIs:

- current `main` reports `protected=true`
- the Canonical Bootstrap CI job is required
- the macOS 15 Compatibility Bootstrap CI job is required
- both required checks are explicitly bound to the GitHub Actions App

Before first publication, Issue #33 still requires human configuration/review of:

- release immutability enabled
- `main` protection/ruleset configured so the automated required-check gate passes
- unvalidated direct pushes and bypasses to the release source sufficiently restricted
- production environment approval/deployment protection where available

The publication workflow requires `confirm_release_governance=true` after this review. The workflow intentionally fails closed if it cannot read the branch/rules metadata or if either source-bound Bootstrap check is absent. Settings that require repository Administration visibility remain human-attested and are independently checked where possible after publication (for example, the final Release must report `isImmutable=true`).

## Bad release / rollback policy

SchneeGlass does not mutate or replace an existing release artifact in place.

If a release is bad:

1. stop promoting that version
2. document the known issue
3. fix on `main`
4. increment the version/build as appropriate
5. run the complete release pipeline again
6. publish a new immutable release/tag

User-owned files remain the source of truth. Release rollback must never require automatic destructive migration of connected folders.

## Historical Developer ID release checklist (inactive)

**Do not execute this checklist for v0.2 ad-hoc distribution.** The following Issue #33 and `production-release` steps describe the retired signed/notarized path, not current release blockers; see the active #519 / #547 / #520 gates above.

The remaining work for that **historical path** was operational, not missing release-pipeline code.

Before any credentialed candidate is started, an administrator can run the read-only combined readiness check:

```bash
bash Scripts/verify-production-release-readiness.sh \
  Lamy210/SchneeGlass
```

That command verifies the exact-live-main governance attestation and the `production-release` Environment credential-name contract without creating or updating repository governance, Environment settings, secrets, or variables.

Remaining production steps:

1. configure and verify the canonical `main` ruleset / required Bootstrap checks
2. enable and verify repository release immutability
3. configure the protected `production-release` Environment and required credential names
4. run the read-only combined production-readiness verifier successfully from exact current `main`
5. generate a fresh Developer ID signed + Apple-notarized `0.2.0 / build 3` candidate from that exact current `main`
6. verify schema v1 signed ZIP evidence, including actual `bundle_build=3` and exact source commit
7. complete [`docs/MANUAL_QA.md`](docs/MANUAL_QA.md) against that exact candidate
8. run `Publish Production Release` with all confirmations, including release governance
9. verify candidate provenance, legacy/current build-history monotonicity, exact asset digests, immutable Release state, and exact target/tag provenance
10. record the production run ID, tag, checksum, evidence, and Manual QA result

The existing public v0.1.0 / v0.1.1 Releases remain historical distribution evidence; they are not the pending production target.
