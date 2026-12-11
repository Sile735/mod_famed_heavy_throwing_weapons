// Famed Heavy Throwing Weapons - preload / registration
// Adds famed versions of weapons that the base game has no famed version of:
// - Famed Heavy Javelins and Famed Heavy Throwing Axes (scripts/items/weapons/named/named_heavy_*.nut), barbarian
//   weapons: found in barbarian camps (more often than any other famed weapon there) and, rarely, in the famed stock of
//   northern fletchers
// - Famed Spiked Bolas (named_goblin_spiked_balls.nut), a goblin weapon: found in goblin camps, and now and then in the
//   bag of a goblin champion who carries bolas
// They are not added to the game's general famed weapon lists, so they turn up nowhere else. With Camps and Artifacts,
// its barbarian Sacred Grove and goblin Warrens count as barbarian and goblin camps.
// Every famed throwing weapon also carries 1 more ammo than its plain bundle, on top of its random famed bonuses.
// - Famed Man Splitter, Famed Berserk Chain and (with Reforged) Famed Skull Crusher (named_orc_axe_2h.nut,
//   named_orc_flail_2h.nut, named_rf_orc_mace_2h.nut), the orcs' two-handers: woven in like the game's own famed orc
//   axe and cleaver, i.e. in the orc camps' famed weapon list, and in the hands of orc warlord champions
// - Famed Heavy Southern Mace (named_heavy_southern_mace.nut): found in nomad camps, carried by nomad and gladiator
//   champions (the game's famed southern weapon list), sold by southern weaponsmiths, and wherever the game hands out
//   a Famed Winged Mace, half of those become a Famed Heavy Southern Mace instead, so the two share one drop rate
// - Famed Spiked Impaler (named_goblin_crossbow.nut), the goblin Overseer's crossbow: found in goblin camps, and carried
//   by Overseer champions (the base game has none: Overseers can now be champions, as rarely as other goblin champions)
// - Famed Rhomphaia and Famed Ancient Sword (named_rhomphaia.nut, named_ancient_sword.nut), weapons of the ancient
//   dead: they join the game's famed undead weapons, so they are found in undead locations and carried by Honor Guard
//   champions, each as often as each of the game's four
// - Famed Great Khopesh (named_rf_great_khopesh.nut), with Reforged only: the Necrosavant Lord's great cleaver, carried
//   by Necrosavant Lord champions (in place of the famed Crypt Cleaver Reforged gives them) and found in vampire covens
// Needs only Modern Hooks; works with or without MSU, Modular Vanilla and Reforged.

