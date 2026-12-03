acNhscVoApi={
}

function acNhscVoApi:getAcVo()
	return dailyActivityVoApi:getActivityVo("nhsc")
end

-- function acNhscVoApi:getTimeStr()
-- 	local str=""
-- 	local vo=self:getAcVo()
-- 	if vo then
-- 		str=getlocal("activity_time",{G_getDataTimeStr(vo.st), G_getDataTimeStr(vo.acEt)})
-- 	end
-- 	return str
-- end

function acNhscVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	dailyActivityVoApi:updateShowState(vo)
end

function acNhscVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acNhscVoApi:canReward()
    if self:isFree()==true then
    	return true
    end
	return false
end

function acNhscVoApi:isFree()
	local acVo = self:getAcVo()
    if self:isToday()==false or (self:isToday()==true and acVo.v==0) then
        return true
    else
        return false
    end
end

function acNhscVoApi:afterRecharge(addMoney)
	addMoney = tonumber(addMoney) or 0
	if addMoney > 0 then
        local acVo = self:getAcVo()
	    if acVo ~= nil then--and activityVoApi:isStart(acVo) == true 
		    acVo.payTotalNum=acVo.payTotalNum+addMoney
			dailyActivityVoApi:updateShowState(acVo)
			acVo:resetData()
			acVo.stateChanged = true -- 强制更新数据
		end
	end
end

-- function acNhscVoApi:isEnd()
-- 	local vo=self:getAcVo()
-- 	if vo and base.serverTime<vo.et then
-- 		return false
-- 	end
-- 	return true
-- end

function acNhscVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_nhsc_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acNhscVoApi:showDialog(layerNum)
	local acVo = self:getAcVo()
	if acVo then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acNhscDialog"
	    local td = acNhscDialog:new()
	    local tabTb ={getlocal("activity_v".. acVo.appear .."_nhsc_tab1"),getlocal("activity_v".. acVo.appear .."_nhsc_tab2")}
	    local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_v".. acVo.appear .. "_nhsc_title"),true,layerNum + 1)
	    sceneGame:addChild(dialog,layerNum)
	end
end