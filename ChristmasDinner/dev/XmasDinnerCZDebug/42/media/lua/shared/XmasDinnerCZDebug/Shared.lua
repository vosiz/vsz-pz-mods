XmasDinnerCZDebug = XmasDinnerCZDebug or {}

local Shared = {}
XmasDinnerCZDebug.Shared = Shared

Shared.MODULE        = "XmasDinnerCZDebug"
Shared.COMMAND_DROP  = "Drop"
Shared.COMMAND_LEARN = "Learn"

Shared.MAGAZINE = "XmasDinnerCZ.ChristmasRecipesMag"

Shared.SET_WHOLE  = "Whole"
Shared.SET_TOOLS  = "Tools"
Shared.SET_RAW    = "Raw"
Shared.SET_EXTRAS = "Extras"
Shared.SET_READY  = "Ready"
Shared.SET_LEGACY = "Legacy"
Shared.SET_CARP   = "Carp"

-- One batch: a pot of salad, three schnitzels, mayonnaise
Shared.SETS = {}

Shared.SETS[Shared.SET_TOOLS] = {
    { full_type = "Base.Pot",             count = 1 },
    { full_type = "Base.Saucepan",        count = 1 },
    { full_type = "Base.Pan",             count = 1 },
    { full_type = "Base.Bowl",            count = 5 },
    { full_type = "Base.Whisk",           count = 1 },
    { full_type = "Base.Spoon",           count = 1 },
    { full_type = "Base.Ladle",           count = 1 },
    { full_type = "Base.KitchenKnife",    count = 1 },
    { full_type = "Base.CheeseGrater",    count = 1 },
    { full_type = "Base.MayonnaiseEmpty", count = 1 },
}

Shared.SETS[Shared.SET_RAW] = {
    { full_type = "Base.Potato",        count = 10 },
    { full_type = "Base.Onion",         count = 1  },
    { full_type = "Base.Egg",           count = 4  },
    { full_type = "Base.OilVegetable",  count = 1  },
    { full_type = "Base.Flour2",        count = 1  },
    { full_type = "Base.Lard",          count = 1  },
    { full_type = "Base.Bread",         count = 1  },
    { full_type = "Base.ChickenFillet", count = 1  },
    { full_type = "Base.PorkChop",      count = 1  },
    { full_type = "Base.FishFillet",    count = 1  },
}

Shared.SETS[Shared.SET_EXTRAS] = {
    { full_type = "Base.Pickles",   count = 1 },
    { full_type = "Base.Mustard",   count = 1 },
    { full_type = "Base.Ham",       count = 1 },
    { full_type = "Base.HamSlice",  count = 1 },
    { full_type = "Base.EggBoiled", count = 1 },
}

Shared.SETS[Shared.SET_READY] = {
    { full_type = "VSZQoLEssentials.HomemadeMayonnaise", count = 3  },
    { full_type = "VSZQoLEssentials.BoiledPotato",       count = 10 },
    { full_type = "XmasDinnerCZ.Breadcrumbs",            count = 3  },
    { full_type = "XmasDinnerCZ.ChickenSchnitzel",       count = 1  },
    { full_type = "XmasDinnerCZ.PorkSchnitzel",          count = 1  },
    { full_type = "XmasDinnerCZ.FishSchnitzel",          count = 1  },
    { full_type = "XmasDinnerCZ.PotatoSaladBowlBase",    count = 1  },
    { full_type = "XmasDinnerCZ.PotatoSaladPotBase",     count = 1  },
}

-- Item ids of 1.0.0, now defined only as legacy
Shared.SETS[Shared.SET_LEGACY] = {
    { full_type = "XmasDinnerCZ.HomemadeMayonnaise", count = 3,  cooked = false },
    { full_type = "XmasDinnerCZ.BoiledPotato",       count = 10, cooked = false },
    { full_type = "XmasDinnerCZ.PotOfPotatoes",      count = 1,  cooked = false },
    { full_type = "XmasDinnerCZ.PotOfPotatoes",      count = 1,  cooked = true  },
    { full_type = "XmasDinnerCZ.SaucepanOfPotatoes", count = 1,  cooked = false },
    { full_type = "XmasDinnerCZ.SaucepanOfPotatoes", count = 1,  cooked = true  },
}

Shared.SETS[Shared.SET_CARP] = {
    { full_type = "XmasDinnerCZ.Carp", count = 1 },
    { full_type = Shared.MAGAZINE,     count = 1 },
}

Shared.WHOLE_PARTS = { Shared.SET_TOOLS, Shared.SET_RAW, Shared.SET_EXTRAS }

function Shared.Entries(set_name)

    if set_name == Shared.SET_WHOLE then
        local entries = {}
        for index, part in ipairs(Shared.WHOLE_PARTS) do
            for entry_index, entry in ipairs(Shared.SETS[part]) do
                table.insert(entries, entry)
            end
        end
        table.insert(entries, { full_type = Shared.MAGAZINE, count = 1 })
        return entries
    end

    return Shared.SETS[set_name]

end
