local addonName = "DownrankScanner"
local GetActionInfo = rawget(_G, "GetActionInfo")
local GetSpellName = rawget(_G, "GetSpellName")
local BOOKTYPE_SPELL = rawget(_G, "BOOKTYPE_SPELL")



local function GetRankInfo(spellId)
    local spellName, spellRank =  GetSpellName(spellId, BOOKTYPE_SPELL)
    if not spellName then
        return nil, nil, nil
    end
    local isMaxRank = true
    local nextSlotName, nextRank = GetSpellName(spellId+1, BOOKTYPE_SPELL)
    if ((nextSlotName == nil) or (nextSlotName ~= spellName)) then
        maxrank = true
        maxRankId = spellId
        maxRank = spellRank
    elseif (nextSlotName == spellName) then
        --DEFAULT_CHAT_FRAME:AddMessage("slot: " .. spellId .. "spell: " .. spellName .. " | rank: " .. (spellRank or "unknown") .. "nextspell" .. nextSlotName .. " | rank: " .. (nextRank or "unknown") .. " is downranked")
        isMaxRank = false
        maxRankId = spellId
        while (nextSlotName == spellName) do
            maxRankId = maxRankId + 1
            maxRank = nextRank
            -- DEFAULT_CHAT_FRAME:AddMessage("Scanning for " .. spellName .. " found "  .. nextSlotName .. " rank " .. nextRank .. " at slot " .. maxRankId)
            nextSlotName, nextRank = GetSpellName(maxRankId+1, BOOKTYPE_SPELL)
        end
    end

    return spellName, spellRank, isMaxRank , maxRankId, maxRank
end



local function ScanActionBars(fix)
    local found = {}

    for slot = 1, 120 do
        local type,spellId,subtype = GetActionInfo(slot)

        if (type == "spell" and spellId) then
            local name, rank, isMaxRank, maxRankId, maxRank = GetRankInfo(spellId)
            if not isMaxRank then
                --DEFAULT_CHAT_FRAME:AddMessage("Found spell in slot " .. slot .. ": " .. (name or "unknown") .. " | rank: " .. (rank or "unknown") .. " downranked")
                table.insert(found, "Slot " .. slot .. ": " .. (name or "unknown") .. " | rank: " .. (rank or "unknown") .. " | max rank: " .. (maxRankId or "unknown") .. "| max rank: ".. (maxRank or "unknown"))
                if (fix) then
                    DEFAULT_CHAT_FRAME:AddMessage("Updating spell in slot " .. slot .. " [" .. name .. "] from " .. rank  .. " to " .. maxRank )
                    PickupSpell(maxRankId, BOOKTYPE_SPELL)
                    PlaceAction(slot)
                    ClearCursor()
                    
                else 
                    DEFAULT_CHAT_FRAME:AddMessage("Slot " .. slot .. ": " .. name .. " | Current " .. rank .. " | Max " .. maxRank )
                end
            else
                --DEFAULT_CHAT_FRAME:AddMessage("Found spell in slot " .. slot .. ": " .. (name or "unknown") .. " | rank: " .. (rank or "unknown") .. " is max rank")
            end
        end
    end

    if #found == 0 then
        DEFAULT_CHAT_FRAME:AddMessage("DownrankScanner: no downranked spells found on action bars.")
        return
    end

    DEFAULT_CHAT_FRAME:AddMessage("DownrankScanner: found " .. #found .. " downranked spell(s).")
    if (not fix) then
        DEFAULT_CHAT_FRAME:AddMessage("Type \"/ds fix\" to update your action bars with the max rank of all spells.")
    end
    -- for _, entry in ipairs(found) do
    --     DEFAULT_CHAT_FRAME:AddMessage(entry)
    -- end
end

SLASH_DOWNRANKSCANNER1 = "/downrankscan"
SLASH_DOWNRANKSCANNER2 = "/ds"

SlashCmdList["DOWNRANKSCANNER"] = function(msg)
    local command = string.lower(msg or "")
    command = command:gsub("^%s+", "")
    command = command:gsub("%s+$", "")

    if command == "fix" then
        ScanActionBars(true)
    else
        ScanActionBars(false)
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        DEFAULT_CHAT_FRAME:AddMessage("DownrankScanner loaded. Type /downrankscan or /ds to scan your action bars.")   
    end
end)
