// essai_gardien.js — essaie la page du jeu préparée par preparer_page.py dans un vrai navigateur,
// avec un faux moteur (quelques secondes). Usage : node essai_gardien.js <page exportée par Godot>
"use strict";
const fs = require("fs");
const os = require("os");
const path = require("path");
const http = require("http");
const { execFileSync } = require("child_process");
const { chromium } = require("playwright");

const FAUX_MOTEUR = `
function Engine(config) { window.__config = config; }
Engine.getMissingFeatures = function () { return []; };
Engine.prototype.startGame = function () {
	const c = document.getElementById("canvas");
	window.__gl = c.getContext("webgl2");
	// Un vrai petit programme, dont la mémoire fait 32 Mo au départ (comme celui de Godot).
	const petit = new Uint8Array([0, 97, 115, 109, 1, 0, 0, 0, 5, 4, 1, 0, 128, 4, 7, 10, 1, 6, 109, 101, 109, 111, 114, 121, 2, 0]);
	WebAssembly.instantiate(petit, {}).then(r => { window.__memoire = r.instance.exports.memory; });
	c.addEventListener("webglcontextlost", function () { alert("WebGL context lost, please reload the page"); });
	const pack = window.__config.mainPack || window.__config.executable + ".pck";
	return Promise.all([fetch(pack), fetch(window.__config.executable + ".wasm")]).then(function (r) {
		window.__charge = r.map(function (x) { return x.status; }).join(",");
		// (Une partie ne commence jamais aussitôt.)
		setTimeout(function () { window.hyper_etat = "Monde 2, salle 3"; }, 400);
	});
};`;

function construire(version, contenu) {
	const dossier = fs.mkdtempSync(path.join(os.tmpdir(), "page_"));
	fs.copyFileSync(process.argv[2], path.join(dossier, "index.html"));
	fs.writeFileSync(path.join(dossier, "index.js"), FAUX_MOTEUR);
	fs.writeFileSync(path.join(dossier, "index.wasm"), "moteur");
	fs.writeFileSync(path.join(dossier, "index.pck"), contenu);
	fs.writeFileSync(path.join(dossier, "index.audio.worklet.js"), "");
	console.log(execFileSync("python3", [path.join(__dirname, "preparer_page.py"), dossier, version]).toString().trim());
	return dossier;
}

let echecs = 0;
function verifier(quoi, juste, detail) {
	console.log((juste ? "OK    " : "ÉCHEC ") + quoi + (detail ? " : " + detail : ""));
	if (!juste) echecs += 1;
}

