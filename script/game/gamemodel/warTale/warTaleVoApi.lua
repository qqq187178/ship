require "luascript/script/game/gamemodel/warTale/warTaleVo"
require "luascript/script/config/gameconfig/warTaleCfg"

warTaleVoApi={
	refreshTime = 0,
	totalValueS = {},
	quaNum = 4,
	valueKTb = {"dmg","life","critical","decritical","accurate","avoid","arp","armor"},
	valueKTb2 = {"attack","dmg_s","tankAdd","jianjicheAdd","huopaoAdd","huojiancheAdd"},
	valueKTb3 = {"dmg_reduce","deldmg_s","tankSub","jianjicheSub","huopaoSub","huojiancheSub"},
	valueTTb = {getlocal("tankAtk"), getlocal("tankBlood"), getlocal("help5_t2_t14"), getlocal("help5_t2_t15"), getlocal("help5_t2_t12"), getlocal("help5_t2_t13"), getlocal("superEquip_attUp_arp"), getlocal("superEquip_attUp_armor")},
	initFlag = nil
}

function warTaleVoApi:dispose()
	self.vo = nil
	self.totalValueS = {}
	self.carCfg = nil
	self.showCarList = nil
	self.initFlag = nil
end

function warTaleVoApi:getInitFlag()
	return self.initFlag
end

function warTaleVoApi:getCfg(key)
	if key then
		return warTaleCfg[key]
	else
		return warTaleCfg
	end
end

-- 获取技能图标
function warTaleVoApi:getSkillIcon(parent, pos, key, iconSize, zOrder)
	local icon, bg
	local iconStr = "warTale_subTaleSkill_"..key..".png"
	local bgStr = "iconBg_blue.png"

	bg = G_addSp(parent, pos, "iconBg_blue.png", {anchorCcp=ccp(0.5,0.5),childNum=zOrder})
	icon = G_addSp(parent, pos, iconStr, {anchorCcp=ccp(0.5,0.5),childNum=zOrder+1})

	if iconSize then
		bg:setScale(iconSize/G_getW(bg))
		icon:setScale(iconSize/G_getW(icon))
	end
	return icon, bg
end

function warTaleVoApi:getCarCfg()
	if self.carCfg == nil then
		self.carCfg = {}
		local cfg = self:getCfg()
		for k, v in pairs(cfg.car) do
			local temp = {}
			for i = 1, 10, 1 do
				temp[i] = {}
			end
			for kk, vv in pairs(v) do
				vv.index = kk
				table.insert(temp[vv.qua],vv)
			end
			self.carCfg[k] = temp
		end
	end
	return self.carCfg
end

function warTaleVoApi:getQuaNum()
	return self.quaNum
end

function warTaleVoApi:getValueKTb()
	return self.valueKTb
end

function warTaleVoApi:getValueKTb2()
	return self.valueKTb2
end

function warTaleVoApi:getValueKTb3()
	return self.valueKTb3
end

function warTaleVoApi:getValueTextTb()
	return self.valueTTb
end

-- 判断某子传记下是不是有可以用激活的条目
function warTaleVoApi:hasCanUnlockItem(subIdx)
	local quaNum = self:getQuaNum()
	local canUnlock = false
	for i = 1, quaNum, 1 do
		local cardList = self:getCarList(subIdx, i)
		if #cardList > 0 then
			for k, v in pairs(cardList) do
				if v and v.canUnlock == true then
					canUnlock = true
					do break end
				end
			end
		end
		if canUnlock == true then
			do break end
		end
	end
	return canUnlock
end

function warTaleVoApi:refreshCarList(subIdx,qua)
	local carCfg = warTaleVoApi:getCarCfg()
	if self.showCarList == nil then
		self.showCarList = {}
	end
	if self.showCarList[subIdx] == nil then
		self.showCarList[subIdx] = {}
	end
	local temp1 = {}
	local temp2 = {}
	local temp3 = {}
	for k, v in pairs(carCfg[subIdx][qua]) do
		local carState = warTaleVoApi:getCarCanUnlock(subIdx,v.index)
		if warTaleVoApi:getCarIsUnlocked(subIdx,v.index) == true then
		elseif carState == 1 then
			v.needWN = false
			v.canUnlock = true
			table.insert(temp1,v)
		elseif carState == 2 then
			v.needWN = true
			v.canUnlock = true
			table.insert(temp2,v)
		else
			v.needWN = false
			v.canUnlock = false
			table.insert(temp3,v)
		end
	end
	for k, v in pairs(temp2) do
		table.insert(temp1,v)
	end
	for k, v in pairs(temp3) do
		table.insert(temp1,v)
	end
	self.showCarList[subIdx][qua] = temp1
end

function warTaleVoApi:getCarList(subIdx,qua)
	if self.showCarList == nil or self.showCarList[subIdx] == nil or self.showCarList[subIdx][qua] == nil then
		self:refreshCarList(subIdx,qua)
	end
	return self.showCarList[subIdx][qua]
end

function warTaleVoApi:removeCarList(subIdx,qua,idx)
	if self.showCarList == nil or self.showCarList[subIdx] == nil or self.showCarList[subIdx][qua] == nil then
		return
	end
	table.remove(self.showCarList[subIdx][qua], idx)
end

-- 开关
function warTaleVoApi:checkSwitchOpen()
	return G_checkSwitchOpen("warTaleSwitch")
end

function warTaleVoApi:isOpen()
	if self:checkSwitchOpen() == true and playerVoApi:getPlayerLevel() >= self:getCfg().lv then
        return true
    end
    return false
end

function warTaleVoApi:getVo()
	if self.vo == nil then
		self.vo = warTaleVo:new()
	end
	do return self.vo end
	
	if G_isToday(self.refreshTime) == true then
		return self.vo
	else
		local function callFunc()
			self.vo = nil
			self.vo = warTaleVo:new()
		end
		self:refreshData(callFunc)
	end
	return self.vo
end

function warTaleVoApi:updateData(data)
	if self.vo == nil then
		self.vo = warTaleVo:new()
	end
    self.vo:updateData(data)
	self.initFlag = true
	self.refreshTime = base.serverTime
end

function warTaleVoApi:updateRankData(data)
	if self.vo == nil then
		self.vo = warTaleVo:new()
	end
    self.vo:updateRankData(data)
end

