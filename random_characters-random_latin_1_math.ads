with Ada.Numerics.Discrete_Random;
with Buffer;

package Random_Characters.Random_Latin_1_Math is

   type Generator is limited private;

   function Random (Gen : Generator) return Wide_Character;

   procedure Reset (
      Gen : Generator;
      Initiator : Integer);

   procedure Reset (
      Gen : Generator);

private

   subtype Random_Val is Buffer.Byte range 0 .. 195;

   package R is new Ada.Numerics.Discrete_Random (
      Result_Subtype => Random_Val);

   type Generator is new R.Generator;

end Random_Characters.Random_Latin_1_Math;
