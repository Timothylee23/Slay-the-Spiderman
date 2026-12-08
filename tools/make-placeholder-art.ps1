# Generates original spider-web themed art for every card, relic and power, plus character UI icons.
# Usage:  powershell -ExecutionPolicy Bypass -File tools\make-placeholder-art.ps1 [-Force]
# Without -Force, existing images are kept, so art you imported is never overwritten.
param([switch]$Force)
. (Join-Path $PSScriptRoot 'ArtCommon.ps1')

$Red   = [System.Drawing.Color]::FromArgb(255, 200, 30, 40)
$Blue  = [System.Drawing.Color]::FromArgb(255, 20, 50, 140)
$Dark  = [System.Drawing.Color]::FromArgb(255, 12, 14, 30)
$Black = [System.Drawing.Color]::FromArgb(255, 8, 8, 10)
$White = [System.Drawing.Color]::FromArgb(245, 240, 240, 245)

# Cards and powers drawn in the black symbiote style (white spider on black) instead of red/blue/purple.
$SymbioteNames = @('spider_form', 'spider_form_power')

function Write-IfNeeded($bmp, [string]$path) {
    if ((Test-Path $path) -and -not $Force) { $bmp.Dispose(); return $false }
    Save-Png $bmp $path; $bmp.Dispose(); return $true
}

# A radial spider web centred at (cx, cy).
function Draw-Web($g, [float]$cx, [float]$cy, [float]$radius, [System.Drawing.Color]$color, [float]$width, [int]$spokes = 12, [int]$rings = 7) {
    $pen = New-Object System.Drawing.Pen $color, $width
    $angles = 0..($spokes - 1) | ForEach-Object { 2 * [Math]::PI * $_ / $spokes + 0.13 }
    foreach ($a in $angles) { $g.DrawLine($pen, $cx, $cy, [float]($cx + $radius * [Math]::Cos($a)), [float]($cy + $radius * [Math]::Sin($a))) }
    for ($r = 1; $r -le $rings; $r++) {
        $rr = $radius * $r / $rings
        for ($i = 0; $i -lt $spokes; $i++) {
            $a1 = $angles[$i]; $a2 = $angles[($i + 1) % $spokes]
            # Sagging strand between neighbouring spokes, like a real web.
            $p1 = New-Object System.Drawing.PointF ([float]($cx + $rr * [Math]::Cos($a1))), ([float]($cy + $rr * [Math]::Sin($a1)))
            $p2 = New-Object System.Drawing.PointF ([float]($cx + $rr * [Math]::Cos($a2))), ([float]($cy + $rr * [Math]::Sin($a2)))
            $mid = ($a1 + $a2) / 2; if ($i -eq $spokes - 1) { $mid += [Math]::PI }
            $pm = New-Object System.Drawing.PointF ([float]($cx + $rr * 0.9 * [Math]::Cos($mid))), ([float]($cy + $rr * 0.9 * [Math]::Sin($mid)))
            $g.DrawCurve($pen, [System.Drawing.PointF[]]@($p1, $pm, $p2), 0.5)
        }
    }
    $pen.Dispose()
}

# An original stylised spider emblem (body, head and eight legs).
function Draw-Spider($g, [float]$cx, [float]$cy, [float]$size, [System.Drawing.Color]$color) {
    $brush = New-Object System.Drawing.SolidBrush $color
    $pen = New-Object System.Drawing.Pen $color, ([float]($size * 0.06))
    $pen.StartCap = 'Round'; $pen.EndCap = 'Round'; $pen.LineJoin = 'Round'
    foreach ($side in -1, 1) {
        foreach ($leg in 0..3) {
            $y0 = $cy - $size * 0.12 + $leg * $size * 0.1
            $kneeX = $cx + $side * $size * (0.35 + 0.05 * [Math]::Abs(1.5 - $leg))
            $kneeY = $y0 - $size * (0.28 - $leg * 0.12)
            $footX = $cx + $side * $size * (0.5 + 0.04 * $leg)
            $footY = $y0 + $size * (-0.1 + $leg * 0.22)
            $g.DrawLines($pen, [System.Drawing.PointF[]]@(
                (New-Object System.Drawing.PointF $cx, $y0),
                (New-Object System.Drawing.PointF ([float]$kneeX), ([float]$kneeY)),
                (New-Object System.Drawing.PointF ([float]$footX), ([float]$footY))))
        }
    }
    $g.FillEllipse($brush, [float]($cx - $size * 0.1), [float]($cy - $size * 0.3), [float]($size * 0.2), [float]($size * 0.2))
    $g.FillEllipse($brush, [float]($cx - $size * 0.14), [float]($cy - $size * 0.12), [float]($size * 0.28), [float]($size * 0.5))
    $brush.Dispose(); $pen.Dispose()
}

