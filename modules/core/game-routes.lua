-- SACRED route registry (metadata only; no remote code execution)
local SACRED_ROUTE_DEFINITIONS = {
    games = {
        [10775182046] = { name = "Adonis TAS", file = "AdonisHub_TAS.lua" },
    },
    places = {
        [120219252362013] = { name = "Adonis TFFA", file = "Adonis-TFFA.lua" },
        [129081220403721] = { name = "Adonis TAS", file = "AdonisHub_TAS.lua" },
        [128749725449995] = { name = "Adonis SAFA", file = "Adonis-SAFA.lua" },
        [79546208627805] = { name = "Adonis 99N", file = "Adonis-99N.lua" },
        [126509999114328] = { name = "Adonis 99N", file = "Adonis-99N.lua" },
        [134649509355224] = { name = "Adonis SFA", file = "Adonis-SFA.lua" },
        [128516664027669] = { name = "Adonis TEIS", file = "Adonis-TEIS.lua" },
        [127888232241302] = { name = "Adonis APL", file = "Adonis-APL.lua" },
    },
}

local detectedGameRoute = SACRED_ROUTE_DEFINITIONS.games[game.GameId]
local detectedPlaceRoute = SACRED_ROUTE_DEFINITIONS.places[game.PlaceId]
local SACRED_DETECTED_ROUTE = nil
if detectedGameRoute then
    SACRED_DETECTED_ROUTE = { source = "GAME", gameId = game.GameId, name = detectedGameRoute.name, file = detectedGameRoute.file }
elseif detectedPlaceRoute then
    SACRED_DETECTED_ROUTE = { source = "PLACE", placeId = game.PlaceId, name = detectedPlaceRoute.name, file = detectedPlaceRoute.file }
end
