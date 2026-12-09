// Famed Heavy Throwing Axes: the famed version of the barbarians' Bundle of Heavy Throwing Axes.
// Built like the game's own famed throwing weapons: the plain bundle's numbers, then two random improvements from
// named_weapon.randomizeValues, a famed name and one of three looks.
// With Modular Vanilla the numbers are taken from the plain bundle (BaseItemScript), so whatever another mod changes on
// it (Reforged: Reach 0, +1 fatigue on its throw) carries over to the famed one.
this.named_heavy_throwing_axe <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function isAmountShown()
	{
		return true;
	}

	function getAmountString()
	{
		return this.m.Ammo + "/" + this.m.AmmoMax;
	}

	function create()
	{
		this.named_weapon.create();
		if ("BaseItemScript" in this.m)	// Modular Vanilla
			this.m.BaseItemScript = "scripts/items/weapons/barbarians/heavy_throwing_axe";

		this.m.ID = "weapon.named_heavy_throwing_axe";
		this.m.NameList = ::Const.Strings.ThrowingAxeNames;
		this.m.PrefixList = ::Const.Strings.BarbarianPrefix;		// named like the other famed barbarian weapons
		this.m.SuffixList = ::Const.Strings.BarbarianSuffix;
		this.m.UseRandomName = false;
		this.m.Description = "Heavy throwing axes of the northern tribes, well-balanced for their weight and decorated by the warriors who carried them to war. Difficult to throw and hit with, but deadly.";
		this.m.Categories = "Throwing Weapon, One-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.RangedWeapon | ::Const.Items.ItemType.Ammo | ::Const.Items.ItemType.Defensive;
		this.m.AddGenericSkill = true;
		this.m.ShowArmamentIcon = true;
		this.m.IsDroppedAsLoot = true;
		this.m.Value = 2100;	// 1.5 times the Famed Throwing Axes (1400), as the plain bundles compare
		this.m.Ammo = 5;
		this.m.AmmoMax = 5;

		// the plain Bundle of Heavy Throwing Axes
		this.m.RangeMin = 2;
		this.m.RangeMax = 4;
		this.m.RangeIdeal = 4;
		this.m.StaminaModifier = -6;
		this.m.RegularDamage = 30;
		this.m.RegularDamageMax = 50;
		this.m.ArmorDamageMult = 1.15;
		this.m.DirectDamageMult = 0.3;
		this.m.ShieldDamage = 0;
		this.m.ChanceToHitHead = 5;
		this.m.AdditionalAccuracy = -5;
		if ("Reach" in this.m)	// Reforged: no reach on throwing weapons
			this.m.Reach = 0;

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.randomizeValues();
	}

	// Looks: 1 blood-dipped, 2 bone-hafted, 3 feathered. An empty bundle shows the plain throwing axe bag, like the
	// game's own famed throwing axes.
	function updateVariant()
	{
		this.m.ArmamentIcon = "icon_named_throwing_axes_heavy_0" + this.m.Variant;
		if (this.m.Ammo > 0)
		{
			this.m.IconLarge = "weapons/ranged/throwing_axes_heavy_01_named_0" + this.m.Variant + ".png";
			this.m.Icon = "weapons/ranged/throwing_axes_heavy_01_named_0" + this.m.Variant + "_70x70.png";
			this.m.ShowArmamentIcon = true;
		}
		else
		{
			this.m.IconLarge = "weapons/ranged/throwing_axes_01_bag.png";
			this.m.Icon = "weapons/ranged/throwing_axes_01_bag_70x70.png";
			this.m.ShowArmamentIcon = false;
		}
	}

	// Without Modular Vanilla (with it, the plain bundle's onEquip runs instead and adds its throw)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/throw_axe"));
	}

	function setAmmo( _a )
	{
		this.weapon.setAmmo(_a);
		this.updateVariant();
		this.updateAppearance();
	}
});