function Fill-Gradient($g, [int]$w, [int]$h, $c1, $c2) {
    $rect = New-Object System.Drawing.Rectangle 0, 0, $w, $h
    $br = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, $c1, $c2, 60.0
    $g.FillRectangle($br, $rect); $br.Dispose()
}

# Card art: background colour by card type, web, spider emblem, card name.
function New-CardArt([string]$snake, [string]$type, [int]$w, [int]$h) {
    $c = New-Canvas $w $h; $g = $c.Graphics
    $symbiote = $SymbioteNames -contains $snake
    if ($symbiote) { $type = 'Symbiote' }
    switch ($type) {
        'Symbiote' { Fill-Gradient $g $w $h ([System.Drawing.Color]::FromArgb(255, 45, 45, 55)) $Black }
        'Attack' { Fill-Gradient $g $w $h $Red $Dark }
        'Power'  { Fill-Gradient $g $w $h ([System.Drawing.Color]::FromArgb(255, 120, 20, 140)) $Dark }
        default  { Fill-Gradient $g $w $h $Blue $Dark }
    }
    # Hash the name so every card gets a slightly different web position.
    $seed = 0; foreach ($ch in $snake.ToCharArray()) { $seed = ($seed * 31 + [int]$ch) % 100000 }
    $cx = $w * (0.2 + ($seed % 60) / 100.0); $cy = $h * (0.25 + (($seed / 60) % 50) / 100.0)
    Draw-Web $g $cx $cy ([float]($w * 1.1)) ([System.Drawing.Color]::FromArgb(110, 255, 255, 255)) ([float]($w / 300.0)) 14 9
    $spiderColor = if ($symbiote) { $White } else { [System.Drawing.Color]::FromArgb(235, 10, 10, 18) }
    Draw-Spider $g ([float]($w / 2)) ([float]($h * 0.45)) ([float]($h * 0.55)) $spiderColor
    $font = New-Object System.Drawing.Font 'Segoe UI', ([float]($h * 0.085)), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
    $fmt = New-Object System.Drawing.StringFormat; $fmt.Alignment = 'Center'
    $text = ConvertTo-TitleText $snake
    $shadow = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 0, 0, 0))
    $g.DrawString($text, $font, $shadow, (New-Object System.Drawing.RectangleF ([float]3), ([float]($h * 0.82 + 3)), ([float]$w), ([float]($h * 0.2))), $fmt)
    $g.DrawString($text, $font, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF 0, ([float]($h * 0.82)), ([float]$w), ([float]($h * 0.2))), $fmt)
    $font.Dispose(); $shadow.Dispose(); $g.Dispose()
    return $c.Bitmap
}

# Round icon used for relics, powers and character UI: coloured disc, web, spider.
function New-Icon([int]$size, $color, [bool]$spider = $true, $spiderColor = [System.Drawing.Color]::FromArgb(255, 10, 10, 18)) {
    $c = New-Canvas $size $size; $g = $c.Graphics
    $m = [float]($size * 0.06); $d = [float]($size - 2 * $m)
    $br = New-Object System.Drawing.SolidBrush $color; $g.FillEllipse($br, $m, $m, $d, $d); $br.Dispose()
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath; $path.AddEllipse($m, $m, $d, $d); $g.SetClip($path)
    Draw-Web $g ([float]($size / 2)) ([float]($size / 2)) ([float]($size / 2)) ([System.Drawing.Color]::FromArgb(150, 255, 255, 255)) ([float][Math]::Max(1, $size / 90.0)) 10 5
    $g.ResetClip()
    if ($spider) { Draw-Spider $g ([float]($size / 2)) ([float]($size * 0.52)) ([float]($size * 0.62)) $spiderColor }
    $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 15, 15, 25)), ([float][Math]::Max(1, $size / 40.0))
    $g.DrawEllipse($pen, $m, $m, $d, $d); $pen.Dispose(); $g.Dispose()
    return $c.Bitmap
}

