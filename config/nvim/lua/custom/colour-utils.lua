-- Accept either a Neovim highlight integer or a #rrggbb string.
local M = {}

local function as_hex(color)
	return type(color) == "number" and string.format("#%06x", color) or color
end

function M.darken(hex, amount)
	hex = as_hex(hex)
	local r = tonumber(hex:sub(2, 3), 16)
	local g = tonumber(hex:sub(4, 5), 16)
	local b = tonumber(hex:sub(6, 7), 16)
	r = math.floor(r * (1 - amount))
	g = math.floor(g * (1 - amount))
	b = math.floor(b * (1 - amount))
	return string.format("#%02x%02x%02x", r, g, b)
end

function M.lighten(hex, amount)
	hex = as_hex(hex)
	local r = tonumber(hex:sub(2, 3), 16)
	local g = tonumber(hex:sub(4, 5), 16)
	local b = tonumber(hex:sub(6, 7), 16)
	r = math.floor(r + (255 - r) * amount)
	g = math.floor(g + (255 - g) * amount)
	b = math.floor(b + (255 - b) * amount)
	return string.format("#%02x%02x%02x", r, g, b)
end

return M
