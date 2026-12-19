--would NOT be possible if I didn't borrow stuff from the Handy mod by SleepyG11
--(crazy useful mod btw)

--KEYBIND STUFF BELOW
G.FUNCS.next_music_track = function()
    local music_config = OMelodies.config.music_choice
    local options = music_config.options
    local current_order = music_config.order
    local next_order = (current_order % #options) + 1

    G.FUNCS.music_picked({ 
        cycle_config = { 
            ref_table = music_config, 
            ref_value = "order"},
        to_key = next_order
    })
end

G.FUNCS.prev_music_track = function()
    local music_config = OMelodies.config.music_choice
    local options = music_config.options
    local current_order = music_config.order

    --tried doing "(current_order % #options) - 1" and it acted so weird when pressing
    --pagedown so i guess this can work? seems a bit scuffed though
    local prev_order = (current_order - 2) % #options + 1

    G.FUNCS.music_picked({ 
        cycle_config = { 
            ref_table = music_config, 
            ref_value = "order"},
        to_key = prev_order
    })
end

local function make_keybind(config_key, action)
    return SMODS.Keybind({
        key = config_key,
        key_pressed = OMelodies.config.track_keybinds[config_key] or "None",
        event = "pressed",
        action = function(self)
            -- ignore presses while the player is choosing a new key
            if OMelodies.controller and OMelodies.controller.bind_button then return end
            action()
        end
    })
end

OMelodies.keybinds = {
    next_track_keybind = make_keybind("next_track_keybind", function() G.FUNCS.next_music_track() end),
    prev_track_keybind = make_keybind("prev_track_keybind", function() G.FUNCS.prev_music_track() end),
}

OMelodies.controller = {
    bind_module = nil,
    bind_key = nil,
    bind_button = nil,

    update_bind_button_text = function(text)
        local button_text = OMelodies.controller.bind_button.children[1].children[1]
        button_text.config.text_drawable = nil
        button_text.config.text = text
        button_text:update_text()
        button_text.UIBox:recalculate()
    end,

    init_bind = function(button)
        button.config.button = nil
        OMelodies.controller.bind_button = button
        OMelodies.controller.bind_module = button.config.ref_table.module
        OMelodies.controller.bind_key = button.config.ref_table.key
        --waiting for input, shows the [...] until a key is pressed
        OMelodies.controller.update_bind_button_text("[...]")
    end,
    
    complete_bind = function(key)
        local controller = OMelodies.controller
        -- save these first, because we clear them below
        local module = controller.bind_module
        local bind_key = controller.bind_key
        local button = controller.bind_button

        --turn button back to normal after key is pressed
        module[bind_key] = key
        controller.update_bind_button_text(key or "None")
        button.config.button = "music_init_keybind_change"

        controller.bind_button = nil
        controller.bind_module = nil
        controller.bind_key = nil

        --save to config
        SMODS.save_mod_config(OMelodies)

        --point the existing keybind at the new key (no new keybind needed)
        if OMelodies.keybinds[bind_key] then
            OMelodies.keybinds[bind_key].key_pressed = key
        end
    end,

    process_bind = function(key)
        if not OMelodies.controller.bind_button then
            return false
        end
        local parsed_key = key
        --if Escape is pressed in the middle of the "waiting for key to be pressed" process, delete the bind and set to "None"
        if parsed_key == "escape" then
            parsed_key = "None"
        end
        OMelodies.controller.complete_bind(parsed_key)
        return true
    end
}

function G.FUNCS.music_init_keybind_change(e)
    OMelodies.controller.init_bind(e)
end
