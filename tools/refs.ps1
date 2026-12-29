# The public files the mod manager is compiled against, each pinned by its hash: BepInEx, Unity and Noesis. No game file is needed.
# The same pins as in Keel's tools\refs.ps1 and tools\bepinex.ps1: Keel's package builds this repository against its own.
$BepInExVersion = '5.4.23.2'
$BepInExSha256 = 'f752ce4e838f4c305b9da1404b6745f2cff23b8bfd494f79f0c84d0a01f59b46'
$UnityVersion = '6000.0.84'
$UnitySha256 = '25c5a5009b775e727729acc28e0d9d910735ec4f4a2312d49a1c9235ccb152c6'
$UnityRefs = 'UnityEngine.dll', 'UnityEngine.CoreModule.dll', 'UnityEngine.ImageConversionModule.dll'
$NoesisVersion = '4.0.1'
$NoesisSha256 = 'cf9d89c8d17ef602353dc55fb60d0c9801ee8740efbc78033ea3317f54257cbe'

function Get-OfficialBepInEx([string]$root) {
    $cache = Join-Path $root 'obj\bepinex'
    New-Item -ItemType Directory -Force $cache | Out-Null
    $name = "BepInEx_win_x64_$BepInExVersion.zip"
    $zip = Join-Path $cache $name
    if (-not (Test-Path $zip)) {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest "https://github.com/BepInEx/BepInEx/releases/download/v$BepInExVersion/$name" -OutFile $zip
    }
    $hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($hash -ne $BepInExSha256) { throw "$name is not the official release (SHA-256 $hash, expected $BepInExSha256). Delete $zip and build again." }
    $dir = Join-Path $cache 'official'
    if (Test-Path $dir) { Remove-Item -Recurse -Force $dir }
    Expand-Archive $zip $dir
    return $dir
}

function New-NoesisReference([string]$root, [string]$core, [string]$destination) {
    $cache = Join-Path $root 'obj\noesis'
    New-Item -ItemType Directory -Force $cache | Out-Null
    $name = "noesis.gui.$NoesisVersion.nupkg"
    $nupkg = Join-Path $cache $name
    if (-not (Test-Path -LiteralPath $nupkg)) {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -UseBasicParsing "https://api.nuget.org/v3-flatcontainer/noesis.gui/$NoesisVersion/$name" -OutFile $nupkg
    }
    $hash = (Get-FileHash -LiteralPath $nupkg -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($hash -ne $NoesisSha256) { throw "Noesis.GUI $NoesisVersion is not the pinned package (SHA-256 $hash). Delete $nupkg and build again." }

    # Load from memory so a later packaging run can refresh the BepInEx cache in this PowerShell process.
    [Reflection.Assembly]::Load([IO.File]::ReadAllBytes((Join-Path $core 'Mono.Cecil.dll'))) | Out-Null
    $bytes = [System.IO.MemoryStream]::new()
    try {
        $zip = [System.IO.Compression.ZipFile]::OpenRead($nupkg)
        try {
            $entry = $zip.GetEntry('lib/netstandard2.0/Noesis.GUI.dll').Open()
            try { $entry.CopyTo($bytes) } finally { $entry.Dispose() }
        } finally { $zip.Dispose() }
        $bytes.Position = 0
        $assembly = [Mono.Cecil.AssemblyDefinition]::ReadAssembly($bytes)
        try {
            # The public SDK and the Unity player use different assembly identities for these APIs.
            $assembly.Name.Name = 'Noesis.NoesisGUI'
            $assembly.Name.Version = [version]'0.0.0.0'
            $module = $assembly.MainModule
            $module.Name = 'Noesis.NoesisGUI.dll'
            $attribute = [Mono.Cecil.TypeReference]::new('System.Runtime.CompilerServices', 'ReferenceAssemblyAttribute', $module, $module.TypeSystem.CoreLibrary)
            $constructor = [Mono.Cecil.MethodReference]::new('.ctor', $module.TypeSystem.Void, $attribute)
            $constructor.HasThis = $true
            $assembly.CustomAttributes.Add([Mono.Cecil.CustomAttribute]::new($constructor))
            foreach ($type in $module.GetTypes()) {
                foreach ($method in $type.Methods) {
                    if ($method.HasBody) {
                        $method.Body = $null
                        $method.IsRuntime = $true
                    }
                }
            }
            $writer = [Mono.Cecil.WriterParameters]::new()
            $writer.Timestamp = 0
            $assembly.Write($destination, $writer)
        } finally { $assembly.Dispose() }
    } finally { $bytes.Dispose() }
}

function Get-PublicRefs([string]$root) {
    $core = Join-Path (Get-OfficialBepInEx $root) 'BepInEx\core'
    $cache = Join-Path $root 'obj\unity'
    New-Item -ItemType Directory -Force $cache | Out-Null
    $nupkg = Join-Path $cache "unityengine.modules.$UnityVersion.nupkg"
    if (-not (Test-Path $nupkg)) {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest "https://nuget.bepinex.dev/v3/package/unityengine.modules/$UnityVersion/unityengine.modules.$UnityVersion.nupkg" -OutFile $nupkg
    }
    $hash = (Get-FileHash $nupkg -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($hash -ne $UnitySha256) { throw "UnityEngine.Modules $UnityVersion is not the pinned package (SHA-256 $hash). Delete $nupkg and build again." }
    $unpacked = Join-Path $cache 'unpacked'
    if (Test-Path $unpacked) { Remove-Item -Recurse -Force $unpacked }
    # Expand-Archive of Windows PowerShell 5.1 refuses any extension but .zip
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($nupkg, $unpacked)
    $managed = Join-Path $cache 'managed'
    New-Item -ItemType Directory -Force $managed | Out-Null
    foreach ($name in $UnityRefs) {
        # one fixed flavour of the package: a different folder would change the references written into the DLL
        Copy-Item (Join-Path $unpacked "lib\netstandard2.0\$name") $managed -Force
    }
    New-NoesisReference $root $core (Join-Path $managed 'Noesis.NoesisGUI.dll')
    return @{ ManagedDir = $managed; BepInExCore = $core }
}
