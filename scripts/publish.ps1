param(
  [ValidateSet('Saved','Published')][string]$Type = 'Saved',
  [string]$BackupPlace,
  [switch]$StudioMapExported,
  [switch]$BuildOnly
)
# Calls the shared uploader; the credential is inherited from the environment,
# never passed as an argument or written into this folder.
$ErrorActionPreference = 'Stop'
$entry = Join-Path $PSScriptRoot 'publish.py'
if (Get-Command py -ErrorAction SilentlyContinue) {
  $python = 'py'
  $prefix = @('-3')
} elseif (Get-Command python -ErrorAction SilentlyContinue) {
  $python = 'python'
  $prefix = @()
} else {
  throw 'Python 3 is needed to run the upload script. Nothing was uploaded.'
}
$commandArgs = @($prefix) + @($entry, '--type', $Type)
if ($BackupPlace) { $commandArgs += @('--backup-place', $BackupPlace) }
if ($StudioMapExported) { $commandArgs += '--studio-map-exported' }
if ($BuildOnly) { $commandArgs += '--build-only' }
& $python @commandArgs
exit $LASTEXITCODE
