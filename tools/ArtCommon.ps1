# Shared helpers for the art scripts. Dot-source this file; don't run it directly.
Add-Type -AssemblyName System.Drawing

$script:RepoRoot  = Split-Path -Parent $PSScriptRoot
$script:ImagesDir = Join-Path $RepoRoot 'Spiderman\images'
$script:CodeDir   = Join-Path $RepoRoot 'SpidermanCode'

# "ThwipKick" -> "thwip_kick" (matches how the game builds Id.Entry for image file names)
function ConvertTo-SnakeName([string]$name) {
    return ([regex]::Replace($name, '(?<=[a-z0-9])([A-Z])', '_$1')).ToLowerInvariant()
}

# "thwip_kick" -> "Thwip Kick"
function ConvertTo-TitleText([string]$snake) {
    return (($snake -split '_') | Where-Object { $_ } | ForEach-Object { $_.Substring(0,1).ToUpper() + $_.Substring(1) }) -join ' '
}

# Concrete cards/relics/powers in a code folder: classes deriving from a Spiderman* base class
# (e.g. ": SpidermanCard(" or ": SpidermanPower"). Skips the abstract bases and helper classes.
function Get-ModClassNames([string]$folder) {
    Get-ChildItem (Join-Path $CodeDir $folder) -Filter *.cs |
        Where-Object { $src = Get-Content $_.FullName -Raw; $src -notmatch 'public abstract class' -and $src -match ':\s*Spiderman\w+\b' } |
        ForEach-Object { $_.BaseName }
}

function New-Canvas([int]$w, [int]$h) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode     = 'AntiAlias'
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode   = 'HighQuality'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    return @{ Bitmap = $bmp; Graphics = $g }
}

function Save-Png($bmp, [string]$path) {
    $dir = Split-Path -Parent $path
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
}

# Scale an image to exactly w x h, cropping the overflow from the centre ("cover").
function Resize-Cover($src, [int]$w, [int]$h) {
    $c = New-Canvas $w $h
    $scale = [Math]::Max($w / $src.Width, $h / $src.Height)
    $dw = $src.Width * $scale; $dh = $src.Height * $scale
    $c.Graphics.DrawImage($src, [float](($w - $dw) / 2), [float](($h - $dh) / 2), [float]$dw, [float]$dh)
    $c.Graphics.Dispose()
    return $c.Bitmap
}

# Scale an image to fit inside w x h, keeping transparency around it ("contain").
function Resize-Contain($src, [int]$w, [int]$h) {
    $c = New-Canvas $w $h
    $scale = [Math]::Min($w / $src.Width, $h / $src.Height)
    $dw = $src.Width * $scale; $dh = $src.Height * $scale
    $c.Graphics.DrawImage($src, [float](($w - $dw) / 2), [float](($h - $dh) / 2), [float]$dw, [float]$dh)
    $c.Graphics.Dispose()
    return $c.Bitmap
}

# Relic outlines are a white silhouette slightly larger than the icon. Built from the icon's alpha.
function New-Outline($icon, [int]$thickness = 3) {
    $w = $icon.Width; $h = $icon.Height
    $mask = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for ($y = 0; $y -lt $h; $y++) { for ($x = 0; $x -lt $w; $x++) {
        if ($icon.GetPixel($x, $y).A -gt 40) { $mask.SetPixel($x, $y, [System.Drawing.Color]::White) }
    } }
    $c = New-Canvas $w $h
    for ($dx = -$thickness; $dx -le $thickness; $dx++) { for ($dy = -$thickness; $dy -le $thickness; $dy++) {
        if ($dx * $dx + $dy * $dy -le $thickness * $thickness) { $c.Graphics.DrawImage($mask, $dx, $dy, $w, $h) }
    } }
    $c.Graphics.Dispose(); $mask.Dispose()
    return $c.Bitmap
}
