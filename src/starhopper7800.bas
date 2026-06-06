   ; StarHopper7800
   ; Starter 7800basic source file

   set romsize 128kRAM
   set dlmemory $4000 $7FFF

   set 7800header 'name Star Hopper 7800'

   set zoneheight 16
   set doublewide on   
   displaymode 160A  
   set pokeysupport $450

   ; Banking phase constants for future expansion.
   const PHASE_TITLE = 0
   const PHASE_LEVEL = 1
   const PHASE_GAMEOVER = 2
   const PHASE_CREDITS = 3

   ; Minimal music driver state.
   dim frame = var0
   dim game_phase = var1
   dim music_ptr_lo = $25AA
   dim music_ptr_hi = $25AB
   dim current_song = $25AF

   ; Import graphics
   incgraphic graphics/title_tiles.png 160A 0 1 2 3

   ; Import tile name for title screen
   incmapfile graphics/title.tmx

   characterset title_tiles

   ; Palette Setup
   BACKGRND=$00                  ; Sets the empty screen background (Color 0) 
   P0C1=$26: P0C2=$24: P0C3=$04 ; Background/UI

   frame = 0
   game_phase = PHASE_TITLE
   current_song = 1
   music_ptr_lo = 0
   music_ptr_hi = 0

main
Title_Loop

   frame = frame + 1

   clearscreen

   ; plotmapfile graphics/title.tmx title_tiles 0 0 20 12 
   plotmap title 0 0 0 20 12

   gosub PlayMusic

   ; Fire starts gameplay phase in bank 2.
   if joy0fire1 then goto Start_Level_1 bank2

   ; Select jumps to game-over/credits phase in bank 7.
   if switchselect then goto Start_GameOver bank7

   drawscreen
   goto Title_Loop

StopMusic
   asm
   lda #0
   sta $0451 ; AUDC1
   sta $0453 ; AUDC2
   sta $0455 ; AUDC3
   sta $0457 ; AUDC4
end
   return

PlayMusic
   if !(frame & 1) then return
   asm
   ; Initialize pointer once, then stream every other frame.
   lda music_ptr_hi
   bne .SetupPtr

   lda #1
   sta current_song
   lda #<Song_01_Data
   sta music_ptr_lo
   lda #>Song_01_Data
   sta music_ptr_hi

.SetupPtr
   lda music_ptr_lo
   sta $E2
   lda music_ptr_hi
   sta $E3

   ldy #0
.Loop
   lda ($E2),y
   cmp #$FF
   beq .EndFrame
   cmp #$FE
   beq .EndSong

   tax
   iny
   lda ($E2),y
   sta $0450,x
   iny
   cpy #64
   bcs .EndFrame
   bne .Loop

.EndFrame
   iny
   tya
   clc
   adc music_ptr_lo
   sta music_ptr_lo
   lda music_ptr_hi
   adc #0
   sta music_ptr_hi
   rts

.EndSong
   lda #<Song_01_Data
   sta music_ptr_lo
   lda #>Song_01_Data
   sta music_ptr_hi
   rts

Song_01_Data:
   incbin "music/Song_01_30hz.bin"
end
   return


   bank 2

Start_Level_1
   gosub StopMusic bank1
   music_ptr_lo = 0
   music_ptr_hi = 0
   game_phase = PHASE_LEVEL

Level_1_Loop
   frame = frame + 1
   clearscreen
   drawscreen

   ; Reset returns to title in bank 1.
   if switchreset then goto main bank1

   ; Left difficulty switch advances to level 2 skeleton in bank 3.
   if switchleftb then goto Start_Level_2 bank3

   ; Select routes to game-over/credits skeleton in bank 7.
   if switchselect then goto Start_GameOver bank7

   goto Level_1_Loop


   bank 3

Start_Level_2
   game_phase = PHASE_LEVEL

Level_2_Loop
   frame = frame + 1
   clearscreen
   drawscreen

   if switchreset then goto main bank1
   if switchselect then goto Start_GameOver bank7

   goto Level_2_Loop


   bank 7

Start_GameOver
   game_phase = PHASE_GAMEOVER

GameOver_Loop
   frame = frame + 1
   clearscreen
   drawscreen

   ; Fire advances to credits; reset returns to title.
   if joy0fire1 then goto Start_Credits
   if switchreset then goto main bank1

   goto GameOver_Loop

Start_Credits
   game_phase = PHASE_CREDITS

Credits_Loop
   frame = frame + 1
   clearscreen
   drawscreen

   if switchreset then goto main bank1
   goto Credits_Loop
