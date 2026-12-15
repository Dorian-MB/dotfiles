# Git : antisèche

> Règle d'or : un commit perdu se retrouve presque toujours avec `git reflog`. Avant une commande risquée (⚠️), regarde `git status` et `git log --oneline -5`.

## Indexé / non indexé

```
fichiers modifiés  ──git add──▶  index (staging)  ──git commit──▶  commit
   « non indexées »                « indexées »
```

- **Non indexées** (unstaged) : modifiées sur le disque, pas dans le prochain commit. Voir : `git diff`.
- **Indexées** (staged) : passées par `git add`, iront dans le prochain commit. Voir : `git diff --staged`.

L'index est une salle d'attente : on y choisit ce qui part dans le commit, donc on peut faire plusieurs commits propres à partir d'un même lot de modifs (ex. `git add -p` pour indexer seulement le correctif, committer, puis la feature). Un fichier peut être dans les deux états à la fois si on le modifie après `git add`.

Lazygit, panneau fichiers (`2`) : `espace` bascule l'état ; vert = indexé, rouge = non indexé.

## Base (rappel)

```sh
git status -sb                  # fichiers modifiés/indexés, en version courte
                                # + combien de commits d'avance/de retard sur le remote
git add -p                      # git montre chaque bloc modifié et demande s'il faut l'indexer
                                # (y oui, n non, s découper en plus petit, q quitter)
git commit -m "msg"             # enregistre ce qui est indexé dans un nouveau commit
git push / git pull             # envoyer tes commits au remote / récupérer les siens
git switch <branche>            # aller sur une autre branche (switch -c <nom> : la créer et y aller)
git diff                        # ce qui a changé et n'est pas encore indexé
                                # --staged : ce qui est indexé · --no-index f1 f2 : comparer 2 fichiers quelconques
```

## Désigner un commit : `<sha>`, `HEAD~n`

`<sha>` = l'identifiant d'un commit, à remplacer sans les `< >` (les 7 premiers caractères suffisent) :

```
717e6d6 remove skill        ← git log --oneline (ou panneau commits de lazygit)
df9ecfe update tuios
```

`HEAD` = le commit où tu es ; `HEAD~1` celui d'avant, `HEAD~5` cinq crans plus haut. `<sha>~1` = le parent de `<sha>`.

## Corriger un commit

```sh
git commit --amend -m "nouveau msg"     # remplace le message du DERNIER commit
                                        # (pour un commit plus ancien : rebase -i, ci-dessous)
git commit --amend --no-edit            # ajoute ce qui est indexé au dernier commit, message inchangé
                                        # (utile pour un fichier oublié)
git rebase -i HEAD~5                    # ouvre la liste des 5 derniers commits pour les renommer,
                                        # fusionner, supprimer ou réordonner (détail ci-dessous)
git commit --fixup <sha>                # crée un commit « fixup! … » qui corrige un commit plus ancien,
git rebase -i --autosquash <sha>~1      # puis celui-ci le fusionne tout seul dans <sha> (juste enregistrer/fermer)
```

### `git rebase -i HEAD~n`

Ouvre la liste des n derniers commits (plus ancien en haut). Remplace `pick` en début de ligne, enregistre, ferme :
`reword` renommer · `squash`/`fixup` fusionner dans celui du dessus (messages combinés / gardé) · `drop` supprimer · `edit` s'arrêter pour modifier (puis `--continue`). Déplacer les lignes = réordonner.

Déjà poussé ? Après amend/rebase, l'historique a changé : `git push --force-with-lease` (refuse si quelqu'un a poussé entre-temps, contrairement à `--force`).

## Annuler

| Je veux… | Commande |
|---|---|
| jeter les modifs d'un fichier | `git restore <fichier>` ⚠️ |
| désindexer (garder les modifs) | `git restore --staged <fichier>` |
| défaire le dernier commit, garder les modifs indexées | `git reset --soft HEAD~1` |
| …garder les modifs non indexées | `git reset HEAD~1` |
| …tout jeter | `git reset --hard HEAD~1` ⚠️ |
| annuler un commit déjà poussé | `git revert <sha>` : ajoute un commit inverse, l'historique reste intact (≠ `reset` qui l'efface) |
| supprimer les fichiers non suivis | `git clean -n` (aperçu) puis `git clean -fd` ⚠️ |
| revenir à l'état du remote | `git fetch && git reset --hard origin/main` ⚠️ |

