require "luascript/script/config/gameconfig/bestMixerNewCfg"

-- 极品融合器 新版 2022.03.15
bestMixerNewVoApi=
{	
	initTime = 0, -- 初始化时间戳
	hotProp = nil, -- 本周特惠商品
	refreshTime = 0, -- 下个刷新时间戳
	shopData = nil, -- 商店的数据
	mixCoin = 0, -- 代币
	helpFlagList = nil, -- 求助信息标识
	helpInfoList = {}, -- 求助信息列表
	moduleInitFlag = {}, -- 模块初始化标识
}

function bestMixerNewVoApi:clear()
	
	self.initTime = 0 -- 初始化时间戳
	self.hotProp = nil -- 本周特惠商品
	self.refreshTime = 0 -- 下个刷新时间戳
	self.shopData = nil -- 商店的数据
	self.mixCoin = 0 -- 代币
	self.helpInfoList = {}
	self.moduleInitFlag = {}
end

function bestMixerNewVoApi:formatData(mixData)
	
	if mixData then

		self.initTime = base.serverTime

		-- 个人相关数据
		if mixData.umixernew then

			local umixerData = mixData.umixernew

			if umixerData.coin1 then
				self.mixCoin = tonumber(umixerData.coin1)
			end
		end

		-- 军团共享数据
		if mixData.amixernew then

			local amixerData = mixData.amixernew

			if amixerData.th then
				self.hotProp = amixerData.th
			end

			if amixerData.reft then
				self.refreshTime = amixerData.reft
			end

			if amixerData.updated_at then
				self.initTime = amixerData.updated_at
			end

			if amixerData.shop then
				self.shopData = amixerData.shop
			end

			if amixerData.rq then
				self.helpFlagList = amixerData.rq
			end
		end
	end
end

function bestMixerNewVoApi:getConfig(key)
	if key then
		return bestMixerNewCfg[key]
	else
		return bestMixerNewCfg
	end
end

function bestMixerNewVoApi:getPermitLevel()
	local permitLevel = self:getConfig("levelLimit") or 30
	return permitLevel
end

function bestMixerNewVoApi:isOpen()
	if G_checkSwitchOpen("newBestMixer") and playerVoApi:getPlayerLevel()>=self:getPermitLevel() then
		return true
	else
		return false
	end
end

function bestMixerNewVoApi:getCoinNum()
	return self.mixCoin
end

function bestMixerNewVoApi:getPropTabList(tabType)
	if tabType == 2 then
		return self:getConfig("decomposeList")
	else
		return self:getConfig("shopList")
	end
end

-- 请求初始化数据
function bestMixerNewVoApi:initData(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:newBestMixerInit(requestCallBack)
end

function bestMixerNewVoApi:needHelp(callBack,g,idx)
	local function helpCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
        	eventDispatcher:dispatchEvent("bestMixerNew.shop.refresh3",{propType=g})
        	smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("newBestMixer_helpOk"), 28)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:newBestMixerNeedHelp(helpCallBack,g,idx)
end

function bestMixerNewVoApi:getHelpInfo(callBack,g,idx)
	local function helpCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
        	if sData.data.rqinfo and #sData.data.rqinfo then
	        	if self.helpInfoList[g] == nil then
	        		self.helpInfoList[g] = {}
	        	end
	        	self.helpInfoList[g][idx] = sData.data.rqinfo
	        	-- self.helpInfoList[g][idx][2] = sData.data.rqinfo[1]
	        	-- self.helpInfoList[g][idx][3] = sData.data.rqinfo[1]
	        	-- self.helpInfoList[g][idx][4] = sData.data.rqinfo[1]
	        	-- self.helpInfoList[g][idx][5] = sData.data.rqinfo[1]
	        end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:newBestMixerHelpInfo(helpCallBack,g,idx)
end

-- 请求兑换日志
function bestMixerNewVoApi:getLogData(callBack)
	local function requestCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack(sData.data.exlog)
			end
		end
	end
	socketHelper:newBestMixerLog(requestCallBack)
end

