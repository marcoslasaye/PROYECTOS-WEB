# Pasos Manuales (lo que NO hacen ni los scripts ni los agentes)

Esta guía resume **únicamente** lo que tienes que hacer tú paso a paso, porque ni `backup-kit.ps1` ni los agentes lo hacen por su cuenta.

Con tu repo privado `PROYECTOS-WEB` en GitHub, **ya no necesitas usar Google Drive ni USB en el día a día**: la memoria (`engram-memory.json`) viaja dentro de `.engram\` en el mismo repo privado.

---

## 1. En una PC nueva desde cero (solo la primera vez)

1. **Instalar los programas base:**
   - Node.js (LTS) + Git
   - OpenCode
   - Antigravity
   - Engram (misma versión o más nueva)
2. **Iniciar sesión en tus cuentas (por seguridad no viajan):**
   - Login en GitHub (para poder clonar y hacer `push` / `pull` en tus repos privados).
   - Login en Google / Antigravity.
3. **Traer el workspace (elige una de las dos formas):**
   - **Forma A (desde GitHub):** clona `PROYECTOS-WEB` en `C:\Users\<tu-usuario>\Documents\PROYECTOS-WEBS` y clona adentro cada subproyecto.
   - **Forma B (con el kit por Drive/USB):** descomprime `PROYECTOS-WEBS.zip` en `C:\Users\<tu-usuario>\Documents\PROYECTOS-WEBS`.
4. **Configs globales de herramientas (solo la primera vez o si cambias skills/MCPs):**
   - Lleva por Drive/USB las carpetas `gemini\` (incluye `antigravity\mcp\`) y `opencode-config\` de tu último kit, y pídele al agente que las copie a `%USERPROFILE%\.gemini` y `%USERPROFILE%\.config\opencode`, importe `.engram\engram-memory.json` y corra `npm install` en los proyectos.
5. **Re-autorizar MCPs con cuenta:** vuelve a loguearte en Google Analytics / Google Search Console si te lo pide Antigravity.

---

## 2. Al terminar de trabajar en una PC (flujo diario, sin Drive/USB)

Solo dale esta orden al agente (el agente no sabe solo que te vas a ir):

> *"Guarda un resumen de sesión en Engram, corre `backup-kit.ps1 -SyncOnly` y haz `git commit` + `git push` en este proyecto y en la raíz `PROYECTOS-WEBS`."*

*(Nota: si añadiste un skill o MCP global nuevo en `gemini\` o `opencode-config\`, ahí sí corre `backup-kit.ps1 -NoWorkspace` y guarda esas carpetas en Drive/USB para la otra PC).*

---

## 3. Al empezar a trabajar en la otra PC (flujo diario, sin Drive/USB)

Solo dale esta orden al agente al abrir el proyecto:

> *"Haz `git pull` en `PROYECTOS-WEBS` y en `<proyecto>`, importa `.engram\engram-memory.json`, revisa el último resumen de sesión en Engram para `<proyecto>` y continuemos desde ahí."*

---

## 4. Si creaste un proyecto nuevo (con `new-project.ps1`)

1. **Crear el repo remoto en GitHub** para ese proyecto nuevo y pedirle al agente que haga el primer `git push`.
2. **En la otra PC:** pedirle al agente que entre a `PROYECTOS-WEBS`, ejecute `git clone <url-del-repo>` + `npm install`, e importe `.engram\engram-memory.json`.
   *(Gracias al `.gitignore` de `PROYECTOS-WEBS`, la raíz ignora automáticamente el proyecto nuevo sin que tengas que tocar nada).*
3. **Archivos `.env`:** si el proyecto usa `.env`, cópialo manualmente la primera vez (o cuando agregues claves nuevas), porque por seguridad no se sube a GitHub.

---

## 5. Si trabajas desde una PC prestada / de otra persona

### Qué haces TÚ manualmente
1. **Usar tu propio usuario de Windows** (si te dejan crearlo) para no mezclar tus configs/credenciales con las del dueño.
2. **Logins temporales:** iniciar sesión en GitHub y Google/Antigravity solo mientras trabajas.
3. **Al terminar (seguridad):**
   - **Cerrar sesión** de GitHub, Google/Antigravity y navegador si la PC no es de confianza.
   - Si copiaste archivos `.env` con claves privadas, **borrarlos** (o borrar tu carpeta temporal) al irte si compartes usuario.

### Qué le pides al AGENTE IA
1. **Al empezar:**
   > *"Haz `git pull` en `PROYECTOS-WEBS` y en `<proyecto>`, importa `.engram\engram-memory.json`, y si vamos a dejar cambios a medias crea una rama `wip/sesion` para no tocar `main`."*
2. **Al terminar:**
   > *"Guarda un resumen de sesión en Engram, corre `backup-kit.ps1 -SyncOnly` y haz commit/push en la rama actual y en `PROYECTOS-WEBS`."*

*(Después, ya en tu PC principal, revisas la rama `wip/sesion` y la integras a `main`).*