function warTaleVoApi:getSkillDescParam(skillName,skillLevel)
	if skillLevel == nil then
		skillLevel = self:getSkillLv(skillName) or 1
	end
	local param
	if skillLevel > #self:getCfg().skill[skillName] then
		skillLevel = #self:getCfg().skill[skillName]
	end
	if skillLevel < 1 then
		return {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
	end
	local skillCfg = self:getCfg().skill[skillName][skillLevel]
	if skillName == "da" or skillName == "dc" then
		param = {skillCfg.val*100}
	elseif skillName == "de" or skillName == "dg" then
		param = {skillCfg.val}
	elseif skillName == "db" then
		param = {skillCfg.v[1]*100,skillCfg.v[2]*100}
	elseif skillName == "dd" then
		param = {skillCfg.v[1]*10000,skillCfg.v[2]*100}
	elseif skillName == "df" or skillName == "dh" then
		param = {skillCfg.v[1]*100,skillCfg.v[2]*100,skillCfg.v[3]*100}
	end
	return param
end

-- 判断某种传记是不是有可以用领取的传记奖励
function warTaleVoApi:checkHasSubTaleR(taleType)
	local hasR = false
	local cfg = self:getCfg()
	local vo = self:getVo()

	local canGetRewardIndex = 0
	for k, v in pairs(cfg.Det[taleType]) do
		if v.need <= self:getSubScore(taleType) then
			canGetRewardIndex = k
		end
	end
	if canGetRewardIndex > vo.subRewardTb[taleType] then
		hasR = true
	end

	return hasR
end

function warTaleVoApi:getCardName(cardId)
    local cfg = self:getCfg()
    local param = nil
    if cardId == "c0000" then
        return getlocal("warTale_cardName2")
    end
    if cfg.ca[cardId].type == 1 then
        param = getlocal(tankCfg[cfg.ca[cardId].pic].name)
    elseif cfg.ca[cardId].type == 2 then
		if heroListCfg[cfg.ca[cardId].pic] then
			param = getlocal(heroListCfg[cfg.ca[cardId].pic].heroName)
		else
			param = cfg.ca[cardId].pic
		end
	elseif cfg.ca[cardId].type == 3 then
        param = getlocal("plane_name_"..cfg.ca[cardId].pic)
    elseif cfg.ca[cardId].type == 4 then
		param = warAirShipVoApi:getAirShipName(cfg.ca[cardId].pic)
	elseif cfg.ca[cardId].type == 5 then
		param = getlocal("airship_skill_name_"..cfg.ca[cardId].pic)
    elseif cfg.ca[cardId].type == 6 then
        param = getlocal("aitroops_name_"..cfg.ca[cardId].pic)
	elseif cfg.ca[cardId].type == 7 then
        param = getlocal("superEquip_name_"..cfg.ca[cardId].pic)
	elseif cfg.ca[cardId].type == 8 then
		param = getlocal("alienWeapon_name_"..cfg.ca[cardId].pic)
    end
	if param == nil or param == "" then
		param = "?"
	end
	return param
end

function warTaleVoApi:getCardPic(cardId)
    local cfg = self:getCfg()
    local result = "warTale_cardPic_"..cardId..".png"
	return result
end

-- 判断关卡奖励是不是领完了
function warTaleVoApi:getRewardAllGetFlag(stageIdx)
	local allGetFlag = false
	if stageIdx then
		local rNum = 0
		local curStage = self:getStageInfo(stageIdx)
		local rewardTb = {}
		local reward = self:getRewardInfoByStageIdx(stageIdx)
		for k,v in pairs(reward) do
			rNum = rNum + 1
		end

		if curStage and curStage[1] and curStage[1] == 2 then -- 完美通关了
			allGetFlag = true
			local rewardStatus = curStage[3]
			for i = 1, rNum, 1 do
				if rewardStatus[i] == 0 then -- 没领
					allGetFlag = false
					do break end
				end

			end
		end

	end
	return allGetFlag
end

function warTaleVoApi:getItemPicAndBg(cardId)
	local cfg = self:getCfg()
	local pic = self:getCardPic(cardId)
    local bgPic = "iconBg_blue.png"
	-- cardId == "c0000" and "warTale_prop_c0000.png" or "warTale_prop_c"..(cfg.ca[cardId].qua)..".png"
	local quality = cfg.ca[cardId].qua
	if quality == 2 then
		bgPic = "iconBg_blue.png"
	elseif quality == 3 then
		bgPic = "iconBg_purple.png"
	elseif quality == 4 then
		bgPic = "iconBg_orange.png"
	end
	return pic, bgPic
end

function warTaleVoApi:getCardIcon(cardId,callback,isSpecial, isGray, isNoBg)
	local function touch()
        if callback then
            callback()
        end
    end
    local cfg = self:getCfg()
    local pic = self:getCardPic(cardId)
	local quality = cfg.ca[cardId].qua
	local icon
    if pic then
		local cardBgPic = "warTale_prop_c"..quality..".png"
		if isGray and isGray == true then
			icon = GraySprite:createWithSpriteFrameName(cardBgPic)
		else
			icon = LuaCCSprite:createWithSpriteFrameName(cardBgPic, touch)
		end
		if cardId ~= "c0000" then
			G_addSp(icon, getCenterPoint(icon), pic, {anchorCcp=ccp(0.5,0.5),childNum=1})
		else
			icon = LuaCCSprite:createWithSpriteFrameName("warTale_prop_c0000.png", touch)
		end
    end
    return icon
end

function warTaleVoApi:getDrawCardIcon(cardId)
    local cfg = self:getCfg()
    local pic = "warTale_dc_"..cardId..".png"
	local pQuality = (tonumber(string.sub(cardId,3,3))+1)
    local bgPic = "iconBg_blue.png"
	if pQuality == 3 then
		bgPic = "iconBg_purple.png"
	elseif pQuality == 4 then
		bgPic = "iconBg_orange.png"
	end
    return pic, bgPic
end

function warTaleVoApi:showLevelDialog(layerNum, preDialog, closeCallFunc)
	if self:isOpen() == true then
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self:updateData(sData.data)
                require "luascript/script/game/scene/gamedialog/warTale/warTaleLevelDialog"
                local td = warTaleLevelDialog:new(layerNum, nil, nil, preDialog, closeCallFunc)
                local tbArr = {}
                local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warTale_level_lb2"), true, layerNum)
                sceneGame:addChild(dialog, layerNum)
            end
        end	
        socketHelper:warTaleStageCfg(socketCallback)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("backstage180"),28)
    end
