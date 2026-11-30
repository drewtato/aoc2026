param(
    [int] $day,
    # [array] $part = (1, 2)
    [int] $test = 0,
    [int] $year = 2026,
    [switch] $redownload
)

$ErrorActionPreference = 'Stop'
$regex = "<pre>\s*<code>([^<]+)</code>\s*</pre>"
$api = (Get-Content "./API").Trim()
$useragent = "aoc{0}runner;github.com/drewtato" -f $year

function Get-Inputs {
    param([int] $day)
    $inputfolder = "d{0:d2}" -f $day
    $dayurl = "https://adventofcode.com/{0}/day/{1}" -f $year, $day
    $req = Invoke-WebRequest -Uri $dayurl -Headers @{ Cookie = "session=$api"; UserAgent = $useragent }
    if ($req.StatusCode -lt 200 -or $req.StatusCode -ge 300) {
        Write-Error "Could not download page. Status: $($req.StatusCode)"
        return
    }

    $i = 0
    $req.Content | Select-String -Pattern $regex -AllMatches | Select-Object -First 20 | ForEach-Object {
        $i += 1
        $block = $_.Matches.Groups[1].Value
        Set-Content -Path ("$inputfolder/i{0:d2}.txt" -f $i) -Value $block -NoNewLine
    }

    $req = Invoke-WebRequest -Uri "$dayurl/input" -Headers @{ Cookie = "session=$api"; UserAgent = $useragent }
    if ($req.StatusCode -lt 200 -or $req.StatusCode -ge 300) {
        Write-Error "Could not download input. Status: $($req.StatusCode)"
        return
    }

    Set-Content -Path "$inputfolder/i00.txt" -Value $req.Content -NoNewLine
}

$filename = "d{0:d2}.ps1" -f $day
if (!(Test-Path $filename)) {
    Write-Host -ForegroundColor Cyan "File '$filename' doesn't exist. Creating it."
    Copy-Item -Path "./template.ps1" -Destination $filename | Out-Null
}

$inputfolder = "d{0:d2}" -f $day
if (!(Test-path $inputfolder)) {
    Write-Host -ForegroundColor Cyan "Input folder '$inputfolder' does not exist. Creating it."
    New-Item $inputfolder -ItemType Directory | Out-Null
    Get-Inputs $day
} elseif ($redownload) {
    Get-Inputs $day
}

. "./$filename"
