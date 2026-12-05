using namespace System.Collections

param(
    [int] $Test = 0
)

[string[]]$In = $input.Trim()

function check {
    param(
        [string] $line,
        [int] $n
    )

    foreach ($index in 0..($n - 1)) {
        $c = $null
        for ($i = $index; $i -lt $line.Length; $i += $n) {
            $current = $line[$i]
            if ("?" -eq $current) {
                continue
            }
            if ($null -eq $c) {
                $c = $current
            } elseif ($current -ne $c) {
                return $false
            }
        }
    }
    return $true
}

$sum = $In | ForEach-Object {
    $line = $_
    $colors = [Generic.HashSet[char]]$line
    $colors.Remove("?") | Out-Null
    if ($colors.Count -le 1) {
        return 1
    }
    foreach ($n in 2..$line.Length) {
        if (check $line $n) {
            return $n
        }
    }
    throw "it broken"
} | Measure-Object -Sum | Select-Object -ExpandProperty Sum

$barcode = $In -join ""
foreach ($n in 2..$barcode.Length) {
    if (check $barcode $n) {
        $ans2 = $n
        break
    }
}

return $sum, $ans2
