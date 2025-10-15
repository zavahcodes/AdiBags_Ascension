--[[
AdiBags_Outfutter - Adds Outfitter set filters to AdiBags.
Copyright 2010 Adirelle (adirelle@tagada-team.net)
All rights reserved.
--]]

local _, ns = ...

local addon = LibStub('AceAddon-3.0'):GetAddon('AdiBags')
local L = setmetatable({}, {__index = addon.L})

do -- Localization
	L["uiName"] = "Ascension filter"
	L["UiDesc"] = "Putting items that are from Ascension in a specific section."
	local locale = GetLocale()
end

-----------------------------------------------------------
-- Filter Setup
-----------------------------------------------------------

-- Register our filter with AdiBags
local filter = addon:RegisterFilter("Ascension", 95, 'AceEvent-3.0')
filter.uiName = L['uiName']
filter.uiDesc = L['UiDesc']

function filter:OnInitialize()
	self.db = addon.db:RegisterNamespace('Ascension', {
		profile = { 
			oneSectionPerSet = true,
			transmogOwnCategory = true, -- Option to group transmog in its own category
			transmogOverlayColor = { r = 1, g = 1, b = 1, a = 0.9 }, -- Default white color
			transmogIndicatorMode = "both" -- Options: "overlay", "letter", "both"
		},
		char = { mergedSets = { ['*'] = false } },
	})
end

function filter:OnEnable()
	addon:UpdateFilters()
	-- Register to update buttons like NewItemTracking does
	self:RegisterMessage('AdiBags_UpdateButton', 'UpdateButton')
end

function filter:OnDisable()
	addon:UpdateFilters()
	self:UnregisterAllMessages()
end

function filter:Filter(slotData)

	-- Transmog items
	if (slotData.class == "Weapon" or slotData.class == "Armor") then
		local item = GetItemInfoInstant(slotData.itemId)
		if item.description and (string.find(item.description, "@Mythic %d") or string.find(item.description, "@Mythic Level")) then
			return "Mythic+", 'Equipment'
		end
		if C_Appearance and slotData.subclass ~= "Thrown" and slotData.itemId ~= 5956 then
			local appearanceID = C_Appearance.GetItemAppearanceID(slotData.itemId)
			if appearanceID then
				local isCollected = C_AppearanceCollection.IsAppearanceCollected(appearanceID)
				if not isCollected then
					Owned = 3
					-- If transmogOwnCategory is enabled, use Transmog category
					-- If disabled, don't filter and let other filters handle categorization
					if self.db.profile.transmogOwnCategory then
						return "Transmog", 'Transmog'
					else
						-- Don't return anything, so other filters can categorize this item
					end
				end
			end
		end
	-- Mythic+ items
	else
		local item = GetItemInfoInstant(slotData.itemId)
		if item.description and (string.find(item.description, "@Mythic %d") or string.find(item.description, "@Mythic Level")) then
			return "Mythic+", 'Equipment'
		elseif item.description and item.inventoryType == 0 and (string.find(item.description, "This Token") or string.find(item.description, "This token")) then
			return "Tier Token", 'Equipment'
		elseif item.description and string.find(item.description, "@re") then
			-- Extract class from description (format: @re:XXXXX:X@ @ClassName@)
			local className = string.match(item.description, "@re:[^@]+@ @([^@]+)@")
			
			if className then
				return className
			else
				return "Mystic Enchants"
			end
		end
	end
	-- Trade Goods equipment
	if slotData.itemId == 5956 or slotData.itemId == 6219 or slotData.itemId == 20824 or slotData.itemId == 20815 or slotData.itemId == 10498 or
		slotData.itemId == 22463 or slotData.itemId == 22462 or slotData.itemId == 22461 or slotData.itemId == 16207 or slotData.itemId == 11145 or
		slotData.itemId == 11130 or slotData.itemId == 6339 or slotData.itemId == 6218 or slotData.itemId == 23821 or slotData.itemId == 6954 or 
		slotData.itemId == 9149 or slotData.itemId == 2901 or slotData.itemId == 7005 then
		return "Tools", 'Trade Goods'
	end
	-- Vanity items
	if slotData.quality == 6 then
		if VANITY_ITEMS[slotData.itemId] and VANITY_ITEMS[slotData.itemId].itemid > 0 then
			return "Ascension"
		else
			return "Vanity"
		end
	end
