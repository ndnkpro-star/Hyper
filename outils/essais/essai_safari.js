// essai_safari.js — ouvre la version web du jeu dans un VRAI Safari (étape 550), sur un Mac prêté
// par GitHub, pour y retrouver la coupure de l'image des iPhone : le moteur de Safari (WebKit), sa
// traduction vers la puce graphique d'Apple (Metal) et le processus à part qui dessine sont les mêmes.
//
//   node essai_safari.js <dossier du jeu exporté> --ou mac|iphone|chrome [--minutes 20]
//        [--avant "arguments"] -- arguments du jeu
//
// « --avant » (étape 556) : une première séance, dans le même navigateur, qui finit à « MEMOIRE fin »
// (ex. « --essai-memoire --tours 1 » : tous les mondes). Le jeu a alors ses fichiers à lui, comme sur
// le téléphone de quelqu'un qui joue depuis des semaines, et non comme sur un appareil neuf.
// La page envoie son journal à ce petit serveur (rien ne sort de la machine). À chaque coupure, on
// note ce qui se passait, puis la page se relance : on compte combien de fois, et au bout de combien
// de temps. À la fin, on lit les rapports de plantage d'Apple (WebKit.GPU, gpuEvent, Jetsam).
"use strict";
const http = require("http");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { spawn, execFileSync } = require("child_process");

const mots = process.argv.slice(2);
const coupe = mots.indexOf("--");
const reglages = coupe >= 0 ? mots.slice(0, coupe) : mots;
const argumentsDuJeu = coupe >= 0 ? mots.slice(coupe) : [];
const dossier = path.resolve(reglages[0]);
const lire = (nom, defaut) => reglages.includes(nom) ? reglages[reglages.indexOf(nom) + 1] : defaut;
const minutes = Number(lire("--minutes", "20"));
const ou = lire("--ou", "mac");
const avant = lire("--avant", "").trim();
const AVANT_MAX = 25; // Minutes laissées à la première séance.
let premiere = avant !== "";
let recharger = false;
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".wasm": "application/wasm",
	".png": "image/png", ".txt": "text/plain" };
const debut = Date.now();
const secondes = () => ((Date.now() - debut) / 1000).toFixed(0);