end

function warTaleVoApi:showMainDialog(layerNum)
	if self:isOpen() == true then
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self:updateData(sData.data)
                require "luascript/script/game/scene/gamedialog/warTale/warTaleDialog"
                local td = warTaleDialog:new()
                local tbArr = {}
                local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warTale_title"), true, layerNum)
                sceneGame:addChild(dialog, layerNum)
            end
        end
        socketHelper:warTaleRefresh(socketCallback)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("backstage180"),28)
    end
end

function warTaleVoApi:showFilterDialog(layerNum,taleType,callFun)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = ""
    params.width = 498
    params.height = 604

    params.dataTb = {}
	params.dataTb.sureCallFun = callFun
	params.dataTb.taleType = taleType

    require "luascript/script/game/scene/gamedialog/warTale/warTaleFilterSD"
    local td = warTaleFilterSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

--训练营奖励
function warTaleVoApi:showLevelPassReward(layerNum , stageIdx )
	require "luascript/script/game/scene/gamedialog/warTale/warTaleLevelPassAwardSD"
    local td=warTaleLevelPassAwardSD:new(stageIdx)
    local initData = {layerNum = layerNum, titleStr = getlocal("ac_ryml_tab1"), width = 498, height = 604}
    td:init(initData)
end

-- buff展示界面 buffData={att=***, tankBuff=***}
function warTaleVoApi:showBuffSD(layerNum, buffData, titleStr)
	require "luascript/script/game/scene/gamedialog/warTale/warTaleLevelBuffSD"
    local td=warTaleLevelBuffSD:new(buffData)
    local initData = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 684}
    td:init(initData)
end

function warTaleVoApi:showSubTaleAwardDialog(layerNum,taleType,callBack,needRefresh)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = ""
    params.width = 498
    params.height = 604

    params.dataTb = {}
	params.dataTb.taleType = taleType

    require "luascript/script/game/scene/gamedialog/warTale/warTaleSubTaleAwardSD"
    local td = warTaleSubTaleAwardSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, noTouch=true, dataTb=params.dataTb}
	local vo = self:getVo()
    local cfg = self:getCfg()
	local canGetReward = 0
	for k, v in pairs(cfg.Det[taleType]) do
		if v.need <= self:getSubScore(taleType) then
			canGetReward = k
		end
	end
	if canGetReward > vo.subRewardTb[taleType] then
		local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self:updateData(sData.data)
				FormatItem2(sData.data.reward,true,true)
                td:init(initData)
				-- if needRefresh == true then
					callBack()
					-- for i = 1, self:getQuaNum(), 1 do
					-- 	self:refreshCarList(taleType,i)
					-- end
				-- end
            end
        end	
        socketHelper:warTaleSbReward(taleType,canGetReward,socketCallback)
	else
		if needRefresh == true then
			callBack()
			-- for i = 1, self:getQuaNum(), 1 do
			-- 	self:refreshCarList(1,i)
			-- end
		end
		td:init(initData)
	end
end

function warTaleVoApi:showSubTaleDialog(idx,layerNum,closeCallBack)
	self:refreshCarList(idx,1)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = ""
    params.width = 640
    params.height = 980
	params.closeCallBack = closeCallBack

    params.dataTb = {}
    params.dataTb.taleType = idx

    require "luascript/script/game/scene/gamedialog/warTale/warTaleSubTaleSD"
    local td = warTaleSubTaleSD:new()
    local initData = {closeCallBack = params.closeCallBack,layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

function warTaleVoApi:showActiveDialog(idx,layerNum,taleType,callBack)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = ""
    params.width = 498
    params.height = 604
    params.closeCallBack = callBack

    params.dataTb = {}
    params.dataTb.skill = idx
	params.dataTb.taleType = taleType

    require "luascript/script/game/scene/gamedialog/warTale/warTaleActiveSD"
    local td = warTaleActiveSD:new()
    local initData = {closeCallBack = params.closeCallBack,layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

function warTaleVoApi:showZGShopDialog(layerNum,callBack)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = ""
    params.width = 581
    params.height = 835

    params.dataTb = {}
    params.dataTb.callBack = callBack

    require "luascript/script/game/scene/gamedialog/warTale/warTaleZGShopSD"
    local td = warTaleZGShopSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb, noTouch=true}
    td:init(initData)
end

function warTaleVoApi:showTvalueDialog(layerNum)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = ""
    params.width = 544
    params.height = 818

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/warTale/warTaleTVSD"
    local td = warTaleTVSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

function warTaleVoApi:showShopDialog(layerNum,tIdx)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
			self:updateData(sData.data)
			local params = {}
			params.layerNum = layerNum+1
			params.titleStr = getlocal("market")
			params.width = 570
			params.height = 820

			params.dataTb = {}

			require "luascript/script/game/scene/gamedialog/warTale/warTaleShopSD"
			local td = warTaleShopSD:new(tIdx or 1)
			local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb, noTouch=true}
			td:init(initData)
		end
	end	
	socketHelper:warTaleRefresh(socketCallback)
end

function warTaleVoApi:showLogDialog(layerNum)
	local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local params = {}
			params.layerNum = layerNum+1
			params.titleStr = getlocal("serverwar_point_record")
			params.width = 570
			params.height = 820

			params.dataTb = {}
			params.dataTb.logData = sData.data.log

			require "luascript/script/game/scene/gamedialog/warTale/warTaleLogSD"
			local td = warTaleLogSD:new()
			local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
			td:init(initData)
        end
    end	
    socketHelper:warTaleLog(socketCallback)
end

function warTaleVoApi:showStoreDialog(layerNum)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = getlocal("sample_build_name_10")
    params.width = 570
    params.height = 820

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/warTale/warTaleStoreSD"
    local td = warTaleStoreSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

function warTaleVoApi:showXylistDialog(layerNum,callBack)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = getlocal("ac_qyhd_xzjl")
    params.width = 570
    params.height = 820

    params.dataTb = {}
	params.dataTb.sureCallFun = callBack

    require "luascript/script/game/scene/gamedialog/warTale/warTaleXyListSD"
    local td = warTaleXyListSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

