with Ada.Numerics.Discrete_Random;
with IBM_3270_Orders;

package Random_Highlighting is
   new Ada.Numerics.Discrete_Random (
      Result_Subtype => IBM_3270_Orders.Highlighting);
