using BaseLib.Abstracts;
using Spiderman.SpidermanCode.Extensions;
using Godot;

namespace Spiderman.SpidermanCode.Character;

public class SpidermanPotionPool : CustomPotionPoolModel
{
    public override Color LabOutlineColor => Spiderman.Color;
    

    public override string BigEnergyIconPath => "charui/big_energy.png".ImagePath();
    public override string TextEnergyIconPath => "charui/text_energy.png".ImagePath();
}