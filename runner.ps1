param(
    [int[]] $Day,
    # [array] $Part = (1, 2)
    [int[]] $Test = 0,
    [int] $Year = 2026,
    [switch] $Redownload
)

$Day | ForEach-Object {
    $d = $_
    $regex = "<pre>\s*<code>([^<]+)</code>\s*</pre>"
    if (!(Test-Path "./API")) {
        throw "API key not found. Make a file called 'API' in the root and paste in your AoC session key."
    }
    $api = (Get-Content "./API").Trim()
    $useragent = "aoc{0}runner;github.com/drewtato" -f $Year

    function Get-Inputs {
        param([int] $d)
        $inputfolder = "inputs/d{0:d2}" -f $d
        $dayurl = "https://adventofcode.com/{0}/day/{1}" -f $Year, $d
        $req = Invoke-WebRequest -Uri $dayurl -Headers @{ Cookie = "session=$api"; UserAgent = $useragent }
        if ($req.StatusCode -lt 200 -or $req.StatusCode -ge 300) {
            throw "Could not download page. Status: $($req.StatusCode)"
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
            throw "Could not download input. Status: $($req.StatusCode)"
        }

        Set-Content -Path "$inputfolder/i00.txt" -Value $req.Content -NoNewLine
    }

    $filename = "d{0:d2}.ps1" -f $d
    if (!(Test-Path $filename)) {
        Write-Host -ForegroundColor Cyan "File '$filename' doesn't exist. Creating it."
        Copy-Item -Path "./template.ps1" -Destination $filename | Out-Null
    }

    $inputfolder = "inputs/d{0:d2}" -f $d
    if (!(Test-path $inputfolder)) {
        Write-Host -ForegroundColor Cyan "Input folder '$inputfolder' does not exist. Creating it."
        New-Item $inputfolder -ItemType Directory | Out-Null
        Get-Inputs $d
    } elseif ($Redownload) {
        Write-Host -ForegroundColor Cyan "Redownloading inputs."
        Get-Inputs $d
    }

    $Test | ForEach-Object {
        $t = $_
        Write-Host -ForegroundColor Cyan "Running day $d input $t."

        $inputfile = "$inputfolder/i{0:d2}.txt" -f $t
        if (Test-Path $inputfile) {
            $ans = Get-Content $inputfile | . "./$filename" -Test $t
            Write-Output $ans
        } else {
            Write-Host "Input file '$inputfile' does not exist, creating it."
            Create-Item $inputfile
        }
    }
}
