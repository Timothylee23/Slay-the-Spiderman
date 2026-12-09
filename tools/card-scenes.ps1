# One original illustrated scene per card. Dot-sourced by make-placeholder-art.ps1 after its helpers
# (Draw-Web, Draw-Spider) are defined. Every scene draws on a 1000x760 canvas; the caller scales it
# down for the small portrait. Nothing here copies existing artwork: it is all simple drawn shapes.

# ---------- basics ----------
function P([double]$x, [double]$y) { New-Object System.Drawing.PointF ([float]$x), ([float]$y) }
function C([int]$a, [int]$r, [int]$gr, [int]$b) { [System.Drawing.Color]::FromArgb($a, $r, $gr, $b) }
function WithAlpha($col, [int]$a) { [System.Drawing.Color]::FromArgb($a, $col.R, $col.G, $col.B) }
function New-Brush($col) { New-Object System.Drawing.SolidBrush $col }
function New-RoundPen($col, [double]$w) {
    $p = New-Object System.Drawing.Pen $col, ([float]$w)
    $p.StartCap = 'Round'; $p.EndCap = 'Round'; $p.LineJoin = 'Round'; return $p
}
function New-RoundRect([double]$x, [double]$y, [double]$w, [double]$h, [double]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $d = [float](2 * $r)
    $p.AddArc([float]$x, [float]$y, $d, $d, 180, 90)
    $p.AddArc([float]($x + $w - 2 * $r), [float]$y, $d, $d, 270, 90)
    $p.AddArc([float]($x + $w - 2 * $r), [float]($y + $h - 2 * $r), $d, $d, 0, 90)
    $p.AddArc([float]$x, [float]($y + $h - 2 * $r), $d, $d, 90, 90)
    $p.CloseFigure(); return $p
}
function Fill-Outlined($g, $path, $fill, $ink, [double]$w = 8) {
    $b = New-Brush $fill; $g.FillPath($b, $path); $b.Dispose()
    if ($ink) { $pen = New-RoundPen $ink $w; $g.DrawPath($pen, $path); $pen.Dispose() }
}
function Push-Transform($g, [double]$x, [double]$y, [double]$rot = 0, [double]$s = 1) {
    $state = $g.Save(); $g.TranslateTransform([float]$x, [float]$y); $g.RotateTransform([float]$rot); $g.ScaleTransform([float]$s, [float]$s); return $state
}

# ---------- palette ----------
$Suit  = C 255 205 32 42
$Panel = C 255 30 60 165
$Ink   = C 255 14 14 22
$Snow  = C 255 245 245 250
$WebW  = C 255 235 238 245
$Gold  = C 255 245 190 50
$Sym   = C 255 26 26 32
$SymP  = C 255 48 48 60

# ---------- backdrops ----------
function Draw-Backdrop($g, $c1, $c2, [double]$angle = 70) {
    $rect = New-Object System.Drawing.Rectangle 0, 0, 1000, 760
    $br = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, $c1, $c2, ([float]$angle)
    $g.FillRectangle($br, $rect); $br.Dispose()
}
function Draw-Glow($g, [double]$cx, [double]$cy, [double]$r, $col) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse([float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r))
    $br = New-Object System.Drawing.Drawing2D.PathGradientBrush $path
    $br.CenterColor = $col; $br.SurroundColors = [System.Drawing.Color[]]@((WithAlpha $col 0))
    $g.FillPath($br, $path); $br.Dispose(); $path.Dispose()
}
function Draw-Skyline($g, [int]$seed, $col, $winCol, [int]$maxH = 330, [double]$baseY = 760) {
    $rnd = [System.Random]::new($seed); $x = -10.0
    $br = New-Brush $col; $wb = New-Brush $winCol
    while ($x -lt 1010) {
        $bw = $rnd.Next(70, 150); $bh = $rnd.Next([int]($maxH * 0.4), $maxH)
        $g.FillRectangle($br, [float]$x, [float]($baseY - $bh), [float]$bw, [float]($bh + 2))
        for ($wy = $baseY - $bh + 22; $wy -lt $baseY - 26; $wy += 36) {
            for ($wx = $x + 14; $wx -lt $x + $bw - 22; $wx += 28) {
                if ($rnd.NextDouble() -lt 0.33) { $g.FillRectangle($wb, [float]$wx, [float]$wy, 12, 18) }
            }
        }
        $x += $bw + $rnd.Next(4, 22)
    }
    $br.Dispose(); $wb.Dispose()
}
function Draw-Bricks($g, $col, $mortar) {
    $g.Clear($mortar); $br = New-Brush $col
    for ($row = 0; $row -lt 20; $row++) {
        $off = if ($row % 2) { -60 } else { 0 }
        for ($x = $off; $x -lt 1000; $x += 124) { $g.FillRectangle($br, [float]$x, [float]($row * 44), 118, 38) }
    }
    $br.Dispose()
}
function Draw-SpeedLines($g, [int]$seed, [double]$angle, $col, [int]$count = 26, [double]$w = 5) {
    $rnd = [System.Random]::new($seed); $pen = New-RoundPen $col $w
    $dx = [Math]::Cos($angle * [Math]::PI / 180); $dy = [Math]::Sin($angle * [Math]::PI / 180)
    for ($i = 0; $i -lt $count; $i++) {
        $x = $rnd.Next(-100, 1000); $y = $rnd.Next(0, 760); $len = $rnd.Next(120, 420)
        $g.DrawLine($pen, [float]$x, [float]$y, [float]($x + $dx * $len), [float]($y + $dy * $len))
    }
    $pen.Dispose()
}
function Draw-Burst($g, [double]$cx, [double]$cy, [double]$ro, [double]$ri, [int]$n, $col, [double]$rot = 0, $ink = $null) {
    $pts = for ($i = 0; $i -lt 2 * $n; $i++) {
        $r = if ($i % 2) { $ri } else { $ro }; $a = [Math]::PI * $i / $n + $rot * [Math]::PI / 180
        P ($cx + $r * [Math]::Cos($a)) ($cy + $r * [Math]::Sin($a))
    }
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath; $path.AddPolygon([System.Drawing.PointF[]]$pts)
    Fill-Outlined $g $path $col $ink 6; $path.Dispose()
}
function Draw-RadialLines($g, [double]$cx, [double]$cy, [double]$r1, [double]$r2, [int]$n, $col, [double]$w = 6) {
    $pen = New-RoundPen $col $w
    for ($i = 0; $i -lt $n; $i++) {
        $a = 2 * [Math]::PI * $i / $n + 0.2
        $g.DrawLine($pen, [float]($cx + $r1 * [Math]::Cos($a)), [float]($cy + $r1 * [Math]::Sin($a)), [float]($cx + $r2 * [Math]::Cos($a)), [float]($cy + $r2 * [Math]::Sin($a)))
    }
    $pen.Dispose()
}

