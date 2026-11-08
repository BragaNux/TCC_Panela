// Troca as chaves do servidor sem que elas passem pelo chat nem apareçam na
// tela: lê os valores novos de arquivos fora do git, grava na VM por stdin e
// só imprime o resultado de cada conferência.
//
// Antes de rodar (VPN ligada):
//   panela-app/secrets/novas-chaves.env   ANTHROPIC_API_KEY=...  e  SMTP_PASS=...
//   panela-app/secrets/firebase-novo.json chave de serviço baixada do Firebase
//
// Uso, a partir de panela-app/:
//   node deploy/vm/trocar-chaves.mjs --conferir   só valida os arquivos e o SSH
//   node deploy/vm/trocar-chaves.mjs              aplica
//
// O JWT_SECRET novo é gerado na própria VM (todo mundo precisa entrar de novo).
// A senha do Postgres não muda: o banco não publica porta e ela nunca saiu da VM.
import fs from "node:fs";
import { spawnSync } from "node:child_process";

const HOST = "usuario@192.168.49.54";
const SSH = ["-o", "BatchMode=yes", "-o", "ConnectTimeout=10", HOST];
const CHAVES = "secrets/novas-chaves.env";
const FIREBASE = "secrets/firebase-novo.json";
const conferir = process.argv.includes("--conferir");

function falha(msg) {
  console.error(`PAROU: ${msg}`);
  process.exit(1);
}

function ssh(script, input = "") {
  const r = spawnSync("ssh", [...SSH, script], { input, encoding: "utf8", maxBuffer: 1 << 24 });
  return { code: r.status, out: (r.stdout ?? "").trim(), err: (r.stderr ?? "").trim() };
}

// ---- Arquivos locais -------------------------------------------------------
if (!fs.existsSync(CHAVES)) falha(`falta ${CHAVES}`);
const novas = {};
for (const l of fs.readFileSync(CHAVES, "utf8").split(/\r?\n/)) {
  const m = l.match(/^([A-Z_]+)=(.*)$/);
  if (m) novas[m[1]] = m[2].trim();
}
for (const nome of ["ANTHROPIC_API_KEY", "SMTP_PASS"]) {
  if (!novas[nome]) falha(`${nome} está vazio em ${CHAVES}`);
  if (novas[nome].includes("'")) falha(`${nome} tem aspas simples; gere outro valor`);
}
if (!novas.ANTHROPIC_API_KEY.startsWith("sk-ant-")) falha("ANTHROPIC_API_KEY não parece uma chave da Anthropic");

if (!fs.existsSync(FIREBASE)) falha(`falta ${FIREBASE}`);
const firebaseTexto = fs.readFileSync(FIREBASE, "utf8");
let firebase;
try {
  firebase = JSON.parse(firebaseTexto);
} catch {
  falha(`${FIREBASE} não é um JSON válido`);
}
if (firebase.type !== "service_account" || !firebase.private_key) falha(`${FIREBASE} não é uma chave de serviço`);

// ---- VM --------------------------------------------------------------------
const vm = ssh(`cd ~/panela && grep -c -E '^(ANTHROPIC_API_KEY|SMTP_PASS|JWT_SECRET)=' .env`);
if (vm.code !== 0 || vm.out !== "3") falha(`não confirmei as 3 variáveis no .env da VM (VPN ligada?) ${vm.err}`);
const atual = ssh(`python3 -c "import json;print(json.load(open('$HOME/panela/secrets/firebase-service-account.json'))['project_id'])"`);
if (atual.code !== 0) falha("não consegui ler o projeto Firebase atual da VM");
if (atual.out !== firebase.project_id) falha(`a chave nova é de outro projeto Firebase (${firebase.project_id}, a VM usa ${atual.out})`);
console.log("arquivos e SSH ok; projeto Firebase confere:", atual.out);
if (conferir) process.exit(0);

