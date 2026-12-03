acOpenyearVoApi = {
	name="",
	report={},
}

function acOpenyearVoApi:setActiveName(name)
	self.name=name
end

function acOpenyearVoApi:getActiveName()
	return self.name
end

function acOpenyearVoApi:getAcVo(activeName)
	if activeName==nil then
		activeName=self:getActiveName()
	end
	return activityVoApi:getActivityVo(activeName)
end

function acOpenyearVoApi:getVersion()
	local acVo = self:getAcVo()
	if acVo and acVo.version then
		return acVo.version
	end
	return 1
end

function acOpenyearVoApi:canReward(activeName)
	local acVo=self:getAcVo("openyear2024")

	if acVo and acVo.lastTime and not G_isToday(acVo.lastTime) then
		print(11111111)
	    acVo.lastTime=base.serverTime
		acVo.c=0
		acVo.v=0
		acVo.f=0
		acVo.ff={}
		acVo.dt={}
		acVo.df={}
		acVo.rf={}
	end
	-- --每日领取
	-- if acVo and acVo.c and acVo.c==0 then
	-- 	return true
	-- end
	--礼盒
	if acVo and acVo.p then
		for k,v in pairs(acVo.p) do
			if v and v>0 then
				return true
			end
		end
	end
	if acVo and acVo.activeCfg then
		
		-- G_dayin(acVo)
			

		--每日进度条
		local needLuck=acVo.activeCfg.needLuck
		local ffTb=acVo.ff or {}
		local fNum=acVo.f or 0
		for m,n in pairs(needLuck) do
			if fNum>=n then--达到目标
				local isFind = false
				for k,v in pairs(ffTb) do
					if v==m then
						isFind=true--已经领取
					end
				end
				if isFind==false then
					return true--未领取
				end
			end
		end
		
		--充值奖励
		local needMoney=acVo.activeCfg.needMoney
		local rfTb=acVo.rf or {}
		local vNum=acVo.v or 0
		for m,n in pairs(needMoney) do
			if vNum>=n then--达到目标
				local isFind = false
				for k,v in pairs(rfTb) do
					if v==m then
						isFind=true--已经领取
					end
				end
				if isFind==false then
					return true--未领取
				end
			end
		end
		--任务
		local dailyTask=acVo.activeCfg.dailyTask
		local dfTb=acVo.df or {}
		local dtTb=acVo.dt or {}
		for m,n in pairs(dailyTask) do
			if dtTb[n.key] and dtTb[n.key]>=n.needNum then--达到目标
				local isFind = false
				for k,v in pairs(dfTb) do
					if v==m then
						isFind=true--已经领取
					end
				end
				if isFind==false then
					return true--未领取
				end
			end
		end
	end
	return false
end



