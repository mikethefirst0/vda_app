# Full release pipeline: checks -> version bump -> push -> PR -> CI -> merge -> tag -> CI release -> install on devices.
# Usage: powershell -File tool\release.ps1 -Version 3.2.0 [-SkipChecks]
# RELEASE.md must already start with "## Моя опора <Version>".
param(
  [Parameter(Mandatory)][string]$Version,
  [switch]$SkipChecks
)
$ErrorActionPreference = 'Stop'
$enc = New-Object Text.UTF8Encoding $false
function Step($m) { Write-Host "==> $m" -ForegroundColor Cyan }
function Run($cmd) { & $env:ComSpec /c "$cmd 2>&1"; if ($LASTEXITCODE) { throw "failed: $cmd" } }

$notes = [IO.File]::ReadAllText("$PWD\RELEASE.md")
if (-not $notes.StartsWith("## Моя опора $Version")) { throw "RELEASE.md has no section for $Version on top" }

Step 'version bump'
$pub = [IO.File]::ReadAllText("$PWD\pubspec.yaml")
$m = [regex]::Match($pub, 'version: (\d+\.\d+\.\d+)\+(\d+)')
$build = [int]$m.Groups[2].Value + 1
[IO.File]::WriteAllText("$PWD\pubspec.yaml", $pub.Replace($m.Value, "version: $Version+$build"), $enc)
$main = [IO.File]::ReadAllText("$PWD\lib\main.dart")
$main = [regex]::Replace($main, "const appVersion = '[^']+';", "const appVersion = '$Version';")
[IO.File]::WriteAllText("$PWD\lib\main.dart", $main, $enc)

if (-not $SkipChecks) {
  Step 'analyze + tests + debug arm64 build'
  Run 'flutter analyze'
  & $env:ComSpec /c 'flutter test 2>&1'
  if ($LASTEXITCODE) {
    # Background (windowless) runs get CPU-throttled on Windows; real-time waits in
    # lock/crypto tests can time out. Retry once with lower concurrency.
    Write-Host 'tests failed, retrying once with --concurrency 4'
    Run 'flutter test --concurrency 4'
  }
  Run 'flutter build apk --debug --target-platform android-arm64'
}

Step 'commit + push'
git add pubspec.yaml lib/main.dart RELEASE.md
git commit -q -m "chore(release): $Version"
$branch = git branch --show-current
$env:AUTOPILOT_RELEASE = '1'
Run "git push -u origin $branch"

Step 'pull request + CI'
$pr = gh pr list --head $branch --state open --json number -q '.[0].number'
if (-not $pr) {
  gh pr create --base main --head $branch --title "Моя опора $Version" --body "Release $Version. See RELEASE.md." | Out-Null
  $pr = gh pr list --head $branch --state open --json number -q '.[0].number'
}
Start-Sleep 20
Run "gh pr checks $pr --watch --interval 30 --fail-fast"
Run "gh pr merge $pr --merge"

Step 'tag -> release workflow'
git fetch -q origin
git tag -a "v$Version" (git rev-parse origin/main) -m "Моя опора $Version"
Run "git push origin v$Version"
Start-Sleep 20
$run = gh run list -w release -L 1 --json databaseId -q '.[0].databaseId'
& gh run watch $run --exit-status --interval 60
if ($LASTEXITCODE) {
  # macOS runners sometimes get cancelled in the queue: retry failed/cancelled jobs once.
  Write-Host 'release run failed, rerunning failed/cancelled jobs once'
  Run "gh run rerun $run --failed"
  Start-Sleep 10
  Run "gh run watch $run --exit-status --interval 60"
}

Step 'install on connected Android devices'
$dir = Join-Path $env:TEMP "vda-release-$Version"
New-Item -ItemType Directory -Force $dir | Out-Null
Run "gh release download v$Version -p *android-arm64-v8a.apk -D `"$dir`" --clobber"
$apk = Get-ChildItem $dir -Filter *.apk | Select-Object -First 1
$devices = adb devices | Select-String '\tdevice$' | ForEach-Object { ($_ -split '\t')[0] }
foreach ($d in $devices) { Write-Host "installing on $d"; adb -s $d install -r $apk.FullName; if ($LASTEXITCODE) { Write-Warning "install failed on $d (signature mismatch? uninstall the old build manually)" } }
Step "done: v$Version"