(async () => {
	const V1 = construire("1111111111", "jeu 1");
	const V2 = construire("2222222222", "jeu 2");
	// Ce que le site répond : la page (peut-être une vieille copie) et la version publiée.
	let page_servie = () => V1;
	let publiee = V1;
	let pages = 0;
	let lenteur = 0;
	const serveur = http.createServer(async (demande, reponse) => {
		const adresse = new URL(demande.url, "http://x");
		const nom = adresse.pathname.slice(1) || "index.html";
		// (Une vraie ouverture seulement : pas la demande qui rafraîchit la copie gardée.)
		if (demande.headers["sec-fetch-dest"] === "document") pages += 1;
		if (nom === "version.txt") await new Promise(ok => setTimeout(ok, lenteur));
		const dossier = nom === "index.html" ? page_servie(adresse) : publiee;
		const fichier = path.join(dossier, path.basename(nom));
		if (!fs.existsSync(fichier)) { reponse.writeHead(404); reponse.end(); return; }
		reponse.writeHead(200, { "Content-Type": nom.endsWith(".html") ? "text/html"
			: nom.endsWith(".js") ? "text/javascript" : "application/octet-stream" });
		reponse.end(fs.readFileSync(fichier));
	});
	await new Promise(ok => serveur.listen(0, "127.0.0.1", ok));
	const adresse = "http://127.0.0.1:" + serveur.address().port + "/";
	const navigateur = await chromium.launch({ args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"] });
	const contexte = await navigateur.newContext({ viewport: { width: 428, height: 790 }, deviceScaleFactor: 2 });
	contexte.setDefaultTimeout(5000);
	const page = await contexte.newPage();
	const alertes = [];
	page.on("dialog", d => { alertes.push(d.message()); d.dismiss(); });
	page.on("pageerror", e => verifier("pas d'erreur dans la page", false, String(e)));
	const ouvrir = async () => { pages = 0; await page.goto(adresse); await page.waitForTimeout(900); };

	await ouvrir();
	verifier("page à jour : une seule ouverture", pages === 1 && await page.evaluate("hyper_version") === "1111111111");
	verifier("les fichiers du jeu se chargent", await page.evaluate("__charge") === "200,200");
	const taille = p => p.evaluate("__memoire.buffer.byteLength / 1048576");
	const reserve = p => p.evaluate("localStorage.getItem('hyper_reserve')");
	// (La taille voulue est lue dans la page : c'est elle qui décide.)
	const voulue = Number(fs.readFileSync(path.join(__dirname, "gardien.html"), "utf8").match(/var RESERVE = (\d+);/)[1]);
	verifier("la mémoire est réservée dès le départ", await taille(page) === voulue, await taille(page) + " Mo");
	await page.waitForTimeout(800);
	verifier("arrivé au jeu : le téléphone la supporte", await reserve(page) === '"oui"', await reserve(page));
	// Un téléphone qui a fermé la page pendant le chargement : on ne réserve plus.
	await page.evaluate(() => window.addEventListener("pagehide", () => localStorage.setItem("hyper_reserve", '"essai"')));
	await page.reload();
	await page.waitForTimeout(300);
	verifier("téléphone qui ne la supporte pas : plus de réserve",
		await taille(page) === 32 && await reserve(page) === '"non"', await taille(page) + " Mo, " + await reserve(page));
	await page.evaluate(() => localStorage.removeItem("hyper_reserve"));

	publiee = V2;
	page_servie = a => (a.searchParams.has("v") ? V2 : V1);
	await ouvrir();
	verifier("vieille copie gardée : elle va chercher la nouvelle",
		pages === 2 && await page.evaluate("hyper_version") === "2222222222", pages + " ouvertures");
	verifier("l'adresse redevient normale", page.url() === adresse, page.url());
	verifier("les fichiers neufs se chargent", await page.evaluate("__charge") === "200,200");

	page_servie = () => V1;
	await ouvrir();
	verifier("site pas encore prêt : elle n'essaie qu'une fois", pages === 2, pages + " ouvertures");

	lenteur = 700;
	await ouvrir();
	verifier("réponse lente, partie commencée : on ne la coupe pas",
		pages === 1 && await page.evaluate("hyper_version") === "1111111111", pages + " ouverture");
	lenteur = 0;

	page_servie = () => V2;
	await ouvrir();
	await page.evaluate(() => { hyper_noter("COUP Croix"); __gl.linkProgram(__gl.createProgram()); });
	await page.evaluate(() => __gl.getExtension("WEBGL_lose_context").loseContext());
	await page.waitForTimeout(400);
	verifier("coupure : le message en anglais n'apparaît plus", alertes.length === 0, alertes.join());
	const panneau = await page.locator("#gardien").innerText();
	verifier("coupure : le panneau explique", /coupée/.test(panneau) && /Monde 2, salle 3/.test(panneau));
	await page.screenshot({ path: path.join(os.tmpdir(), "gardien.png") });
	await contexte.grantPermissions(["clipboard-read", "clipboard-write"]);
	await page.click("text=Copier le rapport");
	await page.waitForTimeout(200);
	const rapport = await page.evaluate(() => navigator.clipboard.readText());
	verifier("le rapport de la boîte noire se copie",
		/image figée/.test(rapport) && /COUP Croix/.test(rapport) && /programme n° 1/.test(rapport), String.fromCharCode(10) + rapport);
	pages = 0;
	await page.click("#gardien button >> nth=0");
	await page.waitForTimeout(900);
	verifier("le bouton relance le jeu", pages === 1 && await page.locator("#gardien").count() === 0);
	const liste = JSON.parse(await page.evaluate("hyper_coupures()"));
	verifier("la coupure est notée", liste.length === 1 && liste[0].sorte === "coupure", JSON.stringify(liste));

	await page.waitForTimeout(5200);
	await page.reload();
	await page.waitForTimeout(500);
	verifier("une page rechargée normalement n'est pas une coupure",
		JSON.parse(await page.evaluate("hyper_coupures()")).length === 1);
	await page.waitForTimeout(5200);
	const autre = await contexte.newPage();
	await autre.goto(adresse);
	verifier("un arrêt brutal est noté", JSON.parse(await autre.evaluate("hyper_coupures()")).pop().sorte === "arret");
	const note = await autre.locator("#relance").innerText();
	verifier("relance : un message l'explique", /relancé tout seul/.test(note) && /Monde 2, salle 3/.test(note), note);
	await autre.screenshot({ path: path.join(os.tmpdir(), "relance.png") });
	await autre.click("#relance button >> nth=0");
	await autre.waitForTimeout(200);
	const rapport_relance = await autre.evaluate(() => navigator.clipboard.readText());
	verifier("relance : le rapport se copie, avec la mémoire du jeu", /mémoire du jeu : /.test(rapport_relance),
		String.fromCharCode(10) + rapport_relance);
	await autre.click("#relance button >> nth=1");
	verifier("relance : « D'accord » enlève le message", await autre.locator("#relance").count() === 0);

	// Le téléphone ferme la page pendant qu'on est ailleurs : le même onglet revient, sans au revoir.
	const poser = quand => autre.evaluate(q => {
		// (Après l'au revoir de cette page : c'est comme si elle n'avait pas pu le dire.)
		window.addEventListener("pagehide", () => localStorage.setItem("hyper_en_cours", JSON.stringify({
			etat: "Monde 3, salle 1", version: "x", minutes: 9, visible: false, quand: Date.now() - q, rapport: "r" })));
	}, quand);
	await poser(60000);
	await autre.reload();
	verifier("fermée en arrière-plan : c'est expliqué", /pendant que tu étais ailleurs/.test(
		await autre.locator("#relance").innerText()));
	await poser(3 * 3600000);
	await autre.reload();
	verifier("fermée il y a des heures : seulement noté", await autre.locator("#relance").count() === 0
		&& /arrière-plan/.test(JSON.parse(await autre.evaluate("hyper_coupures()")).pop().etat));
	await autre.evaluate(() => localStorage.setItem("hyper_en_cours", JSON.stringify({ etat: "Hub", visible: false,
		quand: Date.now(), minutes: 1 })));
	const neuf = await contexte.newPage();
	await neuf.goto(adresse);
	verifier("un nouvel onglet après une fermeture normale : rien", await neuf.locator("#relance").count() === 0);
	await navigateur.close();
	serveur.close();
	console.log(echecs === 0 ? "GARDIEN OK" : "GARDIEN : " + echecs + " échec(s)");
	process.exit(echecs === 0 ? 0 : 1);
})();