function acOpenyearVoApi:isFree(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo.lastTime and G_isToday(acVo.lastTime)==false then
		return true
	else
		return false
	end
end

function acOpenyearVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acOpenyearVoApi:getCurrentTaskState()
	local acVo=self:getAcVo()
	local dailyTask=acVo.activeCfg.dailyTask
	local dfTb=acVo.df or {}
	local dtTb=acVo.dt or {}

	local taskTb={}

	for k,v in pairs(dailyTask) do
		local typeStr=v.key
		local index=v.index+1000
		local flag1=false
		-- 是否领取
		for kk,vv in pairs(dfTb) do
			if vv==v.index then
				flag1=true -- 已领取
				break
			end
		end

		local haveNum -- 已经完成的数量
		if flag1 then
			index=v.index+10000
			haveNum=v.needNum
		else
			-- 是否完成未领取
			haveNum=dtTb[v.key] or 0
			local needNum=v.needNum
			if haveNum>=needNum then
				index=v.index
				haveNum=needNum
			end
		end

		-- 完成（已领取） index=v.index+10000
		-- 未完成 index=v.index+1000
		-- 可领取 index=v.index
		table.insert(taskTb,{index=index,value=v,haveNum=haveNum})
		
	end

	local function sortFunc(a,b)
		return a.index<b.index
	end
	table.sort(taskTb,sortFunc)
	return taskTb
end

-- 1 未完成 2 可领取 3 已领取
function acOpenyearVoApi:getRechargeState(id,activeName)
	local acVo=self:getAcVo(activeName)
	local needMoney=acVo.activeCfg.needMoney
	if id > SizeOfTable(needMoney) or id <= 0 then
		return 1
	end
	local rfTb=acVo.rf or {}
	local vNum=acVo.v or 0
	for k,v in pairs(rfTb) do
		if v==id then
			return 3
		end
	end
	if vNum>=needMoney[id] then
		return 2
	end
	return 1

end

-- 1 未完成 2 可领取 3 已领取
function acOpenyearVoApi:getLuckState(id)
	local acVo=self:getAcVo()
	local needLuck=acVo.activeCfg.needLuck
	local ffTb=acVo.ff or {}
	local fNum=acVo.f or 0
	for k,v in pairs(ffTb) do
		if v==id then
			return 3
		end
	end
	if fNum>=needLuck[id] then
		return 2
	end
	return 1

end

function acOpenyearVoApi:getNeedMoneyAndReward()
	local function reset(t)
		local s = SizeOfTable(t)
		local i, j = 1, s 
		while i < j do
			t[i], t[j] = t[j], t[i]
			i = i + 1
			j = j - 1
		end
		return t
	end
	local acVo=self:getAcVo()
	-- return acVo.activeCfg.needMoney,acVo.activeCfg.recharge
	local needMoney,recharge = G_clone(acVo.activeCfg.needMoney), G_clone(acVo.activeCfg.recharge)
	local needMoney_1,recharge_1 = reset(needMoney), reset(recharge)
	return needMoney_1,recharge_1
end

function acOpenyearVoApi:getLuckyAndBagReward()
	local acVo=self:getAcVo()
	return acVo.activeCfg.luckReward,acVo.activeCfg.needLuck,acVo.activeCfg.bagReward
end

-- 0 未领取  1 领取
function acOpenyearVoApi:GetCommonFdState(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo and acVo.c then
		return acVo.c
	end
	return 0
end

-- 获得每种福包的数量
function acOpenyearVoApi:getP()
	local acVo=self:getAcVo()
	if acVo and acVo.p then
		return acVo.p
	end
	return {}
end

-- 获得福气值
function acOpenyearVoApi:getF()
	local acVo=self:getAcVo()
	if acVo and acVo.f then
		return acVo.f
	end
	return 0
end

-- 获得当前充值金币
function acOpenyearVoApi:getV()
	local acVo=self:getAcVo()
	if acVo and acVo.v then
		return acVo.v
	end
	return 0
end

function acOpenyearVoApi:setV(addMoney)
	local acVo=self:getAcVo()
	if acVo then
		-- acVo.v=(acVo.v or 0) + addMoney
	end
end

function acOpenyearVoApi:socketOpenyear(action,refreshFunc,tid,count,cid)
	local function callBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data[self.name] then
				self:updateData(sData.data[self.name])
			end
			local reward={}
			local fqNum=0
			if sData and sData.data and sData.data.report then
				local item=FormatItem(sData.data.report[1][1])
				for k,v in pairs(item) do
					G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
					table.insert(reward,v)
				end
				
				fqNum=sData.data.report[1][2]
				if fqNum and fqNum>0 then		--添加福气道具到奖励
					local acVo=self:getAcVo()
					local fqItem=FormatItem(acVo.activeCfg.acProp1C)[1]
					fqItem.num = fqNum
					table.insert(reward,fqItem)
				end
				if self.report[self.name] and self.report[self.name]==1 then
					for k,v in pairs(sData.data.report) do
						self:setLog(v)
					end
				end
			end
			if sData and sData.data and sData.data.reward then
				local item=FormatItem(sData.data.reward)
				
				for k,v in pairs(item) do
					if v.key=="p3334" then
					else
						table.insert(reward,v)
						G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
					end
				end
			end
			if sData and sData.data and sData.data.p then
				for k,v in pairs(sData.data.p) do
					-- local sbRwarad = {p={{p3331=1,index=1}}}
					-- local item=FormatItem(sbRwarad)
					local resId=RemoveFirstChar(k)
					local item= self:getFdProp(tonumber(resId))
					item.num = v
					-- item[1].name=getlocal("activity_openyear_fd_title" .. resId)
					-- item[1].desc="activity_openyear_fd_des" .. resId
					-- item[1].num=v
					-- item[1].pic="openYear_box_p333" .. (resId+5) .. ".png"
					table.insert(reward,item)
				end
			end
			if refreshFunc then
				refreshFunc(reward,fqNum)
			end
		end
	end
	socketHelper:activityOpenyear(action,callBack,tid,count,cid)

end

function acOpenyearVoApi:updateSpecialData(data)
	local vo = self:getAcVo()
	if vo then
		vo:updateSpecialData(data)
	end
end




function acOpenyearVoApi:getLog(refreshFunc)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.log then
				self:updateData(sData.data)
			end
			self.report[self.name]=1
			if refreshFunc then
				refreshFunc()
			end
		end
	end
	if self.report[self.name]==nil then
		local action="getlog"
		socketHelper:activityOpenyear(action,callback)
	else
		if refreshFunc then
			refreshFunc()
		end
	end
end

function acOpenyearVoApi:showLogRecord(layerNum)
	local acVo = self:getAcVo()
	if acVo.log==nil or SizeOfTable(acVo.log)==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_openyear_noRecord"),30)
        do return end
	end

	local record={}
	for k,v in pairs(acVo.log) do
		local color=G_ColorWhite     --ac_openyear2024_gift_name1
		local fdNum = v[5] or 1
		local desc=getlocal("activity_openyear2024_log_des",{fdNum,getlocal("ac_openyear2024_gift_name" .. v[3])})
		local reward=FormatItem(v[1],nil,true)
		local fqNum = v[2] or 0
		if fqNum and fqNum>0 then		--添加福气道具到奖励
			local fqItem=FormatItem(acVo.activeCfg.acProp1C)[1]
			fqItem.num = fqNum
			table.insert(reward,1,fqItem)
		end
		table.insert(record,{award=reward,time=v[4],desc=desc,colorTb={color}})
	end

    local function confirmHandler()
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,layerNum+1,confirmHandler,true,10)
end


function acOpenyearVoApi:setLog(report)
	local acVo = self:getAcVo()
	if acVo.log==nil then
		acVo.log={}
	end
	table.insert(acVo.log,1,report)
	if SizeOfTable(acVo.log)>10 then
		table.remove(acVo.log)
	end
	
end

function acOpenyearVoApi:showRewardDialog(rewardlist,layerNum,fqNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"    
	local titleStr=getlocal("activity_wheelFortune4_reward")
	local content={}
	for k,v in pairs(rewardlist) do
		table.insert(content,{award=v})                        
	end
	local rewardPromptStr=nil
	if fqNum and fqNum~=0 then
		rewardPromptStr=getlocal("activity_openyear_fetFQNum_des",{fqNum})
	end
	local newTitleSpStr = "openYear_award_title_bkg.png"
	acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,560),CCRect(130,50,1,1),titleStr,rewardPromptStr,nil,content,false,layerNum+1,nil,getlocal("confirm"),nil,nil,nil,nil,true,false,newTitleSpStr)
