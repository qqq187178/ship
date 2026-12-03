acXycVoApi={

}

function acXycVoApi:getAcVo()
	return activityVoApi:getActivityVo("xyc")
end

function acXycVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXycVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	return canReward
end

-- 活动配置
function acXycVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acXycVoApi:clearAll()

end

function acXycVoApi:getPropNum(key)
	local pNum = 0
	local vo=self:getAcVo()
	if vo and vo[key] then
		pNum = vo[key]
	end
	return pNum
end

function acXycVoApi:addPropNum(key, num)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getPropNum(key)
	if vo[key] then
		vo[key] = oldNum + num
	else
		vo[key] = num
	end
end

-- 房间总数
function acXycVoApi:getTotalRoomNum()
	local vo=self:getAcVo()
	local totalRoomNum = self:getAcCfg("initNums")
	if vo and vo.totalNum then
		totalRoomNum = vo.totalNum
	end
	return totalRoomNum
end

-- 活动奖励道具配置格式化
function acXycVoApi:getAcPropCfg(pId)
	if self.pCfg == nil then
		local pCfg = {}
		local list = self:getAcCfg("propList")
		for k, v in pairs(list) do
			for kk, vv in pairs(v) do
				pCfg[kk] = vv
			end
		end
		self.pCfg = pCfg
	end

	if pId then
		return self.pCfg[pId]
	else
		return self.pCfg
	end
end

-- 抽奖道具
function acXycVoApi:getCostProp()
	local vo = self:getAcVo()
	return FormatItem(vo.acCfg.acProp)[1]
end

-- 抽奖道具数量
function acXycVoApi:getCostPropOwnNum()
    local num = 0
	local vo = self:getAcVo()
	if vo then
		local needProp = self:getCostProp()
		num = vo[needProp.key] or 0
	end
    return num
end

-- 当前房间id
function acXycVoApi:getCurRoomId()
	local vo = self:getAcVo()
	return vo.rid
end

-- 当前房间剩余奖励数量
function acXycVoApi:getRewardLeftData()
	local vo = self:getAcVo()
	local tb = {0, 0, 0, 0, 0, 0, 0, 0, 0}
	local roomInfo
	if vo and vo.roomInfo then
		roomInfo = vo.roomInfo
		if next(vo.roomInfo.pool) then
			tb = vo.roomInfo.pool
		end
	end
	return tb, roomInfo
end

-- 根据分类获得可以出售的物品id集合 tabIdx 1 凡品 2 极品
function acXycVoApi:getPropTb(tabIdx)
	local list = self:getAcCfg("propList")[tabIdx]
	local tempTb = {}
	for k, v in pairs(list) do
		table.insert(tempTb, k)
	end

    local function sortFunc(a, b)
        if a and b then
            local id_numA = tonumber(string.sub(a,2))
            local id_numB = tonumber(string.sub(b,2))

            return id_numA < id_numB
        end
    end
    table.sort(tempTb, sortFunc)

	return tempTb
end

-- 抽奖次数
function acXycVoApi:getDrawTime()
	local pNum = acXycVoApi:getCostPropOwnNum()
	local mulTime = self:getAcCfg("mul")
	-- if pNum > 0 then
	-- 	return {1, math.min(mulTime, pNum)}
	-- else
		return {1, mulTime}
	-- end
end

-- 抽奖消耗
function acXycVoApi:getDrawCost(drawTime)
	local needNum = drawTime
	return FormatItem({u={gems=costNum}})[1]
end

function acXycVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
    local hasBuy = vo.bn or 0
    local maxNum = self:getAcCfg("costLimit")
    return (maxNum-hasBuy), maxNum
end

function acXycVoApi:getDailyGiftProp()
    return self:getCostProp()
end

function acXycVoApi:getDailyGiftCostGems()
	local vo = self:getAcVo()
    return self:getAcCfg("cost")
end

-- 钻石买抽奖道具
function acXycVoApi:requestDailyGiftBuy(callBack,num)
    local function buyCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
			if sData.data.xyc then
				self:updateData(sData.data.xyc)
			end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:xyc_buy(buyCallBack,num)
end

