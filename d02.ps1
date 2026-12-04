param(
    [int] $Test = 0
)

[string]$i = $input.Trim()

$waypoints = "roygbv"

function calculate {
    $current = 0
    $loops = 0
    $input | ForEach-Object {
        while ($true) {
            $current += 1
            if ($current -ge $waypoints.Length) {
                $current = 0
                $loops += 1
            }
            if ($_ -eq $waypoints[$current]) {
                break
            }
        }
    }
    return $current + $loops * $waypoints.Length
}

$ans1 = $i.ToCharArray() | calculate

$priority = @{}
$n = 0
$waypoints.ToCharArray() | ForEach-Object {
    $priority[$_] = $n
    $n++
}
$priority[$waypoints[0]] = $n

$ans2 = $i.ToCharArray() | Sort-Object -Property { $priority[$_] } -Descending | calculate

return $ans1, $ans2
