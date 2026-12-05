local ClientState = require(script.Parent.ClientState)
local UIManager = require(script.Parent.UIManager)

local remotes = ClientState.bind()
UIManager.start(remotes)
