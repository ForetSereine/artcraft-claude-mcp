# artcraft-claude-mcp

[English](README.md) | **Français**

Monter des vidéos *à deux* avec Claude dans **FilmCraft** et **EffectCraft** (les applications ArtCraft). Claude travaille dans les fenêtres que tu as déjà ouvertes : il inspecte le projet, importe les médias, place les clips, ajoute effets et images clés, rend des images d'aperçu, et tu vois chaque modification en direct.

Ce dépôt ne contient **pas** de serveur MCP. Les deux applications en intègrent un (`filmcraft-cli mcp` et `effectcraft-cli mcp`, en stdio). Tu trouveras ici tout ce qui l'entoure et qui a pris du temps à mettre au point :

- deux lanceurs qui démarrent les applications en **mode bridge** (port de contrôle ouvert) ;
- un exemple de `claude_desktop_config.json` prêt à adapter ;
- les solutions aux problèmes rencontrés en route (mauvais fichier de config, JSON cassé, transcription absente…).

Testé sous Windows 11 avec FilmCraft 0.20.1 (et une version nightly), EffectCraft 0.24.1 et Claude Desktop du Microsoft Store, en décembre 2026.

## Contenu

| Chemin | Rôle |
| --- | --- |
| `launchers/FilmCraft-bridge.bat` | Lance FilmCraft avec son port de contrôle sur `9876` |
| `launchers/EffectCraft-bridge.bat` | Lance EffectCraft avec son port de contrôle sur `9877` |
| `config/claude_desktop_config.example.json` | Les deux entrées `mcpServers` pour Claude Desktop |

## Prérequis

- Windows 10 ou 11.
- FilmCraft et EffectCraft installés avec l'ArtCraft Launcher (MSI). Les CLI se trouvent dans :
  - `C:\Program Files\ArtCraft\FilmCraft\filmcraft-cli.exe`
  - `C:\Program Files\ArtCraft\EffectCraft\effectcraft-cli.exe`
- Claude Desktop.

## Installation

### 1. Créer le jeton de contrôle FilmCraft

Le bridge de FilmCraft est protégé par un jeton de 64 caractères hexadécimaux. Génère-le dans PowerShell et enregistre-le comme variable d'environnement utilisateur :

```powershell
$b = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
$token = ($b | ForEach-Object { $_.ToString('x2') }) -join ''
[Environment]::SetEnvironmentVariable('FILMCRAFT_CONTROL_TOKEN', $token, 'User')
$token   # copie-le, il servira à l'étape 3
```

EffectCraft n'a besoin de rien ici : la CLI lit automatiquement la clé générée à chaque lancement.

### 2. Récupérer les lanceurs

Copie les deux fichiers `.bat` du dossier `launchers/` où tu veux (le Bureau, c'est pratique). Si tes applications ne sont pas dans le dossier par défaut, modifie la ligne `*_EXE` en haut de chaque fichier.

### 3. Ajouter les serveurs à Claude Desktop

Trouve le bon fichier de config. **C'est le piège :**

| Version de Claude Desktop | Fichier de config |
| --- | --- |
| Microsoft Store | `%LOCALAPPDATA%\Claude-Data\claude_<id>\claude_desktop_config.json` |
| Installateur classique | `%APPDATA%\Claude\claude_desktop_config.json` |

La version Store ignore `%APPDATA%\Claude\`. Si tes serveurs n'apparaissent jamais, tu modifies sans doute le mauvais fichier.

Ensuite :

1. Ferme complètement Claude, sinon il réécrit le fichier en quittant :
   ```powershell
   Stop-Process -Name claude -Force
   ```
2. Fusionne le contenu de `config/claude_desktop_config.example.json` dans l'objet `mcpServers` existant (crée-le s'il manque) et colle ton jeton à la place de `REPLACE_WITH_YOUR_64_HEX_TOKEN`.
3. Vérifie que le JSON est valide avant d'enregistrer :
   ```powershell
   Get-Content "<chemin du claude_desktop_config.json>" -Raw | ConvertFrom-Json | Out-Null
   ```
   Aucune sortie signifie qu'il est valide.

### 4. Lancer dans le bon ordre

1. Ferme toutes les fenêtres FilmCraft et EffectCraft.
2. Lance `FilmCraft-bridge.bat` et `EffectCraft-bridge.bat`.
3. Lance Claude Desktop.

Demande à Claude quelque chose comme *« inspecte le projet FilmCraft ouvert »*. S'il te répond avec ta séquence, c'est bon.

## Ce que Claude peut faire

Les outils viennent des applications elles-mêmes et évoluent avec leurs versions. Avec les versions ci-dessus, on trouve notamment :

- **FilmCraft** : inspecter le projet et les séquences, importer des médias, lancer des commandes de l'éditeur (une par une ou par lot), rendre une image ou un aperçu, et piloter l'interface (capture, clic, glisser, saisie, raccourcis).
- **EffectCraft** : inspecter le projet, les compositions, les calques et leurs propriétés, ajouter des effets et des images clés, modifier des propriétés, annuler et rétablir, rendre une image ou un aperçu, enregistrer, et piloter l'interface.

## Autres modes

- **Headless** (sans fenêtre, sur le CPU) : `"args": ["mcp"]` sans `--bridge`. Pratique pour des tâches scriptées, pas pour monter à deux.
- **Versions récentes de FilmCraft** : `filmcraft-cli mcp` sans option pilote la fenêtre ouverte si *Settings › AI Integrations › Let AI agents use this window* est activé. `--control` et `--bridge` fonctionnent toujours.

## Dépannage

| Symptôme | Cause et solution |
| --- | --- |
| Pas de menu *Développeur* dans les paramètres de Claude Desktop | Modifie le fichier de config à la main (étape 3). |
| Serveurs absents après redémarrage | Mauvais fichier de config (Store ou classique), voir le tableau de l'étape 3. Logs MCP : `%LOCALAPPDATA%\Claude\logs\mcp.log`. |
| Serveurs absents et erreur de lecture dans le log | JSON invalide, souvent un bloc collé après l'accolade finale. Place les entrées dans `mcpServers` et valide (étape 3.3). |
| Tes modifications de la config disparaissent | Claude tournait et l'a réécrite. Ferme-le d'abord. |
| EffectCraft rame sur le CPU | Il a démarré en headless. Passe par le lanceur (mode bridge) ou active l'option AI agents dans l'ArtCraft Launcher. |
| `sequence.transcribe` répond *speech-to-text is not available in this build* | Ta version de FilmCraft est compilée sans Whisper. Les versions publiées depuis le 8 décembre 2026 l'incluent : télécharge l'asset `…-windows-x86_64-nightly.zip` d'une release (pas `.unsigned.zip`, pas `.pkg`, pas *Source code*), décompresse-le et fais pointer `FILMCRAFT_EXE` du lanceur sur son `filmcraft.exe`. Le modèle Whisper est téléchargé dans `%APPDATA%\FilmCraft\models`. |

## Voir aussi

- [craftlink](https://github.com/ForetSereine/craftlink) : le Dynamic Link d'ArtCraft, envoie des clips de FilmCraft vers EffectCraft et ramène le rendu dans la timeline.

## Licence

MIT, voir [LICENSE](LICENSE). FilmCraft, EffectCraft et ArtCraft appartiennent à leurs auteurs ; ce dépôt ne contient que de la configuration et de la documentation.
