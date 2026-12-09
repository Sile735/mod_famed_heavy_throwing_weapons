// Famed Heavy Javelins: the famed version of the barbarians' Bundle of Heavy Javelins.
// Built like the game's own famed throwing weapons (Famed Javelins, Famed Throwing Axes): the plain bundle's numbers,
// then two random improvements from named_weapon.randomizeValues (damage, armor damage, ignore armor, ammo, accuracy,
// fatigue, durability), a famed name and one of three looks.
// With Modular Vanilla the numbers are taken from the plain bundle (BaseItemScript), so whatever another mod changes on
// it (Reforged: Reach 0, +1 fatigue on its throw) carries over to the famed one, as Reforged does for the game's own.
this.named_heavy_javelin <- this.inherit("scripts/items/weapons/named/named_weapon", {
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
			this.m.BaseItemScript = "scripts/items/weapons/barbarians/heavy_javelin";

		this.m.ID = "weapon.named_heavy_javelin";
		this.m.NameList = ::Const.Strings.JavelinNames;
		this.m.PrefixList = ::Const.Strings.BarbarianPrefix;		// named like the other famed barbarian weapons
		this.m.SuffixList = ::Const.Strings.BarbarianSuffix;
		this.m.UseRandomName = false;
		this.m.Description = "Heavy javelins of the northern tribes, forged with uncommon care and decorated by the warriors who carried them to war. Harder to throw and hit with, but more impactful.";
		this.m.Categories = "Throwing Weapon, One-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.RangedWeapon | ::Const.Items.ItemType.Ammo | ::Const.Items.ItemType.Defensive;
		this.m.AddGenericSkill = true;
		this.m.ShowArmamentIcon = true;
		this.m.IsDroppedAsLoot = true;
		this.m.Value = 2100;	// the plain bundle costs 1.5 times a plain javelin bundle, so this costs 1.5 times the Famed Javelins (1400)
		this.m.Ammo = 5;
		this.m.AmmoMax = 5;

		// the plain Bundle of Heavy Javelins
		this.m.RangeMin = 1;
		this.m.RangeMax = 4;
		this.m.RangeIdeal = 4;
		this.m.StaminaModifier = -8;
		this.m.RegularDamage = 35;
		this.m.RegularDamageMax = 50;
		this.m.ArmorDamageMult = 0.8;
		this.m.DirectDamageMult = 0.45;
		this.m.ShieldDamage = 0;
		this.m.AdditionalAccuracy = -5;
		if ("Reach" in this.m)	// Reforged: no reach on throwing weapons
			this.m.Reach = 0;

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.randomizeValues();
	}

	// Looks: 1 raven-fletched, 2 bone-tipped, 3 chieftain's. An empty bundle shows the plain javelin bag, like the game's
	// own famed javelins.
	function updateVariant()
	{
		this.m.ArmamentIcon = "icon_named_javelins_heavy_0" + this.m.Variant;
		if (this.m.Ammo > 0)
		{
			this.m.IconLarge = "weapons/ranged/javelins_heavy_01_named_0" + this.m.Variant + ".png";
			this.m.Icon = "weapons/ranged/javelins_heavy_01_named_0" + this.m.Variant + "_70x70.png";
			this.m.ShowArmamentIcon = true;
		}
		else
		{
			this.m.IconLarge = "weapons/ranged/javelins_01_bag.png";
			this.m.Icon = "weapons/ranged/javelins_01_bag_70x70.png";
			this.m.ShowArmamentIcon = false;
		}
	}

	// Without Modular Vanilla (with it, the plain bundle's onEquip runs instead and adds its throw)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/throw_javelin"));
	}

	function setAmmo( _a )
	{
		this.weapon.setAmmo(_a);
		this.updateVariant();
		this.updateAppearance();
	}
});
