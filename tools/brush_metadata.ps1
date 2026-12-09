# Writes unpacked_brushes/famed_throwing_weapons/metadata.xml for bbrusher.
# Each in-hand sprite is placed exactly like the vanilla sprite it is a famed version of (same left/right/top/bottom,
# measured from the vanilla brushes), so the famed bundles sit in the hand where the plain ones do.
# "ic" is the sprite's average colour (alpha-weighted), which the game uses as the sprite's base colour.
# Usage: powershell -File tools/brush_metadata.ps1   (from anywhere; paths are relative to this script)

Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$dir = Join-Path $root "unpacked_brushes\famed_throwing_weapons"

# sprite prefix -> bounds of the vanilla sprite: left, right, top, bottom
$bounds = [ordered]@{
	"icon_named_javelins_heavy_0"       = @(6, 48, -59, 17)		# vanilla icon_javelins_heavy_01, 42x76
	"icon_named_throwing_axes_heavy_0"  = @(-6, 58, -55, -5)	# vanilla icon_throwing_axes_heavy_01, 64x50
	"icon_named_goblin_weapon_07_0"     = @(10, 50, -60, -2)	# vanilla icon_goblin_weapon_07, 40x58
}

function Get-AverageColour([string]$file)
{
	$b = [System.Drawing.Bitmap]::FromFile($file)
	$r = 0.0; $g = 0.0; $bl = 0.0; $w = 0.0
	for ($y = 0; $y -lt $b.Height; $y++) { for ($x = 0; $x -lt $b.Width; $x++) {
		$c = $b.GetPixel($x, $y); $a = $c.A / 255.0
		$r += $c.R * $a; $g += $c.G * $a; $bl += $c.B * $a; $w += $a
	} }
	$b.Dispose()
	if ($w -eq 0) { return "FF000000" }
	return "FF{0:X2}{1:X2}{2:X2}" -f [int]($r / $w), [int]($g / $w), [int]($bl / $w)
}

$lines = @('<brush name="gfx/famed_throwing_weapons.png" version="17">')
foreach ($prefix in $bounds.Keys)
{
	$bd = $bounds[$prefix]
	for ($n = 1; $n -le 3; $n++)
	{
		$id = "$prefix$n"
		$ic = Get-AverageColour (Join-Path $dir "icons\$id.png")
		$lines += "`t<sprite id=`"$id`" offsetY=`"35`" ic=`"$ic`" width=`"130`" height=`"142`" img=`"icons\$id.png`" left=`"$($bd[0])`" right=`"$($bd[1])`" top=`"$($bd[2])`" bottom=`"$($bd[3])`" />"
	}
}
$lines += '</brush>'
[System.IO.File]::WriteAllLines((Join-Path $dir "metadata.xml"), $lines)
Write-Output "wrote $(Join-Path $dir 'metadata.xml')"
