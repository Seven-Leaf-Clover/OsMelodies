--Originally based on the Balatro Colour Selector mod by EmperorGesar

--changing background colors based on selected music
--1st color is the outer parts of the vortex
--2nd color is the inner parts of the vortex

--how fast the colors fade when the song choice changes
--higher = faster (2 is slow, 4 is about a second, 8 is quick)
local FADE_SPEED = 4

--colors are stored as RGB tables (HEX converted to 0-1 values)
function G.FUNCS.define_custom_colors()
    G.C.TRIPPY_1 = {16/255, 153/255, 123/255, 1}  --HEX("10997B")
    G.C.BOSSA_1  = {67/255, 105/255, 153/255, 1}  --HEX("436999")
    G.C.WAVY_1   = {75/255, 75/255, 135/255, 1}   --HEX("4B4B87")

    G.C.TRIPPY_2 = {226/255, 94/255, 77/255, 1}   --HEX("E25E4D")
    G.C.BOSSA_2  = {204/255, 83/255, 143/255, 1}  --HEX("CC538F")
    G.C.WAVY_2   = {79/255, 108/255, 158/255, 1}  --HEX("4F6C9E")
end

G.FUNCS.define_custom_colors()

--first color for each song set (the default is vanilla's red)
local function get_bg_color1(order)
    local color_map = {
        [2] = G.C.TRIPPY_1,
        [3] = G.C.BOSSA_1,
        [4] = G.C.WAVY_1,
    }
    return color_map[order] or G.C.RED
end

--second color for each song set (the default is vanilla's blue)
local function get_bg_color2(order)
    local color_map = {
        [2] = G.C.TRIPPY_2,
        [3] = G.C.BOSSA_2,
        [4] = G.C.WAVY_2,
    }
    return color_map[order] or G.C.BLUE
end

--our own copies of the colors that actually get shown.
--they are copies so fading never changes G.C.RED, G.C.BLUE, etc.
local current1, current2

local function copy_colour(c)
    return { c[1], c[2], c[3], c[4] or 1 }
end

--moves each channel of `current` a bit closer to `target`
local function fade_towards(current, target, t)
    for i = 1, 4 do
        local goal = target[i] or 1
        current[i] = current[i] + (goal - current[i]) * t
    end
end

--snap = true jumps straight to the target colors (used when the menu is first built)
local function update_bg_colors(dt, snap)
    local cfg = OMelodies and OMelodies.config
    local order = cfg and cfg.music_choice and cfg.music_choice.order
    local target1, target2 = get_bg_color1(order), get_bg_color2(order)

    if snap or not current1 then
        current1, current2 = copy_colour(target1), copy_colour(target2)
    else
        --exponential smoothing: same fade speed at any frame rate
        local t = 1 - math.exp(-(dt or 0) * FADE_SPEED)
        fade_towards(current1, target1, t)
        fade_towards(current2, target2, t)
    end

    G.C.COLOUR1 = current1
    G.C.COLOUR2 = current2
end

--update the colors every frame
local game_update_ref = Game.update
function Game:update(dt)
    game_update_ref(self, dt)
    update_bg_colors(dt)
end

local main_menu_ref = Game.main_menu
function Game:main_menu(change_context)
    main_menu_ref(self, change_context)

    local splash_args = { mid_flash = change_context == 'splash' and 1.6 or 0. }
    ease_value(splash_args, 'mid_flash', -(change_context == 'splash' and 1.6 or 0), nil, nil, nil, 4)

    --start on the right colors instead of fading in from red/blue
    update_bg_colors(0, true)

    G.SPLASH_BACK:define_draw_steps({{
        shader = 'splash',
        send = {
            { name = 'time', ref_table = G.TIMERS, ref_value = 'REAL' },
            { name = 'vort_speed', val = 0.4 },
            { name = 'colour_1', ref_table = G.C, ref_value = 'COLOUR1' },
            { name = 'colour_2', ref_table = G.C, ref_value = 'COLOUR2' },
            { name = 'mid_flash', ref_table = splash_args, ref_value = 'mid_flash' },
            { name = 'vort_offset', val = 0 },
        }
    }})
end