// --- Ce qui tourne dans la page, avant le jeu ---
function espion() {
	const seance = Date.now();
	let attente = [];
	const derniers = [];
	const envoyer = texte => {
		texte = "(" + ((Date.now() - seance) / 1000).toFixed(1) + ") " + texte;
		attente.push(texte);
	};
	const vider = () => {
		if (!attente.length) return;
		const corps = attente.join("\n");
		attente = [];
		// (Réponse 205 : la première séance est finie, on recharge la page dans 5 s, le temps que le
		// navigateur range les fichiers du jeu.)
		fetch("/journal", { method: "POST", body: corps }).then(r => {
			if (r.status === 205) setTimeout(() => window.location.reload(), 5000);
		}).catch(() => {});
	};
	setInterval(vider, 500);
	for (const nom of ["log", "warn", "error"]) {
		const vraie = console[nom];
		console[nom] = function (...a) {
			vraie.apply(console, a);
			const texte = a.map(String).join(" ").slice(0, 600);
			derniers.push(texte);
			if (derniers.length > 12) derniers.shift();
			envoyer((nom === "log" ? "" : nom + " : ") + texte);
		};
	}
	window.addEventListener("error", e => envoyer("ERREUR DE PAGE : " + e.message));
	envoyer("PAGE OUVERTE, " + navigator.userAgent + ", finesse " + window.devicePixelRatio);
	// Les objets gardés par la carte graphique : un nombre qui monte sans arrêt = une fuite.
	const comptes = {};
	let dessins = 0, sommets = 0, gl = null, lectures = 0, lectures_ms = 0, toutes = 0;
	let textes = 0, vides = 0, rates = 0, actuel = null;
	const obtenir = HTMLCanvasElement.prototype.getContext;
	HTMLCanvasElement.prototype.getContext = function (sorte, options) {
		const c = obtenir.call(this, sorte, options);
		if (!c || !/webgl/.test(sorte) || c.__espion) return c;
		c.__espion = true;
		gl = c;
		const infos = c.getExtension("WEBGL_debug_renderer_info");
		envoyer("CARTE " + (infos ? c.getParameter(infos.UNMASKED_RENDERER_WEBGL) : "?") + " "
			+ JSON.stringify(c.getContextAttributes()));
		for (const quoi of ["Texture", "Buffer", "VertexArray", "Program", "Shader", "Framebuffer",
			"Renderbuffer", "Query", "TransformFeedback", "Sampler"]) {
			comptes[quoi] = 0;
			for (const [verbe, pas] of [["create", 1], ["delete", -1]]) {
				const vraie = c[verbe + quoi];
				if (vraie) c[verbe + quoi] = function (...a) {
					const fini = verbe === "delete" && (!a[0] || a[0].__parti);
					if (!fini) comptes[quoi] += pas;
					if (verbe === "delete" && a[0]) {
						a[0].__parti = true;
						if (quoi === "Shader") textes -= a[0].__taille || 0;
					}
					return vraie.apply(c, a);
				};
			}
		}
		// Les textes des shaders : Safari les garde (deux fois) tant que le shader n'est pas effacé.
		const ecrire = c.shaderSource;
		c.shaderSource = function (shader, texte) {
			shader.__taille = texte.length;
			textes += texte.length;
			return ecrire.call(c, shader, texte);
		};
		// Les programmes « vides » de gardien.html (étape 556) ne doivent jamais dessiner.
		const relier = c.linkProgram, servir = c.useProgram;
		c.linkProgram = function (p) {
			p.__vide = c.getAttachedShaders(p).some(s => s.hyper_vide);
			if (p.__vide) vides++;
			return relier.call(c, p);
		};
		c.useProgram = function (p) { actuel = p; return servir.call(c, p); };
		for (const [nom, place] of [["drawArrays", 2], ["drawElements", 1], ["drawArraysInstanced", 2],
			["drawElementsInstanced", 1]]) {
			const vraie = c[nom];
			c[nom] = function (...a) { dessins++; if (actuel && actuel.__vide) rates++; sommets += a[place]; return vraie.apply(c, a); };
		}
		// RELIRE la mémoire de la puce fait tout attendre : jamais pendant un combat (étape 550).
		for (const nom of ["getBufferSubData", "readPixels"]) {
			const vraie = c[nom];
			c[nom] = function (...a) {
				const avant = performance.now();
				vraie.apply(c, a);
				lectures++; lectures_ms += performance.now() - avant;
			};
		}
		this.addEventListener("webglcontextlost", () => {
			envoyer("*** IMAGE COUPÉE *** après " + ((Date.now() - seance) / 1000).toFixed(1)
				+ " s de séance ; dernière image il y a " + (Date.now() - derniere) + " ms\n      "
				+ derniers.join("\n      "));
			vider();
			setTimeout(() => window.location.reload(), 4000);
		}, true);
		return c;
	};
	// Le rythme : une image très longue est notée (l'image s'est-elle figée avant la coupure ?).
	let derniere = Date.now(), images = 0, pire = 0;
	const suivre = () => {
		const ecart = Date.now() - derniere;
		derniere = Date.now();
		images++;
		pire = Math.max(pire, ecart);
		if (lectures) {
			toutes += lectures;
			envoyer("LECTURES de la puce : " + lectures + " en une image, " + lectures_ms.toFixed(1) + " ms");
			lectures = 0; lectures_ms = 0;
		}
		if (ecart > 700) envoyer("IMAGE LONGUE : " + ecart + " ms");
		window.requestAnimationFrame(suivre);
	};
	window.requestAnimationFrame(suivre);
	setInterval(() => {
		envoyer("RYTHME " + (images / 10).toFixed(0) + " images/s, pire " + pire + " ms, "
			+ (images ? (dessins / images).toFixed(0) : 0) + " dessins et "
			+ (images ? (sommets / images / 1000).toFixed(0) : 0) + " k sommets par image, " + toutes + " lectures, "
			+ JSON.stringify(comptes) + ", textes des shaders " + (textes / 1048576).toFixed(1) + " Mo, "
			+ vides + " programmes vides, " + rates + " dessins avec eux" + (gl && gl.isContextLost() ? " CONTEXTE PERDU" : ""));
		images = 0; pire = 0; dessins = 0; sommets = 0;
	}, 10000);
}

// --- Le petit serveur ---
const serveur = http.createServer((demande, reponse) => {
	const nom = decodeURIComponent(demande.url.split("?")[0]).replace(/^\/+/, "") || "index.html";
	if (demande.method === "POST" && nom === "journal") {
		let corps = "";
		demande.on("data", d => { corps += d; });
		demande.on("end", () => {
			for (const ligne of corps.split("\n")) console.log("[" + secondes() + " s] " + ligne);
			if (premiere && /MEMOIRE fin/.test(corps)) recharger = true;
			if (recharger) {
				recharger = false;
				premiere = false;
				console.log("DEUXIÈME SÉANCE dans 5 s");
				reponse.writeHead(205); reponse.end();
				return;
			}
			reponse.writeHead(204); reponse.end();
		});
		return;
	}
	const fichier = path.join(dossier, path.normalize(nom));
	if (!fichier.startsWith(dossier) || !fs.existsSync(fichier)) {
		reponse.writeHead(404); reponse.end(); return;
	}
	let contenu = fs.readFileSync(fichier);
	if (nom === "index.html") {
		let page = contenu.toString();
		if (!/"args": ?\[\]/.test(page)) console.log("ATTENTION : « args » introuvable dans la page");
		page = page.replace(/"args": ?\[\]/, '"args":' + JSON.stringify(premiere ? ["--"].concat(avant.split(/\s+/)) : argumentsDuJeu));
		page = page.replace(/<meta charset="utf-8">/i,
			m => m + "<script>(" + espion.toString() + ")();</script>");
		contenu = page;
	}
	reponse.writeHead(200, { "Content-Type": TYPES[path.extname(nom)] || "application/octet-stream",
		"Cache-Control": "no-store" });
	reponse.end(contenu);
});

