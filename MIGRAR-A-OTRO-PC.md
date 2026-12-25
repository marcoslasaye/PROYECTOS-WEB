# Migrar PROYECTOS-WEBS a otra PC

Guía para llevar **la memoria de Engram (el bucket raíz `proyectos-webs` + el bucket independiente de cada subproyecto) + los proyectos + la config de los tools** de esta PC a una nueva, de forma limpia. La memoria viaja por **export/import portable** (no se copia la base SQLite ni se pelean locks).

---

## Qué viaja y qué se reinstala

| Qué | Cómo viaja | Peso aprox. |
|-----|-----------|-------------|
| **Memoria (Engram)** | `engram export` → JSON → `engram import` en la nueva | ~0.4 MB |
| **Proyectos + workspace** | Zip de `PROYECTOS-WEBS` **sin** `node_modules` | ~113 MB |
| **Config OpenCode** | Copia `~\.config\opencode` sin `node_modules` | chico |
| **Config Antigravity** | Solo `~\.gemini\skills` + `GEMINI.md` + `config` | ~0.2 MB |
| **Binarios** (Node, git, OpenCode, Antigravity, Engram) | **Reinstalar** (no copiar) | — |

> **NO copiar:** `~\.gemini\oauth_creds.json`, `keys\`, `google_accounts.json`, `installation_id` (cuenta/máquina), ni caches/logs. Tampoco `~\.engram\engram.db` crudo.

---

## Decisión de alcance (elegir una)

- **Completo (recomendado):** por defecto `backup-kit.ps1` exporta **todos los buckets** (`--all`): el bucket raíz `proyectos-webs` y el bucket independiente de cada subproyecto.
- **Solo raíz:** si únicamente quieres exportar el bucket raíz `proyectos-webs`, usa `-RootOnly`.

---

## Paso a paso — en la PC actual (armar el kit)

Desde `C:\Users\Marcos Lopez Sapitri\Documents\PROYECTOS-WEBS`:

```powershell
# Setup limpio (solo bucket unificado):
powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1

# O copia idéntica de TODO el historial:
powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1 -IncludeLegacy
```

El script genera en el **Escritorio** la carpeta `PROYECTOS-WEBS-MIGRACION\kit-AAAA-MM-DD\` con:

- `engram-memory.json` — la memoria
- `PROYECTOS-WEBS.zip` — los proyectos (sin `node_modules`)
- `opencode-config\` — config de OpenCode
- `gemini\` — `GEMINI.md` + `skills` + `config`

**Copiá esa carpeta a la PC nueva** (USB, nube, lo que sea).

---

## Paso a paso — en la PC nueva (restaurar)

### 1. Instalar binarios
- Node.js (LTS) + git
- OpenCode
- Antigravity
- Engram (misma versión o más nueva)

### 2. Restaurar la memoria
```powershell
engram import "<ruta>\kit-AAAA-MM-DD\engram-memory.json"
engram stats --all
```
Debe mostrar el/los proyecto(s) importados y las observaciones.

### 3. Restaurar el workspace
Descomprimir `PROYECTOS-WEBS.zip` en:
```
C:\Users\<usuario>\Documents\PROYECTOS-WEBS
```
Luego, en cada proyecto, reinstalar dependencias:
```powershell
cd C:\Users\<usuario>\Documents\PROYECTOS-WEBS\<proyecto>
npm install   # solo en los que tienen package.json
```

> Los `.engram/config.json` (cada subproyecto con su propio bucket independiente) y `.engram/engram-memory.json` viajan **dentro** de cada repo/zip, así que el mapa de buckets se restaura solo.

### 4. Restaurar las configs de tools
```powershell
# OpenCode
Copy-Item "<ruta>\kit-AAAA-MM-DD\opencode-config\*" "$env:USERPROFILE\.config\opencode\" -Recurse -Force

