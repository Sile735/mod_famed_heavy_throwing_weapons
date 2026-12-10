// Famed Man Splitter: the famed version of the orcs' two-handed axe (greenskins/orc_axe_2h).
// Built like the game's own famed orc weapons: the plain Man Splitter's numbers, then two random improvements from
// named_weapon.randomizeValues, a famed name and one of three looks.
// With Modular Vanilla the numbers and skills are taken from the plain Man Splitter (BaseItemScript), so whatever another
// mod changes on it (Reforged: Reach 5) carries over to the famed one.
this.named_orc_axe_2h <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla
			this.m.BaseItemScript = "scripts/items/weapons/greenskins/orc_axe_2h";

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.m.ID = "weapon.named_orc_axe_2h";
		this.m.NameList = ::Const.Strings.AxeNames;
		this.m.UseRandomName = false;
		this.m.Description = "A warlord's cleaving slab of iron, hammered out over many winters and blooded in more fights than anyone has counted. Too heavy for the average human to swing, but it splits men, shields and armor alike.";
		this.m.Categories = "Axe, Two-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.BlockedSlotType = ::Const.ItemSlot.Offhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.TwoHanded;
		this.m.IsAoE = true;
		this.m.IsAgainstShields = true;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.Value = 3300;	// the plain one is 1500; the famed orc axe is worth about 2.2 times its plain one

		// the plain Man Splitter
		this.m.ShieldDamage = 42;
		this.m.Condition = 64.0;
		this.m.ConditionMax = 64.0;
		this.m.StaminaModifier = -34;
		this.m.RegularDamage = 90;
		this.m.RegularDamageMax = 120;
		this.m.ArmorDamageMult = 1.6;
		this.m.DirectDamageMult = 0.4;
		this.m.FatigueOnSkillUse = 5;
		this.randomizeValues();
	}

	// Three looks, picked at random
	function updateVariant()
	{
		this.m.IconLarge = "weapons/melee/orc_axe_two_handed_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/melee/orc_axe_two_handed_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_orc_weapon_01_0" + this.m.Variant;
	}

	// Without Modular Vanilla (with it, the plain Man Splitter's onEquip runs instead)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/split_man"));
		this.addSkill(::new("scripts/skills/actives/round_swing"));
		local skill = ::new("scripts/skills/actives/split_shield");
		skill.setApplyAxeMastery(true);
		skill.setFatigueCost(skill.getFatigueCostRaw() + 5);
		this.addSkill(skill);
	}
});
