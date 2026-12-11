# Builds the README's pictures (docs/images/*.png): each weapon's looks, its inventory pictures side by side,
# enlarged 3x on the game's dark inventory background.
# Usage: python tools/readme_images.py   (from anywhere; paths are relative to this script)
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
G = os.path.join(ROOT, 'gfx', 'ui', 'items', 'weapons')
OUT = os.path.join(ROOT, 'docs', 'images')
SCALE, GAP = 3, 12
BG, CELL, EDGE = (52, 44, 38), (33, 29, 25), (74, 63, 52)

WEAPONS = {	# picture name -> large inventory pictures (folder/file prefix), looks 01..
	'famed_heavy_javelins': 'ranged/javelins_heavy_01_named_0',
	'famed_heavy_throwing_axes': 'ranged/throwing_axes_heavy_01_named_0',
	'famed_spiked_bolas': 'ranged/goblin_weapon_07_named_0',
	'famed_man_splitter': 'melee/orc_axe_two_handed_named_0',
	'famed_berserk_chain': 'melee/orc_flail_two_handed_named_0',
	'famed_skull_crusher': 'melee/rf_orc_mace_2h_named_0',
	'famed_heavy_southern_mace': 'melee/heavy_southern_mace_01_named_0',
	'famed_spiked_impaler': 'ranged/crossbow_goblin_01_named_0',
	'famed_rhomphaia': 'melee/romphaia_01_named_0',
	'famed_ancient_sword': 'melee/ancient_sword_01_named_0',
	'famed_great_khopesh': 'melee/rf_great_khopesh_01_named_0',
}

os.makedirs(OUT, exist_ok=True)
for name, prefix in WEAPONS.items():
	looks = []
	n = 1
	while os.path.exists(os.path.join(G, prefix + '%d.png' % n)):
		looks.append(Image.open(os.path.join(G, prefix + '%d.png' % n)).convert('RGBA')); n += 1
	w, h = 70 * SCALE, 140 * SCALE
	sheet = Image.new('RGBA', (GAP + len(looks) * (w + GAP), h + 2 * GAP), BG)
	d = ImageDraw.Draw(sheet)
	for i, im in enumerate(looks):
		x = GAP + i * (w + GAP)
		d.rectangle([x - 1, GAP - 1, x + w, GAP + h], fill=CELL, outline=EDGE)
		big = im.resize((im.width * SCALE, im.height * SCALE), Image.LANCZOS)
		sheet.alpha_composite(big, (x, GAP))
	sheet.convert('RGB').save(os.path.join(OUT, name + '.png'), optimize=True)
	print(name, len(looks), sheet.size)
