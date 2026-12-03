-- 战舰档案
require "luascript/script/config/gameconfig/shipArchivesCfg"
shipArcVoApi=
{
    info={},
    attValueType = {dmg=1, accuracy=1, crit=1, maxhp=1, evade=1, anticrit=1, decritDmg=1, critDmg=1}, -- 百分比类型的属性
}

-- 清理数据
function shipArcVoApi:clear()
    self.info = {}
end

-- 开启状态
function shipArcVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("zjdaSwitch")
end

function shipArcVoApi:checkSysOpen(showTips)
    local permitLevel = self:getConfig("levelLimit")
	if playerVoApi:getPlayerLevel() < permitLevel then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought", {permitLevel}), 28)
        end
        return false
    end
    if self:checkSwitchOpen() == false then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("not_open"), 28)
        end
        return false
    end
    return true
end

-- 初始化数据
function shipArcVoApi:initData(data)
    if data then
        if data.info then
            self.info = data.info
        end
        if data.props then
            self.props = data.props
        end
    end
end

-- 配置
function shipArcVoApi:getConfig(key)
    local cfg
    if key and shipArchivesCfg[key] then
        cfg = shipArchivesCfg[key]
    else
        cfg = shipArchivesCfg
    end
    return cfg
end

-- 档案配置
function shipArcVoApi:getDocCfg(docIdx, lv)
    if lv then
        return self:getConfig("taskList")[docIdx][lv]
    else
        return self:getConfig("taskList")[docIdx]
    end
end

-- 勋章配置
function shipArcVoApi:getMedalCfg(docIdx, mIdx, lv)
    if lv then
        return self:getConfig("robot")[docIdx][mIdx][lv]
    else
        return self:getConfig("robot")[docIdx][mIdx]
    end
end

-- 某徽章携带的属性
function shipArcVoApi:getMedalPic(docIdx, mIdx, mLv)
    local docInfo = self:getEachArcData(docIdx)
    local medalInfo = docInfo[2] or {0, 0, 0} -- 勋章等级
    local medalLv = medalInfo[mIdx] or 0
    if mLv then
        medalLv = mLv
    end
    local temp = self:getConfig("robot")[docIdx][mIdx][1].attr
    local attKey
    for k, v in pairs(temp) do
        attKey = k
    end
    local medalBgPic = "shipArc_medalBg_"..medalLv..".png"
    local medalPic = "shipArc_medal_"..attKey..".png"
    local medalName = getlocal("shipArc_medalName_"..attKey)
    if medalLv <= 0 then
        medalPic = "shipArc_medal_unKnown.png"
        medalBgPic = "shipArc_medal_unKnown.png"
    end

    return medalPic, medalBgPic, medalName
end

-- 套装效果配置
function shipArcVoApi:getSuitCfg(idx)
    if idx then
        return self:getConfig("shipskin")[idx]
    else
        return self:getConfig("shipskin")
    end
end

-- 道具数量
function shipArcVoApi:getPropNum(key)
    local pNum = 0
    if self.props and self.props[key] then
        pNum = self.props[key]
    end
    return pNum
end

-- 更新道具数量
function shipArcVoApi:setPropNum(key,num)
    if self.props then
        self.props[key] = num        
    end
end

function shipArcVoApi:addProp(key, addValue)
    local oldNum = self:getPropNum(key)
    local newNum = oldNum + addValue
    self:setPropNum(key, newNum)
end

-- 某个档案的品质、星级数据、每个勋章数据
function shipArcVoApi:getEachArcData(idx)
    local retData = {0, {0, 0, 0}}
    if self.info and self.info[idx] and next(self.info[idx]) then
        retData = self.info[idx]
    end
    return retData
end

-- 当前以及下一级生效的四件套效果和八件套效果下标 suitNum -- 不传的话就是最后一个生效的
function shipArcVoApi:getActiveSuitIdx(suitNum)
    local idx, nextIdx
    local allSuitCfg = self:getSuitCfg()
    for k, v in pairs(allSuitCfg) do
        local needNum = v.num
        local needQuality = v.id
        local needStar = v.star
        if (suitNum and suitNum == needNum) or (suitNum == nil) then
            local count = 0
            for i = 1, 8, 1 do
                local allDocLvCfg = self:getDocCfg(i)
                local docInfo = self:getEachArcData(i)
                local docLv = docInfo[1] or 0 -- 档案等级
                
                local showQuality = docLv > 0 and allDocLvCfg[docLv].quality or 1 -- 品质
                local starNum = docLv > 0 and allDocLvCfg[docLv].star or 0  -- 星级

                if (showQuality > needQuality) or (showQuality == needQuality and starNum >= needStar) then -- 符合套装要求的档案
                    count = count + 1
                end
            end
            if (suitNum and count >= suitNum) or (suitNum == nil and count >= needNum) then
                idx = k
            else
                nextIdx = k
                do break end
            end
        end
    end
    return idx, nextIdx