$made = 0

# Cards
foreach ($cls in Get-ModClassNames 'Cards') {
    $snake = ConvertTo-SnakeName $cls
    $src = Get-Content (Join-Path $CodeDir "Cards\$cls.cs") -Raw
    $type = if ($src -match 'CardType\.(\w+)') { $Matches[1] } else { 'Skill' }
    if (Write-IfNeeded (New-CardArt $snake $type 1000 760) (Join-Path $ImagesDir "card_portraits\big\$snake.png")) { $made++ }
    if (Write-IfNeeded (New-CardArt $snake $type 250 190) (Join-Path $ImagesDir "card_portraits\$snake.png")) { $made++ }
}

# Relics (icon, outline, big icon)
foreach ($cls in Get-ModClassNames 'Relics') {
    $snake = ConvertTo-SnakeName $cls
    $big = Join-Path $ImagesDir "relics\big\$snake.png"
    $small = Join-Path $ImagesDir "relics\$snake.png"
    $outline = Join-Path $ImagesDir "relics\${snake}_outline.png"
    if (Write-IfNeeded (New-Icon 256 $Red) $big) { $made++ }
    if ((-not (Test-Path $small)) -or $Force) {
        $icon = New-Icon 94 $Red
        Save-Png $icon $small
        $o = New-Outline $icon 3; Save-Png $o $outline; $o.Dispose(); $icon.Dispose(); $made += 2
    }
}

# Powers: debuffs are blue, buffs are red.
foreach ($cls in Get-ModClassNames 'Powers') {
    $snake = ConvertTo-SnakeName $cls
    $isDebuff = (Get-Content (Join-Path $CodeDir "Powers\$cls.cs") -Raw) -match 'PowerType\.Debuff'
    $col = if ($isDebuff) { $Blue } else { $Red }
    $spiderCol = [System.Drawing.Color]::FromArgb(255, 10, 10, 18)
    if ($SymbioteNames -contains $snake) { $col = $Black; $spiderCol = $White }
    if (Write-IfNeeded (New-Icon 64 $col $true $spiderCol) (Join-Path $ImagesDir "powers\$snake.png")) { $made++ }
    if (Write-IfNeeded (New-Icon 256 $col $true $spiderCol) (Join-Path $ImagesDir "powers\big\$snake.png")) { $made++ }
}

# Character UI. These files already exist as template placeholders, so only replace them with -Force.
$ui = Join-Path $ImagesDir 'charui'
if (Write-IfNeeded (New-Icon 128 $Red) (Join-Path $ui 'character_icon_char_name.png')) { $made++ }
if (Write-IfNeeded (New-Icon 128 $Red) (Join-Path $ui 'map_marker_char_name.png')) { $made++ }
if (Write-IfNeeded (New-Icon 74 $Red $false) (Join-Path $ui 'big_energy.png')) { $made++ }
if (Write-IfNeeded (New-Icon 24 $Red $false) (Join-Path $ui 'text_energy.png')) { $made++ }
foreach ($locked in $false, $true) {
    $name = if ($locked) { 'char_select_char_name_locked.png' } else { 'char_select_char_name.png' }
    $c = New-Canvas 132 195; $g = $c.Graphics
    if ($locked) { Fill-Gradient $g 132 195 ([System.Drawing.Color]::FromArgb(255, 60, 60, 70)) $Dark }
    else { Fill-Gradient $g 132 195 $Red $Blue }
    Draw-Web $g 66 70 160 ([System.Drawing.Color]::FromArgb(110, 255, 255, 255)) 1 10 6
    Draw-Spider $g 66 105 110 ([System.Drawing.Color]::FromArgb(240, 10, 10, 18))
    $g.Dispose()
    if (Write-IfNeeded $c.Bitmap (Join-Path $ui $name)) { $made++ }
}

Write-Host "Generated $made image(s). Run 'dotnet build' to pack them into the mod."
