acNzcxVoApi={
	bagRewardChoiceTb = nil,
}

function acNzcxVoApi:clearAll()
	self.bagRewardChoiceTb = nil
end

function acNzcxVoApi:getAcVo()
	return activityVoApi:getActivityVo("nzcx")
end

function acNzcxVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acNzcxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acNzcxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acNzcxVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acNzcxVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acNzcxVoApi:canReward()
	if self:acIsStop() == false then
		local bagList = self:getAcCfg("bagList")
		for step,v in pairs(bagList) do
			for id, vv in pairs(v) do
				if self:getBagTabStatus(step) == 1 and self:getBagBtnStatus(step, id) == 2 then
					return true
				end
			end
		end
	end
	return false
end

function acNzcxVoApi:dispose()

end

function acNzcxVoApi:requestInit(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	self:updateData(sData.data.nzcx)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:nzcx_refresh(requestCallBack)
end

function acNzcxVoApi:requestBuy(callBack,id)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	local data = sData.data.nzcx
        	self:updateData(data)
        	if data.reward then
        		FormatItem2(data.reward, true, true)
        	end
        	G_dadian2("ac_nzcx_shopBuy_"..id,1)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:nzcx_buy(requestCallBack,id)
end

function acNzcxVoApi:requestReward(callBack,step,id)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	local data = sData.data.nzcx
        	self:updateData(data)
        	if data.reward then
        		FormatItem2(data.reward, true, true)
        	end
        	G_dadian2("ac_nzcx_rwdBag_"..step.."_"..id,1)
            if callBack then
                callBack()
            end
        end
    end
    local choiceIdTb = self:getBagChoiceId(step,id)
    local keyTb = self:getBagChoiceR(step,id)
    local choicdId = nil
    if keyTb and #keyTb>0 then
    	choicdId = {}
	    for k, v in pairs(keyTb) do
	    	if choiceIdTb == nil or choiceIdTb[k] == nil then
	    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_nzcx_choicePrompt"),28)
	    		do return end
	    	end
	    	table.insert(choicdId, {v, choiceIdTb[k]})
	    end
	end
    socketHelper:nzcx_reward(requestCallBack,step,id,choicdId)
end

function acNzcxVoApi:requestTestCharge(product_name,callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("cost_success1"),28)
        	self:updateData(sData.data.nzcx)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:nzcx_testCharge(product_name,requestCallBack)
end

function acNzcxVoApi:getAcCfg(key)
	local vo = self:getAcVo()
	if key then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acNzcxVoApi:getShopProp()
	local cfg = self:getAcCfg("shopProp")
	local item = FormatItem(cfg)[1]
	return item
end

function acNzcxVoApi:getSumScore()
	local vo = self:getAcVo()
	return vo.scoreSum or 0
end

-- 获取当前剩余的可消费积分
function acNzcxVoApi:getLeftScore()
	local vo = self:getAcVo()
	return vo.score or 0
end

-- 获取商品已购买次数
function acNzcxVoApi:getShopPropBuyTimes(index)
	local vo = self:getAcVo()
	local buyTime = 0
	if vo and vo.shopBuyTimes and vo.shopBuyTimes[index] then
		buyTime = vo.shopBuyTimes[index]
	end
	return buyTime
end

-- 获取礼包页签的文字
function acNzcxVoApi:getBagTabStatus(step)
	local status = 0 -- 未解锁
	local needScore = self:getAcCfg("pointNeed")[step] or 0
	if self:getSumScore() >= needScore then
		status = 1
	end
	return status, getlocal("ac_nzcx_tabStatus"..status,{needScore}), needScore
end

function acNzcxVoApi:getBagCfg(step, id)
	return self:getAcCfg("bagList")[step][id]
end

function acNzcxVoApi:getBagBuyTimes(step, id)
	local vo = self:getAcVo()
	if vo and vo.zglist and vo.zglist[step] and vo.zglist[step][id] then
		return vo.zglist[step][id]
	end
	return 0
end

function acNzcxVoApi:getBagRewardTimes(step, id)
	local vo = self:getAcVo()
	if vo and vo.ifreward and vo.ifreward[step] then
		return vo.ifreward[step][id]
	end
end

function acNzcxVoApi:checkStepCanReward(step)
	local cfg = self:getAcCfg("bagList")[step]
	if cfg then
		for k, v in pairs(cfg) do
			if self:getBagTabStatus(step) == 1 and self:getBagBtnStatus(step, v.bagID)==2 then
				return true
			end
		end
	end
	return false
end

function acNzcxVoApi:getBagBtnStatus(step, id)
	local status = 0 -- 未解锁  1可购买  2可领取  3已领取
	local cfg = self:getBagCfg(step, id)
	if self:getBagRewardTimes(step, id) then
		if cfg.bagType == 1 then
			if self:getBagRewardTimes(step, id) < cfg.buyLimit then
				status = 2
			else
				status = 3
			end
		else
			if self:getBagRewardTimes(step, id) < cfg.buyLimit then
				if self:getBagBuyTimes(step, id) > self:getBagRewardTimes(step, id) then
					status = 2
				else
					status = 1
				end
			else
				status = 3
			end
		end
	end
	return status
end

function acNzcxVoApi:initBagChoiceId()
	if self.bagRewardChoiceTb == nil then
		self.bagRewardChoiceTb = {}
		local acVo = self:getAcVo()
		if acVo then
			local tmp = acVo.optionalReward
			if tmp then
				for step, v in pairs(tmp) do
					if self.bagRewardChoiceTb[step] == nil then
						self.bagRewardChoiceTb[step] = {}
					end
					for bagId, vv in pairs(v) do
						if self.bagRewardChoiceTb[step][bagId] == nil then
							self.bagRewardChoiceTb[step][bagId] = {}
						end
						for idx, vvv in pairs(vv) do
							if vvv[2] and vvv[2] ~= 0 then
								self.bagRewardChoiceTb[step][bagId][idx] = vvv[2]
							end
						end
					end
				end
			end
		end
	end
end

-- 设置礼包的选择奖励id
function acNzcxVoApi:setBagChoiceId(step, id, idx, propIndex)
	self:initBagChoiceId()
	self.bagRewardChoiceTb[step][id][idx] = propIndex
end

-- 获取礼包的选择奖励id
function acNzcxVoApi:getBagChoiceId(step, id, idx)
	self:initBagChoiceId()
	if self.bagRewardChoiceTb[step] and self.bagRewardChoiceTb[step][id] then
		if idx then
			return self.bagRewardChoiceTb[step][id][idx]
		else
			return self.bagRewardChoiceTb[step][id]
		end
	end
end

-- 获取礼包的可选奖励
function acNzcxVoApi:getBagChoiceR(step, id, idx)
	local choiceR = acNzcxVoApi:getBagCfg(step, id).choiceR
	if idx then
		return choiceR[idx]
	else
		return choiceR
	end
end

-- 获取礼包某一可选奖励的都列表
function acNzcxVoApi:getChoiceDetail(rid)
	local cfg = self:getAcCfg("choiceList")
	local tb = FormatItem(cfg[rid], nil, true)
	return tb
end

function acNzcxVoApi:showDialog(layerNum, closeCallFunc, titleKey)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end
	
	local acTitle = getlocal("activity_nzcx_title")
	if titleKey and titleKey ~= "" then
		acTitle = getlocal(titleKey)
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acNzcxDialog"
	local openDialog=acNzcxDialog:new(closeCallFunc)
	local tabTb = {getlocal('ac_nzcx_tab1'),getlocal('ac_nzcx_tab2')}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end
