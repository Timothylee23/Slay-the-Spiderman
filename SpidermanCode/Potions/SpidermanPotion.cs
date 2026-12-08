using BaseLib.Abstracts;
using BaseLib.Extensions;
using BaseLib.Utils;
using Spiderman.SpidermanCode.Character;
using Spiderman.SpidermanCode.Extensions;

namespace Spiderman.SpidermanCode.Potions;

[Pool(typeof(SpidermanPotionPool))]
public abstract class SpidermanPotion : CustomPotionModel
{
	public override string? CustomPackedImagePath =>
		$"{Id.Entry.RemovePrefix().ToLowerInvariant()}.png".PotionImagePath();
	public override string? CustomPackedOutlinePath =>
		$"{Id.Entry.RemovePrefix().ToLowerInvariant()}.png".PotionOutlineImagePath();
}