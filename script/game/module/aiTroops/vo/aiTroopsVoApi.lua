aiTroopsVoApi = {
    guideFlag=0
}

function aiTroopsVoApi:getSpeedCost(curProduce)
    if curProduce == 0 then
        return
    end
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    local costOne=aiTroopsCfg.timeCost
    local timeNum=vo.speed.n+1
    if G_isToday(vo.speed.t)==false then
        timeNum=1
    end
    local timeCost=aiTroopsCfg.timeCost[timeNum] or aiTroopsCfg.timeCost[#aiTroopsCfg.timeCost]
    local lastTime=vo.allQueue[curProduce].et-base.serverTime
    local costNum=math.ceil(lastTime/aiTroopsCfg.timeUnit)*timeCost
    return costNum,timeNum
end

function aiTroopsVoApi:getAllQd()
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    local qd=0
    for k,v in pairs(vo.troops) do
        qd=qd+v:getQD()
    end
    return qd
end

function aiTroopsVoApi:getShipQ()
    local maxShipType=1
    local totalQD=self:getAllQd()
    local cfg=aiTroopsCfg.shipGroup
    for k,v in pairs(cfg) do
        if totalQD>=v.unlockQd then
            maxShipType=math.max(maxShipType, v.shipType)
        end
    end
    return maxShipType
end

-- descParm=文字描述参数标记（
-- 1=数值（对应value），2=百分比（对应percent），
-- 3=属性（对应attType），4=船类型（对应shipType，若shipType=0，表示“全体部队”）
-- 5=品质（对应qualityNeed），6=组合的ai部队类型（对应aiType）
-- 7=round字段表示回合数的
function aiTroopsVoApi:getSkillDesc(skillData)
    G_log("skill.....")
    G_dayin(skillData)
    local desc=skillData.cfg.desc
    local value=skillData.value
    local percent=skillData.percent
    local descParm=skillData.cfg.descParm
    local attType=skillData.attType
    local shipType=skillData.shipType or {0}
    local qualityNeed=skillData.qualityNeed
    local aiType=skillData.aiType
    local round=skillData.round

    local vIdx=1
    local pIdx=1
    local aIdx=1
    local sIdx=1
    local tIdx=1
    local parmTb={}
    local shipNameTb={
        a0="aiTroops_lb71", 
        a1="help4_t1_t1", 
        a2="help4_t1_t2", 
        a4="help4_t1_t3", 
        a8="help4_t1_t4"
    }
    for k,v in pairs(descParm) do
        if v==1 then
            table.insert(parmTb, FormatNumber(value[vIdx]))
            vIdx=vIdx+1
        elseif v==2 then
            table.insert(parmTb, percent[pIdx]=="" and "" or percent[pIdx]*100)
            pIdx=pIdx+1
        elseif v==3 then
            table.insert(parmTb, getlocal("property_"..attType[aIdx]) )
            aIdx=aIdx+1
        elseif v==4 then
            table.insert(parmTb, getlocal(shipNameTb["a"..shipType[sIdx]]) )
            sIdx=sIdx+1
        elseif v==5 then
            table.insert(parmTb, getlocal("serverCompetition_ship_color_"..qualityNeed) )
        elseif v==6 then
            table.insert(parmTb, getlocal("aitroops_name_"..aiType[tIdx]))
            tIdx=tIdx+1
        elseif v==7 then
            table.insert(parmTb, round)
        end
    end
    local descStr=getlocal(desc, parmTb)
    return descStr
end

-- 获取羁绊组合的达到的最低品质
function aiTroopsVoApi:getJbQuality(typeTb)
    local minQ=99
    local fNum=0
    local allAiTb=AITroopsFleetVoApi:getAiTroopsVo().troops
    for m,n in pairs(allAiTb) do
        for k,v in pairs(typeTb) do
            if n.aiCfg.type==v then
                fNum=fNum+1
                minQ=math.min(minQ, n.aiCfg.quality)
            end
        end
    end
    if fNum>=#typeTb then
        return minQ
    else
        return 1
    end
end

-- 获取目前生产的经验值
function aiTroopsVoApi:getMakeExp()
	if self:canMakeExp()==false then
		return 0
	end

	local vo=AITroopsFleetVoApi:getAiTroopsVo()
	local maxExp=aiTroopsCfg.expStore
	local preTime=vo.exque.lt
	local nowTime=base.serverTime
	local makeTime=(nowTime-preTime)
	local expCfg=aiTroopsCfg.expProduce
	local makeExp=math.floor(makeTime/expCfg[1])*expCfg[2]
	makeExp=math.min(makeExp, maxExp)

	return makeExp
end

function aiTroopsVoApi:checkIcon(icon, key)
    if icon and key then
        local subKey=string.sub(key,1,1)
        local iconW=G_getW(icon)
        local iconH=G_getH(icon)
        if subKey=="a" then
            local aiVo=aiVo:new(key)
            G_addSp(icon, ccp(iconW-25, iconH-22), aiVo.icon2 , {scale=0.8, anchorCcp=ccp(0.5,0.5)})
        elseif subKey=="f" then
            local cfg=aiTroopsCfg.fragment[key]
            G_addSp(icon, ccp(iconW-25, iconH-22), aiTroopsCfg.levelList[cfg.iconIdx].icon2 , {scale=0.7, anchorCcp=ccp(0.5,0.5)})
            G_addSp(icon, ccp(3, iconH-3), "aitroops_suipian.png" , {scale=0.8, anchorCcp=ccp(0,1)})
        end
    end
end

-- 获取AI部队的图标
function aiTroopsVoApi:getAiTroopsIcon(aid, callback, scale)
    local obj=AT_getCfgById(nil, aid)
    local ownFlag, aiInfo = aiTroopsVoApi:checkHasOwnAI(aid)
    local aiIcon = obj.icon
    local aiQuality = obj.cfg.quality
    if ownFlag == true and aiInfo then
        aiQuality = aiInfo.aiCfg.quality
    end
    local iconbg="ai_item_bkg"..aiQuality..".jpg"
    local scaleValue = scale and scale or 1
    local aiName=getlocal(obj.name)

    local iconBg = LuaCCSprite:createWithSpriteFrameName(iconbg, function(...) if callback then callback(...) end end)
    iconBg:setScale(scaleValue)
    if aiIcon then
        local icon = CCSprite:createWithSpriteFrameName(aiIcon)
        icon:setPosition(getCenterPoint(iconBg))
        iconBg:addChild(icon)
    end
    return iconBg, aiName
end

function aiTroopsVoApi:getTroopsIconNew(aid, callback, scale)
    local obj=AT_getCfgById(nil, aid)
    local ownFlag, aiVo = aiTroopsVoApi:checkHasOwnAI(aid)
    local qhLv = aiVo and aiVo.qhLv or 0
    local aiLv = aiVo and aiVo.lv or 0
    local aiName=getlocal(obj.name)
    local aiQuality = obj.cfg.quality
    if ownFlag == true and aiVo then
        aiQuality = aiVo.aiCfg.quality
    end
    local aiIcon = obj.icon
    local strenList = obj.strenList
    local scaleValue = scale and scale or 1

    local bkg=LuaCCSprite:createWithSpriteFrameName("ai_bkg_"..aiQuality..".png", function(...) if callback then callback(...) end end)
    bkg:setScale(scaleValue)

    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    G_addSp(bkg, ccp(25, bkgH-25), "ai_redBkg.png" , {anchorCcp=ccp(0.5,0.5)})
    -- 强化等级
    G_addLb(bkg, ccp(25, bkgH-25), qhLv, 18, {anchorCcp=ccp(0.5,0.5), childNum=3})
    -- 等级
    G_addLb(bkg, ccp(55, bkgH-25), G_LV()..aiLv, 22, {anchorCcp=ccp(0,0.5)})

    local fColor=G_ColorAiTb[aiQuality]
    G_addWrapLb(bkg, ccp(5, 44), aiName, G_getLS(16,14), bkgW-10, {anchorCcp=ccp(0,0.5), lbType="center", fColor=fColor})
    -- 强度
    local qdValue = 0
    if aiVo then
        qdValue = aiVo:getQD()
    end
    G_addWrapLb(bkg, ccp(5, 5), getlocal("alliance_boss_degree", {qdValue}), G_getLS(16,14), bkgW-10, {anchorCcp=ccp(0,0), lbType="center"})
    -- ai图片
    local iconStr=string.sub(aiIcon, 1,-5)
    local infoIconStr=iconStr.."_info.png"
    if aiVo then
        infoIconStr = aiVo.infoIcon
    end
    G_addSp(bkg, G_getC(bkg, 0, 10), infoIconStr, {scale=0.45, anchorCcp=ccp(0.5,0.5)})
    -- 技能图标
    local defSkillId = strenList.skill
    local defSkillCfg=aiTroopsCfg.skillList[defSkillId]
    local skillIconStr = defSkillCfg.icon
    if aiVo then
        skillIconStr = aiVo.defSkillCfg.icon
    end
    G_addSp(bkg, ccp(G_getW(bkg)-30, 86),  skillIconStr, {scale=0.7, anchorCcp=ccp(0.5,0.5)})
    return bkg, aiName
end

function aiTroopsVoApi:checkHasOwnAI(aid)
    local ownFlag = false
    local aiInfo

    local obj=AT_getCfgById(nil, aid)
    local aiType
    if obj then
        aiType = obj.cfg.type
    end

    if aiType then
        local allAiTb=AITroopsFleetVoApi:getAiTroopsVo().troops
        for m,n in pairs(allAiTb) do
            if n.aiCfg.type==aiType then
                ownFlag = true
                aiInfo = n
                do break end
            end
        end
    end
    return ownFlag, aiInfo
end

function aiTroopsVoApi:getAiVoByAid(aid)
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    for k,v in pairs(vo.troops) do
        if v.aid==aid then
            return v
        end
    end
    return nil
end

function aiTroopsVoApi:canMakeExp()
	local vo=AITroopsFleetVoApi:getAiTroopsVo()
	return vo.exque and vo.exque.s==1 or false
end

function aiTroopsVoApi:showSelectDialog(layerNum,callBack)
    local params = {}
    params.layerNum = layerNum
    params.callBack = callBack
    local allShipTb=tankVoApi:getAllTanks()
    local shipQ=self:getShipQ()
    local keyTable={}
    local shipTb={}
    local isHas=false
    for k,v in pairs(allShipTb) do
        local cfg=tankCfg[k]
        local cfg2=nil
        for k2,v2 in pairs(aiTroopsCfg.shipGroup) do
            if v2.shipType==cfg.level and v2.shipType<=shipQ then
                cfg2=v2
            end
        end
        if cfg2 then
            table.insert(keyTable,{key=tonumber(k)})
            shipTb[tonumber(k)]={v[1], cfg, cfg2}
            isHas=true
        end
    end

    G_dayin(keyTable)
    local function sortFun(a,b)
        G_dayin(a)
        G_dayin(b)
        print(a.key)
        print(b.key)
        return tankCfg[a.key].level>tankCfg[b.key].level
    end
    table.sort(keyTable, sortFun)

    params.keyTable=keyTable
    params.shipTb=shipTb

    if isHas==true then
        local sd=aiTroopsSelectTankDialog:new()
        sd:init(params)
        if aiTroopsGuideMgr.isGuiding == true then
            aiTroopsGuideMgr:toNextStep()
        end
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb86"),30)
    end
end

-- 获取背包数据，后端给的数据需要转换下
function aiTroopsVoApi:getAiBag(noExp)
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    local fTb=vo.fragments
    local pTb=vo.props
    local allTb={}
    for k,v in pairs(fTb) do
        local obj={at={{index=1}}}
        obj.at[1][k]=v
        table.insert(allTb, obj)
    end
    for k,v in pairs(pTb) do
        local obj={at={{index=1}}}
        obj.at[1][k]=v
        if noExp and k=="exp" then
        else
            table.insert(allTb, obj)
        end
    end
    return allTb
end

function aiTroopsVoApi:setBagNum(key, num)
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    if vo == nil then
        do return end
    end
    if key=="exp" then
        vo.exp=vo.exp+num
    else
        local subKey=string.sub(key,1,1)
        if subKey=="a" then
        elseif subKey=="f" then
            local isFind=false
            for k,v in pairs(vo.fragments) do
                if k==key then
                    vo.fragments[k]=vo.fragments[k]+num
                    isFind=true
                end
            end
            if isFind==false then
                vo.fragments[key]=num
            end
        elseif subKey=="p" then
            local isFind=false
            for k,v in pairs(vo.props) do
                if k==key then
                    vo.props[k]=vo.props[k]+num
                    isFind=true
                end
            end
            if isFind==false then
                vo.props[key]=num
            end
        end
    end
end

-- 获取Ai相关物品数量
function aiTroopsVoApi:getAiNum(key)
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    local subKey=string.sub(key,1,1)
    if subKey=="f" then
        for k,v in pairs(vo.fragments) do
            if k==key then
                return v
            end
        end
    elseif key=="exp" then
        return vo.exp
    elseif subKey=="a" then
        if self:getAiVoByAid(key) then
            return 1
        end
    else
        for k,v in pairs(vo.props) do
            if k==key then
                return v
            end
        end
    end
    return 0
end

-- 是否能升级，强化，突破
function aiTroopsVoApi:canTips(aiVo)
    -- can level
    local needItem=FormatItem(aiTroopsCfg.lvUpProp[1].r)[1]
    local hasNum=aiTroopsVoApi:getAiNum(needItem.key)
    local levelCostCfg=aiTroopsCfg.lelvelExp[1]
    local costOne=levelCostCfg[aiVo.lv] or 0

    local canLv=hasNum>=costOne
    
    -- can qiang hua
    local needTb=FormatItem(aiVo.strenList.strenNeed[aiVo.qhLv+1])
    local canQH=true
    for k,v in pairs(needTb) do
        local hasNum=aiTroopsVoApi:getAiNum(v.key)
        if hasNum<v.num then
            canQH=false
        end
    end

    -- can tu po
    local needTb=FormatItem(aiVo.aiCfg.tupoNeed)
    local canTP=true
    for k,v in pairs(needTb) do
        local hasNum=aiTroopsVoApi:getAiNum(v.key)
        if hasNum<v.num then
            canTP=false
        end
    end

    local isCan=canLv or canQH or canTP

    return isCan
end

function aiTroopsVoApi:checkIfCanGuid()
    require "luascript/script/game/newguid/aiTroopsGuideMgr"
    if self.guideFlag == 0 and AITroopsFleetVoApi:isOpen()==1 and aiTroopsGuideMgr.isGuiding == nil then
        return true
    end
    return false
end

function aiTroopsVoApi:getGuideFlag()
    local dataKey="aiTroopsGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if(localData~=nil and localData~="")then
        self.guideFlag=tonumber(localData)
    else
        self.guideFlag=0
    end
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    if vo.fp~=0 then
        self.guideFlag=1
    end
    return self.guideFlag
end

--执行完新手引导后设置标志
function aiTroopsVoApi:setGuideFlag()
    self.guideFlag=1
    local dataKey="aiTroopsGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    print("aitroops_guide.......set..", dataKey, self.guideFlag)
    CCUserDefault:sharedUserDefault():setStringForKey(dataKey,self.guideFlag)
    CCUserDefault:sharedUserDefault():flush()
end

function aiTroopsVoApi:clear()
    self.guideFlag=0
end

function aiTroopsVoApi:refreshData(callback)
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            AITroopsFleetVoApi:updateVo(sData.data)
            if callback then
                callback()
            end
        end
    end
    socketHelper:aitroop_init(realSwitchSubTab)
end

function aiTroopsVoApi:getProduceLeftNum()
    local bRet1, bRet2 = 0, 0
    local vo = AITroopsFleetVoApi:getAiTroopsVo()
    if vo and vo.speed and vo.speed.p then
        bRet1 = vo.speed.p
    end
    if aiTroopsCfg and aiTroopsCfg.dayProNum then
        bRet2 = aiTroopsCfg.dayProNum
    end
    return bRet1, bRet2
end

