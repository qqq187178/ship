require "luascript/script/config/gameconfig/armyFormationCfg"

-- 军阵
armyFormationVoApi=
{   
    planIndex=nil, -- 当前正在使用的方案
    item={}, -- 道具未消耗时的总量（只增不减）
    zhenshi={},  -- 阵势信息 {{阵势id, 是否解锁, 是否上锁, 随机出来的新属性}, {"r2", 1, 0, 随机出来的新属性}, {"r2", 1, 0, 随机出来的新属性}}
    flaginfo={}, -- 旗帜信息 {{印记id, 等级}, {"i2", 1}, {"i2", 1}, {"i2", 1}, {"i2", 1}, {"i2", 1}}
    costTb={}, -- 道具消耗数据（每套方案的道具、阵势、旗帜数据是独立的，不同方案道具的总数量一致，剩余数量根据不同方案的道具消耗信息计算）
    leftTb={},-- 当前使用的方案的道具剩余数量
}

-- 清理数据
function armyFormationVoApi:clear()
    self.planIndex=nil
    self.item = {}
    self.zhenshi = {}
    self.flaginfo = {}
    self.costTb = {}
    self.leftTb = {}
end

-- 初始化数据
function armyFormationVoApi:initData(data)
    if data then
        -- 各种道具的原始总量
        if data.item then
            self.item = data.item
        end

        if data.info then
            local info = data.info
            if info.current then -- 当前选择的方案
                self.planIndex = info.current or 1
            end

            if info.duceitem then -- 每个阵型的道具消耗信息
                self.costTb = info.duceitem

                -- 处理道具数据（目前只处理了当前正在使用的方案的道具信息，减少运算量）
                self:updateLeftItemNum(self.planIndex)
            end
        end

        if data.zhenshi then
            self.zhenshi = data.zhenshi
        end

        if data.flaginfo then
            self.flaginfo = data.flaginfo
        end
    end
end

-- 当前正在使用的方案
function armyFormationVoApi:getUsingPlanIndex()
    local planIndex = 1
    if self.planIndex ~= nil then
        planIndex = self.planIndex
    end
    return planIndex
end

-- 某个方案的道具信息
function armyFormationVoApi:getCostTb(planIndex)
    return self.costTb[planIndex] or {}
end

-- 预设方案名字和id列表
function armyFormationVoApi:getPlanNameList()
    local nameList, idList = {}, {}
    local num = self:getConfig("saveLimit")
    for k = 1, num do
        local nameStr = getlocal("armyFormation_lb_planName", {k})
        table.insert(nameList, nameStr)
        table.insert(idList, 1)
    end
    return nameList, idList
end

-- 获取某个方案的强度值
function armyFormationVoApi:getPlanPower(selectPlanId)
    local QDValue = 0
    local flagTb = self:getFlagInfo()
    local zhenshiTb = self:getZhenshiInfo()

    local flagQD = 0
    for k1, v1 in pairs(flagTb) do
        flagQD = flagQD + self:getFlagQD(k1, v1[1], v1[2])
    end

    local zhenshiQD = 0
    for k2, v2 in pairs(zhenshiTb) do
        zhenshiQD = zhenshiQD + self:getZhenshiAttQD(v2[1])
    end

    QDValue = flagQD + zhenshiQD

    return QDValue
end

-- 获取某个位置旗帜的强度
function armyFormationVoApi:getFlagQD(flagIndex, imprintId, lv)
    local qdValue = 0
    if flagIndex and imprintId and imprintId ~= "" then
        local flagCfg = self:getFlagCfg(flagIndex, lv) -- 对应等级的旗帜的配置
        local imprintCfg = armyFormationVoApi:getImprintCfg(imprintId) -- 印记的配置
        if flagCfg and imprintCfg then
            qdValue = flagCfg.valueRate * imprintCfg.strengthC
        end
    end
    return qdValue
end

-- 获取某个阵势属性的强度
function armyFormationVoApi:getZhenshiAttQD(formationId)
    local qdValue = 0
    if formationId and formationId ~= "" then
        local formationCfg = self:getFormationCfg(formationId)
        qdValue = formationCfg.strengthC
    end
    return qdValue
end

-- 获取模块道具信息（总量）
function armyFormationVoApi:getItemData_total()
    return self.item
end

