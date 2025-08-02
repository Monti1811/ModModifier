PreloadAssets = {
    Asset("ATLAS", "images/loadingtip_anvil.xml"),
    Asset("IMAGE", "images/loadingtip_anvil.tex"),
}

ReloadPreloadAssets()

Assets = {

    Asset("ANIM", "anim/anvil.zip"),
    Asset("ANIM", "anim/adamantit_ore.zip"),
    Asset("ANIM", "anim/chlorophyte_ore.zip"),
    Asset("ANIM", "anim/luminite_ore.zip"),
    Asset("ANIM", "anim/poison.zip"),
    Asset("ANIM", "anim/schatztruhe.zip"),
    Asset("ANIM", "anim/schatzkarte.zip"),
    Asset("ANIM", "anim/ui_anim_modifier.zip"),
    Asset("ANIM", "anim/recycled.zip"),

    Asset("ATLAS", "images/mod_modifier_images.xml"),
    Asset("IMAGE", "images/mod_modifier_images.tex"),
    Asset("ATLAS", "images/map_icons/schatztruhe.xml"),
    Asset("IMAGE", "images/map_icons/schatztruhe.tex"),
    Asset("ATLAS", "images/map_icons/anvil.xml"),
    Asset("IMAGE", "images/map_icons/anvil.tex"),
    Asset("ATLAS", "images/map_icons/treasurechasechest.xml"),
    Asset("IMAGE", "images/map_icons/treasurechasechest.tex"),

    Asset("ATLAS", "images/anvil.xml"),
    Asset("IMAGE", "images/anvil.tex"),

    Asset("ATLAS", "images/loadingtip_anvil.xml"),
    Asset("IMAGE", "images/loadingtip_anvil.tex"),

}

AddMinimapAtlas("images/map_icons/anvil.xml")
AddMinimapAtlas("images/map_icons/schatztruhe.xml")
AddMinimapAtlas("images/map_icons/treasurechasechest.xml")

RegisterInventoryItemAtlas("images/mod_modifier_images.xml","adamantit_ore.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","chlorophyte_ore.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","luminite_ore.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","schatzkarte.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","recycled_7.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","recycled_8.tex")
RegisterInventoryItemAtlas("images/mod_modifier_images.xml","recycled_9.tex")