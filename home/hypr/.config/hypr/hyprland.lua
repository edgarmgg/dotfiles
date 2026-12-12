-- Hyprland (Lua). Configuración modular: cada fichero de modulos/ se ocupa de una cosa.
-- Wiki: https://wiki.hypr.land/configuring/
--   shell.lua       comandos del shell de escritorio (Caelestia)
--   entorno.lua     monitores, variables de entorno y programas de arranque
--   apariencia.lua  huecos, esquinas, blur, animaciones, gestos, teclado y colores
--   escritorios.lua 10 escritorios fijos, pasar de escritorio y rellenar huecos al moverte
--   atajos.lua      todos los atajos
--   reglas.lua      reglas de ventana
require("modulos.entorno")
require("modulos.apariencia")
require("modulos.atajos")
require("modulos.reglas")
