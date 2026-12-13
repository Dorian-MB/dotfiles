# leaf

Visionneuse Markdown dans le terminal (`brew install leaf-markdown-viewer`, pas `leaf` qui est un autre outil).
Usage : voir [`cli/USAGE.md`](../cli/USAGE.md).

| Fichier | Rôle |
|---|---|
| `config.toml` | réglages ; ici juste `theme = "macchiato"` |
| `themes/macchiato.toml` | thème `ocean` avec le fond Catppuccin Macchiato `#24273a` en plein (lisible) ; `"reset"` à la place = fond transparent de Ghostty |

Lien : `~/.config/leaf` (`./install.sh leaf`). leaf écrit `history.toml` dans ce dossier, il est dans `.gitignore`.
Toutes les options avec leurs valeurs par défaut : `leaf --config reset` (attention, ça réécrit `config.toml`).

## Touches

Non configurables dans leaf (`?` dans leaf pour toutes les voir).
`Ctrl+P` (recherche floue) est pris par la palette de tuios. Ce qui le remplace :

| Au lieu de `Ctrl+P` | Action |
|---|---|
| `leaf --fuzzy [mot]` | recherche floue depuis le shell (le mot pré-remplit le filtre) |
| `Shift+P` | navigateur de fichiers, dans leaf |
| `Ctrl+H` | fichiers récents (activer `file-history-length` dans `config.toml`) |
