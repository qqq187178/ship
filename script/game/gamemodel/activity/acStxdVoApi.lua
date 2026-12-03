acStxdVoApi={
	log = {}, -- 税
	log2 = {} -- 道具回收的收入
}

function acStxdVoApi:getAcVo()
	return activityVoApi:getActivityVo("stxd")
end

function acStxdVoApi:clearAll()
	self:resetIncomeLog()
end

function acStxdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acStxdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acStxdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		return false
	end
	return true
end

function acStxdVoApi:canReward()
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
function acStxdVoApi:getTimeStr()
	local str="" -- 活动时间
	local str2=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
		str2 = activityVoApi:getActivityTimeStr(vo.et-86400+60, vo.et)
	end
	return str, str2
end

-- 活动配置
function acStxdVoApi:getAcCfg(key)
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
function acStxdVoApi:getAppear()
	local appearValue = 1
	local vo=self:getAcVo()
	if vo and vo.appear then
		appearValue = vo.appear
	end
	return appearValue
end

-- 活动道具数量
function acStxdVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

function acStxdVoApi:addAcItem(key, num)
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
function acStxdVoApi:getSelfCode()
	local vo=self:getAcVo()
	if vo then
		return vo.shareCode
	end
end

-- 存储当前杂货铺的分享码
function acStxdVoApi:getCurZHPCode()
	local vo=self:getAcVo()
	if vo.curCode then
		return vo.curCode
	else
		return self:getSelfCode()
	end
end

-- 获取当前杂货铺的分享码
function acStxdVoApi:setCurZHPCode(shareCode)
	local vo=self:getAcVo()
	if shareCode then
		vo.curCode = shareCode
	else
		vo.curCode = self:getSelfCode()
	end
end

-- 上一个杂货铺的刷新时间（判断分享码是不是上一天的了）
function acStxdVoApi:getLastShopRTime()
	local vo=self:getAcVo()
	if vo.lastShopRT then
		return vo.lastShopRT
	end
end

function acStxdVoApi:setLastShopRTime(rt)
	local vo=self:getAcVo()
	if rt then
		vo.lastShopRT = rt
	end
end

-- 自己集市的收购价格
function acStxdVoApi:getSelfPrice()
	local vo=self:getAcVo()
	if vo then
		return vo.price
	end
end

-- 判断是不是有没有领取的代币奖励
function acStxdVoApi:checkHasOtherCoin()
	local otherCoinNum = 0

	return otherCoinNum
end

-- 自己在别人店里售卖麻布的记录
function acStxdVoApi:getSelfLog()
	local vo = self:getAcVo()
	local log = {}
	if vo and vo.pkinfo then
		log = vo.pkinfo
	end
	return log
end

-- 获取任务的配置
function acStxdVoApi:getAcTaskCfg(taskIndex)
	if taskIndex then
		return self:getAcCfg("taskList")[taskIndex]
	else
		return self:getAcCfg("taskList")
	end
end

-- 判断某个成就任务可以领奖的状态 0  可领奖  1  未完成   2  已领取
function acStxdVoApi:getTaskStatus(taskIndex)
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
function acStxdVoApi:checkHasTaskR()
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
function acStxdVoApi:getAcTaskInfo()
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
function acStxdVoApi:getCurRefreshNum()
	local curRefrshNum = 0
	local vo = self:getAcVo()
	if vo and vo.refreshNum then
		curRefrshNum = vo.refreshNum
	end
	return curRefrshNum
end

-- 获取自己杂货铺商店刷新组要的钻石数量
function acStxdVoApi:getRefreshCost()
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


-- 是不是领奖期
function acStxdVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- 刷新的零点时间戳
function acStxdVoApi:getWT()
	local vo = self:getAcVo()
	if vo then
		return vo.wt 
	end
end

-- 可以出售的道具配置信息
function acStxdVoApi:getSellPropInfo()
	return FormatItem(self:getAcCfg("sellProp"))[1]
end

-- 商店代币的道具配置信息
function acStxdVoApi:getShopPropInfo()
	return FormatItem(self:getAcCfg("shopProp"))[1]
end

-- 获取某个分组的商品数据
function acStxdVoApi:getShopByGroup(gid)
	return self:getAcCfg("shopList")[gid]
