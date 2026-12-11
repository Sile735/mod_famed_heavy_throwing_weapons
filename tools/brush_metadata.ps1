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

# Famed orc two-handers, heavy southern maces, Spiked Impalers, Rhomphaias, Ancient Swords and Great Khopeshes: drawn on a canvas grown past the vanilla sprite's frame where the famed look is bigger, so each
# sprite is placed by the vanilla frame's left/top moved out by that growth (logged per sprite when the art was made);
# right/bottom follow from the image size. Each melee one also has a _bloodied version, placed the same.
# prefix -> vanilla left, top; then per look (1..3, or fewer while a weapon has fewer looks) the growth on the left and top
$orcBounds = [ordered]@{
	"icon_named_orc_weapon_01_0"   = @(-65, -53, @(0, 0), @(0, 0), @(11, 9))	# vanilla icon_orc_weapon_01 (Man Splitter)
	"icon_named_orc_weapon_05_0"   = @(-32, -69, @(0, 0), @(0, 0), @(8, 6))	# vanilla icon_orc_weapon_05 (Berserk Chain)
	"icon_named_rf_orc_mace_2h_0"  = @(-69, -61, @(6, 0), @(0, 0), @(4, 0))	# Reforged icon_rf_orc_mace_2h_01 (Skull Crusher)
	"icon_named_heavy_southern_mace_01_0" = @(3, -51, @(3, 0), @(16, 0), @(3, 0))	# vanilla icon_heavy_southern_mace_01
	"icon_named_goblin_crossbow_01_0" = @(-18, -69, @(0, 0), @(0, 1), @(0, 0))	# vanilla icon_goblin_crossbow_01 (Spiked Impaler)
	"icon_named_rhomphaia_01_0" = @(-53, -55, @(2, 0), @(0, 0), @(5, 0))	# vanilla icon_rhomphaia_01
	"icon_named_ancient_sword_01_0" = @(-2, -61, @(0, 0), @(0, 0), @(0, 0))	# vanilla icon_ancient_sword_01
	"icon_named_rf_great_khopesh_01_0" = @(-63, -64, @(2, 0))	# Reforged icon_rf_great_khopesh_01 (one look so far)
}
# Ranged weapons have no _bloodied version
$noBloodied = @("icon_named_goblin_crossbow_01_0")

function Get-Size([string]$file)
{
	$b = [System.Drawing.Bitmap]::FromFile($file); $s = @($b.Width, $b.Height); $b.Dispose(); return $s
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
foreach ($prefix in $orcBounds.Keys)
{
	$bd = $orcBounds[$prefix]
	for ($n = 1; $n -le $bd.Count - 2; $n++)
	{
		$grow = $bd[1 + $n]
		$suffixes = @("", "_bloodied"); if ($noBloodied -contains $prefix) { $suffixes = @("") }
		foreach ($suffix in $suffixes)
		{
			$id = "$prefix$n$suffix"
			$file = Join-Path $dir "icons\$id.png"
			$size = Get-Size $file
			$ic = Get-AverageColour $file
			$l = $bd[0] - $grow[0]; $t = $bd[1] - $grow[1]
			$lines += "`t<sprite id=`"$id`" offsetY=`"35`" ic=`"$ic`" width=`"$([Math]::Max(130, 2 * [Math]::Max([Math]::Abs($l), [Math]::Abs($l + $size[0])) + 10))`" height=`"142`" img=`"icons\$id.png`" left=`"$l`" right=`"$($l + $size[0])`" top=`"$t`" bottom=`"$($t + $size[1])`" />"
		}
	}
}
$lines += '</brush>'
[System.IO.File]::WriteAllLines((Join-Path $dir "metadata.xml"), $lines)
Write-Output "wrote $(Join-Path $dir 'metadata.xml')"