::FamedThrowing <- {
	ID = "mod_famed_heavy_throwing_weapons",
	Name = "Famed Heavy Throwing Weapons",
	Version = "0.6.0",

	HeavyJavelins = "weapons/named/named_heavy_javelin",
	HeavyThrowingAxes = "weapons/named/named_heavy_throwing_axe",
	Bolas = "weapons/named/named_goblin_spiked_balls",
	OrcAxe2H = "weapons/named/named_orc_axe_2h",
	OrcFlail2H = "weapons/named/named_orc_flail_2h",
	OrcMace2H = "weapons/named/named_rf_orc_mace_2h",
	SouthernMace = "weapons/named/named_heavy_southern_mace",
	Impaler = "weapons/named/named_goblin_crossbow",
	Rhomphaia = "weapons/named/named_rhomphaia",
	AncientSword = "weapons/named/named_ancient_sword",
	GreatKhopesh = "weapons/named/named_rf_great_khopesh",
	WingedMace = "weapons/named/named_mace",

	// Wherever the game hands out a Famed Winged Mace from its general lists (location loot, champions, the arena
	// prize, southern weaponsmiths' famed stock), it becomes a Famed Heavy Southern Mace instead with this chance:
	// the two share the winged mace's drop rate, so famed maces overall are no more common than before.
	SouthernMaceShare = 50,
	// Nomad camps have no famed weapon list of their own in the game; this mace becomes theirs (each entry counts
	// twice in a location's famed roll, like the famed orc weapons in orc camps)
	NomadCampWeight = 1,
	NomadLocations = [
		"scripts/entity/world/locations/nomad_hidden_camp_location",
		"scripts/entity/world/locations/nomad_ruins_location",
		"scripts/entity/world/locations/nomad_tent_city_location",
		"scripts/entity/world/locations/nomad_tents_location"
	],
	CampsAndArtifactsNomad = "scripts/entity/world/locations/nomad_heretic_location",	// Reforged only: its plain Skull Crusher comes from Reforged

	// Orc warlord champions: the game gives half of them a famed orc axe or cleaver (the other half a famed shield).
	// Plain warlords with a free off hand carry a two-hander half the time, so the famed weapon is swapped for a famed
	// two-hander with this chance, picked by the weights below.
	WarlordTwoHandedChance = 50,
	WarlordTwoHandedWeights = { Axe = 2, Flail = 1, Mace = 1 },	// Mace only with Reforged

	// Location loot: a location rolls a famed weapon from the general famed weapon list plus its own list counted twice
	// (location.onSpawned). Each entry below is pushed this many times into the location's own list, so it ends up
	// 2 x this many times in the pool, where each famed barbarian weapon is there 2 times.
	BarbarianCampWeight = 2,		// each famed heavy bundle: twice as likely as any other famed barbarian weapon
	GoblinCampWeight = 2,			// the famed bolas
	ImpalerCampWeight = 2,			// the famed Spiked Impaler
	CovenKhopeshWeight = 2,			// the famed Great Khopesh in vampire covens (each famed undead weapon is there once)

	// Chance (%) that an Overseer spawns as a champion, as for the other goblin champions (their Variant in the spawn
	// list); the game adds its usual champion bonuses (lairs, later days) on top.
	OverseerChampionChance = 1,

	// Northern fletchers roll each famed ranged weapon into their stock with a 30% chance (fletcher_building).
	// The famed heavy bundles join that roll with this chance each.
	FletcherChance = 5,

	// Goblin champions always get a famed sword, pike or spear; when such a champion carries bolas, this is the chance
	// that the bolas are famed too.
	ChampionBolasChance = 10,

	// Every famed throwing weapon (the base game's Famed Javelins and Famed Throwing Axes, this mod's three and any other
	// mod's) carries this much more ammo than its plain bundle, before its random famed bonuses (one of which can add 1-3).
	FamedExtraAmmo = 1,

	// Barbarian camps, sanctuaries and shelters; goblin camps, cities, hideouts, outposts, ruins and settlements
	BarbarianLocations = [
		"scripts/entity/world/locations/barbarian_camp_location",
		"scripts/entity/world/locations/barbarian_sanctuary_location",
		"scripts/entity/world/locations/barbarian_shelter_location"
	],
	GoblinLocations = [
		"scripts/entity/world/locations/goblin_camp_location",
		"scripts/entity/world/locations/goblin_city_location",
		"scripts/entity/world/locations/goblin_hideout_location",
		"scripts/entity/world/locations/goblin_outpost_location",
		"scripts/entity/world/locations/goblin_ruins_location",
		"scripts/entity/world/locations/goblin_settlement_location"
	],
	// Camps and Artifacts adds a barbarian Sacred Grove and goblin Warrens (used only when that mod is installed)
	CampsAndArtifactsID = "mod_camps_and_artifacts",
	CampsAndArtifactsBarbarian = "scripts/entity/world/locations/barbarian_sacred_grove_location",
	CampsAndArtifactsGoblin = "scripts/entity/world/locations/goblin_warrens_location",

	// Names of the famed bolas ("<goblin prefix> <name>", e.g. "Cruel Tanglers")
	BolasNames = [
		"Bolas",
		"Tanglers",
		"Snarers",
		"Hurlers",
		"Stingers",
		"Thornballs",
		"Hailstones",
		"Knucklebreakers",
		"Legbreakers",
		"Wasps"
	]
};

