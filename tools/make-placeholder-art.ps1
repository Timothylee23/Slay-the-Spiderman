# Generates original spider-web themed art for every card, relic, power and potion, plus character UI icons.
# Usage:  powershell -ExecutionPolicy Bypass -File tools\make-placeholder-art.ps1 [-Force]
# Without -Force, existing images are kept, so art you imported is never overwritten.
# -Cards redraws every card portrait (only cards) from the scenes in card-scenes.ps1.
param([switch]$Force, [switch]$Cards)
. (Join-Path $PSScriptRoot 'ArtCommon.ps1')

$Red   = [System.Drawing.Color]::FromArgb(255, 200, 30, 40)
$Blue  = [System.Drawing.Color]::FromArgb(255, 20, 50, 140)
$Dark  = [System.Drawing.Color]::FromArgb(255, 12, 14, 30)
$Black = [System.Drawing.Color]::FromArgb(255, 8, 8, 10)
$White = [System.Drawing.Color]::FromArgb(245, 240, 240, 245)

# Cards, powers, relics and potions drawn in the black symbiote style (white spider on black) instead of red/blue/purple.
$SymbioteNames = @('spider_form', 'spider_form_power', 'symbiote_sample', 'symbiote_sludge')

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

. (Join-Path $PSScriptRoot 'card-scenes.ps1')

# Card art: the card's own scene from card-scenes.ps1, or a generic web and spider if it has none yet.
function New-CardArt([string]$snake, [string]$type, [int]$w, [int]$h) {
    $c = New-Canvas $w $h; $g = $c.Graphics
    if ($CardScenes.ContainsKey($snake)) {
        $g.ScaleTransform([float]($w / 1000.0), [float]($h / 760.0))
        & $CardScenes[$snake] $g
        $g.Dispose(); return $c.Bitmap
    }
    Write-Warning "No scene for card '$snake' in card-scenes.ps1; using the generic art."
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
    Draw-Spider $g ([float]($w / 2)) ([float]($h * 0.5)) ([float]($h * 0.6)) $spiderColor
    # No card name on the art: the game already shows it on the card's banner.
    $g.Dispose()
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
$keepForce = $Force; if ($Cards) { $Force = $true }
foreach ($cls in Get-ModClassNames 'Cards') {
    $snake = ConvertTo-SnakeName $cls
    $src = Get-Content (Join-Path $CodeDir "Cards\$cls.cs") -Raw
    $type = if ($src -match 'CardType\.(\w+)') { $Matches[1] } else { 'Skill' }
    if (Write-IfNeeded (New-CardArt $snake $type 1000 760) (Join-Path $ImagesDir "card_portraits\big\$snake.png")) { $made++ }
    if (Write-IfNeeded (New-CardArt $snake $type 250 190) (Join-Path $ImagesDir "card_portraits\$snake.png")) { $made++ }
}
$Force = $keepForce

# Relics (icon, outline, big icon)
foreach ($cls in Get-ModClassNames 'Relics') {
    $snake = ConvertTo-SnakeName $cls
    $big = Join-Path $ImagesDir "relics\big\$snake.png"
    $small = Join-Path $ImagesDir "relics\$snake.png"
    $outline = Join-Path $ImagesDir "relics\${snake}_outline.png"
    $col = $Red; $spiderCol = [System.Drawing.Color]::FromArgb(255, 10, 10, 18)
    if ($SymbioteNames -contains $snake) { $col = $Black; $spiderCol = $White }
    if (Write-IfNeeded (New-Icon 256 $col $true $spiderCol) $big) { $made++ }
    if ((-not (Test-Path $small)) -or $Force) {
        $icon = New-Icon 94 $col $true $spiderCol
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

# Potions: a round flask with coloured liquid and a little web on the glass. 256x256 plus a white outline.
function New-Potion([int]$size, $liquid) {
    $c = New-Canvas $size $size; $g = $c.Graphics
    $u = $size / 256.0
    $neck = New-Object System.Drawing.RectangleF ([float](108 * $u)), ([float](30 * $u)), ([float](40 * $u)), ([float](70 * $u))
    $bulb = New-Object System.Drawing.RectangleF ([float](48 * $u)), ([float](80 * $u)), ([float](160 * $u)), ([float](160 * $u))
    $glass = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(200, 225, 235, 245))
    $g.FillRectangle($glass, $neck); $g.FillEllipse($glass, $bulb); $glass.Dispose()
    # Liquid fills the lower two thirds of the bulb.
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath; $path.AddEllipse([float](56 * $u), [float](88 * $u), [float](144 * $u), [float](144 * $u))
    $g.SetClip($path)
    $lb = New-Object System.Drawing.SolidBrush $liquid; $g.FillRectangle($lb, [float]0, [float](130 * $u), [float]$size, [float]$size); $lb.Dispose()
    Draw-Web $g ([float](128 * $u)) ([float](165 * $u)) ([float](80 * $u)) ([System.Drawing.Color]::FromArgb(140, 255, 255, 255)) ([float][Math]::Max(1, 1.5 * $u)) 8 4
    $g.ResetClip()
    $cork = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 150, 105, 60))
    $g.FillRectangle($cork, [float](104 * $u), [float](18 * $u), [float](48 * $u), [float](22 * $u)); $cork.Dispose()
    $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 20, 20, 30)), ([float][Math]::Max(1, 4 * $u))
    $g.DrawRectangle($pen, $neck.X, $neck.Y, $neck.Width, $neck.Height); $g.DrawEllipse($pen, $bulb); $pen.Dispose()
    $g.Dispose()
    return $c.Bitmap
}