// ---- Aplica ----------------------------------------------------------------
const data = new Date().toISOString().replace(/[-:T]/g, "").slice(0, 12);
const env = `ANTHROPIC_API_KEY='${novas.ANTHROPIC_API_KEY}'\nSMTP_PASS='${novas.SMTP_PASS}'\n`;
const aplica = ssh(
  `set -e; cd ~/panela; umask 077; mkdir -p backups
cp -p .env backups/env.${data}; cp -p secrets/firebase-service-account.json backups/firebase.${data}.json
cat > .env.valores
{ grep -v -E '^(ANTHROPIC_API_KEY|SMTP_PASS|JWT_SECRET)=' .env; cat .env.valores; echo "JWT_SECRET=$(openssl rand -hex 48)"; } > .env.novo
mv .env.novo .env; rm -f .env.valores; echo gravado`,
  env,
);
if (aplica.code !== 0 || aplica.out !== "gravado") falha(`não gravou o .env; a VM segue como estava ${aplica.err}`);
const fb = ssh(`umask 077; cat > ~/panela/secrets/firebase-service-account.json && echo gravado`, firebaseTexto);
if (fb.out !== "gravado") falha(`não gravou o Firebase. Backup em ~/panela/backups (${data}) ${fb.err}`);
console.log(`gravado na VM; backup em ~/panela/backups (${data})`);

const sobe = ssh(`cd ~/panela && docker compose up -d --force-recreate api 2>&1 | tail -1; sleep 10; curl -s -o /dev/null -w '%{http_code}' localhost:8080/api/health`);
console.log("API depois de reiniciar, /api/health:", sobe.out.split("\n").pop());

// ---- Confere cada chave nova sem mostrá-la ----------------------------------
const anthropic = ssh(
  `cd ~/panela; K=$(sed -n "s/^ANTHROPIC_API_KEY='\\(.*\\)'$/\\1/p" .env); printf 'header = "x-api-key: %s"\\n' "$K" | curl -s -K - -o /dev/null -w '%{http_code}' -H 'anthropic-version: 2023-06-01' https://api.anthropic.com/v1/models`,
);
console.log("Anthropic com a chave nova (esperado 200):", anthropic.out);
const smtp = ssh(
  `cd ~/panela; U=$(sed -n "s/^SMTP_USER=//p" .env | tr -d "'\\""); P=$(sed -n "s/^SMTP_PASS='\\(.*\\)'$/\\1/p" .env); printf 'user = "%s:%s"\\n' "$U" "$P" | curl -s -K - --ssl-reqd --max-time 20 -o /dev/null smtp://smtp.hostinger.com:587; echo $?`,
);
console.log("SMTP com a senha nova (esperado 0; 67 é senha recusada):", smtp.out);
const logs = ssh(`cd ~/panela && docker compose logs --since 2m api 2>&1 | grep -i -c 'firebase.*\\(fail\\|error\\|invalid\\)' || true`);
console.log("erros de Firebase no log da API (esperado 0):", logs.out);

// ---- Cópias locais ----------------------------------------------------------
function trocaLocal(arquivo, nome, valor) {
  if (!fs.existsSync(arquivo)) return console.log(`sem ${arquivo}, pulei`);
  const texto = fs.readFileSync(arquivo, "utf8");
  fs.writeFileSync(arquivo, texto.replace(new RegExp(`^${nome}=.*$`, "m"), () => `${nome}=${valor}`));
}
trocaLocal(".env", "ANTHROPIC_API_KEY", novas.ANTHROPIC_API_KEY);
trocaLocal("secrets/smtp.env", "SMTP_PASS", novas.SMTP_PASS);
if (fs.existsSync("secrets/firebase-service-account.json")) fs.copyFileSync(FIREBASE, "secrets/firebase-service-account.json");
fs.rmSync(CHAVES);
fs.rmSync(FIREBASE);
console.log("cópias locais atualizadas; arquivos temporários apagados.");
console.log("Agora apague as chaves ANTIGAS nos painéis da Anthropic e do Firebase.");