end

-- 档案升级消耗
function shipArcVoApi:getDocUpCost(docIdx)
    local docData = self:getEachArcData(docIdx)
    local costInfo
    local curLv = docData[1] or 0
    local maxLv = #self:getDocCfg(docIdx)
    if curLv < maxLv then
        local nextCfg = self:getDocCfg(docIdx, curLv+1)
        costInfo = FormatItem(nextCfg.cost)
    end
    return costInfo
end

-- 某个档案的勋章提升消耗
function shipArcVoApi:getMedalUpCost(docIdx, medalIdx)
    local docData = self:getEachArcData(docIdx)
    local medalData = docData[2] or {0, 0, 0}
    local costInfo
    local curLv = medalData[medalIdx]
    local maxLv = #self:getMedalCfg(docIdx, medalIdx)
    if curLv < maxLv then
        local nextCfg = self:getMedalCfg(docIdx, medalIdx, curLv+1)
        costInfo = FormatItem(nextCfg.cost)
    end
    return costInfo
end

-- 当前生效的套装信息
function shipArcVoApi:getSuitAtt(suitEffIdx, suitNum)
    local activeIdx = self:getActiveSuitIdx(suitNum)
    if suitEffIdx then
        activeIdx = suitEffIdx
    end
    local attTb = {}
    if activeIdx then
        local allSuitCfg = self:getSuitCfg()

        for k, v in pairs(allSuitCfg) do
            if k <= activeIdx then
                local attCfg = v.attr
                for kk, vv in pairs(attCfg) do
                    if (suitNum == nil) or (suitNum and v.num == suitNum) then
                        if attTb[kk] == nil then
                            attTb[kk] = vv
                        else
                            attTb[kk] = attTb[kk] + vv
                        end
                    end
                end
            end
        end
    end
    return attTb
end

-- 达到**品质的档案个数
function shipArcVoApi:getArcNumByQuality(qId, sNum)
    local num = 0
    for i = 1, 8, 1 do
        local docCfg = self:getDocCfg(i)
        local sInfo = self:getEachArcData(i) -- 等级数据 {0, {0, 0, 0}}
        local docLv = sInfo[1] or 0
        local medalInfo = sInfo[2] or {0, 0, 0}
        
        if docLv > 0 then -- 档案
            local quality = docCfg[docLv].quality
            local starNum = docCfg[docLv].star
            if (quality > qId) or (quality == qId and starNum >= sNum) then
                num = num + 1
            end
        end
    end
    return num
end

-- 某种类型战舰生效的属性信息（档案+勋章） sType -- 船类型  withSuit -- 是否包括套装属性
function shipArcVoApi:getShipAttByType(sType, withSuit)
    local attTb = {}
    for i = 1, 8, 1 do
        local docCfg = self:getDocCfg(i)
        local shipType = docCfg[1].shiptype
        if sType == shipType then
            local sInfo = self:getEachArcData(i) -- 等级数据 {0, {0, 0, 0}}
            local docLv = sInfo[1] or 0
            local medalInfo = sInfo[2] or {0, 0, 0}
            
            if docLv > 0 then -- 档案
                local curLvAtt = docCfg[docLv].attr
                for k, v in pairs(curLvAtt) do
                    if attTb[k] then
                        attTb[k] = attTb[k] + v
                    else
                        attTb[k] = v
                    end
                end
            end

            -- 勋章
            for ii = 1, 3, 1 do
                local mLv = medalInfo[ii]
                if mLv > 0 then
                    local mCfg = self:getMedalCfg(i, ii, mLv)
                    for k, v in pairs(mCfg.attr) do
                        if attTb[k] then
                            attTb[k] = attTb[k] + v
                        else
                            attTb[k] = v
                        end
                    end
                end 
            end
        end
    end

    if withSuit == true then
        local suitAtt = self:getSuitAttAll()
        for k, v in pairs(suitAtt) do
            if attTb[k] then
                attTb[k] = suitAtt[k] + v
            else
                attTb[k] = v
            end
        end
    end
    return attTb
end

-- 带兵量处理
function shipArcVoApi:getTroopsAdd()
    local addNum = 0
    local allSuitAtt = self:getSuitAttAll()
    for k, v in pairs(allSuitAtt) do
        if k == "troopsAdd" and v > 0 then
            addNum = v
        end
    end
    return addNum
