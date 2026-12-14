with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;

package Random_Characters.Random_Latin_1_Math.Tests is

   type Random_Test is new Test_Cases.Test_Case with null record;

   procedure Test_Range (T : in out Test_Cases.Test_Case'Class);

   procedure Register_Tests (T : in out Random_Test);

   function Name (T : Random_Test) return Message_String;

end Random_Characters.Random_Latin_1_Math.Tests;