end

-- 商品购买次数
function acStxdVoApi:getShopPropBuyTimes(gid, itemIndex)
	local vo = self:getAcVo()
	local buyTime = 0
	if vo and vo.shopBuyTimes and vo.shopBuyTimes[gid] and vo.shopBuyTimes[gid]["i"..itemIndex] then
		buyTime = vo.shopBuyTimes[gid]["i"..itemIndex]
	end
	return buyTime
end

-- 某组商店解锁了没
function acStxdVoApi:checkShopUnlock(gid)
	local isUnlock = false
	local needNum = self:getAcCfg("sUnlock")[gid]
	local acVo = self:getAcVo()
	if acVo and activityVoApi:isStart(acVo) == true then
		local costCoin = acVo.costCoin or 0
		isUnlock = (costCoin >= needNum)
	end
	return isUnlock, needNum
end

-- 刷新接口
function acStxdVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.stxd then
			self:updateData(sData.data.stxd)
			if callback then
				callback()
			end
		end
	end
	socketHelper:stxd_refresh(realSwitchSubTab)
end

-- 任务奖励
function acStxdVoApi:getTaskReward(tIndex, callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.stxd then
			self:updateData(sData.data.stxd)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callback then
				callback()
			end

			eventDispatcher:dispatchEvent("stxd.uiRefresh",{})

			G_dadian2("ac_stxd_taskReward_"..tIndex, 1)
		end
	end
	socketHelper:stxd_task(tIndex, realSwitchSubTab)
end

-- 贝壳的收入log
function acStxdVoApi:getRecord(callback)
	local function reqCallFunc(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and (sData.data.pkinfo or sData.data.pkinfo2) then
			self.log = sData.data.pkinfo or {}
			self.log2 = sData.data.pkinfo2 or {}
			local hasRecord = false
			if sData.data.pkinfo and next(sData.data.pkinfo) then -- 税
				hasRecord = true
			end
			if hasRecord == false and sData.data.pkinfo2 and next(sData.data.pkinfo2) then -- 回收的
				hasRecord = true
			end
			if callback then
				callback(sData.data.pkinfo, sData.data.pkinfo2, hasRecord)
			end

			eventDispatcher:dispatchEvent("stxd.logRefresh",{})
		end
	end
	socketHelper:stxd_log(reqCallFunc)
end

function acStxdVoApi:getIncomeLog()
	return self.log or {}, self.log2 or {}
end

function acStxdVoApi:resetIncomeLog()
	self.log = {}
	self.log2 = {}
end

-- 领贝壳
function acStxdVoApi:receiveCoin(callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.stxd then
			if sData.data.getbk then -- 领取到的商店代币
				local shopProp = self:getShopPropInfo()
				local rData = {}
				rData[shopProp.type]={}
				rData[shopProp.type][shopProp.key]=sData.data.getbk
				FormatItem2(rData, true, true)
			end
			self:updateData(sData.data.stxd)

			if callback then
				callback()
			end
		end
	end
	socketHelper:stxd_getCoin(reqCall)
end

-- 根据code获取杂货铺信息
function acStxdVoApi:getZhpInfo(code, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.stxdinfo then
			if sData.data.stxdinfo then
				if callback then
					callback(sData.data.stxdinfo)
				end

				if sData.data.stxdinfo.dt then
					self:setLastShopRTime(sData.data.stxdinfo.dt)
				end
			else
				self:setCurZHPCode()
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zhp_lb_codeInvalid"),30)
			end
		end
	end
	socketHelper:stxd_shopInfo(code, reqCall)
end

-- 刷新自己的商店数据
function acStxdVoApi:refreshShop(gemCount, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.stxd then
			self:updateData(sData.data.stxd)

			-- 刷新钻石数量
			playerVoApi:setGems(playerVoApi:getGems()-gemCount)

			if callback then
				callback()
			end
		end
	end
	socketHelper:stxd_refreshShop(gemCount, reqCall)
end

-- 出售道具
function acStxdVoApi:sellProp(num, price, code, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.stxd then
			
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
			
			self:updateData(sData.data.stxd)

			if callback then
				callback()
			end
		elseif sData and sData.ret == -33003 then
			G_showTipsDialog(getlocal("ac_stxd_sellLimit"))

			if callback then
				callback()
			end
		end
	end
	socketHelper:stxd_sellProp(num, price, code, reqCall)
end

-- 兑换道具
function acStxdVoApi:exchangeItem(gid, itemIdx, callback)
	local function reqCall(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.stxd then
			self:updateData(sData.data.stxd)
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

			G_dadian2("ac_stxd_exchangeProp_"..gid.."_"..itemIdx, 1)
		end
	end
	socketHelper:stxd_exchange(gid, 1, itemIdx, reqCall)
end

-- 打开主界面
function acStxdVoApi:showDialog(layerNum, refreshCallFunc)
	local acTitle = "activity_stxd_title"
	local tabTb ={getlocal("ac_stxd_tab1"), getlocal("ac_stxd_tab2")}
	local appearValue = self:getAppear()
	if appearValue >= 2 then
		acTitle = "activity_stxdV"..appearValue.."_title"
		tabTb ={getlocal("ac_stxdV"..appearValue.."_tab1"), getlocal("ac_stxdV"..appearValue.."_tab2")}
	end

	local openDialog=acStxdDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum)
	sceneGame:addChild(vd,layerNum)
end

-- 记录
function acStxdVoApi:showRecordSD(layerNum, selfLog, otherLog)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acStxdRecordSD"
	local td = acStxdRecordSD:new()
	local titleStr = getlocal("ac_stxdV1_sellLog")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 608, dataTb={selfLog=selfLog, otherLog=otherLog}, noTouch=true}
	td:init(params)
end

-- 商店
function acStxdVoApi:showShopSD(layerNum, callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acStxdShopSD"
	local td = acStxdShopSD:new()
	local titleStr = ""

	local sdH = 805
	local acVo = acStxdVoApi:getAcVo()
    if acVo and acVo.version == 3 then
        sdH = 870
    end

	local params = {layerNum = layerNum, titleStr = titleStr, closeCallBack=callBack, width = 532, height = sdH}
	td:init(params)
end

-- 分享
function acStxdVoApi:showShareSD(layerNum)
	local price = self:getSelfPrice()
	local sellProp = self:getSellPropInfo()
	local getProp = self:getShopPropInfo()

	require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpShareSD"
	local td = acZhpShareSD:new()
	local titleStr = getlocal("read_email_report_share")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 480, noTouch=true}
	params.acKey = "stxd"
	params.shopProp = sellProp
	params.price = price
	params.priceDesc = getlocal("ac_stxd_priceDesc")
	params.shareDesc = getlocal("ac_stxd_sellDesc", {self:getAcCfg("rate")*100})
	params.shareMsg = getlocal("ac_stxd_shareMsg", {price, sellProp.name, getProp.name})
	params.shareCode = self:getSelfCode()
	params.wt = self:getWT()
	td:init(params)
end

-- 串门
function acStxdVoApi:showVisitSD(layerNum, closeCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpVisitSD"
	local td = acZhpVisitSD:new()
	local titleStr = getlocal("ac_zhpV1_lb_visit")
	local descStr = getlocal("ac_stxd_visitDesc")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 450, visitDesc=descStr, closeCallBack=closeCallBack, noTouch=true}
	td:init(params)
end

-- 选择出售数量的弹板
function acStxdVoApi:showSelectSellNumSD(price, maxSellNum, layerNum, closeCallBack, isSelfShop, shopInfo)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acStxdSelectSellNumSD"
	local td = acStxdSelectSellNumSD:new()
	local titleStr = getlocal("ac_stxdV1_shopTitleSelf")
	if isSelfShop == false then
		local ownerName = ""
		if shopInfo then
			ownerName = shopInfo.nickname or ""
		end
		titleStr = getlocal("ac_stxdV1_shopTitleOther", {ownerName})
	end
	local appearValue = self:getAppear()

	local btnInfo = {str=getlocal("crazytank_btn_cs")}
	local sellItemInfo = self:getSellPropInfo()

	local sellItemInfo = FormatItem(self:getAcCfg("sellProp"))[1]
	sellItemInfo.num = price
	
	local getItemTb = {}

	local shopProp = FormatItem(self:getAcCfg("shopProp"))[1]
	shopProp.num = price
	table.insert(getItemTb, shopProp)
	-- local otherItemInfo = FormatItem(self:getAcCfg("coin"))[1]
	-- local coinData = {}
	-- coinData[otherItemInfo.type]={}
	-- coinData[otherItemInfo.type][otherItemInfo.key]=self:getAcCfg("perCoin")
	-- table.insert(getItemTb, FormatItem(coinData)[1])

	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 510, closeCallBack=closeCallBack, noTouch=true, dataTb={isSelfShop=isSelfShop, sellPrice=price, selectMax=maxSellNum, selectMin=1, btn=btnInfo, getItem=getItemTb, sellItem=sellItemInfo, shopInfo=shopInfo}}
	td:init(params)
end

-- 聊天点进来的售卖弹窗
function acStxdVoApi:showSelectSellNumSD2(layerNum, reqCode, shareUid)
	if acStxdVoApi:isRewardTime(true) == true then
		do return end
	end

	local sellPropInfo = self:getSellPropInfo()
	local shopPropInfo = self:getShopPropInfo()
	local sellLimit = self:getAcCfg("sellLimit")
	local ownNum = self:getAcItemNum(sellPropInfo.key)
	local isSelfShop = G_checkIsSameNumber(shareUid, playerVoApi:getUid())

	local function callFunc(rData)
		local shopInfo = rData

		local titleStr = ""
		if shopInfo and shopInfo.nickname then
			titleStr = getlocal("ac_stxdV1_shopTitleOther", {shopInfo.nickname})
		end
		local canSellMaxNum = ownNum
		if isSelfShop == false and shopInfo then
			local curSellNum = shopInfo.selln or 0
			canSellMaxNum = math.min(sellLimit-curSellNum, ownNum)
		end
		local price = shopInfo.price
	
		require "luascript/script/game/scene/gamedialog/activityAndNote/acStxdSelectSellNumSD"
		local td = acStxdSelectSellNumSD:new()
	
		local btnInfo = {str=getlocal("crazytank_btn_cs")}
		local sellItemInfo = self:getSellPropInfo()
	
		local sellItemInfo = FormatItem(self:getAcCfg("sellProp"))[1]
		sellItemInfo.num = 1
		
		local getItemTb = {}
	
		local shopProp = FormatItem(self:getAcCfg("shopProp"))[1]
		shopProp.num = price
		table.insert(getItemTb, shopProp)

		local function selectCallback(selectNum)
			if selectNum and selectNum > 0 then
				local function reqCallFunc()
					local r = {}
					r[shopPropInfo.type] = {}
					r[shopPropInfo.type][shopPropInfo.key] = price*selectNum
					FormatItem2(r, nil, true)
				end
				acStxdVoApi:sellProp(selectNum, price, reqCode, reqCallFunc)
			end
		end   
		local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 510, closeCallBack=selectCallback, noTouch=true, dataTb={isSelfShop=isSelfShop, sellPrice=price, selectMax=canSellMaxNum, selectMin=1, btn=btnInfo, getItem=getItemTb, sellItem=sellItemInfo, shopInfo=shopInfo}}
		td:init(params)
    end
    if isSelfShop == true then
        acStxdVoApi:getZhpInfo(nil, callFunc)
    else
        acStxdVoApi:getZhpInfo(reqCode, callFunc)
    end
end

-- 奖励预览弹板
-- function acStxdVoApi:showRewardPreviewSD(layerNum, rewardCfg, titleStr, descStr, btnStr, btnEnabled)
-- 	require "luascript/script/game/scene/gamedialog/activityAndNote/acJszlgRewardPreviewSD"
-- 	local td = acJszlgRewardPreviewSD:new()
-- 	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 360, dataTb={descStr=descStr, rewardCfg=rewardCfg, btnStr=btnStr, btnEnabled=btnEnabled}}
-- 	td:init(params)
-- end

-- 道具获取途径的弹板
-- function acStxdVoApi:showPropGetWaysSD(layerNum, titleStr, acType, wayTb)
-- 	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
-- 	local td = acFhjtbGetDiceSD:new()
-- 	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb, noTouch=true}}
-- 	td:init(params)
-- end