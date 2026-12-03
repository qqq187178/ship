--组件拓展
zjtzVoApi=
{
	initFlag = false,           --是否已经初始化数据
	
    require "luascript/script/config/gameconfig/componentUpCfg",
}

--切换服务器清理数据
function zjtzVoApi:clear()
end

function zjtzVoApi:getPermitLevel()
    return componentUpCfg.levelLimit
end

--功能是否开启：0：未开启 1：开启 2：等级不足
function zjtzVoApi:isOpen()
    if tonumber(G_getSwitch("zjtz"))==1 then
        local openLevel=self:getPermitLevel()
        local playerLv=playerVoApi:getPlayerLevel()
        if playerLv<openLevel then
            return 2,openLevel
        elseif  tacticalVoApi:getTacticalVoByPos(1) then
            -- 本系统玩法需要在所有组件都升到满级并且满星才会开启！
            local maxLv = SizeOfTable(componentCfg.exp)
            -- local maxStar = SizeOfTable(componentCfg.star)
            for i=1,6 do
                local info = tacticalVoApi:getTacticalVoByPos(i)
                if info and info:getLevel()<maxLv then -- or info:getStar()<maxStar then
                    return 3
                end
            end
        end
        return 1
    end
    return 0
end

function zjtzVoApi:showMainDialog(layerNum)
	local openFlag,needLv = self:isOpen()
    if openFlag == 1 then
        local function showDialog()
            require "luascript/script/game/scene/gamedialog/tactical/zjtzDialog"
            if tabIndex == nil then
                tabIndex = 0
            end
            local td=zjtzDialog:new()
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("zjtz_title"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                showDialog()
            end
        end
        socketHelper:getTacticalData(onRequestEnd)
    elseif openFlag == 2 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_lvNotEnought",{needLv}),30)
    elseif openFlag == 3 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("zjtz_lvNotEnought",{needLv}),30)
    end
end

-- 获取总强度
function zjtzVoApi:getQd_total()
    local xx,qdNum = zjtzVoApi:getQd_gz()
    for i=1,6 do
        local sxTb, qNum = zjtzVoApi:getQdByPos(i)
        qdNum = qdNum + qNum
    end
    return math.ceil(qdNum)
end

-- 获取共振强度
function zjtzVoApi:getBsNumByColorIdx(typeStr)
    local bsTb = {} --各个类型宝石的数量
    for i=1,6 do
        local info = tacticalVoApi:getTacticalVoByPos(i)
        if info==nil then
            return 0
        end
        local hxTb = info:getZjtzTb()
        for k,v in pairs(hxTb) do
            bsTb["type"..v] = (bsTb["type"..v] or 0) + 1
        end
    end
    return bsTb[typeStr] or 0
end

-- 获取共振强度
function zjtzVoApi:getQd_gz()
    local bsTb = {} --各个类型宝石的数量
    for i=1,6 do
        local info = tacticalVoApi:getTacticalVoByPos(i)
        if info==nil then
            return {}, 0, {}, 0
        end
        local hxTb = info:getZjtzTb()
        for k,v in pairs(hxTb) do
            bsTb["type"..v] = (bsTb["type"..v] or 0) + 1
        end
    end

    local getIdxTb = {} --记录每个种类激活的最高索引
    local curQdNum_total = 0
    local curSxTb_total = {}
    for k,v in pairs(componentUpCfg.Amplifierskill) do
        local curQdNum_one = 0
        local curSxTb_one = {}
        for k2,v2 in pairs(v) do
            local canGet = true
            for k4,v4 in pairs(v2.color) do
                if bsTb[k4]==nil or bsTb[k4]<v4 then
                    canGet=false
                end
            end
            if canGet==true then
                getIdxTb[k] = k2
                curQdNum_one = v2.power
                for k3,v3 in pairs(v2.attribute) do
                    curSxTb_one[k3] = v3
                end
            end
        end
        curQdNum_total = curQdNum_total + curQdNum_one
        for k,v in pairs(curSxTb_one) do
            if curSxTb_total[k] then
                curSxTb_total[k] = curSxTb_total[k] +v
            else
                curSxTb_total[k] = v
            end
        end
    end

    local totalTroopNum = 0
    for k,v in pairs(curSxTb_total) do
        if k=="troopsAdd" then
            totalTroopNum = totalTroopNum + v
        end
    end

    return curSxTb_total, math.ceil(curQdNum_total), getIdxTb, totalTroopNum
end