-- 主面板
function bestMixerNewVoApi:showEnterDialog(layerNum)
	if G_checkSwitchOpen("newBestMixer")==false then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),28)
		do return end
	end
	if playerVoApi:getPlayerLevel()<self:getPermitLevel() then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{self:getPermitLevel()}),28)
		do return end
	end
	if allianceVoApi:getLvAndExpAndPer() < self:getConfig("allianceLv") then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("rebelReactor_acPrompt_1",{self:getConfig("allianceLv")}),28)
		do return end
	end
	if achievementVoApi:getAchievementLv() < self:getConfig("achieveLevel") then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("newBestMixer_needAchievementLv",{self:getConfig("achieveLevel")}),28)
		do return end
	end
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/bestMixerNew/bestMixerNewDialog"
	    local td=bestMixerNewDialog:new()
	    local tabStr = { getlocal("newBestMixer_tab_1"),getlocal("newBestMixer_tab_2") }
	    if allianceVoApi:checkIsAllianceManager() == true then
	    	table.insert(tabStr, getlocal("newBestMixer_tab_3"))
	    end
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("bestMixer_name"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	self:initData(showDialog)
end

-- 购买小面板
function bestMixerNewVoApi:showBuySmallDialog(layerNum,parent,closeCallBack,dataTb)
    require "luascript/script/game/scene/gamedialog/bestMixerNew/bestMixerNewBuySD"
    local td=bestMixerNewBuySD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("code_gift"), width = 530, height = 420, parent=parent, closeCallBack=closeCallBack, dataTb=dataTb}
    td:init(params)
end

-- 兑换日志小面板
function bestMixerNewVoApi:showBuyLogSmallDialog(layerNum,parent,closeCallBack)
    local function showDialog(list)
    	require "luascript/script/game/scene/gamedialog/bestMixerNew/bestMixerBuyLogSD"
		local td=bestMixerBuyLogSD:new()
		local params = {layerNum = layerNum, titleStr = getlocal("killRace_troop_buy_record"), width = 540, height = 720, parent=parent, closeCallBack=closeCallBack, mixerLog=list}
		td:init(params)
    end
    self:getLogData(showDialog)
end

-- propType:道具模块类型
function bestMixerNewVoApi:getShopData(propType, propIdx, valueIdx)
	local num = 0
	if self.shopData and self.shopData[propType] and self.shopData[propType][propIdx] and self.shopData[propType][propIdx][valueIdx] then
		num = self.shopData[propType][propIdx][valueIdx]
	end
	return num
end

-- 商品剩余可买的数量
function bestMixerNewVoApi:getPropLeftNum(propType, propIdx)
	return self:getShopData(propType, propIdx, 1)
end

-- 获取商品上架的数量
function bestMixerNewVoApi:getPropSetNum(propType, propIdx)
	return self:getPropLeftNum(propType, propIdx) + self:getShopData(propType, propIdx, 2)
end

-- 获取可补货数量
function bestMixerNewVoApi:getPropAddNum(propType, propIdx)
	local cfg = self:getConfig("shopList")[propType][propIdx]
	return cfg.limit - self:getPropSetNum(propType, propIdx)
end

-- 获取各个模块内道具数量(可投入分解的)
function bestMixerNewVoApi:getCanSalePropNum(propType, item)
	local bRet = 0
	if propType == 1 then -- 海兵方阵
		local list = armorMatrixVoApi:getNoUpgradeArmorFromBag(item.key)
		bRet = #list
	elseif propType == 2 then -- 配件
		bRet = accessoryVoApi:getFragmentBagNum(item)
	elseif propType == 3 then -- 指挥官徽章碎片
		bRet = medalVoApi:getBagNumForItem(item.key)
	elseif propType == 4 then -- 异星武器
		bRet = alienWeaponVoApi:getWeaponFragmentNumById(item.key)
	elseif propType == 5 then -- 超级装备
		local hasNum = superEquipVoApi:getBagNumForItem(item.key)
		local outNum = superEquipVoApi:getBattleNumById(item.key)
		bRet = hasNum - outNum
	elseif propType == 6 then -- 战术组件
		bRet = tacticalVoApi:getChipFragmentNumById(item.key)
	end
	return bRet
end

function bestMixerNewVoApi:getCoinPic(tabType)
    if tabType == 3 then
        return "icon_alliance_gem.png"
    else
        return "bestMixerShopIcon.png"
    end
end

-- 获取代币的道具格式，用于显示获取奖励时飘道具的动画
function bestMixerNewVoApi:getCoinFormatItem(num)
    local bRet = { pic = self:getCoinPic(), name = "", num = num, type = "p"}
    return bRet
end

-- 该商品是否为特惠价格
function bestMixerNewVoApi:checkIsHotSale(propType, propIdx)
	local target = propType.."_"..propIdx
	if G_checkIsSameString(self.hotProp, target) then
		return true
	else
		return false
	end
