package body Random_Characters.Random_Latin_1.Tests is

   procedure Test_Range (T : in out Test_Cases.Test_Case'Class) is
   begin

      null;

   end Test_Range;

   procedure Register_Tests (T : in out Random_Test) is
   begin

      null;

   end Register_Tests;

   function Name (T : Random_Test) return Message_String is
   begin

      return Format ("Random_Characters.Random_Latin_1");

   end Name;

end Random_Characters.Random_Latin_1.Tests;
