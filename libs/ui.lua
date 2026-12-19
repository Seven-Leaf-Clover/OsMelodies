--UI related things here

local ORANGE = HEX("FF7B5C")
local GREEN = HEX("1D6A50")

-- "Author:" Customization
SMODS.current_mod.ui_config = {
    author_colour = HEX("ff866b"), -- colour of the "Author:" text
}

--callback for create_option_cycle's opt_callback
--got it from Eremel in the modding-dev Balatro Discord thread
G.FUNCS.music_picked = function(args)
    args = args or {}
    if args.cycle_config and args.cycle_config.ref_table and args.cycle_config.ref_value then
        args.cycle_config.ref_table[args.cycle_config.ref_value] = args.to_key
        --save so the choice is kept even when changed with the keybinds
        SMODS.save_mod_config(OMelodies)
    end
end

--one row of the keybinds list: the label on the left, the rebind button on the right
local function keybind_row(label_text, config_key)
    return {
        n = G.UIT.R,
        config = { align = "cl", padding = 0.01 },
        nodes = {
            {
                n = G.UIT.C,
                config = { align = "cl", minw = 4.1, h = 1 },
                nodes = {
                    {
                        n = G.UIT.T,
                        config = {
                            text = label_text,
                            shadow = true,
                            colour = G.C.WHITE,
                            scale = 0.55,
                        },
                    },
                },
            },
            UIBox_button({
                label = { OMelodies.config.track_keybinds[config_key] or "None" },
                button = "music_init_keybind_change",
                ref_table = { module = OMelodies.config.track_keybinds, key = config_key },
                align = "cr",
                scale = 0.35,
                minw = 1,
                minh = 0.5,
                colour = ORANGE,
            }),
        },
    }
end

--what's inside the config tab
local CustomMusicOptions = function()
    local custom_nodes = {}

    --cycle UI
    custom_nodes[#custom_nodes + 1] = create_option_cycle({
        label = localize('oml_default_song'),
        w = 5,
        h = 1.2,
        align = "tm",
        current_option = OMelodies.config.music_choice.order,
        options = OMelodies.config.music_choice.options,
        ref_table = OMelodies.config.music_choice,
        ref_value = "order",
        colour = ORANGE,
        opt_callback = "music_picked"
    })

    --"Keybinds" header between the cycle and the keybind rows
    custom_nodes[#custom_nodes + 1] = {
        n = G.UIT.R,
        config = {
            align = "cm",
            colour = ORANGE,
            r = 0.1,
            padding = 0.1
        },
        nodes = {
            {
                n = G.UIT.T,
                config = {
                    text = localize('oml_keybinds'),
                    shadow = true,
                    colour = G.C.WHITE,
                    scale = 0.4,
                },
            }
        }
    }

    custom_nodes[#custom_nodes + 1] = keybind_row(localize('oml_next_track'), "next_track_keybind")
    custom_nodes[#custom_nodes + 1] = keybind_row(localize('oml_previous_track'), "prev_track_keybind")

    --little message at the bottom
    custom_nodes[#custom_nodes + 1] = {
        n = G.UIT.R,
        config = {
            align = "cm",
            minw = 0.05,
            minh = 0.05
        },
        nodes = {
            {
                n = G.UIT.T,
                config = {
                    text = localize('oml_have_a_good_time'),
                    shadow = true,
                    colour = G.C.WHITE,
                    scale = 0.5,
                },
            }
        }
    }

    --empty spacer row
    custom_nodes[#custom_nodes + 1] = {
        n = G.UIT.R,
        config = {
            align = "cm",
            colour = G.C.CLEAR,
            w = 0.05,
            h = 0.05
        }
    }

    return {
        -- Outer Panel
        n = G.UIT.ROOT,
        config = { align = "cm", padding = 0.15, emboss = 0.05, r = 0.1, colour = G.C.BLACK },
        nodes = {
            {
                -- Inner Panel
                n = G.UIT.C,
                config = { align = "cm", padding = 0.3, emboss = 0.05, r = 0.1, minw = 5, minh = 3, colour = GREEN },
                nodes = custom_nodes,
            },
        },
    }
end

--sending over the CustomMusicOptions function into here so I can rename the tab :^)
OMelodies.extra_tabs = function()
    return {
        {
            label = localize('oml_options'),
            tab_definition_function = CustomMusicOptions
        }
    }
end