function warTaleVoApi:showStuDialog(layerNum,parent)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self:updateRankData(sData.data)

			local titleStr = getlocal("warTale_level_lb3")

			require "luascript/script/game/scene/gamedialog/warTale/warTaleStuDialog"
			local td = warTaleStuDialog:new(parent)
			local tbArr = {}
			local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, titleStr, true, layerNum)
			sceneGame:addChild(dialog, layerNum)

        end
    end	
    socketHelper:warTaleGetRank(socketCallback)
end

function warTaleVoApi:showYRankDialog(layerNum)
    local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("ac_xrdz_yestRank")
	params.width = 570
	params.height = 840

	params.dataTb = {}

	require "luascript/script/game/scene/gamedialog/warTale/warTaleYRankSD"
	local td = warTaleYRankSD:new()
	local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
	td:init(initData)
end

function warTaleVoApi:showRaidDialog(layerNum)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = getlocal("warTale_level_lb4")
    params.width = 570
    params.height = 440

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/warTale/warTaleRaidSD"
    local td = warTaleRaidSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

function warTaleVoApi:showRaidReward(reward,layerNum)
    local params = {}
    params.layerNum = layerNum+1
    params.titleStr = getlocal("play_result2")
    params.width = 570
    params.height = 840

    params.dataTb = {}
    params.dataTb.reward = reward

    require "luascript/script/game/scene/gamedialog/warTale/warTaleRaidRewardSD"
    local td = warTaleRaidRewardSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, dataTb=params.dataTb}
    td:init(initData)
end

function warTaleVoApi:getTotalScore()
	local vo = self:getVo()
    local cfg = self:getCfg()
	return vo.point
end

function warTaleVoApi:getCarIsUnlocked(taleIdx,carIdx)
	local vo = self:getVo()
    local cfg = self:getCfg()
	local isUnlock = false
	if vo.tree and vo.tree[taleIdx] then
		local treeInfo = vo.tree[taleIdx]
		for k, v in pairs(treeInfo) do
			if v == carIdx then
				isUnlock = true
				do break end
			end
		end
	end
	return isUnlock
end

function warTaleVoApi:getCarCanUnlock(taleIdx,carIdx)--0不可解锁，1可正常解锁，2可使用万能卡牌解锁
	local vo = self:getVo()
    local cfg = self:getCfg()
	local requireNum = 0
	local needTb = {}
	for k, v in pairs(cfg.car[taleIdx][carIdx].need) do
		if needTb[v] == nil then
			needTb[v] = 1
		else
			needTb[v] = needTb[v] + 1
		end
	end
	for k, v in pairs(needTb) do
		if vo.cards[k] == nil then
			requireNum = requireNum + v
		elseif vo.cards[k] < v then
			requireNum = requireNum + (v - vo.cards[k])
		end
	end
	if requireNum > 0 then
		if vo.cards["c0000"] and vo.cards["c0000"] >= requireNum then
			return 2
		else
			return 0
		end
	else
		return 1
	end
	return 0
end

function warTaleVoApi:getSubScore(taleIdx)
	local vo = self:getVo()
    local cfg = self:getCfg()
	local curScore = 0
	local totalScore = 0
	return vo.subPoint[taleIdx] or 0
end

function warTaleVoApi:getStatAddValueFromServer(noUseParam,attType)
	local attTypeTb = {"life","decritical","avoid","armor","arp","accurate","critical","dmg"}
	local vo = self:getVo()
    local cfg = self:getCfg()
	local curValue = vo.totalValue[attType] or 0 
	local totalValue = 0
	if self.totalValueS[attType] == nil then
		for k, v in pairs(cfg.car) do
			for kk, vv in pairs(v) do
				if vv.att[attType] and vv.att[attType] > 0 then
					totalValue = totalValue + vv.att[attType]
				end
			end
		end
		self.totalValueS[attType] = totalValue
	else
		totalValue = self.totalValueS[attType]
	end
	return {curValue,totalValue ~= 0 and curValue*100/totalValue or 100}--实际增加值，所占百分比(0~100)
end

-- 全局生效的属性信息
function warTaleVoApi:getSysBuff()
	local matchTb = {dmg='dmg',attack='dmg',life='maxhp',critical='crit',decritical='anticrit',avoid='evade',accurate='accuracy',armor='armor',arp='arp'}
	local attTypeTb = {"life","decritical","avoid","armor","arp","accurate","critical","dmg"}
	local buffTb = {}
	for i = 1, 8, 1 do
		local value = self:getStatAddValueFromServer(nil, attTypeTb[i])[1]
		local matchKey = matchTb[attTypeTb[i]]
		buffTb[matchKey] = value
	end
	return buffTb
end

function warTaleVoApi:getStatAddValueFromServer2(attType)
	local vo = self:getVo()
    local cfg = self:getCfg()
	local curValue = vo.totalValue[attType] or 0 
	return curValue
end

function warTaleVoApi:getShowPage()--ee
	return 1
end

function warTaleVoApi:getSkillLv(idx)
	local vo = self:getVo()
    local cfg = self:getCfg()
	if vo.skill and vo.skill[idx] then
		return vo.skill[idx]
	end
	return 0
end

function warTaleVoApi:getSkillMaxLv(idx)
	return #self:getCfg().skill[idx]
end

function warTaleVoApi:getOptDrawIsUnlocked()
	local vo = self:getVo()
    local cfg = self:getCfg()
	local needType = 1
	for k, v in pairs(cfg.Tree) do
		if v.un then
			for kk, vv in pairs(v.un) do
				if vv == "optionalLuckDraw" then
					needType = k
					if v.need <= self:getTotalScore() then
						return true
					end
				end
			end
		end
	end
	return false,needType
end

function warTaleVoApi:getPayPackageIsUnlocked()
	local vo = self:getVo()
    local cfg = self:getCfg()
	local needType = 1
	for k, v in pairs(cfg.Tree) do
		if v.un then
			for kk, vv in pairs(v.un) do
				if vv == "payPackage2" then
					needType = k
					if v.need <= self:getTotalScore() then
						return true
					end
				end
			end
		end
	end
	return false,needType
end

function warTaleVoApi:getRaidIsUnlocked()
	local vo = self:getVo()
    local cfg = self:getCfg()
	local needType = 1
	for k, v in pairs(cfg.Tree) do
		if v.un then
			for kk, vv in pairs(v.un) do
				if vv == "fastChallenge" then
					needType = k
					if v.need <= self:getTotalScore() then
						return true
					end
				end
			end
		end
	end
	return false,needType