const essayer = (commande, args, delai = 180000) => {
	try {
		return execFileSync(commande, args, { encoding: "utf8", timeout: delai, maxBuffer: 1 << 28 });
	} catch (e) { return "(" + commande + " : " + String(e.message).slice(0, 400) + ")"; }
};
const pause = ms => new Promise(ok => setTimeout(ok, ms));

// La mémoire de chaque processus de Safari ; celui qui dessine est « WebKit.GPU ». (« footprint »,
// l'outil d'Apple, compte comme le téléphone : aussi ce qui est rangé dans la puce graphique.)
function memoire() {
	if (ou === "chrome") return;
	const lignes = essayer("ps", ["-axo", "pid,rss,%cpu,etime,comm"]).split("\n").filter(l => /WebKit/.test(l));
	for (const l of lignes) {
		console.log("PROCESSUS " + l.trim().replace(/\/.*\//, ""));
		if (!/GPU|WebContent/.test(l)) continue;
		const detail = essayer("sudo", ["-n", "footprint", l.trim().split(/\s+/)[0]], 60000).split("\n");
		const total = detail.find(d => /Footprint:/.test(d));
		if (total) console.log("  EMPREINTE " + total.trim());
		// De quoi ce poids est fait (étape 625) : la page du jeu et la puce, pas les petites pages à côté.
		if (!total || !/Footprint: \d+ MB/.test(total) || parseInt(total.match(/Footprint: (\d+)/)[1], 10) < 40) continue;
		for (const d of detail.filter(x => /^\s+\d+(\.\d+)? MB/.test(x)).slice(0, 12)) console.log("    " + d.trim().replace(/\s+/g, " "));
	}
}

// Safari sur Mac, commandé par « safaridriver » (l'outil d'Apple).
async function safariDuMac(adresse) {
	const port = 4567;
	const pilote = spawn("safaridriver", ["-p", String(port)], { stdio: "inherit" });
	await pause(3000);
	const demander = async (methode, chemin, corps) => (await fetch("http://127.0.0.1:" + port + chemin,
		{ method: methode, body: corps ? JSON.stringify(corps) : undefined })).json();
	const seance = await demander("POST", "/session", { capabilities: { alwaysMatch: { browserName: "safari" } } });
	console.log("SAFARI " + JSON.stringify(seance).slice(0, 500));
	const id = seance.value.sessionId;
	await demander("POST", "/session/" + id + "/window/rect", { x: 0, y: 0, width: 600, height: 900 });
	await demander("POST", "/session/" + id + "/url", { url: adresse });
	return async () => { await demander("DELETE", "/session/" + id).catch(() => {}); pilote.kill(); };
}

// Chrome, sur une machine sans carte graphique : il ne se coupe pas, mais il compte (les lectures...).
async function chrome(adresse) {
	let outil;
	try { outil = require("playwright"); } catch (e) { outil = require("playwright-core"); }
	const navigateur = await outil.chromium.launch({ channel: process.env.CI ? "chrome" : undefined,
		args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"] });
	const page = await navigateur.newPage({ viewport: { width: 428, height: 926 } });
	await page.goto(adresse);
	return async () => { await page.screenshot({ path: "ecran.jpg", type: "jpeg", quality: 60 }); await navigateur.close(); };
}

// Safari dans un iPhone simulé (le plus récent que la machine connaît).
async function safariDeLIphone(adresse) {
	const liste = JSON.parse(essayer("xcrun", ["simctl", "list", "devices", "available", "-j"]));
	let choix = null;
	for (const [systeme, appareils] of Object.entries(liste.devices)) {
		const version = (systeme.match(/iOS-(\d+)-(\d+)/) || []).slice(1).map(Number);
		if (!version.length) continue;
		for (const appareil of appareils) {
			const note = version[0] * 100 + version[1] + (/Pro Max/.test(appareil.name) ? 0.5 : 0)
				- (/iPad|SE|Air|e$/.test(appareil.name) ? 50 : 0);
			if (!choix || note > choix.note) choix = { note, systeme, ...appareil };
		}
	}
	console.log("IPHONE " + choix.name + " " + choix.systeme);
	console.log(essayer("xcrun", ["simctl", "bootstatus", choix.udid, "-b"], 400000).slice(-300));
	await pause(15000);
	console.log(essayer("xcrun", ["simctl", "openurl", choix.udid, adresse]));
	return async () => {
		essayer("xcrun", ["simctl", "io", choix.udid, "screenshot", "--type=jpeg", "ecran.jpg"]);
		essayer("xcrun", ["simctl", "shutdown", choix.udid]);
	};
}

// Les rapports de plantage d'Apple : ce qui s'est arrêté, et pourquoi.
function rapports() {
	const lieux = [path.join(os.homedir(), "Library/Logs/DiagnosticReports"), "/Library/Logs/DiagnosticReports"];
	for (const lieu of lieux) {
		if (!fs.existsSync(lieu)) continue;
		for (const nom of fs.readdirSync(lieu)) {
			const fichier = path.join(lieu, nom);
			let infos;
			try { infos = fs.statSync(fichier); } catch (e) { continue; }
			if (!infos.isFile() || infos.mtimeMs < debut) continue;
			console.log("RAPPORT " + nom + " (" + infos.size + " octets)");
			if (!/WebKit|gpu|Jetsam|Safari/i.test(nom)) continue;
			try { resumer(fs.readFileSync(fichier, "utf8")); } catch (e) { console.log("  illisible : " + e.message); }
		}
	}
}

function resumer(texte) {
	const suite = texte.slice(texte.indexOf("\n") + 1);
	let r;
	try { r = JSON.parse(suite); } catch (e) { console.log(texte.slice(0, 6000)); return; }
	for (const cle of ["procName", "captureTime", "exception", "termination", "asi", "faultingThread", "vmregioninfo"])
		if (r[cle] !== undefined) console.log("  " + cle + " : " + JSON.stringify(r[cle]).slice(0, 1200));
	const fil = (r.threads || [])[r.faultingThread || 0];
	for (const f of (fil ? fil.frames : []).slice(0, 40)) {
		const image = (r.usedImages || [])[f.imageIndex] || {};
		console.log("    " + (image.name || "?") + "  " + (f.symbol || "+" + f.imageOffset) + " + " + (f.symbolLocation || 0));
	}
}

(async () => {
	await new Promise(pret => serveur.listen(8123, "127.0.0.1", pret));
	const adresse = "http://localhost:8123/";
	const fermer = ou === "iphone" ? await safariDeLIphone(adresse)
		: ou === "chrome" ? await chrome(adresse) : await safariDuMac(adresse);
	for (let passe = 0; premiere && passe < AVANT_MAX; passe++) {
		await pause(60000);
		if (passe % 3 === 2) memoire();
	}
	if (premiere) recharger = true;
	// Chaque minute au début, puis toutes les 3 minutes : la mémoire des processus de Safari.
	for (let passe = 0; passe < minutes; passe++) {
		await pause(60000);
		if (passe < 3 || passe % 3 === 0) memoire();
	}
	if (ou === "mac") essayer("screencapture", ["-x", "-t", "jpg", "ecran.jpg"]);
	await fermer();
	if (ou !== "chrome") await lireApple();
	serveur.close();
	if (fs.existsSync("ecran.jpg")) {
		if (ou !== "chrome") essayer("sips", ["-Z", "1100", "-s", "formatOptions", "60", "ecran.jpg"]);
		const texte = fs.readFileSync("ecran.jpg").toString("base64");
		console.log("CAPTURE_DEBUT ecran");
		for (let i = 0; i < texte.length; i += 3000) console.log("CAPTURE_LIGNE " + texte.slice(i, i + 3000));
		console.log("CAPTURE_FIN ecran");
	}
	process.stdout.write("Fin de l'essai\n", () => process.exit(0));
})();

async function lireApple() {
	await pause(8000);
	rapports();
	const depuis = Math.ceil((Date.now() - debut) / 60000) + "m";
	const systeme = essayer("log", ["show", "--style", "compact", "--last", depuis, "--predicate",
		'(process CONTAINS "WebKit.GPU" OR process == "kernel" OR process CONTAINS "MTLCompiler") AND '
		+ '(eventMessage CONTAINS[c] "GPU" OR eventMessage CONTAINS[c] "hang" OR eventMessage CONTAINS[c] "lost" '
		+ 'OR eventMessage CONTAINS[c] "Execution of the command buffer" OR eventMessage CONTAINS[c] "jetsam")'], 400000);
	const lignes = systeme.split("\n").filter(l => /error|abort|hang|lost|reset|jetsam|fault|exceed/i.test(l));
	console.log("JOURNAL DU SYSTÈME : " + lignes.length + " lignes");
	for (const l of lignes.slice(0, 60).concat(lignes.slice(-60))) console.log("  " + l.slice(0, 400));
}