$potionColors = @{ 'web_fluid' = [System.Drawing.Color]::FromArgb(235, 215, 225, 240); 'web_bomb' = [System.Drawing.Color]::FromArgb(235, 40, 80, 190); 'symbiote_sludge' = [System.Drawing.Color]::FromArgb(245, 15, 15, 20) }
foreach ($cls in Get-ModClassNames 'Potions') {
    $snake = ConvertTo-SnakeName $cls
    $liquid = if ($potionColors.ContainsKey($snake)) { $potionColors[$snake] } else { $Red }
    $img = Join-Path $ImagesDir "potions\$snake.png"
    if ((-not (Test-Path $img)) -or $Force) {
        $potion = New-Potion 256 $liquid
        Save-Png $potion $img
        $o = New-Outline $potion 4; Save-Png $o (Join-Path $ImagesDir "potions\outline\$snake.png"); $o.Dispose(); $potion.Dispose(); $made += 2
    }
}

# Combat figure (shown in fights instead of the placeholder body): an original masked hero in red and blue.
# -Symbiote draws the black suit used while Spider Form is active (same pose, so the animations line up).
function New-CombatFigure([int]$w = 260, [int]$h = 380, [switch]$Symbiote) {
    $c = New-Canvas $w $h; $g = $c.Graphics
    $red  = [System.Drawing.Color]::FromArgb(255, 205, 32, 42)
    $blue = [System.Drawing.Color]::FromArgb(255, 30, 60, 165)
    $ink  = [System.Drawing.Color]::FromArgb(255, 15, 15, 22)
    $webPen = [System.Drawing.Color]::FromArgb(170, 20, 10, 15)
    $emblem = $ink; $emblemSize = 56; $eyeScale = 1.0
    if ($Symbiote) {
        $red  = [System.Drawing.Color]::FromArgb(255, 24, 24, 30)   # suit
        $blue = [System.Drawing.Color]::FromArgb(255, 44, 44, 56)   # panels, a touch lighter for shape
        $ink  = [System.Drawing.Color]::FromArgb(255, 4, 4, 6)
        $webPen = [System.Drawing.Color]::FromArgb(70, 120, 120, 140)
        $emblem = [System.Drawing.Color]::FromArgb(255, 240, 240, 245); $emblemSize = 84; $eyeScale = 1.3
    }
    $outline = New-Object System.Drawing.Pen $ink, 4; $outline.LineJoin = 'Round'
    $redB = New-Object System.Drawing.SolidBrush $red; $blueB = New-Object System.Drawing.SolidBrush $blue

    function Fill-Shape($path, $brush) { $g.FillPath($brush, $path); $g.DrawPath($outline, $path) }
    function Limb([float]$x1, [float]$y1, [float]$x2, [float]$y2, [float]$width, $color) {
        $pen = New-Object System.Drawing.Pen $ink, ($width + 8); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
        $g.DrawLine($pen, $x1, $y1, $x2, $y2); $pen.Dispose()
        $pen = New-Object System.Drawing.Pen $color, $width; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
        $g.DrawLine($pen, $x1, $y1, $x2, $y2); $pen.Dispose()
    }

    # Legs (blue) with red boots, in a ready stance.
    Limb 112 235 92 345 34 $blue
    Limb 148 235 168 345 34 $blue
    Limb 94 330 88 360 36 $red
    Limb 166 330 172 360 36 $red

    # Arms: blue upper, red gloves; one raised as if shooting a web.
    Limb 78 125 52 215 26 $blue
    Limb 52 215 46 238 28 $red
    Limb 182 125 214 70 26 $blue
    Limb 214 70 222 50 28 $red

    # Torso: red with blue side panels.
    $torso = New-Object System.Drawing.Drawing2D.GraphicsPath
    $torso.AddPolygon([System.Drawing.PointF[]]@(
        (New-Object System.Drawing.PointF 72, 112), (New-Object System.Drawing.PointF 188, 112),
        (New-Object System.Drawing.PointF 162, 245), (New-Object System.Drawing.PointF 98, 245)))
    Fill-Shape $torso $redB
    foreach ($side in -1, 1) {
        $cx = 130
        $panel = New-Object System.Drawing.Drawing2D.GraphicsPath
        $panel.AddPolygon([System.Drawing.PointF[]]@(
            (New-Object System.Drawing.PointF ([float]($cx + $side * 58)), 114),
            (New-Object System.Drawing.PointF ([float]($cx + $side * 44)), 160),
            (New-Object System.Drawing.PointF ([float]($cx + $side * 30)), 243),
            (New-Object System.Drawing.PointF ([float]($cx + $side * 33)), 243)))
        $g.FillPath($blueB, $panel)
    }
    $g.SetClip($torso); Draw-Web $g 130 150 140 $webPen 1.5 12 7; $g.ResetClip()
    # Clip the emblem to the torso so its legs never stick out past the body.
    $g.SetClip($torso); Draw-Spider $g 130 172 $emblemSize $emblem; $g.ResetClip()
    $g.DrawPath($outline, $torso)

    # Head: red mask with web lines and big white eye lenses.
    $head = New-Object System.Drawing.Drawing2D.GraphicsPath; $head.AddEllipse(96, 28, 68, 86)
    $g.FillPath($redB, $head)
    $g.SetClip($head); Draw-Web $g 130 66 70 $webPen 1.5 12 5; $g.ResetClip()
    $g.DrawPath($outline, $head)
    foreach ($side in -1, 1) {
        # Eye lens points are offsets from the face centre (130, 64), scaled up for the symbiote.
        $pt = { param($dx, $dy) New-Object System.Drawing.PointF ([float](130 + $side * $dx * $eyeScale)), ([float](64 + $dy * $eyeScale)) }
        $eye = New-Object System.Drawing.Drawing2D.GraphicsPath
        $eye.AddBezier((& $pt 6 6), (& $pt 10 -14), (& $pt 30 -18), (& $pt 30 -4))
        $eye.AddBezier((& $pt 30 -4), (& $pt 30 12), (& $pt 16 20), (& $pt 6 6))
        $g.FillPath([System.Drawing.Brushes]::White, $eye)
        $ep = New-Object System.Drawing.Pen $ink, 5; $g.DrawPath($ep, $eye); $ep.Dispose()
    }

    $outline.Dispose(); $redB.Dispose(); $blueB.Dispose(); $g.Dispose()
    return $c.Bitmap
}
if (Write-IfNeeded (New-CombatFigure) (Join-Path $ImagesDir 'charui\combat.png')) { $made++ }
if (Write-IfNeeded (New-CombatFigure -Symbiote) (Join-Path $ImagesDir 'charui\combat_symbiote.png')) { $made++ }

