--[[
	sRaidFrames Group Filter (WoW: Forever Edition)
	Original Authors: Saroz, Nevcairiel, Stolenlegacy
	WoW: Forever Port & Modernization: Elunia-Moonshadow
	License: GNU General Public License v2.0 (GPLv2) — see LICENSE.txt
]]
local L = LibStub("AceLocale-3.0"):GetLocale("sRaidFrames")
local LGIST = LibStub:GetLibrary("LibGroupInSpecT-1.1", true) or LibStub:GetLibrary("LibGroupInSpecT-1.0", true)

local sRaidFrames = sRaidFrames

local addonName, NS = ...
local privateFuncs = NS.funcs
local IsInCombat = privateFuncs.IsInCombat

local table_removeByValue

function sRaidFrames:RegisterGroupSetup(name, force)
	if type(name) ~= "string" then return end
	name = name:match("^%s*(.-)%s*$")
	if not name or name == "" then return end
	if self.opt.GroupSetups[name] and not force then
		return
	end
	self.opt.GroupSetups[name] = {}
	self:chatUpdateFilterMenu()
end

function sRaidFrames:GetGroupSetup(name)
	return self.opt.GroupSetups[name]
end

function sRaidFrames:RenameGroupSetup(old, new)
	if type(new) == "string" then
		new = new:match("^%s*(.-)%s*$")
	end
	if not old or not self.opt.GroupSetups[old] then
		return nil
	end
	if not new or new == "" or new == old or self.opt.GroupSetups[new] then
		return self.opt.GroupSetups[old]
	end
	self.opt.GroupSetups[new] = self.opt.GroupSetups[old]
	self.opt.GroupSetups[old] = nil
	if self.opt.GroupSetup == old then
		self.opt.GroupSetup = new
	end
	
	if self.opt.Positions then
		self.opt.Positions[new] = self.opt.Positions[old]
		self.opt.Positions[old] = nil
	end
	if self.opt.Growth then
		self.opt.Growth[new] = self.opt.Growth[old]
		self.opt.Growth[old] = nil
	end

	self:chatUpdateFilterMenu()
	return self.opt.GroupSetups[new]
end