# ---------- web pieces ----------
function Draw-WebLine($g, [double]$x1, [double]$y1, [double]$x2, [double]$y2, [double]$w = 5, $col = $WebW) {
    $pen = New-RoundPen $col $w; $g.DrawLine($pen, [float]$x1, [float]$y1, [float]$x2, [float]$y2); $pen.Dispose()
}
function Draw-Splat($g, [double]$cx, [double]$cy, [double]$r, [int]$seed, $col = $WebW) {
    $rnd = [System.Random]::new($seed)
    $pen = New-RoundPen $col ([Math]::Max(2, $r / 22))
    for ($i = 0; $i -lt 11; $i++) {
        $a = 2 * [Math]::PI * $i / 11 + $rnd.NextDouble() * 0.4; $len = $r * (0.75 + $rnd.NextDouble() * 0.35)
        $ex = $cx + $len * [Math]::Cos($a); $ey = $cy + $len * [Math]::Sin($a)
        $g.DrawLine($pen, [float]$cx, [float]$cy, [float]$ex, [float]$ey)
        $g.DrawLine($pen, [float]$ex, [float]$ey, [float]($ex + $r * 0.15 * [Math]::Cos($a + 0.7)), [float]($ey + $r * 0.15 * [Math]::Sin($a + 0.7)))
    }
    $pen.Dispose()
    Draw-Web $g ([float]$cx) ([float]$cy) ([float]($r * 0.7)) (WithAlpha $col 190) ([float][Math]::Max(1.5, $r / 45)) 11 3
    $pts = for ($i = 0; $i -lt 14; $i++) { $a = 2 * [Math]::PI * $i / 14; $rr = $r * (0.22 + $rnd.NextDouble() * 0.14); P ($cx + $rr * [Math]::Cos($a)) ($cy + $rr * [Math]::Sin($a)) }
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath; $path.AddClosedCurve([System.Drawing.PointF[]]$pts, 0.5)
    Fill-Outlined $g $path $col $null; $path.Dispose()
}
function Draw-WebDisc($g, [double]$cx, [double]$cy, [double]$r, $fill, $line) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath; $path.AddEllipse([float]($cx - $r), [float]($cy - $r), [float](2 * $r), [float](2 * $r))
    $b = New-Brush $fill; $g.FillPath($b, $path); $b.Dispose()
    Draw-Web $g ([float]$cx) ([float]$cy) ([float]$r) $line ([float]($r / 90)) 14 7
}
function Draw-Net($g, [double]$top, [double]$sag, $col) {
    $pen = New-RoundPen $col 5
    for ($j = 0; $j -lt 6; $j++) {
        $pts = for ($x = -20; $x -le 1020; $x += 40) { P $x ($top + $j * 45 + $sag * [Math]::Sin([Math]::PI * $x / 1000)) }
        $g.DrawCurve($pen, [System.Drawing.PointF[]]$pts)
    }
    for ($x = 0; $x -le 1000; $x += 60) {
        $y0 = $top + $sag * [Math]::Sin([Math]::PI * $x / 1000)
        $g.DrawLine($pen, [float]$x, [float]$y0, [float]$x, [float]($y0 + 225))
    }
    $pen.Dispose()
}

# ---------- characters and props ----------
# Joint positions per pose (x1,y1 shoulder/hip -> x2,y2 elbow/knee -> x3,y3 hand/foot), origin at the pelvis.
$HeroPoses = @{
    stand  = @{ Arms = @(@(24, -110, 52, -55, 58, 0), @(-24, -110, -52, -55, -58, 0));      Legs = @(@(16, 0, 30, 62, 36, 128), @(-16, 0, -30, 62, -36, 128)) }
    swing  = @{ Arms = @(@(24, -110, 48, -165, 56, -225), @(-24, -110, -62, -80, -78, -36)); Legs = @(@(16, 0, 46, 52, 34, 112), @(-16, 0, -44, 42, -88, 62)) }
    kick   = @{ Arms = @(@(24, -110, 58, -122, 92, -138), @(-24, -110, -56, -88, -84, -58)); Legs = @(@(16, 0, 92, -10, 172, -22), @(-16, 0, -22, 62, -34, 124)) }
    crouch = @{ Arms = @(@(24, -105, 64, -62, 104, -42), @(-24, -105, -60, -66, -94, -26)); Legs = @(@(16, 0, 74, 18, 70, 84), @(-16, 0, -70, 20, -68, 84)) }
    punch  = @{ Arms = @(@(24, -110, 84, -112, 150, -114), @(-24, -110, -46, -78, -18, -60)); Legs = @(@(16, 0, 44, 58, 76, 116), @(-16, 0, -34, 58, -66, 116)) }
    shoot  = @{ Arms = @(@(24, -110, 80, -138, 140, -160), @(-24, -110, -52, -60, -54, -8));  Legs = @(@(16, 0, 40, 60, 52, 124), @(-16, 0, -38, 60, -56, 124)) }
    wave   = @{ Arms = @(@(24, -110, 62, -150, 70, -205), @(-24, -110, -52, -55, -58, 0));    Legs = @(@(16, 0, 30, 62, 36, 128), @(-16, 0, -30, 62, -36, 128)) }
}

# Masked hero figure. Origin is the pelvis; at scale 1 it is about 330 px tall.
function Draw-Hero($g, [double]$x, [double]$y, [double]$s = 1, [double]$rot = 0, [string]$pose = 'stand',
                   $suit = $Suit, $panel = $Panel, $ink = $Ink, $emblem = $null, [int]$alpha = 255) {
    if ($alpha -lt 255) { $suit = WithAlpha $suit $alpha; $panel = WithAlpha $panel $alpha; $ink = WithAlpha $ink $alpha }
    if (-not $emblem) { $emblem = $ink }
    $st = Push-Transform $g $x $y $rot $s
    $p = $HeroPoses[$pose]
    $seg = { param($pts, $i, $w, $col) $pen = New-RoundPen $col $w; $g.DrawLine($pen, [float]$pts[$i], [float]$pts[$i + 1], [float]$pts[$i + 2], [float]$pts[$i + 3]); $pen.Dispose() }
    # Ink outline pass, then colour pass, so overlapping limbs merge into one silhouette.
    foreach ($pass in 0, 1) {
        $extra = if ($pass -eq 0) { 10 } else { 0 }
        foreach ($leg in $p.Legs) {
            & $seg $leg 0 (32 + $extra) $(if ($pass) { $panel } else { $ink })
            & $seg $leg 2 (30 + $extra) $(if ($pass) { $panel } else { $ink })
            if ($pass) {
                # Red boot on the last third of the shin.
                $bx = $leg[2] + ($leg[4] - $leg[2]) * 0.62; $by = $leg[3] + ($leg[5] - $leg[3]) * 0.62
                & $seg @($bx, $by, $leg[4], $leg[5]) 0 32 $suit
            }
        }
        $pen = New-RoundPen $(if ($pass) { $panel } else { $ink }) (64 + $extra); $g.DrawLine($pen, 0, -4, 0, -112); $pen.Dispose()
        if ($pass) { $pen = New-RoundPen $suit 44; $g.DrawLine($pen, 0, -10, 0, -112); $pen.Dispose() }
        foreach ($arm in $p.Arms) {
            & $seg $arm 0 (26 + $extra) $(if ($pass) { $suit } else { $ink })
            & $seg $arm 2 (24 + $extra) $(if ($pass) { $suit } else { $ink })
        }
    }
    Draw-Spider $g 0 -70 46 $emblem
    $head = New-Object System.Drawing.Drawing2D.GraphicsPath; $head.AddEllipse(-34, -200, 68, 86)
    Fill-Outlined $g $head $suit $ink 5
    $g.SetClip($head, [System.Drawing.Drawing2D.CombineMode]::Intersect)
    Draw-Web $g 0 -160 70 (WithAlpha $ink ([int]($alpha * 0.6))) 1.5 12 5
    $g.Restore($st); $st = Push-Transform $g $x $y $rot $s
    foreach ($side in -1, 1) {
        $pt = { param([double]$dx, [double]$dy) P ($side * $dx) (-158 + $dy) }
        $eye = New-Object System.Drawing.Drawing2D.GraphicsPath
        $eye.AddBezier((& $pt 5 6), (& $pt 9 -13), (& $pt 28 -17), (& $pt 28 -4))
        $eye.AddBezier((& $pt 28 -4), (& $pt 28 11), (& $pt 15 18), (& $pt 5 6))
        Fill-Outlined $g $eye (WithAlpha $Snow $alpha) $ink 4
    }
    $g.Restore($st)
}

