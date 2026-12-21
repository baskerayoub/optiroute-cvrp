# Déploiement OptiRoute

## 1. GitHub

Créer un dépôt vide sur GitHub, sans README ni licence, puis exécuter depuis ce dossier.

```powershell
git init
git add .
git commit -m "Prepare OptiRoute for deployment"
git branch -M main
git remote add origin https://github.com/USERNAME/REPOSITORY.git
git push -u origin main
```

Remplacer `USERNAME/REPOSITORY` par le dépôt réel.

## 2. Docker en local

Démarrer Docker Desktop, puis depuis `CVRP_Project`.

```powershell
docker build -t USERNAME/optiroute-cvrp:latest .
docker run --rm -p 3838:3838 -e PORT=3838 USERNAME/optiroute-cvrp:latest
```

Ouvrir `http://localhost:3838`.

## 3. Docker Hub

```powershell
docker login
docker push USERNAME/optiroute-cvrp:latest
```

Le nom avant le `/` doit correspondre au compte Docker Hub.

## 4. Render

Dans Render, choisir **New > Web Service**, connecter le dépôt GitHub, puis choisir **Docker**. Le fichier `render.yaml` décrit aussi le service. Render construit l’image depuis `Dockerfile` à chaque push. Le serveur Shiny écoute sur `0.0.0.0` et utilise le port fourni par `PORT`.

La première campagne est livrée dans `results/`. Les nouveaux résultats écrits dans le conteneur sont éphémères après un redéploiement. Une base de données ou un volume persistant serait nécessaire pour conserver des campagnes créées en ligne.
