# Barra de Bosquedesk: hora, clima y ciudades en un solo botón; el menú sin ícono pero cargado
([.bar.layout[]?[]? | select(.id == "omarchy.elsewhen") | .cities] | first) as $c
| ((if $reloj then ["omarchy.elsewhen", "omarchy.weather"] else [] end) + (if $menu then [$u + ".menu"] else [] end)) as $fuera
| if .bar.layout then .bar.layout |= map_values(if type == "array" then map(select(.id as $i | $fuera | index($i) | not)
  | if $reloj and .id == ($u + ".clock") and $c and (.cities | not) then . + {cities: $c} else . end) else . end) else . end
| if $menu then .plugins = ((.plugins // []) | map(select(.id != ($u + ".menu"))) + [{id: ($u + ".menu")}]) else . end