end

-- 所有生效的套装属性
function shipArcVoApi:getSuitAttAll()
    local suitAtt_4 = self:getSuitAtt(nil, 4)
    local suitAtt_8 = self:getSuitAtt(nil, 8)

    local attTb = {}
    for k, v in pairs(suitAtt_4) do
        if attTb[k] then
            attTb[k] = suitAtt[k] + v
        else
            attTb[k] = v
        end
    end

    for k, v in pairs(suitAtt_8) do
        if attTb[k] then
            attTb[k] = suitAtt[k] + v
        else
            attTb[k] = v
        end
    end
    return attTb
end

--战力引导
function shipArcVoApi:getShipArcPercent(guideType)
    local percent
    local num, cur = 0, 0 -- 总等级 当前等级
    local num_max, cur_max = 0, 0
    local sInfo = self:getEachArcData(i) -- 等级数据 {0, {0, 0, 0}}
    local docLv = sInfo[1] or 0
    local medalInfo = sInfo[2] or {0, 0, 0}

    local taskList = self:getConfig("taskList")
    for i = 1, #taskList, 1 do
        local sInfo = self:getEachArcData(i) -- 等级数据 {0, {0, 0, 0}}
        local docLv = sInfo[1] or 0
        local medalInfo = sInfo[2] or {0, 0, 0}

        if guideType == 1 then -- 档案
            num = num + SizeOfTable(taskList[i])
            cur = cur + docLv

            num_max = num_max + 1
            if docLv >= SizeOfTable(taskList[i]) then
                cur_max = cur_max + 1
            end
        elseif guideType == 2 then -- 勋章
            for ii = 1, 3, 1 do
                local mCfg = self:getMedalCfg(i, ii)
                local mLv = medalInfo[ii] or 0
                num = num + #mCfg
                cur = cur + mLv

                num_max = num_max + 1
                if mLv >= #mCfg then
                    cur_max = cur_max + 1
                end
            end
        end
    end
    percent = math.min(1, cur/num)
    return percent, num_max - cur_max
end

-- 获取船坞改造武器数据
function shipArcVoApi:getReportInfoData(report,isAttacker)
	local myData,enemyData = 0, 0
	local allData
	if report.report and report.report.d and report.report.d.shiparc then
		allData = report.report.d.shiparc
	end
	if allData then
		if isAttacker==true then
			myData = allData[1]
			enemyData = allData[2]
		else
			myData = allData[2]
			enemyData = allData[1]
		end
	end
	return myData,enemyData
end

-- 刷新接口
function shipArcVoApi:requestInit(callback)
	local function getCallBack(fn, data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
	end
	socketHelper:shipArc_get(getCallBack)
end

-- 档案升级
function shipArcVoApi:upArc(callback, slot)
	local function upCallBack(fn, data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
	end
    socketHelper:shipArc_upArc(slot, upCallBack)
end

-- 勋章升级
function shipArcVoApi:upMedal(callback, slot, rid)
	local function upCallBack(fn, data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
	end
    socketHelper:shipArc_upMedal(slot, rid, upCallBack)
end

-- 主界面
function shipArcVoApi:showMainDialog(layerNum, callBack)
    if self:checkSysOpen(true) == false then
        do return end
    end
    local function realShowDialog()
        require "luascript/script/game/scene/gamedialog/shipArc/shipArcMainDialog"
        local td = shipArcMainDialog:new(callBack)
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ship_formation_pm_3"), true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    realShowDialog()
    -- self:requestInit(realShowDialog)
end

-- 档案&勋章升级界面
function shipArcVoApi:showLevelUpDialog(layerNum, selectDocIdx, callBack)
    require "luascript/script/game/scene/gamedialog/shipArc/shipArcLevelUpDialog"
    local td = shipArcLevelUpDialog:new(selectDocIdx, callBack)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("upgradeBuild"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 共振效果弹板
function shipArcVoApi:showSuitInfoSD(layerNum, suitNum)
    require "luascript/script/game/scene/gamedialog/shipArc/shipArcSuitSD"
    local td = shipArcSuitSD:new(suitNum)
    local titleStr = getlocal("aw_stone_buff_title")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 500, noTouch=true}
    td:init(params)
end

-- 等级详情弹板
function shipArcVoApi:showArcLvSD(layerNum, arcIdx)
    require "luascript/script/game/scene/gamedialog/shipArc/shipArcLvSD"
    local td = shipArcLvSD:new(arcIdx)
    local titleStr = getlocal("shipArc_lb_lvPreview")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 760, noTouch=true}
    td:init(params)
end