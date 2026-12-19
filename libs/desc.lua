--mod description related things here
--literally would not have been anything like this
--if I never looked at Neato Jokers for reference so,
--thanks Neato, Larswijn, and Lia_Fr0st!

--cooler looking description (check Mod Functions in the docs in case I forgor how to use)
OMelodies.description_loc_vars = function(self)
    return {
        key = 'OMelodies', -- Get description from G.localization.descriptions.Mod[key] instead
        scale = 1.2, -- Change text scale, default 1
        text_colour = HEX('FFFFFF'), -- Default text colour if no colour control is active
        -- shadow = true, --text shadow
        background_colour = HEX('1D6A50'),
    }
end

--clickable links in the description
--word = the word to find in the description text, button = the G.FUNCS name, url = where it opens
local links = {
    { word = "youtube", button = "opan_youtube", url = "https://www.youtube.com/@ohpahn" },
    { word = "spotify", button = "opan_spotify", url = "https://open.spotify.com/artist/4Fza8B3hrUPECAdbYHQD5a?si=48d9670920a84bb8" },
    { word = "twitter", button = "opan_twitter", url = "https://x.com/ohphahn" },
}

--creates the button callbacks (G.FUNCS.opan_youtube, etc.)
for _, link in ipairs(links) do
    G.FUNCS[link.button] = function(e)
        love.system.openURL(link.url)
    end
end

OMelodies.custom_ui = function(nodes)
    local description = nodes[2]
    if not description then return end

    for _, link in ipairs(links) do
        --find the word in the description (e.g. "youtube") using SMODS.deepfind
        local found = SMODS.deepfind(description, link.word, "v", true)[1]
        local tree = found and found.objtree

        --the clickable node sits two levels above the matched text
        local target = tree and tree[#tree - 2]
        if target and target.config then
            target.config.button = link.button
            target.config.tooltip = { text = { localize('b_open_link') } }
        end
    end
end