-- 更新道具剩余数量
function armyFormationVoApi:updateLeftItemNum(planIndex)
    local itemTotal = self:getItemData_total()
    
    local costTb = self:getCostTb(planIndex)
    local leftitemData = {}
    for k, v in pairs(itemTotal) do
        local leftNum = v or 0
        if costTb and costTb[k] then
            leftNum = leftNum - costTb[k]
        end
        leftitemData[k] = leftNum
    end
    self.leftTb[planIndex] = leftitemData
end

-- 获取某个方案当前的道具剩余数量
function armyFormationVoApi:getLeftItemData(planIndex)
    return self.leftTb[planIndex] or {}
end

-- 获取模块道具信息（某方案对应的剩余量）
function armyFormationVoApi:getItemData(planIndex)
    local leftCountTb = self:getLeftItemData(planIndex)
    local retTb = {}
    for k1, v1 in pairs(leftCountTb) do
        local keyTb = Split(k1,"_")
        local itemType = keyTb[1]
        local itemKey = keyTb[2]
        local itemCount = v1
        if retTb[itemType] == nil then
            retTb[itemType] = {}
        end
        if itemType and itemKey then
            retTb[itemType][itemKey] = itemCount
        end
    end

    return retTb
end

-- 获取某道具的原始总量
function armyFormationVoApi:getItemTotalCount(type, key)
    local totalCount = 0
    local itemTotal = self:getItemData_total()
    for k1, v1 in pairs(itemTotal) do
        local keyTb = Split(k1,"_")
        local itemType = keyTb[1]
        local itemKey = keyTb[2]
        if itemType == type and itemKey == key then
            totalCount = v1
        end

    end

    return totalCount
end

-- 配置读取
function armyFormationVoApi:getConfig(key)
    local cfg
    if key and armyFormationCfg[key] then
        cfg = armyFormationCfg[key]
    else
        cfg = armyFormationCfg
    end
    return cfg
end

-- 某个等级旗帜的配置
function armyFormationVoApi:getFlagCfg(index, lv)
    if index and lv then
        return self:getConfig("flagList")["f"..index][lv + 1]
    elseif index and lv == nil then
        return self:getConfig("flagList")["f"..index]
    end
end

-- 某个旗帜能装配的印记的列表
function armyFormationVoApi:getImprintTbCfgByPos(index)
    local imprintTb = {}
    local flagCfg = self:getFlagCfg(index, 1)
    if flagCfg then
        imprintTb = flagCfg.imprintId
    end
    return imprintTb
end

-- 旗帜信息
function armyFormationVoApi:getFlagInfo(index, planIndex)
    local usingPlanIndex = planIndex or armyFormationVoApi:getUsingPlanIndex()
    local flagInfo
    if self.flaginfo and self.flaginfo[usingPlanIndex] then
        if index then
            flagInfo = self.flaginfo[usingPlanIndex][index]
        else
            flagInfo = self.flaginfo[usingPlanIndex]
        end
    else
        flagInfo = {}
    end
    return flagInfo
end

-- 所有旗帜中最小的等级值
function armyFormationVoApi:getFlagMinLv()
    local flagInfo = self:getFlagInfo()
    local minLv = flagInfo[1][2]
    for k, v in pairs(flagInfo) do
        if v[2] < minLv then
            minLv = v[2]
        end
    end
    return minLv
end

-- 判断某个旗帜是不是已经满级
function armyFormationVoApi:checkGetMaxLv(flagIndex, planIndex, cfgMaxLv)
    local getMaxLv = false
    local flagInfo = self:getFlagInfo(flagIndex, planIndex)
    local flagCfg = armyFormationVoApi:getFlagCfg(flagIndex)
    local maxLv = flagCfg[SizeOfTable(flagCfg)].lv
    if cfgMaxLv ~= nil then
        maxLv = cfgMaxLv
    end
    if flagInfo[2] >= maxLv then
        getMaxLv = true
    end
    return getMaxLv
end

-- 判断是不是所有旗帜都满级了
function armyFormationVoApi:checkAllFlagGetMaxLv(planIndex, cfgMaxLv)
    local allFlagGetMaxLv = true
    local flagCount = self:getFlagTotalCount()
    for i = 1, flagCount, 1 do
        if self:checkGetMaxLv(i, planIndex, cfgMaxLv) == false then
            allFlagGetMaxLv = false
            do break end
        end
    end
    return allFlagGetMaxLv
