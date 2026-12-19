SMODS.Atlas { key = "modicon", path = "icon.png", px = 32, py = 32 }

-- Global Table
OMelodies = SMODS.current_mod

-- Loads every .lua file inside a folder of the mod, in alphabetical order
function OMelodies.load_folder(subdir)
    local files = NFS.getDirectoryItems(SMODS.current_mod.path .. "/" .. subdir)
    table.sort(files)
    for _, filename in ipairs(files) do
        if filename:sub(-4) == ".lua" then
            assert(SMODS.load_file(subdir .. "/" .. filename))()
        end
    end
end

-- Libs
OMelodies.load_folder("libs")
