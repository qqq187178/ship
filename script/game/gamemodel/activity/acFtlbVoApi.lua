acFtlbVoApi = {
    name = "ftlb"
}

function acFtlbVoApi:getAcVo()
	return activityVoApi:getActivityVo("ftlb")
end

function acFtlbVoApi:getCfg()
	require "luascript/script/config/gameconfig/ftlbCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return ftlbCfg.cfg1
	end
end

function acFtlbVoApi:getVersionId()
    local vo=self:getAcVo()
    return vo.version or 1
end

function acFtlbVoApi:getPropNum(key)
    local vo = self:getAcVo()
    local id = tonumber(RemoveFirstChar(key))
    local num = 0
    if id == 1 then
        if vo and vo.myFtb then
            num = vo.myFtb
        end
    elseif id < 200 then
        local idx = self:getDiscountPropIndex(key)
        if vo and vo.myDkj and idx then
            num = vo.myDkj[idx]
        end
    else
        if vo and vo.mySp then
            num = vo.mySp[key]
        end
    end
    return num or 0
end

function acFtlbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFtlbVoApi:canReward()
    return false
end

function acFtlbVoApi:getTitleKey()
    return "activity_ftlb_title_v"..self:getVersionId()
end

function acFtlbVoApi:checkIsHave(idx) -- 碎片id
    local list = self:getFragmentPropList()
    local prop = list[idx]
    local num = 0
    if prop then
        num = self:getPropNum(prop.key)
    end
    if num > 0 then
        return true
    else
        return false
    end
end

function acFtlbVoApi:getDiscountPropList()
    local cfg = self:getCfg()
    local tb = FormatItem(cfg.discount,nil,true)
    return tb
end

function acFtlbVoApi:getDiscountPropIndex(key)
    local tb = self:getDiscountPropList()
    for k,v in pairs(tb) do
        if v.key == key then
            return v.index
        end
    end
end

function acFtlbVoApi:getFragmentPropList()
    local cfg = self:getCfg()
    local tb = FormatItem(cfg.bigProp,nil,true)
    return tb
end

function acFtlbVoApi:showDialog(layerNum,refreshCallFunc)
    local acTitle = self:getTitleKey()
    require("luascript/script/game/scene/gamedialog/activityAndNote/acFtlbDialog")
    local openDialog = acFtlbDialog:new(refreshCallFunc)
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end