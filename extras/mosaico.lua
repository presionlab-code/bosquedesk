-- Bosquedesk: todas las ventanas en mosaico, sin barra de título y sin otros modos.
-- Se carga después de lo de Omarchy, así que manda sobre sus reglas.

-- Toda ventana entra en el mosaico, también las que Omarchy abre flotando
-- (LocalSend, calculadora, diálogos de abrir y guardar…).
hl.window_rule({ match = { class = ".*" }, tile = true })

-- Lo que solo sirve encima de lo demás se queda encima: el video flotante, la
-- cámara al grabar la pantalla y la vista previa de Archivos.
for _, match in ipairs({
  { tag = "pip" },
  { tag = "chromium-based-browser", title = "^Meet - .+" },
  { class = "^WebcamOverlay-(small|medium|large)$" },
  { class = "^folio-preview$" },
  { class = "^Hermes$", title = "^Hermes HUD$" },
  { class = "^$", title = "^$", xwayland = true },
}) do
  hl.window_rule({ match = match, float = true })
end

-- Sin la barra de cerrar, agrandar y minimizar.
if hl.plugin and hl.plugin.hyprbars then
  hl.config({ plugin = { hyprbars = { enabled = false } } })
  hl.window_rule({ match = { class = ".*" }, ["hyprbars:no_bar"] = true })
end

-- Sin atajos que cambien el modo del espacio de trabajo ni que minimicen: sin
-- dock, una ventana minimizada no tendría por dónde volver.
for _, keys in ipairs({ "SUPER + L", "SUPER + ALT + L", "XF86Display", "SUPER + M" }) do
  hl.unbind(keys)
end
