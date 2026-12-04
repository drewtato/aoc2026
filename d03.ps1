using namespace System.Collections

param(
    [int] $Test = 0
)

[string[]]$In = $input.Trim()

enum Cell: byte {
    Empty
    Tree
}

$Map = [Generic.List[Generic.List[Cell]]]::new()
$In | ForEach-Object {
    $Map.Add(($_.ToCharArray() | ForEach-Object {
                switch ($_) {
                    "." { [Cell]::Empty
                    }
                    "#" { [Cell]::Tree
                    }
                    default { throw "Bad cell value: '$_'"
                    }
                }
            }))
}

# $Map | ForEach-Object {($_ | ForEach-Object { "{0:d}" -f $_ }) -join " " }

$MaxSquare = [Math]::Min($Map.Count, $Map[0].Count) - 1
$Squares = 0

for ($y = 0; $y -lt $Map.Count - 1; $y++) {
    $row = $Map[$y]
    for ($x = 0; $x -lt $row.Count - 1; $x++) {
        $cell = $row[$x]
        if ($cell -eq [Cell]::Empty) {
            continue
        }
        foreach ($size in 1..$MaxSquare) {
            if ($null -eq $Map[$y + $size]) {
                break
            }
            if ($null -eq $Map[$y][$x + $size]) {
                break
            }
            if ([Cell]::Tree -eq $Map[$y + $size][$x + $size] `
                    -and [Cell]::Tree -eq $Map[$y][$x + $size] `
                    -and [Cell]::Tree -eq $Map[$y + $size][$x]) {
                $Squares++
            }
        }
    }
}
$Trees = [Generic.HashSet[System.Tuple[int, int]]]::new()

for ($y = 0; $y -lt $Map.Count; $y++) {
    $row = $Map[$y]
    for ($x = 0; $x -lt $row.Count; $x++) {
        $cell = $row[$x]
        if ($cell -eq [Cell]::Tree) {
            $Trees.Add([System.Tuple]::Create($y, $x)) | Out-Null
        }
    }
}

#   --- dx = 3
# .#...
# ....#|dy = 1
# .....
# #....
# ...#.
#
# .#...
# ....#
# .....|
# #....|
# ...#.|y2 + dx
#    -  x2 - dy
#
# .#...
# ....#
# .....
# #....|y3 - dy
# ...#.
# ---   x3 - dx

$threads = ([Environment]::ProcessorCount)
# $threads = 1

$DiagonalSquares = (0..($Trees.Count - 1)) | ForEach-Object -ThrottleLimit $threads -Parallel {
    $Trees = $Using:Trees
    $TreesList = [System.Collections.Generic.List[System.Tuple[int, int]]]$Trees
    $sq = 0
    $t1 = $_
    $tree1 = $TreesList[$t1]
    for ($t2 = 0; $t2 -lt $Trees.Count; $t2++) {
        if ($t1 -eq $t2) {
            continue
        }
        $tree2 = $TreesList[$t2]

        $dy = $tree2[0] - $tree1[0]
        $dx = $tree2[1] - $tree1[1]

        $y3 = $tree2[0] + $dx
        $x3 = $tree2[1] - $dy

        $y4 = $y3 - $dy
        $x4 = $x3 - $dx

        if ($Trees.Contains([System.Tuple]::Create($y3,$x3)) `
                -and $Trees.Contains([System.Tuple]::Create($y4,$x4))) {
            $sq++
        }
    }
    $sq
} | Measure-Object -Sum

$DiagonalSquares = $DiagonalSquares.Sum

if ($DiagonalSquares % 4 -ne 0) {
    throw "Didn't find a multiple of 4 diagonal squares: $DiagonalSquares"
}
$DiagonalSquares /= 4

return $Squares, $DiagonalSquares
