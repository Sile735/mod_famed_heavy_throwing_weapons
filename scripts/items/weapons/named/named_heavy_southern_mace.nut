// Famed Heavy Southern Mace: the famed version of the southern winged mace (oriental/heavy_southern_mace).
// Built like the game's own Famed Winged Mace: the plain mace's numbers, then two random improvements from
// named_weapon.randomizeValues, a famed southern name and one of three looks.
// With Modular Vanilla the numbers and skills come from the plain Heavy Southern Mace (BaseItemScript), so whatever
// another mod changes on it (Reforged: Reach 3) carries over to the famed one.
this.named_heavy_southern_mace <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla
			this.m.BaseItemScript = "scripts/items/weapons/oriental/heavy_southern_mace";

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.m.ID = "weapon.named_heavy_southern_mace";
		this.m.NameList = ::Const.Strings.MaceNames;
		this.m.PrefixList = ::Const.Strings.SouthernPrefix;	// named like the other famed southern weapons
		this.m.SuffixList = ::Const.Strings.SouthernSuffix;
		this.m.Description = "A heavy winged mace from the city-states, its head wrought by a master and dressed in brass and gold. Fit for the champion of a Vizier's court, and still made to break bone.";
		this.m.Categories = "Mace, One-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.OneHanded;
		this.m.IsDoubleGrippable = true;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.Value = 4000;	// twice the plain one, as the Famed Winged Mace is to its plain one

		// the plain Heavy Southern Mace
		this.m.ShieldDamage = 0;
		this.m.Condition = 80.0;
		this.m.ConditionMax = 80.0;
		this.m.StaminaModifier = -10;
		this.m.RegularDamage = 35;
		this.m.RegularDamageMax = 50;
		this.m.ArmorDamageMult = 1.2;
		this.m.DirectDamageMult = 0.4;
		this.randomizeValues();
	}

	// Three looks, picked at random
	function updateVariant()
	{
		this.m.IconLarge = "weapons/melee/heavy_southern_mace_01_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/melee/heavy_southern_mace_01_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_heavy_southern_mace_01_0" + this.m.Variant;
	}

	// Southern names, like the game's famed southern weapons
	function createRandomName()
	{
		if (!this.m.UseRandomName || ::Math.rand(1, 100) <= 60)
		{
			if (this.m.SuffixList.len() == 0 || ::Math.rand(1, 100) <= 70)
				return this.m.PrefixList[::Math.rand(0, this.m.PrefixList.len() - 1)] + " " + this.m.NameList[::Math.rand(0, this.m.NameList.len() - 1)];
			return this.m.NameList[::Math.rand(0, this.m.NameList.len() - 1)] + " " + this.m.SuffixList[::Math.rand(0, this.m.SuffixList.len() - 1)];
		}
		if (::Math.rand(1, 2) == 1)
			return this.getRandomCharacterName(::Const.Strings.SouthernNamesLast) + "\'s " + this.m.NameList[::Math.rand(0, this.m.NameList.len() - 1)];
		return this.getRandomCharacterName(::Const.Strings.NomadChampionStandalone) + "\'s " + this.m.NameList[::Math.rand(0, this.m.NameList.len() - 1)];
	}

	// Without Modular Vanilla (with it, the plain mace's onEquip runs instead)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/bash"));
		this.addSkill(::new("scripts/skills/actives/knock_out"));
	}
});