end

function warTaleVoApi:getShopNIsUnlocked()
	local vo = self:getVo()
    local cfg = self:getCfg()
	local needType = 1
	for k, v in pairs(cfg.Tree) do
		if v.un then
			for kk, vv in pairs(v.un) do
				if vv == "unlockShopN" then
					needType = k
					if v.need <= self:getTotalScore() then
						return true
					end
				end
			end
		end
	end
	return false,needType
end

-- 抽奖道具信息
function warTaleVoApi:getDrawPropInfo()
	local pInfo = FormatItem(self:getCfg().cs)[1]
	local pOwnNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(pInfo.key)))
	return pInfo, pOwnNum
end

function warTaleVoApi:checkDrawCost(num)
	local drawItemInfo, itemNum = self:getDrawPropInfo()
	return itemNum >= num and true or false
end

function warTaleVoApi:getSubTaleIsUnlocked(idx)
	if idx == 5 then
		return true
	end
	local vo = self:getVo()
    local cfg = self:getCfg()
	if cfg.Tree[idx].need <= self:getTotalScore() then
		return true
	end
	return false
end

function warTaleVoApi:getDrawPool()
	local vo = self:getVo()
    if vo and vo.drawPool then
        return vo.drawPool
    end
	return 1
end

function warTaleVoApi:getXyItem()
    local vo = self:getVo()
    if vo and vo.xyItem then
        return vo.xyItem
    end
	return nil
end

function warTaleVoApi:getRefreshShopCost()
	local vo = self:getVo()
    if vo.shopRefreshTime >= self:getCfg().pFree then
        return self:getCfg().pRe
    else
        return 0
    end
end

function warTaleVoApi:getBagData()
	local vo = self:getVo()
    local index = 1
	local result = {{me={}},{me={}},{me={}},{me={}},{me={}}}
	for k, v in pairs(vo.cards) do
		local temp = {}
		if tonumber(string.sub(k,2,2)) == 0 then
			temp[k] = v
			temp.index = index
			result[5].me[index] = temp
		else
			-- temp[k.."x"] = v
			temp[k] = v
			temp.index = index
			result[tonumber(string.sub(k,2,2))].me[index] = temp
		end
		index = index + 1
	end
	for k, v in pairs(vo.props) do
		local temp = {}
		temp[k] = v
		temp.index = index
		result[5].me[index] = temp
		index = index + 1
	end
	return result
end

function warTaleVoApi:getP1Num()
	local vo = self:getVo()
	return vo.props["p1"] or 0
end
function warTaleVoApi:getC0Num()
	local vo = self:getVo()
	return vo.cards["c0000"] or 0
end

function warTaleVoApi:getCardsNum(cardId)
	local vo = self:getVo()
	return vo.cards[cardId] or 0
end

function warTaleVoApi:getItemNum(itemKey, eType)
	local vo = self:getVo()
	local num = 0
	if itemKey == "pcost" then
		num = vo["pCoin"]
	elseif itemKey == "scost" then
		num = vo["sCoin"]
	elseif eType == "c" then
		num = vo.cards[itemKey] or 0
	elseif eType == "p" then
		num = vo.props[itemKey]
	end
	return num
end

-----------------------------------训练营-----------------------------------
--获取当前通关关卡总数
function warTaleVoApi:getPassStageCount()
	local vo = self:getVo()
	local total = 0
	if vo and vo.stage then
		for kk, info in ipairs(vo.stage) do
			if info and info[1] > 0 then
				total = total + 1
			end
		end
	end
	return total
end

--获取平均战损
function warTaleVoApi:getAverageLose()
	local vo = self:getVo()
	if vo and vo.stage then
		--这个只算过关的
		local totalCount = 0
		local totalLose = 0
		for k, v in pairs(vo.stage) do
			if v and v[1] and v[1] > 0 and v[2] then
				totalLose = totalLose + v[2]
				totalCount = totalCount + 1
			end
		end
		if totalCount ~= 0 then
			return string.format("%.2f", ((totalLose / totalCount ) * 100))
		else
			--没有就显示-
			return "-"
		end
	else
		--没有就显示-
		return "-"
	end
end

function warTaleVoApi:getTimer()--倒计时
    local str = G_formatActiveDate(G_getWeeTs(base.serverTime+86400)-base.serverTime+((7-G_getFormatWeekDay(base.serverTime))*86400))
    return getlocal("activity_pdd_tab2_list_time",{str}),G_getWeeTs(base.serverTime+86400)-base.serverTime+((7-G_getFormatWeekDay(base.serverTime))*86400)
end

--获取研究任务完成情况
function warTaleVoApi:getTaskState(taskType)
	local result = 0
    local vo = self:getVo()
    local cfg = self:getCfg()
    local taskCfg = cfg.task[taskType]
	local taskSchedule
    if taskCfg then
        if taskType == "hy" then
            local curPoint = taskVoApi:getAcPoint() or 0
            if curPoint >= taskCfg.num then
                result = 1
            end
			taskSchedule = curPoint
        elseif taskType == "ph" then
            local resultX = 999
            for k, v in pairs(vo.yRankList) do
                if tonumber(v[1]) == tonumber(playerVoApi:getUid()) then
                    resultX = k
                end
            end
            if resultX <= taskCfg.num then
                result = 1
            end
			if resultX == 999 then
				taskSchedule = "-"
			else
				taskSchedule = resultX
			end
        elseif taskType == "cj" then
            if vo.lNumTask >= taskCfg.num then
                result = 1
            end
			taskSchedule = vo.lNumTask
        end
    end
    if result == 1 then
		-- G_dadianPlayerForOnce("warTale_task_"..taskType, G_getWeeTs(base.serverTime))
	end
    return result, taskSchedule
end

--获取研究预览物品
function warTaleVoApi:getStuItem()
    local vo = self:getVo()
    local cfg = self:getCfg()
    return FormatItem(cfg.crPool[vo.stuID1][1],nil,true)[vo.stuID2]
end

--获取当前关卡通关信息
function warTaleVoApi:getStageInfo(stageIdx)
	local vo = self:getVo()
	if vo and vo.stage then
		return vo.stage[stageIdx]
	end
	return nil
end

