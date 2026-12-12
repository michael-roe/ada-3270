with Ada.Text_IO;
with AUnit.Assertions; use AUnit.Assertions;

package body Random_Characters.Random_Latin_1.Tests is

   procedure Test_Range (T : in out Test_Cases.Test_Case'Class) is
      G : Random_Characters.Random_Latin_1.Generator;
      C : Wide_Character;
   begin

      Reset (G);

      for J in 1 .. 1024 loop

         C := Random (G);

         Assert (Wide_Character'Pos (C) > 31,
            "Random Latin_1 was a control character");

         Assert (Wide_Character'Pos (C) < 127 or
            Wide_Character'Pos (C) > 159,
            "Random Latin_1 was in the C1 range");

         Assert (Wide_Character'Pos (C) < 256,
            "Random Latin_1 was greater than 255");

      end loop;

   end Test_Range;

   procedure Register_Tests (T : in out Random_Test) is
   begin

      AUnit.Test_Cases.Registration.Register_Routine (
         T, Test_Range'Access, "Test_Range");

   end Register_Tests;

   function Name (T : Random_Test) return Message_String is
   begin

      return Format ("Random_Characters.Random_Latin_1");

   end Name;

end Random_Characters.Random_Latin_1.Tests;
