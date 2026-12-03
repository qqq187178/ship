acQxtwVoApi = {
	name="qxtw",
	report={},
}

function acQxtwVoApi:getAcVo()
	return activityVoApi:getActivityVo("qxtw")
end

function acQxtwVoApi:getVersion()
	local acVo = self:getAcVo()
	if acVo and acVo.version then
		return acVo.version
	end
	return 1
end

function acQxtwVoApi:canReward(activeName)
	local flag=self:isDailyFree(activeName)
	if flag==0 then
		return true
	end
	return self:checkTab2Tip(activeName)
end



function acQxtwVoApi:isFree(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo.lastTime and G_isToday(acVo.lastTime)==false then
		return true
	else
		return false
	end
end

function acQxtwVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end


function acQxtwVoApi:getCurrentTaskState()
	local acVo=self:getAcVo()
	local dailyTask=acVo.activeCfg.dailyTask
	local trTb=acVo.tr or {}
	local tkTb=acVo.tk or {}

	local taskTb={}

	for k,v in pairs(dailyTask) do
		-- type
		local index=v.index+1000
		local flag1=false
		-- 是否领取
		for kk,vv in pairs(trTb) do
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
			haveNum=tkTb["t" .. v.type] or 0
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

function acQxtwVoApi:getCostByType(type)
	local acVo=self:getAcVo(activeName)
	if acVo and acVo.activeCfg then
		if type==1 then
			return acVo.activeCfg.cost1
		else
			return acVo.activeCfg.cost2
		end
	end
	return 9999
end

-- 组装所需和所得
function acQxtwVoApi:getExchange()
	local acVo=self:getAcVo()
	if acVo and acVo.activeCfg then
		return acVo.activeCfg.exchange
	end
	return nil
end


-- 0 未领取  1 领取
function acQxtwVoApi:isDailyFree(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo and acVo.c then
		return acVo.c
	end
	return 0
end


function acQxtwVoApi:getMap()
	local acVo=self:getAcVo()
	if acVo and acVo.activeCfg then
		return acVo.activeCfg.map
	end
	return {}
end

function acQxtwVoApi:getGetKey(activeName)
	local acVo=self:getAcVo(activeName)
	local exchange=acVo.activeCfg.exchange
	local getkey
    for k,v in pairs(exchange.get[2]) do
        getkey=k
    end
    return getkey
end


function acQxtwVoApi:updateSpecialData(data)
	local vo = self:getAcVo()
	if vo then
		vo:updateSpecialData(data)
	end
end


function acQxtwVoApi:showRewardDialog(rewardlist,layerNum,rewardPromptStr,promptColor,bottomStr)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"    
	local titleStr=getlocal("activity_wheelFortune4_reward")
	local content={}
	for k,v in pairs(rewardlist) do
		table.insert(content,{award=v})                        
	end
	acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,560),CCRect(130,50,1,1),titleStr,rewardPromptStr,bottomStr,content,false,layerNum+1,nil,getlocal("confirm"),nil,nil,nil,nil,true,false)
end

function acQxtwVoApi:refreshClear()
	local vo=self:getAcVo()
	vo.lastTime=base.serverTime
	vo.c=0
	vo.tr={}
	vo.tk={}
end

function acQxtwVoApi:socketQxtw(cmd,rand,count,refreshFunc,tid)
	local function callBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data["qxtw"] then
				self:updateSpecialData(sData.data["qxtw"])
			end
			local reward={}
			local report
			if sData and sData.data and sData.data.report then
				report=sData.data.report
			end

			if sData and sData.data and sData.data.reward then
				local item=FormatItem(sData.data.reward)
				for k,v in pairs(item) do
					table.insert(reward,v)
					G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
				end
			end

			-- 设置log
			if rand then
				local oneReport={}
				oneReport[1]=1
				if rand==3 then
					oneReport[1]=5
				end
				oneReport[2]=sData.data.reward
				oneReport[3]=sData.ts
				if self.report["qxtw"] and self.report["qxtw"]==1 then
					self:setLog(oneReport)
				end
			end

			-- sData.data.qxtw={}
            --sData.data.qxtw.hReward={{p={p965=1}}}
			local bottomStr=""
            if base.harmonyversion==1 and sData.data.qxtw and sData.data.qxtw.hReward then
                local rd=FormatItem(sData.data.qxtw.hReward[1])[1]
                G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
            end

			if refreshFunc then
				refreshFunc(reward,report,bottomStr)
			end
		end
	end
	socketHelper:activityQxtw(cmd,rand,count,callBack,tid)
