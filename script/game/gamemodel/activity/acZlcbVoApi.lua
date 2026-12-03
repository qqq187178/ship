acZlcbVoApi = {

}

function acZlcbVoApi:getAcVo()
    require "luascript/script/game/gamemodel/activity/activityVoApi"
    return activityVoApi:getActivityVo("zlcb")
end

function acZlcbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
end

function acZlcbVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZlcbVoApi:canReward()
	local day,hour,min,sec = self:getCountdown()
	local vo=self:getAcVo()
	if vo.et < base.serverTime then
		return false
	end
	if vo.et - 86400 > base.serverTime then
		return false
	end
	if vo.gotReward == true then
		return false
	end
	return vo.myRank and vo.myRank>0 and vo.myRank <= self:getCfg().rankNum
end

function acZlcbVoApi:getAndUpdateData()
	return false
end

function acZlcbVoApi:getCfg()
	require "luascript/script/config/gameconfig/zlcbCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return zlcbCfg.cfg1
	end
end

function acZlcbVoApi:showDialog(layerNum, closeCallFunc)
	activityAndNoteDialog2:addPlist('zlcb', true, {"public/acZlcb.pvr.ccz"})
	local acTitle=getlocal("activity_zlcb_title")
	local vo=self:getAcVo()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acZlcbDialog"
	local openDialog=acZlcbDialog:new(closeCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

function acZlcbVoApi:getCountdown() --拿到倒计时
	local vo=self:getAcVo()
	local endTime = vo.et
	if base.serverTime > endTime then
		endTime = endTime + 86400
	end
	-- if vo and base.serverTime<vo.et then
	-- 	endTime = vo.et
	-- end
	local day = math.floor((endTime-base.serverTime)/3600/24)
	local hour= math.floor((endTime-base.serverTime)/3600)%24
	local curMin=math.floor(((endTime-base.serverTime)%3600)/60)
	local curSec=(endTime-base.serverTime)%60
	-- local curTime = os.date("*t",base.serverTime)--拿到当前时间（年月日时分秒）  GetTimeStr
	-- local curMin = tonumber(curTime["min"])
	-- local curSec = tonumber(curTime["sec"])
	-- local needCurMin = nil
	return day,hour,curMin,curSec
end

function acZlcbVoApi:getTimeStr()
	local vo = self.getAcVo()
	local str = ""
	if vo then
		str = activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end

	return str
end