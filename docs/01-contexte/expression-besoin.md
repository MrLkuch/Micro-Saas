# Expression du besoin — ForgeRoster

## 1. Contexte

**Trench Crusade** est un jeu de figurines skirmish (grimdark, Première Guerre mondiale uchronique) dont les règles sont diffusées gratuitement et librement par ses créateurs. Comme pour la majorité des jeux de figurines, chaque partie impose à un joueur de construire un **warband** ("bande de guerre") avant la partie : recrutement de combattants et d'équipement dans la limite d'un budget en Ducats (đ), puis résolution de jets de dés (pool de d6) pour chaque action de mêlée, de tir ou de mouvement pendant la partie.

Ces opérations reposent aujourd'hui très majoritairement sur des outils non adaptés : feuilles Excel, fiches papier, calculs de tête ou à la calculatrice pour estimer ses chances de réussite à un jet.

## 2. Problématique

> Comment permettre à un joueur de Trench Crusade de construire rapidement un warband valide (budget en Ducats respecté), d'anticiper ses chances de réussite aux jets de combat, et de le partager facilement avec un adversaire — sans dépendre d'outils papier ou de tableurs ?

## 3. Pour qui ?

| Public | Besoin spécifique |
|---|---|
| Joueur régulier (25–40 ans, technophile) | Gagner du temps sur la construction de warband et l'estimation des chances de réussite en partie |
| Joueur de tournoi / campagne | Warband validé, budget de Ducats vérifié, exportable pour un juge ou un adversaire |
| Club / association de wargaming | Standardiser le partage de warbands entre membres |

## 4. Pourquoi maintenant ?

- **Perte de temps** : la construction d'un warband sur tableur et l'estimation des chances de réussite en cours de partie représentent environ 30 minutes perdues par session de jeu. Il s'agit d'une estimation personnelle, tirée de parties de Warhammer jouées avec un ami débutant et de parties filmées sur YouTube, où la majeure partie du temps passe dans les calculs. Le constat vaut pour Trench Crusade, qui repose lui aussi sur des jets de dés à chaque action.
- **Calcul de probabilité non trivial** : Trench Crusade résout ses actions par un système de **pool de dés** (on lance plusieurs d6, on ne retient que les deux meilleurs ou les deux plus faibles selon les modificateurs, et la somme des deux détermine l'échec, le succès ou le succès critique). Estimer "à quel point" une action a de chances de réussir en fonction du nombre de dés du pool n'est pas un calcul qu'un joueur peut faire fiablement de tête pendant une partie.
- **Partage non standardisé** : l'échange de warband entre adversaires ou pour une campagne se fait par capture d'écran ou fichier texte, sans lecture seule ni mise en forme lisible.
- **Jeu en pleine croissance, peu d'outils dédiés** : Trench Crusade est un jeu jeune et en forte croissance de communauté ; les outils de construction de liste existants dans son écosystème ne proposent pas de calculateur de probabilités de combat intégré ni de simulation contre un warband adverse — c'est précisément l'angle différenciant de ForgeRoster.

## 5. Réponse apportée par ForgeRoster

ForgeRoster est une application web qui répond directement à cette problématique par :

1. **La construction de warband guidée** : recrutement de combattants depuis un catalogue par faction, avec respect automatique du budget en Ducats.
2. **Le calcul automatique des probabilités de réussite aux jets** (fonctionnalité principale, voir [cahier-des-charges.md](cahier-des-charges.md)) : élimine le calcul manuel du pool de dés, source d'erreur et de perte de temps.
3. **Le partage par lien unique** : remplace la capture d'écran par une vue adversaire en lecture seule, avec simulation de confrontation intégrée.

Le reste des choix fonctionnels (export PDF, historique, plans tarifaires) découle de ce besoin central et est détaillé dans le [cahier des charges fonctionnel](cahier-des-charges.md).