end

function acQxtwVoApi:setLog(report)
	local acVo = self:getAcVo()
	if acVo.log==nil then
		acVo.log={}
	end
	table.insert(acVo.log,1,report)
	if SizeOfTable(acVo.log)>10 then
		table.remove(acVo.log)
	end
end

function acQxtwVoApi:superEquipCompose(refreshFunc)
	local function callBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data["qxtw"] then
				self:updateSpecialData(sData.data["qxtw"])
			end
			local reward={}
			if sData and sData.data and sData.data.reward then
				local item=FormatItem(sData.data.reward)
				for k,v in pairs(item) do
					table.insert(reward,v)
					G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
				end
			end
			if refreshFunc then
				refreshFunc(reward)
			end
		end
	end
	local cmd="active.quanxiantuwei.change"
	socketHelper:activityQxtw(cmd,nil,1,callBack)
end

function acQxtwVoApi:getLog(refreshFunc)
	local function callback(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if sData and sData.data and sData.data.log then
				self:updateData(sData.data)
			end
			self.report["qxtw"]=1
			if refreshFunc then
				refreshFunc()
			end
		end
	end
	if self.report["qxtw"]==nil then
		local cmd="active.quanxiantuwei.getlog"
		socketHelper:activityQxtw(cmd,nil,nil,callback)
	else
		if refreshFunc then
			refreshFunc()
		end
	end
end

function acQxtwVoApi:showLogRecord(layerNum)
	local acVo = self:getAcVo()
	if acVo.log==nil or SizeOfTable(acVo.log)==0 then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_qxtw_logcare"),30)
        do return end
	end

	local record={}
	for k,v in pairs(acVo.log) do
		local color=G_ColorWhite
		local desc=getlocal("activity_qxtw_logdes",{v[1]})
		for k2,v2 in pairs(v[2]) do
			if k2=="se" then
				v[2].se2=v[2].se
				v[2].se=nil
			end
		end
		local reward=FormatItem(v[2],nil,true)
		table.insert(record,{award=reward,time=v[3],desc=desc,colorTb={color}})
	end

    local function confirmHandler()
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,layerNum+1,confirmHandler,false,10)
end

function acQxtwVoApi:showAllreward(layerNum)
	local acVo = self:getAcVo()
	if not acVo then
		return 
	end
	local record={}
	for k,v in pairs(acVo.activeCfg.reward) do

		local color=G_ColorWhite
		local desc=getlocal("activity_qxtw_rewardDes" .. k)
		for k2,v2 in pairs(v) do
			if k2=="se" then
				v.se2=v.se
				v.se=nil
			end
		end
		local reward=FormatItem(v,nil,true)

		table.insert(record,{award=reward,time=nil,desc=desc,colorTb={color}})
	end

    local function confirmHandler()
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("local_war_help_title9"),record,false,layerNum+1,confirmHandler,true,0)
end

function acQxtwVoApi:checkTab2Tip(activeName)
	local acVo=self:getAcVo(activeName)
	if acVo then
		if acVo.activeCfg and acVo.activeCfg.dailyTask then
			local dailyTask=acVo.activeCfg.dailyTask

			local trTb=acVo.tr or {}
			local tkTb=acVo.tk or {}

			for k,v in pairs(dailyTask) do
				local flag1=false
				-- 是否领取
				for kk,vv in pairs(trTb) do
					if vv==v.index then
						flag1=true -- 已领取
						break
					end
				end

				if not flag1 then
					-- 是否完成未领取
					local haveNum=tkTb["t" .. v.type] or 0 -- 已经完成的数量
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

-- true 跳转第一个页签  false:军徽
function acQxtwVoApi:getGoFlag()
	local acVo=self:getAcVo()
	if acVo then
		if acVo.activeCfg and acVo.activeCfg.dailyTask then
			local dailyTask=acVo.activeCfg.dailyTask
			local trTb=acVo.tr or {}
			local tkTb=acVo.tk or {}
			local flag=false
			for k,v in pairs(dailyTask) do
				if v.type~=2 then
					local haveNum=tkTb["t" .. v.type] or 0 -- 已经完成的数量
					local needNum=v.needNum
					if needNum>haveNum then
						return false
					end
				else
					local haveNum=tkTb["t" .. v.type] or 0 -- 已经完成的数量
					local needNum=v.needNum
					if needNum>haveNum then
						flag=true
					end
				end
			end
			return flag
		end
	end

	return false
end



function acQxtwVoApi:clearAll()
	self.report={}
end