end

function acOpenyearVoApi:showRewardKu(title,layerNum,reward,desStr,titleColor,btnStr,btnCall)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearSmallDialog"

    local height=540
    local tvHeight=250
    local rewardTb=FormatItem(reward[1])
    if SizeOfTable(rewardTb)<5 then
    	height=height-125
    	tvHeight=125
    end
    acOpenyearSmallDialog:showOpenyearRewardDialog("TankInforPanel.png",CCSizeMake(550,height),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,layerNum+1,reward,title,desStr,tvHeight,titleColor,btnStr,btnCall)
end

function acOpenyearVoApi:refreshClear()
	local vo=self:getAcVo()
	vo.lastTime=base.serverTime
	vo.c=0
	vo.v=0
	vo.f=0
	vo.ff={}
	vo.dt={}
	vo.df={}
	vo.rf={}
end


function acOpenyearVoApi:checkTab2Tip(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo then
		if acVo.activeCfg and acVo.activeCfg.needMoney then
			local needMoney=acVo.activeCfg.needMoney
			for k,v in pairs(needMoney) do
				local flag=self:getRechargeState(k,activeName)
				if flag==2 then
					return true
				end
			end
		end
	end
	return false
end

function acOpenyearVoApi:checkTab3Tip(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo then
		if acVo.activeCfg and acVo.activeCfg.dailyTask then
			local dailyTask=acVo.activeCfg.dailyTask
			local dfTb=acVo.df or {}
			local dtTb=acVo.dt or {}

			for k,v in pairs(dailyTask) do
				local flag1=false
				-- 是否领取
				for kk,vv in pairs(dfTb) do
					if vv==v.index then
						flag1=true -- 已领取
						break
					end
				end

				if not flag1 then
					-- 是否完成未领取
					local haveNum=dtTb[v.key] or 0 -- 已经完成的数量
					local needNum=v.needNum
					if haveNum>=needNum then
						return true
					end
				end
			end
		end
	end
	return false
end

function acOpenyearVoApi:checkF(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo and acVo.activeCfg then
		local needLuck = acVo.activeCfg.needLuck
		local fNum=acVo.f
		local ffTb=acVo.ff or {}
		if needLuck and fNum and ffTb then
			local flagNum=SizeOfTable(needLuck)
			for k,v in pairs(needLuck) do
				if fNum<v then
					flagNum=k-1
					break
				end
			end
			if SizeOfTable(ffTb)<flagNum then
				return true
			end

		end

	end
	return false
end

function acOpenyearVoApi:showOyRewardDialog(params) 
    require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearRewardDialog"
    local td = acOpenyearRewardDialog:new()
    local initData = {
        layerNum = params.layerNum + 5,
        titleStr = "",
        bkg = "BlackBg.png",
        -- noTouch = false,
        isUseAmi = true,
        closeUseAmi = true,
        closeCallBack = params.closeCallBack,
        dataTb = params.dataTb,
    }
    td:init(initData)
end

function acOpenyearVoApi:showFdRewardDialog(params) 
    require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearFdRewardDialog"
    local td = acOpenyearFdRewardDialog:new()
    local initData = {
        layerNum = params.layerNum + 5,
        titleStr = "",
        isUseAmi = true,
        closeUseAmi = true,
        closeCallBack = params.closeCallBack,
        dataTb = params.dataTb,
    }
    td:init(initData)
end

--获得道具配置
function acOpenyearVoApi:getPropCfg(type)
	local acVo=self:getAcVo()
	local arr = {acVo.activeCfg.acProp1C,acVo.activeCfg.acProp2C,acVo.activeCfg.acProp3C}
	return arr[type]
end

--获得福袋道具
function acOpenyearVoApi:getChooseProp()
	local acVo=self:getAcVo()
	-- local chooseProp={openyear2024 = {{a4=1,index=1},{a5=1,index=2},{a6=1,index=3},{a7=1,index=4}}}
	-- local rd = FormatItem(chooseProp,nil,true)
	local rd = FormatItem(acVo.activeCfg.chooseProp,nil,true)
	return rd
end

--是否是可选福袋道具
function acOpenyearVoApi:isOptionalProp(item)
	local acVo=self:getAcVo()
	local rd = FormatItem(acVo.activeCfg.acProp3C,nil,true)[1]
	return rd.key == item.key
end

--获取福袋选择的类型
function acOpenyearVoApi:getRechargeRecordType(idx,isSever)
	local acVo=self:getAcVo()
	local cf = acVo.cf
	if isSever then			--已经领取过的 取后端数据 前端非正常退出保存不到数据到本地
		if cf and cf[idx] then
			return cf[idx]
		else
			return 0
		end
	else
		return acVo.recordRecharge[idx]
	end
end

--设置福袋选择状态
function acOpenyearVoApi:setRechargeRecordState(idx,type)
	local acVo=self:getAcVo()
	acVo.recordRecharge[idx] = type
end

--获取制定福袋道具
function acOpenyearVoApi:getFdProp(idx)
	local acVo=self:getAcVo()
	local rd = FormatItem(acVo.activeCfg.chooseProp,nil,true)[idx]
	-- local chooseProp={openyear2024 = {{a4=1,index=1},{a5=1,index=2},{a6=1,index=3},{a7=1,index=4}}}
	-- local rd = FormatItem(chooseProp,nil,true)[idx]
	return rd
end

function acOpenyearVoApi:getRechargePropNum(idx)
	local acVo=self:getAcVo()
	local num = 0
	local cfg = acVo.activeCfg.recharge[idx]
	local rd = FormatItem(cfg,nil,true)
	for k,v in pairs(rd) do
		local able = self:isOptionalProp(v)
		if able then
			num = v.num
		end
	end
	return num
end

--选择过的福袋储存到本地
function acOpenyearVoApi:saveLocalRecordRecharge(tab)
	local acVo=self:getAcVo()
	local tab = tab or acVo.recordRecharge
    local zoneId = base.curZoneID -- 服id
	local st = ""
	if acVo and acVo.st then
		st = acVo.st
	end
    local key = "openyear2024_recordRecharge" .. zoneId .. st
    local str = G_Json.encode(tab)
    G_setCache(key,str)
end

function acOpenyearVoApi:getLocalRecordRecharge()
    local sData
    local zoneId = base.curZoneID -- 服id
	local acVo=self:getAcVo()
	local st = ""
	if acVo and acVo.st then
		st = acVo.st
	end
    local key = "openyear2024_recordRecharge" .. zoneId .. st
    local responseStr = G_getCache(key)
    if responseStr and responseStr~="" then
        sData=G_Json.decode(responseStr)
    end
    return sData
end

function acOpenyearVoApi:formatFdReward(tab)
	local temp = {}
	local idx  = 1
	local index = 1
	for k, v in pairs(tab) do
		if not temp[idx] then
			temp[idx] = {}
		end
		temp[idx][index] = v
		index = index + 1
		if index == 6 then
			index = 1
			idx = idx + 1
		end
	end
	return temp
end

function acOpenyearVoApi:clearAll()
	self.name=""
	self.report={}
end


function acOpenyearVoApi:showDialog(layerNum, callFunc, titleKey)
	-- require "luascript/script/game/gamemodel/activity/acOpenyearVo"
	-- require "luascript/script/game/gamemodel/activity/acOpenyearVoApi"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearDialog"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearTab1"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearTab2"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acOpenyearTab3"
	local vo=self:getAcVo()
	local acTitle
	local openDialog=acOpenyearDialog:new()
	local tabTb
	acTitle = getlocal("activity_openyear2024_title")
	if titleKey then
		acTitle = titleKey
	end
	tabTb ={getlocal("activity_openyear_tab1"),getlocal("recharge"),getlocal("task")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end