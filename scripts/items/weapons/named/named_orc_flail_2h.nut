// Famed Berserk Chain: the famed version of the orcs' two-handed flail (greenskins/orc_flail_2h).
// Built like the game's own famed orc weapons: the plain Berserk Chain's numbers, then two random improvements from
// named_weapon.randomizeValues, a famed name and one of three looks.
// With Modular Vanilla the numbers and skills are taken from the plain Berserk Chain (BaseItemScript), so whatever another
// mod changes on it (Reforged: Reach 5, 60-110 damage) carries over to the famed one.
this.named_orc_flail_2h <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla
			this.m.BaseItemScript = "scripts/items/weapons/greenskins/orc_flail_2h";

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.m.ID = "weapon.named_orc_flail_2h";
		this.m.NameList = ::Const.Strings.TwoHandedFlailNames;
		this.m.UseRandomName = false;
		this.m.Description = "A length of heavy chain ending in something no smith would call a weapon, swung by an orc who made it his own. Too heavy for the average human to wield, it comes over any shield and through any helmet.";
		this.m.Categories = "Flail, Two-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.BlockedSlotType = ::Const.ItemSlot.Offhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.TwoHanded;
		this.m.IsAoE = true;
		this.m.EquipSound = ::Const.Sound.ArmorLeatherImpact;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.Value = 2900;	// the plain one is 1300

		// the plain Berserk Chain
		this.m.ShieldDamage = 0;
		this.m.Condition = 64.0;
		this.m.ConditionMax = 64.0;
		this.m.StaminaModifier = -30;
		this.m.RegularDamage = 50;
		this.m.RegularDamageMax = 100;
		this.m.ArmorDamageMult = 1.25;
		this.m.DirectDamageMult = 0.3;
		this.m.ChanceToHitHead = 15;
		this.m.FatigueOnSkillUse = 5;
		this.randomizeValues();
	}

	// Three looks, picked at random
	function updateVariant()
	{
		this.m.IconLarge = "weapons/melee/orc_flail_two_handed_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/melee/orc_flail_two_handed_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_orc_weapon_05_0" + this.m.Variant;
	}

	// Without Modular Vanilla (with it, the plain Berserk Chain's onEquip runs instead)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/pound"));
		this.addSkill(::new("scripts/skills/actives/thresh"));
	}
});
