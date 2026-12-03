acZhpVoApi={
	
}

function acZhpVoApi:getAcVo()
	return activityVoApi:getActivityVo("zhp")
end

function acZhpVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZhpVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZhpVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		return false
	end
	return true
end

function acZhpVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()

	local otherCoinNum = self:checkHasOtherCoin()
	if otherCoinNum > 0 then -- 未领取的代币奖励
		do return true end
	end

	local hasR = self:checkHasTaskR()
	if hasR == true then -- 成就任务奖励
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acZhpVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acZhpVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前配置的外观版本
function acZhpVoApi:getAppear()
	local appearValue = 1
	local vo=self:getAcVo()
	if vo and vo.appear then
		appearValue = vo.appear
	end
	return appearValue
end

-- 活动道具数量
function acZhpVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

function acZhpVoApi:addAcItem(key, num)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getAcItemNum(key)
	if vo[key] then
		vo[key] = oldNum + num
	else
		vo[key] = num
	end
end

-- 自己的分享码
function acZhpVoApi:getSelfCode()
	local vo=self:getAcVo()
	if vo then
		return vo.shareCode
	end
end

-- 存储当前杂货铺的分享码
function acZhpVoApi:getCurZHPCode()
	local vo=self:getAcVo()
	if vo.curCode then
		return vo.curCode
	else
		return self:getSelfCode()
	end
end

-- 获取当前杂货铺的分享码
function acZhpVoApi:setCurZHPCode(shareCode)
	local vo=self:getAcVo()
	if shareCode then
		vo.curCode = shareCode
	else
		vo.curCode = self:getSelfCode()
	end
end

-- 上一个杂货铺的刷新时间（判断分享码是不是上一天的了）
function acZhpVoApi:getLastShopRTime()
	local vo=self:getAcVo()
	if vo.lastShopRT then
		return vo.lastShopRT
	end
end

function acZhpVoApi:setLastShopRTime(rt)
	local vo=self:getAcVo()
	if rt then
		vo.lastShopRT = rt
	end
end

-- 自己集市的收购价格
function acZhpVoApi:getSelfPrice()
	local vo=self:getAcVo()
	if vo then
		return vo.price
	end
end

-- 判断是不是有没有领取的代币奖励
function acZhpVoApi:checkHasOtherCoin()
	local otherCoinNum = 0

	return otherCoinNum
end

-- 获取任务的配置
function acZhpVoApi:getAcTaskCfg(taskIndex)
	if taskIndex then
		return self:getAcCfg("taskList")[taskIndex]
	else
		return self:getAcCfg("taskList")
	end
end

-- 判断某个成就任务可以领奖的状态 0  可领奖  1  未完成   2  已领取
function acZhpVoApi:getTaskStatus(taskIndex)
	local vo = self:getAcVo()
	local status = 1
	local finishNum -- 任务进度
	local taskSInfo
	if vo and vo.task and vo.task and vo.task[taskIndex] then
		taskSInfo = vo.task[taskIndex]
	end
	if taskSInfo then
		local tCfg = self:getAcTaskCfg(taskIndex)
		local needFinishNum = tCfg.value
		finishNum = taskSInfo[1]
		local getRFlag = taskSInfo[2]
		if getRFlag == 1 then -- 领完奖了
			status = 2
		elseif getRFlag == 0 and finishNum >= needFinishNum then -- 完成任务没领奖
			status = 0
		end
	end
	return status, finishNum
end

-- 判断是不是有成就任务的奖励可以领取
function acZhpVoApi:checkHasTaskR()
	local hasReward = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		for i = 1, 2, 1 do
			local taskData, hasR = self:getAcTaskInfo(i)
			if hasR == true then
				hasReward = true
				do break end
			end
		end
	end
	return hasReward
end

-- 任务的数据
function acZhpVoApi:getAcTaskInfo()
	local allTaskCfg = self:getAcTaskCfg()
	local taskData = {}
	local hasR = false -- 是不是有没领的奖励
	for k, v in pairs(allTaskCfg) do
		local taskIndex = v.index
		local tStatus, finishNum = self:getTaskStatus(taskIndex)
		local sortIndex = tStatus*1000 + taskIndex -- 排序用的
		table.insert(taskData, {tCfg=v, tIndex=taskIndex, sortIndex=sortIndex, tStatus=tStatus, finishNum=finishNum})
		if tStatus == 0 then
			hasR = true
		end
	end

	local function sortFun(a,b)
		return a.sortIndex < b.sortIndex
	end
	table.sort(taskData, sortFun)

	return taskData, hasR
end

-- 当前自己商店已经刷新的次数
function acZhpVoApi:getCurRefreshNum()
	local curRefrshNum = 0
	local vo = self:getAcVo()
	if vo and vo.refreshNum then
		curRefrshNum = vo.refreshNum
	end
	return curRefrshNum