-- 获取某个位置的属性和强度，位置的属性包括共振属性， 位置的强度不包括共振强度，因为共振强度只算一份，计算总强度的时候单独加
function zjtzVoApi:getQdByPos(pix)
    local curInfo = tacticalVoApi:getTacticalVoByPos(pix)
    if curInfo==nil then
        return {},0
    end
    local curLv = curInfo:getZjtzLv()
    local curQuality = curInfo:getZjtzQuality()
    local curStar = curInfo:getZjtzStar()
    local curRankUpIdx = curInfo:getZjtzIdx()
    local hxTb = curInfo:getZjtzTb()

    local sxTb = {}
    local qdNum = 0
    -- 12个镶嵌位属性和位置等级增幅
    local hasNumTb = {}
    for i=1,12 do
        local bType = hxTb[i]
        if bType then
            local zfqCfg = componentUpCfg.Amplifiertype[bType]
            local nameStr = zfqCfg.attribute
            hasNumTb[bType] = (hasNumTb[bType] or 0) + 1
            local sttNum = math.min(zfqCfg.initial+zfqCfg.increase*curLv, zfqCfg.maxnum) * componentUpCfg.Proportion[hasNumTb[bType]]
            sxTb[nameStr] = (sxTb[nameStr] or 0) + sttNum
            qdNum = qdNum + (zfqCfg.power+zfqCfg.lvpower*curLv) * componentUpCfg.Proportion[hasNumTb[bType]]

        end
    end

    -- 阶级的属性
    if curRankUpIdx>0 then
        local qualityCfg = componentUpCfg.rankup[curRankUpIdx]
        qdNum = qdNum + qualityCfg.power
        for k,v in pairs(qualityCfg.attribute) do
            sxTb[k] = (sxTb[k] or 0) + v
        end
    end

    -- 共振属性
    local gzSxTb, xx = zjtzVoApi:getQd_gz()
    for k,v in pairs(gzSxTb) do
        if sxTb[k] then
            sxTb[k] = sxTb[k] +v
        else
            sxTb[k] = v
        end
    end

    return sxTb, qdNum
end

function zjtzVoApi:isShowBtnZz()
    for i=1,6 do
        local curInfo = tacticalVoApi:getTacticalVoByPos(i)
        if curInfo==nil then
            return false
        end
        local hxTb = curInfo:getZjtzTb()

        for j=1,12 do
            if hxTb[j]==nil then
                return false
            end
        end
    end
    return true
end

function zjtzVoApi:getTotalLv()
    local totalLv = 0
    for i=1,6 do
        local curInfo = tacticalVoApi:getTacticalVoByPos(i)
        if curInfo==nil then
            return 0
        end
        totalLv = totalLv + curInfo:getZjtzLv()
    end
    return totalLv
end

function zjtzVoApi:getTotalZjtzIdx()
    local totalZjtzIdx = 0
    for i=1,6 do
        local curInfo = tacticalVoApi:getTacticalVoByPos(i)
        if curInfo==nil then
            return 0
        end
        totalZjtzIdx = totalZjtzIdx + curInfo:getZjtzIdx()
    end
    return totalZjtzIdx
end

function zjtzVoApi:getTotalQNum()
    local totalNum = 0
    for i=1,6 do
        local curInfo = tacticalVoApi:getTacticalVoByPos(i)
        if curInfo==nil then
            return 0
        end
        totalNum = totalNum + SizeOfTable(curInfo:getZjtzTb())
    end
    return totalNum
end

function zjtzVoApi:playerEff(parent, effNum, effName, isOne, callBack)
    return G_addOneEff(parent, getCenterPoint(parent), effNum, effName, {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=5, isOne=isOne, callBack=callBack})
end

function zjtzVoApi:getCurLevelUpIdx()
    local curIdx = 1
    local curLv = 9999
    for i=1,6 do
        local curInfo = tacticalVoApi:getTacticalVoByPos(i)
        if curInfo and curInfo:getZjtzLv()<curLv then
            curLv = curInfo:getZjtzLv()
            curIdx = i
        end
    end
    return curIdx
end

function zjtzVoApi:getCurUnlockIdxTb(bigIdx)
    local cfg = componentUpCfg.Amplifier[bigIdx].rankup
    local info =  tacticalVoApi:getTacticalVoByPos(bigIdx)
    local zIdx = info and info:getZjtzIdx() or -1
    local idxTb = {}
    for k,v in pairs(cfg) do
        if v==zIdx then
            table.insert(idxTb, k)
        end
    end
    return idxTb
end

-- 生产或者改变的时候，由于后端对所有宝石重新排序了，需要新旧数据对比，找到变化的那个播放特效
function zjtzVoApi:getChangeIdx(oldInfo, newInfo)
    local oldTb = oldInfo:getZjtzTb()
    local newTb = newInfo:getZjtzTb()
    local oldIdTb = {}
    local newIdTb = {}
    for k,v in pairs(oldTb) do
        oldIdTb["a"..v] = (oldIdTb["a"..v] or 0) + 1
    end
    for k,v in pairs(newTb) do
        newIdTb["a"..v] = (newIdTb["a"..v] or 0) + 1
    end
    for k,v in pairs(newIdTb) do
        if v>(oldIdTb[k] or 0) then
            for k2,v2 in pairs(newTb) do
                if "a"..v2==k then
                    return k2
                end
            end
        end
    end
