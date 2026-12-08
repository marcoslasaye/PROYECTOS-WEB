# Cómo iniciar un proyecto nuevo (memoria unificada + SDD)

Guía para arrancar cualquier proyecto dentro de `PROYECTOS-WEBS` de forma que **OpenCode y Antigravity escriban y lean en el mismo bucket de Engram** (`PROYECTOS-WEBS`), sin repetir el problema de memorias partidas, y con SDD listo desde el día uno.

---

## Regla de oro

> Cada carpeta de proyecto dentro de `PROYECTOS-WEBS` debe tener `.engram/config.json` con:
> ```json
> { "project_name": "PROYECTOS-WEBS" }
> ```
> Ese archivo **gana** sobre el `git remote` y sobre el `cwd`. Si falta o dice otro nombre, la memoria se parte entre buckets (fue la causa del caso Kuka).

---

## Quick path

1. **Crear e inicializar el proyecto con el script** (desde `PROYECTOS-WEBS`):
   ```powershell
   .\new-project.ps1 mi-proyecto
   ```
   *(Esto crea la carpeta dentro de `PROYECTOS-WEBS`, copia `.engram/config.json` e inicializa `git init`.)*

2. **Inicializar el framework** dentro de la carpeta (`npm create ...`, `npx ...`, etc.).

3. **Verificar que ninguna herramienta haya pisado `.engram/config.json`**; si creó uno propio con otro nombre, corregirlo copiando el del root:
   ```powershell
   Copy-Item "C:\Users\Marcos Lopez Sapitri\Documents\PROYECTOS-WEBS\.engram\config.json" "$proj\.engram\config.json" -Force
   ```

4. **Versionar `.engram/config.json` en Git** (en tus repos personales no contiene secretos y garantiza que al clonar en otro PC ya venga configurado; si colaboras con terceros, añádelo a `.gitignore`).

5. **Abrir en OpenCode o Antigravity** (workspace = la carpeta o el root; da igual).

6. **Primera sesión:** el orquestador pide el **SDD Session Preflight** y luego se corre **`sdd-init`** (guarda `sdd-init/<proyecto>` en el bucket).

7. **Trabajar normal:** las fases SDD guardan bajo `sdd/<proyecto>/...`.

8. **Cerrar sesión** con `mem_session_summary` para que la próxima (en cualquier herramienta) retome con contexto.

---

## Por qué cada paso

| Paso | Motivo |
|------|--------|
| Carpeta dentro de `PROYECTOS-WEBS` | Todo vive en un único bucket de memoria |
| `.engram/config.json` = `PROYECTOS-WEBS` | Es lo que leen ambas herramientas **antes** del git remote; sin esto cada una inventa bucket |
| `sdd-init` la primera vez | Ficha del proyecto (stack, `strict_tdd`, `test_command`) que exige el Init Guard |
| Topic key `sdd/<proyecto>/...` | Hace de "subcarpeta" por proyecto dentro del bucket único |
| `mem_session_summary` al cerrar | Evita que la próxima sesión arranque sin contexto |

---

## Anti-patrones (evitar)

- `.engram/config.json` con un nombre propio (`kuka-coffee`, `desdebali.com`, etc.).
- Confiar en la **auto-detección por git remote**.
- Crear el proyecto **fuera** de `PROYECTOS-WEBS`.
- No correr `sdd-init` (el Init Guard lo pedirá igual, pero mejor hacerlo de forma consciente).
- Reiniciar la herramienta **antes** de tener el config correcto.

---

## Continuidad entre Antigravity y OpenCode

- El mismo `.engram/config.json` en **todas** las carpetas → mismo bucket.
- Después de crear o cambiar un config, **reiniciar la herramienta** (los procesos MCP leen el config al arrancar).
- Verificación cruzada: guardar una nota en una herramienta y buscarla desde la otra:
  ```powershell
  engram search "<texto>" --project proyectos-webs
  ```
  Si aparece, la unificación está OK.
