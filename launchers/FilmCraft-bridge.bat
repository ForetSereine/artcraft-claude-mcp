@echo off
rem Starts FilmCraft with its control port open so Claude can drive this window.
rem Lance FilmCraft avec son port de controle ouvert pour que Claude pilote la fenetre.
rem Close every FilmCraft window first. / Ferme d'abord toutes les fenetres FilmCraft.

set "FILMCRAFT_EXE=C:\Program Files\ArtCraft\FilmCraft\filmcraft.exe"
rem Nightly build (Whisper transcription) / Version nightly (transcription Whisper) :
rem set "FILMCRAFT_EXE=%USERPROFILE%\FilmCraft-nightly\filmcraft.exe"

set "FILMCRAFT_PORT=9876"

if not exist "%FILMCRAFT_EXE%" (
  echo FilmCraft not found / introuvable : "%FILMCRAFT_EXE%"
  echo Edit FILMCRAFT_EXE at the top of this file. / Modifie FILMCRAFT_EXE en haut de ce fichier.
  pause
  exit /b 1
)

if not defined FILMCRAFT_CONTROL_TOKEN (
  echo Warning / Attention : FILMCRAFT_CONTROL_TOKEN is not set / n'est pas defini. See README.
)

start "" "%FILMCRAFT_EXE%" --control %FILMCRAFT_PORT%