end

-- 某个阵势的信息
function armyFormationVoApi:getZhenshiInfo(index)
    local usingPlanIndex = armyFormationVoApi:getUsingPlanIndex()
    local zhenshiInfo
    if self.zhenshi and self.zhenshi[usingPlanIndex] then
        if index then
            zhenshiInfo = self.zhenshi[usingPlanIndex][index]
        else
            zhenshiInfo = self.zhenshi[usingPlanIndex]
        end
    else
        zhenshiInfo = {}
    end
    return zhenshiInfo
end

-- 阵势随机出来的待保存的属性
function armyFormationVoApi:getNewZhenshiInfo()
    local newZhenshiInfo = {}
    local allInfo = self:getZhenshiInfo()
    local newAttCount = 0
    for k, v in pairs(allInfo) do
        table.insert(newZhenshiInfo, v[4])
        if v[4] and v[4] ~= 0 and v[4] ~= "" then
            newAttCount = newAttCount + 1
        end
    end
    return newZhenshiInfo, newAttCount
end

-- 旗帜（印记）的名字
function armyFormationVoApi:getImprintNameById(imprintId)
    return getlocal("armyFormation_lb_flagName_"..imprintId)
end

-- 已经装配印记的旗帜的数量
function armyFormationVoApi:getCurEquipImprintCount()
    local flagInfoAll = self:getFlagInfo()
    local count = 0
    for k, v in pairs(flagInfoAll) do
        if v[1] and v[1] ~= "" then
            count = count + 1
        end
    end
    return count
end

-- 某个旗帜上转配的印记id
function armyFormationVoApi:getEquipImprintId(flagIndex)
    local imprintId
    if flagIndex then
        local flagInfo = self:getFlagInfo(flagIndex)
        if flagInfo and flagInfo[1] ~= nil and flagInfo[1] ~= "" then
            imprintId = flagInfo[1]
        end
    end
    return imprintId
end

-- 是不是没装配任何印记（所有旗帜上）
function armyFormationVoApi:equipImprintCount()
    local flagCount = self:getFlagTotalCount()
    local equipCount = 0
    for i = 1, flagCount, 1 do
        local imprintId = self:getEquipImprintId(i)
        if imprintId ~= nil and imprintId ~= "" then
            equipCount = equipCount + 1
        end
    end
    return equipCount
end

-- 某种类型印记的配置
function armyFormationVoApi:getImprintCfg(imprintId)
    local imprintCfg
    if imprintId then
        imprintCfg = self:getConfig("imprintList")[imprintId]
    end
    return imprintCfg
end

-- 印记图标
function armyFormationVoApi:getImprintIcon(imprintId)
    local imprintCfg = self:getImprintCfg(imprintId)
    local imgStr
    if imprintCfg.shipType ~= nil and imprintCfg.attr ~= nil then
        imgStr = "armyFormation_imprintIcon_"..imprintCfg.shipType.."_"..imprintCfg.attr..".png"
    elseif imprintCfg.bid ~= nil then
        imgStr = "armyFormation_imprintIcon_"..imprintCfg.bid..".png"
    elseif imprintCfg.attr ~= nil then
        imgStr = "armyFormation_imprintIcon_"..imprintCfg.attr..".png"
    end
    return imgStr
end

-- 旗帜的总等级和
function armyFormationVoApi:getFlagTotalLv()
    local totalLv = 0
    local flagInfo = self:getFlagInfo()
    for k, v in pairs(flagInfo) do
        if v and v[2] then
            totalLv = totalLv + v[2]
        end
    end
    return totalLv
end

-- 所有阵容中是不是有所有旗帜都达到满级的（兑换道具那个接口需要这个条件）
function armyFormationVoApi:checkHasAllMaxFlag()
    local totalPlanCount = self:getConfig("saveLimit")
    local has = false
    for i = 1, totalPlanCount, 1 do
        local cfgNeedMinLv = self:getConfig("exchangeNeedLv") -- 可以兑换道具需要旗帜达到的最低等级
        local allMax = armyFormationVoApi:checkAllFlagGetMaxLv(i, cfgNeedMinLv)
        if allMax == true then
            has = true
            do break end
        end
    end
    return has