# Gloved fist pointing right (rotate to aim). At scale 1 it is about 410 px long including the forearm.
function Draw-Fist($g, [double]$x, [double]$y, [double]$s = 1, [double]$rot = 0, $glove = $Suit, $ink = $Ink) {
    $st = Push-Transform $g $x $y $rot $s
    $fore = New-RoundRect -300 -58 230 116 30; Fill-Outlined $g $fore $glove $ink 9
    $pen = New-RoundPen (WithAlpha $ink 120) 3
    foreach ($ly in -30, 0, 30) { $g.DrawLine($pen, -290, [float]$ly, -80, [float]($ly * 0.8)) }
    $pen.Dispose()
    $shooter = New-RoundRect -112 -64 26 128 8; Fill-Outlined $g $shooter (C 255 170 175 185) $ink 6
    $palm = New-RoundRect -96 -88 160 176 42; Fill-Outlined $g $palm $glove $ink 9
    for ($i = 0; $i -lt 4; $i++) { $f = New-RoundRect 22 (-88 + $i * 44) 92 44 20; Fill-Outlined $g $f $glove $ink 8 }
    $thumb = New-RoundRect -64 22 112 42 20; Fill-Outlined $g $thumb $glove $ink 8
    $g.Restore($st)
}

# Horned shadow monster: the enemies of the card art. Origin at its centre, about 260 px wide.
function Draw-Monster($g, [double]$x, [double]$y, [double]$s = 1, [double]$rot = 0, $body = (C 255 92 40 120), $eyes = (C 255 255 220 60)) {
    $st = Push-Transform $g $x $y $rot $s
    foreach ($side in -1, 1) {
        $horn = New-Object System.Drawing.Drawing2D.GraphicsPath
        $horn.AddPolygon([System.Drawing.PointF[]]@((P ($side * 95) -60), (P ($side * 150) -175), (P ($side * 40) -98)))
        Fill-Outlined $g $horn (C 255 230 225 210) $Ink 7
    }
    $b = New-Object System.Drawing.Drawing2D.GraphicsPath; $b.AddEllipse(-130, -110, 260, 230); Fill-Outlined $g $b $body $Ink 9
    foreach ($side in -1, 1) {
        $e = New-Object System.Drawing.Drawing2D.GraphicsPath
        $e.AddPolygon([System.Drawing.PointF[]]@((P ($side * 18) -30), (P ($side * 78) -52), (P ($side * 70) -12)))
        Fill-Outlined $g $e $eyes $Ink 5
    }
    $teeth = for ($i = 0; $i -le 8; $i++) { P (-62 + $i * 15.5) $(if ($i % 2) { 62 } else { 34 }) }
    $m = New-Object System.Drawing.Drawing2D.GraphicsPath; $m.AddPolygon([System.Drawing.PointF[]]$teeth); Fill-Outlined $g $m $Snow $Ink 5
    $g.Restore($st)
}

# A villain wrapped in web, hanging from a strand.
function Draw-Cocoon($g, [double]$x, [double]$y, [double]$s = 1, [double]$rot = 0) {
    $st = Push-Transform $g $x $y $rot $s
    Draw-WebLine $g 0 -185 0 -1400 6
    $body = New-Object System.Drawing.Drawing2D.GraphicsPath; $body.AddEllipse(-115, -190, 230, 390)
    Fill-Outlined $g $body (C 255 232 232 238) (C 255 120 120 135) 8
    $g.SetClip($body, [System.Drawing.Drawing2D.CombineMode]::Intersect)
    $pen = New-RoundPen (C 255 160 160 175) 6
    for ($i = -6; $i -le 6; $i++) { $g.DrawBezier($pen, (P -140 ($i * 36 - 30)), (P -40 ($i * 36 + 20)), (P 40 ($i * 36 + 10)), (P 140 ($i * 36 + 50))) }
    $pen.Dispose()
    $g.Restore($st); $st = Push-Transform $g $x $y $rot $s
    $slit = New-Object System.Drawing.Drawing2D.GraphicsPath; $slit.AddEllipse(-70, -130, 140, 56); Fill-Outlined $g $slit (C 255 40 20 50) $null
    foreach ($side in -1, 1) {
        $e = New-Object System.Drawing.Drawing2D.GraphicsPath
        $e.AddPolygon([System.Drawing.PointF[]]@((P ($side * 8) -104), (P ($side * 52) -118), (P ($side * 46) -92)))
        Fill-Outlined $g $e (C 255 255 220 60) $null
    }
    $g.Restore($st)
}

# Big masked face, for close-ups. Origin at the face centre; about 300 x 380 at scale 1.
function Draw-Mask($g, [double]$x, [double]$y, [double]$s = 1, [double]$rot = 0, $suit = $Suit, $ink = $Ink) {
    $st = Push-Transform $g $x $y $rot $s
    $head = New-Object System.Drawing.Drawing2D.GraphicsPath; $head.AddEllipse(-150, -190, 300, 380)
    $b = New-Brush $suit; $g.FillPath($b, $head); $b.Dispose()
    $g.SetClip($head, [System.Drawing.Drawing2D.CombineMode]::Intersect)
    Draw-Web $g 0 -10 420 (WithAlpha $ink 150) 3 14 8
    $g.Restore($st); $st = Push-Transform $g $x $y $rot $s
    $pen = New-RoundPen $ink 10; $g.DrawPath($pen, $head); $pen.Dispose()
    foreach ($side in -1, 1) {
        $pt = { param([double]$dx, [double]$dy) P ($side * $dx * 4.4) (-10 + $dy * 4.4) }
        $eye = New-Object System.Drawing.Drawing2D.GraphicsPath
        $eye.AddBezier((& $pt 5 6), (& $pt 9 -13), (& $pt 28 -17), (& $pt 28 -4))
        $eye.AddBezier((& $pt 28 -4), (& $pt 28 11), (& $pt 15 18), (& $pt 5 6))
        Fill-Outlined $g $eye $Snow $ink 14
    }
    $g.Restore($st)
}

