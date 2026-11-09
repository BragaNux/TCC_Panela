// Troca a chave da Anthropic do servidor. Lê o valor novo de um arquivo fora do
// git, testa a chave antes de tocar na VM e volta ao backup se algo falhar.
// Só imprime o resultado de cada conferência, nunca a chave.
//
// Antes de rodar (VPN ligada):
//   panela-app/secrets/novas-chaves.env   ANTHROPIC_API_KEY=...
//
// Uso, a partir de panela-app/:
//   node deploy/vm/trocar-chave-ia.mjs --conferir   só testa a chave e o SSH
//   node deploy/vm/trocar-chave-ia.mjs              aplica
import fs from "node:fs";
import { createHash } from "node:crypto";
import { spawnSync } from "node:child_process";

const HOST = "usuario@192.168.49.54";
const SSH = ["-o", "BatchMode=yes", "-o", "ConnectTimeout=10", HOST];
const ARQUIVO = "secrets/novas-chaves.env";
const MODELO = "claude-haiku-5-5"; // o padrão do AiService
const conferir = process.argv.includes("--conferir");

function falha(msg) {
  console.error(`PAROU: ${msg}`);
  process.exit(1);
}

function ssh(script, input = "") {
  const r = spawnSync("ssh", [...SSH, script], { input, encoding: "utf8", maxBuffer: 1 << 24 });
  return { code: r.status, out: (r.stdout ?? "").trim(), err: (r.stderr ?? "").trim() };
}

// ---- Chave nova --------------------------------------------------------------
if (!fs.existsSync(ARQUIVO)) falha(`falta ${ARQUIVO}`);
const chave = fs.readFileSync(ARQUIVO, "utf8").match(/^ANTHROPIC_API_KEY=(.*)$/m)?.[1]?.trim();
if (!chave) falha(`ANTHROPIC_API_KEY está vazio em ${ARQUIVO}`);
if (!chave.startsWith("sk-ant-")) falha("ANTHROPIC_API_KEY não parece uma chave da Anthropic");
if (/['\s]/.test(chave)) falha("a chave tem aspas ou espaço; confira o arquivo");

const teste = await fetch("https://api.anthropic.com/v1/messages", {
  method: "POST",
  headers: { "x-api-key": chave, "anthropic-version": "2023-06-01", "content-type": "application/json" },
  body: JSON.stringify({ model: MODELO, max_tokens: 8, messages: [{ role: "user", content: "Responda apenas: ok" }] }),
});
if (teste.status !== 200) falha(`a Anthropic recusou a chave nova (HTTP ${teste.status}); a VM não foi tocada`);
console.log(`chave nova responde com ${MODELO}`);

// ---- VM ----------------------------------------------------------------------
const vm = ssh(`cd ~/panela && grep -c '^ANTHROPIC_API_KEY=' .env`);
if (vm.code !== 0 || vm.out !== "1") falha(`não achei a chave no .env da VM (VPN ligada?) ${vm.err}`);
console.log("SSH ok; .env da VM encontrado");
if (conferir) process.exit(0);

// ---- Aplica ------------------------------------------------------------------
const data = new Date().toISOString().replace(/[-:T]/g, "").slice(0, 12);
const backup = `backups/env.${data}`;
const grava = ssh(
  `set -e; cd ~/panela; umask 077; mkdir -p backups; cp -p .env ${backup}
K=$(cat); { grep -v '^ANTHROPIC_API_KEY=' .env; printf "ANTHROPIC_API_KEY='%s'\\n" "$K"; } > .env.novo
mv .env.novo .env; echo gravado`,
  chave,
);
if (grava.code !== 0 || grava.out !== "gravado") falha(`não gravou; a VM segue como estava ${grava.err}`);
console.log(`gravado na VM; backup em ~/panela/${backup}`);

const sobeApi = `docker compose up -d --force-recreate api >/dev/null 2>&1; for i in $(seq 1 45); do c=$(curl -s -o /dev/null -w '%{http_code}' localhost:8080/api/health || true); [ "$c" = 200 ] && break; sleep 2; done; echo "$c"`;

function volta(motivo) {
  const r = ssh(`cd ~/panela && cp -p ${backup} .env && ${sobeApi}`);
  falha(`${motivo}. Voltei ao backup; /api/health depois de voltar: ${r.out}`);
}

const saude = ssh(`cd ~/panela && ${sobeApi}`).out;
console.log("API depois de reiniciar, /api/health:", saude);
if (saude !== "200") volta("a API não voltou com a chave nova");

// ---- Confere dentro do container e a partir da VM, sem mostrar a chave --------
const hashLocal = createHash("sha256").update(chave).digest("hex");
const hashApi = ssh(`cd ~/panela && docker compose exec -T api printenv ANTHROPIC_API_KEY | tr -d '\\r\\n' | sha256sum | cut -d' ' -f1`).out;
console.log("o container está com a chave nova:", hashApi === hashLocal ? "sim" : "NÃO");
if (hashApi !== hashLocal) volta("o container não ficou com a chave nova");

const daVm = ssh(
  `cd ~/panela; K=$(sed -n "s/^ANTHROPIC_API_KEY='\\(.*\\)'$/\\1/p" .env); printf 'header = "x-api-key: %s"\\n' "$K" | curl -s -K - -o /dev/null -w '%{http_code}' -H 'anthropic-version: 2023-06-01' https://api.anthropic.com/v1/models`,
).out;
console.log("Anthropic a partir da VM (esperado 200):", daVm);
if (daVm !== "200") volta("a VM não conseguiu usar a chave nova");

// ---- Cópia local --------------------------------------------------------------
if (fs.existsSync(".env")) {
  const texto = fs.readFileSync(".env", "utf8");
  fs.writeFileSync(".env", texto.replace(/^ANTHROPIC_API_KEY=.*$/m, () => `ANTHROPIC_API_KEY=${chave}`));
}
fs.rmSync(ARQUIVO);
console.log("cópia local atualizada; arquivo temporário apagado.");
