$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'structured_storage.ps1')
$taskManifest=Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'library_manifest.json') | ConvertFrom-Json
[string[]]$taskNames=@($taskManifest | ForEach-Object {$_.stream})
[byte[][]]$taskBytes=@($taskManifest | ForEach-Object {,([IO.File]::ReadAllBytes($_.path))})
[CompoundStorage]::Create((Join-Path $PSScriptRoot 'Libraries\IzSuren_Sourcing.PcbLib'),$taskNames,$taskBytes)
foreach($taskEntry in $taskManifest){
 $taskRead=[CompoundStorage]::Read((Join-Path $PSScriptRoot 'Libraries\IzSuren_Sourcing.PcbLib'),$taskEntry.stream)
 $taskExpected=[IO.File]::ReadAllBytes($taskEntry.path)
 if([Convert]::ToBase64String($taskRead) -ne [Convert]::ToBase64String($taskExpected)){throw ('Library stream readback mismatch: '+$taskEntry.stream)}
}
Write-Output 'Native SMD library assembled and read back.'
