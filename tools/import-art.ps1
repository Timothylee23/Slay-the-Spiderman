# Imports your own pictures into the mod, resized and named the way the game expects.
#
# 1. Put images (png, jpg, jpeg, bmp or gif) in the art_source folder,
#    named after the card, relic or power. Any of these spellings work for Thwip Kick:
#      art_source\ThwipKick.png   art_source\thwip_kick.jpg
#    Character art: art_source\character.png (used for the select screen, icon and map marker).
# 2. Run:  powershell -ExecutionPolicy Bypass -File tools\import-art.ps1
# 3. Run:  dotnet build
#
# Card art is centre-cropped to fill the frame, so put the subject in the middle of your picture.
# Relic and power art is shrunk to fit; pictures with transparent backgrounds look best there.
. (Join-Path $PSScriptRoot 'ArtCommon.ps1')

$SourceDir = Join-Path $RepoRoot 'art_source'
if (-not (Test-Path $SourceDir)) {
    New-Item -ItemType Directory $SourceDir | Out-Null
    Write-Host "Created $SourceDir. Put your images there and run this again."
    exit 0
}

# Lowercase snake_case name -> kind of thing it is.
$targets = @{}
foreach ($cls in Get-ModClassNames 'Cards')  { $targets[(ConvertTo-SnakeName $cls)] = 'card' }
foreach ($cls in Get-ModClassNames 'Relics') { $targets[(ConvertTo-SnakeName $cls)] = 'relic' }
foreach ($cls in Get-ModClassNames 'Powers') { $targets[(ConvertTo-SnakeName $cls)] = 'power' }
$targets['character'] = 'character'

$imported = 0
$files = Get-ChildItem $SourceDir -File | Where-Object { $_.Extension -match '^\.(png|jpe?g|bmp|gif)$' }
foreach ($f in $files) {
    $key = ConvertTo-SnakeName $f.BaseName
    $key = $key -replace '[\s-]+', '_' -replace '__+', '_'
    if (-not $targets.ContainsKey($key)) {
        # Allow "webbed.png" for WebbedPower.
        if ($targets.ContainsKey("${key}_power")) { $key = "${key}_power" }
        else {
            Write-Warning "Skipping $($f.Name): no card, relic or power is named '$key'."
            continue
        }
    }
    $src = [System.Drawing.Image]::FromFile($f.FullName)
    try {
        switch ($targets[$key]) {
            'card' {
                $b = Resize-Cover $src 1000 760; Save-Png $b (Join-Path $ImagesDir "card_portraits\big\$key.png"); $b.Dispose()
                $b = Resize-Cover $src 250 190;  Save-Png $b (Join-Path $ImagesDir "card_portraits\$key.png"); $b.Dispose()
            }
            'relic' {
                $b = Resize-Contain $src 256 256; Save-Png $b (Join-Path $ImagesDir "relics\big\$key.png"); $b.Dispose()
                $b = Resize-Contain $src 94 94;   Save-Png $b (Join-Path $ImagesDir "relics\$key.png")
                $o = New-Outline $b 3; Save-Png $o (Join-Path $ImagesDir "relics\${key}_outline.png"); $o.Dispose(); $b.Dispose()
            }
            'power' {
                $b = Resize-Contain $src 256 256; Save-Png $b (Join-Path $ImagesDir "powers\big\$key.png"); $b.Dispose()
                $b = Resize-Contain $src 64 64;   Save-Png $b (Join-Path $ImagesDir "powers\$key.png"); $b.Dispose()
            }
            'character' {
                $ui = Join-Path $ImagesDir 'charui'
                $b = Resize-Cover $src 132 195; Save-Png $b (Join-Path $ui 'char_select_char_name.png'); $b.Dispose()
                $b = Resize-Cover $src 128 128; Save-Png $b (Join-Path $ui 'character_icon_char_name.png')
                Save-Png $b (Join-Path $ui 'map_marker_char_name.png'); $b.Dispose()
            }
        }
        Write-Host "Imported $($f.Name) -> $key ($($targets[$key]))"
        $imported++
    } finally { $src.Dispose() }
}
Write-Host "Imported $imported image(s). Run 'dotnet build' to pack them into the mod."