# Jagged "danger" lines radiating from a point.
function Draw-SenseLines($g, [double]$cx, [double]$cy, [double]$r1, [double]$r2, [int]$n, $col, [double]$w = 8) {
    $pen = New-RoundPen $col $w
    for ($k = 0; $k -lt $n; $k++) {
        $a = 2 * [Math]::PI * $k / $n - [Math]::PI / 2
        $ux = [Math]::Cos($a); $uy = [Math]::Sin($a); $nx = -$uy; $ny = $ux
        $pts = for ($i = 0; $i -le 5; $i++) {
            $r = $r1 + ($r2 - $r1) * $i / 5; $off = if ($i % 2) { 16 } else { -16 }
            P ($cx + $ux * $r + $nx * $off) ($cy + $uy * $r + $ny * $off)
        }
        $g.DrawLines($pen, [System.Drawing.PointF[]]$pts)
    }
    $pen.Dispose()
}

function Draw-Bubble($g, [double]$cx, [double]$cy, [double]$w, [double]$h, [string]$text, [double]$tailX, [double]$tailY) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse([float]($cx - $w / 2), [float]($cy - $h / 2), [float]$w, [float]$h)
    $tail = New-Object System.Drawing.Drawing2D.GraphicsPath
    $tail.AddPolygon([System.Drawing.PointF[]]@((P ($cx - $w * 0.12) ($cy + $h * 0.3)), (P $tailX $tailY), (P ($cx + $w * 0.05) ($cy + $h * 0.42))))
    Fill-Outlined $g $tail $Snow $Ink 8; Fill-Outlined $g $path $Snow $Ink 8
    $b = New-Brush $Snow; $g.FillPolygon($b, [System.Drawing.PointF[]]@((P ($cx - $w * 0.1) ($cy + $h * 0.28)), (P ($cx + $w * 0.03) ($cy + $h * 0.38)), (P $cx $cy))); $b.Dispose()
    $font = New-Object System.Drawing.Font 'Arial Black', ([float]($h * 0.42)), ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
    $fmt = New-Object System.Drawing.StringFormat; $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
    $tb = New-Brush $Ink
    $g.DrawString($text, $font, $tb, (New-Object System.Drawing.RectangleF ([float]($cx - $w / 2)), ([float]($cy - $h / 2)), ([float]$w), ([float]$h)), $fmt)
    $tb.Dispose(); $font.Dispose(); $fmt.Dispose()
}

function Draw-Car($g, [double]$x, [double]$y, [double]$s = 1, [double]$rot = 0, $paint = (C 255 40 150 210)) {
    $st = Push-Transform $g $x $y $rot $s
    $cab = New-Object System.Drawing.Drawing2D.GraphicsPath
    $cab.AddPolygon([System.Drawing.PointF[]]@((P -130 -20), (P -80 -100), (P 90 -100), (P 150 -20)))
    Fill-Outlined $g $cab $paint $Ink 9
    foreach ($wx in @(@(-100, -10), @(15, 120))) {
        $win = New-Object System.Drawing.Drawing2D.GraphicsPath
        $win.AddPolygon([System.Drawing.PointF[]]@((P ($wx[0] + 4) -28), (P ($wx[0] + 32) -82), (P ($wx[1] - 10) -82), (P ($wx[1] + 12) -28)))
        Fill-Outlined $g $win (C 255 190 225 245) $Ink 6
    }
    $body = New-RoundRect -220 -30 440 100 30; Fill-Outlined $g $body $paint $Ink 9
    $lamp = New-RoundRect 190 -14 30 24 8; Fill-Outlined $g $lamp (C 255 255 240 150) $Ink 4
    foreach ($wx in -125, 125) {
        $wh = New-Object System.Drawing.Drawing2D.GraphicsPath; $wh.AddEllipse([float]($wx - 48), 22, 96, 96); Fill-Outlined $g $wh (C 255 30 30 35) $Ink 6
        $hub = New-Object System.Drawing.Drawing2D.GraphicsPath; $hub.AddEllipse([float]($wx - 20), 50, 40, 40); Fill-Outlined $g $hub (C 255 180 180 190) $null
    }
    $g.Restore($st)
}

function Draw-Heart($g, [double]$x, [double]$y, [double]$s, $col) {
    $st = Push-Transform $g $x $y 0 $s
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddBezier((P 0 70), (P -170 -30), (P -110 -180), (P 0 -90))
    $path.AddBezier((P 0 -90), (P 110 -180), (P 170 -30), (P 0 70))
    Fill-Outlined $g $path $col $Ink 9
    $g.Restore($st)
}

function Draw-Bolt($g, [double]$x, [double]$y, [double]$s, [double]$rot, $col) {
    $st = Push-Transform $g $x $y $rot $s
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddPolygon([System.Drawing.PointF[]]@((P 30 -140), (P -60 15), (P -5 15), (P -35 140), (P 65 -25), (P 10 -25), (P 50 -140)))
    Fill-Outlined $g $path $col $Ink 7
    $g.Restore($st)
}

function Draw-Arrow($g, [double]$x, [double]$y, [double]$len, [double]$rot, $col, [double]$w = 40) {
    $st = Push-Transform $g $x $y $rot 1
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddPolygon([System.Drawing.PointF[]]@((P 0 (-$w / 2)), (P ($len - $w * 1.4) (-$w / 2)), (P ($len - $w * 1.4) (-$w * 1.2)), (P $len 0),
        (P ($len - $w * 1.4) ($w * 1.2)), (P ($len - $w * 1.4) ($w / 2)), (P 0 ($w / 2))))
    Fill-Outlined $g $path $col $Ink 6
    $g.Restore($st)
}

function Draw-Gadget($g, [double]$x, [double]$y, [double]$s, [double]$rot) {
    $st = Push-Transform $g $x $y $rot $s
    $arm = New-RoundRect -420 -80 520 160 60; Fill-Outlined $g $arm $Suit $Ink 9
    $band = New-RoundRect -120 -110 220 220 30; Fill-Outlined $g $band (C 255 175 182 195) $Ink 9
    $plate = New-RoundRect -80 -70 140 140 20; Fill-Outlined $g $plate (C 255 120 128 140) $Ink 6
    foreach ($cy in -40, 0, 40) {
        $cart = New-Object System.Drawing.Drawing2D.GraphicsPath; $cart.AddEllipse(-40, [float]($cy - 15), 30, 30); Fill-Outlined $g $cart (C 255 230 50 60) $Ink 4
    }
    $btn = New-Object System.Drawing.Drawing2D.GraphicsPath; $btn.AddEllipse(10, -22, 44, 44); Fill-Outlined $g $btn (C 255 80 220 255) $Ink 5
    $g.Restore($st)
}

function Draw-Portal($g, [double]$cx, [double]$cy, [double]$rx, [double]$ry, $outer, $inner) {
    Draw-Glow $g $cx $cy ($rx * 1.5) (WithAlpha $outer 160)
    for ($i = 0; $i -lt 6; $i++) {
        $t = $i / 5.0; $k = 1 - $t * 0.55
        $col = C 255 ([int]($outer.R + ($inner.R - $outer.R) * $t)) ([int]($outer.G + ($inner.G - $outer.G) * $t)) ([int]($outer.B + ($inner.B - $outer.B) * $t))
        $b = New-Brush $col; $g.FillEllipse($b, [float]($cx - $rx * $k), [float]($cy - $ry * $k), [float](2 * $rx * $k), [float](2 * $ry * $k)); $b.Dispose()
    }
}