end

-- 阵势激活状态展示图标
function armyFormationVoApi:getZhenshiShowIcon()
    local unlockCount = self:getZhenshiUnlockCount()
    local picStr = "armyFormation_centerBg1.png"
    if unlockCount > 0 then
        picStr = "armyFormation_centerBg"..unlockCount..".png"
    end
    return picStr
end

-- 阵势的配置
function armyFormationVoApi:getZhenshiCfg(index)
    if index then
        return self:getConfig("formationList")[index]
    else
        return self:getConfig("formationList")
    end 
end

-- 当前已经解锁的阵势的条数
function armyFormationVoApi:getZhenshiUnlockCount()
    local unlockCount = 0
    local formationData = self:getZhenshiInfo()
    for k, v in pairs(formationData) do
        if v[2] == 1 then
            unlockCount = unlockCount + 1
        end
    end
    return unlockCount
end

-- 已经上锁的阵势属性的数量（已经解锁的位置）
function armyFormationVoApi:getLockAtttrbuteCount()
    local formationData = self:getZhenshiInfo() -- 当前随机出来的阵势属性信息
    local lockCount = 0
    for k, v in pairs(formationData) do
        if (v[1] and v[1] ~= "" and v[1] ~= 0) and v[2] == 1 and v[3] == 1 then
            lockCount = lockCount + 1
        end
    end
    return lockCount
end

-- 判断某一条阵势属性是否已经上锁
function armyFormationVoApi:checkZhenshiAttIsLock(index)
    local isLock = false
    local zhenshiInfo = self:getZhenshiInfo(index)
    if zhenshiInfo[3] and zhenshiInfo[3] == 1 then
        isLock = true
    end
    return isLock
end

-- 获取某个旗帜装配的属性信息
function armyFormationVoApi:getAttributeInfoByFlagIndex(flagIndex, lv, imprintId)
    local flagInfo = self:getFlagInfo(flagIndex)
    local attData
    local flagLv = lv or flagInfo[2]
    local equipId = imprintId or flagInfo[1]
    if equipId and equipId ~= "" and flagLv then -- 印记
        local flagCfg = self:getFlagCfg(flagIndex, flagLv)
        local imprintCfg = armyFormationVoApi:getImprintCfg(equipId)
        attData = {attr=imprintCfg.attr, bid=imprintCfg.bid, shipType=imprintCfg.shipType, value=flagCfg.valueRate*imprintCfg.value, valueType=imprintCfg.valueType}
    end
    return attData
end

-- 装配属性的描述文本以及对应的值
function armyFormationVoApi:getFlagAttDesc(flagIndex, lv, imprintId)
    local flagInfo = self:getFlagInfo(flagIndex)
    local flagLv = lv or flagInfo[2]
    local attData = self:getAttributeInfoByFlagIndex(flagIndex, flagLv, imprintId)
    if attData == nil then
        do return nil end
    end

    local descTb = {}
    local descStr = ""
    local attName = ""
    local attValue = ""

    if attData.bid then -- buff
        local showValue = attData.value
        if attData.valueType == 1 then
            showValue = attData.value * 100
        end
        attValue = showValue

        attName = getlocal("buff_name_"..attData.bid)
        descStr = getlocal("buff_name_"..attData.bid, {showValue})
    else -- 属性
        local showValue = attData.value
        if attData.valueType == 1 then
            showValue = (attData.value*100).."%"
        end
        attValue = showValue

        attName = getlocal("ship_name"..attData.shipType)..getlocal("property_"..attData.attr)
        if G_isLongLanguage()==true then
            attName = getlocal("ship_name"..attData.shipType).." "..getlocal("property_"..attData.attr)
        end
        descStr = attName.." +"..showValue
    end
    descTb = {name=attName, value=attValue, str=descStr}
    return descTb
end

