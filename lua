-- Standard practice: Get services directly.
-- The use of 'cloneref' is non-standard Roblox API and is removed for reliability.
local TeleportService = game:GetService("TeleportService")
local LogService = game:GetService("LogService")

local stoppedTp = false
local CONNECTION_TIMEOUT = 10 -- Optional: Set a timeout in seconds

-- Use an event connection for better performance and to catch messages as they appear.
local connection = LogService.MessageOut:Connect(function(message, messageType)
    -- Check for the specific error message associated with failed teleport GUI cloning
    -- We use 'string.find' with the third argument 'true' for a plain text search.
    if string.find(message, "cannot be cloned", 1, true) then
        stoppedTp = true
        
        -- Crucial: Disconnect the event listener immediately once the condition is met 
        -- to prevent further execution and clean up resources.
        connection:Disconnect() 
    end
end)

-- Wait loop: Keeps the thread alive until the condition is met (log message detected)
local startTime = tick()
while not stoppedTp do
    -- Yield the thread briefly to prevent the script from hogging resources
    task.wait(0.1) 
    
    -- Optional: Implement a timeout just in case the message never appears
    if tick() - startTime > CONNECTION_TIMEOUT then
        print("Teleport log detection timed out.")
        connection:Disconnect()
        break
    end
end

-- Actions to perform once the log message is detected (or timed out)
if stoppedTp then
    -- Cancel the in-progress teleport operation
    TeleportService:TeleportCancel()
    
    -- Clean up by removing any custom TeleportGui that might have been set
    -- SetTeleportGui(nil) restores the default Roblox teleport screen.
    TeleportService:SetTeleportGui(nil)
    
    print("Teleport successfully cancelled due to detected cloning error.")
else
    print("No cloning error detected within the timeout period.")
end