# Symbiote tendrils laid over a card while Spider Form is active (SymbioteCardFrames.cs).
# Transparent 600x772: the card frame fills the middle 440x612, with an 80 px margin all round
# so the tendrils can reach out past the card's edges.
function New-SymbioteTendrils([int]$w = 600, [int]$h = 772, [int]$m = 80) {
    $c = New-Canvas $w $h; $g = $c.Graphics
    $rnd = [System.Random]::new(4242)
    $body = [System.Drawing.Color]::FromArgb(255, 8, 8, 12)
    $sheen = [System.Drawing.Color]::FromArgb(150, 120, 125, 150)
    # A tapered tendril: sample a bezier and draw it in short segments that get thinner towards the tip.
    function Tendril($p0, $p1, $p2, $p3, [double]$w0) {
        $pts = for ($i = 0; $i -le 28; $i++) {
            $t = $i / 28.0; $u = 1 - $t
            New-Object System.Drawing.PointF ([float]($u*$u*$u*$p0[0] + 3*$u*$u*$t*$p1[0] + 3*$u*$t*$t*$p2[0] + $t*$t*$t*$p3[0])),
                                             ([float]($u*$u*$u*$p0[1] + 3*$u*$u*$t*$p1[1] + 3*$u*$t*$t*$p2[1] + $t*$t*$t*$p3[1]))
        }
        foreach ($layer in @(@($body, 1.0), @($sheen, 0.28))) {
            for ($i = 0; $i -lt 28; $i++) {
                $wd = [Math]::Max(1.5, $w0 * (1 - $i / 28.0) * $layer[1])
                $pen = New-Object System.Drawing.Pen $layer[0], ([float]$wd); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
                $g.DrawLine($pen, $pts[$i], $pts[$i + 1]); $pen.Dispose()
            }
        }
    }
    $left = $m; $right = $w - $m; $top = $m; $bottom = $h - $m
    # Tendrils escaping from each edge: start just inside the frame, curl outwards past it.
    # Each entry: start x, start y, outward direction x, outward direction y.
    $starts = New-Object System.Collections.Generic.List[double[]]
    for ($k = 0; $k -lt 4; $k++) { $starts.Add([double[]]@(($left + 8), ($top + 90 + $k * 140), -1, 0)) }
    for ($k = 0; $k -lt 4; $k++) { $starts.Add([double[]]@(($right - 8), ($top + 140 + $k * 130), 1, 0)) }
    for ($k = 0; $k -lt 3; $k++) { $starts.Add([double[]]@(($left + 90 + $k * 130), ($bottom - 8), 0, 1)) }
    for ($k = 0; $k -lt 2; $k++) { $starts.Add([double[]]@(($left + 130 + $k * 180), ($top + 8), 0, -1)) }
    foreach ($st in $starts) {
        if ($true) {
            $s = @($st[0], $st[1]); $ox = $st[2]; $oy = $st[3]
            $len = 70 + $rnd.Next(0, 40); $curl = ($rnd.NextDouble() - 0.5) * 140
            # Parenthesise each coordinate: in PowerShell the comma binds tighter than + and *.
            $p0 = @(($s[0] - $ox * 20), ($s[1] - $oy * 20))
            $p1 = @(($s[0] + $ox * $len * 0.4 + $oy * $curl * 0.3), ($s[1] + $oy * $len * 0.4 + $ox * $curl * 0.3))
            $p2 = @(($s[0] + $ox * $len * 0.8 - $oy * $curl), ($s[1] + $oy * $len * 0.8 - $ox * $curl))
            $p3 = @(($s[0] + $ox * $len + $oy * $curl * 0.6), ($s[1] + $oy * $len + $ox * $curl * 0.6))
            Tendril $p0 $p1 $p2 $p3 (16 + $rnd.Next(0, 8))
        }
    }
    # Corner tendrils, the biggest, wrapping round the card's corners.
    foreach ($corner in @(@($left, $top, -1, -1), @($right, $top, 1, -1), @($left, $bottom, -1, 1), @($right, $bottom, 1, 1))) {
        $cx = $corner[0]; $cy = $corner[1]; $sx = $corner[2]; $sy = $corner[3]
        Tendril @(($cx - $sx * 30), ($cy - $sy * 30)) @(($cx + $sx * 30), ($cy - $sy * 10)) @(($cx + $sx * 70), ($cy + $sy * 50)) @(($cx + $sx * 20), ($cy + $sy * 75)) 22
    }
    # Goo creeping in along the inside of the frame edge.
    $goo = New-Object System.Drawing.SolidBrush $body
    foreach ($side in 0..3) {
        for ($k = 0; $k -lt 7; $k++) {
            $r = 7 + $rnd.Next(0, 9); $t = $rnd.NextDouble()
            switch ($side) {
                0 { $x = $left + 4;  $y = $top + $t * ($bottom - $top) }
                1 { $x = $right - 4; $y = $top + $t * ($bottom - $top) }
                2 { $x = $left + $t * ($right - $left); $y = $top + 4 }
                3 { $x = $left + $t * ($right - $left); $y = $bottom - 4 }
            }
            $g.FillEllipse($goo, [float]($x - $r), [float]($y - $r), [float](2 * $r), [float](2 * $r))
        }
    }
    $goo.Dispose(); $g.Dispose()
    return $c.Bitmap
}
if (Write-IfNeeded (New-SymbioteTendrils) (Join-Path $ImagesDir 'cards\symbiote_tendrils.png')) { $made++ }