end

function zjtzVoApi:getEffectValueStr(key,value,notSymbol,wuNai,validNum)
    local str = ""
    if notSymbol~=true then
        str = "+"
    end
    if value==0 or key == "troopsAdd" or key=="first" or key=="arp" or key=="armor" then
        str = str .. string.format("%.1f", self:formatEffectValue(key,value))
    else
        str = str .. (string.format("%."..(validNum or 4).."f",value) * 100)
        if wuNai==true then
            str=str.."%%"
        else
            str=str.."%"
        end
    end
    return str
end

function zjtzVoApi:formatEffectValue(key,value)
    if key=="troopsAdd" or key=="first" then
        return math.ceil(value)
    else
        return value
    end
end

function zjtzVoApi:showBuildingTips(key,value)
    local curInfo = tacticalVoApi:getTacticalVoByPos( zjtzVoApi:getCurLevelUpIdx() )
    if curInfo==nil then
        return false
    end
    local curLv = curInfo:getZjtzLv()
    local curRankUpIdx = curInfo:getZjtzIdx()

    if componentUpCfg.lvup[curLv+1] then
        local costTb = FormatItem(componentUpCfg.lvup[curLv+1].cost, true, true)
        if costTb and costTb[1] and costTb[2] then
            local hasNum1 = tacticalVoApi:getExp()
            local hasNum2 = tacticalVoApi:getPropNumByType(costTb[2].key)
            local costNum1 = costTb[1].num
            local costNum2 = costTb[2].num
            if hasNum1>costNum1 and hasNum2>costNum2 then
                return true
            end
        end
    end

    for i=1,6 do
        local curInfo = tacticalVoApi:getTacticalVoByPos( i )
        if curInfo then
            local curRankUpIdx = curInfo:getZjtzIdx()
            if curRankUpIdx and componentUpCfg.rankup[curRankUpIdx+1] then
                local needLv = componentUpCfg.rankup[curRankUpIdx+1].lv
                local curLv = curInfo:getZjtzLv() or 0
                local costTb = FormatItem(componentUpCfg.rankup[curRankUpIdx+1].cost)
                if costTb and costTb[1] and costTb[2] then
                    local hasNum1 = tacticalVoApi:getPropNumByType(costTb[1].key)
                    local hasNum2 = tacticalVoApi:getPropNumByType(costTb[2].key)
                    local costNum1 = costTb[1].num
                    local costNum2 = costTb[2].num
                    if hasNum1>costNum1 and hasNum2>costNum2 and curLv>=needLv then
                        return true
                    end
                end
            end
        end
    end
    
end

--返回战报中用的图标
function zjtzVoApi:getTacticalIconForReport(tPos,data)
    local posBg = CCSprite:createWithSpriteFrameName("zjtz_report_bkg.png")

    local posIcon = CCSprite:createWithSpriteFrameName("zjtz_report_bkg.png")
    posIcon:setScale(0.6)
    posIcon:setAnchorPoint(ccp(0.5,0.5))
    posIcon:setPosition(ccp(posBg:getContentSize().width/2,posBg:getContentSize().height/2-8))
    posBg:addChild(posIcon,1)

    local posIcon = CCSprite:createWithSpriteFrameName("zjtz_num"..tPos..".png")
    posIcon:setScale(0.6)
    posIcon:setAnchorPoint(ccp(0.5,0.5))
    posIcon:setPosition(ccp(posBg:getContentSize().width/2,posBg:getContentSize().height/2-8))
    posBg:addChild(posIcon,1)

    local dataTb = Split(data, "-")
    local mLevel=dataTb[1]--等级
    local mStar=math.floor(dataTb[2]/10)
    
    local lvLb = GetTTFLabel(G_LV()..mLevel,18)
    lvLb:setAnchorPoint(ccp(0.5,0))
    lvLb:setPosition(ccp(posBg:getContentSize().width*0.5,2))
    posBg:addChild(lvLb,2)

    --星级
    iconSize = 18
    maxNum = 5
    posX,posY = (posBg:getContentSize().width - iconSize * maxNum)/2 + iconSize/2,posBg:getContentSize().height - iconSize/2 - 10
    local starPic,starSp
    for s=1,maxNum do
        starSp = tolua.cast(posBg:getChildByTag(100+s),"CCSprite")
        if starSp then
            starSp:removeFromParentAndCleanup(true)
            starSp = nil
        end
        if mStar < s then
            starPic = "zjtz_nl2.png"
        else
            starPic = "zjtz_nl1.png"
        end
        starSp = CCSprite:createWithSpriteFrameName(starPic)
        starSp:setAnchorPoint(ccp(0.5,0.5))
        starSp:setPosition(ccp(posX,posY))
        starSp:setScale((iconSize-2)/starSp:getContentSize().width)
        posBg:addChild(starSp,5+s)
        posX = posX + iconSize
    end

    return posBg
end