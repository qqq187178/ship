acActiveShop2VoApi={
	
}

function acActiveShop2VoApi:getAcVo()
	return activityVoApi:getActivityVo("activeShop2")
end

function acActiveShop2VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acActiveShop2VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acActiveShop2VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acActiveShop2VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acActiveShop2VoApi:canReward()
	return false
end

function acActiveShop2VoApi:getAndUpdateData()
	return false
end

function acActiveShop2VoApi:getCfg()
	require "luascript/script/config/gameconfig/activeShop2Cfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return activeShop2Cfg.cfg1
	end
end

function acActiveShop2VoApi:showDialog(layerNum, closeCallFunc)
	local acTitle="activity_activeShop2_title"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acActiveShop2Dialog"
	local openDialog=acActiveShop2Dialog:new(closeCallFunc)
	local tabTb = {getlocal("ac_activeShop_tab1"),getlocal("ac_activeShop_tab2"),getlocal("ac_activeShop_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"worldCup_close1.png","worldCup_close1.png","worldCup_close1.png"}, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

function acActiveShop2VoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acActiveShop2VoApi:showPropGetWaysSD(layerNum, titleStr, acType, wayTb, nomarlCellPic)
	require "luascript/script/game/scene/gamedialog/activityAndNote/getWay2Dialog"
	local td = getWay2Dialog:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb, nomarlCellPic=nomarlCellPic}}
	td:init(params)
end