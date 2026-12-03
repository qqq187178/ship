zdyhdzVoApi={

}
function zdyhdzVoApi:getCfg()
    require "luascript/script/config/gameconfig/zdyhdzCfg"
    return zdyhdzCfg.cfg1
end

function zdyhdzVoApi:isShow(version)
    local zdyCfg = self:getCfg()
    local acCfg = zdyCfg.groupList[tonumber(version)]
    if acCfg then
        local activityVo = activityVoApi:getActivityVo(acCfg.bandAc[1])
        if activityVo and activityVo.version and activityVoApi:isStart(activityVo) == true 
            and (activityVo.version >= acCfg.bandAc[2][1] and activityVo.version <= acCfg.bandAc[2][2]) then
            return true
        end
    end
    return false
end

-- 当前显示的有哪些活动组，对应groupList的下标
function zdyhdzVoApi:getShowVer()
    local showVerTb = {}
    local zdyCfg = self:getCfg()
    for k, v in pairs(zdyCfg.groupList) do
        local activityVo = activityVoApi:getActivityVo(v.bandAc[1])
        if activityVo and activityVo.version and activityVoApi:isStart(activityVo) == true 
            and (tonumber(activityVo.version) >= v.bandAc[2][1] and tonumber(activityVo.version) <= v.bandAc[2][2])  then
            table.insert(showVerTb, k)
        end
    end
    return showVerTb
end

-- 某个活动组的配置
function zdyhdzVoApi:getGroupCfg(groupIdx)
    return self:getCfg()["groupList"][groupIdx]
end

-- 某个活动组对应的活动list
function zdyhdzVoApi:getAcList(groupIdx)
    return self:getCfg()["acList"][groupIdx]
end

-- 跳转
function zdyhdzVoApi:showDialog(acKey,acVer,titleKey,layerNum,callBack)
    if acKey == "tjlb" then
        if tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit then
            if (playerVoApi:getPlayerLevel() < tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit) then
                G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit}))
                do return end
            end
        end
        mainUiQuickBtn:showDailyHappy("tjlb", layerNum)
    else
        local activityVo = activityVoApi:getActivityVo(acKey)
        if activityVo and activityVo.acCfg and activityVo.acCfg.levelLimit then
            if (playerVoApi:getPlayerLevel() < activityVo.acCfg.levelLimit) then
                G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {activityVo.acCfg.levelLimit}))
                do return end
            end
        end
        local compareVersion
        if activityVo then
            compareVersion = activityVo.version
            if acKey == "hhjj" then
                compareVersion = activityVo.cfgVersion
            end
        end
        if activityVo and compareVersion and activityVoApi:isStart(activityVo) == true and ((#acVer == 2 and compareVersion >= acVer[1] and compareVersion <= acVer[2]) or compareVersion == acVer[1]) then
            local voApi = activityVoApi:getVoApiByType(acKey)
            if voApi and voApi.showDialog then
                local function callFunc()
                    if callBack then
                        callBack()
                    end
                end
                voApi:showDialog(layerNum, callFunc, titleKey)
                return true
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
        end
    end
    return false
end

function zdyhdzVoApi:checkAcInList(acKey)
    local verTb = self:getShowVer()
    local zdyCfg = self:getCfg()
    local isInList = false

    if #verTb > 0 then
        for k, v in pairs(verTb) do
            local acList = zdyCfg.acList[v] or {}
            
            for kk, vv in pairs(acList) do
                if isInList == true then
                    do break end
                end

                if vv.acCfg == acKey then
                    isInList = true
                end
            end
            if isInList == true then
                do break end
            end
        end
    end
    return isInList
end

-- 获取某个活动对应的活动名
function zdyhdzVoApi:getAcNameByKey(acKey)
    local verTb = self:getShowVer()
    local zdyCfg = self:getCfg()
    local nameKey = nil

    if #verTb > 0 then
        for k, v in pairs(verTb) do
            local acList = zdyCfg.acList[v] or {}
            
            for kk, vv in pairs(acList) do
                if nameKey ~= nil then
                    do break end
                end

                if vv.acCfg == acKey then
                    nameKey = vv.title[1]
                    if G_isGermony() and SizeOfTable(vv.title) > 1 then
                        nameKey = vv.title[2]
                    end
                end
            end
            if nameKey ~= nil then
                do break end
            end
        end
    end
    return nameKey
end

function zdyhdzVoApi:canReward(version)
    return false
end