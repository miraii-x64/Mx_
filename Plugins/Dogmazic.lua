local Dogmazic = {}

local Actions = {
    play = {
        Key = 0xB3,
        Done = "Playback requested",
    },

    pause = {
        Key = 0xB3,
        Done = "Pause requested",
    },

    skip = {
        Key = 0xB0,
        Done = "Next track requested",
    },

    back = {
        Key = 0xB1,
        Done = "Previous track requested",
    },
}

local URLs = {
    archive = "https://play.dogmazic.net/?lang=en",
    radio = "https://radio.dogmazic.net/",
}

local Notify = function(Mx, Type, Text)
    Mx:Notify({
        Type = Type,
        Text = Text,
    })
end

local Open = function(URL)
    if (type(openurl) == "function") then
        local Success = pcall(openurl, URL)
		
        if (Success) then
            return true
        end
    end

    if (type(setclipboard) == "function") then
        local Success = pcall(setclipboard, URL)
		
        return Success
    end

    return false
end

local MediaKey = function(Key)
    if (type(keypress) ~= "function"
        or type(keyrelease) ~= "function") then
        return false
    end

    local Success = pcall(function()
        keypress(Key)
        task.wait(0.05)
        keyrelease(Key)
    end)

    return Success
end

function Dogmazic.Load(Mx)
    Mx:Command({
        Name = "dogmazic",
        Usage = "search/open/radio/play/pause/skip/back",
        Description = "Dogmazic music controller",

        Callback = function(Args)
            local Action = Args[1] and Args[1]:lower()

            if (Action == "search") then
                local Query = table.concat(Args, " ", 2)

                if (Query == "") then
                    Notify(
                        Mx,
                        "Warning",
                        "Usage: dogmazic search <query>"
                    )
						
                    return
                end

                local Opened = Open(URLs.archive)

                if (type(setclipboard) == "function") then
                    pcall(setclipboard, Query)
                end

                Notify(
                    Mx,
                    Opened and "Success" or "Warning",
                    Opened
                        and "Archive opened. Search: " .. Query
                        or "Open Dogmazic: " .. URLs.archive
                )

            elseif (Action == "open") then
                local Success = Open(URLs.archive)

                Notify(
                    Mx,
                    Success and "Success" or "Error",
                    Success
                        and "Dogmazic archive opened"
                        or "Could not open browser"
                )

            elseif (Action == "radio") then
                local Success = Open(URLs.radio)

                Notify(
                    Mx,
                    Success and "Success" or "Error",
                    Success
                        and "Dogmazic radio opened"
                        or "Could not open browser"
                )

            elseif (Actions[Action]) then
                local Success = MediaKey(
                    Actions[Action].Key
                )

                Notify(
                    Mx,
                    Success and "Success" or "Error",
                    Success
                        and Actions[Action].Done
                        or "Media keys unavailable"
                )

            else
                Notify(
                    Mx,
                    "Warning",
                    "Use: dogmazic search/open/radio/play/pause/skip/back"
                )
            end
        end,
    })
end

return {
    Name = "Dogmazic",
    Version = "1.0.0",
    Author = "Mx_",
    Category = "Music",
    Description = "Browser-based music controller powered by Dogmazic",
    Load = Dogmazic.Load,
}