end

-- 获取自己杂货铺商店刷新组要的钻石数量
function acZhpVoApi:getRefreshCost()
	local costNum
	local curRefrshNum = self:getCurRefreshNum()
	local costCfg = self:getAcCfg("refresh")
	local refreshLimit = self:getAcCfg("refreshNum")
	if curRefrshNum >= refreshLimit then
		costNum = costCfg[refreshLimit]
	else
		costNum = costCfg[curRefrshNum+1]
	end

	return costNum
end

-- 刷新的零点时间戳
function acZhpVoApi:getWT()
	local vo = self:getAcVo()
	if vo then
		return vo.wt 
	end
end

-- 可以出售的道具配置信息
function acZhpVoApi:getSellPropInfo()
	return FormatItem(self:getAcCfg("sellProp"))[1]
end

-- 商店代币的道具配置信息
function acZhpVoApi:getShopPropInfo()
	return FormatItem(self:getAcCfg("shopProp"))[1]
end

-- 刷新接口
function acZhpVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zhp then
			self:updateData(sData.data.zhp)
			if callback then
				callback()
			end
		end
	end
	socketHelper:zhp_refresh(realSwitchSubTab)
end

-- 任务奖励
function acZhpVoApi:getTaskReward(tIndex, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zhp then
			self:updateData(sData.data.zhp)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callback then
				callback()
			end

			G_dadian2("ac_zhp_taskReward_"..tIndex, 1)
		end
	end
	socketHelper:zhp_task(tIndex, realSwitchSubTab)
end

-- 贝壳的收入log
function acZhpVoApi:getRecord(callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.pkinfo then
			self:setBeerBagData(sData.data.pkinfo)
			if callback then
				callback()
			end
		end
	end
	socketHelper:zhp_log(reqCallFunc)
end

-- 领贝壳
function acZhpVoApi:receiveCoin(callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zhp then
			if sData.data.getbk then -- 领取到的商店代币
				local shopProp = self:getShopPropInfo()
				local rData = {}
				rData[shopProp.type]={}
				rData[shopProp.type][shopProp.key]=sData.data.getbk
				FormatItem2(rData, true, true)
			end
			self:updateData(sData.data.zhp)
			self:setBeerBagData({})

			if callback then
				callback()
			end
		end
	end
	socketHelper:zhp_getCoin(reqCall)
end

-- 根据code获取杂货铺信息
function acZhpVoApi:getZhpInfo(code, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zhpinfo then
			if sData.data.zhpinfo.shop and next(sData.data.zhpinfo.shop) then
				if callback then
					callback(sData.data.zhpinfo)
				end

				if sData.data.zhpinfo.dt then
					self:setLastShopRTime(sData.data.zhpinfo.dt)
				end
			else
				self:setCurZHPCode()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zhp_lb_codeInvalid"),30)
			end
		end
	end
	socketHelper:zhp_shopInfo(code, reqCall)
end

-- 刷新自己的商店数据
function acZhpVoApi:refreshShop(gemCount, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zhp then
			self:updateData(sData.data.zhp)

			-- 刷新钻石数量
			playerVoApi:setGems(playerVoApi:getGems()-gemCount)

			if callback then
				callback()
			end
		end
	end
	socketHelper:zhp_refreshShop(gemCount, reqCall)
end

-- 出售道具
function acZhpVoApi:sellProp(num, price, code, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zhp then
			
			local rData = {}
			if sData.data.reward then
				local rInfo = FormatItem(sData.data.reward) -- 正常道具
				for k, v in pairs(rInfo) do
					table.insert(rData, v)
				end

				-- 活动道具
				local shopProp = self:getShopPropInfo()
				local rInfo = {}
				rInfo[shopProp.type]={}
				rInfo[shopProp.type][shopProp.key]=price*num
				local acRInfo = FormatItem(rInfo)[1]
				table.insert(rData, acRInfo)

				for m,n in pairs(rData) do
					G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
				end 

				G_showRewardTip(rData,true)
			end
			
			self:updateData(sData.data.zhp)

			if callback then
				callback()
			end
		elseif sData.ret == -33003 then
			local appear = self:getAppear()
			local tipStr = getlocal("ac_zhpV"..appear.."_lb_sellLimit")
			G_showTipsDialog(tipStr)

			if callback then
				callback()
			end
		end
	end
	socketHelper:zhp_sellProp(num, price, code, reqCall)
end

-- 兑换道具
function acZhpVoApi:exchangeItem(code, num, idx, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zhp then
			self:updateData(sData.data.zhp)
			if sData.data.reward then
				-- FormatItem2(sData.data.reward, true, true)
				local rTb = FormatItem(sData.data.reward)

				for k, v in pairs(rTb) do
					if v.type == "h" and v.eType=="h" then
						G_refreshHeroData(v)
					else
						G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
					end
				end

				G_showRewardTip(rTb,true)
			end

			if callback then
				callback()
			end

			G_dadian2("ac_zhp_exchangeProp_"..idx, 1)
		end
	end
	socketHelper:zhp_exchange(code, num, idx, reqCall)
end

-- 打开主界面
function acZhpVoApi:showDialog(layerNum, refreshCallFunc)
	local acTitle = "activity_zhpV1_title"
	local tabTb ={getlocal("ac_zhpV1_tab1"), getlocal("ac_zhpV1_tab2")}
	local appearValue = self:getAppear()
	if appearValue >= 2 then
		acTitle = "activity_zhpV"..appearValue.."_title"
		tabTb ={getlocal("ac_zhpV"..appearValue.."_tab1"), getlocal("ac_zhpV"..appearValue.."_tab2")}
	end

	local openDialog=acZhpDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum)
	sceneGame:addChild(vd,layerNum)
end

-- 记录
function acZhpVoApi:showRecordSD(layerNum, closeCallBack)
	local function getCallBack()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpRecordSD"
		local td = acZhpRecordSD:new()
		local titleStr = getlocal("ac_zhpV1_lb_record")
		local appearValue = self:getAppear()
		if appearValue >= 1 then
			titleStr = getlocal("ac_zhpV"..appearValue.."_lb_record")
		end
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, closeCallBack=closeCallBack, dataTb={recordList=self:getBeerBagData()}, noTouch=true}
		td:init(params)
	end
	self:getRecord(getCallBack)
end

-- 分享
function acZhpVoApi:showShareSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpShareSD"
	local td = acZhpShareSD:new()
	local titleStr = getlocal("read_email_report_share")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 480, noTouch=true}
	params.acKey="zhp"
	td:init(params)
end

-- 串门
function acZhpVoApi:showVisitSD(layerNum, closeCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpVisitSD"
	local td = acZhpVisitSD:new()
	local titleStr = getlocal("ac_zhpV1_lb_visit")
	local appearValue = self:getAppear()
	if appearValue >= 1 then
		titleStr = getlocal("ac_zhpV"..appearValue.."_lb_visit")
	end
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 450, closeCallBack=closeCallBack, noTouch=true}
	td:init(params)
end

-- 选择出售数量的弹板
function acZhpVoApi:showSelectSellNumSD(price, maxSellNum, layerNum, closeCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpSelectSellNumSD"
	local td = acZhpSelectSellNumSD:new()
	local titleStr = getlocal("ac_zhpV1_lb_selectNumTitle")
	local appearValue = self:getAppear()
	if appearValue >= 1 then
		titleStr = getlocal("ac_zhpV"..appearValue.."_lb_selectNumTitle")
	end
	local btnInfo = {str=getlocal("ac_zhpV"..appearValue.."_lb_btnSell")}
	local sellItemInfo = self:getSellPropInfo()

	local sellItemInfo = FormatItem(self:getAcCfg("sellProp"))[1]
	sellItemInfo.num = price
	
	local getItemTb = {}

	local shopProp = FormatItem(self:getAcCfg("shopProp"))[1]
	shopProp.num = price
	table.insert(getItemTb, shopProp)
	local otherItemInfo = FormatItem(self:getAcCfg("coin"))[1]
	local coinData = {}
	coinData[otherItemInfo.type]={}
	coinData[otherItemInfo.type][otherItemInfo.key]=self:getAcCfg("perCoin")
	table.insert(getItemTb, FormatItem(coinData)[1])

	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 480, closeCallBack=closeCallBack, noTouch=true, dataTb={sellPrice=price, selectMax=maxSellNum, selectMin=1, btn=btnInfo, getItem=getItemTb, sellItem=sellItemInfo}}
	td:init(params)
end

-- 刷新消耗钻石数量的确认提示
function acZhpVoApi:showConfirmSD(layerNum, costInfo, descStr, confirmCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpRefreshCostSD"
	local td = acZhpRefreshCostSD:new()
	local titleStr = getlocal("ac_zhp_lb_refreshTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 340, closeCallBack=closeCallBack, noTouch=true, dataTb={confirmFun=confirmCallBack, costInfo=costInfo, descStr=descStr}}
	td:init(params)
end

-- 啤酒库数据
function acZhpVoApi:setBeerBagData(data)
	local vo = self:getAcVo()
	if vo then
		vo:setBeerBagData(data)
	end
end

-- 啤酒库数据
function acZhpVoApi:getBeerBagData()
	local vo = self:getAcVo()
	if vo then
		return vo:getBeerBagData()
	end
end

-- 啤酒库是否可以领取
function acZhpVoApi:checkBeerBagCanReward()
	local data = self:getBeerBagData()
	local canReward = false
	if data and SizeOfTable(data) > 0 then
		canReward = true
	end
	return canReward
end