- Cerrar con `mem_session_summary` en la herramienta donde se esté trabajando; la otra lo lee igual.

---

## Cómo retomar un proyecto en un chat nuevo

Como todo vive en **un único bucket** (`PROYECTOS-WEBS`), la "carpeta" de cada proyecto es su **topic key** (`sdd/<proyecto>/...`). Por eso, al abrir un chat nuevo, lo importante es **decir cuál es el sub-proyecto** para que el agente filtre la memoria correcta.

### Quick path (Antigravity u OpenCode, da igual)

1. **Abrir la carpeta del proyecto** (ej. `kuka-project`) o el root `PROYECTOS-WEBS`. Las dos resuelven a `PROYECTOS-WEBS` (ya tienen el config).
2. **Pegar este prompt de arranque** (adaptando nombre/carpeta):

   ```
   Estoy retomando el proyecto **Kuka Coffee** (carpeta `kuka-project`).
   La memoria está unificada en el proyecto Engram `proyectos-webs`.

   Antes de responder:
   1. Cargá contexto: mem_search(project: "proyectos-webs", query: "kuka") y mem_context(project: "proyectos-webs").
   2. Leé los topic keys `sdd-init/kuka` y `sdd/kuka/*` con mem_get_observation.
   3. Decime: qué hicimos la última vez, qué quedó pendiente y qué conviene hacer ahora.
   ```

3. **Seguir el chat normal.** El agente ya tiene el contexto de Kuka (no de portfolio/ngobril).

### Por qué ese prompt (y no solo "seguí con Kuka")

Antes, cada proyecto tenía su propio bucket → `mem_context` devolvía solo ese proyecto. **Ahora hay UN bucket** con todo adentro, así que un `mem_context` genérico puede mezclar Kuka con portfolio. Por eso se le pide **filtrar por el nombre del proyecto** y leer sus `sdd/<proyecto>/*`. Con eso, la "carpeta" se respeta.

### Referencia por proyecto

| Proyecto | Carpeta | Buscar (query) | Topic keys |
|----------|---------|----------------|------------|
| **Kuka** | `kuka-project` | `kuka` | `sdd-init/kuka`, `sdd/kuka/*` |
| **DesdeBali** | `DesdeBali.com` | `desdebali` | `sdd-init/desdebali`, `sdd/desdebali/*` |
| **portfolio** | `MyPortfolio` | `portfolio` | `sdd-init/portfolio`, `sdd/portfolio/*` |
| **ngobrolyuk** | `scrapper web ngobrol yuk` | `ngobrol` | `sdd-init/ngobrol-yuk-scraper`, `sdd/ngobrol-yuk-scraper/*` |

### Si estás a mitad de un cambio SDD

Agregar al prompt: *"Si hay un cambio SDD abierto, revisá `sdd/<proyecto>/<cambio>/*` y continuá desde la próxima fase."*

### Tip de verificación

Cuando el agente guarde algo nuevo, fijate que diga `project: proyectos-webs`. Si dijera otro nombre, no está resolviendo bien (revisar el `.engram/config.json`).

---

## Checklist antes de dar el proyecto por iniciado

- [ ] Carpeta dentro de `PROYECTOS-WEBS`
- [ ] `.engram/config.json` = `PROYECTOS-WEBS`
- [ ] Herramienta reiniciada después del config
- [ ] `sdd-init/<proyecto>` guardado (verificar con `engram search sdd-init --project proyectos-webs`)
- [ ] Prueba cruzada de guardar/buscar entre herramientas OK

---

## Comandos útiles

```powershell
# Ver estadísticas del bucket unificado
engram stats --project proyectos-webs

# Ver todos los sdd-init presentes
engram search sdd-init --project proyectos-webs --limit 20

# Buscar en TODO el historial (incluye buckets viejos aún no migrados)
engram search "<texto>" --all

# Generar el kit de respaldo/migración para otro PC
.\backup-kit.ps1
```
