# Refreshing the signed package catalog

Eigenverft.Manifested.Package ships its Eigenverft definitions in
`src/prj/Eigenverft.Manifested.Package/Endpoint/Defaults/Eigenverft/`.
Refreshing these JSON files changes the versions available for explicit package
assignment. Version selection reads authored releases locally; it does not query
upstream services for a newer version during assignment.

## Prepare the authoring environment

Use PowerShell 7 for raw JSON Schema validation and Windows PowerShell 5.1 for
the repository's test runner. From the repository root, import the checkout:

```powershell
$moduleRoot = Join-Path $PWD 'src/prj/Eigenverft.Manifested.Package'
Import-Module (Join-Path $moduleRoot 'Eigenverft.Manifested.Package.psd1') -Force -DisableNameChecking
Get-PackageEndpoint
Get-PackageDefinitionAuthoringGuide -For 'NodeRuntime'
Get-PackageSigningProfile -PublisherId 'Eigenverft'
```

Read the complete packaged [authoring contract](../../../src/prj/Eigenverft.Manifested.Package/AgentSkills/PackageDefinitionAuthoring.md),
the relevant schema definitions, and each definition being updated. The guide's
runtime `Selection` must identify a writable, `Ready` endpoint with
`authoringTarget: true`. A disabled corporate endpoint does not prevent authoring
when `moduleDefaults` is ready. The local signing profile requires its existing
private certificate and password descriptor; never copy either into the repository
or establish new trust as part of a refresh.

## Establish versions and artifact evidence

Research every declared architecture and file before editing. These are the
official discovery surfaces used by the shipped catalog:

| Packages | Version and artifact evidence |
| --- | --- |
| GitHub CLI, Git for Windows, HarfBuzz, ImageMagick, Notepad++, PowerShell, 7-Zip, llama.cpp | The vendor repository's GitHub releases and exact asset names, with asset SHA-256 digests or published checksums. |
| Node.js | [Release index](https://nodejs.org/dist/index.json) and each version's `SHASUMS256.txt`; maintain the existing major lines independently. |
| .NET SDK 10 | [Release metadata](https://builds.dotnet.microsoft.com/dotnet/release-metadata/10.0/releases.json), including the SDK version, runtime release tag, Windows ZIP URLs, and SHA-512 hashes. |
| Visual Studio Code | `https://update.code.visualstudio.com/api/update/{platform}/stable/latest`, using `productVersion` and `sha256hash` for each archive or installer platform. |
| Cursor Agent CLI | Read [the Windows installer script](https://cursor.com/install?win32=true) as text for its version and lab CDN paths. Download and hash the architecture-specific ZIPs without running the script. |
| Python | Official `python` and `pythonarm64` NuGet version indexes and downloaded nupkgs. Select stable versions available for both architectures. |
| Codex and OpenCode | npm registry `latest` metadata, engine requirements, platform dependencies, and tarball integrity values. These definitions use dynamic npm materialization rather than static `artifactFiles`. |
| PowerShell bootstrap modules | PowerShell Gallery package metadata and version-pinned nupkgs. |
| GGUF models | The existing Hugging Face repository's exact file and LFS SHA-256. A metadata-only commit does not require a new release when the payload hash is unchanged. |

Exclude preview versions from the existing stable software lanes. llama.cpp is an
exception in the shipped catalog: its authored numeric versions follow the
upstream `b` build series, whose GitHub releases can be marked prerelease.
Do not change that lane's meaning during a routine refresh.

Download installers only to verify their hashes, signatures, or metadata. Preserve
installer kind, arguments, scope, elevation, readiness, and removal behavior unless
verified upstream changes require a corresponding definition change. Do not execute
installers or `Invoke-Package` during authoring.

## Preserve release identities

Add new release rows and retain existing rows, hashes, and source pins. Increment
`definitionRevision` once per changed definition. A payload-changing rebuild needs
a new selectable `version`; use `reportedVersion` when command output differs.
For example, Git's `2.56.0.4` artifact reports `2.56.0.windows.4`. Preserve exact
filename overrides for historical first builds whose filenames omit the rebuild
component. Keep dependency ranges tied to actual requirements, rather than raising
them simply because a newer runtime is available.

Unsigned drafts still need all three signature descriptor fields:

```json
{
  "kind": "unsigned",
  "format": "embedded-json-rsa-sha256-v1",
  "signedContent": "canonicalDefinitionExcludingSignatureValue"
}
```

The offline `EigenverftManifestedPackage` seed must reference an already published
Gallery module. Its latest release derives both adjacent bootstrap files from
that pinned nupkg using release-level `archiveEntry` candidates referencing
`sourceArtifactFileId: "package"`. Each extracted file has its own hash, as do the
module, PackageManagement, and PowerShellGet nupkgs. Hash the actual archive-entry
bytes: Gallery packaging can use CRLF even when the checkout uses LF. A future
module build must not pin itself, because embedding its own nupkg hash would be
circular. Keep older release sources intact.

## Validate, sign, and verify

In PowerShell 7, validate against the checkout schema and then the runtime catalog:

```powershell
$catalog = Join-Path $moduleRoot 'Endpoint/Defaults'
$schema = Get-Content -Raw -LiteralPath (Join-Path $moduleRoot 'Schema/PackageDefinition/eigenverft-module-package-definition-2.0.schema.json')
Get-ChildItem -LiteralPath $catalog -Filter *.json -Recurse | ForEach-Object {
    Test-Json -Json (Get-Content -Raw -LiteralPath $_.FullName) -Schema $schema -ErrorAction Stop
}
Test-PackageDefinitionCatalog -Path $catalog -ErrorOnFailure
```

Unsigned warnings are expected only for deliberately unsigned drafts. Resolve any
other warning or error before signing. With the uniquely established Eigenverft
profile, re-sign each changed file and verify it:

```powershell
Resign-PackageDefinition -Path '<changed-definition.json>' -Cert 'Eigenverft' -KeepSchemaVersion
Verify-PackageDefinitionSignature -Path '<changed-definition.json>' -RequireTrusted -ErrorOnFailure
Test-PackageDefinitionCatalog -Path $catalog -RequireTrusted -ErrorOnFailure
```

Repeat raw schema validation after signing. Update existing latest/previous-selection
assertions while preserving explicit historical pin coverage, then run the full suite:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'src/prj/Eigenverft.Manifested.Package.Test/Invoke-ModuleTests.ps1' -Mode Quiet
```

Retain research and download scratch files under ignored `artifacts/` paths.
Before committing, verify that old releases are unchanged, every new artifact has
independent evidence, and only intended catalog, test, and documentation changes
are included. These checks establish definition validity and trust; they do not
constitute an installation smoke test of the vendor software.
