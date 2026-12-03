require "luascript/script/config/gameconfig/mrthlbCfg"
require "luascript/script/config/gameconfig/gpsjCfg"
require "luascript/script/config/gameconfig/dybjjCfg"
require "luascript/script/config/gameconfig/tjlbCfg"
require "luascript/script/config/gameconfig/dljjCfg"
require "luascript/script/config/gameconfig/techPlanCfg"
acFFAcVoApi=
{

	functionKeys=nil,	--活动对应的功能key	
	allActivity={},
	newAcNums=nil,
	redTipFlag = true, -- 进入游戏默认显示红点
}

function acFFAcVoApi:updateFunctionKeys()
	self.functionKeys={"gpsj","dybjj","mrthlb","tjlb","dljj", "techPlan"}
end

function acFFAcVoApi:getLvLimit()
	local funckeys={
		{key="mrthlb",switch=base.mrthlb,lv=mrthlbCfg.cfg1.levelLimit}, --switch=base.mrthlb
		{key="gpsj",switch=base.gpsjSwitch,lv=gpsjCfg.openLv},
		{key="dybjj",switch=base.dybjj,lv=dybjjCfg.levelLimit},
		{key="tjlb",switch=base.tjlb,lv=tjlbCfg.cfg1.levelLimit},
		{key="techPlan", switch=G_checkSwitchOpen("techPlan")==true and 1 or 0,lv=techPlanCfg.levelLimit},
	}
	-- 因为登录基金全领完之后，页签会不显示，所以需要在最后加，防止页签不显示导致后边的按钮无法点击
	if G_checkSwitchOpen("dljj")==true and acDljjVoApi and acDljjVoApi:allDone() == false then
		local vo = {key="dljj",switch=1,lv=dljjCfg.levelLimit}
		table.insert(funckeys,vo)
	end
	
    local lvLimitMin=130
    for k, v in pairs(funckeys) do
        if v.switch > 0 and v.switch <= base.serverTime then
            if v.lv < lvLimitMin then
                lvLimitMin = v.lv
            end
        end
    end
    return lvLimitMin,funckeys
end

function acFFAcVoApi:formatData(data)
	self:updateFunctionKeys()
	local sortFlag=false
	for k,fKey in pairs(self.functionKeys) do
		if(self:checkOpen(fKey)) then
			local vo=self:getActivityVo(fKey)
			if(vo==nil)then
				sortFlag=true
				self:requireByType(fKey)
				vo=self:getVoByType(fKey):new(fKey)
				table.insert(self.allActivity,vo)
			end
			if(data and data[fKey])then
				sortFlag=true
				vo:updateData(data[fKey])
			end
		end
	end
	self:sortActivity()
end

function acFFAcVoApi:formatActivityListData(data)
	self:updateFunctionKeys()
	for k,fKey in pairs(self.functionKeys) do
		if self:checkOpen(fKey) or (fKey=="nhsc" and data[fKey]) then
			local vo=self:getActivityVo(fKey)
			if(vo==nil)then
				self:requireByType(fKey)
				vo=self:getVoByType(fKey):new(fKey)
                table.insert(self.allActivity,vo)
			end
			if(data and data[fKey])then
				vo:updateData(data[fKey])
			end
		end
	end
end

function acFFAcVoApi:checkOpen(type)
	if type=="dybjj" and playerVoApi:getPlayerLevel()>= dybjjCfg.levelLimit then
		return true
	elseif type=="gpsj" and (taskVoApi:checkIsShowDailyTaskNew()==true) then
		return acGpsjVoApi:isOpen()
	elseif type=="mrthlb" then
		return true
	elseif type=="tjlb" and playerVoApi:getPlayerLevel()>= tjlbCfg.cfg1.levelLimit then
		return true
	elseif type=="dljj" and playerVoApi:getPlayerLevel()>= dljjCfg.levelLimit then
		return true
	elseif type=="techPlan" and playerVoApi:getPlayerLevel()>= techPlanCfg.levelLimit then
		return true
	end
end

function acFFAcVoApi:getActivityVo(key)
	for k,vo in pairs(self.allActivity) do
		if(vo and vo.type==key)then
			return vo
		end
	end
	return nil
end

function acFFAcVoApi:deleteActivityVo(key)
	local num=nil
	for k,vo in pairs(self.allActivity) do
		if(vo and vo.type==key)then
			num=k
			break
		end
	end
	if num~=nil then
		table.remove(self.allActivity,num)
	end
end


