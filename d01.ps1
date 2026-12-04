param(
    [int] $Test = 0
)

$ids = @{}

$input | ForEach-Object {
    $ids[$_]++
}

$ans1 = 1
$ids.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 3 | ForEach-Object { $ans1 *= [int]$_.Key }

$ans2 = 1
$ids.GetEnumerator() | Sort-Object Value | Select-Object -First 3 | ForEach-Object { $ans2 *= [int]$_.Key }

return $ans1, $ans2
