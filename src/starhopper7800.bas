   ; StarHopper7800
   ; Starter 7800basic source file

   set romsize 128kRAM

   set 7800header 'name Star Hopper 7800'

   set zoneheight 16
   set doublewide on   
   displaymode 160A  

   ; Import graphics
   incgraphic graphics/title_tiles.png 160A 0 1 2 3

   ; Import tile name for title screen
   incmapfile graphics/title.tmx

   characterset title_tiles

   ; Palette Setup
   BACKGRND=$00                  ; Sets the empty screen background (Color 0)
   P0C1=$26: P0C2=$24: P0C3=$04 ; Background/UI

main

   clearscreen

   ; plotmapfile graphics/title.tmx title_tiles 0 0 20 12 
   plotmap title 0 0 0 20 12


   drawscreen
   goto main
