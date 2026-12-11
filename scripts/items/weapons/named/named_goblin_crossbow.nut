// Famed Spiked Impaler: the famed version of the goblin Overseer's crossbow (greenskins/goblin_crossbow).
// Built like the game's own Famed Crossbow: the plain Impaler's numbers, then two random improvements from
// named_weapon.randomizeValues, a famed name (goblin style) and one of three looks.
// With Modular Vanilla the numbers and skills come from the plain Spiked Impaler (BaseItemScript), so whatever another
// mod changes on it (Reforged: Reach 0, its reload skill) carries over to the famed one.
this.named_goblin_crossbow <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {
		IsLoaded = true
	},
	function isLoaded()
	{
		return this.m.IsLoaded;
	}

	function setLoaded( _l )
	{
		this.m.IsLoaded = _l;
	}

	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla
			this.m.BaseItemScript = "scripts/items/weapons/greenskins/goblin_crossbow";

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.m.ID = "weapon.named_goblin_crossbow";
		this.m.NameList = ::Const.Strings.CrossbowNames;
		this.m.PrefixList = ::Const.Strings.GoblinWeaponPrefix;	// named like the other famed goblin weapons
		this.m.UseRandomName = false;
		this.m.Description = "A Spiked Impaler built for an Overseer who wanted the best. Wicked spikes, a winch that never slips and sinews strong enough to drive a stake clean through a shield wall.";
		this.m.Categories = "Crossbow, Two-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.BlockedSlotType = ::Const.ItemSlot.Offhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.RangedWeapon | ::Const.Items.ItemType.Defensive;
		this.m.EquipSound = ::Const.Sound.ArmorLeatherImpact;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = true;
		this.m.ShowArmamentIcon = true;
		this.m.Value = 2800;	// to the plain Impaler (2000) as the Famed Crossbow (4400) is to the Heavy Crossbow (3200)

		// the plain Spiked Impaler
		this.m.Condition = 72.0;
		this.m.ConditionMax = 72.0;
		this.m.RangeMin = 1;
		this.m.RangeMax = 6;
		this.m.RangeIdeal = 6;
		this.m.StaminaModifier = -10;
		this.m.RegularDamage = 50;
		this.m.RegularDamageMax = 70;
		this.m.ArmorDamageMult = 0.75;
		this.m.DirectDamageMult = 0.5;
		this.randomizeValues();
	}

	// Three looks, picked at random
	function updateVariant()
	{
		this.m.IconLarge = "weapons/ranged/crossbow_goblin_01_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/ranged/crossbow_goblin_01_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_goblin_crossbow_01_0" + this.m.Variant;
	}

	function getAmmoID()
	{
		return "ammo.bolts";
	}

	function getTooltip()
	{
		local result = this.weapon.getTooltip();
		if (!this.m.IsLoaded)
		{
			result.push({
				id = 10,
				type = "text",
				icon = "ui/tooltips/warning.png",
				text = "[color=" + ::Const.UI.Color.NegativeValue + "]Must be reloaded before firing again[/color]"
			});
		}
		return result;
	}

	// Without Modular Vanilla (with it, the plain Impaler's onEquip runs instead)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/shoot_stake"));
		if (!this.m.IsLoaded)
			this.addSkill(::new("scripts/skills/actives/reload_bolt"));
	}

	function onCombatFinished()
	{
		this.weapon.onCombatFinished();
		this.m.IsLoaded = true;
	}
});
