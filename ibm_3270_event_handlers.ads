with Buffer;
with Byte_Vectors;
with Buffer_Queues;
with Telnet.Event_Handlers;
with Code_Pages;
with IBM_3270.Drivers;
with IBM_3270_Orders;
with Views;
with Pageable_Views;
with JSON_Views;
with Outputable_Views;

package IBM_3270_Event_Handlers is

   type Panel_Type is (
      Null_Panel,
      Query_Terminal,
      Set_Reply_Mode,
      Login_Panel,
      Main_Panel,
      Entity_Panel,
      Identity_Panel,
      Summon_Panel,
      Intent_Panel);

   type IBM_3270_Handler is new Telnet.Event_Handlers.Handler and
     IBM_3270.Drivers.Driver with record
      State       : Panel_Type := Null_Panel;
      Current     : Views.View_Access;
      Pageable    : Pageable_Views.Pageable_Access;
      JSONable    : JSON_Views.JSON_Access;
      Outputable  : Outputable_Views.Outputable_Access;
      RX2         : access Buffer_Queues.Queue;
      TX2         : access Buffer_Queues.Queue;
      Code_Page   : Code_Pages.Code_Page_Access;
      Reply_Modes : IBM_3270_Orders.Reply_Mode_Array;
      Colors      : IBM_3270_Orders.Color_Array;
      Highlights  : IBM_3270_Orders.Highlighting_Array;
   end record;

   procedure To_Physical (
      V         : in out IBM_3270_Handler;
      Bytes_Out : in out Byte_Vectors.Vector;
      P         : Code_Pages.Code_Page_Access;
      Go_Ahead  : in out Boolean);

   procedure From_Physical (
      V        : in out IBM_3270_Handler;
      Bytes_In : Byte_Vectors.Vector;
      P         : Code_Pages.Code_Page_Access);

   procedure Break (V : in out IBM_3270_Handler);

   procedure Initialize (V : in out IBM_3270_Handler);

   procedure Set_RX_TX (
      V  : in out IBM_3270_Handler;
      RX : access Buffer_Queues.Queue;
      TX : access Buffer_Queues.Queue);

   procedure Update_Code_Page (
     D         : in out IBM_3270_Handler;
     Code_Page : Integer;
     Local_Id  : Buffer.Byte);

   procedure Update_Color (
      D : in out IBM_3270_Handler;
      Color : IBM_3270_Orders.Color);

   procedure Update_Highlighting (
      D : in out IBM_3270_Handler;
      Highlighting : IBM_3270_Orders.Highlighting);

   procedure Update_Reply_Mode (
      D : in out IBM_3270_Handler;
      Reply_Mode : IBM_3270_Orders.Reply_Mode);

end IBM_3270_Event_Handlers;
