acFqdzzVoApi={
	name="fqdzz",
}

function acFqdzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("fqdzz")
end

function acFqdzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFqdzzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acFqdzzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFqdzzVoApi:canReward()
	-- local isfree=true							--是否是第一次免费
	-- if self:isToday()==true then
	-- 	isfree=false
	-- end
	-- return isfree
	local vo=self:getAcVo()
	if vo then
		for i= 1, #vo.tk do 
			if vo.tk then
				if vo.tk[i][1] > 0 then	
					return true
				end
			end
		end
		for i= 1 , 7 do
			if vo and vo.ar and vo.tfqdzz_a1 and vo.giftList and vo.giftList[i] then
				if vo.ar[i] == 0 and vo.tfqdzz_a1 >= vo.giftList[i].scoreNeed then
					return true
				end	
			end
		end

		if vo.tomato and vo.tomato > 0 then
			return true
		end
	end
	return false  
end

function acFqdzzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFqdzzVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-24*3600 then
		return false
	end
	return true
end

function acFqdzzVoApi:daDian(type,num)
	if(num==nil)then
        num = 1
    end
    local events={}
    local oneKey="ac_youdengsheng_"..type
    events[oneKey]={type=2,value=num}
    G_dadian(events)
end

function acFqdzzVoApi:showDialog(layerNum, closeCallFunc)
	local vo=self:getAcVo()
	local tabTb ={getlocal("activity_fqdzz"..vo.appear.."_tab1"),getlocal("activity_fqdzz"..vo.appear.."_tab2"),getlocal("activity_fqdzz"..vo.appear.."_tab3")}
	local acTitle="activity_fqdzz"..vo.appear.."_title"
	local openDialog=acFqdzzDialog:new(closeCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