function Draw-Tendrils($g, [double]$cx, [double]$cy, [int]$n, [double]$len, [int]$seed, $col = $Sym) {
    $rnd = [System.Random]::new($seed)
    for ($i = 0; $i -lt $n; $i++) {
        $a = 2 * [Math]::PI * $i / $n + $rnd.NextDouble() * 0.5
        $l = $len * (0.7 + $rnd.NextDouble() * 0.5)
        $p1 = P $cx $cy
        $p2 = P ($cx + $l * 0.4 * [Math]::Cos($a + 0.6)) ($cy + $l * 0.4 * [Math]::Sin($a + 0.6))
        $p3 = P ($cx + $l * 0.7 * [Math]::Cos($a - 0.5)) ($cy + $l * 0.7 * [Math]::Sin($a - 0.5))
        $p4 = P ($cx + $l * [Math]::Cos($a)) ($cy + $l * [Math]::Sin($a))
        foreach ($w in 30, 18, 8) {
            $pen = New-RoundPen $(if ($w -eq 8) { $SymP } else { $col }) $w
            $g.DrawBezier($pen, $p1, $p2, $p3, $p4); $pen.Dispose()
        }
    }
}

function Draw-Ground($g, [double]$y, $col) { $b = New-Brush $col; $g.FillRectangle($b, -10, [float]$y, 1020, [float](770 - $y)); $b.Dispose() }

function Draw-Arc($g, [double]$x, [double]$y, [double]$w, [double]$h, [double]$start, [double]$sweep, $col, [double]$pw = 8, [switch]$Dashed) {
    $pen = New-RoundPen $col $pw; if ($Dashed) { $pen.DashStyle = 'Dash' }
    $g.DrawArc($pen, [float]$x, [float]$y, [float]$w, [float]$h, [float]$start, [float]$sweep); $pen.Dispose()
}

# ---------- the scenes ----------
$Night = C 255 14 18 48; $Dusk = C 255 120 50 110; $Sunset = C 255 245 130 60; $Sky = C 255 110 175 235
$Crimson = C 255 170 20 35; $Navy = C 255 18 30 90; $Purple = C 255 100 30 140; $Teal = C 255 20 130 140
$Building = C 255 22 24 45; $Lit = C 255 255 220 120