# Character select background (1920x1080): night city skyline, a big web, and the hero large on the right.
function New-CharSelectBackground([int]$w = 1920, [int]$h = 1080) {
    $c = New-Canvas $w $h; $g = $c.Graphics
    Fill-Gradient $g $w $h ([System.Drawing.Color]::FromArgb(255, 30, 22, 70)) ([System.Drawing.Color]::FromArgb(255, 6, 8, 20))
    # Moon
    $moon = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 255, 245, 220)); $g.FillEllipse($moon, 1180, 90, 300, 300); $moon.Dispose()
    $moon = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 245, 238, 215)); $g.FillEllipse($moon, 1220, 130, 220, 220); $moon.Dispose()
    # Skyline: rows of dark buildings with lit windows (fixed seed so the image is the same every time).
    $rng = New-Object System.Random 7
    foreach ($layer in 0, 1) {
        $shade = if ($layer -eq 0) { 32 } else { 16 }
        $bb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, $shade, $shade, ($shade + 18)))
        $x = -20
        while ($x -lt $w) {
            $bw = $rng.Next(90, 200); $bh = $rng.Next(260, 620) - $layer * 120
            $top = $h - $bh
            $g.FillRectangle($bb, $x, $top, $bw, $bh)
            $lit = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb((140 - $layer * 50), 255, 210, 110))
            for ($wy = $top + 20; $wy -lt $h - 20; $wy += 34) { for ($wx = $x + 14; $wx -lt $x + $bw - 20; $wx += 30) {
                if ($rng.NextDouble() -lt 0.35) { $g.FillRectangle($lit, $wx, $wy, 12, 16) } } }
            $lit.Dispose()
            $x += $bw + $rng.Next(4, 30)
        }
        $bb.Dispose()
    }
    # Big web anchored in the top-left corner.
    Draw-Web $g 0 0 1100 ([System.Drawing.Color]::FromArgb(120, 235, 235, 245)) 2.5 10 10
    # The hero, large, on the right.
    $fig = New-CombatFigure
    $g.DrawImage($fig, 1180, 150, 600, 877)
    $fig.Dispose(); $g.Dispose()
    return $c.Bitmap
}
if (Write-IfNeeded (New-CharSelectBackground) (Join-Path $ImagesDir 'charui\char_select_bg.png')) { $made++ }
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
