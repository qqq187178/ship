acCszxVoApi = {

}

function acCszxVoApi:getAcVo()
	return activityVoApi:getActivityVo("cszx")
end

function acCszxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCszxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCszxVoApi:canReward()
    return false
end

function acCszxVoApi:getCfg()
	require "luascript/script/config/gameconfig/cszxCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return cszxCfg.cfg1
	end
end

function acCszxVoApi:showDialog(layerNum, closeCallFunc)
	local acTitle="ac_cszx_title"
	local vo=self:getAcVo()
    require("luascript/script/game/scene/gamedialog/activityAndNote/acCszxDialog")
	local openDialog=acCszxDialog:new(closeCallFunc)
	self.opendl = openDialog
	local tabTb = {getlocal("ac_cszx_tab1"),getlocal("ac_cszx_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end
