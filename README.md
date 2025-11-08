# ZEN禅 – Présentation et Prompt de Recréation

## Présentation de ZEN禅
ZEN禅 est un jeu d’action multijoueur disponible sur Roblox qui met en scène des affrontements au katana dans une ambiance inspirée du Japon féodal. Développé par le groupe **The Sōhei Coalition**, le titre a été publié pour la première fois en janvier 2024 et a rapidement gagné en popularité. Après avoir dépassé le million de visites en quelques mois, il cumule aujourd’hui plus de **4 millions de visites** sur Roblox.

Le charme du jeu repose sur la nervosité de ses combats et sur son esthétique samouraï. Les développeurs remercient l’équipe **zboys** (créateurs de *ZOぞ*) pour l’emprunt de leur carte et de certaines animations, ce qui rapproche l’ambiance visuelle de celle du titre original.

## Mécaniques de jeu principales
- **Combat au katana** : Les joueurs enchaînent des coups rapides avec le clic gauche de la souris pour infliger des dégâts. Les combats sont intenses et exigeants en réflexes.
- **Blocage et parade** : Le clic droit permet de garder et de contrer les attaques adverses, au risque de voir sa garde brisée.
- **Brise-garde (Kick)** : La touche **F** déclenche un coup de pied capable de casser la garde ennemie et de l’étourdir temporairement.
- **Dash/Évasion** : Avec la touche **R**, le joueur réalise un dash rapide pour esquiver ou engager. Un court temps de recharge empêche les abus.
- **Verrouillage de cible** : **CTRL** active le *shiftlock* et verrouille la caméra sur un adversaire proche pour faciliter les duels.
- **Course** : Maintenir **Shift** augmente la vitesse de déplacement, au prix d’une jauge d’endurance.
- **Interface** : Barres de vie, indicateurs de garde brisée, compteur de K.O. et autres informations essentielles sont visibles durant les duels.
- **Interactions sociales** : La touche **T** déclenche une provocation, tandis que maintenir **Q** ouvre un menu d’emotes. Ces actions sont purement cosmétiques.
- **Boutique et progression** : La touche **B** ouvre une boutique interne où l’on achète des armes, skins et cosmétiques contre la monnaie gagnée en combat.

## Prompt pour recréer un jeu similaire

**Titre proposé :** *ZEN – Duel de Samouraïs*

**Description :** Conçois un jeu de mêlée multijoueur inspiré de *ZEN禅*. L’action se déroule dans une arène japonaise traditionnelle (temple, jardin zen, pont en bois, lanternes) et oppose des combattants armés de katanas. Les duels sont rapides, techniques et légèrement sanglants pour souligner l’impact des coups.

**Mécaniques principales :**
1. **Système de combat au katana** – Clic gauche pour réaliser des combos et retirer des points de vie.
2. **Blocage et parade** – Clic droit pour se défendre. Les gardes prolongées deviennent vulnérables aux brise-gardes.
3. **Brise-garde (Kick)** – Touche **F** pour briser la garde adverse et l’étourdir brièvement.
4. **Dash/Évasion** – Touche **R** pour un dash directionnel à court délai de récupération.
5. **Verrouillage de cible** – Touche **CTRL** pour activer le *shiftlock* et suivre l’ennemi le plus proche.
6. **Course** – Touche **Shift** pour sprinter, limitée par l’endurance.
7. **Interface** – Affichage des barres de vie, des états (garde brisée, étourdissement) et des compteurs de K.O.
8. **Éléments sociaux** – Touche **T** pour une taunt animée, maintien de **Q** pour afficher un menu d’emotes.

**Boutique et progression :**
- Intègre une boutique (touche **B**) vendant skins de katana, cosmétiques de personnage et effets visuels.
- Récompense les joueurs avec de la monnaie virtuelle ou des points d’expérience pour chaque élimination ou victoire.
- Débloque des titres ou des auras après un certain nombre de victoires.

