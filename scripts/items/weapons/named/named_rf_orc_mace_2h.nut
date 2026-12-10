// Famed Skull Crusher: the famed version of Reforged's orc two-handed mace (greenskins/rf_orc_mace_2h).
// Only handed out when Reforged is installed (see the preload). Built like the game's own famed orc weapons: the plain
// Skull Crusher's numbers and skills (through Modular Vanilla's BaseItemScript), then two random improvements from
// named_weapon.randomizeValues, a famed name and one of three looks.
this.named_rf_orc_mace_2h <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla (always there with Reforged)
			this.m.BaseItemScript = "scripts/items/weapons/greenskins/rf_orc_mace_2h";

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.m.ID = "weapon.named_rf_orc_mace_2h";
		this.m.NameList = ::Const.Strings.TwoHandedMaceNames;
		this.m.UseRandomName = false;
		this.m.Description = "A tree trunk of a club, its head studded and banded with the iron of every fallen foe its owner could pry loose. Too heavy for the average human to wield, but nothing it lands on stays standing.";
		this.m.Categories = "Mace, Two-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.BlockedSlotType = ::Const.ItemSlot.Offhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.TwoHanded;
		if ("WeaponType" in this.m)
			this.m.WeaponType = ::Const.Items.WeaponType.Mace;
		this.m.IsAgainstShields = true;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.Value = 3300;	// the plain one is 1500

		// the plain Skull Crusher
		this.m.ShieldDamage = 36;
		this.m.Condition = 64.0;
		this.m.ConditionMax = 64.0;
		this.m.StaminaModifier = -45;
		this.m.RegularDamage = 85;
		this.m.RegularDamageMax = 115;
		this.m.ArmorDamageMult = 1.35;
		this.m.DirectDamageMult = 0.5;
		this.m.FatigueOnSkillUse = 5;
		this.randomizeValues();
	}

	// Three looks, picked at random
	function updateVariant()
	{
		this.m.IconLarge = "weapons/melee/rf_orc_mace_2h_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/melee/rf_orc_mace_2h_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_rf_orc_mace_2h_0" + this.m.Variant;
	}

	// Without Modular Vanilla (with it, the plain Skull Crusher's onEquip runs instead)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/cudgel_skill"));
		this.addSkill(::new("scripts/skills/actives/strike_down_skill"));
		local skill = ::new("scripts/skills/actives/split_shield");
		skill.setFatigueCost(skill.getFatigueCostRaw() + 5);
		this.addSkill(skill);
	}
});
