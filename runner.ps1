param(
    [int] $Day,
    # [array] $Part = (1, 2)
    [int] $Test = 0,
    [int] $Year = 2026,
    [switch] $Redownload
)

$ErrorActionPreference = 'Stop'
$regex = "<pre>\s*<code>([^<]+)</code>\s*</pre>"
$api = (Get-Content "./API").Trim()
$useragent = "aoc{0}runner;github.com/drewtato" -f $Year

function Get-Inputs {
    param([int] $Day)
    $inputfolder = "inputs/d{0:d2}" -f $Day
    $dayurl = "https://adventofcode.com/{0}/day/{1}" -f $Year, $Day
    $req = Invoke-WebRequest -Uri $dayurl -Headers @{ Cookie = "session=$api"; UserAgent = $useragent }
    if ($req.StatusCode -lt 200 -or $req.StatusCode -ge 300) {
        Write-Error "Could not download page. Status: $($req.StatusCode)"
        return
    }

    Set-Content -Path "$inputfolder/prompt.html" -Value $req.Content -NoNewLine

    $i = 0
    $req.Content | Select-String -Pattern $regex -AllMatches | Select-Object -First 20 | ForEach-Object {
        $i++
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

$filename = "d{0:d2}.ps1" -f $Day
if (!(Test-Path $filename)) {
    Write-Host -ForegroundColor Cyan "File '$filename' doesn't exist. Creating it."
    Copy-Item -Path "./template.ps1" -Destination $filename | Out-Null
}

$inputfolder = "inputs/d{0:d2}" -f $Day
if (!(Test-path $inputfolder)) {
    Write-Host -ForegroundColor Cyan "Input folder '$inputfolder' does not exist. Creating it."
    New-Item $inputfolder -ItemType Directory | Out-Null
    Get-Inputs $Day
} elseif ($Redownload) {
    Write-Host -ForegroundColor Cyan "Redownloading inputs."
    Get-Inputs $Day
}

Write-Host -ForegroundColor Cyan "Running day $day."

$ans = Get-Content ("$inputfolder/i{0:d2}.txt" -f $Test) | . "./$filename" -Test $Test
Write-Output $ans
