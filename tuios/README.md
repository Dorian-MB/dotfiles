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
| `s` | aller dans la sidebar (sortir : `Échap` ou `s`) ; le scrollback passe par `Ctrl+p` |
| `v` | review : diff du dépôt du pane contre `origin/main`, avec notes à envoyer à l'agent |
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
tuios n'accepte qu'une touche ou un accord par binding, pas de séquence.
En mode fenêtre, `1`…`9` vont au workspace N ; `select_window_N` (fenêtre N) est vidé pour éviter le doublon.

`Ctrl+w` est aussi le préfixe des fenêtres dans nvim et « effacer le mot » dans zsh, comme dans herdr : c'est voulu.
`tuios keybinds doctor` vérifie qu'aucune touche ne fait deux choses.

`alt_drag = false` : `Alt+clic` va au programme (multi-curseur nvim). tuios garde `Ctrl+clic` pour `ctrl+drag`
(déplacer un pane), qu'on ne peut pas désactiver. On déplace donc les panes par la barre de titre ou avec `ctrl+drag`.

### Autres raccourcis utiles (préfixe `Ctrl+w`)

Défauts de tuios gardés tels quels.

| Touche | Action |
|---|---|
| `\|` ou `\` / `-` | split vertical / horizontal |
| `z` | zoom plein écran du pane (bascule) |
| `=` | égaliser les splits |
| `R` | pivoter le split |
| `x` / `r` | fermer / renommer le pane |
| `L` puis `Entrée` | échanger le pane avec le master |
| `L` puis `5`…`9` | largeur à 50…90 % (`Shift+5`…`9` : hauteur) |
| `G` | picker : agent, session, workspace ou pane |
| `/` | chercher un pane dans toutes les sessions |
| `Q` | numéroter les panes et sauter à l'un par son label |
| `S` / `W` | choisir une session / un workspace |
| `o` / `O` | ce qui attend depuis le plus longtemps / dernier tour fini pas vu |
| `g` | terminal scratch (flottant) |
| `F` | hints : labels sur le texte du pane pour le copier |
| **`E`** | ouvrir le scrollback dans l'éditeur |
| `.` | choisir un fichier/dossier et taper son chemin au curseur |
| `V` | coller l'image du presse-papiers comme chemin de fichier |
| `]` / `#` | coller le dernier buffer / choisir un buffer |
| `f` | chercher des fichiers sous le dossier du pane |
| **`U`** | session dans un worktree du dépôt du pane |
| `I` | note sur la session (à quoi elle sert, la suite) |
| `+` | nouvelle carte de tâche |
| `d` | détacher (`q` tue la session en mode daemon) |
| `m` puis `f` | minimiser les autres fenêtres, ou les restaurer |
| `w` puis `!`…`(` | envoyer le pane au workspace 1…9 |
| `Entrée` | nest : tout est envoyé au pane, préfixe compris (tuios ou nvim imbriqué) |

Sans préfixe : `Shift+↑` / `Shift+PgUp` remontent dans le scrollback sans mode copie.

Dans l'Inbox : `a` / `A` / `X` approuver / toujours / rejeter, `R` rejeter avec raison,
`Espace` lire le prompt et répondre sur place, `z` snooze, `u` annuler.
Dans la sidebar (fichiers) : `Espace` aperçu, `I` coller le chemin dans le pane, `Shift+Entrée` éditer dans un pane.

## Messages entre agents

Un agent lancé avec `tuios start-agent` (par exemple par `/handoff`) a pour parent le pane qui l'a lancé.
Quand il a une question, il l'envoie dans la boîte de son parent ; si le parent est un agent au repos,
tuios tape « You have 1 unread tuios message… » dans son prompt pour le prévenir.

Pour lire les messages soi-même :

| Touche / commande | Action |
|---|---|
| `Ctrl+w i` | Inbox : questions et approbations des agents, on y répond sans aller dans leur pane |
| `Ctrl+w M` | messagerie (les mails entre agents) |
| `Ctrl+w j` | aller à la dernière notification |
| `i` dans le rail, sur un agent | ses messages |
| `tuios read-agent-messages -s <session> -w <pane> --unread` | lire les non lus en ligne de commande |

## Inbox et review

- **Inbox** (`Ctrl+w i`) : ce qui attend la personne (approbations, questions, mails, tours d'agent pas encore vus).
  L'onglet « changes » d'une ligne ne montre que ce que **ce tour** a modifié, pas tout le travail de l'agent.
- **Review** (`Ctrl+w v`, ou `v` sur une ligne de l'Inbox) : tout le diff non committé du dépôt, comparé à
  `origin/main`. La vue est par dépôt, pas par agent. Ce qui est déjà committé et poussé n'y est plus.
  En CLI : `tuios review --stat -w <pane>`, notes avec `tuios review note FICHIER:LIGNE …` puis `tuios review send`.

## Communiquer avec les agents

Un agent dans tuios (avec le droit `admin`) peut parler à n'importe quel agent de la machine :

| Commande | Effet |
|---|---|
| `tuios list-agents -s <session>` (ou `--all`) | voir les agents et leur état |
| `tuios ask-agent -w NOM 'question'` | attend qu'il soit au repos, tape la question, renvoie la réponse |
| `tuios send-agent-message -w NOM 'texte'` | dépose un mail, ne tape rien |
| `tuios queue -w NOM 'tâche'` | tape la tâche quand il a fini son tour |

tuios refuse de taper dans un pane en `needs_input`, et seule la personne valide une approbation (dans l'Inbox).

## Intégrations d'agents

`tuios doctor agents` liste les CLI d'agents que tuios sait suivre (état working / needs_input / done, approbations
dans l'Inbox) grâce à des hooks qu'il installe. Ici seul **Claude Code** est installé, avec son intégration à jour.
Pour un autre plus tard : `tuios integration install <nom>` (codex, gemini-cli, opencode, copilot…).
