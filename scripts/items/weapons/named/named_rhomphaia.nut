// Famed Rhomphaia: the famed version of the ancient dead's Rhomphaia (ancient/rhomphaia).
// Built like the game's own famed two-handed swords: the plain Rhomphaia's numbers, then two random improvements from
// named_weapon.randomizeValues, a famed name in the old empire's style (like the Famed Khopesh) and one of three looks.
// With Modular Vanilla the numbers and skills come from the plain Rhomphaia (BaseItemScript), so whatever another mod
// changes on it (Reforged: Reach 6, cheaper Split and Swing) carries over to the famed one.
this.named_rhomphaia <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla
			this.m.BaseItemScript = "scripts/items/weapons/ancient/rhomphaia";

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.m.ID = "weapon.named_rhomphaia";
		this.m.NameList = ::Const.Strings.SwordNames;
		this.m.PrefixList = ::Const.Strings.OldWeaponPrefix;	// named like the other famed weapons of the ancient dead
		this.m.UseRandomName = false;
		this.m.Description = "A long, curved blade of the old empire, sharpened on one side only. Carried by the honor guard of a forgotten emperor, it has outlasted its bearers by centuries and still cuts true.";
		this.m.Categories = "Sword, Two-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.BlockedSlotType = ::Const.ItemSlot.Offhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.TwoHanded;
		this.m.IsAgainstShields = false;
		this.m.IsAoE = true;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.Value = 3200;	// to the plain Rhomphaia (1300) as the Famed Khopesh is to the plain Khopesh

		// the plain Rhomphaia
		this.m.ShieldDamage = 0;
		this.m.Condition = 42.0;
		this.m.ConditionMax = 42.0;
		this.m.StaminaModifier = -10;
		this.m.RegularDamage = 45;
		this.m.RegularDamageMax = 65;
		this.m.ArmorDamageMult = 1.05;
		this.m.DirectDamageMult = 0.2;
		this.m.ChanceToHitHead = 5;
		this.randomizeValues();
	}

	// Three looks, picked at random
	function updateVariant()
	{
		this.m.IconLarge = "weapons/melee/romphaia_01_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/melee/romphaia_01_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_rhomphaia_01_0" + this.m.Variant;
	}

	// Without Modular Vanilla (with it, the plain Rhomphaia's onEquip runs instead)
	function onEquip()
	{
		this.named_weapon.onEquip();
		local slash = ::new("scripts/skills/actives/slash");
		slash.m.FatigueCost = 13;
		this.addSkill(slash);
		this.addSkill(::new("scripts/skills/actives/split"));
		this.addSkill(::new("scripts/skills/actives/swing"));
	}
});
