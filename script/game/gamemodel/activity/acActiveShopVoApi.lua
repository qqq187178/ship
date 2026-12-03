acActiveShopVoApi={
	
}

function acActiveShopVoApi:getAcVo()
	return activityVoApi:getActivityVo("activeShop")
end

function acActiveShopVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acActiveShopVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acActiveShopVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acActiveShopVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acActiveShopVoApi:canReward()
	return false
end

function acActiveShopVoApi:getAndUpdateData()
	return false
end

function acActiveShopVoApi:getCfg()
	require "luascript/script/config/gameconfig/activeShopCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return activeShopCfg.cfg1
	end
end

function acActiveShopVoApi:showDialog(layerNum, closeCallFunc, acKey, tabIndex, titleKey)
	local acTitle = titleKey or zdyhdzVoApi:getAcNameByKey("activeShop")
	local vo=self:getAcVo()
	local openDialog=acActiveShopDialog:new(closeCallFunc, tabIndex)
	local tabTb = {getlocal("ac_activeShop_tab1"),getlocal("ac_activeShop_tab2")}
	if self:getCfg().tab > #tabTb then
		for i = #tabTb + 1, self:getCfg().tab, 1 do
			table.insert(tabTb, getlocal("ac_activeShop_tab"..i))
		end
	end
	local vd
	if vo and (vo.version == 7 or vo.version == 8) then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true, tabDisplayType="Christmas2023"});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	end
	sceneGame:addChild(vd,layerNum+1)
end

function acActiveShopVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acActiveShopVoApi:showPropGetWaysSD(layerNum, titleStr, acType, wayTb, nomarlCellPic)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
	local td = acFhjtbGetDiceSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType, wayTb=wayTb, nomarlCellPic=nomarlCellPic}}
	local vo = self:getAcVo()
	if vo and (vo.version == 7 or vo.version == 8) then
		params.bkg="panelBgSD_Christmas.png"
		params.bottomDeco="Christmas2023"
		params.closeBtnPic = "btnClose_SD.png"
	end
	td:init(params)
end