function armyFormationVoApi:formatAttPreviewDesc(group, index)
    local descTb
    local attrShowList = self:getConfig("attrShowList")
    if attrShowList[group] and attrShowList[group][index] then
        local attInfo = attrShowList[group][index]
        local attName = getlocal("ship_name"..attInfo.shipType)..getlocal("property_"..attInfo.attr)
        if G_isLongLanguage()==true then
            attName = getlocal("ship_name"..attInfo.shipType).." "..getlocal("property_"..attInfo.attr)
        end

        local minValue = attInfo.minValue
        local maxValue = attInfo.maxValue
        local minValueStr = "+"..minValue
        local maxValueStr = "+"..maxValue
        if attInfo.valueType == 1 then
            minValueStr = "+"..(minValue*100).."%"
            maxValueStr = "+"..(maxValue*100).."%"
        end

        descTb = {attName=attName, minValueStr=minValueStr, maxValueStr=maxValueStr}
    end
    return descTb
end

-- 某条阵势属性的配置
function armyFormationVoApi:getFormationCfg(formationId)
    if formationId and formationId ~= "" then
        return self:getConfig("attrList")[formationId]
    else
        return self:getConfig("attrList")
    end
    
end

-- 获取阵势属性的描述文本
function armyFormationVoApi:getFormationAttDescById(formationId)
    local descStr = ""
    if formationId then
        local attCfg = self:getFormationCfg(formationId)
        local nameStr = getlocal("ship_name"..attCfg.shipType)..getlocal("property_"..attCfg.attr)
        if G_isLongLanguage()==true then
            nameStr = getlocal("ship_name"..attCfg.shipType).." "..getlocal("property_"..attCfg.attr)
        end
        local attValue = attCfg.value
        local valueStr = attValue
        if attCfg.valueType == 1 then
            valueStr = (attValue*100).."%"
        end
        descStr = nameStr.." +"..valueStr
    end
    return descStr 
end

-- 阵势的随机属性文本
function armyFormationVoApi:getFormationAttDesc()
    local formationData = self:getZhenshiInfo() -- 当前随机出来的阵势属性信息
    local formationCfg = self:getZhenshiCfg()
    local formationCount = SizeOfTable(formationData)
    local attTb = {}
    for i = 1, formationCount, 1 do
        local singleData = formationData[i]
        local formationId = singleData[1]
        if formationId and formationId ~= "" then
            local attCfg = self:getFormationCfg(formationId)
            local nameStr = getlocal("ship_name"..attCfg.shipType)..getlocal("property_"..attCfg.attr)
            if G_isLongLanguage()==true then
                nameStr = getlocal("ship_name"..attCfg.shipType).." "..getlocal("property_"..attCfg.attr)
            end
            if attTb[(attCfg.attr).."_"..(attCfg.shipType)] == nil then
                attTb[(attCfg.attr).."_"..(attCfg.shipType)] = {name=nameStr, value=attCfg.value, valueType=attCfg.valueType}
            else
                local oldValue = attTb[(attCfg.attr).."_"..(attCfg.shipType)].value
                attTb[(attCfg.attr).."_"..(attCfg.shipType)].value = oldValue + attCfg.value
            end
        end
    end

    local descTb = {}
    for k, v in pairs(attTb) do
        local valueNum = v.value
        if v.valueType == 1 then
            valueNum = (valueNum*100).."%"
        end
        table.insert(descTb, {name=v.name, value=valueNum, str=v.name.." +"..valueNum})
    end
    return descTb
end

-- 判断某个槽位是不是有足够的材料可以升级
function armyFormationVoApi:checkCanUpgradeSlot(flagIndex)
    local flagCfg = self:getConfig("flagList")["f"..flagIndex]
    local flagInfo = self:getFlagInfo(flagIndex)
    local curLv = flagInfo[2] -- 当前等级
    local maxLv = SizeOfTable(flagCfg) - 1
    local canLv = false
    if curLv >= maxLv then -- 达到最大等级
        canLv = false
    elseif flagInfo[1] == nil or flagInfo[1] == "" or flagInfo[1] == 0 then -- 没装配印记
        canLv = false
    else -- 材料够不够
        local nextLv = math.min(curLv+1, maxLv)
        local nextLvCfg = flagCfg[nextLv + 1] -- 下一等级改旗帜位的配置
        if nextLvCfg then
            local needProp = nextLvCfg.needProp
            local itemTb = FormatItem(needProp)
            local isEnough = true
            for k, v in pairs(itemTb) do
                local itemCount = self:getItemCount(v.type, v.key)
                if itemCount < v.num then
                    isEnough = false
                    do break end
                end
            end
            canLv = isEnough
        end
    end
    return canLv
end