end

function filter:BAG_UPDATE()
	addon:UpdateFilters()
end

-- Transmog overlay system (similar to NewItemTracking)
local transmogOverlays = {}
local transmogLetters = {}

local function CreateTransmogLetter(button)
	local text = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
	text:SetPoint("TOPRIGHT", button, "TOPRIGHT", 0, -3)
	text:SetText("T")
	text:SetTextColor(1, 1, 1, 1) -- White
	
	-- Add outline and bold for better visibility
	text:SetFont(text:GetFont(), 12, "OUTLINE, THICKOUTLINE")
	
	transmogLetters[button] = text
	return text
end

local function CreateTransmogOverlay(button)
	local overlay = CreateFrame("FRAME", nil, button)
	overlay:SetFrameLevel(button:GetFrameLevel() + 15)
	overlay:SetPoint("CENTER")
	overlay:SetWidth(addon.ITEM_SIZE or 37) -- Original size
	overlay:SetHeight(addon.ITEM_SIZE or 37)

	local tex = overlay:CreateTexture("OVERLAY")
	tex:SetTexture([[Interface\Cooldown\star4]])
	tex:SetBlendMode("ADD")
	tex:SetAllPoints(overlay)
	
	-- Use configured color from database
	local color = filter.db.profile.transmogOverlayColor
	tex:SetVertexColor(color.r, color.g, color.b, color.a)
	overlay.Texture = tex

	local group = overlay:CreateAnimationGroup()
	group:SetLooping("REPEAT")

	local anim = group:CreateAnimation("Rotation")
	anim:SetOrder(1)
	anim:SetDuration(8)
	anim:SetDegrees(360)
	anim:SetOrigin("CENTER", 0, 0)

	group:Play()

	transmogOverlays[button] = overlay
	return overlay
end

function filter:ShowTransmogIndicators(button, show)
	local mode = self.db.profile.transmogIndicatorMode
	local overlay = transmogOverlays[button]
	local letter = transmogLetters[button]
	
	if show then
		-- Show overlay if mode is "overlay" or "both"
		if mode == "overlay" or mode == "both" then
			if not overlay then
				overlay = CreateTransmogOverlay(button)
			end
			overlay:Show()
		elseif overlay then
			overlay:Hide()
		end
		
		-- Show letter if mode is "letter" or "both"
		if mode == "letter" or mode == "both" then
			if not letter then
				letter = CreateTransmogLetter(button)
			end
			letter:Show()
		elseif letter then
			letter:Hide()
		end
	else
		-- Hide both when not showing
		if overlay then
			overlay:Hide()
		end
		if letter then
			letter:Hide()
		end
	end
end

function filter:UpdateButton(event, button)
	if not button.itemId then
		self:ShowTransmogIndicators(button, false)
		return
	end
	
	-- Create slotData as AdiBags does internally
	local slotData = {
		bag = button.bag,
		slot = button.slot,
		itemId = button.itemId,
		class = select(6, GetItemInfo(button.itemId)) or "",
		subclass = select(7, GetItemInfo(button.itemId)) or ""
	}
	
	local isTransmog = self:IsTransmogItem(slotData)
	self:ShowTransmogIndicators(button, isTransmog)
end

