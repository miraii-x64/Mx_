local Dogmazic = {}

Dogmazic.Version = "1.1.1"

local Actions = {
    play = {
        Key = 0xB3,
        Done = "Playback toggled",
    },

    pause = {
        Key = 0xB3,
        Done = "Playback toggled",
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

local Clipboard = function(Text)
    if (type(setclipboard) ~= "function") then
        return false
    end

    local Success = pcall(setclipboard, Text)

    return Success
end

local Request = function(URL)
    if (type(request) ~= "function") then
        return nil, "Xeno HTTP unavailable"
    end

    local Success, Response = pcall(request, {
        Url = URL,
        Method = "GET",
        Headers = {
            ["Accept"] = "text/html",
            ["User-Agent"] = "Mx-Dogmazic/1.1",
        },
    })

    if (not Success) then
        return nil, tostring(Response)
    end

    if (not Response) then
        return nil, "Empty HTTP response"
    end

    local Status = tonumber(Response.StatusCode)

    if (not Status or Status < 200 or Status >= 300) then
        return nil, "HTTP " .. tostring(Response.StatusCode)
    end

    return Response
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

Dogmazic.Load = function(Mx)
    Mx:Command({
        Name = "dogmazic",
        Usage = "search/open/radio/play/pause/skip/back/status",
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

                Notify(Mx, "Info", "Connecting to Dogmazic...")

                local Response, Error = Request(URLs.archive)

                if (not Response) then
                    Notify(Mx, "Error", Error)
                    return
                end

                if (not Clipboard(Query)) then
                    Notify(
                        Mx,
                        "Error",
                        "Clipboard unavailable"
                    )

                    return
                end

                Notify(
                    Mx,
                    "Success",
                    "Dogmazic online. Query copied: " .. Query
                )

                Notify(
                    Mx,
                    "Info",
                    "Open Dogmazic and paste your query into its search"
                )

            elseif (Action == "open") then
                local Response, Error = Request(URLs.archive)

                if (not Response) then
                    Notify(Mx, "Error", Error)
                    return
                end

                local Success = Clipboard(URLs.archive)

                Notify(
                    Mx,
                    Success and "Success" or "Error",
                    Success
                        and "Archive URL copied. Open it in your browser."
                        or "Clipboard unavailable"
                )

            elseif (Action == "radio") then
                local Success = Clipboard(URLs.radio)

                Notify(
                    Mx,
                    Success and "Success" or "Error",
                    Success
                        and "Radio URL copied. Open it and press Play."
                        or "Clipboard unavailable"
                )

            elseif (Action == "status") then
                local Response, Error = Request(URLs.archive)

                Notify(
                    Mx,
                    Response and "Success" or "Error",
                    Response
                        and "Dogmazic online - HTTP "
                            .. tostring(Response.StatusCode)
                        or "Dogmazic unavailable: " .. tostring(Error)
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
                    "Use: dogmazic search/open/radio/play/pause/skip/back/status"
                )
            end
        end,
    })
end

return {
    Name = "Dogmazic",
    Version = Dogmazic.Version,
    Author = "Mx_",
    Category = "Music",
    Description = "Dogmazic music integration for Mx CmdBar",
    Load = Dogmazic.Load,
}