function acFFAcVoApi:requireByType(aType)
    if aType=="dybjj" then
    	require "luascript/script/game/gamemodel/activity/acDybjjVo"
		require "luascript/script/game/gamemodel/activity/acDybjjVoApi"
	elseif aType=="gpsj" then
    	require "luascript/script/game/gamemodel/activity/acGpsjVo"
	elseif aType=="mrthlb" then
		require"luascript/script/game/gamemodel/activity/acMrthlbVo"
        require"luascript/script/game/gamemodel/activity/acMrthlbVoApi"
	elseif aType=="tjlb" then
		require"luascript/script/game/gamemodel/activity/acTjlbVo"
        require"luascript/script/game/gamemodel/activity/acTjlbVoApi"
	elseif aType=="dljj" then
		require"luascript/script/game/gamemodel/activity/acDljjVo"
        require"luascript/script/game/gamemodel/activity/acDljjVoApi"
    elseif aType=="techPlan" then
		require"luascript/script/game/gamemodel/activity/acTechPlanVo"
        require"luascript/script/game/gamemodel/activity/acTechPlanVoApi"
	end
end

--对所有活动进行排序, 激活的活动排在未激活的前面, 状态相同的按照functionKeys的先后顺序排
function acFFAcVoApi:sortActivity()
	local function sortFunc(a,b)
		if(a==true and b==false)then
			return true
		elseif(a==false and b==true)then
			return false
		else
			local length=#(self.functionKeys)
			for i=1,length do
				if(self.functionKeys[i]==a.type)then
					return true
				elseif(self.functionKeys[i]==b.type)then
					return false
				end
			end
		end
	end
	table.sort(self.allActivity,sortFunc)
end

function acFFAcVoApi:getVoByType(aType)
	if(aType=="dybjj")then
		return acDybjjVo
	elseif(aType=="gpsj")then
		return acGpsjVo
	elseif(aType=="mrthlb")then
		return acMrthlbVo
	elseif(aType=="tjlb")then 
		return acTjlbVo
	elseif(aType=="dljj")then 
		return acDljjVo
	elseif(aType=="techPlan")then 
		return acTechPlanVo
	end

	return 0
end

function acFFAcVoApi:getActivityNum()
	return #(self.allActivity)
end

function acFFAcVoApi:getAllActivity()
	return self.allActivity
end

function acFFAcVoApi:cancelRedTip()
	self.redTipFlag = false
end

function acFFAcVoApi:oneCanReward()
	if self.redTipFlag == true then
		return self.redTipFlag
	end
	local voTb=self:getAllActivity()
	for k,v in pairs(voTb) do
        self:updateShowState(v)
		if v.canRewardFlag == true then
			return true
		end
	end
	return false
end

function acFFAcVoApi:getNewAcNum()
	return self.newAcNums or 0
end

function acFFAcVoApi:setNewAcNum(num)
	self.newAcNums = num
end

--显示时间00:00~23:59
function acFFAcVoApi:getTimeStr(isWeekend,st,et)
    local startTime=0
    local endTime=86400-1
    local timeStr = G_getTimeStr(startTime,2).."~"..G_getTimeStr(endTime,2)
    if st and et then
        if type(st)=="number" and type(et)=="number" then
            startTime=st-G_getWeeTs(st)
            endTime=et-G_getWeeTs(et)
            timeStr = G_getTimeStr(startTime,2).."~"..G_getTimeStr(endTime,2)
        elseif type(st)=="table" and type(et)=="table" then
            local time1 = string.format("%02d:%02d",st[1],st[2])
            local time2 = string.format("%02d:%02d",et[1],et[2])
            timeStr = string.format("%s~%s",time1,time2)
        end 
    end
    if isWeekend==true then
        timeStr=timeStr..getlocal("dailyActivity_weekend_time")
    end
    return timeStr
end

function acFFAcVoApi:getCanRewardNum()
    local voTb=self:getAllActivity()
    local num = 0
	for k,v in pairs(voTb) do
        self:updateShowState(v)
		if v.canRewardFlag == true then
			num = num + 1
		end
	end
	return num
end

-- 执行一些可能改变用户领奖状态的操作后调用刷新当前状态
function acFFAcVoApi:updateShowState(vo)
	if vo == nil then
		do
		  return
		end
	end

	local canReward = vo:canReward()
	if canReward ~= vo.canRewardFlag then
	   vo.canRewardFlag = canReward
       vo.stateChanged = true
	end
end

-- 有一个或多个活动改变了显示状态
function acFFAcVoApi:getOneChangeState()
	local voTb=self:getAllActivity()
	for k,v in pairs(voTb) do
		if v and v.stateChanged and v.stateChanged == true then
			return true
		end
	end
	return false
end

function acFFAcVoApi:clear()
	for index,vo in pairs(self.allActivity) do
		if(vo and vo.dispose)then
			vo:dispose()
			self.allActivity[index]=nil
		end
	end
	self.functionKeys=nil
	self.allActivity={}--不能为nil
	self.newAcNums = nil
	self.redTipFlag = true
end