**Environnement :**
- Construis une carte de taille moyenne inspirée d’un dojo et de ses jardins : bambous, lanternes, sols en pierre, bâtiments traditionnels.
- Ajoute plusieurs zones d’affrontement (pont, cour de temple, bambouseraie).
- Propose une ambiance sonore immersive (vent, oiseaux, musique traditionnelle, chocs de lames).

**Objectif :**
- Proposer une expérience de duels libres sans fin définie. Après chaque défaite, les joueurs réapparaissent et enchaînent les combats pour améliorer leur ratio de K.O.

**Conseils techniques :**
- Script le jeu en **Lua** pour Roblox, avec un système fiable de détection des coups (raycasts ou régions de toucher).
- Implémente des contrôles anti-triche pour limiter les frappes à distance non autorisées.
- Optimise les performances pour des serveurs d’environ 20 joueurs.
- Équilibre le gameplay : temps de recharge du dash et du kick, endurance de la garde et fenêtre d’invincibilité.
- Ajuste la latence des actions pour minimiser l’impact du ping réseau.

**Conclusion :** Fournis ce prompt à une intelligence artificielle génératrice de jeux (ou à un développeur Roblox) pour obtenir une expérience proche de *ZEN禅*, respectant ses mécaniques clés, son ambiance visuelle et l’esprit compétitif des duels de samouraïs.

## Scripts Roblox fournis

Le dépôt inclut désormais une implémentation jouable des mécaniques décrites ci-dessus. Copiez chaque script dans le service Roblox Studio approprié :

| Fichier | Emplacement dans Roblox Studio | Rôle |
| --- | --- | --- |
| `src/ReplicatedStorage/ZenConfig.lua` | ModuleScript nommé **ZenConfig** dans **ReplicatedStorage** | Centralise les valeurs d’équilibrage, les dégâts, les délais de recharge, les récompenses et les identifiants d’animations. |
| `src/ServerScriptService/KatanaCombatServer.lua` | Script serveur dans **ServerScriptService** | Gère la validation des attaques, la stamina de blocage, les récompenses, la détection des coups et la création des RemoteEvents. |
| `src/StarterPlayerScripts/KatanaCombatClient.lua` | LocalScript dans **StarterPlayerScripts** | Capture les entrées du joueur (attaque, blocage, dash, sprint, lock-on, emotes, boutique), met à jour l’interface et lance les animations côté client. |

### Mise en place rapide

1. Créez les dossiers **ReplicatedStorage**, **ServerScriptService** et **StarterPlayerScripts** (dans **StarterPlayer** → **StarterPlayerScripts**) s’ils n’existent pas.
2. Ajoutez les scripts ci-dessus en respectant les emplacements indiqués et renommez-les comme dans le tableau.
3. Assurez-vous que les animations référencées dans `ZenConfig` sont importées dans votre jeu. Remplacez les identifiants par vos propres assets si nécessaire.
4. Dans **ServerScriptService**, créez au besoin un groupe de collisions “Players” dans **PhysicsService** (onglet `Model` → `Collision Groups`) pour empêcher les katanas de se heurter.
5. Testez le jeu en mode multi-clients pour ajuster les valeurs (`Damage`, `Combat`, `Rewards`) et vérifier la fluidité des duels.
6. Le script serveur crée automatiquement le dossier **ZenRemotes** et les RemoteEvents associés dans **ReplicatedStorage** ; inutile de les ajouter manuellement.

### Fonctionnalités couvertes

- Attaques combo avec validation serveur et dégâts variables sur le dernier coup.
- Blocage, gestion d’endurance, brise-garde et étourdissement léger.
- Dash directionnel avec cooldown, sprint modulant la vitesse et consommation de stamina.
- Lock-on pour cibler l’adversaire le plus proche, avec indicateur visuel.
- Emotes, taunt, boutique basique via RemoteEvents et exemples de produits.
- Interface client (barre de stamina, menu d’emotes, fenêtre de boutique) et suivi de la stamina en direct.

Ces scripts constituent une base modulaire : libre à vous d’étendre les mécaniques (armes alternatives, progressions supplémentaires, matchmaking, etc.) tout en conservant la philosophie de *ZEN禅*.
