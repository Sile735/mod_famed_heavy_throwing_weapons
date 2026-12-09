# Crops named sprites out of a Battle Brothers sprite sheet, reading their UV rectangles from the .brush file.
# Record layout seen in entity_icons.brush: "icons\<name>.png" (length-prefixed, no terminator) then u0,u1,v0,v1 and left,right,top,bottom (floats).
param([string]$Brush, [string]$Sheet, [string]$OutDir, [string[]]$Names)
Add-Type -AssemblyName System.Drawing
$bytes = [IO.File]::ReadAllBytes($Brush)
$text = [Text.Encoding]::GetEncoding(28591).GetString($bytes)
$img = [System.Drawing.Bitmap]::FromFile($Sheet)
foreach ($n in $Names) {
  $key = "icons\$n.png"
  $i = $text.IndexOf($key)
  if ($i -lt 0) { "missing $n"; continue }
  $p = $i + $key.Length
  $f = 0..7 | ForEach-Object { [BitConverter]::ToSingle($bytes, $p + 4*$_) }
  $x = [int][Math]::Round($f[0]*$img.Width); $w = [int][Math]::Round(($f[1]-$f[0])*$img.Width)
  $y = [int][Math]::Round($f[2]*$img.Height); $h = [int][Math]::Round(($f[3]-$f[2])*$img.Height)
  "$n rect=$x,$y ${w}x$h offsets=$($f[4]),$($f[5]),$($f[6]),$($f[7])"
  $crop = $img.Clone((New-Object System.Drawing.Rectangle $x,$y,$w,$h), $img.PixelFormat)
  # Sprite sheets are stored upside down (bbrusher pack writes them that way too): flip back to how the game shows it
  $crop.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipY)
  $crop.Save("$OutDir\$n.png", [System.Drawing.Imaging.ImageFormat]::Png); $crop.Dispose()
}
$img.Dispose()
