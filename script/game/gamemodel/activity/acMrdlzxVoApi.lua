acMrdlzxVoApi={
	
}

function acMrdlzxVoApi:getAcVo()
	return activityVoApi:getActivityVo("mrdlzx")
end

function acMrdlzxVoApi:returnCfg()
	require "luascript/script/config/gameconfig/mrdlzxCfg"
	return mrdlzxCfg.cfg1
end

function acMrdlzxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acMrdlzxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acMrdlzxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acMrdlzxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acMrdlzxVoApi:getCurNextSel(param)
	local vo=self:getAcVo()
	if param == true then
		if vo.day >= 7 then
			return false
		else
			if vo.s[vo.day+1][1] == "r1" then
				return 1
			elseif vo.s[vo.day+1][1] == "r2" then
				return 2
			else
				return 3
			end
		end
	else
		if vo.s[vo.day][1] == "r1" then
			return 1
		elseif vo.s[vo.day][1] == "r2" then
			return 2
		else
			return 3
		end
	end
end

function acMrdlzxVoApi:canReward()
	local vo=self:getAcVo()
	local curDay = vo.day
	if vo and vo.s and vo.s[curDay] and vo.s[curDay][2] ~= 0 then
        return true
    end
	return false
end

function acMrdlzxVoApi:showBoxReward(curDay,layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acMrdlzxShowRewardSDX"
	local rewardS=acMrdlzxShowRewardSDX:new()
    rewardS:init(curDay,sel,getlocal("ac_mrdlzx_lb5",{curDay}),getlocal("confirm"),nil,layerNum+1)--(boxIndex,sel,titleStr,btnStr,btnCallBack,layerNum)
end

function acMrdlzxVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acMrdlzxVoApi:showDialog(layerNum,title,refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle=title
	local openDialog=acMrdlzxDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end
