# Grand Projet — Counter (init & déploiement VM / Swarm)

Court guide pour initialiser le projet localement et déployer sur 3 VM (1 manager + 2 workers).

## Fichiers clés
- `docker-compose.yml` — configuration de développement
- `stack.yml` — configuration Swarm (déployer sur le manager)
- `Dockerfile` — construction de l'image Node.js
- `push-image.ps1` — script PowerShell pour builder/pusher sur Docker Hub
- `server.js`, `src/main.html`, `src/main.js` — backend / frontend
- `db/init.sql` — initialisation de la base
- `rendu/rendu.md` — documentation de rendu

## Pré-requis (sur les VM)
- Système : Debian/Ubuntu (ou équivalent)
- Docker Engine installé et actif
- Ports réseau ouverts entre VM : `2377`, `7946` (tcp/udp), `4789` (udp)
- Ports exposés pour services : `3000` (app), `8080` (phpMyAdmin), `3306` (MySQL)

## 1) Démarrage local (développement)
1. Construire et lancer :
```bash
docker compose up --build -d
```
2. Vérifier :
```bash
docker compose ps
curl http://localhost:3000/api/count
```

> Remarque : MySQL s'initialise avec `db/init.sql` seulement si le volume `./db_data` est vide.

## 2) Préparer les VM
Sur chaque VM :
```bash
sudo apt update
sudo apt install -y docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker $USER   # (optionnel) pour exécuter docker sans sudo
```

## 3) Initialiser le Swarm (manager)
Exécutez sur la VM choisie comme manager (exemple IP : `172.19.217.183`) :
```bash
docker swarm init --advertise-addr 172.19.217.183
docker swarm join-token worker   # récupérez la commande affichée
```

## 4) Joindre les workers
Sur chaque worker, exécutez la commande fournie par `join-token`, par exemple :
```bash
docker swarm join --token <TOKEN> 172.19.217.183:2377
```

## 5) Préparer les données MySQL (manager si bind mount)
Sur le manager (si vous utilisez un bind mount local) :
```bash
sudo mkdir -p /opt/app/db_data
sudo chown -R 999:999 /opt/app/db_data   # MySQL UID/GID
```
Attention : un bind mount local signifie que chaque nœud a son propre stockage. Pour une base unique, utilisez un volume partagé ou exécutez `db` sur un seul nœud.

## 6) Déployer Portainer (manager)
```bash
docker service create \
  --name portainer \
  --publish 9000:9000 --publish 9443:9443 \
  --mount type=bind,src=/var/run/docker.sock,dst=/var/run/docker.sock \
  portainer/portainer-ce:latest
```

## 7) Construire et pousser l'image (optionnel)
Utilisez `push-image.ps1` (Windows PowerShell) ou build/tag/push manuellement :
```powershell
# Exemple PowerShell
.\push-image.ps1 -DockerHubUser yourdockerhubuser
```

## 8) Déployer la stack sur le manager
Copiez `stack.yml` sur le manager (ex: `/opt/app/stack.yml`) et adaptez les variables si besoin, puis :
```bash
docker stack deploy -c /opt/app/stack.yml appstack

docker stack services appstack
docker service ps appstack_app --no-trunc
```

## Points importants / pièges connus
- L'application requiert `DB_HOST` dans les variables d'environnement. Sans cela, elle tente `localhost` et échoue en Swarm (connexion `::1:3306`).
- Il est impossible de changer `deploy.mode` d'un service via `docker service update`; il faut `docker stack rm` puis `docker stack deploy`.
- Les réseaux overlay créés par `docker stack` ne sont pas attachables par `docker run` par défaut. Pour pouvoir attacher des conteneurs manuellement, définissez `attachable: true` dans la section `networks` de `stack.yml` puis redéployez.
- Pour éviter conflit de port publish sur chaque nœud (mode `global`), utilisez un reverse-proxy (traefik) ou publiez seulement sur le manager.

## Vérifications rapides
- Accès app : `http://<manager-ip>:3000`
- Accès phpMyAdmin : `http://<manager-ip>:8080` (utilisateur `root`, mot de passe `example` dans les fichiers d'exemple)
- Lister nœuds : `docker node ls`
- Lister services : `docker stack services appstack`

## Références
- `server.js`, `src/`, `db/init.sql`, `Dockerfile`, `stack.yml`, `docker-compose.yml`, `push-image.ps1`