-- Helper function to check if an item is transmog
function filter:IsTransmogItem(slotData)
	if not slotData or not slotData.itemId then
		return false
	end
	
	-- Check if it's weapon or armor
	if not (slotData.class == "Weapon" or slotData.class == "Armor") then
		return false
	end
	
	local item = GetItemInfoInstant(slotData.itemId)
	if item and item.description and (string.find(item.description, "@Mythic %d") or string.find(item.description, "@Mythic Level")) then
		return false -- Mythic+ items don't need transmog icon
	end
	
	if C_Appearance and slotData.subclass ~= "Thrown" and slotData.itemId ~= 5956 then
		local appearanceID = C_Appearance.GetItemAppearanceID(slotData.itemId)
		if appearanceID then
			local isCollected = C_AppearanceCollection.IsAppearanceCollected(appearanceID)
			if not isCollected then
				return true -- It's an uncollected transmog item
			end
		end
	end
	
	return false
end

function filter:UpdateAllTransmogOverlayColors()
	local color = self.db.profile.transmogOverlayColor
	for button, overlay in pairs(transmogOverlays) do
		if overlay and overlay.Texture then
			overlay.Texture:SetVertexColor(color.r, color.g, color.b, color.a)
		end
	end
end

function filter:UpdateAllTransmogIndicators()
	-- Re-evaluate and update all buttons with transmog indicators
	for button in pairs(transmogOverlays) do
		if button.itemId then
			local slotData = {
				bag = button.bag,
				slot = button.slot,
				itemId = button.itemId,
				class = select(6, GetItemInfo(button.itemId)) or "",
				subclass = select(7, GetItemInfo(button.itemId)) or ""
			}
			local isTransmog = self:IsTransmogItem(slotData)
			self:ShowTransmogIndicators(button, isTransmog)
		end
	end
	for button in pairs(transmogLetters) do
		if button.itemId then
			local slotData = {
				bag = button.bag,
				slot = button.slot,
				itemId = button.itemId,
				class = select(6, GetItemInfo(button.itemId)) or "",
				subclass = select(7, GetItemInfo(button.itemId)) or ""
			}
			local isTransmog = self:IsTransmogItem(slotData)
			self:ShowTransmogIndicators(button, isTransmog)
		end
	end
end

function filter:GetFilterOptions()
	return {
		transmogOwnCategory = {
			name = "Group Transmog in own category",
			desc = "If enabled, transmog items will appear in their own 'Transmog' category. If disabled, they will appear in their normal categories (Weapons, Armor, etc.) but keep the transmog icon.",
			type = 'toggle',
			order = 10,
			get = function() return self.db.profile.transmogOwnCategory end,
			set = function(_, value) 
				self.db.profile.transmogOwnCategory = value
				addon:UpdateFilters()
				-- Force complete update
				addon:SendMessage('AdiBags_FiltersChanged', true)
			end,
		},
		transmogIndicatorMode = {
			name = "Transmog indicator display",
			desc = "Choose how to display transmog indicators on uncollected transmog items.",
			type = 'select',
			order = 15,
			values = {
				overlay = "Spinning overlay only",
				letter = "Letter 'T' only",
				both = "Both overlay and letter"
			},
			get = function() return self.db.profile.transmogIndicatorMode end,
			set = function(_, value)
				self.db.profile.transmogIndicatorMode = value
				self:UpdateAllTransmogIndicators()
			end,
		},
		transmogOverlayColor = {
			name = "Transmog overlay color",
			desc = "Choose the color for the transmog overlay that appears on uncollected transmog items.",
			type = 'color',
			hasAlpha = true,
			order = 20,
			get = function() 
				local color = self.db.profile.transmogOverlayColor
				return color.r, color.g, color.b, color.a
			end,
			set = function(_, r, g, b, a) 
				self.db.profile.transmogOverlayColor = { r = r, g = g, b = b, a = a }
				self:UpdateAllTransmogOverlayColors()
			end,
			disabled = function()
				local mode = self.db.profile.transmogIndicatorMode
				return mode == "letter" -- Disable if only letter is shown
			end,
		},
	}, addon:GetOptionHandler(self, true)
end
