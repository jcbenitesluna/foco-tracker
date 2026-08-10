# Fase 2 — OpenClaw

## Qué es

Agente de IA open source, self-hosted. Corres un proceso *Gateway* en tu servidor y te conectas a él desde Telegram, Discord, Slack o WhatsApp. Trae tu propia API key (Claude, GPT, o modelos locales). Mantiene memoria, ejecuta tareas y usa herramientas externas.

Nació en noviembre 2025 como Clawdbot (Peter Steinberger), se renombró a OpenClaw en enero 2026 y pasó los 250 mil stars de GitHub en ~60 días.

## Por qué encaja acá

El Atajo de iOS ya te deja el registro en 20 segundos. OpenClaw ataca lo que el Atajo no puede: **eliminar la interfaz por completo y darle criterio al análisis.**

| Agente | Qué hace | Reemplaza a |
|---|---|---|
| **Captura** | Le escribes `corrí 6k en 34, 2 bloques de foco, 90 min de IG` y lo estructura e inserta en Supabase | El Atajo, cuando estás apurado |
| **Análisis semanal** | Domingo 8 PM: consulta `weekly_summary`, compara con semanas previas y te manda el diagnóstico por Telegram | Tu ritual dominical manual |
| **Nudge** | Si a las 7:00 de un día de corrida no hay fila en `runs`, te escribe | Tu fuerza de voluntad a las 5:30 |
| **Bandeja de captura** | Le mandas una idea suelta a cualquier hora y la clasifica en un backlog que **sí** se revisa el viernes | El Notion que nunca abres |

El cuarto es el más valioso para ti. Tu problema declarado no es correr — es que no sabes qué estás postergando.

---

## Montaje

**Servidor.** VPS de 2 GB RAM, ~5–6 USD/mes (Hetzner, Contabo, DigitalOcean). Ubuntu 22.04 o 24.04. No lo corras en tu laptop: se cae cada vez que la cierras, y un agente de nudges que no está despierto a las 5:30 no sirve de nada.

**Pasos:**

1. VPS con Ubuntu, usuario no-root, `ufw` con solo SSH abierto, login por llave (password auth apagado).
2. Instala el Gateway de OpenClaw siguiendo `docs.openclaw.ai/start/openclaw`.
3. Conéctalo a **Telegram**, no a WhatsApp. Los puentes de WhatsApp son no oficiales y ponen tu número en riesgo de baneo — y tu WhatsApp son 12h/semana de vida personal y laboral.
4. API key de Anthropic. Con este volumen de uso el gasto es de centavos al mes.
5. Dale las credenciales de Supabase (URL + `service_role` key en variables de entorno, **nunca** en el prompt del agente).
6. Define las tareas cron de los agentes de análisis y nudge.

**Costo total:** ~6 USD/mes de VPS + consumo mínimo de API.

---

## Advertencias

Trabajas en un banco. Léelo dos veces:

- **Nada de Credicorp acá.** No conectes tu correo corporativo, Teams, ni ningún repositorio de trabajo. Casi con seguridad viola la política de tu empresa y el riesgo no compensa.
- **Un agente con acceso a shell es una superficie de ataque real.** Puede leer archivos y ejecutar comandos. Córrelo en un VPS aislado que no tenga nada más, no en la máquina donde guardas cosas importantes.
- **Cuidado con la inyección de prompts.** Si el agente lee contenido externo (correos, webs), ese contenido puede contener instrucciones. Restringe herramientas al mínimo: Supabase y Telegram, nada más.
- Usa la `service_role` key solo del lado del servidor. Si esa se filtra, se salta todo el RLS.

---

## Alternativa honesta: n8n

Ya tienes un proyecto `N8n-DB` en Supabase. Para dos de los cuatro agentes —análisis semanal y nudge— **n8n es más simple y suficiente**: cron → query a `weekly_summary` → nodo de LLM → Telegram. Sin VPS con agente, sin superficie de ataque, sin memoria que mantener.

OpenClaw se justifica solo por la captura conversacional y la bandeja de ideas. Si lo que quieres es el reporte de los domingos, no montes un agente autónomo para eso: es sobreingeniería, y la sobreingeniería es la forma más elegante de procrastinar.

---

## Secuencia

**No montes nada de esto todavía.**

1. **Semanas 1–3:** solo el Atajo y el dashboard. Prueba que el hábito de registro sobrevive. Es el único riesgo real del proyecto — Peso-Tracker ya demostró cuál es tu punto de falla, y no fue técnico.
2. **Semana 4:** si tienes 21 días registrados, montas el VPS.
3. **Semana 5+:** agentes, empezando por la bandeja de captura.

Si en la semana 3 el registro se cayó, el problema no se arregla con un agente. Se arregla bajando el número de campos.

---

**Fuentes:**
[Personal assistant setup · OpenClaw Docs](https://docs.openclaw.ai/start/openclaw) · [What is OpenClaw: Self-Hosted AI Agent Guide (Contabo)](https://contabo.com/blog/what-is-openclaw-self-hosted-ai-agent-guide/) · [How to Self-Host OpenClaw (xTom)](https://xtom.com/blog/how-to-self-host-openclaw/) · [How to self-host your OpenClaw environment on a VPS (TechRadar)](https://techradar.com/pro/how-to-self-host-your-openclaw-environment-on-a-vps-server)
