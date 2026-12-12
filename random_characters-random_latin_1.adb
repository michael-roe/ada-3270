with Buffer;
use type Buffer.Byte;

package body Random_Characters.Random_Latin_1 is

   function Random (Gen : Generator) return Wide_Character is
      B : Buffer.Byte;
   begin

      B := R.Random (R.Generator (Gen));
      B := B + 32;
      if B > 126 then
         B := B + 33;
      end if;

      return Wide_Character'Val (B);

   end Random;

   procedure Reset (
      Gen : Generator;
      Initiator : Integer) is
   begin

      R.Reset (R.Generator (Gen), Initiator);

   end Reset;

   procedure Reset (
      Gen : Generator) is
   begin

      R.Reset (R.Generator (Gen));

   end Reset;

end Random_Characters.Random_Latin_1;