--获取通过需要的信息
function warTaleVoApi:getPassStageInfo(stageIdx)
	local vo = self:getVo()
	if vo and vo.sercfg and vo.sercfg.stage then
		return vo.sercfg.stage[stageIdx]
	end
	return nil
end

--获取当前关卡布阵的信息
function warTaleVoApi:getBattleFieldInfo(stageIdx)
	local vo = self:getVo()
	local info = {}
    local cfg = self:getCfg()
	--当前关卡信息
	local stageInfo = self:getPassStageInfo(stageIdx)
	if cfg and cfg.stage then
		local curStage = cfg.stage[stageIdx]
		info.myNum = curStage.num --带兵量
	end

	info.enemyNum = stageInfo.tNum --敌方坦克数量
	info.use = stageInfo.use --可以上阵的坦克 
	info.tank = stageInfo.tank --敌方坦克id
	info.att = stageInfo.att --敌方buff

	return info
end

-- 判断某个礼包是不是有可以领取的奖励
function warTaleVoApi:checkHasRewardByGiftId(giftIdx)
	local vo = self:getVo()
	local hasR = false
	if giftIdx == 1 or giftIdx == 2 then
		if vo.zgBuyTb["i"..giftIdx] and vo.zgBuyTb["i"..giftIdx][2] and vo.zgBuyTb["i"..giftIdx][3] then
			local buyNum = vo.zgBuyTb["i"..giftIdx][2]
			local getNum = vo.zgBuyTb["i"..giftIdx][3]
			if buyNum > 0 and buyNum > getNum then
				hasR = true
			end
		end
	elseif giftIdx == 3 then
		hasR = (self:getZKState() == 2)
	end
	return hasR
end

--获取限制条件
function warTaleVoApi:getLimitInfo(stageIdx)
	--1-仅可上阵N组部队,2-N号位不可上阵,3-仅可上阵N种坦克，4-仅可上阵N类坦克
	local stageInfo = self:getPassStageInfo(stageIdx)
	local vo = self:getVo()
    local cfg = self:getCfg()
	local limitArray = {} --数据的id
	local notUpPos = nil --不可以上阵的位置
	local limitUpNum = nil --坦克上阵数量限制
	local tankZhongNum = nil --坦克上阵种
	local tankTypeNum = nil --坦克上阵类
	if stageInfo and stageInfo.limit and cfg and cfg.limit then
		--寻找显示信息
		for k, value in ipairs(stageInfo.limit) do
			local first = math.floor(value / 10)
			local tmp = {}
				tmp.firstId = first
				tmp.secondId = value
			local subArr = cfg.limit[first]
			for kk, vv in ipairs(subArr) do
				if vv.id == value then
					tmp.value = vv.par1
					break
				end
			end			
			table.insert(limitArray, tmp )	

			if first == 2 then --N号位不可上阵
				notUpPos = tmp.value
			elseif first == 1 then
				limitUpNum = tmp.value
			elseif first == 3 then
				tankZhongNum = tmp.value
			elseif first == 4 then
				tankTypeNum = tmp.value
			end	
		end
	end

	return limitArray, notUpPos, limitUpNum, tankZhongNum, tankTypeNum
end

--获取过关条件 
function warTaleVoApi:getCurrentNeedArray( stageIdx )
	local stageInfo = self:getPassStageInfo(stageIdx)
	local vo = self:getVo()
    local cfg = self:getCfg()
	local needArray = {} --数据的id
	if cfg and cfg.need and stageInfo and stageInfo.need then
		--寻找显示信息
		for k, value in ipairs(stageInfo.need ) do
			local firstId = math.floor(value / 10) --1-N回合胜利,2-损兵率不超过X%,3-阵亡部队少于N组，4-伤害超过X，5-击杀坦克
			local tmp = {}
				tmp = {}
				tmp.firstId = firstId
				tmp.secondId = value	

			local subArr = cfg.need[firstId]
			for kk, vv in ipairs(subArr) do
				if vv.id == value then
					tmp.value = vv.par1
					break
				end
			end
			table.insert(needArray, tmp)
		end
	end

	return needArray
end

--存储进入战斗时候临时的信息
function warTaleVoApi:saveTmpStageInfo(tmpInfo)
	local vo = self:getVo()
    if vo == nil then
        do return end
    end
    vo.battleTmp = tmpInfo
end

function warTaleVoApi:getTmpStageInfo()
	local vo = self:getVo()
    if vo == nil then
        do return end
    end
   	return vo.battleTmp
end

--获取指定关卡布阵
function warTaleVoApi:getTankArray(stageIdx)
	local vo = self:getVo()
	if vo then
		local tankTb = nil --    {{},{},{},{},{},{}}
		if vo.tankArraying and vo.tankArraying[stageIdx] then
			tankTb =  vo.tankArraying[stageIdx]
		else
			tankTb = {{},{},{},{},{},{}}
			vo.tankArraying[stageIdx] = tankTb
		end
		return tankTb
	end
end

--存储坦克布阵（好像没啥用）
function warTaleVoApi:saveTankArray( stageIdx, tankTb )
	local vo = self:getVo()
	if vo then
		vo.tankArraying[stageIdx] = tankTb
	end
end

--设置坦克 tid：坦克的id, num:坦克数量 todo
function warTaleVoApi:setTanksByType(stageIdx,id,tid,num)
	local tankTb = self:getTankArray(stageIdx)
	tankTb[id] = {tid, num}
end

--清除指定位置的坦克
function warTaleVoApi:deleteTanksTbByType(stageIdx,id)
	local tankTb = self:getTankArray(stageIdx)
	tankTb[id] = {}
end

--训练营去战斗
function warTaleVoApi:xlyBattle(sid, fleetinfo, callBack )
	local function requestCallback(fn, data )
		local ret, sData = base:checkServerData(data)
		if ret then
			if sData and sData.data and sData.data.memoir then
				G_dadian2("warTale_stageB_"..sid, 1)
				self:updateData(sData.data)
				if callBack and type(callBack) == "function" then
					callBack(sData.data.memoir.report)
				end
			end
		end
	end
	socketHelper:sendReq("memoir.stage.battle", {sid=sid,fleetinfo=fleetinfo}, requestCallback)
end

--选择坦克的面板
function warTaleVoApi:showXlySelectTankSmallDialog(layerNum,callback,posIdx, stageIdx)
    local warTaleSelectTankSmallDialog = require "luascript/script/game/scene/gamedialog/warTale/warTaleSelectTankSmallDialog"
    local td=warTaleSelectTankSmallDialog:new()
    td:init(layerNum,callback,posIdx, stageIdx)