-- 判断是否有可以升级的旗帜
function armyFormationVoApi:checkHasFlagCanUpgrade()
    local canUpgrade = false
    local flagCount = self:getFlagTotalCount() -- 旗帜总数量
    for i = 1, flagCount, 1 do
        if self:checkCanUpgradeSlot(i) == true then
            canUpgrade = true
            do break end
        end
    end
    return canUpgrade
end

-- 获取模块内某个道具数量
function armyFormationVoApi:getItemCount(type, key)
    local itemCount = 0
    local usingPlanIndex = armyFormationVoApi:getUsingPlanIndex()
    local itemTb = self:getItemData(usingPlanIndex)
    if itemTb and itemTb[type] and itemTb[type][key] then
        itemCount = itemTb[type][key]
    end
    return itemCount
end

-- 增加某种道具的个数
function armyFormationVoApi:addPropByKey(type, key, addValue)
    local realKey = type.."_"..key
    local oldNum = 0
    if self.item and self.item[realKey] then
        oldNum = self.item[realKey]
    end
    self.item[realKey] = oldNum + addValue
    local usingPlanIndex = self:getUsingPlanIndex() 
    self:updateLeftItemNum(usingPlanIndex)
end

-- 旗帜以及对应的装配的印记图标
function armyFormationVoApi:getFlagIcon(posIndex, parent, callback, ptb)
    ptb = ptb or {}
    local layerNum = ptb.layerNum or nil
    local touchNum = ptb.touchNum or 1
    local isBig = ptb.isBig or nil
    local commonBgVisible = ptb.commonBgVisible
    local scaleValue = ptb.scaleValue or 1
    local showLvEff = ptb.showLvEff

    local function flagTouch(object,name,tag)
        if callback then
            callback(object,name,tag)
        end
    end
    
    local flagInfo = self:getFlagInfo(posIndex) -- 旗帜信息
    local slotBgStr = "armyFormation_posBg2_"..posIndex..".png"
    if isBig == true then
        slotBgStr = "armyFormation_posBg1_"..posIndex..".png"
    end
    -- 槽位底图
    local iconBg = G_addSp(parent, getCenterPoint(parent), slotBgStr, {anchorCcp=ccp(0.5, 0.5),layerNum=layerNum,touchNum=touchNum,callFun=flagTouch,scale=1, tag=posIndex})
    -- 装配的印记
    local imprintId = flagInfo[1]
    local imprintLv = flagInfo[2]
    if imprintId ~= "" then
        -- 图标底图
        local commonIconBg = G_addSp(iconBg, getCenterPoint(iconBg), "armyFormation_imprintIconBg.png", {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=1})
        if scaleValue then
            commonIconBg:setScale(scaleValue)
        end
        if commonBgVisible == false then
            commonIconBg:setOpacity(0)
        end
        local imprintIconStr = armyFormationVoApi:getImprintIcon(imprintId)
        G_addSp(commonIconBg, getCenterPoint(commonIconBg), imprintIconStr, {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=1})
    end
    -- 槽位等级
    if imprintLv then
        local lvBg = G_addSp(iconBg, ccp(G_getW(iconBg)/2, 0), "armyFormation_numBg.png", {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=2})
        G_addLb(lvBg, getCenterPoint(lvBg), imprintLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=1})
        if showLvEff == true then
            local effSp1 = G_addOneEff(lvBg, getCenterPoint(lvBg), 10, "armyForamtion_lvChange_", {delay = 0.1, isOne=true, childNum=2, scale=0.8})
            G_setBlendFunc(effSp1, GL_SRC_ALPHA, GL_ONE)
        end
    end

    return iconBg
end

-- 拆卸某个旗帜之后返还的材料数量（升级旗帜只会消耗一种道具，直接返回道具的数量）
function armyFormationVoApi:getUnloadGiveBackItemData(flagIndex, lv)
    local retNum = 0
    if lv > 0 then
        local flagLvTb = self:getFlagCfg(flagIndex)
        for k, v in pairs(flagLvTb) do
            if v and v.lv <= lv and v.needProp then
                local itemInfo = FormatItem(v.needProp)[1]
                retNum = retNum + itemInfo.num
            end
        end
    end
    local returnRate = self:getConfig("returnRate")
    return retNum*returnRate
end