-- 刷新接口
function acXycVoApi:requestInitData(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xyc then
				self:updateData(sData.data.xyc)
			end

			if callback then
				callback()
			end
		end
	end
	socketHelper:xyc_get(reqCallBack)
end

-- 抽奖
function acXycVoApi:draw(num, callback, errorCallBack)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.xyc then
			self:updateData(sData.data.xyc)
			if callback then
				callback(sData.data)
			end

			if num > 1 then -- 十连次数
				G_dadian2("ac_xyc_draw_ten", 1)
			else -- 单抽次数
				G_dadian2("ac_xyc_draw_one", 1)
			end
		else
			self:requestInitData(errorCallBack)
		end
	end
	socketHelper:xyc_draw(num, reqCallBack)
end

-- 切换房间
function acXycVoApi:changeRoom(roomId, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if sData.data then
				self:updateData(sData.data.xyc)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:xyc_changeRoom(roomId, reqCallBack)
end

-- 抽奖记录
function acXycVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local logData = sData.data.xyc.logInfo or {}
			if callback then
				callback(logData)
			end
		end
	end
	socketHelper:xyc_drawLog(reqCallBack)
end

-- 兑换代币
function acXycVoApi:exchangeCoins(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if sData.data.xyc then
				self:updateData(sData.data.xyc)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:xyc_exchange(reqCallBack)
end

-- 房间数据
function acXycVoApi:getRoomData(beginIdx, endIdx, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.xyc then
				self:updateData(sData.data.xyc)
			end
			local roomInfo = {}
			if callback and sData.data.xyc.tRoomInfo then
				callback(sData.data.xyc.tRoomInfo)
			end
		end
	end
	socketHelper:xyc_roomInfo(beginIdx, endIdx, reqCallBack)
end

-- 加入新房间
function acXycVoApi:joinRoom(roomIdx, callback)
	if G_checkIsSameNumber(self:getCurRoomId(), roomIdx) then
		callback()
	else
		local function joinCallBack(fn,data)
			local ret,sData=base:checkServerData(data)
			if ret==true and sData.data then
				if sData.data.xyc then
					self:updateData(sData.data.xyc)
				end
				if callback then
					callback()
				end
			end
		end
		socketHelper:xyc_join(roomIdx, joinCallBack)
	end
end

-- 活动主界面
function acXycVoApi:showDialog(layerNum, closeCallFunc, titleKey, noRequire)
	local acTitle = zdyhdzVoApi:getAcNameByKey("xyc")
	local vo = self:getAcVo()
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acXycDialog"
		local openDialog=acXycDialog:new(closeCallFunc, noRequire)
		local tabTb = {}
		local vd
		if vo.appear == 1 then
			vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true});
		else
			vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
		end
		sceneGame:addChild(vd,layerNum+1)
    end
	showDialog()
end

-- 奖励出售弹板
function acXycVoApi:showRewardSaleSD(layerNum)
	local vo = self:getAcVo()
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXycRewardSaleSD"
	local td = acXycRewardSaleSD:new()
	local titleStr = getlocal("ac_xyc_lb_rTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 590, noTouch=true}
	if vo and vo.appear == 1 then
		params.bkg="panelBgSD_Christmas.png"
		params.bottomDeco="Christmas2023"
		params.closeBtnPic = "btnClose_SD.png"
	end
	td:init(params)
end

-- 选择房间界面
function acXycVoApi:showRoomDialog(layerNum)
	local vo = self:getAcVo()
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXycRoomSelectDialog"
	local openDialog=acXycRoomSelectDialog:new()
	local tabTb = {}
	local vd
	if vo.appear == 1 then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal("ac_xyc_lb_selectRoom"), true, layerNum, {bgUseParam=true});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal("ac_xyc_lb_selectRoom"), true, layerNum);
	end
	sceneGame:addChild(vd,layerNum+1)
end

-- 抽奖记录
function acXycVoApi:showDrawLog(layerNum)
	local vo = self:getAcVo()
	local function reqCallFunc(log)
		require "luascript/script/game/scene/gamedialog/activityAndNote/acXycDrawLogSD"
		local td = acXycDrawLogSD:new(log)
		local titleStr = getlocal("ac_xyc_lb_log")
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 710, noTouch=true}
		if vo and vo.appear == 1 then
			params.bkg="panelBgSD_Christmas.png"
			params.bottomDeco="Christmas2023"
			params.closeBtnPic = "btnClose_SD.png"
		end
		td:init(params)
	end
	self:getLog(reqCallFunc)
end