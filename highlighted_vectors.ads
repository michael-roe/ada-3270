with Ada.Containers.Vectors;
with Highlighted_Lines;
use type Highlighted_Lines.Highlighted_Line;

package Highlighted_Vectors is new Ada.Containers.Vectors (
   Index_Type => Natural,
   Element_Type => Highlighted_Lines.Highlighted_Line
);