## Retrouver ce qui est « perdu »

```sh
git reflog                      # journal de tous les commits où tu as été (même après amend, reset, rebase)
                                # HEAD@{0} = maintenant, HEAD@{2} = deux actions plus tôt
git reset --hard HEAD@{2}       # ramène ta branche à cet état ⚠️ (modifs non commitées perdues)
git branch sauvetage <sha>      # alternative sans risque : crée une branche sur le commit retrouvé
```

## Rebase / merge en cours (conflits)

```sh
git status                      # liste les fichiers en conflit (« both modified »)
# ouvrir chaque fichier, garder la bonne version entre <<<<<<< ======= >>>>>>>, puis :
git add <fichier>               # marque le conflit de ce fichier comme résolu
git rebase --continue           # passe au commit suivant du rebase (merge : git merge --continue)
git rebase --skip               # abandonne le commit en conflit et continue avec les suivants
git rebase --abort              # annule tout le rebase, la branche redevient comme avant
git rebase --quit               # arrête le rebase mais laisse les branches telles qu'elles sont
                                # (pour l'erreur « cannot lock ref … expected … »)

# merge en conflit : même résolution (git add <fichier>), puis :
git commit --no-edit            # conclut le merge avec le message par défaut « Merge branch … »
                                # (= git merge --continue, sans ouvrir l'éditeur)
git merge --abort               # annule le merge, la branche redevient comme avant
```

Ne pas changer de branche pendant un rebase : le finir ou l'annuler d'abord.

## Remote / synchro

```sh
git fetch                       # télécharge les nouveautés du remote (origin/main…)
                                # sans modifier ta branche : tu peux regarder avant de fusionner
git pull --rebase               # fetch, puis replace tes commits locaux après ceux du remote
                                # historique en ligne droite, sans commit « Merge branch… »
git config --global pull.rebase true   # fait de --rebase le comportement par défaut de git pull
git push -u origin <branche>    # premier push d'une nouvelle branche ; -u relie la branche locale
                                # au remote, ensuite un simple git push suffit
git push --force-with-lease     # écrase le remote après amend/rebase, mais refuse si
                                # quelqu'un d'autre a poussé entre-temps
git remote -v                   # affiche les adresses des remotes (origin = d'où tu as cloné)
```

## Branches

```sh
git branch -a                   # liste les branches locales et celles du remote (remotes/origin/…)
git branch -d <b>               # supprime la branche locale, refuse si son travail n'est pas fusionné
                                # -D supprime quand même ⚠️
git push origin --delete <b>    # supprime la branche sur le remote (GitHub)
git branch -m <nouveau-nom>     # renomme la branche où tu es
git merge <b>                   # intègre les commits de <b> dans ta branche actuelle
                                # (crée un commit de merge si les deux ont divergé)
git rebase main                 # rejoue tes commits par-dessus le dernier main
                                # comme si tu étais parti de là : historique linéaire
git cherry-pick <sha>           # recopie UN commit d'une autre branche sur ta branche actuelle
```

## Faire une MR / PR

```sh
git switch main && git pull     # partir d'un main à jour
git switch -c <b>               # crée la branche de travail et s'y place
# ... git add / git commit ...
git push -u origin <b>          # publie la branche, puis ouvrir la MR sur GitLab/GitHub
                                # (le lien est affiché dans la sortie du push)

# main a avancé pendant la MR → mettre la branche à jour, au choix :
git fetch && git rebase origin/main      # historique linéaire, puis git push --force-with-lease
git fetch && git merge origin/main       # sans réécrire l'historique, puis git push
                                         # conflits : voir « Rebase / merge en cours »

# retours de review : nouveaux commits + git push (ou fixup + rebase -i --autosquash)
# après fusion de la MR :
git switch main && git pull && git branch -d <b>
                                # -d refuse si la MR a été squashée : -D dans ce cas
```

## Mettre de côté

