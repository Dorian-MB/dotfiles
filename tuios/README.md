# tuios

Config de [TUIOS](https://tuios.dev/), un gestionnaire de fenêtres dans le terminal (fenêtres, espaces de travail, tiling).

- Fichier suivi : `config.toml`. Le dossier entier est lié à `~/.config/tuios` (`./install.sh tuios`).
- L'état d'exécution (sessions, logs) est dans `~/Library/Application Support/tuios`, hors du repo.
- tuios surveille `config.toml` : une modification s'applique tout de suite, sans redémarrage.
- `[startup]` : démarrage en tiling (`tiled = true`) et en daemon (`daemon = true`), comme une session tmux.
- `tuios keybinds list` donne tous les raccourcis, `tuios keybinds doctor` montre les conflits.

## Raccourcis clavier

Calqués sur herdr : un pane herdr = une fenêtre tuios, un onglet herdr = un workspace tuios,
un espace herdr = une session tuios.
Préfixe : **`Ctrl+w`**, puis la touche.

| Touche | Action |
|---|---|
| `Espace` | fenêtre (pane) suivante |
| `Tab` | revenir au pane précédent |
| `t` | nouveau workspace (onglet) |
| `1`…`9` | aller au workspace N |
| `n` / `p` | workspace suivant / précédent |
| `Shift+t` | nouvelle session (espace) |
| `Ctrl+1`…`9` | aller à la session N |
| `Shift+n` / `Shift+p` | session suivante / précédente |
| `a` / `Shift+a` | agent suivant / précédent |
| `(` ou `[` | mode copie |
| `←` `↓` `↑` `→` | focus du pane dans cette direction |
| `c` | sous-préfixe fenêtre (ex-`t` de tuios) |
| `l` | lanceur (ex-`Alt+Espace`) |
| `Ctrl+Espace` | activer/couper le tiling (ex-`Espace`) |
| `,` / `k` / `?` | réglages / gestionnaire de raccourcis / aide |

`Ctrl+p` ouvre la palette de commandes partout ; tout ce qui n'a plus de touche s'y trouve.

**Aucun raccourci `Alt` / `Alt+Shift`** : ils sont pris par AeroSpace. Les défauts de tuios
(`Alt+1…9`, `Alt+flèches`, `Alt+Shift+j/k/n/p`, `Alt+Espace`…) sont vidés (`= []`).
Pour sortir du mode terminal : `Ctrl+w Échap` (au lieu de `Alt+Échap`).

`Ctrl+w` est aussi le préfixe des fenêtres dans nvim et « effacer le mot » dans zsh, comme dans herdr : c'est voulu.
`tuios keybinds doctor` vérifie qu'aucune touche ne fait deux choses.