function sRaidFrames:DefaultGroupSetups()
	local byGroup = self:GetGroupSetup(L["By group"])
	if not byGroup or (#byGroup == 1 and byGroup[1].attributes and byGroup[1].attributes.groupFilter == "1") then
		self:RegisterGroupSetup(L["By group"], true)
		self:CreateGroupFilter(L["By group"], 1, L["Group 1"], {["groupFilter"] = "1"}, true)
		self:CreateGroupFilter(L["By group"], 2, L["Group 2"], {["groupFilter"] = "2"}, true)
		self:CreateGroupFilter(L["By group"], 3, L["Group 3"], {["groupFilter"] = "3"}, true)
		self:CreateGroupFilter(L["By group"], 4, L["Group 4"], {["groupFilter"] = "4"}, true)
		self:CreateGroupFilter(L["By group"], 5, L["Group 5"], {["groupFilter"] = "5"}, true)
		self:CreateGroupFilter(L["By group"], 6, L["Group 6"], {["groupFilter"] = "6"}, true)
		self:CreateGroupFilter(L["By group"], 7, L["Group 7"], {["groupFilter"] = "7"}, true)
		self:CreateGroupFilter(L["By group"], 8, L["Group 8"], {["groupFilter"] = "8"}, true)
	end

	local byClass = self:GetGroupSetup(L["By class"])
	if not byClass or (#byClass == 1 and byClass[1].attributes and byClass[1].attributes.groupFilter == "WARRIOR") then
		self:RegisterGroupSetup(L["By class"], true)
		self:CreateGroupFilter(L["By class"], 1, L["Warriors"], {["groupFilter"] = "WARRIOR"}, true)
		self:CreateGroupFilter(L["By class"], 2, L["Mages"], {["groupFilter"] = "MAGE"}, true)
		self:CreateGroupFilter(L["By class"], 3, L["Paladins"], {["groupFilter"] = "PALADIN"}, true)
		self:CreateGroupFilter(L["By class"], 4, L["Druids"], {["groupFilter"] = "DRUID"}, true)
		self:CreateGroupFilter(L["By class"], 5, L["Hunters"], {["groupFilter"] = "HUNTER"}, true)
		self:CreateGroupFilter(L["By class"], 6, L["Rogues"], {["groupFilter"] = "ROGUE"}, true)
		self:CreateGroupFilter(L["By class"], 7, L["Warlocks"], {["groupFilter"] = "WARLOCK"}, true)
		self:CreateGroupFilter(L["By class"], 8, L["Priests"], {["groupFilter"] = "PRIEST"}, true)
		self:CreateGroupFilter(L["By class"], 9, L["Shamans"], {["groupFilter"] = "SHAMAN"}, true)
		self:CreateGroupFilter(L["By class"], 10, L["Death Knights"], {["groupFilter"] = "DEATHKNIGHT"}, true)
		self:CreateGroupFilter(L["By class"], 11, L["Monks"], {["groupFilter"] = "MONK"}, true)
	end

	if not self:GetGroupSetup(L["By role"]) then
		self:RegisterGroupSetup(L["By role"])
		self:CreateGroupFilter(L["By role"], 1, L["Tanks"], {["groupFilter"] = "WARRIOR,DEATHKNIGHT,PALADIN,MONK,DRUID"}, true)
		self:CreateGroupFilter(L["By role"], 2, L["Melee DPS"], {["groupFilter"] = "ROGUE,WARRIOR,DEATHKNIGHT,PALADIN,MONK,SHAMAN,DRUID"}, true)
		self:CreateGroupFilter(L["By role"], 3, L["Range DPS"], {["groupFilter"] = "MAGE,WARLOCK,HUNTER,PRIEST,DRUID,SHAMAN"}, true)
		self:CreateGroupFilter(L["By role"], 4, L["Healers"], {["groupFilter"] = "PALADIN,MONK,PRIEST,SHAMAN,DRUID"}, true)
	end

	self:chatUpdateFilterMenu()
	if self.enabled then
		self:CreateFrames()
	end
end

function sRaidFrames:DeleteGroupSetup(name)
	self.opt.GroupSetups[name] = nil
	if self.opt.Positions then
		self.opt.Positions[name] = nil
	end
	if self.opt.Growth then
		self.opt.Growth[name] = nil
	end
	self:chatUpdateFilterMenu()
end

function sRaidFrames:GetGroupSetupFilter(name, group)
	return self.opt.GroupSetups[name][group]
end

function sRaidFrames:GetCurrentGroupSetup()
	local setup = self:GetGroupSetup(self.opt.GroupSetup)
	if not setup and self.opt.GroupSetups then
		local fallback = L["By group"]
		setup = self:GetGroupSetup(fallback)
		if setup then
			self.opt.GroupSetup = fallback
		end
	end
	return setup
end

function sRaidFrames:CreateGroupFilter(name, id, caption, attributes, noRebuild)
	self:UpdateGroupFilter(name, id, {["caption"] = caption, ["attributes"] = attributes}, noRebuild)
end

function sRaidFrames:UpdateGroupFilter(name, id, data, noRebuild)
	if not data.attributes["sortMethod"] then
		data.attributes["sortMethod"] = "NAME"
	end
	if not data.attributes["sortDir"] then
		data.attributes["sortDir"] = "DESC"
	end

	self.opt.GroupSetups[name][id] = data
	if not noRebuild then
		self:chatUpdateFilterMenu()
		self:CreateFrames()
	end
end

function sRaidFrames:DeleteGroupFilter(name, id)
	if not self.opt.GroupSetups[name] then return end
	tremove(self.opt.GroupSetups[name], id)
	if self.opt.Growth and self.opt.Growth[name] then
		tremove(self.opt.Growth[name], id)
	end
	if self.opt.Positions and self.opt.Positions[name] then
		tremove(self.opt.Positions[name], id)
	end
	self:chatUpdateFilterMenu()
	self:CreateFrames()
end

function sRaidFrames:SetCurrentGroupSetup(name)
	self.opt.GroupSetup = name
	self:CreateFrames()
	self:Print(L["Current filter set is now '%s'"]:format(name))
	self:chatUpdateFilterMenu()
end

function sRaidFrames:GetAllGroupFilters()
	return self.opt.GroupSetups
end

function sRaidFrames:chatUpdateFilterMenu()
	self.options.args.sets.args = {
		reset = {
			name = L["Reset to default"],
			type = "execute",
			desc = L["Reset to default sets"],
			func = function()
				self.opt.GroupSetups = {}
				self.opt.GroupSetup = L["By group"]
				self:DefaultGroupSetups()
			end,
			order = 300,
		},
		add = {
			name = L["Add new set"],
			type = "input",
			desc = L["Add a new set of frames"],
			usage = L["<Name>"],
			get = false,
			set = function(info, value)
				self:RegisterGroupSetup(value)
				end,
			order = 200,
		},
	}

	local sortedNames = {}
	for name in pairs(self:GetAllGroupFilters()) do
		table.insert(sortedNames, name)
	end
	table.sort(sortedNames)

	local i = 0
	for _, name in ipairs(sortedNames) do
		i = i + 1
		if not sRaidFrames.opt.Growth[name] then sRaidFrames.opt.Growth[name] = {}; end
		self.options.args.sets.args["set".. i] = {
			type = 'group',
			name = L["Set: "] .. name .. ((name == self.opt.GroupSetup) and L[" |cff00ff00[Active]|r "] or ""),
			desc = name,
			args = {},
			order = 100,
			childGroups = "select",
		}

		if name ~= self.opt.GroupSetup then
			self.options.args.sets.args["set".. i].args.use = {
				type = 'execute',
				name = L["|cff00ff00Activate this set!"],
				desc = name,
				func = function()
									self:SetCurrentGroupSetup(name)
									self:chatUpdateFilterMenu()
							 end,
				order = 1,
			}

			self.options.args.sets.args["set".. i].args.delete = {
				type = 'execute',
				name = L["|cffff0000Delete this set"],
				desc = name,
				func = function()
									self:DeleteGroupSetup(name)
							 end,
				order = 300,
			}
		end

		self.options.args.sets.args["set".. i].args.rename = {
			type = 'input',
			name = L["Rename this set"],
			desc = name,
			get = function()
							return name
						end,
			set = function(info, value)
							self:RenameGroupSetup(name, value)
						end,
			usage = L["<Name>"],
			order = 2,
		}

		self.options.args.sets.args["set".. i].args.add = {
			type = 'input',
			name = L["Add new frame"],
			desc = L["Add a new frame with the title entered here"],
			usage = L["<Name>"],
			get = false,
			set = function(info, value)
							self:CreateGroupFilter(name, (#self:GetGroupSetup(name)+1), value, {})
						end,
			order = 200,
		}

		for id, data in pairs(self:GetGroupSetup(name)) do
			self.options.args.sets.args["set".. i].args["frame".. id] = {
				type = 'group',
				name = L["Frame #"].. id .. " (".. data.caption ..")",
				desc = L["Frame "].. id,
				args = {},
			}

			self.options.args.sets.args["set".. i].args["frame".. id].args.caption = {
				type = 'input',
				name = L["Caption"],
				desc = L["Caption"],
				usage = L["<Caption>"],
				get = function()
								return data.caption
							end,
				set = function(info, value)
					data.caption = value
					self:UpdateGroupFilter(name, id, data)
				end
			}
			self.options.args.sets.args["set".. i].args["frame".. id].args.growth = {
				type = 'select',
				name = L["Growth"],
				desc = L["Set the growth of this group"],
				get = function()
					return sRaidFrames.opt.Growth[name][id] or "default"
				end,
				set = function(info, value)
					sRaidFrames.opt.Growth[name][id] = value
					sRaidFrames:SetGrowth()
				end,
				values = {["default"] = L["Default"], ["up"] = L["Up"], ["down"] = L["Down"], ["left"] = L["Left"], ["right"] = L["Right"]},
				disabled = IsInCombat,
			}
			self.options.args.sets.args["set".. i].args["frame".. id].args.hide = {
				type = 'toggle',
				name = L["Hide frame"],
				desc = L["Hide this frame from this filter"],
				order = 250,
				get = function() return data.hidden end,
				set = function(info, value)
								data.hidden = value
								self:SetGroupFilters()
							end
			}

			self.options.args.sets.args["set".. i].args["frame".. id].args.remove = {
				type = 'execute',
				name = L["|cffff0000Remove frame|r"],
				desc = L["Remove this frame from this filter"],
				order = 300,
				func = function()
								self:DeleteGroupFilter(name, id)
								self:chatUpdateFilterMenu()
								self:SetGroupFilters()
							end,
				confirm = true,
			}
			
			self.options.args.sets.args["set"..i].args["frame"..id].args.coords = {
				name = L["Coordinates"],
				desc = L["Manually modify this frame's coordinates"],
				order = 350,
				dialogInline = true,
				type = "group",
				hidden = function() return not self.opt.advanced end,
				args = {
					x = {
						name = "X",
						type = "input",
						desc = function() return self.opt.Positions[name] and self.opt.Positions[name][id] and "" or L["Placement data is only available after the set was loaded for the first time"] end,
						order = 1,
						get = function() return self.opt.Positions[name] and self.opt.Positions[name][id] and tostring(self.opt.Positions[name][id].x) or "" end,
						set = function(info, value) if self.opt.Positions[name] and self.opt.Positions[name][id] then self.opt.Positions[name][id].x = tonumber(value); self:RestorePosition(); end end,
					},
					y = {
						name = "Y",
						type = "input",
						desc = function() return self.opt.Positions[name] and self.opt.Positions[name][id] and "" or L["Placement data is only available after the set was loaded for the first time"] end,
						order = 2,
						get = function() return self.opt.Positions[name] and self.opt.Positions[name][id] and tostring(self.opt.Positions[name][id].y) or "" end,
						set = function(info, value) if self.opt.Positions[name] and self.opt.Positions[name][id] then self.opt.Positions[name][id].y = tonumber(value); self:RestorePosition(); end end,
					},
				},
			}




			self.options.args.sets.args["set".. i].args["frame".. id].args.sortmethod = {
				type = 'select',
				name = L["Sort method"],
				desc = L["Select which method to use for sorting"],
				values = {
					["NAME"] = L["By player name"],
					["INDEX"] = L["By position in group"],
				},
				get = function()
								return data.attributes.sortMethod
							end,
				set = function(info, value)
								data.attributes.sortMethod = value
								data.customSort = true
								self:UpdateGroupFilter(name, id, data)
							end,

			}


			self.options.args.sets.args["set".. i].args["frame".. id].args.sortdirection = {
				type = 'select',
				name = L["Sort direction"],
				desc = L["Select in which direction to sort players"],
				values = {
					["DESC"] = L["Descending"],
					["ASC"] = L["Ascending"],
				},
				get = function()
								return data.attributes.sortDir
							end,
				set = function(info, value)
								data.attributes.sortDir = value
								data.customSort = true
								self:UpdateGroupFilter(name, id, data)
							end,
			}

			self.options.args.sets.args["set".. i].args["frame".. id].args.strictfilter = {
				type = 'toggle',
				name = L["Strict filtering"],
				desc = L["If set, characters must match both a group and a class from the list"],
				get = function()
								return data.attributes.strictFiltering or false
							end,
				set = function(info, value)
								data.attributes.strictFiltering = value
								self:UpdateGroupFilter(name, id, data)
							end,
				order = 200,
			}

			self.options.args.sets.args["set".. i].args["frame".. id].args.classes = {
				type = 'multiselect',
				name = L["Classes"],
				desc = L["Classes contained in this frame"],
				values = {
					["WARRIOR"] = L["Warriors"],
					["PALADIN"] = L["Paladins"],
					["DEATHKNIGHT"] = L["Death Knights"],
					["SHAMAN"] = L["Shamans"],
					["PRIEST"] = L["Priests"],
					["ROGUE"] = L["Rogues"],
					["HUNTER"] = L["Hunters"],
					["MAGE"] = L["Mages"],
					["WARLOCK"] = L["Warlocks"],
					["DRUID"] = L["Druids"],
					["MONK"] = L["Monks"],
				},
				get = function(info, key)
								local groupFilter = { strsplit(",", data.attributes.groupFilter or "") }
								for _, _class in pairs(groupFilter) do
									if tostring(key) == _class then
											return true
									end
								end
								return false
							end,
				set = function(info, key, value)
								local groupFilter = data.attributes.groupFilter or ""
								groupFilter = groupFilter:len() >0 and {strsplit(",", groupFilter)} or {}

								if value then
									table.insert(groupFilter, tostring(key))
								else
									groupFilter = table_removeByValue(groupFilter, tostring(key))
								end

								data.attributes.groupFilter = #groupFilter > 0 and table.concat(groupFilter, ",") or false
								self:UpdateGroupFilter(name, id, data)
							end,
			}

			self.options.args.sets.args["set".. i].args["frame".. id].args.groups = {
				type = 'multiselect',
				name = L["Groups"],
				desc = L["Groups contained in this frame"],
				values = {
					["1"] = L["Group %d"]:format(1),
					["2"] = L["Group %d"]:format(2),
					["3"] = L["Group %d"]:format(3),
					["4"] = L["Group %d"]:format(4),
					["5"] = L["Group %d"]:format(5),
					["6"] = L["Group %d"]:format(6),
					["7"] = L["Group %d"]:format(7),
					["8"] = L["Group %d"]:format(8),
				},
				get = function(info, key)
								local groupFilter = { strsplit(",", data.attributes.groupFilter or "") }
								for _, _group in pairs(groupFilter) do
									if tostring(key) == _group then
											return true
									end
								end
								return false
							end,
				set = function(info, key, value)
								local groupFilter = data.attributes.groupFilter or ""
								groupFilter = groupFilter:len() >0 and {strsplit(",", groupFilter)} or {}

								if value then
									table.insert(groupFilter, tostring(key))
								else
									groupFilter = table_removeByValue(groupFilter, tostring(key))
								end

								data.attributes.groupFilter = #groupFilter > 0 and table.concat(groupFilter, ",") or false
								self:UpdateGroupFilter(name, id, data)
							 end,
			}
			self.options.args.sets.args["set".. i].args["frame".. id].args.roles = {
				type = 'multiselect',
				name = L["Roles"],
				desc = L["Roles contained in this frame"],
				values = {
					["MAINTANK"] = L["Main tanks"],
					["MAINASSIST"] = L["Main assists"],
				},
				get = function(info, key)
								local groupFilter = { strsplit(",", data.attributes.groupFilter or "") }
								for _, _class in pairs(groupFilter) do
									if tostring(key) == _class then
											return true
									end
								end
								return false
							end,
				set = function(info, key, value)
								local groupFilter = data.attributes.groupFilter or ""
								groupFilter = groupFilter:len() >0 and {strsplit(",", groupFilter)} or {}

								if value then
									table.insert(groupFilter, tostring(key))
								else
									groupFilter = table_removeByValue(groupFilter, tostring(key))
								end

								data.attributes.groupFilter = #groupFilter > 0 and table.concat(groupFilter, ",") or false
								self:UpdateGroupFilter(name, id, data)
							end,
			}
			self.options.args.sets.args["set".. i].args["frame".. id].args.magicroles = {
				type = 'multiselect',
				name = L["Roles by spec"],
				desc = L["Roles contained in this frame, as detected by the current spec"],
				disabled = not LGIST,
				values = {
					["tank"] = L["Tanks"],
					["caster"] = L["Range DPS"],
					["melee"] = L["Melee DPS"],
					["healer"] = L["Healers"],
					["unknown"] = L["Unknown"],
				},
				get = function(info, key)
								local magicRoles = { strsplit(",", data.magicRoles or "") }
								for _, _role in pairs(magicRoles) do
									if tostring(key) == _role then
											return true
									end
								end
								return false
							end,
				set = function(info, key, value)
								local magicRoles = data.magicRoles or ""
								magicRoles = magicRoles:len() >0 and {strsplit(",", magicRoles)} or {}

								if value then
									table.insert(magicRoles, tostring(key))
								else
									magicRoles = table_removeByValue(magicRoles, tostring(key))
								end

								data.magicRoles = #magicRoles > 0 and table.concat(magicRoles, ",") or false
								self:UpdateGroupFilter(name, id, data)
							end,
			}
		end -- End For loop of frames
	end -- End For loop of groups
end -- End Function

table_removeByValue = function(tbl, value)
	for i = #tbl, 1, -1 do
		if tbl[i] == value then
			table.remove(tbl, i)
		end
	end
	return tbl
end