end

--训练营结算
function warTaleVoApi:showBattleResultDialog( layerNum, isVictory, callback )
	require "luascript/script/game/scene/gamedialog/warTale/warTaleSmallDialog"
    local dialog=warTaleSmallDialog:new()
    dialog:showBattleResultDialog(layerNum, isVictory, callback)
    return dialog
end

--打开挑战面板
function warTaleVoApi:showXlyChallenge(stageIdx, layerNum)
	require "luascript/script/game/scene/gamedialog/warTale/warTaleLevelChallengeDialog"
    local td = warTaleLevelChallengeDialog:new(layerNum, stageIdx)
    local titleStr = getlocal("warTale_level_lb2") .. stageIdx
    local tabTitleTb = {}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTitleTb, nil, nil, titleStr, true, layerNum)
    sceneGame:addChild(dialog, layerNum)	
end

--指定关卡是否通关
function warTaleVoApi:isPassStage( stageIdx )
	local info = self:getStageInfo(stageIdx)
	if info and info[1] and info[1] >0 then
		return true --通关了
	end
	return false
end

--[[
	领取奖励
	rtype:类型    1 本服奖励； 2 个人关卡奖励
	pid 奖励id 
	sid 关卡id
	rid 关卡奖励类型
]]
function warTaleVoApi:receiveAward(sid,rid,callBack)
	-- if true then
	-- 	callBack()
	-- 	return
	-- end
	local function requestCallback( fn, data )
		local ret, sData = base:checkServerData(data)
		if ret then
			if sData and sData.data and sData.data and sData.data.reward then
				FormatItem2(sData.data.reward,true,true)

				self:updateData(sData.data) --更新数据
				-- local rewards = FormatItem(sData.data.reward) --更新奖励飘提示
				-- G_takeReward(rewards, sData.data, true)
				-- for k, v in pairs(FormatItem(sData.data.reward)) do
				-- 	if v.type == "p" then
				-- 		bagVoApi:addBag(tonumber(RemoveFirstChar(v.key)), tonumber(v.num))
				-- 	end
				-- end
				if callBack and type(callBack) == "function" then
					callBack()
				end
			end
		end
	end

	socketHelper:sendReq("memoir.stage.reward", {sid=sid,rid=rid}, requestCallback)
end

--获取完美奖励第一个
function warTaleVoApi:getPerfectFirstRewardByStageIdx( stageIdx )
    local cfg = self:getCfg()
	if cfg and cfg.stage and cfg.stage[stageIdx] then
		local info = cfg.stage[stageIdx].cr2
		local item = FormatItem(info,nil,true)
		if item and item[1] then
			return item[1]
		end
	end
	return nil
end

--获取普通奖励第一个
function warTaleVoApi:getNormalFirstRewardByStageIdx( stageIdx )
	local cfg = self:getCfg()
	if cfg and cfg.stage and cfg.stage[stageIdx] then
		local info = cfg.stage[stageIdx].cr1
		local item = FormatItem(info,nil,true)
		if item and item[1] then
			return item[1]
		end
	end
	return nil
end

--获取指定关卡奖励信息
function warTaleVoApi:getRewardInfoByStageIdx( stageIdx )
	local cfg = self:getCfg()
	local rewardInfo = {}
	if cfg and cfg.stage and cfg.stage[stageIdx] then
		table.insert(rewardInfo, cfg.stage[stageIdx].cr1) --普通
		table.insert(rewardInfo, cfg.stage[stageIdx].cr2) --完美
	end
	return rewardInfo
end

function warTaleVoApi:getPassPosConfig()--训练营关卡入口坐标配置
	self.passPosConfig = {}
	self.passPosConfig[1] = { --左侧
		stagePos = ccp(141, 345), --关卡位置
		numPos = ccp(56 ,-50),  --坦克前的数字位置
		doorPos = ccp(-25, 35),  --门的位置
		desPos = ccp(-8, 90), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
	}
	self.passPosConfig[2] = {
		stagePos = ccp(435, 575),
		numPos = ccp(-56 ,-45),	
		doorPos = ccp(-10, 38),  --门的位置
		desPos = ccp(17, 95), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(-90, -40), --自己坦克位置的偏移
	}
	self.passPosConfig[3] = { --左侧
		stagePos = ccp(141, 775), --关卡位置
		numPos = ccp(56 ,-50),  --坦克前的数字位置
		doorPos = ccp(-25, 35),  --门的位置
		desPos = ccp(-8, 90), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
	}
	self.passPosConfig[4] = {
		stagePos = ccp(340, 1000),
		numPos = ccp(-56 ,-45),	
		doorPos = ccp(-10, 38),  --门的位置
		desPos = ccp(17, 95), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(-90, -40), --自己坦克位置的偏移
	}
	-----------------------------------------
	self.passPosConfig[5] = { --左侧
		stagePos = ccp(141, 1305), --关卡位置
		numPos = ccp(56 ,-50),  --坦克前的数字位置
		doorPos = ccp(-25, 35),  --门的位置
		desPos = ccp(-8, 90), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
	}
	self.passPosConfig[6] = {
		stagePos = ccp(435, 1535),
		numPos = ccp(-56 ,-45),	
		doorPos = ccp(-10, 38),  --门的位置
		desPos = ccp(17, 95), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(-90, -40), --自己坦克位置的偏移
	}
	self.passPosConfig[7] = { --左侧
		stagePos = ccp(141, 1735), --关卡位置
		numPos = ccp(56 ,-50),  --坦克前的数字位置
		doorPos = ccp(-25, 35),  --门的位置
		desPos = ccp(-8, 90), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
	}
	self.passPosConfig[8] = {
		stagePos = ccp(340, 1960),
		numPos = ccp(-56 ,-45),	
		doorPos = ccp(-10, 38),  --门的位置
		desPos = ccp(17, 95), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(-90, -40), --自己坦克位置的偏移
	}
	------------------------------------------
	self.passPosConfig[9] = { --左侧
		stagePos = ccp(141, 2265), --关卡位置
		numPos = ccp(56 ,-50),  --坦克前的数字位置
		doorPos = ccp(-25, 35),  --门的位置
		desPos = ccp(-8, 90), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
	}
	self.passPosConfig[10] = {
		stagePos = ccp(435, 2495),
		numPos = ccp(-56 ,-45),	
		doorPos = ccp(-10, 38),  --门的位置
		desPos = ccp(17, 95), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(-90, -40), --自己坦克位置的偏移
	}
    self.passPosConfig[11] = { --左侧
		stagePos = ccp(141, 2695), --关卡位置
		numPos = ccp(56 ,-50),  --坦克前的数字位置
		doorPos = ccp(-25, 35),  --门的位置
		desPos = ccp(-8, 90), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
	}
	self.passPosConfig[12] = {
		stagePos = ccp(340, 2920),
		numPos = ccp(-56 ,-45),	
		doorPos = ccp(-10, 38),  --门的位置
		desPos = ccp(17, 95), --损兵率和通过率背景的位置
		tankOffsetPos = ccp(-90, -40), --自己坦克位置的偏移
	}
    ------------------------------------------+960
	self.passPosConfig[13] = { --左侧
        stagePos = ccp(141, 3225), --关卡位置
        numPos = ccp(56 ,-50),  --坦克前的数字位置
        doorPos = ccp(-25, 35),  --门的位置
        desPos = ccp(-8, 90), --损兵率和通过率背景的位置
        tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
    }
    self.passPosConfig[14] = {
        stagePos = ccp(435, 3455),
        numPos = ccp(-56 ,-45),	
        doorPos = ccp(-10, 38),  --门的位置
        desPos = ccp(17, 95), --损兵率和通过率背景的位置
        tankOffsetPos = ccp(-90, -40), --自己坦克位置的偏移
    }
    self.passPosConfig[15] = { --左侧
        stagePos = ccp(141, 3655), --关卡位置
        numPos = ccp(56 ,-50),  --坦克前的数字位置
        doorPos = ccp(-25, 35),  --门的位置
        desPos = ccp(-8, 90), --损兵率和通过率背景的位置
        tankOffsetPos = ccp(80, -30), --自己坦克位置的偏移
    }
    
	self.passPosConfig[16] = { --左侧
		tankOffsetPos = ccp(150, -15), --自己坦克位置的偏移
	}	
	return self.passPosConfig
