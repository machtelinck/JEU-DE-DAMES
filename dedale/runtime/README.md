# Dédale

Après validation, placer uniquement la page autonome approuvée dans public/index.html du dossier de ce fichier. Vérifier le diff avant de la versionner. Le dépôt est public. Le vault reste privé.

Depuis une copie Git sur le VPS, sur le commit validé, lancer `sh dedale/runtime/release.sh --publish` à la racine du dépôt. Prérequis Linux, Docker Compose v2 avec --wait, flock, curl, accès en écriture à /docker/dedale. Un automate peut appeler cette commande après approbation. Aucun déploiement au push.

Chaque version conserve le Compose précédent sous releases/<date>/previous.yml hors de la racine web. Pour revenir en arrière, restaurer cette copie dans /docker/dedale/docker-compose.yml puis exécuter dans /docker/dedale `docker compose -p dedale up -d --no-deps --wait dedale`. Conserver les versions référencées. Le script tente ce retour si le démarrage ou la comparaison HTTPS échoue.
