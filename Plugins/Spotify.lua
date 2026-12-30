local Actions = {
	play = { Key = 0xB3, Done = "Sent play" },
	pause = { Key = 0xB3, Done = "Sent pause" },
	skip = { Key = 0xB0, Done = "Sent skip" },
	back = { Key = 0xB1, Done = "Sent previous" },
}

local Help = "Use: spotify play, pause, skip or back"

local Tap = function(Key)
	if (type(keypress) ~= "function" or type(keyrelease) ~= "function") then
		return false
	end
	
	return (pcall(function()
		keypress(Key)
		task.wait(0.05)
		keyrelease(Key)
	end))
end

local Load = function(Mx)
	Mx:Command({
		Name = "spotify",
		Usage = "action",
		Description = "play, pause, skip or back",
			
		Callback = function(Args)
			local Action = #Args == 1 and Actions[Args[1]:lower()]
				
			if (not Action) then
				Mx:Notify({ Type = "Warning", Text = Help })
					
				return
			end
				
			local Sent = Tap(Action.Key)
				
			Mx:Notify({
				Type = if Sent then "Success" else "Error",
				Text = if Sent then Action.Done else "This executor cannot press keys",
			})
		end,
	})
end

return {
	Name = "Spotify",
	Version = "3.0",
	Author = "Mx_",
	Category = "Spotify",
	Description = "spotify play, pause, skip, back",
	Load = Load,
}