end
-----------------------------------训练营-----------------------------------

function warTaleVoApi:checkBuy(callback)
    local function checkCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:active_checkNow("active.check.buy", "warTale", checkCallback)
end

function warTaleVoApi:getPackStatus(id) --返回剩余购买次数
    local vo = self:getVo()
    local cfg = self:getCfg()
	local maxNum = 0
	local hadBuyNum = 0
	local buyIdx = 1
	for k, v in pairs(cfg.pack) do
		if v.p[1] == id then
			maxNum = v.dLim
			buyIdx = k
		end
	end
	if vo.zgBuyTb["i"..buyIdx] and vo.zgBuyTb["i"..buyIdx][1] then
		hadBuyNum = vo.zgBuyTb["i"..buyIdx][1]
	end
	return {hadBuyNum,maxNum}
end

-- forceRefresh 强制刷新的标识
function warTaleVoApi:refreshData(callBack, forceRefresh)
	if forceRefresh == true or self:getInitFlag() ~= true  then
		local function socketCallback(fn, data)
			local ret, sData = base:checkServerData(data)
			if ret == true then
				self:updateData(sData.data)
				if callBack then
					callBack()
				end
			end
		end	
		socketHelper:warTaleRefresh(socketCallback)
	else
		if G_isToday(self.refreshTime) == true and self:getInitFlag() == true then
			if callBack then
				callBack()
			end
		end
	end
end

function warTaleVoApi:refreshLevelData(callBack)
	local function socketCallback(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true then
			self:updateData(sData.data)
			if callBack then
				callBack()
			end
		end
	end	
	socketHelper:warTaleStageCfg(socketCallback)
end

function warTaleVoApi:getZKDate()--返回周卡到期的时间戳
	local vo = self:getVo()
    local cfg = self:getCfg()
	return vo.zkET
end

function warTaleVoApi:getZKState()--返回周卡状态：1可购买 2可领取 3不可领取/无法购买
	local vo = self:getVo()
    local cfg = self:getCfg()
	if vo.zkET == 0 or vo.zkET <= base.serverTime then
		return 1
	elseif vo.zkET ~= 0 and vo.zkET > base.serverTime then
		if vo.zkGT == 0 then
			return 2
		elseif vo.zkGT < G_getWeeTs(base.serverTime) then
			return 2
		else
			return 3
		end
	else
		return 3
	end
end

function warTaleVoApi:taskShowMainDialog(taskType)
	if self:isOpen() == true then
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                self:updateData(sData.data)
                require "luascript/script/game/scene/gamedialog/warTale/warTaleDialog"
                local td = warTaleDialog:new(3,true,taskType)
                local tbArr = {}
                local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warTale_title"), true, 3)
                sceneGame:addChild(dialog, 3)
            end
        end	
        socketHelper:warTaleRefresh(socketCallback)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("backstage180"),28)
    end
end

function warTaleVoApi:taskLevelDialog(taskType)
	if self:isOpen() == true then
		local function socketCallback(fn, data)
			local ret, sData = base:checkServerData(data)
			if ret == true then
				self:updateData(sData.data)
				local function socketCallback1(fn, data)
					local ret, sData = base:checkServerData(data)
					if ret == true then
						self:updateData(sData.data)
						require "luascript/script/game/scene/gamedialog/warTale/warTaleLevelDialog"
						local td = warTaleLevelDialog:new(3,true,taskType)
						local tbArr = {}
						local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warTale_level_lb2"), true, 3)
						sceneGame:addChild(dialog, 3)
					end
				end	
				socketHelper:warTaleStageCfg(socketCallback1)
			end
		end	
		socketHelper:warTaleRefresh(socketCallback)
	else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("backstage180"),28)
	end
end

function warTaleVoApi:taskGoTo(taskType)
	if otherGuideMgr:checkGuide(151)==false then
		self:showMainDialog(3)
	else
		if taskType == "mea" or taskType == "meb" then
			self:taskLevelDialog(taskType)
		elseif taskType == "mec" or taskType == "med" or taskType == "mee" or taskType == "mef" or taskType == "meg" or taskType == "meh" or taskType == "mei" or taskType == "mej" or taskType == "mek" then
			self:taskShowMainDialog(taskType)
		end
	end
end