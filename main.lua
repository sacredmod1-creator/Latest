-- SACRED modular entry point
-- All modules are concatenated before one compilation to preserve shared locals.
local BASE = "https://raw.githubusercontent.com/sacredmod1-creator/Latest/refs/heads/main/"
local MODULES = {
    "modules/core/bootstrap.lua",
    "modules/core/game-routes.lua",
    "modules/core/selector.lua",
    "modules/core/config.lua",
    "modules/ui/sacred-ui.lua",
    "modules/features/arsenal-universal.lua",
    "modules/games/throw-egg.lua",
    "modules/games/arsenal-universal-ui.lua",
    "modules/core/shutdown.lua",
}

local chunks = {}
for index, path in ipairs(MODULES) do
    local ok, source = pcall(function()
        return game:HttpGet(BASE .. path)
    end)
    if not ok or type(source) ~= "string" or #source == 0 then
        error("[SACRED] Failed to fetch module " .. path .. ": " .. tostring(source), 0)
    end
    chunks[index] = source
end

local source = table.concat(chunks, "\n")
local compile = loadstring or load
if type(compile) ~= "function" then
    error("[SACRED] This environment does not provide a Lua compiler.", 0)
end
local chunk, compileError = compile(source, "@SACRED/main.lua")
if not chunk then
    error("[SACRED] Module compilation failed: " .. tostring(compileError), 0)
end
return chunk()
