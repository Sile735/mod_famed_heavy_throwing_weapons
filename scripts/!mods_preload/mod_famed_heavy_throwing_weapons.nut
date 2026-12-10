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
// Needs only Modern Hooks; works with or without MSU, Modular Vanilla and Reforged.

::FamedThrowing <- {
	ID = "mod_famed_heavy_throwing_weapons",
	Name = "Famed Heavy Throwing Weapons",
	Version = "0.3.0",

	HeavyJavelins = "weapons/named/named_heavy_javelin",
	HeavyThrowingAxes = "weapons/named/named_heavy_throwing_axe",
	Bolas = "weapons/named/named_goblin_spiked_balls",
	OrcAxe2H = "weapons/named/named_orc_axe_2h",
	OrcFlail2H = "weapons/named/named_orc_flail_2h",
	OrcMace2H = "weapons/named/named_rf_orc_mace_2h",	// Reforged only: its plain Skull Crusher comes from Reforged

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