-- 拆卸所有旗帜后返还的材料数量
function armyFormationVoApi:getBatchUnloadGiveBackItemData()
    local flagData = self:getFlagInfo()
    local retNum = 0
    for k, v in pairs(flagData) do
        retNum = retNum + self:getUnloadGiveBackItemData(k, v[2])
    end
    return retNum
end

-- 升级旗帜需要消耗的道具配置
function armyFormationVoApi:getUpLvPropCfg()
    return self:getConfig("upProp")
end

-- 判断是不是所有旗帜都是0级
function armyFormationVoApi:checkIsZero(isAll, flagIndex)
    local isZero = true
    if flagIndex ~= nil then -- 某一个旗帜
        local flagData = self:getFlagInfo(flagIndex)
        if flagData and flagData[2] and flagData[2]>0 then
            isZero = false
        end
    elseif isAll == true then -- 所有旗帜
        local flagData = self:getFlagInfo()
        for k, v in pairs(flagData) do
            if v and v[2] > 0 then
                isZero = false
                do break end
            end
        end
    end
    return isZero
end

-- 阵势图标
function armyFormationVoApi:getZhenshiIcon(layerNum, touchNum, callFunc, parent, pos, ptb)
    ptb = ptb or {}
    local isAddEff = ptb.isAddEff or nil
    local function zhenshiInfoHandler()
        if callFunc then
            callFunc()
        end
    end
    local zhenshiShowPic = self:getZhenshiShowIcon()
    local zhenshiUnlockCount = self:getZhenshiUnlockCount()
    local zhenshiIcon = G_addSp(parent, pos, zhenshiShowPic, {anchorCcp=ccp(0.5, 0.5),layerNum=layerNum,touchNum=touchNum,callFun=zhenshiInfoHandler,scale=1, childNum=1})
    local unlockStr = getlocal("backstage30671")
    if zhenshiUnlockCount > 0 then
        unlockStr = getlocal("armyFormation_lb_unlockCount", {zhenshiUnlockCount})
    end
    local unlockLb = G_addLb(zhenshiIcon, ccp(G_getW(zhenshiIcon)/2, 28), unlockStr, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=4})
    local countBg = G_addScale9Sp(zhenshiIcon, ccp(G_getW(zhenshiIcon)/2, 28), "armyFormation_numBg.png", CCRect(24, 11, 2, 2), CCSizeMake(G_getW(unlockLb)+20, 22), {anchorCcp=ccp(0.5,0.5), childNum=3})
    if isAddEff and isAddEff == true then
        local effSp = G_addOneEff(zhenshiIcon, getCenterPoint(zhenshiIcon), 10, "armyForamtion_zhenshiEff_", {delay = 0.1, scale = 1, childNum=2})
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
    end
    return zhenshiIcon
end

-- 开启等级
function armyFormationVoApi:getOpenLevel()
    return self:getConfig("openLv")
end

-- 开关开了没
function armyFormationVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("armyFormationSwitch")
end

-- 旗帜的总数量
function armyFormationVoApi:getFlagTotalCount()
    return self:getConfig("flagNums")
end

function armyFormationVoApi:checkSysOpen()
    local isOpen = false
    local permitLevel = self:getOpenLevel()
	if playerVoApi:getPlayerLevel() >= permitLevel and self:checkSwitchOpen() == true then
        isOpen = true
    end
    return isOpen
end

-- 军阵当前生效的buff（旗帜装配的印记附带的效果）
function armyFormationVoApi:getBuffTb()
    local buffTb = {}
    local flagCount = self:getFlagTotalCount()
    for i = 1, flagCount, 1 do
        local attData = self:getAttributeInfoByFlagIndex(i)
        if attData and attData.bid then
            local buffValue = attData.value or 0
            local buffData = {id=attData.bid, v=buffValue}
            table.insert(buffTb, buffData)
        end
    end

    return buffTb
end

-- 军阵增加的带兵量（阵势随机属性可能会有这种效果）
function armyFormationVoApi:getAddTroopsNum()
    local addNum = 0
    local formationData = self:getZhenshiInfo() -- 当前随机出来的阵势属性信息
    for k, v in pairs(formationData) do
        if (v[1] and v[1] ~= "" and v[1] ~= 0) and v[2] == 1 then
            local attId = v[1]
            local attCfg = self:getFormationCfg(attId)
            if attCfg.attr and attCfg.attr == "add" then
                addNum = addNum + attCfg.value
            end
        end
    end
    return addNum
