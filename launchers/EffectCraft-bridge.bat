@echo off
rem Starts EffectCraft with its control port open so Claude can drive this window (and the GPU).
rem Lance EffectCraft avec son port de controle ouvert pour que Claude pilote la fenetre (et le GPU).
rem Close every EffectCraft window first. / Ferme d'abord toutes les fenetres EffectCraft.

set "EFFECTCRAFT_EXE=C:\Program Files\ArtCraft\EffectCraft\effectcraft.exe"
set "EFFECTCRAFT_PORT=9877"

if not exist "%EFFECTCRAFT_EXE%" (
  echo EffectCraft not found / introuvable : "%EFFECTCRAFT_EXE%"
  echo Edit EFFECTCRAFT_EXE at the top of this file. / Modifie EFFECTCRAFT_EXE en haut de ce fichier.
  pause
  exit /b 1
)

start "" "%EFFECTCRAFT_EXE%" --control %EFFECTCRAFT_PORT%
