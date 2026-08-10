# Foco Tracker

Tracker personal de hábitos. Postgres (Supabase) + Atajos de iOS para escribir + dashboard estático para leer.

**Principio de diseño:** el input NO es una app. Es un Atajo de iOS de 20 segundos. La web solo sirve para *leer* el análisis semanal. Toda app que exige abrirse para registrar algo muere en tres semanas.

---

## Qué mide

| Métrica | Cómo entra | Frecuencia |
|---|---|---|
| Corridas (km, ritmo) | Automatización de Salud al terminar entrenamiento | Automático |
| Sueño (horas) | Apple Health | Automático (opcional) |
| Minutos IG + YouTube | Manual, del Tiempo en Pantalla | Diario |
| Bloques de foco (>60 min) | Manual, 1 tap | Diario |

Dos metas binarias, evaluadas cada semana:

- `meta_corridas` → 3 o más corridas
- `meta_pantalla` → menos de 6 h semanales en Instagram + YouTube

---

## Estructura

```
index.html            Dashboard (Chart.js por CDN, sin build, sin dependencias)
manifest.webmanifest  Para instalarlo en el home screen
schema.sql            Esquema completo, por si hay que recrear la DB
config.example.js     Plantilla de credenciales (config.js está en .gitignore)
OPENCLAW.md           Fase 2: agentes para captura por chat y análisis automático
```

Base de datos: dos tablas (`daily_log`, `runs`) y una vista (`weekly_summary`). La vista es lo único que consume el dashboard.

`daily_log` usa la fecha como llave primaria: correr el Atajo dos veces el mismo día actualiza, no duplica.

---

## Puesta en marcha

### 1. Base de datos

Ya está creada y el esquema aplicado. Si necesitas recrearla: Supabase → SQL Editor → pega `schema.sql`.

Credenciales: Supabase → Project Settings → API. Necesitas el **Project URL** y la **publishable key** (`sb_publishable_…`).

### 2. Publicar el dashboard

```bash
cd foco-tracker
git init
git add .
git commit -m "Foco Tracker: esquema, dashboard y guias"
git branch -M main
git remote add origin git@github.com:TU-USUARIO/foco-tracker.git
git push -u origin main
```

En GitHub: **Settings → Pages → Source: `main` / root**. En ~1 minuto queda en
`https://TU-USUARIO.github.io/foco-tracker/`.

Ábrelo en Safari, pega URL y key una sola vez (se guardan en el dispositivo, nunca en el repo).
Luego **Compartir → Añadir a pantalla de inicio**.

### 3. Atajo de check-in diario

Atajos → nuevo atajo, nómbralo **Check-in**:

| # | Acción | Configuración |
|---|---|---|
| 1 | Elegir del menú | Título: `Bloques de foco`. Opciones: `0`, `1`, `2`, `3+` |
| 2 | *(en cada rama)* Fijar variable | `Foco` = 0 / 1 / 2 / 3 |
| 3 | Pedir entrada | Número. Pregunta: `Minutos IG + YouTube` |
| 4 | Fijar variable | `Pantalla` = Entrada proporcionada |
| 5 | Formatear fecha | Fecha actual → Personalizado: `yyyy-MM-dd` → variable `Hoy` |
| 6 | Obtener contenido de URL | ver abajo |
| 7 | Mostrar notificación | `Registrado ✓` |

Configuración del paso 6:

```
URL     https://TU-PROYECTO.supabase.co/rest/v1/daily_log
Método  POST

Encabezados
  apikey         sb_publishable_...
  Authorization  Bearer sb_publishable_...
  Content-Type   application/json
  Prefer         resolution=merge-duplicates

Cuerpo: JSON
  log_date        (variable Hoy)
  focus_blocks    (variable Foco)
  phone_minutes   (variable Pantalla)
```

`resolution=merge-duplicates` es lo que hace el upsert. Sin ese header, el segundo intento del día falla.

**Automatización:** Atajos → Automatización → Hora del día → **21:30**, todos los días → ejecutar *Check-in*. Deja **"Preguntar antes de ejecutar" activado**: la notificación es el recordatorio.

> El paso de teclear los minutos de Instagram es a propósito. Abrir Tiempo en Pantalla y ver el número cada noche no es recolección de datos, es la intervención. Automatizarlo le quitaría el efecto (y además Screen Time no tiene API).

### 4. Automatización de corridas

Atajos → Automatización → **Entrenamiento** → *Al terminar* → Tipo: `Correr al aire libre` → **Ejecutar inmediatamente**.

| # | Acción | Configuración |
|---|---|---|
| 1 | Buscar muestras de salud | Tipo: `Distancia a pie + corriendo`. Filtro: fecha de inicio en las últimas `2` horas |
| 2 | Calcular estadísticas | Suma → variable `Km` |
| 3 | Obtener contenido de URL | POST a `/rest/v1/runs`, mismos encabezados (sin `Prefer`) |

Cuerpo JSON: `run_date` (fecha `yyyy-MM-dd`), `distance_km` (variable `Km`), `started_at` (fecha actual ISO 8601), `source` = `auto`.

> Esta parte necesita ~5 minutos de prueba en tu equipo: el acceso a Salud desde Atajos cambia entre versiones de iOS. El filtro de "últimas 2 horas" aísla la corrida de las caminatas del resto del día — funciona porque corres a las 6 AM y no haces nada más a esa hora. Si no logras que jale, el dashboard tiene un botón de registro manual que toma 5 segundos. **No dejes que un problema técnico rompa la cadena del hábito.**

---

## Seguridad

La `publishable key` tiene RLS con acceso abierto a estas dos tablas. Es deliberado: sin login, el Atajo escribe en un tap.

Implicación real: quien tenga la key puede leer y escribir tus corridas y minutos de pantalla. No hay nada sensible ahí. Pero:

- **La key nunca se commitea.** `config.js` está en `.gitignore`; en GitHub Pages se usa localStorage.
- Nada de datos de Credicorp, clientes ni nada laboral en este proyecto. Es un tracker personal y punto.
- Si algún día quieres cerrarlo: Supabase Auth con un solo usuario y cambiar las políticas de `using (true)` a `using (auth.uid() = user_id)`.

---

## Ritual semanal

Domingo, 10 minutos. Abre el dashboard y responde tres cosas:

1. ¿3/3 corridas? Sí o no. Sin explicaciones.
2. ¿Menos de 6h de pantalla? Sí o no.
3. ¿Qué cambió respecto a la semana pasada, y por qué?

Los datos no sirven para sentirse productivo. Sirven para que la pregunta 3 tenga una respuesta que no sea una sensación.