end

function armyFormationVoApi:checkLvEnough(noTips)
    local permitLevel = self:getOpenLevel()
	if permitLevel > playerVoApi:getPlayerLevel() then
		if noTips ~= true then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
		end
        return false
    else
    	return true
    end
end

---------------接口----------------

-- 刷新
function armyFormationVoApi:refreshData(callback)
    if self:checkLvEnough(true) == false then
        do return end
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_refresh(requestCallBack)
end

-- 拆解旗帜
function armyFormationVoApi:unload(idx, callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_unload(idx, requestCallBack)
end

-- 拆解所有旗帜
function armyFormationVoApi:unloadAll(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_unloadAll(requestCallBack)
end

-- 兑换道具
function armyFormationVoApi:exchangeItem(callback, num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            -- 奖励数据
            local getProp = self:getConfig("exchangeProp")
            local rewardData = FormatItem(getProp)[1]
            local rewardInfo = {}
            rewardInfo[rewardData.type]={}
            rewardInfo[rewardData.type][rewardData.key] = num

            FormatItem2(rewardInfo,nil,true)
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_exchangeItem(requestCallBack, num)
end

-- 装配印记
function armyFormationVoApi:wearAtttrbute(idx, qizhi, callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_wear(idx, qizhi, requestCallBack)
end

-- 阵势属性上锁
function armyFormationVoApi:lockAtttrbute(idx, status, callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_lock(idx, status, requestCallBack)
end

-- 洗练属性
function armyFormationVoApi:washAtttrbute(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_wash(requestCallBack)
end

-- 升级某个旗帜
function armyFormationVoApi:upgrade(idx, callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_upgrade(idx, requestCallBack)
end

-- 批量升级旗帜
function armyFormationVoApi:upgradeAll(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_upgradeAll(requestCallBack)
end

-- 选择军阵方案
function armyFormationVoApi:selectPlan(callback,sid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_selectPlan(requestCallBack,sid)
end

-- 替换阵势属性
function armyFormationVoApi:replaceZhenshiAtt(callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:armyFormation_replaceZhenshiAtt(requestCallBack)
end
---------------界面----------------

-- 主界面
function armyFormationVoApi:showMainDialog(layerNum)
    if self:checkLvEnough(false) == false then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/armyFormation/armyFormationMainDialog"
    local td=armyFormationMainDialog:new()
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("armyFormation_lb_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 单个槽位信息展示面板
function armyFormationVoApi:showSlotInfoDialog(layerNum, posNum, callBackFunc)
    require "luascript/script/game/scene/gamedialog/armyFormation/armyFormationSlotInfoDialog"
    local td=armyFormationSlotInfoDialog:new(layerNum, posNum, callBackFunc)
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, "",true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 更换印记的面板
function armyFormationVoApi:showFlagImprintChangeDialog(layerNum, posNum, callBackFunc)
    require "luascript/script/game/scene/gamedialog/armyFormation/armyFormationChangeFlagDialog"
    local td=armyFormationChangeFlagDialog:new(layerNum, posNum, callBackFunc)
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, "",true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 阵势信息面板
function armyFormationVoApi:showFormationInfoDialog(layerNum, callBackFunc)
    require "luascript/script/game/scene/gamedialog/armyFormation/armyFormationZhenshiInfoDialog"
    local td=armyFormationZhenshiInfoDialog:new(layerNum, callBackFunc)
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, "",true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 技能库展示面板
function armyFormationVoApi:showAttListDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/armyFormation/armyFormationAttListSD"
	local td = armyFormationAttListSD:new()
	local params = {layerNum = layerNum, titleStr = getlocal("armyFormation_lb_attPool"), width = 540, height = 410}
	td:init(params)
end

-- 拆卸旗帜材料展示弹板
function armyFormationVoApi:showFlagUnloadDialog(layerNum, isBatch, callFun, titleStr, descStr, itemData)
	require "luascript/script/game/scene/gamedialog/armyFormation/armyFormationFlagUnloadSD"
	local td = armyFormationFlagUnloadSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 400, dataTb={itemData=itemData, descStr=descStr, callFun=callFun, isBatch=isBatch}}
	td:init(params)
end