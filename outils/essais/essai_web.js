// essai_web.js — ouvre la version web du jeu dans un vrai navigateur (Chrome, sans écran), avec la
// taille d'écran d'un iPhone, et compte la mémoire graphique (étape 542).
//
//   node essai_web.js <dossier du jeu exporté> [--finesse 3] [--minutes 20] [-- arguments du jeu]
//
// Comment ça compte : avant que le jeu démarre, on remplace les fonctions du navigateur qui
// réservent de la mémoire graphique (texImage2D, bufferData...) par des copies qui notent combien
// d'octets sont pris, puis rendus. À chaque ligne « MEMOIRE » écrite par le jeu
// (systemes/verification/essai_memoire.gd), on ajoute ce total et les plus gros morceaux.
// « --sans-reserve » : la place n'est pas réservée d'avance (lignes « GRANDIT »).
// Les lignes « DETAIL ... ouvert » (les grands menus, essai_memoire.gd --detail) sont photographiées.
// « --coupure » : à la fin, on coupe l'image exprès, pour voir ce que la page affiche.
"use strict";
const http = require("http");
const fs = require("fs");
const path = require("path");
let playwright;
try { playwright = require("playwright"); } catch (e) { playwright = require("playwright-core"); }

const mots = process.argv.slice(2);
const coupe = mots.indexOf("--");
const reglages = coupe >= 0 ? mots.slice(0, coupe) : mots;
const argumentsDuJeu = coupe >= 0 ? mots.slice(coupe) : [];
const dossier = reglages[0];
const lire = (nom, defaut) => reglages.includes(nom)
	? Number(reglages[reglages.indexOf(nom) + 1]) : defaut;
const finesse = lire("--finesse", 3);
const minutes = lire("--minutes", 20);

const TYPES = { ".html": "text/html", ".js": "text/javascript", ".wasm": "application/wasm",
	".png": "image/png", ".txt": "text/plain" };

// Le site du jeu, sur cette machine. On ajoute les arguments à la page (comme « -- --photos »).
const serveur = http.createServer((demande, reponse) => {
	const nom = decodeURIComponent(demande.url.split("?")[0]).replace(/^\/+/, "") || "index.html";
	const fichier = path.join(dossier, path.normalize(nom));
	if (!fichier.startsWith(path.normalize(dossier)) || !fs.existsSync(fichier)) {
		reponse.writeHead(404); reponse.end(); return;
	}
	let contenu = fs.readFileSync(fichier);
	if (nom === "index.html" && argumentsDuJeu.length) {
		const page = contenu.toString();
		if (!/"args": ?\[\]/.test(page)) console.log("ATTENTION : « args » introuvable dans la page");
		contenu = page.replace(/"args": ?\[\]/, '"args":' + JSON.stringify(argumentsDuJeu));
	}
	reponse.writeHead(200, { "Content-Type": TYPES[path.extname(nom)] || "application/octet-stream" });
	reponse.end(contenu);
});