```sh
git stash                       # met tes modifs en cours de côté et rend le dossier propre
                                # (pour changer de branche ou faire un pull) ; -u inclut les fichiers nouveaux
git stash list                  # liste ce qui est mis de côté (stash@{0} = le plus récent)
git stash pop                   # réapplique le dernier stash et le supprime de la liste
                                # apply : réapplique mais le garde
git stash drop                  # supprime le dernier stash sans l'appliquer ⚠️
```

## Inspecter l'historique

```sh
git log --oneline --graph --all # tous les commits de toutes les branches, une ligne chacun,
                                # avec le dessin des branches et fusions
git log -p <fichier>            # chaque commit qui a touché ce fichier, avec ce qu'il a changé
git log -S "texte"              # trouve les commits qui ont ajouté ou supprimé ce texte
                                # (« quand cette fonction a-t-elle disparu ? »)
git show <sha>                  # message, auteur et modifications d'un commit
git blame <fichier>             # pour chaque ligne : le dernier commit qui l'a modifiée, et son auteur
git diff main..<b>              # ce qui change entre main et la branche <b>
git bisect start / bad / good <sha>   # recherche par dichotomie du commit qui a introduit un bug :
                                # tu dis bad/good à chaque étape, git trouve le coupable (bisect reset pour finir)
```

## Divers utiles

```sh
git tag v1.0 && git push --tags         # pose une étiquette fixe (version) sur le commit actuel
                                        # et l'envoie au remote (les tags ne partent pas avec un push normal)
git rm --cached <fichier>               # git arrête de suivre le fichier mais le laisse sur le disque
                                        # (à faire après l'avoir ajouté au .gitignore)
git commit --allow-empty -m "msg"       # commit sans aucune modif, pour relancer une CI
```

## Worktrees (plusieurs agents en parallèle)

Un worktree = un 2e dossier de travail du même dépôt, sur une autre branche. Chaque agent a ses
propres fichiers, donc deux agents ne s'écrasent pas, et l'historique (.git) est partagé.

```sh
git worktree add -b branche1 ../path1               # crée la branche branche1 et son dossier
                                                    # ../path1 (partant de la branche actuelle)
git worktree add ../path2 branche2                  # dossier sur une branche qui existe déjà
git worktree add -b branche3 ../path3 origin/main   # partir du main du remote plutôt que de ta branche
git worktree list                                   # tous les worktrees, leur branche et leur commit
cd ../path1 && claude                               # lancer un agent dedans : il ne voit que ce dossier
git merge branche1                                  # depuis le dossier principal : récupérer son travail
                                                    # (ou git cherry-pick <sha> pour un seul commit)
git worktree remove ../path1                        # supprime le dossier (refuse s'il reste des modifs
                                                    # non commitées ; --force ⚠️) — la branche reste
git branch -d branche1                              # puis supprimer la branche une fois fusionnée
git worktree prune                                  # nettoie les worktrees dont le dossier a été
                                                    # supprimé à la main (rm -rf)
```

À savoir :
- Une branche ne peut être active que dans **un seul** worktree à la fois (`already checked out`) :
  une branche par agent.
- Les fichiers ignorés ne sont **pas** copiés : `.env`, `node_modules`, `.venv`… → réinstaller ou copier
  dans chaque worktree.
- Les commits faits dans un worktree sont visibles partout tout de suite (même `.git`), pas besoin de push.
- Mettre les worktrees **hors** du dépôt (`../…`), sinon ils apparaissent comme fichiers non suivis.
- Claude Code sait le faire seul : sous-agents avec `isolation: "worktree"` (dossier temporaire,
  supprimé s'il n'a rien changé).
- lazygit : panneau branches (`3`), onglet Worktrees (`]` pour changer d'onglet).

## Équivalents lazygit

| Action | Touche |
|---|---|
| panneaux : status / fichiers / branches / commits / stash | `1` `2` `3` `4` `5` |
| indexer / tout indexer · committer | `espace` / `a` · `c` |
| push · pull | `P` · `p` |
| reword (commit sélectionné) · dans l'éditeur | `r` · `R` |
| amend avec les fichiers indexés | `A` |
| fixup · squash · drop · rebase interactif | `f` · `s` · `d` · `e` |
| reset (soft/mixed/hard) sur un commit | `g` |
| rebase en cours : continue / abort | `m` |
| stash | `s` (panneau fichiers) |
| aide / toutes les touches | `?` |
