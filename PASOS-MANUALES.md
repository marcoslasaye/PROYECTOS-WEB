# Pasos Manuales (lo que NO hacen ni los scripts ni los agentes)

Esta guía resume **únicamente** lo que tienes que hacer tú paso a paso, porque ni `backup-kit.ps1` ni los agentes lo hacen por su cuenta.

---

## 0. Conectar la carpeta raíz `PROYECTOS-WEBS` a GitHub (SOLO UNA VEZ, hoy)

El repo local ya está inicializado con `.gitignore` seguro (ignora automáticamente las subcarpetas de proyectos). Solo te falta conectarlo a tu cuenta de GitHub:

1. Entra a **GitHub** → **New repository**.
2. Ponle nombre (ej. `PROYECTOS-WEBS`), déjalo **Privado** y **NO** marques `README`, `.gitignore` ni `license` (créalo vacío).
3. Copia la URL del repo (ej. `https://github.com/<tu-usuario>/PROYECTOS-WEBS.git`).
4. Abre PowerShell en `PROYECTOS-WEBS` (o pídele al agente que lo ejecute por ti) y corre:
   ```powershell
   git add .
   git commit -m "init: workspace scripts y guias portables"
   git remote add origin <URL-DEL-REPO>
   git push -u origin main
   ```

---

## 1. En una PC nueva desde cero (solo la primera vez)

1. **Instalar los programas base:**
   - Node.js (LTS) + Git
   - OpenCode
   - Antigravity
   - Engram (misma versión o más nueva)
2. **Iniciar sesión en tus cuentas (por seguridad no viajan):**
   - Login en GitHub (para poder clonar y hacer `push` / `pull`).
   - Login en Google / Antigravity.
3. **Traer el workspace (elige una de las dos formas):**
   - **Forma A (con el kit):** descarga `kit-AAAA-MM-DD` de Drive/USB y descomprime `PROYECTOS-WEBS.zip` en `C:\Users\<tu-usuario>\Documents\PROYECTOS-WEBS`.
   - **Forma B (desde GitHub):** clona la raíz `PROYECTOS-WEBS` en `Documents\PROYECTOS-WEBS` y luego clona adentro cada subproyecto desde su repo.
4. **Restaurar memoria y configs:** abre Antigravity/OpenCode y pídele al agente que ejecute `engram import`, copie `opencode-config` y `gemini` (incluido `antigravity\mcp`), y corra `npm install` en los proyectos.
5. **Re-autorizar MCPs con cuenta:** vuelve a loguearte en Google Analytics / Google Search Console si te lo pide Antigravity.

---

## 2. Al terminar de trabajar en una PC (antes de cambiar de equipo)

1. **Darle la orden al agente** (el agente no sabe solo que te vas a ir):
   > *"Guarda un resumen de sesión en Engram, haz git commit/push de este proyecto (y de la raíz `PROYECTOS-WEBS` si cambiamos scripts/guías) y ejecuta `backup-kit.ps1 -NoWorkspace`."*
   *(Si añadiste skills o MCPs nuevos, o si un proyecto nuevo aún no está en GitHub, pídele `backup-kit.ps1` completo).*
2. **Subir a Drive / USB:**
   - Sube el `engram-memory.json` recién generado (o el kit completo si cambiaste configs/skills/MCPs).

---

## 3. Al empezar a trabajar en la otra PC

1. **Descargar de Drive / USB** el último `engram-memory.json` (o el kit si hubo cambios de configs/MCPs).
2. **Darle la orden al agente** al abrir el proyecto:
   > *"Haz `git pull` en este proyecto y en la raíz `PROYECTOS-WEBS`, importa `engram-memory.json` desde `<ruta>`, revisa el último resumen de sesión en Engram para `<proyecto>` y continuemos desde ahí."*

---

## 4. Si creaste un proyecto nuevo (con `new-project.ps1`)

1. **Crear el repo remoto en GitHub** para ese proyecto nuevo y pedirle al agente que haga el primer `git push`.
2. **En la otra PC:** pedirle al agente que entre a `PROYECTOS-WEBS`, ejecute `git clone <url-del-repo>` + `npm install`, e importe `engram-memory.json`.
   *(Gracias al `.gitignore` de `PROYECTOS-WEBS`, la raíz ignora automáticamente el proyecto nuevo sin que tengas que tocar nada).*
3. **Archivos `.env`:** si el proyecto usa `.env`, cópialo manualmente la primera vez (o cuando agregues claves nuevas), porque por seguridad no se sube a GitHub.

---

## 5. Si trabajas desde una PC prestada / de otra persona

### Qué haces TÚ manualmente
1. **Usar tu propio usuario de Windows** (si te dejan crearlo) para no mezclar tus configs/credenciales con las del dueño.
2. **Logins temporales:** iniciar sesión en GitHub y Google/Antigravity solo mientras trabajas.
3. **Al terminar (seguridad):**
   - Subir tu `engram-memory.json` (o kit) a Drive/USB.
   - **Cerrar sesión** de GitHub, Google/Antigravity y navegador si la PC no es de confianza.
   - Si copiaste archivos `.env` con claves privadas, **borrarlos** (o borrar tu carpeta temporal) al irte si compartes usuario.

### Qué le pides al AGENTE IA
1. **Al empezar:**
   > *"Haz `git pull` en `PROYECTOS-WEBS` y en `<proyecto>`, importa `engram-memory.json` desde `<ruta>`, y si vamos a dejar cambios a medias crea una rama `wip/sesion` para no tocar `main`."*
2. **Al terminar:**
   > *"Guarda un resumen de sesión en Engram, haz commit/push a la rama actual y ejecuta `backup-kit.ps1 -NoWorkspace`."*

*(Después, ya en tu PC principal, revisas la rama `wip/sesion` y la integras a `main`).*
