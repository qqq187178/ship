acMmmyVoApi={
	
}

function acMmmyVoApi:getAcVo()
	return activityVoApi:getActivityVo("mmmy")
end

function acMmmyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acMmmyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acMmmyVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acMmmyVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	return canReward
end

-- 活动时间的字符串
function acMmmyVoApi:getTimeStr()
	local str1,str2="",""
	local vo=self:getAcVo()
	if vo then
		str1=activityVoApi:getActivityTimeStr(vo.st, vo.et - 86400)
		str2=activityVoApi:getActivityTimeStr(vo.et - 86400, vo.et)
	end
	return str1,str2
end

-- 活动配置
function acMmmyVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 刷新接口
function acMmmyVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.mmmy then
			self:updateData(sData.data.mmmy)
			if callback then
				callback()
			end
		end
	end
	socketHelper:mmmy_get(realSwitchSubTab)
end

-- 活动主界面
function acMmmyVoApi:showDialog(layerNum)
	local vo=self:getAcVo()
	local acTitle="acMmmy_title_v"..vo.version
	local openDialog=acMmmyDialog:new()
	local tabTb={getlocal("acMmmy_tab1"), getlocal("acMmmy_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end



function acMmmyVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
	local maxLimit = 0
	for k, v in pairs(vo.acCfg.suGem) do
		maxLimit = maxLimit + v[2]
	end
    return maxLimit - (vo.f or 0), maxLimit
end

function acMmmyVoApi:getDGMaxBuyNum()
	local vo = self:getAcVo()

    local maxLimit = 0
	local priceTb = {{},{}}
	for k, v in pairs(vo.acCfg.suGem) do
		maxLimit = maxLimit + v[2]
		table.insert(priceTb[1],maxLimit)
		table.insert(priceTb[2],v[1])
	end

    if (vo.f or 0) >= priceTb[1][#priceTb[1]] then
        return 0
    else
        local result = 0
        for k, v in pairs(priceTb[1]) do
            if (vo.f or 0) < v then
                result = v - (vo.f or 0)
                break
            end
        end
        return result
    end
end

function acMmmyVoApi:getDailyGiftProp()
	local vo = self:getAcVo()
    return FormatItem(vo.acCfg.suProp,nil,true)[1]
end

function acMmmyVoApi:getDailyGiftCostGems()
	local vo = self:getAcVo()
    local maxLimit = 0
	local priceTb = {{},{}}
	for k, v in pairs(vo.acCfg.suGem) do
		maxLimit = maxLimit + v[2]
		table.insert(priceTb[1],maxLimit)
		table.insert(priceTb[2],v[1])
	end
    if (vo.f or 0) >= priceTb[1][#priceTb[1]] then
        return priceTb[2][#priceTb[2]]
    else
        local result = priceTb[2][#priceTb[2]]
        for k, v in pairs(priceTb[1]) do
            if (vo.f or 0) < v then
                result = priceTb[2][k]
                break
            end
        end
        return result
    end
end

function acMmmyVoApi:requestDailyGiftBuy(callBack,num)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy and sData.data.reward then
            self:updateData(sData.data.mmmy)
            FormatItem2(sData.data.reward, true, true)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_buysuprop(num,realSwitchSubTab)
end

function acMmmyVoApi:showProgSD(layerNum,closeCallFunc)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMmmyProgSD"
    local td = acMmmyProgSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("acMmmy_lb1"), width = 540, height = 720, closeCallBack = closeCallFunc}
    td:init(params)
end

function acMmmyVoApi:takeProgReward(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy and sData.data.reward then
            self:updateData(sData.data.mmmy)
            FormatItem2(sData.data.reward, true, true)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_takepreward(realSwitchSubTab)
end

function acMmmyVoApi:unlockSlotGem(callBack,idx,costGem)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy then
            self:updateData(sData.data.mmmy)
			playerVoApi:setGems(playerVoApi:getGems()-costGem)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_unlockslot(idx,realSwitchSubTab)
end

function acMmmyVoApi:send(callBack,idx)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy then
            self:updateData(sData.data.mmmy)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_send(idx,realSwitchSubTab)
end

function acMmmyVoApi:accelerate(callBack,idx)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy then
            self:updateData(sData.data.mmmy)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_accelerate(idx,realSwitchSubTab)
end

function acMmmyVoApi:takeReward(callBack,idx)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy and sData.data.reward then
            self:updateData(sData.data.mmmy)
            FormatItem2(sData.data.reward, true, true)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_takereward(idx,realSwitchSubTab)
end

function acMmmyVoApi:doauto(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy then
            self:updateData(sData.data.mmmy)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
                callBack(sData.data.costNum)
            end
        end
	end
    socketHelper:mmmy_doauto(realSwitchSubTab)
end

function acMmmyVoApi:upgrade(pid,num,callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy then
            self:updateData(sData.data.mmmy)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_upgrade(pid,num,realSwitchSubTab)
end

function acMmmyVoApi:openbox(pid,num,callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.mmmy then
            self:updateData(sData.data.mmmy)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:mmmy_openbox(pid,num,realSwitchSubTab)
end

function acMmmyVoApi:showUpgradeSD(pid,layerNum,closeCallFunc)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMmmyUpgradeSD"
    local td = acMmmyUpgradeSD:new(pid)
	local dheight = (pid == "b1") and 660 or 825
    local params = {layerNum = layerNum, titleStr = getlocal("acMmmy_lb13"), width = 540, height = dheight, closeCallBack = closeCallFunc}
    td:init(params)
end

function acMmmyVoApi:showUseSD(pid,layerNum,closeCallFunc)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMmmyUseSD"
    local td = acMmmyUseSD:new(pid)
    local params = {layerNum = layerNum, titleStr = getlocal("acMmmy_lb13"), width = 540, height = 680, closeCallBack = closeCallFunc}
    td:init(params)
end

function acMmmyVoApi:showUsePropSD(layerNum,item,callfunc,tipStr)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMmmyUsePropSD"
    local td = acMmmyUsePropSD:new(item,callfunc,tipStr)
    local params = {layerNum = layerNum, titleStr = getlocal("dialog_title_prompt"), width = 540, height = 440}
    td:init(params)
end