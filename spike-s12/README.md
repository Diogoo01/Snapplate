# spike-s12 — backend em Cloudflare Workers

Worker descartável do spike S12 ([#22](https://github.com/Diogoo01/Snapplate/issues/22)).
Conclusões em [docs/spikes/012-backend.md](../docs/spikes/012-backend.md).
Não é mantido.

Recebe uma foto da app, verifica o token do Firebase App Check e chama o
Gemini com a chave guardada nos secrets da Cloudflare. O prompt e o schema
vêm de [`evals/`](../evals/).

Para correr (no Windows, `npx.cmd` em vez de `npx` no PowerShell):
```powershell
npm install
npx.cmd wrangler login
npx.cmd wrangler dev       # local: chave em .dev.vars (GEMINI_API_KEY=...), fora do git
npx.cmd wrangler deploy    # publicar
```
A chave para o Worker publicado vai com `wrangler secret put GEMINI_API_KEY`
e nunca para o repositório.