# Antigravity / Gemini (solo lo esencial)
New-Item -ItemType Directory -Force "$env:USERPROFILE\.gemini\antigravity" | Out-Null
Copy-Item "<ruta>\kit-AAAA-MM-DD\gemini\GEMINI.md" "$env:USERPROFILE\.gemini\" -Force
Copy-Item "<ruta>\kit-AAAA-MM-DD\gemini\skills"   "$env:USERPROFILE\.gemini\skills" -Recurse -Force
Copy-Item "<ruta>\kit-AAAA-MM-DD\gemini\config"   "$env:USERPROFILE\.gemini\config" -Recurse -Force
if (Test-Path "<ruta>\kit-AAAA-MM-DD\gemini\antigravity\mcp") {
  Copy-Item "<ruta>\kit-AAAA-MM-DD\gemini\antigravity\mcp" "$env:USERPROFILE\.gemini\antigravity\mcp" -Recurse -Force
}
```

### 5. Re-login
Iniciar sesión en Antigravity / Google (las credenciales no viajan, por seguridad).

### 6. Verificación final
```powershell
# La memoria está
engram stats --all

# Los buckets independientes están
engram projects list

# La config por subproyecto está
Get-ChildItem C:\Users\<usuario>\Documents\PROYECTOS-WEBS -Recurse -Filter config.json |
  Where-Object { $_.Directory.Name -eq '.engram' } |
  ForEach-Object { "$($_.Directory.Parent.Name) => $(Get-Content $_.FullName -Raw)" }
```

Cada carpeta debe apuntar a su bucket independiente (`PROYECTOS-WEBS`, `desdebali`, `fb-kintamani-bot`, `kuka-project`, `myportfolio`, `ngobrolyuk-schedule-alerter`).

---

## Checklist final

- [ ] Binarios instalados (Node, git, OpenCode, Antigravity, Engram)
- [ ] `engram import` hecho y `engram stats --all` correcto
- [ ] Workspace descomprimido en `Documents\PROYECTOS-WEBS`
- [ ] `npm install` en cada proyecto con `package.json`
- [ ] Configs `opencode` y `gemini` restauradas
- [ ] Re-login Google/Antigravity
- [ ] `.engram/config.json` apunta al bucket independiente correspondiente en cada carpeta
- [ ] Todos los buckets visibles en `engram projects list`

---

## Nota sobre el "alcance" y el historial viejo

Si elegiste **Limpio**, los buckets viejos (`portfolio`, `ngobril`, `desdebali.com`) **no** viajan. Siguen en esta PC dentro de `~\.engram\engram.db` y se consultan con:

```powershell
engram search "<texto>" --all
```

Si más adelante los querés también en la PC nueva, corré en esta PC:
```powershell
powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1 -IncludeLegacy
```
y volvé a importar el `engram-memory.json` resultante (el import agrega, no pisa).

---

## Sincronización diaria entre 2 o más PCs (continuar en el último checkpoint)

Una vez que tus PCs tienen la instalación inicial hecha, **no hace falta usar Drive/USB ni mover `PROYECTOS-WEBS.zip` cada vez**: la memoria viaja dentro de `.engram\engram-memory.json` en tu repo privado `PROYECTOS-WEB`.

### Al terminar en la PC actual
1. **Guarda el checkpoint en Engram:** pídele al agente que guarde un resumen de sesión (`mem_session_summary`) con lo hecho, archivos clave y el siguiente paso.
2. **Exporta la memoria al repo:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1 -SyncOnly
   ```
3. **Sube código y memoria a GitHub:** haz `git add .` → `git commit -m "wip: checkpoint"` → `git push` tanto en el proyecto que tocaste como en la raíz `PROYECTOS-WEBS`.
   *(Solo si añadiste skills o MCPs globales nuevos en `gemini\` u `opencode-config\`, corre `backup-kit.ps1 -NoWorkspace` y pasa esas carpetas por Drive/USB).*

### Al retomar en otra PC (PC B, PC C, etc.)
1. **Baja los cambios** (`git pull`) tanto en `PROYECTOS-WEBS` como en el proyecto.
2. **Importa la memoria nueva** (solo agrega lo nuevo, no borra lo existente):
   ```powershell
   engram import ".engram\engram-memory.json"
   ```
3. **Retoma en el mismo punto:** abre el proyecto y dile al agente:
   > *"Revisa el contexto y el último resumen de sesión en Engram para `<nombre-del-proyecto>` y continuemos desde ahí."*

### Si agregas una PC nueva más adelante
Haz primero los **Pasos 1 a 6** de esta guía con el último kit completo, y a partir de ahí usa este mismo flujo diario.

> **Nota:** Para ver exactamente qué pasos te toca hacer a ti manualmente (incluida la conexión de la carpeta raíz `PROYECTOS-WEBS` a GitHub), revisa `PASOS-MANUALES.md`.
