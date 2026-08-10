// Copia este archivo como config.js (está en .gitignore) si prefieres no
// escribir las credenciales a mano en el dashboard. Si no existe config.js,
// la app te las pide una vez y las guarda en localStorage del dispositivo.
//
// Nota: config.js NO se sube a GitHub, así que GitHub Pages no lo tendrá.
// En Pages vas a usar siempre el flujo de localStorage. Eso es intencional.

window.SUPABASE_CONFIG = {
  url: "https://TU-PROYECTO.supabase.co",
  key: "sb_publishable_..."
};
