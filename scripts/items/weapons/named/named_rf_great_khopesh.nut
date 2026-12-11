// Famed Great Khopesh: the famed version of Reforged's Great Khopesh (rf_great_khopesh), the two-handed cleaver of the
// Necrosavant Lords. Built like Reforged's own famed great cleavers (the Famed Kriegsmesser): the plain weapon's numbers
// and skills through BaseItemScript, then the game's usual famed roll (named_weapon.randomizeValues). Named like the
// game's famed cleavers of the ancient dead (the Famed Crypt Cleaver and Khopesh). One look for now.
// Only used when Reforged is installed (the plain Great Khopesh is Reforged's).
this.named_rf_great_khopesh <- this.inherit("scripts/items/weapons/named/named_weapon", {
	m = {},
	function create()
	{
		this.named_weapon.create();
		this.m.Variant = 1;
		this.updateVariant();
		this.m.ID = "weapon.named_rf_great_khopesh";
		this.m.NameList = ::Const.Strings.CleaverNames;
		this.m.PrefixList = ::Const.Strings.OldWeaponPrefix;
		this.m.UseRandomName = false;
		this.m.Description = "A great hooked blade of the old empire, its guard set with a blood-red stone. Necrosavant lords have carried it through the centuries, and it has drunk deep in every one of them.";
		this.m.Value = 4500;	// to the plain Great Khopesh (2800) as the Famed Crypt Cleaver is to the plain one
		this.m.BaseItemScript = "scripts/items/weapons/rf_great_khopesh";
		this.randomizeValues();
	}

	function updateVariant()
	{
		this.m.IconLarge = "weapons/melee/rf_great_khopesh_01_named_0" + this.m.Variant + ".png";
		this.m.Icon = "weapons/melee/rf_great_khopesh_01_named_0" + this.m.Variant + "_70x70.png";
		this.m.ArmamentIcon = "icon_named_rf_great_khopesh_01_0" + this.m.Variant;
	}

	// No onEquip: the plain Great Khopesh's skills come with BaseItemScript (Modular Vanilla, which Reforged requires)
});
