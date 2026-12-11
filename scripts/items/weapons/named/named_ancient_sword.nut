// Famed Ancient Sword: the famed version of the ancient dead's Ancient Sword (ancient/ancient_sword).
// Built like the game's own famed straight swords (the Famed Noble Sword): the plain Ancient Sword's numbers, then two
// random improvements from named_weapon.randomizeValues, a famed name in the old empire's style (like the Famed Khopesh)
// and one of three looks.
// With Modular Vanilla the numbers and skills come from the plain Ancient Sword (BaseItemScript), so whatever another
// mod changes on it (Reforged: Reach 3, a stab in place of the riposte) carries over to the famed one.
this.named_ancient_sword <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla
			this.m.BaseItemScript = "scripts/items/weapons/ancient/ancient_sword";

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.m.ID = "weapon.named_ancient_sword";
		this.m.NameList = ::Const.Strings.SwordNames;
		this.m.PrefixList = ::Const.Strings.OldWeaponPrefix;	// named like the other famed weapons of the ancient dead
		this.m.UseRandomName = false;
		this.m.Description = "A short, straight blade of the old empire, its hilt worked with eagles and laurels by a master smith. Such swords once armed the emperor's own legions; this one has kept its edge through the centuries.";
		this.m.Categories = "Sword, One-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.MeleeWeapon | ::Const.Items.ItemType.OneHanded;
		this.m.IsDoubleGrippable = true;
		this.m.AddGenericSkill = true;
		this.m.ShowQuiver = false;
		this.m.ShowArmamentIcon = true;
		this.m.Value = 2100;	// to the plain Ancient Sword (850) as the Famed Khopesh is to the plain Khopesh

		// the plain Ancient Sword
		this.m.Condition = 42.0;
		this.m.ConditionMax = 42.0;
		this.m.StaminaModifier = -6;
		this.m.RegularDamage = 38;
		this.m.RegularDamageMax = 43;
		this.m.ArmorDamageMult = 0.8;
		this.m.DirectDamageMult = 0.2;
		this.randomizeValues();
	}

	// Three looks, picked at random
	function updateVariant()
	{
		this.m.IconLarge = "weapons/melee/ancient_sword_01_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/melee/ancient_sword_01_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_ancient_sword_01_0" + this.m.Variant;
	}

	// Without Modular Vanilla (with it, the plain Ancient Sword's onEquip runs instead)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/slash"));
		this.addSkill(::new("scripts/skills/actives/riposte"));
	}
});
