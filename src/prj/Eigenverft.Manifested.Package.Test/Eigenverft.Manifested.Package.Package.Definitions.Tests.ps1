<#
    Eigenverft.Manifested.Package Package - shipped definitions
#>

. "$PSScriptRoot\\Eigenverft.Manifested.Package.Module.TestHelpers.ps1"

Invoke-TestPackageDescribe -Name 'Eigenverft.Manifested.Package Package - shipped definitions' -Body {

    It 'fails clearly when global config still uses retired ownershipTracking' {
        $globalConfigPath = Join-Path $TestDrive 'Global-old-ownership.json'
        $badGlobal = New-TestPackageGlobalDocument
        $badGlobal.package.ownershipTracking = @{
            indexFilePath = Join-Path $TestDrive 'ownership-index.json'
        }
        Write-TestJsonDocument -Path $globalConfigPath -Document $badGlobal

        $globalInfo = Read-PackageJsonDocument -Path $globalConfigPath
        { Assert-PackageConfigSchema -PackageConfigDocumentInfo $globalInfo } | Should -Throw '*ownershipTracking*'
    }

    It 'fails clearly when global config still uses retired artifactIndexFilePath' {
        $globalConfigPath = Join-Path $TestDrive 'Global-old-artifact.json'
        $badGlobal = New-TestPackageGlobalDocument
        $badGlobal.package.acquisitionEnvironment.tracking = @{}
        $badGlobal.package.acquisitionEnvironment.tracking.artifactIndexFilePath = Join-Path $TestDrive 'artifact-index.json'
        Write-TestJsonDocument -Path $globalConfigPath -Document $badGlobal

        $globalInfo = Read-PackageJsonDocument -Path $globalConfigPath
        { Assert-PackageConfigSchema -PackageConfigDocumentInfo $globalInfo } | Should -Throw '*artifactIndexFilePath*'
    }

    It 'fails clearly when global config still uses retired packageFileIndexFilePath' {
        $globalConfigPath = Join-Path $TestDrive 'Global-old-package-file-index.json'
        $badGlobal = New-TestPackageGlobalDocument
        $badGlobal.package.acquisitionEnvironment.tracking = @{
            packageFileIndexFilePath = Join-Path $TestDrive 'package-file-index.json'
        }
        Write-TestJsonDocument -Path $globalConfigPath -Document $badGlobal

        $globalInfo = Read-PackageJsonDocument -Path $globalConfigPath
        { Assert-PackageConfigSchema -PackageConfigDocumentInfo $globalInfo } | Should -Throw '*packageFileIndexFilePath*'
    }

    It 'fails clearly when global config still uses retired installWorkspaceDirectory' {
        $globalConfigPath = Join-Path $TestDrive 'Global-old-install-workspace.json'
        $badGlobal = New-TestPackageGlobalDocument
        $badGlobal.package.acquisitionEnvironment.stores.Remove('packageFileStagingDirectory')
        $badGlobal.package.acquisitionEnvironment.stores.installWorkspaceDirectory = Join-Path $TestDrive 'InstallWorkspace'
        Write-TestJsonDocument -Path $globalConfigPath -Document $badGlobal

        $globalInfo = Read-PackageJsonDocument -Path $globalConfigPath
        { Assert-PackageConfigSchema -PackageConfigDocumentInfo $globalInfo } | Should -Throw '*installWorkspaceDirectory*'
    }

    It 'fails clearly when global config still uses retired installPreparationDirectory' {
        $globalConfigPath = Join-Path $TestDrive 'Global-old-install-preparation.json'
        $badGlobal = New-TestPackageGlobalDocument
        $badGlobal.package.acquisitionEnvironment.stores.Remove('packageFileStagingDirectory')
        $badGlobal.package.acquisitionEnvironment.stores.Remove('packageInstallStageDirectory')
        $badGlobal.package.acquisitionEnvironment.stores.installPreparationDirectory = Join-Path $TestDrive 'InstallPreparation'
        Write-TestJsonDocument -Path $globalConfigPath -Document $badGlobal

        $globalInfo = Read-PackageJsonDocument -Path $globalConfigPath
        { Assert-PackageConfigSchema -PackageConfigDocumentInfo $globalInfo } | Should -Throw '*installPreparationDirectory*'
    }

    It 'fails clearly when global config still uses retired mirrorDownloadedArtifactsToDefaultPackageDepot' {
        $globalConfigPath = Join-Path $TestDrive 'Global-old-mirror-default.json'
        $badGlobal = New-TestPackageGlobalDocument
        $badGlobal.package.acquisitionEnvironment.defaults.mirrorDownloadedArtifactsToDefaultPackageDepot = $true
        Write-TestJsonDocument -Path $globalConfigPath -Document $badGlobal

        $globalInfo = Read-PackageJsonDocument -Path $globalConfigPath
        { Assert-PackageConfigSchema -PackageConfigDocumentInfo $globalInfo } | Should -Throw '*mirrorDownloadedArtifactsToDefaultPackageDepot*'
    }

    It 'rejects unsupported depot distribution modes' {
        $globalConfigPath = Join-Path $TestDrive 'Global-invalid-depot-distribution-mode.json'
        $badGlobal = New-TestPackageGlobalDocument
        $badGlobal.package.acquisitionEnvironment.defaults.depotDistributionMode = 'surpriseMe'
        Write-TestJsonDocument -Path $globalConfigPath -Document $badGlobal

        $globalInfo = Read-PackageJsonDocument -Path $globalConfigPath
        { Assert-PackageConfigSchema -PackageConfigDocumentInfo $globalInfo } | Should -Throw '*depotDistributionMode*'
    }

    It 'rejects filesystem depot inventory entries without explicit capability fields' {
        $depotInventoryPath = Join-Path $TestDrive 'DepotInventory-missing-capability.json'
        $badDepotInventory = New-TestDepotInventoryDocument
        $badDepotInventory.acquisitionEnvironment.environmentSources.defaultPackageDepot.Remove('readable')
        Write-TestJsonDocument -Path $depotInventoryPath -Document $badDepotInventory

        $depotInfo = Read-PackageJsonDocument -Path $depotInventoryPath
        { Assert-PackageDepotInventorySchema -DepotInventoryDocumentInfo $depotInfo } | Should -Throw '*readable*'
    }

    It 'rejects depot inventory mirror and ensure flags when a filesystem depot is not writable' {
        $depotInventoryPath = Join-Path $TestDrive 'DepotInventory-invalid-capabilities.json'
        $badDepotInventory = New-TestDepotInventoryDocument
        $badDepotInventory.acquisitionEnvironment.environmentSources.defaultPackageDepot.writable = $false
        $badDepotInventory.acquisitionEnvironment.environmentSources.defaultPackageDepot.mirrorTarget = $true
        $badDepotInventory.acquisitionEnvironment.environmentSources.defaultPackageDepot.ensureExists = $true
        Write-TestJsonDocument -Path $depotInventoryPath -Document $badDepotInventory

        $depotInfo = Read-PackageJsonDocument -Path $depotInventoryPath
        { Assert-PackageDepotInventorySchema -DepotInventoryDocumentInfo $depotInfo } | Should -Throw '*mirrorTarget=true*'

        $badDepotInventory.acquisitionEnvironment.environmentSources.defaultPackageDepot.mirrorTarget = $false
        Write-TestJsonDocument -Path $depotInventoryPath -Document $badDepotInventory
        $depotInfo = Read-PackageJsonDocument -Path $depotInventoryPath
        { Assert-PackageDepotInventorySchema -DepotInventoryDocumentInfo $depotInfo } | Should -Throw '*ensureExists=true*'
    }

    It 'loads the shipped LlamaCppRuntime definition and selects the fixed GitHub-backed release' {

        $config = Get-PackageConfig -DefinitionId 'LlamaCppRuntime'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'llamaCppGitHub' })

        $config.DefinitionId | Should -Be 'LlamaCppRuntime'
        @($config.Definition.dependency.requires.definitionId) | Should -Be @('VisualCppRedistributable')
        @($config.Definition.dependency.requires.publisherId) | Should -Be @($null)
        $sourceDefinition.Kind | Should -Be 'githubRelease'
        $sourceDefinition.GitHubOwner | Should -Be 'ggml-org'
        $sourceDefinition.GitHubRepository | Should -Be 'llama.cpp'
        $result.PackageId | Should -Be 'llama-cpp-win-cpu-x64-stable'
        $result.Package.version | Should -Be '13122'
        $result.Package.releaseTag | Should -Be 'b13122'
        $result.Package.artifactFiles[0].relativePath | Should -Be 'llama-b13122-bin-win-cpu-x64.zip'
        $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
        $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
        @($config.Definition.discovery.presence.files) | Should -Be @('llama-cli.exe', 'llama-server.exe', 'llama-quantize.exe', 'llama-bench.exe', 'llama-tokenize.exe')
        @($config.Definition.discovery.presence.commands.name) | Should -Be @('llama-cli', 'llama-server', 'llama-quantize', 'llama-bench', 'llama-tokenize')
        $versionPattern = $config.Definition.discovery.presence.commands[0].stateChecks[0].outputPattern
        [regex]::Match("version: 0.3.0-dev (build 10701, commit cc231cb0d)", $versionPattern).Groups['value'].Value | Should -Be '10701'
        [regex]::Match("version: 10330 (687e77892)", $versionPattern).Groups['value'].Value | Should -Be '10330'
    }

    It 'loads the shipped GitRuntime definition and selects the fixed GitHub-backed release' {

        $config = Get-PackageConfig -DefinitionId 'GitRuntime'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'gitForWindowsGitHub' })

        $expectedFileName = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'MinGit-2.56.1.2-arm64.zip'
        }
        else {
            'MinGit-2.56.1.2-64-bit.zip'
        }
        $expectedSha256 = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            '84ae1d8b39131a6ad363004a3681cc9fa7490ce8eb82bc4f956fa047a2701caf'
        }
        else {
            'e9a9cad9be796c049d2bf709aadb728d85615011675b8e0c67548bda66f30d28'
        }

        $config.DefinitionId | Should -Be 'GitRuntime'
        $sourceDefinition.Kind | Should -Be 'githubRelease'
        $sourceDefinition.GitHubOwner | Should -Be 'git-for-windows'
        $sourceDefinition.GitHubRepository | Should -Be 'git'
        $result.Package.version | Should -Be '2.56.1.2'
        $result.Package.reportedVersion | Should -Be '2.56.1.windows.2'
        $result.Package.releaseTag | Should -Be 'v2.56.1.windows.2'
        $result.Package.artifactFiles[0].relativePath | Should -Be $expectedFileName
        $result.Package.artifactFiles[0].contentHash.value | Should -Be $expectedSha256
        $result.Package.readiness.commandChecks[0].expectedValue | Should -Be '{reportedVersion}'
        $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
        $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
        $config.Definition.discovery.presence.commands[0].name | Should -Be 'git'
        $config.Definition.discovery.presence.commands[0].stateChecks[0].outputPattern | Should -Match '\\.windows\\.'
    }

    It 'loads the shipped GHCli definition and selects the fixed GitHub-backed release' {

        $config = Get-PackageConfig -DefinitionId 'GHCli'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'gitHubCliGitHub' })

        $expectedFileName = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'gh_2.106.1_windows_arm64.zip'
        }
        else {
            'gh_2.106.1_windows_amd64.zip'
        }
        $expectedSha256 = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'b52787c41fe94a0b38b33c703e24214fc74b05181f9f64d3c628e720e6867396'
        }
        else {
            '13a7ffb0aee8d0a172a6749916dd6d7b6b5013d4c3b08ef0533c6be769f61425'
        }

        $config.DefinitionId | Should -Be 'GHCli'
        $sourceDefinition.Kind | Should -Be 'githubRelease'
        $sourceDefinition.GitHubOwner | Should -Be 'cli'
        $sourceDefinition.GitHubRepository | Should -Be 'cli'
        $result.Package.version | Should -Be '2.106.1'
        $result.Package.releaseTag | Should -Be 'v2.106.1'
        $result.Package.artifactFiles[0].relativePath | Should -Be $expectedFileName
        $result.Package.artifactFiles[0].contentHash.value | Should -Be $expectedSha256
        $result.Package.assigned.install.kind | Should -Be 'expandArchive'
        $result.Package.assigned.install.expandedRoot | Should -Be 'auto'
        $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
        $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
        $config.Definition.discovery.presence.commands[0].name | Should -Be 'gh'
        $config.Definition.discovery.presence.commands[0].relativePath | Should -Be 'bin/gh.exe'
    }

    It 'loads the shipped NotepadPlusPlus definition and selects the fixed NSIS installer release' {

        $config = Get-PackageConfig -DefinitionId 'NotepadPlusPlus'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'notepadPlusPlusGitHubRelease' })

        $expectedFileName = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'npp.8.9.9.1.Installer.arm64.exe'
        }
        else {
            'npp.8.9.9.1.Installer.x64.exe'
        }
        $expectedSha256 = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'e5ac20348d83693a2816f4ed8e4a3118d5759f258af07c8cec525d1e0cc026e9'
        }
        else {
            'ce3267f5c4e7e42f847e00f4b20234da6150647203033cdde34a69593efc3152'
        }

        $config.DefinitionId | Should -Be 'NotepadPlusPlus'
        $sourceDefinition.Kind | Should -Be 'download'
        $sourceDefinition.BaseUri | Should -Be 'https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/'
        $result.Package.version | Should -Be '8.9.9.1'
        $result.Package.assigned.install.kind | Should -Be 'nsisInstaller'
        $result.Package.assigned.install.targetDirectoryArgument.prefix | Should -Be '/D='
        $result.Package.discovery.existingInstall.searchLocations[0].kind | Should -Be 'windowsUninstallRegistryKey'
        $result.Package.discovery.existingInstall.searchLocations[0].installDirectorySource | Should -Be 'displayIconDirectory'
        $result.Package.artifactFiles[0].relativePath | Should -Be $expectedFileName
        $result.Package.artifactFiles[0].contentHash.value | Should -Be $expectedSha256
    }

    It 'loads the shipped VSCodeUser definition with Inno Setup uninstall registry removal' {

        $config = Get-PackageConfig -DefinitionId 'VSCodeUser'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result

        $config.DefinitionId | Should -Be 'VSCodeUser'
        $config.SchemaVersion | Should -Be '2.0'
        @($result.Package.artifactFiles[0].acquisitionCandidates | ForEach-Object { $_.kind }) | Should -Be @('packageDepot', 'vendorDownload')
        $result.Package.assigned.install.kind | Should -Be 'innoSetupInstaller'
        $result.Package.removed.operation.kind | Should -Be 'innoSetupUninstaller'
        $result.Package.discovery.existingInstall.enabled | Should -Be $true
        $result.Package.discovery.existingInstall.searchLocations[0].kind | Should -Be 'windowsUninstallRegistryKey'
        @($result.Package.discovery.existingInstall.searchLocations[0].paths)[0] | Should -Match '^HKCU:'
        $result.Package.discovery.existingInstall.searchLocations[0].installDirectorySource | Should -Be 'installLocation'
        $result.Package.removed.policy.allowedInventoryOwnershipKinds | Should -Contain 'AdoptedExternal'
    }

    It 'loads the shipped ImageMagick definition with Inno Setup install, shim PATH, and registry uninstall search' {

        $config = Get-PackageConfig -DefinitionId 'ImageMagick'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'imageMagickGitHubRelease' })

        $config.DefinitionId | Should -Be 'ImageMagick'
        $config.SchemaVersion | Should -Be '2.0'
        $config.DepotNamespace | Should -Be 'evf'
        $sourceDefinition.Kind | Should -Be 'githubRelease'
        $sourceDefinition.GitHubOwner | Should -Be 'ImageMagick'
        $sourceDefinition.GitHubRepository | Should -Be 'ImageMagick'
        $result.Package.version | Should -Be '7.1.2.37'
        $result.Package.reportedVersion | Should -Be '7.1.2-37'
        $result.Package.artifactFiles[0].relativePath | Should -Be 'ImageMagick-7.1.2-37-Q16-HDRI-x64-dll.exe'
        $result.Package.artifactFiles[0].contentHash.algorithm | Should -Be 'sha256'
        $result.Package.artifactFiles[0].contentHash.value | Should -Be 'd20a987e441b5860037f6867bd88df6acb3d1991db4884b20832e43f8bca53dc'
        $result.Package.artifactFiles[0].publisherSignature.kind | Should -Be 'authenticode'
        $result.Package.artifactFiles[0].publisherSignature.subjectContains | Should -Be 'ImageMagick Studio LLC'
        @($result.Package.artifactFiles[0].acquisitionCandidates | ForEach-Object { $_.kind }) | Should -Be @('packageDepot', 'vendorDownload')
        $result.Package.assigned.install.kind | Should -Be 'innoSetupInstaller'
        $result.Package.assigned.install.elevation | Should -Be 'required'
        $result.Package.assigned.install.commandArguments | Should -Contain '/MERGETASKS=!modifypath'
        $result.Package.assigned.install.targetDirectoryArgument.prefix | Should -Be '/DIR='
        $result.Package.assigned.pathRegistration.mode | Should -Be 'user'
        $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
        $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
        $result.Package.discovery.presence.commands[0].name | Should -Be 'magick'
        $result.Package.discovery.presence.commands[0].relativePath | Should -Be 'magick.exe'
        $result.Package.discovery.existingInstall.searchLocations[0].kind | Should -Be 'windowsUninstallRegistrySearch'
        $result.Package.discovery.existingInstall.searchLocations[0].installDirectorySource | Should -Be 'installLocation'
        $result.Package.removed.operation.kind | Should -Be 'innoSetupUninstaller'
        $result.Package.removed.policy.allowedInventoryOwnershipKinds | Should -Contain 'PackageInstalled'
        $result.Package.removed.policy.allowedInventoryOwnershipKinds | Should -Not -Contain 'AdoptedExternal'
    }

    It 'loads the shipped SevenZip definition with MSI install and uninstall registry search' {

        $config = Get-PackageConfig -DefinitionId 'SevenZip'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $result = Resolve-PackagePaths -PackageResult $result
        $result = Build-PackageAcquisitionPlan -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'sevenZipGitHubRelease' })

        $config.DefinitionId | Should -Be 'SevenZip'
        $sourceDefinition.Kind | Should -Be 'download'
        $sourceDefinition.BaseUri | Should -Be 'https://github.com/ip7z/7zip/releases/download/'
        $result.Package.version | Should -Be '26.06'
        $result.Package.releaseTag | Should -Be '2606'
        $result.Package.artifactFiles[0].relativePath | Should -Be '7z2606-x64.msi'
        $result.Package.artifactFiles[0].contentHash.algorithm | Should -Be 'sha256'
        $result.Package.artifactFiles[0].contentHash.value | Should -Be '6dc822569e777d9a3ecd5ffcbc22b55600af87e6c5d9810a64e8566cf5a4af9f'
        $result.Package.assigned.install.kind | Should -Be 'msiInstaller'
        $result.Package.assigned.install.targetDirectoryProperty.name | Should -Be 'INSTALLDIR'
        $result.Package.removed.operation.kind | Should -Be 'msiUninstaller'
        $result.Package.discovery.existingInstall.searchLocations[0].kind | Should -Be 'windowsUninstallRegistrySearch'
        $result.Package.discovery.existingInstall.searchLocations[0].displayNamePatterns | Should -Contain '7-Zip* (x64)*'
        $result.Package.removed.policy.allowedInventoryOwnershipKinds | Should -Contain 'AdoptedExternal'
        $result.ArtifactAcquisitionPlan.ArtifactFilesRequired | Should -BeTrue
        @($result.ArtifactFiles[0].AcquisitionPlan.Candidates | ForEach-Object { $_.kind }) | Should -Be @('packageDepot', 'vendorDownload')
    }

    It 'loads the shipped NodeRuntime definition and selects the fixed Node.js archive release' {

        $config = Get-PackageConfig -DefinitionId 'NodeRuntime'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'nodeJsRelease' })

        $expectedFileName = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'node-v26.15.0-win-arm64.zip'
        }
        else {
            'node-v26.15.0-win-x64.zip'
        }
        $expectedSha256 = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'bc314197252db356d936f0e3d9c5e6f7fe3440769d1e34360994dae99cbdf32b'
        }
        else {
            '879421a4c4fc4c77a55c8e12ac1e1dadb3c4d4a52292d89d86a853468ba97f53'
        }

        $config.DefinitionId | Should -Be 'NodeRuntime'
        $sourceDefinition.Kind | Should -Be 'download'
        $sourceDefinition.BaseUri | Should -Be 'https://nodejs.org/dist/'
        $result.Package.version | Should -Be '26.15.0'
        $result.Package.releaseTag | Should -Be 'v26.15.0'
        $result.Package.artifactFiles[0].relativePath | Should -Be $expectedFileName
        $result.Package.artifactFiles[0].contentHash.value | Should -Be $expectedSha256
        $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
        $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
        @($config.Definition.discovery.presence.commands.name) | Should -Be @('node', 'npm', 'npx')
    }

    It 'loads the shipped DotNetSdk10 definition and selects the fixed Microsoft archive release' {

        $config = Get-PackageConfig -DefinitionId 'DotNetSdk10'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'dotNetBuilds' })

        $expectedFileName = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'dotnet-sdk-10.0.405-win-arm64.zip'
        }
        else {
            'dotnet-sdk-10.0.405-win-x64.zip'
        }
        $expectedSha512 = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'a96be4113967276934d3824b673339ed64eb1ec5420b101540453b7d47a235597885541de1cd0aba92d6b7ddb287d98681dbc9fa017cf431a66ec7dd20e6b8be'
        }
        else {
            '0f6f74b00a3a610520f722ae54ef00fdd5039df797eae23f42ed705a0d7d156759ca4aedbf888f5039d60d75e9a547e330e03e3f73a567a06c519fb09237c282'
        }

        $config.DefinitionId | Should -Be 'DotNetSdk10'
        $sourceDefinition.Kind | Should -Be 'download'
        $sourceDefinition.BaseUri | Should -Be 'https://builds.dotnet.microsoft.com/dotnet/'
        $result.Package.version | Should -Be '10.0.405'
        $result.Package.releaseTag | Should -Be '10.0.16'
        $result.Package.artifactFiles[0].relativePath | Should -Be $expectedFileName
        $result.Package.artifactFiles[0].contentHash.algorithm | Should -Be 'sha512'
        $result.Package.artifactFiles[0].contentHash.value | Should -Be $expectedSha512
        $result.Package.assigned.install.kind | Should -Be 'expandArchive'
        $result.Package.assigned.install.installDirectory | Should -Be 'dotnet-sdk10/{releaseTrack}/{version}/{artifactDistributionVariant}'
        $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
        $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
        @($config.Definition.discovery.presence.commands.name) | Should -Be @('dotnet')
    }

    It 'loads the shipped CursorCli definition and selects the fixed Cursor lab archive release' {

        $config = Get-PackageConfig -DefinitionId 'CursorCli'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result
        $sourceDefinition = Get-PackageSourceDefinition -PackageConfig $config -SourceRef ([pscustomobject]@{ scope = 'definition'; id = 'cursorAgentCliLab' })

        $expectedFileName = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            'agent-cli-package-2026.12.04-3564be9-win32-arm64.zip'
        }
        else {
            'agent-cli-package-2026.12.04-3564be9-win32-x64.zip'
        }
        $expectedSha256 = if ([string]::Equals([string]$config.Architecture, 'arm64', [System.StringComparison]::OrdinalIgnoreCase)) {
            '83516a5f4eb3233c78e4edb3e37f855fc47a905af6374b0664d314e2d465fd29'
        }
        else {
            '5283233b102e2e03062aae863cf93f94a036666aa449940e76980107cdfa7b6b'
        }

        $config.DefinitionId | Should -Be 'CursorCli'
        $sourceDefinition.Kind | Should -Be 'download'
        $sourceDefinition.BaseUri | Should -Be 'https://downloads.cursor.com/lab/'
        $result.Package.version | Should -Be '2026.12.04-3564be9'
        $result.Package.assigned.install.kind | Should -Be 'expandArchive'
        $result.Package.assigned.install.expandedRoot | Should -Be 'dist-package'
        $result.Package.artifactFiles[0].relativePath | Should -Be $expectedFileName
        $result.Package.artifactFiles[0].contentHash.value | Should -Be $expectedSha256
        $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
        $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
        $config.Definition.discovery.presence.commands[0].name | Should -Be 'agent'
        $config.Definition.discovery.presence.commands[0].relativePath | Should -Be 'cursor-agent.cmd'
    }

    It 'loads the shipped materialized npm definitions without authored package-file acquisition' {

        $cases = @(
            [pscustomobject]@{ DefinitionId = 'CodexCli'; PackageSpec = '@openai/codex@{version}'; Version = '0.175.0'; Command = 'codex'; RelativePath = 'codex.cmd'; Dependencies = @('VisualCppRedistributable', 'NodeRuntime') }
            [pscustomobject]@{ DefinitionId = 'OpenCodeCli'; PackageSpec = 'opencode-ai@{version}'; Version = '1.19.6'; Command = 'opencode'; RelativePath = 'opencode.cmd'; Dependencies = @('NodeRuntime') }
        )

        foreach ($case in $cases) {
            $config = Get-PackageConfig -DefinitionId $case.DefinitionId
            $result = New-PackageResult -PackageConfig $config
            $result = Resolve-PackagePackage -PackageResult $result
            $result = Resolve-PackagePaths -PackageResult $result
            $result = Build-PackageAcquisitionPlan -PackageResult $result

            $config.DefinitionId | Should -Be $case.DefinitionId
            @($config.Definition.dependency.requires.definitionId) | Should -Be $case.Dependencies
            $result.Package.version | Should -Be $case.Version
            $result.Package.assigned.install.kind | Should -Be 'npmMaterializedInstallGlobalPackage'
            $result.Package.assigned.install.packageSpec | Should -Be $case.PackageSpec
            $result.Package.assigned.pathRegistration.source.kind | Should -Be 'shim'
            $result.Package.assigned.pathRegistration.source.use | Should -Be 'discovery.presence.commands'
            $config.Definition.discovery.presence.commands[0].name | Should -Be $case.Command
            $config.Definition.discovery.presence.commands[0].relativePath | Should -Be $case.RelativePath
            foreach ($dep in @($config.Definition.dependency.requires)) {
                $dep.PSObject.Properties.Name | Should -Not -Contain 'repositoryId'
            }
            @($result.Package.artifactFiles).Count | Should -Be 0
            $result.Package.assigned.install.PSObject.Properties.Name | Should -Not -Contain 'additionalTarballs'
            $result.ArtifactAcquisitionPlan.ArtifactFilesRequired | Should -BeFalse
            @($result.ArtifactAcquisitionPlan.Files).Count | Should -Be 0
        }

        { Get-PackageConfig -DefinitionId 'OpenCodeCliDepot' } | Should -Throw
        { Get-PackageConfig -DefinitionId 'OpenCodePlatformNpmPackage' } | Should -Throw
    }

    It 'selects OpenCode package versions from definition policy and command overrides' {

        $config = Get-PackageConfig -DefinitionId 'OpenCodeCli'

        $latest = New-PackageResult -PackageConfig $config
        $latest = Resolve-PackagePackage -PackageResult $latest
        $latest.PackageVersionSelectionSource | Should -Be 'definition'
        $latest.PackageVersionSelector | Should -Be 'latestByVersion'
        $latest.PackageVersionOrderingKind | Should -Be 'normalVersion'
        $latest.Package.version | Should -Be '1.19.6'

        $explicitLatest = New-PackageResult -PackageConfig $config -PackageVersionSelector 'latestByVersion'
        $explicitLatest = Resolve-PackagePackage -PackageResult $explicitLatest
        $explicitLatest.PackageVersionSelectionSource | Should -Be 'command'
        $explicitLatest.PackageVersionSelector | Should -Be 'latestByVersion'
        $explicitLatest.Package.version | Should -Be '1.19.6'

        $previous = New-PackageResult -PackageConfig $config -PackageVersionSelector 'previousByVersion'
        $previous = Resolve-PackagePackage -PackageResult $previous
        $previous.PackageVersionSelectionSource | Should -Be 'command'
        $previous.PackageVersionSelector | Should -Be 'previousByVersion'
        $previous.Package.version | Should -Be '1.19.5'

        $pinned = New-PackageResult -PackageConfig $config -PackageVersionSelector '1.14.46'
        $pinned = Resolve-PackagePackage -PackageResult $pinned
        $pinned.PackageVersionSelectionSource | Should -Be 'command'
        $pinned.PackageVersionSelector | Should -Be '1.14.46'
        $pinned.RequestedPackageVersion | Should -Be '1.14.46'
        $pinned.Package.version | Should -Be '1.14.46'
        $pinned.Package.assigned.install.packageSpec | Should -Be 'opencode-ai@{version}'

        $missing = New-PackageResult -PackageConfig $config -PackageVersionSelector '0.0.1'
        { Resolve-PackagePackage -PackageResult $missing } | Should -Throw "*Package version '0.0.1' is not authored*"
    }

    It 'selects the previous compatible GitRuntime version for previousByVersion' {

        $config = Get-PackageConfig -DefinitionId 'GitRuntime'
        $result = New-PackageResult -PackageConfig $config -PackageVersionSelector 'previousByVersion'
        $result = Resolve-PackagePackage -PackageResult $result

        $result.PackageVersionSelectionSource | Should -Be 'command'
        $result.PackageVersionSelector | Should -Be 'previousByVersion'
        $result.Package.version | Should -Be '2.56.0.4'
        $result.Package.reportedVersion | Should -Be '2.56.0.windows.4'
        $result.Package.releaseTag | Should -Be 'v2.56.0.windows.4'
        $result.Package.artifactFiles[0].relativePath | Should -Match 'MinGit-2\.56\.0\.4-'
    }

    It 'pins exact GitRuntime MinGit rebuild versions and keeps template paths distinct' {

        $config = Get-PackageConfig -DefinitionId 'GitRuntime'

        $latest = New-PackageResult -PackageConfig $config
        $latest = Resolve-PackagePackage -PackageResult $latest
        $latest = Resolve-PackagePaths -PackageResult $latest
        $latest.Package.version | Should -Be '2.56.1.2'
        $latest.PackageDepotRelativeDirectory | Should -Match '\\2\.56\.1\.2\\'
        Resolve-PackageTemplateText -Text '{reportedVersion}' -PackageConfig $config -Package $latest.Package | Should -Be '2.56.1.windows.2'

        $firstBuild = New-PackageResult -PackageConfig $config -PackageVersionSelector '2.56.0.1'
        $firstBuild = Resolve-PackagePackage -PackageResult $firstBuild
        $firstBuild.Package.reportedVersion | Should -Be '2.56.0.windows.1'
        $firstBuild.Package.artifactFiles[0].relativePath | Should -Match 'MinGit-2\.56\.0-'

        $pin25502 = New-PackageResult -PackageConfig $config -PackageVersionSelector '2.55.0.2'
        $pin25502 = Resolve-PackagePackage -PackageResult $pin25502
        $pin25502 = Resolve-PackagePaths -PackageResult $pin25502
        $pin25502.Package.version | Should -Be '2.55.0.2'
        $pin25502.Package.reportedVersion | Should -Be '2.55.0.windows.2'
        $pin25502.Package.artifactFiles[0].relativePath | Should -Match 'MinGit-2\.55\.0\.2-'
        $pin25502.PackageDepotRelativeDirectory | Should -Match '\\2\.55\.0\.2\\'
        $pin25502.InstallDirectory | Should -Match '\\2\.55\.0\.2\\'

        $pin254 = New-PackageResult -PackageConfig $config -PackageVersionSelector '2.54.0'
        $pin254 = Resolve-PackagePackage -PackageResult $pin254
        $pin254.Package.version | Should -Be '2.54.0'
        $pin254.Package.reportedVersion | Should -Be '2.54.0.windows.1'
        $pin254.Package.artifactFiles[0].relativePath | Should -Match 'MinGit-2\.54\.0-'

        { Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config -PackageVersionSelector '2.55.0') } | Should -Throw "*Package version '2.55.0' is not authored*"
    }

    It 'selects the final Granite 4.2 Q8 payload without changing the original release pin' {
        $config = Get-PackageConfig -DefinitionId 'Granite42_3B_Q8_Model'
        $latest = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config)
        $latest.Package.version | Should -Be '4.2.0.1'
        $latest.Package.reportedVersion | Should -Be '4.2.0'
        $latest.Package.artifactFiles[0].contentHash.value | Should -Be 'fbe986738041418e26de9e123ba740cb654931f85bf572a71bd01f9e6b85e53d'
        $latest.Package.artifactFiles[0].acquisitionCandidates[1].url | Should -Be 'https://huggingface.co/ibm-granite/granite-4.2-3b-GGUF/resolve/c40945d71cd90f249a56985e8155551a9188dc30/granite-4.2-3b-Q8_0.gguf'
        $latest.Package.artifactFiles[0].acquisitionCandidates[1].PSObject.Properties.Name | Should -Not -Contain 'sourceId'

        $original = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config -PackageVersionSelector '4.2.0')
        $original.Package.artifactFiles[0].contentHash.value | Should -Be '9e97320b131445ab8d9098cafb48001e9925d879e71486a8af4db4c803c55394'
        $original.Package.artifactFiles[0].acquisitionCandidates[1].sourceId | Should -Be 'huggingFaceDownload'
        $config.Definition.artifacts.sources.huggingFaceDownload.baseUri | Should -Match '/47a3d9699d7539606c83943d717fcea7bd9f6a19/$'
    }

    It 'pins the VC++ payload and requires at least the selected runtime version' {
        $config = Get-PackageConfig -DefinitionId 'VisualCppRedistributable'
        $result = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config)
        $result.Package.version | Should -Be '14.52.37025.0'
        $result.Package.artifactFiles[0].contentHash.value | Should -Be '7aca0477c32519e54d888102ecf02495c8c05f83d61858a73bf75958ddc29835'
        $result.Package.artifactFiles[0].acquisitionCandidates[1].url | Should -Be 'https://download.visualstudio.microsoft.com/download/pr/abe25094-a33b-4d5d-8ada-f9e2e1bdd7a0/7ACA0477C32519E54D888102ECF02495C8C05F83D61858A73BF75958DDC29835/VC_redist.x64.exe'
        $result.Package.artifactFiles[0].publisherSignature.subjectContains | Should -Be 'Microsoft Corporation'
        $result.Package.readiness.registryChecks[1].expectedValue | Should -Be '{version}'
        $expected = Resolve-PackageTemplateText -Text $result.Package.readiness.registryChecks[1].expectedValue -PackageConfig $config -Package $result.Package
        Test-PackageReadinessValueComparison -ActualValue 'v14.52.37025.0' -ExpectedValue $expected -Operator '>=' | Should -BeTrue
        Test-PackageReadinessValueComparison -ActualValue 'v14.50.35719.0' -ExpectedValue $expected -Operator '>=' | Should -BeFalse

        $original = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config -PackageVersionSelector '14.0')
        Resolve-PackageTemplateText -Text $original.Package.readiness.registryChecks[1].expectedValue -PackageConfig $config -Package $original.Package | Should -Be '14.0'
    }

    It 'defaults reportedVersion to version when the release omits it' {

        $rootPath = Join-Path $TestDrive 'reported-version-default'
        $release = New-TestPackageRelease -Id 'tool-win-x64-stable' -Version '9.8.7' -Architecture 'x64' -ArtifactDistributionVariant 'win32-x64' -FileName 'tool-9.8.7.zip' -Readiness (New-TestReadiness -Version '9.8.7')
        $documents = Write-TestPackageDocuments -RootPath $rootPath -GlobalDocument (New-TestPackageGlobalDocument) -DefinitionDocument (New-TestVSCodeDefinitionDocument -DefinitionId 'ReportedVersionTool' -Releases @($release) -SharedReadiness (New-TestReadiness -Version '9.8.7'))
        Mock Get-PackageConfigPath { $documents.GlobalConfigPath }
        Mock Get-PackageDefinitionPath { param($DefinitionId) $documents.DefinitionPath }

        $config = Get-PackageConfig -DefinitionId 'ReportedVersionTool'
        $result = New-PackageResult -PackageConfig $config
        $result = Resolve-PackagePackage -PackageResult $result

        $result.Package.version | Should -Be '9.8.7'
        $result.Package.reportedVersion | Should -Be '9.8.7'
        Resolve-PackageTemplateText -Text '{reportedVersion}' -PackageConfig $config -Package $result.Package | Should -Be '9.8.7'
    }

    It 'accepts the selected GitRuntime reportedVersion and rejects another rebuild string' {

        $config = Get-PackageConfig -DefinitionId 'GitRuntime'
        $result = New-PackageResult -PackageConfig $config -PackageVersionSelector '2.55.0.3'
        $result = Resolve-PackagePackage -PackageResult $result
        $result = Resolve-PackagePaths -PackageResult $result

        $installRoot = $result.InstallDirectory
        $cmdDir = Join-Path $installRoot 'cmd'
        $null = New-Item -ItemType Directory -Path $cmdDir -Force
        Write-TestTextFile -Path (Join-Path $cmdDir 'git.cmd') -Content "@echo off`r`necho git version 2.55.0.windows.3`r`n"
        $result.Package.readiness.commandChecks[0] | Add-Member -MemberType NoteProperty -Name 'relativePath' -Value 'cmd/git.cmd' -Force
        $result.Package.readiness.files = @('cmd/git.cmd')

        $ready = Test-PackageAssignedReadiness -PackageResult $result
        $ready.Readiness.Accepted | Should -BeTrue
        $ready.Readiness.Commands[0].ActualValue | Should -Be '2.55.0.windows.3'
        $ready.Readiness.Commands[0].ExpectedValue | Should -Be '2.55.0.windows.3'

        Write-TestTextFile -Path (Join-Path $cmdDir 'git.cmd') -Content "@echo off`r`necho git version 2.55.0.windows.2`r`n"
        $failed = Test-PackageAssignedReadiness -PackageResult $result
        $failed.Readiness.Accepted | Should -BeFalse
        $failed.Readiness.Commands[0].ActualValue | Should -Be '2.55.0.windows.2'
        $failed.Readiness.Commands[0].ExpectedValue | Should -Be '2.55.0.windows.3'
    }

    It 'loads shipped depot-backed PowerShell module definitions with package-file acquisition' {

        $cases = @(
            [pscustomobject]@{ DefinitionId = 'PackageManagement'; ModuleName = 'PackageManagement'; Version = '1.4.8.1'; Hash = '7e1f8a75b6bc8a83d8abff79f6690fc1dfbd534fd3e5733d97e19bcb5954c13e'; Dependencies = @() }
            [pscustomobject]@{ DefinitionId = 'PowerShellGet'; ModuleName = 'PowerShellGet'; Version = '2.2.6'; Hash = 'b990e99a41892c9fb3f3b2bf7def0ca73324046dc898d9f3d4bdb432c44bd4fd'; Dependencies = @('PackageManagement') }
            [pscustomobject]@{ DefinitionId = 'EigenverftManifestedAgent'; ModuleName = 'Eigenverft.Manifested.Agent'; Version = '1.20261.39327'; Hash = 'dd4eacf33d5eb8e6fc0a706fb2e18941b07d9466ae9532e7f94f2c5bcfe1727f'; Dependencies = @('PowerShellGet') }
        )

        foreach ($case in $cases) {
            $config = Get-PackageConfig -DefinitionId $case.DefinitionId
            $result = New-PackageResult -PackageConfig $config
            $result = Resolve-PackagePackage -PackageResult $result
            $result = Resolve-PackagePaths -PackageResult $result
            $result = Build-PackageAcquisitionPlan -PackageResult $result

            $config.DefinitionId | Should -Be $case.DefinitionId
            @($config.Definition.dependency.requires.definitionId) | Should -Be $case.Dependencies
            $result.Package.version | Should -Be $case.Version
            $result.Package.assigned.install.kind | Should -Be 'powershellModuleInstaller'
            $result.Package.assigned.install.moduleName | Should -Be $case.ModuleName
            $result.Package.assigned.install.requiredVersion | Should -Be $case.Version
            $config.Definition.discovery.presence.powerShellModules[0].name | Should -Be $case.ModuleName
            $result.Package.readiness.powerShellModules[0].RequiredVersion | Should -Be $case.Version
            $result.Package.ownershipPolicy.allowAdoptExternal | Should -BeTrue
            $result.Package.ownershipPolicy.requirePackageOwnership | Should -BeFalse
            $result.Package.artifactFiles[0].relativePath | Should -Be ('{0}.{1}.nupkg' -f $case.ModuleName, $case.Version)
            $result.Package.artifactFiles[0].contentHash.value | Should -Be $case.Hash
            $result.InstallDirectory | Should -BeNullOrEmpty
            $result.ArtifactAcquisitionPlan.ArtifactFilesRequired | Should -BeTrue
            @($result.ArtifactFiles[0].AcquisitionPlan.Candidates | ForEach-Object { $_.kind }) | Should -Be @('packageDepot', 'vendorDownload')
        }
    }


    It 'preserves the prior llama.cpp build and verifies the new archive digest' {
        $config = Get-PackageConfig -DefinitionId 'LlamaCppRuntime'
        $latest = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config)
        $latest.Package.artifactFiles[0].contentHash.value | Should -Be '7e2282606ce9edbafb3956638bd74194cc6399f32b40f0c2515595be8ea4bc56'
        $pinned = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config -PackageVersionSelector '12242')
        $pinned.Package.releaseTag | Should -Be 'b12242'
        $pinned.Package.artifactFiles[0].contentHash.value | Should -Be '4723cd1f1b10169b6ca681f787ea37238e449b1c56538b4b90c71a82fad949a0'
    }

    It 'selects the updated Qwen 3.8 GGUF without changing the historical artifact pin' {
        $config = Get-PackageConfig -DefinitionId 'Qwen38_27B_Q6_K_Model'
        $latest = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config)
        $latest.Package.version | Should -Be '3.8.0.1'
        $latest.Package.reportedVersion | Should -Be '3.8.0'
        $latest.Package.artifactFiles[0].relativePath | Should -Be 'Qwen3.8-27B-UD-Q6_K.gguf'
        $latest.Package.artifactFiles[0].contentHash.value | Should -Be '6cac55f876015d6d4b94b1656d23f79f424ac9b583652aedf0633dba116576a8'
        $latest.Package.artifactFiles[0].acquisitionCandidates[1].url | Should -Be 'https://huggingface.co/unsloth/Qwen3.8-27B-GGUF/resolve/4af51b3542f775b0a8e4b310bfb3f17e01c306c9/Qwen3.8-27B-UD-Q6_K.gguf'
        $pinned = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config -PackageVersionSelector '3.8.0')
        $pinned.Package.artifactFiles[0].contentHash.value | Should -Be 'c9c206812fbe4ac7b76a729e25928b63f2ae89d37f69da7a71c20aec763cd436'
        $pinned.Package.artifactFiles[0].acquisitionCandidates[1].sourceId | Should -Be 'huggingFaceDownload'
        $config.Definition.artifacts.sources.huggingFaceDownload.baseUri | Should -Match '/4ca720788d1e01f1bff70c033e0d0028fd02e502/$'
    }

    It 'authors the current HarfBuzz release for both Windows targets' {
        $config = Get-PackageConfig -DefinitionId 'HarfBuzzCli'
        $release = $config.Definition.artifacts.releases[0]
        $release.version | Should -Be '15.2.0'
        $release.upstreamRelease.releaseTag | Should -Be '15.2.0'
        $release.targetArtifacts.'HarfBuzzCli-win64-stable'.artifactFiles.package.contentHash.value | Should -Be '43c087782785cb87eb487e4347daa48952983551ab66a497fef680717c43f671'
        $release.targetArtifacts.'HarfBuzzCli-win32-stable'.artifactFiles.package.contentHash.value | Should -Be '121783f045795c4d5fb24bc0fbb7458cb542184dfde4528eeb09cd8d28ce815c'
    }

    It 'retains the maintained Node 24 release as a distinct explicit version' {
        $config = Get-PackageConfig -DefinitionId 'NodeRuntime'
        $pinned = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config -PackageVersionSelector '24.24.0')
        $pinned.Package.version | Should -Be '24.24.0'
        $pinned.Package.releaseTag | Should -Be 'v24.24.0'
        $expectedHash = if ($config.Architecture -eq 'arm64') { 'e182bd1026a6811c5ef22d8380dcc0bbb78006f752ee911f830f9b418e0da22f' } else { '97cde0e6f2bfc44422cdb37ea507ca06f257b8bd70852ee532d44684e46561fc' }
        $pinned.Package.artifactFiles[0].contentHash.value | Should -Be $expectedHash
    }

    It 'selects the refreshed VS Code portable archives' {
        $config = Get-PackageConfig -DefinitionId 'VSCodeRuntime'
        $result = Resolve-PackagePackage -PackageResult (New-PackageResult -PackageConfig $config)
        $result.Package.version | Should -Be '1.150.0'
        $expectedHash = if ($config.Architecture -eq 'arm64') { 'd11de31a9b64ccad4461fc8cd5bc5dc8e974c9e28351e7ab626a357d7faebabb' } else { '8c9d11299e55e46248c344542a9aa0b4943297ff06665fed4c3033b1c6e30f01' }
        $result.Package.artifactFiles[0].contentHash.value | Should -Be $expectedHash
        $result.Package.assigned.install.kind | Should -Be 'expandArchive'
    }

    It 'selects the refreshed signed VS Code user installer' {
        $config = Get-PackageConfig -DefinitionId 'VSCodeUser'
        $release = $config.Definition.artifacts.releases[0]
        $release.version | Should -Be '1.150.0'
        $file = $release.targetArtifacts.windows_user_x64.artifactFiles.package
        $file.relativePath | Should -Be 'VSCodeUserSetup-x64-1.150.0.exe'
        $file.contentHash.value | Should -Be '1161ab3a843639b8551f28cd0b2c054dbb8da76efcb19dc313f01aa6485fc105'
        $file.publisherSignature.subjectContains | Should -Be 'Microsoft Corporation'
    }

    It 'pins the already-published offline package seed and its independent companion artifacts' {
        $config = Get-PackageConfig -DefinitionId 'EigenverftManifestedPackage'
        $release = $config.Definition.artifacts.releases[0]
        $release.version | Should -Be '1.20266.29712'
        $files = $release.targetArtifacts.'EigenverftManifestedPackage-psmodule-stable'.artifactFiles
        $files.package.contentHash.value | Should -Be 'e697403b2e69ae0733e16a4f11a4cb7623abd8666452894ba6d6cf66feb11a53'
        $files.packageManagementPackage.contentHash.value | Should -Be '7e1f8a75b6bc8a83d8abff79f6690fc1dfbd534fd3e5733d97e19bcb5954c13e'
        $files.powerShellGetPackage.relativePath | Should -Be 'PowerShellGet.2.2.6.nupkg'
        $files.powerShellGetPackage.contentHash.value | Should -Be 'b990e99a41892c9fb3f3b2bf7def0ca73324046dc898d9f3d4bdb432c44bd4fd'
        $files.bootstrapCommand.contentHash.value | Should -Be '9dee42a1d223176c28b656099b3965d97cd805032709eddef01dfd89ddca183b'
        $files.bootstrapPowerShell.contentHash.value | Should -Be '5e15297b0c07899a9e2a73e3fc1b81b921cf6cb4e1516b2567429d2ce6a76e5a'
        $previous = $config.Definition.artifacts.releases | Where-Object version -eq '1.20265.53356'
        $previous.targetArtifacts.'EigenverftManifestedPackage-psmodule-stable'.artifactFiles.powerShellGetPackage.contentHash.value | Should -Be '6b8cebf2a464eaeb31b0a6d627355c30d9d1899dba0ce3bdd0d4e7afca148673'
    }
}
