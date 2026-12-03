acGoodsproceVoApi={
	name="goodsproce",
}

function acGoodsproceVoApi:getAcVo()
	return activityVoApi:getActivityVo("goodsproce")
end

function acGoodsproceVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acGoodsproceVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acGoodsproceVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGoodsproceVoApi:canReward()
	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end

function acGoodsproceVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acGoodsproceVoApi:daDian(type)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_wuzijiagong_1"
        events={ac_wuzijiagong_1={type=1,value=1}}--单次初级抽奖的次数
    elseif type==2 then
        oneKey="ac_wuzijiagong_2"
        events={ac_wuzijiagong_2={type=1,value=1}}--连续初级抽奖的次数
    elseif type==3 then
        oneKey="ac_wuzijiagong_3"
        events={ac_wuzijiagong_3={type=1,value=1}}--单次中级抽奖的次数
    elseif type==4 then
        oneKey="ac_wuzijiagong_4"
        events={ac_wuzijiagong_4={type=1,value=1}}--连续中级抽奖的次数
    elseif type==5 then
        oneKey="ac_wuzijiagong_5"
        events={ac_wuzijiagong_5={type=1,value=1}}--单次高级抽奖的次数
    elseif type==6 then
        oneKey="ac_wuzijiagong_6"
        events={ac_wuzijiagong_6={type=1,value=1}}--连续高级抽奖的次数
    elseif type>=7 then
        oneKey="ac_wuzijiagong_"..type
        -- events={ac_wuzijiagong_7={type=1,value=1}}
        events[oneKey]={type=1,value=1}
    else
        do return end
    end
    G_dadian(events)
end