// Ce qui suit tourne DANS la page, avant le jeu.
function compter() {
	const OCTETS = { 0x8058: 4, 0x8C43: 4, 0x8051: 4, 0x822B: 2, 0x8229: 1, 0x881A: 8, 0x8C3A: 4,
		0x8059: 4, 0x88F0: 4, 0x81A5: 2, 0x81A6: 4, 0x8CAC: 4, 0x8CAD: 8, 0x8814: 16, 0x822E: 4,
		0x822F: 4, 0x8230: 8, 0x822D: 2, 0x8227: 2, 0x8C3D: 4, 0x8D70: 16, 0x8D7C: 4, 0x8232: 1,
		0x8236: 4, 0x823C: 8 };
	const NOMS = { 0x8058: "RGBA8", 0x8C43: "SRGB8A8", 0x881A: "RGBA16F", 0x8C3A: "R11G11B10F",
		0x8059: "RGB10A2", 0x88F0: "D24S8", 0x81A5: "D16", 0x81A6: "D24", 0x8CAC: "D32F",
		0x8814: "RGBA32F", 0x8229: "R8", 0x822B: "RG8" };
	const PAR_TYPE = { 0x1401: 1, 0x140B: 2, 0x1406: 4, 0x8D61: 2, 0x1403: 2, 0x1405: 4 };
	const CANAUX = { 0x1908: 4, 0x1907: 3, 0x8227: 2, 0x1903: 1, 0x1909: 1, 0x190A: 2, 0x1906: 1,
		0x8D99: 4, 0x8D94: 1, 0x1902: 1 };
	const memoire = { textures: new Map(), tampons: new Map(), rendus: new Map(), wasm: null, toile: null };
	window.__memoire = memoire;
	const parPixel = (interne, type) => OCTETS[interne]
		|| (CANAUX[interne] || 4) * (PAR_TYPE[type] || 1);
	const obtenir = HTMLCanvasElement.prototype.getContext;
	HTMLCanvasElement.prototype.getContext = function (sorte, options) {
		const gl = obtenir.call(this, sorte, options);
		if (!gl || !/webgl/.test(sorte) || gl.__compte) return gl;
		gl.__compte = true;
		memoire.toile = this;
		memoire.gl = gl;
		console.log("NAVIGATEUR contexte " + JSON.stringify(gl.getContextAttributes()));
		const liees = {};
		let unite = 0;
		const tampon = {};
		let rendu = null;
		const remplacer = (nom, avant) => {
			const vraie = gl[nom];
			if (vraie) gl[nom] = function (...a) { avant(...a); return vraie.apply(gl, a); };
		};
		const CUBES = c => (c >= 0x8515 && c <= 0x851A) ? 0x8513 : c;
		const noter = (cible, niveau, octets, texte) => {
			const t = liees[unite + ":" + CUBES(cible)];
			if (!t) return;
			let f = memoire.textures.get(t);
			if (!f) { f = { niveaux: {}, texte: "" }; memoire.textures.set(t, f); }
			f.niveaux[cible + ":" + niveau] = octets;
			if (niveau === 0) f.texte = texte;
		};
		remplacer("activeTexture", u => { unite = u; });
		remplacer("bindTexture", (c, t) => { liees[unite + ":" + c] = t; });
		remplacer("deleteTexture", t => memoire.textures.delete(t));
		remplacer("texImage2D", (c, n, i, l, h, b, f, ty) => {
			if (typeof l === "number" && typeof b === "number")
				noter(c, n, l * h * parPixel(i, ty), l + "x" + h + " " + (NOMS[i] || i));
		});
		remplacer("compressedTexImage2D", (c, n, i, l, h, b, d) => noter(c, n,
			(d && d.byteLength) || d || 0, l + "x" + h + " compressée"));
		remplacer("texImage3D", (c, n, i, l, h, p, b, f, ty) =>
			noter(c, n, l * h * p * parPixel(i, ty), l + "x" + h + "x" + p + " " + (NOMS[i] || i)));
		const reserver = (c, n, i, l, h, p) => {
			let total = 0;
			for (let k = 0; k < n; k++)
				total += Math.max(1, l >> k) * Math.max(1, h >> k) * p * parPixel(i, 0);
			noter(c, 0, total, l + "x" + h + (p > 1 ? "x" + p : "") + " " + (NOMS[i] || i));
		};
		remplacer("texStorage2D", (c, n, i, l, h) => reserver(c, n, i, l, h, c === 0x8513 ? 6 : 1));
		remplacer("texStorage3D", (c, n, i, l, h, p) => reserver(c, n, i, l, h, p));
		remplacer("generateMipmap", c => {
			const t = liees[unite + ":" + c];
			const f = t && memoire.textures.get(t);
			if (f && Object.keys(f.niveaux).length === 1) f.niveaux.reductions = Object.values(f.niveaux)[0] / 3;
		});
		remplacer("bindBuffer", (c, b) => { tampon[c] = b; });
		// (Godot donne TOUTE la mémoire du jeu, plus l'endroit et la longueur : c'est elle qu'on compte.)
		remplacer("bufferData", (c, d, usage, debut, longueur) => {
			const octets = typeof d === "number" ? d
				: !d ? 0 : longueur ? longueur * (d.BYTES_PER_ELEMENT || 1) : d.byteLength;
			if (tampon[c]) memoire.tampons.set(tampon[c], octets);
		});
		remplacer("deleteBuffer", b => memoire.tampons.delete(b));
		remplacer("bindRenderbuffer", (c, r) => { rendu = r; });
		remplacer("renderbufferStorage", (c, i, l, h) =>
			memoire.rendus.set(rendu, { octets: l * h * parPixel(i, 0), texte: l + "x" + h + " " + (NOMS[i] || i) }));
		remplacer("renderbufferStorageMultisample", (c, e, i, l, h) =>
			memoire.rendus.set(rendu, { octets: e * l * h * parPixel(i, 0),
				texte: l + "x" + h + " " + (NOMS[i] || i) + " x" + e }));
		remplacer("deleteRenderbuffer", r => memoire.rendus.delete(r));
		return gl;
	};
	// Chaque fois que la mémoire du jeu grandit : de combien, et (avec la version d'essai du moteur,
	// « Version : debug ») quelle partie de Godot a demandé la place (étape 631).
	const grandir = WebAssembly.Memory.prototype.grow;
	WebAssembly.Memory.prototype.grow = function (pages) {
		const avant = this.buffer.byteLength / 1048576;
		const resultat = grandir.call(this, pages);
		console.log("GRANDIT " + avant.toFixed(0) + " -> " + (this.buffer.byteLength / 1048576).toFixed(0) + " Mo\n"
			+ String(new Error().stack).split("\n").slice(2, 30).map(l => l.trim().replace(/\(?http\S*/, "").slice(0, 110)).join(" < "));
		return resultat;
	};
	// La mémoire du jeu lui-même (hors carte graphique).
	for (const nom of ["instantiate", "instantiateStreaming"]) {
		const vraie = WebAssembly[nom];
		WebAssembly[nom] = function (...a) {
			return vraie.apply(WebAssembly, a).then(r => {
				const e = (r.instance || r).exports;
				for (const v of Object.values(e)) if (v instanceof WebAssembly.Memory) memoire.wasm = v;
				return r;
			});
		};
	}
	window.__resume = function () {
		const Mo = o => (o / 1048576).toFixed(1);
		let images = 0, formes = 0, rendus = 0;
		const groupes = {};
		const ajouter = (texte, octets) => {
			const g = groupes[texte] || (groupes[texte] = [0, 0]);
			g[0] += 1; g[1] += octets;
		};
		for (const f of memoire.textures.values()) {
			const o = Object.values(f.niveaux).reduce((x, y) => x + y, 0);
			images += o; ajouter(f.texte, o);
		}
		const tailles = {};
		for (const o of memoire.tampons.values()) {
			formes += o;
			const g = tailles[o] || (tailles[o] = [0, 0]);
			g[0] += 1; g[1] += o;
		}
		const lourds = Object.entries(tailles).sort((x, y) => y[1][1] - x[1][1]).slice(0, 8)
			.map(([o, [n, t]]) => n + " x " + (o / 1024).toFixed(0) + " Ko = " + Mo(t)).join(" ; ");
		for (const f of memoire.rendus.values()) { rendus += f.octets; ajouter("rendu " + f.texte, f.octets); }
		const gros = Object.entries(groupes).sort((x, y) => y[1][1] - x[1][1]).slice(0, 12)
			.map(([t, [n, o]]) => n + " x " + t + " = " + Mo(o)).join(" ; ");
		const t = memoire.toile;
		const ecran = t ? t.width * t.height * 4 * 3 : 0;
		return "CARTE images " + Mo(images) + " (" + memoire.textures.size + "), rendus " + Mo(rendus)
			+ ", formes " + Mo(formes) + " (" + memoire.tampons.size + "), écran ~" + Mo(ecran)
			+ " (" + (t ? t.width + "x" + t.height : "?") + "), TOTAL " + Mo(images + rendus + formes + ecran)
			+ " Mo | jeu (wasm) " + Mo(memoire.wasm ? memoire.wasm.buffer.byteLength : 0) + " Mo\n    " + gros
			+ "\n    formes : " + lourds;
	};
	// Le moment où la mémoire du jeu grossit (elle ne rétrécit jamais).
	let avant = 0;
	setInterval(() => {
		const octets = memoire.wasm ? memoire.wasm.buffer.byteLength : 0;
		if (octets > avant) console.log("NAVIGATEUR mémoire du jeu : " + (avant / 1048576).toFixed(0)
			+ " -> " + (octets / 1048576).toFixed(0) + " Mo");
		avant = octets;
	}, 100);
	const ecrire = console.log;
	console.log = function (...a) {
		ecrire.apply(console, a);
		if (String(a[0]).startsWith("MEMOIRE")) ecrire.call(console, "  " + window.__resume());
	};
}

(async () => {
	await new Promise(pret => serveur.listen(0, "127.0.0.1", pret));
	const adresse = "http://127.0.0.1:" + serveur.address().port + "/";
	const navigateur = await playwright.chromium.launch({
		channel: process.env.CI ? "chrome" : undefined,
		args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist"],
	});
	const contexte = await navigateur.newContext({
		viewport: { width: 428, height: 790 }, deviceScaleFactor: finesse, isMobile: true, hasTouch: true,
		userAgent: "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 "
			+ "(KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1",
	});
	const page = await contexte.newPage();
	await page.addInitScript(compter);
	// « --sans-reserve » : le gardien ne réserve rien, pour voir de combien le jeu a vraiment besoin.
	if (reglages.includes("--sans-reserve")) await page.addInitScript(() => {
		try { localStorage.setItem("hyper_reserve", '"non"'); } catch (e) { /* page vide */ }
	});
	let fini;
	const fin = new Promise(ok => { fini = ok; });
	const debut = Date.now();
	const photos = [];
	page.on("console", m => {
		const texte = m.text();
		console.log("[" + ((Date.now() - debut) / 1000).toFixed(0) + " s] " + texte.slice(0, 3500));
		if (texte.startsWith("MEMOIRE fin")) fini("fini");
		// Les grands menus : une photo de chacun (le jeu attend un peu après cette ligne).
		if (/^DETAIL .*(ouvert|onglet 2|cases vues|objets\))$/.test(texte)) {
			const nom = "menu_" + (photos.length + 1);
			photos.push(nom);
			page.screenshot({ path: nom + ".jpg", type: "jpeg", quality: 70, timeout: 60000 })
				.catch(e => console.log("Photo manquée : " + String(e).slice(0, 200)));
		}
	});
	page.on("dialog", d => { console.log("BOITE DU NAVIGATEUR : " + d.message()); d.dismiss(); });
	page.on("pageerror", e => console.log("ERREUR DE PAGE : " + String(e).slice(0, 500)));
	page.on("crash", () => fini("LA PAGE A PLANTÉ"));
	await page.goto(adresse);
	const raison = await Promise.race([fin, new Promise(ok => setTimeout(() => ok("temps écoulé"), minutes * 60000))]);
	console.log("NAVIGATEUR fin : " + raison);
	try {
		console.log(await page.evaluate(() => window.__resume()));
		await page.screenshot({ path: "ecran.jpg", type: "jpeg", quality: 70, timeout: 120000 });
		if (reglages.includes("--coupure")) {
			await page.evaluate(() => window.__memoire.gl.getExtension("WEBGL_lose_context").loseContext());
			await page.waitForTimeout(3000);
			await page.screenshot({ path: "coupure.jpg", type: "jpeg", quality: 70, timeout: 120000 });
		}
	} catch (e) { console.log("Capture impossible : " + String(e).slice(0, 300)); }
	await navigateur.close();
	serveur.close();
	for (const nom of ["ecran", "coupure"].concat(photos)) {
		if (!fs.existsSync(nom + ".jpg")) continue;
		const texte = fs.readFileSync(nom + ".jpg").toString("base64");
		console.log("CAPTURE_DEBUT " + nom);
		for (let i = 0; i < texte.length; i += 3000) console.log("CAPTURE_LIGNE " + texte.slice(i, i + 3000));
		console.log("CAPTURE_FIN " + nom);
	}
	// On ne quitte que quand tout est écrit (sinon la fin des photos se perd en route).
	process.stdout.write("Fin de l'essai\n", () => process.exit(0));
})();