end

-- 获取上架时的价格
function bestMixerNewVoApi:getAddPrice(propType, cellData)
	if self:checkIsHotSale(propType, cellData.index) == true then -- 特惠
		return cellData.discountFund
	else
		return cellData.fund
	end
end

-- 获取购买时的价格
function bestMixerNewVoApi:getBuyPrice(propType, cellData)
	if self:checkIsHotSale(propType, cellData.index) == true then -- 特惠
		return cellData.discountCoin
	else
		return cellData.coin
	end
end

function bestMixerNewVoApi:getCellBgPic(propType, propIdx, tabType)
	if tabType == 3 and self:checkIsHotSale(propType, propIdx) == true then
		return "bm_icon_bg2.png"
	else
		return "bm_icon_bg.png"
	end
end

function bestMixerNewVoApi:getCoinNameStr(tabType)
	if tabType == 3 then
		return getlocal("alliance_funds")
	else
		return getlocal("bestMixer_mixCoin")
	end
end

function bestMixerNewVoApi:getPropCfg(propType, propIdx)
	local cfg = self:getConfig("shopList")
	if cfg and cfg[propType] and cfg[propType][propIdx] then
		return cfg[propType][propIdx]
	end
end

function bestMixerNewVoApi:getWeekHotPropCfg()
	local cfg = nil
	if self.hotProp and type(self.hotProp) == "string" and self.hotProp ~= "" then
		local strTb = Split(self.hotProp,"_")
		if strTb[1] and strTb[2] then
			local propType = tonumber(strTb[1])
			local propIdx = tonumber(strTb[2])
			cfg = self:getPropCfg(propType, propIdx)
		end
	end
	return cfg
end

function bestMixerNewVoApi:sendHelpMessage(propName)
	local message=getlocal("newBestMixer_helpStr",{propName})
    local params = playerVoApi:getPlayerDataForChatMsg(3, 2, message)
    local aid=playerVoApi:getPlayerAid()
    if aid then
        chatVoApi:sendChatMessage(aid+1,playerVoApi:getUid(),playerVoApi:getPlayerName(),0,"",params)
    end
end

function bestMixerNewVoApi:getPrice(tabType,propType,cellData)
    if tabType == 1 then
        return bestMixerNewVoApi:getBuyPrice(propType,cellData)
    elseif tabType == 2 then
        return cellData.getCoin
    elseif tabType == 3 then
        return bestMixerNewVoApi:getAddPrice(propType,cellData)
    end
end

-- 获取货品的求助信息
function bestMixerNewVoApi:getHelpInfoByIdx(propType,propIdx)
	if self.helpInfoList[propType] and self.helpInfoList[propType][propIdx] then
		return self.helpInfoList[propType][propIdx]
	end
end

function bestMixerNewVoApi:checkShowBestMixerHelp(bmHelpPropParams)
    if bmHelpPropParams and bmHelpPropParams[1] and bmHelpPropParams[2] then
        local propType = bmHelpPropParams[1]
        local propIdx = bmHelpPropParams[2]
        local helpList = bestMixerNewVoApi:getHelpInfoByIdx(propType,propIdx)
        if helpList and #helpList > 0 then
            return true, helpList
        end
    end
    return false
end

function bestMixerNewVoApi:getHelpInfoHeight(helpList)
	if helpList then
		local cellHeight = 60
		return (cellHeight+3)*(#helpList), cellHeight
	end
end

function bestMixerNewVoApi:checkShowHelpFlag(propType, propIdx)
	if self.helpFlagList and self.helpFlagList[propType] and self.helpFlagList[propType][propIdx] and #(self.helpFlagList[propType][propIdx]) > 0 then
		return true
	else
		return false
	end
end

-- 同步其它模块数据
function bestMixerNewVoApi:syncModuleData(sData)
	if sData.data.armor then
        armorMatrixVoApi:initData(sData.data.armor)
    end
    if sData.data.accessory then
    	accessoryVoApi:updateAccData(sData)
    end
end

function bestMixerNewVoApi:getModuleData(propType, callBack)
	local function tmpHandler()
		if propType == 2 then
			accessoryVoApi:refreshData(callBack)
		else
			callBack()
		end
	end

	if self.moduleInitFlag[propType] ~= 1 then
		self.moduleInitFlag[propType] = 1
		tmpHandler()
	else
		callBack()
	end
end