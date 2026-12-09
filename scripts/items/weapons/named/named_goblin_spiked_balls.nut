// Famed Spiked Bolas: the famed version of the goblins' Bundle of Spiked Bolas.
// Built like the game's own famed throwing weapons: the plain bundle's numbers, then two random improvements from
// named_weapon.randomizeValues, a famed name (goblin style) and one of three looks.
// With Modular Vanilla the numbers are taken from the plain bundle (BaseItemScript), so whatever another mod changes on
// it (Reforged: Reach 0) carries over to the famed one.
this.named_goblin_spiked_balls <- this.inherit("scripts/items/weapons/named/named_weapon", {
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
			this.m.BaseItemScript = "scripts/items/weapons/greenskins/goblin_spiked_balls";

		this.m.ID = "weapon.named_goblin_spiked_balls";
		this.m.NameList = ::FamedThrowing.BolasNames;
		this.m.PrefixList = ::Const.Strings.GoblinWeaponPrefix;	// named like the other famed goblin weapons
		this.m.UseRandomName = false;
		this.m.Description = "Spiked bolas of goblin make: crude to look at, but cunningly weighted to tangle around a target and break whatever they strike.";
		this.m.Categories = "Throwing Weapon, One-Handed";
		this.m.SlotType = ::Const.ItemSlot.Mainhand;
		this.m.ItemType = ::Const.Items.ItemType.Named | ::Const.Items.ItemType.Weapon | ::Const.Items.ItemType.RangedWeapon | ::Const.Items.ItemType.Ammo | ::Const.Items.ItemType.Defensive;
		this.m.AddGenericSkill = true;
		this.m.ShowArmamentIcon = true;
		this.m.IsDroppedAsLoot = true;
		this.m.Value = 1400;	// as the Famed Javelins: the plain bundles cost the same
		this.m.Ammo = 6;
		this.m.AmmoMax = 6;

		// the plain Bundle of Spiked Bolas
		this.m.RangeMin = 2;
		this.m.RangeMax = 4;
		this.m.RangeIdeal = 4;
		this.m.StaminaModifier = -3;
		this.m.RegularDamage = 20;
		this.m.RegularDamageMax = 35;
		this.m.ArmorDamageMult = 0.7;
		this.m.DirectDamageMult = 0.4;
		this.m.ShieldDamage = 0;
		if ("Reach" in this.m)	// Reforged: no reach on throwing weapons
			this.m.Reach = 0;

		this.m.Variant = ::Math.rand(1, 3);
		this.updateVariant();
		this.randomizeValues();
	}

	// Looks: 1 iron balls (art from More Weapon Skins), 2 caged stones, 3 nailed. An empty bundle keeps its look, as the
	// plain bolas do in the base game; with Reforged it shows Reforged's empty bolas picture, as the plain ones do there.
	function updateVariant()
	{
		this.m.ArmamentIcon = "icon_named_goblin_weapon_07_0" + this.m.Variant;
		if (this.m.Ammo > 0 || !::Hooks.hasMod("mod_reforged"))
		{
			this.m.IconLarge = "weapons/ranged/goblin_weapon_07_named_0" + this.m.Variant + ".png";
			this.m.Icon = "weapons/ranged/goblin_weapon_07_named_0" + this.m.Variant + "_70x70.png";
		}
		else
		{
			this.m.IconLarge = "weapons/ranged/rf_goblin_weapon_07_empty.png";
			this.m.Icon = "weapons/ranged/rf_goblin_weapon_07_empty_70x70.png";
		}
		this.m.ShowArmamentIcon = this.m.Ammo > 0;
	}

	// Without Modular Vanilla (with it, the plain bundle's onEquip runs instead and adds its throw)
	function onEquip()
	{
		this.named_weapon.onEquip();
		this.addSkill(::new("scripts/skills/actives/throw_balls"));
	}

	function setAmmo( _a )
	{
		this.weapon.setAmmo(_a);
		this.updateVariant();
		this.updateAppearance();
	}
});