::FamedThrowing.HooksMod <- ::Hooks.register(::FamedThrowing.ID, ::FamedThrowing.Version, ::FamedThrowing.Name);

// Gives a location its own famed weapon list with _entry added _times times. The list is a copy: barbarian locations
// share one list object (::Const.Items.NamedBarbarianWeapons), which must stay unchanged for everyone else using it.
::FamedThrowing.addToLocationList <- function( _location, _entries, _times )
{
	local list = _location.m.NamedWeaponsList == null ? [] : clone _location.m.NamedWeaponsList;
	foreach (entry in _entries)
	{
		for (local i = 0; i < _times; i++)
			list.push(entry);
	}
	_location.m.NamedWeaponsList = list;
}

// Load after MSU and Reforged when they are installed (ignored when they are not)
// (and after Background Bonuses, which notes a famed weapon's values before its famed roll: the extra ammo below is part
// of the bundle's own numbers, not of that roll)
::FamedThrowing.HooksMod.queue([">mod_msu", ">mod_reforged", ">backgroundBonuses"], function() {

	// ------------------------------------------------------------ extra ammo on every famed throwing weapon

	// randomizeValues rolls a famed item's bonuses once, when it is made (with Modular Vanilla, right after the plain
	// bundle's numbers are copied over), and the result is saved with the item. Adding the ammo just before that roll
	// gives the extra round to every famed throwing weapon made from now on, and lets the roll's own ammo bonus come on
	// top of it. Famed throwing weapons already in a campaign keep the ammo they were made with.
	// Throwing weapons are told apart by their categories text ("Throwing Weapon, One-Handed"), which every throwing
	// weapon sets itself; anything with ammo but no such category (e.g. a firelance) is left alone.
	::FamedThrowing.HooksMod.hook("scripts/items/weapons/named/named_weapon", function(q) {
		q.randomizeValues = @(__original) function()
		{
			if (this.m.AmmoMax > 0 && this.m.Categories.find("Throwing") != null)
			{
				this.m.AmmoMax += ::FamedThrowing.FamedExtraAmmo;
				this.m.Ammo = this.m.AmmoMax;
			}
			return __original();
		}
	});

	// ------------------------------------------------------------ camps

	local barbarianLocations = clone ::FamedThrowing.BarbarianLocations;
	local goblinLocations = clone ::FamedThrowing.GoblinLocations;
	if (::Hooks.hasMod(::FamedThrowing.CampsAndArtifactsID))
	{
		barbarianLocations.push(::FamedThrowing.CampsAndArtifactsBarbarian);
		goblinLocations.push(::FamedThrowing.CampsAndArtifactsGoblin);
	}

	foreach (script in barbarianLocations)
	{
		::FamedThrowing.HooksMod.hook(script, function(q) {
			q.create = @(__original) function()
			{
				__original();
				::FamedThrowing.addToLocationList(this, [::FamedThrowing.HeavyJavelins, ::FamedThrowing.HeavyThrowingAxes], ::FamedThrowing.BarbarianCampWeight);
			}
		});
	}

	foreach (script in goblinLocations)
	{
		::FamedThrowing.HooksMod.hook(script, function(q) {
			q.create = @(__original) function()
			{
				__original();
				::FamedThrowing.addToLocationList(this, [::FamedThrowing.Bolas], ::FamedThrowing.GoblinCampWeight);
				::FamedThrowing.addToLocationList(this, [::FamedThrowing.Impaler], ::FamedThrowing.ImpalerCampWeight);
			}
		});
	}

	// ------------------------------------------------------------ famed orc two-handers

	local hasReforged = ::Hooks.hasMod("mod_reforged");
	local orcTwoHanders = [::FamedThrowing.OrcAxe2H, ::FamedThrowing.OrcFlail2H];
	if (hasReforged)
		orcTwoHanders.push(::FamedThrowing.OrcMace2H);

	// Orc camps, caves, fortresses, hideouts, ruins and settlements all roll their famed weapon from this one list (with
	// the famed orc axe and cleaver once each), so each famed two-hander joins it once, like them.
	::Const.Items.NamedOrcWeapons.extend(orcTwoHanders);

	local warlordPool = [];
	local addToPool = function( _entry, _times )
	{
		for (local i = 0; i < _times; i++)
			warlordPool.push(_entry);
	};
	addToPool(::FamedThrowing.OrcAxe2H, ::FamedThrowing.WarlordTwoHandedWeights.Axe);
	addToPool(::FamedThrowing.OrcFlail2H, ::FamedThrowing.WarlordTwoHandedWeights.Flail);
	if (hasReforged)
		addToPool(::FamedThrowing.OrcMace2H, ::FamedThrowing.WarlordTwoHandedWeights.Mace);

	// A warlord champion that got a famed one-hander (makeMiniboss, before assignRandomEquipment) sometimes trades it for
	// a famed two-hander. One with a famed shield keeps it, as in the game.
	::FamedThrowing.HooksMod.hook("scripts/entity/tactical/enemies/orc_warlord", function(q) {
		q.makeMiniboss = @(__original) function()
		{
			local ret = __original();
			if (!ret || ::Math.rand(1, 100) > ::FamedThrowing.WarlordTwoHandedChance)
				return ret;

			local weapon = this.m.Items.getItemAtSlot(::Const.ItemSlot.Mainhand);
			if (weapon == null || !weapon.isItemType(::Const.Items.ItemType.Named) || !weapon.isItemType(::Const.Items.ItemType.OneHanded))
				return ret;
			if (this.m.Items.getItemAtSlot(::Const.ItemSlot.Offhand) != null)
				return ret;

			this.m.Items.unequip(weapon);
			this.m.Items.equip(::new("scripts/items/" + warlordPool[::Math.rand(0, warlordPool.len() - 1)]));
			return ret;
		}
	});

	// ------------------------------------------------------------ famed heavy southern mace

	// Nomad and gladiator champions pick from the famed southern melee list (nomad leaders are the nomads who carry
	// the plain heavy southern mace); the southern list is also every southern famed weapon
	::Const.Items.NamedSouthernMeleeWeapons.push(::FamedThrowing.SouthernMace);
	::Const.Items.NamedSouthernWeapons.push(::FamedThrowing.SouthernMace);

	local nomadLocations = clone ::FamedThrowing.NomadLocations;
	if (::Hooks.hasMod(::FamedThrowing.CampsAndArtifactsID))
		nomadLocations.push(::FamedThrowing.CampsAndArtifactsNomad);
	foreach (script in nomadLocations)
	{
		::FamedThrowing.HooksMod.hook(script, function(q) {
			q.create = @(__original) function()
			{
				__original();
				::FamedThrowing.addToLocationList(this, [::FamedThrowing.SouthernMace], ::FamedThrowing.NomadCampWeight);
			}
		});
	}

	// The share: a Famed Winged Mace about to be handed out becomes a Famed Heavy Southern Mace with this chance
	local southernShare = @() ::Math.rand(1, 100) <= ::FamedThrowing.SouthernMaceShare;
	local isWingedMace = @( _item ) _item != null && _item.getID() == "weapon.named_mace";

	// Location loot: rolled once when the location appears (location.onSpawned)
	::FamedThrowing.HooksMod.hook("scripts/entity/world/location", function(q) {
		q.onSpawned = @(__original) function()
		{
			__original();
			if (this.m.Loot == null)
				return;
			foreach (item in clone this.m.Loot.getItems())
			{
				if (isWingedMace(item) && southernShare())
				{
					this.m.Loot.remove(item);
					this.m.Loot.add(::new("scripts/items/" + ::FamedThrowing.SouthernMace));
				}
			}
		}
	});

	// Champions: famed weapons are handed out by makeMiniboss, then assignRandomEquipment (both in setupEntity)
	::FamedThrowing.HooksMod.hook("scripts/entity/tactical/tactical_entity_manager", function(q) {
		q.setupEntity = @(__original) function( _e, _t )
		{
			local ret = __original(_e, _t);
			if (!_e.m.IsMiniboss)
				return ret;
			local items = _e.getItems();
			local weapon = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
			if (isWingedMace(weapon) && southernShare())
			{
				items.unequip(weapon);
				items.equip(::new("scripts/items/" + ::FamedThrowing.SouthernMace));
			}
			return ret;
		}
	});

	// Arena: the tournament's prize is rolled from the general famed lists when the contract starts
	::FamedThrowing.HooksMod.hook("scripts/contracts/contracts/arena_tournament_contract", function(q) {
		q.start = @(__original) function()
		{
			__original();
			local winged = ::new("scripts/items/" + ::FamedThrowing.WingedMace);
			if (this.m.Flags.get("PrizeScript") != winged.ClassNameHash || !southernShare())
				return;
			local prize = ::new("scripts/items/" + ::FamedThrowing.SouthernMace);
			this.m.Flags.set("PrizeName", prize.createRandomName());
			this.m.Flags.set("PrizeScript", prize.ClassNameHash);
		}
	});

	// Southern weaponsmiths: their famed stock rolls each famed melee weapon (30% each) and passes the list through
	// the settlement before filling the shelves; a southern smith's Famed Winged Mace is shared the same way
	::FamedThrowing.HooksMod.hook("scripts/entity/world/settlement", function(q) {
		q.onUpdateShopList = @(__original) function( _id, _list )
		{
			if (_id == "building.weaponsmith_oriental")
			{
				foreach (entry in _list)
				{
					if (("S" in entry) && entry.S == ::FamedThrowing.WingedMace && southernShare())
						entry.S = ::FamedThrowing.SouthernMace;
				}
			}
			return __original(_id, _list);
		}
	});

	// ------------------------------------------------------------ fletchers

	// The fletcher's stock list (getDefaultShopList) ends with its famed roll: each famed ranged weapon at rarity 99 and
	// twice the price, with a 30% chance. Northern fletchers also roll the famed heavy bundles, much more rarely.
	::FamedThrowing.HooksMod.hook("scripts/entity/world/settlements/buildings/fletcher_building", function(q) {
		q.getDefaultShopList = @(__original) function()
		{
			local list = __original();
			local settlement = this.getSettlement();
			if (settlement == null || settlement.isSouthern())
				return list;

			foreach (famed in [::FamedThrowing.HeavyJavelins, ::FamedThrowing.HeavyThrowingAxes])
			{
				if (::Math.rand(1, 100) <= ::FamedThrowing.FletcherChance)
					list.push({ R = 99, P = 2.0, S = famed });
			}
			return list;
		}
	});

	// ------------------------------------------------------------ famed Rhomphaia and Ancient Sword

	// One list feeds both: every undead location (barrows, graves, monoliths, necropolises, covens, and Camps and
	// Artifacts' Damned City) takes it as its famed weapon list, and an Honor Guard champion (also Reforged's elite one)
	// picks its famed weapon from it. They hold the list itself, not a copy, so adding to it here reaches them all.
	// (Only Honor Guards become champions among the ancient dead; the others who carry ancient swords never do.)
	foreach (entry in [::FamedThrowing.Rhomphaia, ::FamedThrowing.AncientSword])
	{
		if (::Const.Items.NamedUndeadWeapons.find(entry) == null)
			::Const.Items.NamedUndeadWeapons.push(entry);
	}

	// ------------------------------------------------------------ famed Great Khopesh (Reforged)

	// The Great Khopesh is Reforged's, wielded by its Necrosavant Lords (elite vampires, champions 5% of the time).
	if (::Hooks.hasMod("mod_reforged"))
	{
		// Vampire covens: their famed weapon list is the shared undead one, so it gets its own copy with the khopesh
		::FamedThrowing.HooksMod.hook("scripts/entity/world/locations/undead_vampire_coven_location", function(q) {
			q.create = @(__original) function()
			{
				__original();
				::FamedThrowing.addToLocationList(this, [::FamedThrowing.GreatKhopesh], ::FamedThrowing.CovenKhopeshWeight);
			}
		});

		// Necrosavant Lord champions: Reforged arms them with a famed Crypt Cleaver; that is taken away and they carry
		// their own weapon's famed version instead
		::FamedThrowing.HooksMod.hook("scripts/entity/tactical/enemies/rf_vampire_lord", function(q) {
			q.makeMiniboss = @(__original) function()
			{
				if (!__original()) return false;
				local old = this.m.Items.getItemAtSlot(::Const.ItemSlot.Mainhand);
				if (old != null) this.m.Items.unequip(old);
				this.m.Items.equip(::new("scripts/items/" + ::FamedThrowing.GreatKhopesh));
				return true;
			}
		});
	}

	// ------------------------------------------------------------ Overseer champions (famed Spiked Impaler)

	// The game never makes an Overseer a champion (its spawn entry has Variant 0, and goblin_leader has no makeMiniboss
	// of its own). Give the entry the other goblin champions' chance, unless another mod already set one.
	if ("GoblinOverseer" in ::Const.World.Spawn.Troops && ::Const.World.Spawn.Troops.GoblinOverseer.Variant == 0)
		::Const.World.Spawn.Troops.GoblinOverseer.Variant = ::FamedThrowing.OverseerChampionChance;

	::FamedThrowing.HooksMod.hook("scripts/entity/tactical/enemies/goblin_leader", function(q) {
		// Champion: the champion marker and perks, like the other goblin champions
		q.makeMiniboss = @(__original) function()
		{
			if (!__original())
				return false;
			this.getSprite("miniboss").setBrush("bust_miniboss");
			foreach (perk in ["perk_dodge", "perk_relentless", "perk_fast_adaption", "perk_head_hunter"])
			{
				if (!this.m.Skills.hasSkill("perk." + perk.slice(5)))
					this.m.Skills.add(::new("scripts/skills/perks/" + perk));
			}
			return true;
		}

		// assignRandomEquipment (after makeMiniboss) always hands an Overseer the plain Impaler: a champion gets the
		// famed one instead.
		q.assignRandomEquipment = @(__original) function()
		{
			__original();
			if (!this.m.IsMiniboss)
				return;
			local main = this.m.Items.getItemAtSlot(::Const.ItemSlot.Mainhand);
			if (main != null && main.getID() != "weapon.goblin_crossbow")
				return;
			if (main != null)
				this.m.Items.unequip(main);
			this.m.Items.equip(::new("scripts/items/" + ::FamedThrowing.Impaler));
		}
	});

	// ------------------------------------------------------------ goblin champions

	// A goblin fighter puts plain bolas in its bag unless it carries a spear (assignRandomEquipment, which runs after
	// makeMiniboss gave a champion its famed weapon). A champion's bolas are sometimes famed.
	::FamedThrowing.HooksMod.hook("scripts/entity/tactical/enemies/goblin_fighter", function(q) {
		q.assignRandomEquipment = @(__original) function()
		{
			__original();
			if (!this.m.IsMiniboss || ::Math.rand(1, 100) > ::FamedThrowing.ChampionBolasChance)
				return;

			foreach (item in this.m.Items.getAllItemsAtSlot(::Const.ItemSlot.Bag))
			{
				if (item != null && item.getID() == "weapon.goblin_spiked_balls")
				{
					this.m.Items.removeFromBag(item);
					this.m.Items.addToBag(::new("scripts/items/" + ::FamedThrowing.Bolas));
					break;
				}
			}
		}
	});
});
