acShootVoApi={
	name="shoot",
}

function acShootVoApi:getAcVo()
	return activityVoApi:getActivityVo("shoot")
end

function acShootVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acShootVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acShootVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acShootVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acShootVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acShootVoApi:daDian(type)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_shortshow_1"
        events={ac_shortshow_1={type=1,value=1}}--单次抽奖的次数。
    elseif type==2 then
        oneKey="ac_shortshow_2"
        events={ac_shortshow_2={type=1,value=1}}--连续抽奖的次数
    elseif type==3 then
        oneKey="ac_shortshow_3"
        events={ac_shortshow_3={type=1,value=1}}--完成任务1的次数
    elseif type==4 then
        oneKey="ac_shortshow_4"
        events={ac_shortshow_4={type=1,value=1}}--完成任务2的次数
    elseif type==5 then
        oneKey="ac_shortshow_5"
        events={ac_shortshow_5={type=1,value=1}}
    elseif type==6 then
        oneKey="ac_shortshow_6"
        events={ac_shortshow_6={type=1,value=1}}
    elseif type==7 then
        oneKey="ac_shortshow_7"
        events={ac_shortshow_7={type=1,value=1}}
    elseif type==8 then
        oneKey="ac_shortshow_8"
        events={ac_shortshow_8={type=1,value=1}}
    else
        do return end
    end
    G_dadian(events)
end

