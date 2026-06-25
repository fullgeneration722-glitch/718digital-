require('dotenv').config();
const express = require('express');
const cors = require('cors');
const fetch = require('node-fetch');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors({ origin: process.env.CORS_ORIGINS || '*' }));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path}`);
  next();
});

async function callMistral(messages, maxTokens = 2048, temperature = 0.7) {
  if (!process.env.MISTRAL_API_KEY) throw new Error('MISTRAL_API_KEY non configurée');
  const response = await fetch('https://api.mistral.ai/v1/chat/completions', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${process.env.MISTRAL_API_KEY}`
    },
    body: JSON.stringify({
      model: process.env.MISTRAL_MODEL || 'mistral-large-latest',
      messages, max_tokens: maxTokens, temperature
    })
  });
  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || `Mistral error: ${response.status}`);
  }
  const data = await response.json();
  return data.choices[0].message.content;
}

app.get('/', (req, res) => {
  res.json({
    name: '718Digital API',
    version: '2026.1.0',
    status: 'operational',
    timestamp: new Date().toISOString(),
    endpoints: [
      'GET /test',
      'POST /webhook/agent-00',
      'POST /webhook/agent-01',
      'POST /webhook/agent-02',
      'POST /webhook/agent-03',
      'POST /webhook/agent-07'
    ]
  });
});

app.get('/test', (req, res) => {
  res.json({ status: 'ok', mistral: !!process.env.MISTRAL_API_KEY, timestamp: new Date().toISOString() });
});

app.post('/webhook/agent-00', async (req, res) => {
  try {
    const { from, message } = req.body;
    if (!message) return res.status(400).json({ error: 'Message requis' });
    const response = await callMistral([
      { role: 'system', content: "Tu es l'assistant IA de 718Digital, agence digitale en Côte d'Ivoire. Sois professionnel, chaleureux et concis." },
      { role: 'user', content: message }
    ], 1024);
    res.json({ response, score: 0.95, agent: 'agent-00', timestamp: new Date().toISOString() });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/webhook/agent-01', async (req, res) => {
  try {
    const { formData, prospectId } = req.body;
    if (!formData || !formData.nom || !formData.service) return res.status(400).json({ error: 'Données incomplètes' });
    const brief = await callMistral([
      { role: 'system', content: 'Génère un brief professionnel structuré en français avec : Titre, Contexte, Objectifs, Cible, Livrables, Délai, Budget.' },
      { role: 'user', content: `Client: ${formData.nom}, Entreprise: ${formData.entreprise || 'N/A'}, Service: ${formData.service}, Description: ${formData.description || 'N/A'}` }
    ], 2048);
    res.json({ brief, projectId: prospectId, agent: 'agent-01', timestamp: new Date().toISOString() });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/webhook/agent-02', async (req, res) => {
  try {
    const { projectId, brief } = req.body;
    if (!brief) return res.status(400).json({ error: 'Brief requis' });
    const response = await callMistral([
      { role: 'system', content: 'Génère un devis JSON: {"service","description","prix_ht","tva":18,"total_ttc","duree"}. Réponds UNIQUEMENT en JSON.' },
      { role: 'user', content: brief }
    ], 1500, 0.5);
    let devis;
    try {
      const match = response.match(/\{[\s\S]*\}/);
      devis = match ? JSON.parse(match[0]) : { service: 'Service digital', description: response, prix_ht: 150000, tva: 18, total_ttc: 177000, duree: '2-3 semaines' };
    } catch {
      devis = { service: 'Service digital', description: response, prix_ht: 150000, tva: 18, total_ttc: 177000, duree: '2-3 semaines' };
    }
    res.json({ devis, agent: 'agent-02', timestamp: new Date().toISOString() });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/webhook/agent-03', async (req, res) => {
  try {
    const { brief, serviceType, clientName } = req.body;
    if (!brief || !serviceType || !clientName) return res.status(400).json({ error: 'Données incomplètes' });
    const concept = await callMistral([
      { role: 'system', content: 'Tu es un directeur artistique. Génère un concept créatif détaillé : direction artistique, éléments visuels, moodboard, recommandations.' },
      { role: 'user', content: `Client: ${clientName}, Service: ${serviceType}, Brief: ${brief}` }
    ], 2048, 0.8);
    res.json({ result: { type: 'concept', content: concept }, tool_used: 'Mistral AI', agent: 'agent-03', timestamp: new Date().toISOString() });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.post('/webhook/agent-07', async (req, res) => {
  try {
    const { clientName, livrableUrl } = req.body;
    if (!clientName || !livrableUrl) return res.status(400).json({ error: 'Nom client et URL requis' });
    const message = `📦 Bonjour ${clientName} !\n\nVotre projet est livré :\n${livrableUrl}\n\nMerci de votre confiance !\n— 718Digital`;
    res.json({ message, agent: 'agent-07', timestamp: new Date().toISOString() });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

app.use((req, res) => {
  res.status(404).json({ error: 'Not found', path: req.path });
});

app.listen(PORT, () => {
  console.log(`
╔═══════════════════════════════════════════════════════════╗
║   718DIGITAL API v2026 - REVOLUTIONARY AI PLATFORM       ║
║   Server running on port ${PORT}                             ║
╚═══════════════════════════════════════════════════════════╝
  `);
});

module.exports = app;