$CardScenes = @{
    # ---- basic ----
    'strike_spiderman' = { param($g)
        Draw-Backdrop $g (C 255 230 90 60) (C 255 70 20 60) 90
        Draw-Skyline $g 151 (C 255 60 20 45) (C 255 255 210 130) 260
        Draw-Burst $g 650 290 110 55 10 (C 255 255 230 90) 0 $Ink
        Draw-Monster $g 760 330 0.7 22
        Draw-Hero $g 430 420 1.15 -6 'punch' }
    'defend_spiderman' = { param($g)
        Draw-Backdrop $g (C 255 40 80 170) $Night
        Draw-WebDisc $g 500 400 330 (C 60 220 230 255) (C 200 235 240 255)
        Draw-Hero $g 500 470 1.05 0 'crouch' }
    'web_shot' = { param($g)
        Draw-Backdrop $g $Teal $Navy 20
        Draw-SpeedLines $g 3 0 (C 60 255 255 255) 22 4
        Draw-WebLine $g 300 470 770 310 7
        Draw-Splat $g 790 300 150 11
        Draw-Fist $g 300 480 0.85 -20 }

    # ---- common ----
    'thwip_kick' = { param($g)
        Draw-Backdrop $g $Sunset $Dusk 90
        Draw-Skyline $g 21 (C 255 70 30 70) (C 255 255 200 120) 300
        Draw-Burst $g 680 300 120 60 10 (C 255 255 240 120) 0 $Ink
        Draw-Hero $g 430 400 1.25 -12 'kick' }
    'web_swing' = { param($g)
        Draw-Backdrop $g $Night (C 255 60 40 110) 90
        Draw-Glow $g 820 140 140 (C 200 250 245 210)
        Draw-Skyline $g 7 $Building $Lit 380
        Draw-WebLine $g 560 240 760 -20 6
        Draw-Hero $g 470 430 1.05 18 'swing' }
    'dodge' = { param($g)
        Draw-Backdrop $g (C 255 60 120 200) $Navy 0
        Draw-SpeedLines $g 5 180 (C 70 255 255 255) 20 6
        Draw-Hero $g 380 450 1.0 -28 'crouch' -alpha 90
        Draw-Hero $g 470 450 1.0 -28 'crouch' -alpha 150
        Draw-Hero $g 580 450 1.0 -28 'crouch'
        Draw-Fist $g 960 200 0.6 160 (C 255 92 40 120) }
    'impact_webbing' = { param($g)
        Draw-Backdrop $g (C 255 30 50 120) (C 255 8 10 30) 110
        Draw-Splat $g 260 240 170 31; Draw-Splat $g 720 220 140 32; Draw-Splat $g 500 540 190 33 }
    'wisecrack' = { param($g)
        Draw-Backdrop $g (C 255 255 200 60) (C 255 230 110 40) 60
        Draw-RadialLines $g 300 500 120 900 24 (C 60 255 255 255) 14
        Draw-Mask $g 300 470 0.95 -12
        Draw-Bubble $g 700 230 420 260 'HA!' 470 360 }
    'web_uppercut' = { param($g)
        Draw-Backdrop $g (C 255 150 30 90) (C 255 30 10 40) 90
        Draw-Burst $g 500 170 180 90 11 (C 255 255 220 80) 0 $Ink
        Draw-Monster $g 520 150 0.55 18
        Draw-Fist $g 500 520 1.0 -80
        Draw-WebLine $g 470 640 430 760 5; Draw-WebLine $g 530 640 580 760 5 }
    'swinging_kick' = { param($g)
        Draw-Backdrop $g $Dusk (C 255 40 20 70) 90
        Draw-Skyline $g 44 (C 255 50 20 60) $Lit 260
        Draw-Arc $g 80 -280 840 760 25 130 (C 150 255 255 255) 10 -Dashed
        Draw-Monster $g 840 520 0.6 10; Draw-Monster $g 160 540 0.5 -10 (C 255 60 110 70)
        Draw-Hero $g 500 300 1.0 30 'kick' }
    'web_line' = { param($g)
        Draw-Backdrop $g (C 255 40 170 150) (C 255 10 50 70) 45
        Draw-WebLine $g -20 720 1020 60 7; Draw-WebLine $g -20 600 1020 -40 3 (C 140 255 255 255)
        Draw-Splat $g 860 160 110 41
        Draw-Spider $g 420 420 160 $Ink }
    'wall_crawl' = { param($g)
        Draw-Bricks $g (C 255 150 70 55) (C 255 90 45 40)
        Draw-Glow $g 500 380 380 (C 120 0 0 0)
        Draw-Hero $g 520 420 1.15 -90 'crouch' }
    'quick_jab' = { param($g)
        Draw-Backdrop $g (C 255 130 200 250) (C 255 40 90 170) 0
        Draw-SpeedLines $g 9 0 (C 120 255 255 255) 34 5
        Draw-Burst $g 820 380 110 60 9 (C 255 255 255 255) 10 $Ink
        Draw-Fist $g 600 390 0.8 0 }
    'web_barrage' = { param($g)
        Draw-Backdrop $g $Navy (C 255 5 8 25) 160
        foreach ($i in 0..5) { $y = 110 + $i * 110; Draw-WebLine $g -10 (380 + ($i - 2.5) * 40) (640 + ($i % 2) * 160) $y 4 (C 170 255 255 255) }
        foreach ($i in 0..5) { Draw-Splat $g (640 + ($i % 2) * 160) (110 + $i * 110) 70 (50 + $i) } }
    'spider_strike' = { param($g)
        Draw-Backdrop $g $Crimson (C 255 20 5 10) 135
        Draw-Spider $g 500 400 620 (C 80 0 0 0)
        $pen = New-RoundPen (C 255 255 240 200) 22
        foreach ($o in -90, 0, 90) { $g.DrawLine($pen, [float](260 + $o), 120, [float](760 + $o), 640) }
        $pen.Dispose()
        Draw-Splat $g 520 380 120 61 }
    'hey_ugly' = { param($g)
        Draw-Backdrop $g (C 255 255 230 90) (C 255 240 150 40) 90
        Draw-Monster $g 760 470 1.05 -6
        Draw-Bubble $g 340 220 460 280 'HEY!' 300 470
        Draw-Mask $g 210 600 0.55 10 }
    'safety_net' = { param($g)
        Draw-Backdrop $g $Sky (C 255 200 230 255) 90
        Draw-Skyline $g 13 (C 255 90 110 150) (C 255 230 240 255) 420
        Draw-Net $g 380 90 (C 255 250 250 255)
        Draw-Hero $g 500 200 0.8 -10 'wave' }
    'web_yank' = { param($g)
        Draw-Backdrop $g (C 255 240 140 40) (C 255 150 40 30) 0
        Draw-SpeedLines $g 14 180 (C 80 255 255 255) 18 5
        Draw-WebLine $g 330 420 690 400 8
        Draw-Monster $g 760 400 0.9 -18
        Draw-Arrow $g 640 600 260 180 (C 255 255 255 255) 36
        Draw-Hero $g 220 430 1.0 -14 'punch' }

    # ---- uncommon ----
    'web_zip' = { param($g)
        Draw-Backdrop $g (C 255 60 200 230) (C 255 20 70 140) 120
        Draw-Skyline $g 71 (C 255 20 50 100) (C 255 200 240 255) 330
        Draw-SpeedLines $g 72 -30 (C 110 255 255 255) 24 5
        Draw-WebLine $g 420 470 1010 20 6
        Draw-Hero $g 360 520 0.7 30 'shoot' }
    'spider_sense' = { param($g)
        Draw-Backdrop $g $Purple (C 255 20 5 40) 90
        Draw-Glow $g 500 380 380 (C 180 255 120 200)
        Draw-SenseLines $g 500 370 240 360 10 (C 255 255 240 120) 10
        Draw-Mask $g 500 380 0.75 0 }
    'car_toss' = { param($g)
        Draw-Backdrop $g (C 255 250 170 80) (C 255 170 60 80) 90
        Draw-Skyline $g 88 (C 255 100 40 70) (C 255 255 220 140) 280
        Draw-SpeedLines $g 89 155 (C 110 255 255 255) 16 6
        Draw-Car $g 560 280 1.05 -18
        Draw-Hero $g 230 520 0.85 -8 'shoot' }
    'web_cocoon' = { param($g)
        Draw-Backdrop $g (C 255 30 90 60) (C 255 5 25 20) 90
        Draw-Web $g 180 120 420 (C 70 255 255 255) 2 12 6
        Draw-Cocoon $g 500 400 0.95 4 }
    'amazing_combo' = { param($g)
        Draw-Backdrop $g (C 255 220 40 40) (C 255 60 10 20) 45
        Draw-Burst $g 250 230 110 60 9 (C 255 255 230 90) 0 $Ink
        Draw-Burst $g 760 260 110 60 9 (C 255 255 230 90) 20 $Ink
        Draw-Burst $g 500 560 130 70 9 (C 255 255 230 90) 10 $Ink
        Draw-Fist $g 160 270 0.6 -20; Draw-Fist $g 880 290 0.6 200; Draw-Fist $g 360 620 0.7 -10 }
    'web_trap' = { param($g)
        Draw-Backdrop $g (C 255 70 20 100) (C 255 10 5 25) 90
        Draw-Web $g 500 380 640 (C 230 240 240 255) 4 14 9
        Draw-Monster $g 500 400 0.75 8
        Draw-Spider $g 830 140 110 $Snow }
    'webbed_up' = { param($g)
        Draw-Backdrop $g (C 255 40 110 200) (C 255 10 20 60) 90
        Draw-Cocoon $g 260 460 0.55 -6
        Draw-Arrow $g 380 470 220 0 $Snow 36
        Draw-Cocoon $g 750 420 0.95 4 }
    'spider_slam' = { param($g)
        Draw-Backdrop $g (C 255 255 120 40) (C 255 130 20 20) 90
        Draw-Ground $g 620 (C 255 60 30 30)
        Draw-Burst $g 500 630 300 120 14 (C 255 255 230 100) 0 $Ink
        $pen = New-RoundPen $Ink 8
        foreach ($cx in -1, 1) { $g.DrawLines($pen, [System.Drawing.PointF[]]@((P 500 640), (P (500 + $cx * 120) 690), (P (500 + $cx * 170) 670), (P (500 + $cx * 300) 760))) }
        $pen.Dispose()
        Draw-Hero $g 510 330 1.0 175 'punch' }
    'acrobatic_flip' = { param($g)
        Draw-Backdrop $g $Sky (C 255 255 200 230) 90
        Draw-Arc $g 140 160 720 600 180 180 (C 200 255 255 255) 9 -Dashed
        Draw-Hero $g 220 600 0.55 -30 'crouch' -alpha 120
        Draw-Hero $g 500 260 0.9 170 'crouch'
        Draw-Hero $g 800 600 0.55 30 'crouch' -alpha 120 }
    'spider_agility' = { param($g)
        Draw-Backdrop $g $Teal (C 255 10 40 60) 0
        Draw-Hero $g 260 470 0.95 -20 'kick' -alpha 70
        Draw-Hero $g 420 450 0.95 -20 'kick' -alpha 140
        Draw-Hero $g 590 430 0.95 -20 'kick'
        Draw-Arrow $g 880 650 300 -90 (C 255 120 255 180) 44 }
    'spider_strength' = { param($g)
        Draw-Backdrop $g $Crimson (C 255 40 5 10) 90
        Draw-Glow $g 500 300 360 (C 200 255 160 60)
        Draw-Arrow $g 200 700 380 -90 (C 255 255 200 80) 50
        Draw-Arrow $g 800 700 380 -90 (C 255 255 200 80) 50
        Draw-Fist $g 500 640 1.05 -90 }
    'clever_gadget' = { param($g)
        Draw-Backdrop $g (C 255 40 160 110) (C 255 10 40 40) 45
        Draw-Glow $g 640 360 300 (C 200 120 240 255)
        Draw-Gadget $g 600 400 1.1 -15
        Draw-Bolt $g 830 200 0.9 15 (C 255 255 230 70) }
    'haymaker' = { param($g)
        Draw-Backdrop $g (C 255 120 10 20) (C 255 20 0 5) 0
        Draw-Burst $g 690 370 330 150 16 (C 255 255 200 60) 0 $Ink
        Draw-Monster $g 820 300 0.6 30
        Draw-Fist $g 430 400 1.6 -4 }
    'web_shield' = { param($g)
        Draw-Backdrop $g (C 255 50 90 190) (C 255 15 20 60) 0
        Draw-Hero $g 300 470 0.95 0 'shoot'
        Draw-WebDisc $g 620 380 280 (C 80 230 240 255) (C 255 240 245 255)
        Draw-Burst $g 920 260 70 35 8 (C 255 255 220 90) 0 $Ink }
    'swing_through' = { param($g)
        Draw-Backdrop $g (C 255 25 20 70) (C 255 110 40 90) 90
        Draw-Skyline $g 101 $Building $Lit 300
        Draw-Monster $g 220 600 0.5 -12; Draw-Monster $g 500 640 0.5 6 (C 255 60 110 70); Draw-Monster $g 790 600 0.5 14
        Draw-SpeedLines $g 102 0 (C 120 255 255 255) 14 5
        Draw-WebLine $g 540 300 600 -20 6
        Draw-Hero $g 500 360 0.9 -70 'kick' }
    'tangled' = { param($g)
        Draw-Backdrop $g (C 255 150 60 170) (C 255 30 10 50) 90
        Draw-Monster $g 500 400 1.3 0
        $rnd = [System.Random]::new(111)
        foreach ($i in 0..12) { Draw-WebLine $g ($rnd.Next(200, 400)) ($rnd.Next(150, 650)) ($rnd.Next(600, 800)) ($rnd.Next(150, 650)) 6 }
        Draw-Splat $g 820 640 80 112 }

    # ---- rare ----
    'great_power' = { param($g)
        Draw-Backdrop $g (C 255 240 180 60) (C 255 90 30 10) 90
        Draw-RadialLines $g 500 300 150 900 36 (C 90 255 255 220) 12
        Draw-Glow $g 500 300 300 (C 220 255 250 220)
        Draw-Spider $g 500 360 520 (C 60 80 20 0)
        Draw-Hero $g 500 470 1.15 0 'stand' }
    'maximum_spider' = { param($g)
        Draw-Backdrop $g (C 255 200 20 30) (C 255 10 0 5) 45
        Draw-RadialLines $g 500 380 120 900 40 (C 110 255 230 160) 8
        foreach ($b in @(@(170, 180), @(830, 170), @(150, 600), @(850, 610))) { Draw-Burst $g $b[0] $b[1] 120 60 10 (C 255 255 220 80) 0 $Ink }
        Draw-Hero $g 470 430 1.1 -18 'kick' }
    'mask_off' = { param($g)
        Draw-Backdrop $g (C 255 50 40 60) (C 255 10 8 15) 90
        Draw-Glow $g 500 360 330 (C 160 255 220 150)
        Draw-Mask $g 520 360 0.85 -28
        Draw-Fist $g 280 640 0.55 -50 }
    'spider_form' = { param($g)
        Draw-Backdrop $g (C 255 55 55 70) (C 255 5 5 8) 90
        Draw-Tendrils $g 500 360 12 520 121
        Draw-Hero $g 500 470 1.15 0 'stand' $Sym $SymP $(C 255 4 4 6) $Snow }
    'spider_verse' = { param($g)
        Draw-Backdrop $g (C 255 200 40 140) (C 255 30 10 70) 45
        Draw-Portal $g 220 330 150 220 (C 255 60 220 230) (C 255 20 20 60)
        Draw-Portal $g 780 330 150 220 (C 255 255 210 60) (C 255 60 20 20)
        Draw-Portal $g 500 300 170 240 (C 255 240 80 200) (C 255 30 10 60)
        Draw-Hero $g 220 400 0.55 0 'wave' (C 255 240 240 245) (C 255 230 60 150)
        Draw-Hero $g 780 400 0.55 0 'shoot' $Sym $SymP $(C 255 4 4 6) $Snow
        Draw-Hero $g 500 410 0.75 0 'stand' }
    'web_finisher' = { param($g)
        Draw-Backdrop $g $Navy (C 255 5 5 20) 90
        Draw-Burst $g 650 380 300 140 16 (C 255 255 220 80) 0 $Ink
        Draw-Cocoon $g 650 400 0.75 12
        Draw-Fist $g 330 420 1.15 -4 }
    'never_give_up' = { param($g)
        Draw-Backdrop $g (C 255 255 180 160) (C 255 150 60 100) 90
        Draw-Glow $g 500 230 260 (C 230 255 255 220)
        Draw-Heart $g 500 250 1.15 (C 255 235 50 80)
        Draw-Ground $g 640 (C 255 90 40 70)
        Draw-Hero $g 500 560 0.9 0 'crouch' }
    'iron_spider' = { param($g)
        Draw-Backdrop $g (C 255 140 20 20) (C 255 40 5 10) 90
        Draw-Glow $g 500 360 350 (C 170 255 200 80)
        foreach ($side in -1, 1) {
            foreach ($k in 0, 1) {
                $pen = New-RoundPen $Ink 26
                $pts = [System.Drawing.PointF[]]@((P 500 300), (P (500 + $side * (200 + $k * 70)) (180 + $k * 170)), (P (500 + $side * (330 + $k * 60)) (470 + $k * 150)))
                $g.DrawLines($pen, $pts); $pen.Dispose()
                $pen = New-RoundPen $Gold 14; $g.DrawLines($pen, $pts); $pen.Dispose()
            }
        }
        Draw-Hero $g 500 470 1.1 0 'stand' (C 255 190 20 30) $Gold $Ink $Gold }
    'web_storm' = { param($g)
        Draw-Backdrop $g (C 255 60 70 100) (C 255 10 12 25) 90
        $rnd = [System.Random]::new(131)
        foreach ($i in 0..14) { $x = $rnd.Next(0, 1000); Draw-WebLine $g $x -20 ($x - 140) 760 4 (C 170 240 240 255) }
        Draw-Bolt $g 250 260 1.0 10 (C 255 230 230 255); Draw-Bolt $g 760 300 0.8 -10 (C 255 230 230 255)
        Draw-Splat $g 200 620 110 132; Draw-Splat $g 520 560 140 133; Draw-Splat $g 840 640 100 134 }

    # ---- co-op ----
    'web_pull' = { param($g)
        Draw-Backdrop $g (C 255 40 160 170) (C 255 10 40 70) 0
        Draw-WebLine $g 680 300 340 380 7
        Draw-Hero $g 300 470 0.8 -25 'stand' (C 255 240 240 245) (C 255 30 130 160)
        Draw-Hero $g 720 460 1.0 10 'shoot'
        Draw-Arrow $g 560 620 220 180 $Snow 32 }
    'team_up' = { param($g)
        Draw-Backdrop $g (C 255 250 120 70) (C 255 70 30 100) 90
        Draw-Burst $g 500 300 110 60 10 (C 255 255 240 150) 0 $Ink
        Draw-Hero $g 340 480 1.0 8 'punch'
        Draw-Hero $g 660 480 1.0 -8 'punch' (C 255 30 30 40) (C 255 220 40 60) }
    'web_share' = { param($g)
        Draw-Backdrop $g (C 255 90 80 220) (C 255 20 15 60) 0
        Draw-WebLine $g 330 330 670 330 6
        Draw-Bolt $g 500 230 0.6 10 (C 255 255 230 70)
        Draw-Hero $g 250 480 0.9 0 'shoot'
        Draw-Hero $g 750 480 0.9 0 'wave' (C 255 240 240 245) (C 255 120 60 200) }
    'friendly_neighborhood' = { param($g)
        Draw-Backdrop $g (C 255 140 200 250) (C 255 255 230 190) 90
        Draw-Glow $g 820 140 160 (C 255 255 240 170)
        Draw-Skyline $g 141 (C 255 120 90 90) (C 255 250 240 200) 340
        $b = New-Brush (C 255 80 55 60); $g.FillRectangle($b, 340, 440, 320, 330); $b.Dispose()
        Draw-Hero $g 500 360 0.75 0 'wave' }
    'spider_team' = { param($g)
        Draw-Backdrop $g (C 255 40 30 90) (C 255 200 60 90) 90
        Draw-Glow $g 500 420 420 (C 150 255 230 200)
        Draw-Hero $g 170 500 0.75 -6 'wave' (C 255 240 240 245) (C 255 230 60 150)
        Draw-Hero $g 390 470 0.85 0 'stand' (C 255 30 30 40) (C 255 220 40 60)
        Draw-Hero $g 610 470 0.85 0 'stand'
        Draw-Hero $g 830 500 0.75 6 'shoot' (C 255 40 40 50) (C 255 240 200 40) }
    'web_bridge' = { param($g)
        Draw-Backdrop $g (C 255 100 170 230) (C 255 30 60 120) 90
        Draw-Skyline $g 161 (C 255 40 60 110) (C 255 220 235 255) 360
        Draw-Net $g 300 60 (C 255 245 245 255)
        Draw-Hero $g 230 240 0.8 0 'crouch'
        Draw-Hero $g 770 240 0.8 0 'crouch' (C 255 240 240 245) (C 255 30 130 160) }
    'tag_team' = { param($g)
        Draw-Backdrop $g (C 255 240 90 60) (C 255 60 20 80) 45
        Draw-Burst $g 780 320 150 75 11 (C 255 255 230 90) 0 $Ink
        Draw-Monster $g 820 300 0.6 20
        Draw-Hero $g 520 430 1.0 -10 'kick'
        Draw-Hero $g 200 460 0.8 0 'wave' (C 255 30 30 40) (C 255 220 40 60)
        Draw-Arrow $g 180 180 220 0 (C 255 255 220 90) 30 }
    'covering_fire' = { param($g)
        Draw-Backdrop $g (C 255 70 90 140) (C 255 15 20 40) 0
        foreach ($i in 0..4) { Draw-WebLine $g 230 330 (620 + ($i % 2) * 120) (100 + $i * 130) 4 (C 190 255 255 255) }
        foreach ($i in 0..4) { Draw-Splat $g (620 + ($i % 2) * 120) (100 + $i * 130) 60 (170 + $i) }
        Draw-Hero $g 200 470 0.85 0 'shoot'
        Draw-WebDisc $g 420 560 150 (C 70 230 240 255) (C 220 240 245 255)
        Draw-Hero $g 420 610 0.55 0 'crouch' (C 255 240 240 245) (C 255 230 60 150) }
    'swing_to_the_rescue' = { param($g)
        Draw-Backdrop $g (C 255 255 190 150) (C 255 200 80 110) 90
        Draw-Skyline $g 181 (C 255 140 70 90) (C 255 255 235 200) 300
        Draw-WebLine $g 520 200 640 -20 6
        Draw-Hero $g 470 400 0.9 20 'swing'
        Draw-Heart $g 760 230 0.55 (C 255 235 50 80)
        Draw-Hero $g 760 560 0.6 -10 'crouch' (C 255 240 240 245) (C 255 30 130 160) }
    'spider_sense_network' = { param($g)
        Draw-Backdrop $g (C 255 80 30 150) (C 255 15 5 40) 90
        $pen = New-RoundPen (C 200 255 240 120) 8; $pen.DashStyle = 'Dash'
        $g.DrawLine($pen, 230, 330, 500, 330); $g.DrawLine($pen, 500, 330, 770, 330); $pen.Dispose()
        foreach ($cx in 230, 500, 770) { Draw-Glow $g $cx 330 180 (C 150 255 120 200); Draw-SenseLines $g $cx 320 120 180 8 (C 255 255 240 120) 6 }
        Draw-Mask $g 230 330 0.32 0 (C 255 240 240 245)
        Draw-Mask $g 500 330 0.36 0
        Draw-Mask $g 770 330 0.32 0 (C 255 30 30 40) }
    'web_relay' = { param($g)
        Draw-Backdrop $g (C 255 30 170 140) (C 255 10 50 60) 0
        Draw-Hero $g 200 480 0.85 0 'shoot'
        Draw-WebLine $g 330 330 690 330 5
        foreach ($i in 0..2) {
            $card = New-RoundRect (430 + $i * 90) (230 + ($i % 2) * 30) 80 110 12
            Fill-Outlined $g $card (C 255 245 240 225) $Ink 6
        }
        Draw-Hero $g 800 480 0.85 0 'wave' (C 255 240 240 245) (C 255 120 60 200) }
    'rally_the_neighborhood' = { param($g)
        Draw-Backdrop $g (C 255 255 210 120) (C 255 220 90 60) 90
        Draw-RadialLines $g 500 250 100 900 30 (C 90 255 255 230) 12
        Draw-Skyline $g 191 (C 255 150 70 60) (C 255 255 240 200) 260
        Draw-Bolt $g 500 180 0.7 0 (C 255 255 240 90)
        Draw-Hero $g 250 520 0.7 0 'wave' (C 255 240 240 245) (C 255 230 60 150)
        Draw-Hero $g 500 520 0.8 0 'wave'
        Draw-Hero $g 750 520 0.7 0 'wave' (C 255 30 30 40) (C 255 220 40 60) }
    'team_finisher' = { param($g)
        Draw-Backdrop $g (C 255 170 20 40) (C 255 20 0 10) 90
        Draw-Burst $g 500 560 330 150 16 (C 255 255 220 80) 0 $Ink
        Draw-Monster $g 360 580 0.55 -10; Draw-Monster $g 640 580 0.55 10 (C 255 60 110 70)
        Draw-Hero $g 260 230 0.75 -150 'kick' (C 255 240 240 245) (C 255 30 130 160)
        Draw-Hero $g 500 200 0.8 180 'punch'
        Draw-Hero $g 740 230 0.75 150 'kick' (C 255 30 30 40) (C 255 220 40 60) }
}
