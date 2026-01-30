// ============================
// Import des modules
// ============================
const express = require('express');
const bodyParser = require('body-parser');
const sqlite3 = require('sqlite3').verbose();
const dialogflow = require('dialogflow');
const serviceAccount = require('./chatbotmalagasy-jbpf-305035caa428.json');

// ============================
// Configuration Dialogflow
// ============================
const projectId = "chatbotmalagasy-jbpf";
const sessionClient = new dialogflow.SessionsClient({ credentials: serviceAccount });

// ============================
// Base SQLite
// ============================
//const db = new sqlite3.Database('./db.sqlite');

const db = new sqlite3.Database('./db.sqlite', sqlite3.OPEN_READWRITE | sqlite3.OPEN_CREATE, (err) => {
  if (err) console.error("Erreur ouverture DB:", err.message);
  else console.log("✅ Connexion SQLite ouverte");
});
db.serialize(() => {
  db.run(`CREATE TABLE IF NOT EXISTS plantes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT,
    usage TEXT,
    traitement TEXT
  )`, (err) => {
    if (err) {
      console.error("❌ Erreur lors de la création de la table :", err.message);
    } else {
      console.log("✅ Table 'plantes' prête.");
      // (Optionnel) Vérifier le contenu sans bloquer
      db.all('SELECT * FROM plantes', (err, rows) => {
        if (err) console.error("Erreur lors de la lecture :", err.message);
        else console.log(`🌿 ${rows.length} plantes enregistrées.`);
      });
    }
  });
});


// ============================
// Création du serveur Express
// ============================
const app = express();
app.use(bodyParser.json());

// ============================
// Fonction de détection d’intention Dialogflow
// ============================
async function detectIntent(message, sessionId) {
  const sessionPath = sessionClient.sessionPath(projectId, sessionId);
  const request = {
    session: sessionPath,
    queryInput: {
      text: {
        text: message,
        languageCode: 'fr'
      }
    }
  };
  const responses = await sessionClient.detectIntent(request);
  return responses[0].queryResult;
}

// ============================
// Endpoint /sendMessage pour Flutter
// ============================
app.post('/sendMessage', async (req, res) => {
  const { message, sessionId } = req.body;

  try {
    const dfResult = await detectIntent(message, sessionId);

    console.log("🧠 Intent détectée :", dfResult.intent.displayName);
    console.log("🎯 Paramètres détectés :", dfResult.parameters.fields);


    let responseText = dfResult.fulfillmentText || "Je n'ai pas bien compris.";

    // ----- 1️⃣ Intention : chercher_plante -----
    if (dfResult.intent.displayName === 'chercher_plante') {
      let symptome = "";
        if (dfResult.parameters.fields.symptome && dfResult.parameters.fields.symptome.stringValue) {
          symptome = dfResult.parameters.fields.symptome.stringValue.toLowerCase();
        } else {
          symptome = message.toLowerCase(); // fallback si Dialogflow n’a pas reconnu
        }

      //const symptome = message.toLowerCase();

      db.all(`SELECT * FROM plantes WHERE LOWER(usage) LIKE ?`, [`%${symptome}%`], (err, rows) => {
        if (err) {
          console.error(err);
          responseText = "Erreur interne lors de la recherche.";
          return res.json({ reply: responseText });
        }

        if (rows.length > 0) {
          const plante = rows[0];
          responseText = `🌿 Pour ce symptome, je te conseille ${plante.nom}.\n💧 Traitement : ${plante.traitement}`;//`🌿 Je te conseille d'utiliser le ${plante.nom}. Traitement : ${plante.traitement}`;
        } else {
          responseText = `😕 Désolé, je ne connais pas encore de plante pour ce symptôme.`;
        }

        return res.json({ reply: responseText });
      });

      return;
    }

    
    // ----- 2️⃣ Intention : infos_plante -----
    if (dfResult.intent.displayName === 'infos_plante') {
      const planteName = dfResult.parameters.fields.plante?.stringValue.toLowerCase();

      if (!planteName) {
        responseText = "Peux-tu me dire le nom de la plante ?";
        return res.json({ reply: responseText });
      }

      db.get(`SELECT * FROM plantes WHERE LOWER(nom) = ?`, [planteName.toLowerCase()], (err, row) => {
        if (err) {
          console.error(err);
          responseText = "Erreur lors de la recherche des infos de la plante.";
          return res.json({ reply: responseText });
        }

        if (row) {
          responseText = `🌿 ${row.nom} est utilisé pour ${row.usage}. 💊 Traitement : ${row.traitement}`;
        } else {
          responseText = `Je ne connais pas encore la plante ${planteName}.`;
        }

        return res.json({ reply: responseText });
      });

      return;
    }

    // ----- 3️⃣ Réponse par défaut -----
    res.json({ reply: responseText });

  } catch (err) {
    console.error(err);
    res.json({ reply: 'Erreur avec le bot.' });
  }
});

// ============================
// insertion de la base 
// ============================

app.post('/addPlante', (req, res) => {
  const { nom, usage, traitement } = req.body;

  if (!nom || !usage || !traitement) {
    return res.status(400).json({ message: "Tous les champs sont requis." });
  }

  db.serialize(() => {
    const stmt = db.prepare(`INSERT INTO plantes (nom, usage, traitement) VALUES (?, ?, ?)`);

    stmt.run([nom, usage, traitement], function (err) {
      if (err) {
        console.error("❌ Erreur d'ajout :", err.message);
        return res.status(500).json({ message: "Erreur lors de l'ajout." });
      }
      res.json({ message: "Plante ajoutée avec succès ✅", id: this.lastID });
    });

    stmt.finalize(); // ✅ ferme proprement la requête
  });
});


// ✅ Mettre à jour une plante
app.put('/plantes/:id', (req, res) => {
  const { id } = req.params;
  const { nom, usage, traitement } = req.body;
  db.run(
    `UPDATE plantes SET nom = ?, usage = ?, traitement = ? WHERE id = ?`,
    [nom, usage, traitement, id],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });
      res.json({ message: "Plante mise à jour" });
    }
  );
});

// ✅ Supprimer une plante
app.delete('/plantes/:id', (req, res) => {
  const { id } = req.params;
  db.run(`DELETE FROM plantes WHERE id = ?`, [id], function (err) {
    if (err) return res.status(500).json({ error: err.message });
    res.json({ message: "Plante supprimée" });
  });
});


// Endpoint pour récupérer toutes les plantes
app.get('/plantes', (req, res) => {
  db.all(`SELECT * FROM plantes`, [], (err, rows) => {
    if (err) {
      console.error(err);
      res.status(500).json({ error: 'Erreur lors de la récupération des plantes' });
    } else {
      res.json(rows);
    }
  });
});


// ============================
// Lancer le serveur
// ============================
const PORT = 3000;
app.listen(PORT, () => console.log(`🚀 Backend Node.js running on port ${PORT}`));
