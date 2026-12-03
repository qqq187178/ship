acSznczflVoApi = {
    openDialog=nil,
}

function acSznczflVoApi:getAcVo()
	return activityVoApi:getActivityVo("sznczfl")
end


function acSznczflVoApi:canReward()
    local vo=self:getAcVo()
    if vo and vo.cn and vo.rebateNum and vo.gems>0 then
        return true
    end
    if vo and vo.cn and vo.rebateNum and vo.cn>=vo.rebateNum then
        return false
    end
    return false
end

function acSznczflVoApi:updata(data)
    local vo=self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acSznczflVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSznczflVoApi:isToday()
    local isToday=false
    local vo=self:getAcVo()
    if vo and vo.t then
        isToday=G_isToday(vo.t)
    end
    return isToday
end

function acSznczflVoApi:acIsStop()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et then
        return false
    end
    return true
end

function acSznczflVoApi:dispose()
    self.openDialog=nil
end

function acSznczflVoApi:showDialog(layerNum, refreshCallFunc, titleKey)
    self:showDialogFullSrc(layerNum, refreshCallFunc, titleKey)
end

-- 五一活动 全屏版充值返利
function acSznczflVoApi:showDialogFullSrc(layerNum, refreshCallFunc)
    local vo = self:getAcVo()
	-- local acTitle=zdyhdzVoApi:getAcNameByKey("sznczfl")
    local acTitle = getlocal("acGroup_title_sznczfl_1")
	local openDialog=acSznczflDialogFullSrc:new(refreshCallFunc)
	local tabTb = {}
    local vd
	-- if vo and (vo.version == 13 or vo.version == 14) then
	-- 	vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true});
	-- else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	-- end
	sceneGame:addChild(vd,layerNum+1)
end