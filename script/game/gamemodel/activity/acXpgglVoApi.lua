acXpgglVoApi={}

function acXpgglVoApi:getAcVo()
	return activityVoApi:getActivityVo("xpggl")
end

function acXpgglVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXpgglVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acXpgglVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXpgglVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	
	for k, v in pairs(cfg.rank) do
        if (vo.rewardPro or 0) >= v.need then
			local rTb = vo.rewardLog or {}
			if not table.contains(rTb,k) then
				return true
			end
		end
    end
	
	return false
end

function acXpgglVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXpgglVoApi:showBuffSD(layerNum,callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXpgglBuffSD"
	local td = acXpgglBuffSD:new(callBack)
	local titleStr = getlocal("acQdzl_lb4")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 580, height = 350, noTouch=true, closeCallBack=callBack}
	td:init(params)
end

function acXpgglVoApi:get(callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.xpggl then
				self:updateData(sData.data.xpggl)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acXpggl_get(realSwitchSubTab)
end

function acXpgglVoApi:selCore(sid,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.xpggl then
				self:updateData(sData.data.xpggl)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acXpggl_selCore(sid,realSwitchSubTab)
end

--道具获取途径的弹板
function acXpgglVoApi:showPropGetWaysSD(layerNum, titleStr, acType, wayTb,closeCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
	local td = acFhjtbGetDiceSD:new()
	local params = {closeCallBack = closeCallBack,layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb, noTouch=true}}
	td:init(params)
end

function acXpgglVoApi:getDailyGiftLeftNum()
	local vo=self:getAcVo()
	local cfg=self:getCfg()

    local hasBuy = vo.buyT or 0
    local maxNum = cfg.limit[2]
    return (maxNum-hasBuy), maxNum
end

function acXpgglVoApi:getDailyGiftProp()
	local vo=self:getAcVo()
	local cfg=self:getCfg()

    return FormatItem(cfg.shopProp,nil,true)[1]
end

function acXpgglVoApi:getDailyGiftCostGems()
	local vo=self:getAcVo()
	local cfg=self:getCfg()

    return cfg.limit[1]
end

function acXpgglVoApi:requestDailyGiftBuy(callBack,num)
    local function etjtbBuyCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xpggl then
            self:updateData(sData.data.xpggl)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acXpggl_buy(num,etjtbBuyCallBack)
end

function acXpgglVoApi:acXpgglrefresh(callBack)
	local cfg=self:getCfg()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xpggl then
            self:updateData(sData.data.xpggl)
			if self:getFreeT() < 0 then
				playerVoApi:setGems(playerVoApi:getGems()-cfg.reset)
			end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:acXpggl_refresh(realSwitchSubTab)
end

function acXpgglVoApi:draw(idx,callBack)
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xpggl then
            self:updateData(sData.data.xpggl)
            if callBack then
                callBack(sData.data.xpggl)
            end
        end
    end
    socketHelper:acXpggl_shopbuy(idx,realSwitchSubTab)
end

function acXpgglVoApi:getReward(idx,cid,callBack)
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.xpggl then
            self:updateData(sData.data.xpggl)
			if sData.data.xpggl.reward then
				FormatItem2(sData.data.xpggl.reward,true,true)
			end
            if callBack then
                callBack(sData.data.xpggl)
            end
        end
    end
    socketHelper:acXpggl_drawrew(idx,cid,realSwitchSubTab)
end

function acXpgglVoApi:getFreeT()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	local ts = 0
	local freeT = cfg.freeshop
	if vo and vo.freeFlag then
		if vo.freeFlag[1] then
			ts = vo.freeFlag[1]
		end
		if vo.freeFlag[2] and G_isToday(ts) then
			freeT = cfg.freeshop - vo.freeFlag[2]
		end
	end
	return freeT
end

function acXpgglVoApi:showSelRSD(layerNum,callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/showSelRSD"
	local td = showSelRSD:new(callBack)
	local titleStr = getlocal("ac_concharge_lab2")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 580, height = 600, noTouch=false}
	td:init(params)
end