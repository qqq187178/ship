acFqzzVoApi = {

}

function acFqzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("fqzz")
end

function acFqzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFqzzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFqzzVoApi:canReward()
    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
	if vo and vo.task then
		for idx=1,#vo.task do
			local curTaskCfg = cfg.taskList[idx]
			local taskLimit = 9999
			if curTaskCfg.taskLimit then
				taskLimit = curTaskCfg.taskLimit
			end
			local num1 = 0
			if vo and vo.task[curTaskCfg.index] then
				local value = curTaskCfg.value
				if cfg.version == 3 then
					value = curTaskCfg.quality
				end
				num1 = vo.task[curTaskCfg.index][1] - vo.task[curTaskCfg.index][2]*value--进度   
			end
			local num2 = curTaskCfg.value--要求目标
			if cfg.version == 3 then
				num2 = curTaskCfg.quality
			end
			local rewardNum = math.min(math.floor(num1/num2),taskLimit)
			if num1 > num2 or (vo and vo.task1 and vo.task1[curTaskCfg.index][2] >= taskLimit) then
				num1 = num2
			end
			if num1 < 0 then
				num1 = 0
			end
			if vo and vo.task and vo.task[curTaskCfg.index] and vo.task[curTaskCfg.index][2] >= taskLimit then

			elseif num1 >= num2 then
				--print("===================可以领奖")
				return true
			end
		end
	end
	return false
end

function acFqzzVoApi:getCfg()
	require "luascript/script/config/gameconfig/fqzzCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return fqzzCfg.cfg1
	end
end

function acFqzzVoApi:showDialog(layerNum, closeCallFunc)
	local acTitle="ac_fqzz_title"
	local vo=self:getAcVo()
    require("luascript/script/game/scene/gamedialog/activityAndNote/acFqzzDialog")
	local openDialog=acFqzzDialog:new(closeCallFunc)
	self.opendl = openDialog
	local tabTb = {getlocal("ac_fqzz_tab1"),getlocal("ac_fqzz_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

function acFqzzVoApi:getConfig(key)
	local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    if key then
    	return cfg[key]
    else
    	return cfg
    end
end

-- shipType=战舰类型（1=战列舰，2=潜艇，3=护卫舰，4=航母
function acFqzzVoApi:getCenterShipType()
	local cfg = acFqzzVoApi:getConfig("taskList")
	local type = cfg[1].shipType
	local vo = acFqzzVoApi:getAcVo()
	if vo.acCfg.version == 3 then
		type = cfg[1].aid
	end
	
	return type
end

function acFqzzVoApi:getCenterShipPic()
	return "ac_fqzz_fleet_" .. self:getCenterShipType() .. ".png"
end

-- 宝箱置灰
function acFqzzVoApi:setBoxGray(boxSp,needWhite)
	if needWhite == true then
		boxSp:setColor(ccc3(255,255,255))
	else
		boxSp:setColor(ccc3(135,135,135))
	end
end
