# spike-s5 — Firebase AI Logic + App Check

App descartável do spike S5 ([#6](https://github.com/Diogoo01/Snapplate/issues/6)).
Conclusões em [docs/spikes/005-firebase-ai-logic.md](../docs/spikes/005-firebase-ai-logic.md).
Não é mantida.

Para correr:
1. Pôr o `google-services.json` do projeto Firebase em `app/` (está no
   `.gitignore`; nunca o commitar).
2. Abrir esta pasta no Android Studio e correr no emulador.
3. Registar o debug token que aparece no logcat em App Check → Manage debug
   tokens (é secreto: não o colar em issues, PRs nem no chat) e apagá-lo no fim.

Spike S12 ([#22](https://github.com/Diogoo01/Snapplate/issues/22)): os botões
"Backend S12" e "Backend sem token" enviam a foto para o Worker em
[`spike-s12/`](../spike-s12/). O endereço vem de `-PbackendUrl=...` no
Gradle; por omissão é o `wrangler dev` local (`http://10.0.2.2:8787`).
