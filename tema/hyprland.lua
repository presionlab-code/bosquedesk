-- Bosquedesk: esquinas redondas, sombra suave y borde fino que va del naranja al crema.
local active_border_color = {
  colors = {
    "rgba(ff6a45ee)", "rgba(c8304aaa)", "rgba(ffefdf1f)", "rgba(ffefdf1f)",
    "rgba(ffefdf1f)", "rgba(ffefdf1f)", "rgba(ffefdf1f)", "rgba(ffefdf1f)",
  },
  angle = 45,
}
local inactive_border_color = "rgba(ffefdf14)"

hl.config({
  general = {
    border_size = 1,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },

  decoration = {
    rounding = 12,
    rounding_power = 2,
    shadow = {
      enabled = true,
      range = 24,
      render_power = 3,
      color = "rgba(00000073)",
      color_inactive = "rgba(00000040)",
    },
  },
})
