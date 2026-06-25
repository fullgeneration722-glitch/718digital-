# 🚀 718DIGITAL v2026 — Revolutionary AI Platform

## 📦 Contenu

- **server/** — Backend Node.js (Express + Mistral AI)
- **public/** — Frontend futuriste v2026
- **deploy.sh** — Script de déploiement automatique

## 🛠️ Installation locale

```bash
cd server
npm install
npm run dev
```

Le serveur tourne sur `http://localhost:3000`

## 🔑 Configuration

1. Ouvrez `server/.env`
2. Remplacez `sk-VOTRE_CLE_MISTRAL_ICI` par votre clé Mistral
3. Obtenez votre clé sur [console.mistral.ai](https://console.mistral.ai)

## 🚀 Déploiement sur Render

1. Créez un repo GitHub avec ce code
2. Allez sur [render.com](https://render.com)
3. "New Web Service" → connectez votre repo
4. **Root Directory** : `server`
5. Ajoutez la variable d'env `MISTRAL_API_KEY`
6. Déployez !

## 📡 Endpoints API

| Endpoint | Description |
|----------|-------------|
| `GET /test` | Vérification statut |
| `POST /webhook/agent-00` | Chat IA |
| `POST /webhook/agent-01` | Génération Brief |
| `POST /webhook/agent-02` | Devis automatique |
| `POST /webhook/agent-03` | Concept IA |
| `POST /webhook/agent-07` | Livraison client |

## 🎨 Frontend

Ouvrez `public/index.html` dans un navigateur.
Configurez l'URL API vers votre instance Render.

## 📞 Contact

- Email: 718digital01@gmail.com
- Tél: +225 05 76 85 27 23

---

© 2026 718Digital — Tous droits réservés
