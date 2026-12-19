--music related things below

--as a reminder, Balatro's original song's tempo is 150 (without the pitching down)
--when pitched down (how it's heard in-game) the tempo is then 107.546~
--and the chord starts at em9
--Track 1 is for... well, anything but the stuff below
--Track 2 is for arcana or buffoon packs, muffle only a little bit of everything
--Track 3 is for planet packs, absolutely muffle EVERYTHING and put a SHIT ton of reverb
--Track 4 is for shop, make some stuff high pitched, +1 octave for the lead guitar/synth or something
--Track 5 is for boss blind, so take out the lead instruments like synth and lead guitar, and buff the bass

-- Each song set is picked by config > music_choice > order
local variants = {
    { name = "trippy",    order = 2, pitch = 1 },
    { name = "bossanova", order = 3, pitch = 0.8 },
    { name = "wavy",      order = 4, pitch = 0.96 },
}

-- True if this song set is the one chosen in the config (safe if config is missing)
local function is_selected(order)
    local cfg = OMelodies and OMelodies.config
    return cfg and cfg.music_choice and cfg.music_choice.order == order
end

-- True if the object exists and hasn't been removed
local function available(obj)
    return obj and not obj.REMOVED
end

-- One entry per track number (1 to 5). The highest priority that matches wins.
local slots = {
    { -- 1: normal music
        priority = 100,
        condition = function()
            return not (G.booster_pack_sparkles
                or G.booster_pack_meteors
                or G.booster_pack
                or G.shop
                or (G.GAME and G.GAME.blind and G.GAME.blind.boss))
        end,
    },
    { -- 2: booster packs (Arcana, Buffoon, etc.), including packs from Tags
        priority = 120,
        condition = function()
            return available(G.booster_pack) and not available(G.booster_pack_meteors)
        end,
    },
    { -- 3: Celestial packs
        priority = 120,
        condition = function()
            return available(G.booster_pack_meteors)
        end,
    },
    { -- 4: shop
        priority = 100,
        condition = function()
            return available(G.shop)
        end,
    },
    { -- 5: boss blind
        priority = 100,
        condition = function()
            return G.GAME and G.GAME.blind and G.GAME.blind.boss
        end,
    },
}

for _, variant in ipairs(variants) do
    for i, slot in ipairs(slots) do
        local file = "omelodies_music_" .. variant.name .. i
        SMODS.Sound({
            key = file,
            path = file .. ".ogg",
            pitch = variant.pitch,
            select_music_track = function()
                if is_selected(variant.order) and slot.condition() then
                    return slot.priority
                end
            end,
        })
    end
end
