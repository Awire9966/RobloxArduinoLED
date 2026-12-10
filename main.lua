local HttpService = game:GetService("HttpService")

local TOKEN_URL = "https://api2.arduino.cc/iot/v1/clients/token"
local CLIENT_ID = "<ID>"
local CLIENT_SECRET = "<SECRET>"

local THING_ID = "<THING ID>"
local myLed = "The LED Boolean's ID"
local lamp = "Another Boolean for another thing I tried"
local cachedToken = nil

local function getAccessToken()
	if cachedToken then
		return cachedToken
	end

	local body = string.format(
		"grant_type=client_credentials&client_id=%s&client_secret=%s&audience=https://api2.arduino.cc/iot",
		HttpService:UrlEncode(CLIENT_ID),
		HttpService:UrlEncode(CLIENT_SECRET)
	)

	local headers = {
		["Content-Type"] = "application/x-www-form-urlencoded",
		["Accept"] = "application/json"
	}

	local requestOption = {
		Url = TOKEN_URL,
		Method = "POST",
		Headers = headers,
		Body = body
	}

	local success, response = pcall(function()
		return HttpService:RequestAsync(requestOption)
	end)

	if success and response.Success then
		local data = HttpService:JSONDecode(response.Body)
		cachedToken = data.access_token
		print("Successfully obtained Arduino Cloud access token!")
		return cachedToken
	else
		warn("Failed to obtain Arduino Cloud token:", response and response.Body or response)
		return nil
	end
end

local function updateCloudProperty(valuee, PROPERTY_ID)
	local accessToken = getAccessToken()
	if not accessToken then
		warn("Cannot update property: Missing access token.")
		return
	end

	local headers = {
		["Authorization"] = "Bearer " .. accessToken,
		["Content-Type"] = "application/json",
		["Accept"] = "application/json"
	}

	-- Proper JSON payload encoding
	local payload = HttpService:JSONEncode({
		value = valuee
	})

	local requestOption = {
		Url = string.format("https://api2.arduino.cc/iot/v2/things/%s/properties/%s/publish", THING_ID, PROPERTY_ID),
		Method = "PUT",
		Headers = headers,
		Body = payload
	}

	local success, response = pcall(function()
		return HttpService:RequestAsync(requestOption)
	end)

	if success then
		if response.Success then
			print("Successfully updated Arduino Cloud to:", tostring(valuee))
		else
			-- This will now print the exact rejection reason from Arduino Cloud in your Output window
			warn(string.format("Arduino Cloud rejected request! Status: %d | Body: %s", response.StatusCode, response.Body))
		end
	else
		warn("HttpService request failed entirely:", response)
	end
end

local ledstate = false

game.Workspace["LED test"].Head.ClickDetector.MouseClick:Connect(function()
	ledstate = not ledstate
	print("Button clicked! Sending state:", ledstate)
	updateCloudProperty(ledstate, myLed)
end)

game.ServerStorage.lamp.Event:Connect(function(newstate)
	updateCloudProperty(newstate, lamp)
end)
