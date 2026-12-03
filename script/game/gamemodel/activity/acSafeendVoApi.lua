acSafeendVoApi={
	name="safeend",
}

function acSafeendVoApi:getAcVo()
	return activityVoApi:getActivityVo("safeend")
end

function acSafeendVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSafeendVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSafeendVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSafeendVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acSafeendVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSafeendVoApi:daDian(type)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_pingwenjiangluo_1"
        events={ac_pingwenjiangluo_1={type=1,value=1}}--单次抽奖的次数。
    elseif type==2 then
        oneKey="ac_pingwenjiangluo_2"
        events={ac_pingwenjiangluo_2={type=1,value=1}}--连续抽奖的次数
    elseif type==3 then
        oneKey="ac_pingwenjiangluo_3"
        events={ac_pingwenjiangluo_3={type=1,value=1}}--完成任务1的次数
    elseif type==4 then
        oneKey="ac_pingwenjiangluo_4"
        events={ac_pingwenjiangluo_4={type=1,value=1}}--完成任务2的次数
    elseif type==5 then
        oneKey="ac_pingwenjiangluo_5"
        events={ac_pingwenjiangluo_5={type=1,value=1}}
    elseif type==6 then
        oneKey="ac_pingwenjiangluo_6"
        events={ac_pingwenjiangluo_6={type=1,value=1}}
    elseif type==7 then
        oneKey="ac_pingwenjiangluo_7"
        events={ac_pingwenjiangluo_7={type=1,value=1}}
    else
        do return end
    end
    G_dadian(events)
end

