-- 军装制作技术 研究的界面
armyUniformTechStudyDialog = commonDialog:new()

function armyUniformTechStudyDialog:new(callFunc, posIndex)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    nc.callFunc = callFunc
    nc.posIndex = posIndex
    nc.refreshFlag = 0
    nc.leftTime = 0 -- 剩余的研究时间

    return nc
end

function armyUniformTechStudyDialog:dispose()
	eventDispatcher:removeEventListener("uniformTech.data.refresh",self.refreshListener)

    G_rj("public/armyUniform/armyUniformTech_bkg2.jpg")
    G_rj("public/armyUniform/armyUniformTech_bkg3.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function armyUniformTechStudyDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/armyUniform/armyUniformTech_bkg2.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    local iconStr, nameStr, picStr = armyUniformTechVoApi:getTypePicAndName(self.posIndex)
    -- 位置名字
    local posNameLb = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH - 80 - 30), nameStr, G_getLS(36, 30), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-37, G_SH-117), 4, "auProduct_info", {touchNum=5, childNum=3, anchorCcp=ccp(0.5, 0.5), paramTb={{getlocal("alienArms_shipColor"..armyUniformTechVoApi:getConfig("qualityNeed"))}}})

    -- 上边的各个节点的基础信息
    self:refreshTopContent()

    -- 属性信息以及解锁到下一节点需要消耗的资源和时间
    self:refreshAttContent()

    -- 进度条
    self:refreshStudyBar()

    local function onRefresh(event,data)
		self:updateUI()
	end
	self.refreshListener=onRefresh
	eventDispatcher:addEventListener("uniformTech.data.refresh",self.refreshListener)

end

function armyUniformTechStudyDialog:updateUI()
    self:refreshTopContent()
    self:refreshAttContent()
    self:refreshStudyBar()
    if self.callFunc then
        self.callFunc()
    end
end

function armyUniformTechStudyDialog:refreshTopContent()
    if self.topBg and tolua.cast(self.topBg, "LuaCCScale9Sprite") then
        self.topBg:removeFromParentAndCleanup(true)
        self.topBg = nil
    end

    local topBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})
    self.topBg = topBg

    local bgH = G_getH(topBg)
    -- 军装图片
    local curNodeIdx = armyUniformTechVoApi:getCurNodeIdx()
    local posIndex = tonumber(string.sub(curNodeIdx, 2, 2))
    local circlePic = "aumTech_circle2.png"
    local techPic = "aumTech_posPicL_"..self.posIndex..".png"
    if self.posIndex >= posIndex then -- 没解锁完的
        circlePic = "aumTech_circle1.png"
        techPic = "aumTech_posPicD_"..self.posIndex..".png"
    end
    local circleSp = G_addSp(topBg, ccp(G_SW/2-12, bgH-300), circlePic, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local uniformSp = G_addSp(circleSp, getCenterPoint(circleSp), techPic, {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 进度条
    local barW = 329
    AddProgramTimer(circleSp,ccp(G_getW(circleSp)/2, G_getH(circleSp)/2),11,12,nil,"aumTech_lineDark.png","aumTech_lineLight.png",13,1,1,nil,nil,3)
    local proBar = tolua.cast(circleSp:getChildByTag(11),"CCProgressTimer")
    local barBg = tolua.cast(circleSp:getChildByTag(13),"CCSprite")
    local barH = G_getH(barBg)

    local perTb = {
        0,
        56/barW,
        162/barW,
        208/barW,
        294/barW,
        barW/barW
    }
    local posCfg = {
        ccp(0, barH-17),
        ccp(56, barH-77),
        ccp(162, barH-109),
        ccp(208, barH-23),
        ccp(294, barH-109),
        ccp(barW-5, barH-5),
    }

    local nodeNum = armyUniformTechVoApi:getTechNumCfg()
    local showPerIndex = 1
    for j = 1, nodeNum, 1 do
        local attType = armyUniformTechVoApi:getEffAttType(self.posIndex, j)
        local nodeIcon = "aumTech_attIcon1_"..attType..".png"
        local firstPid = "t"..(self.posIndex*1000 + j*100 + 1)
        local statue = armyUniformTechVoApi:getStudyFlag(firstPid)
        if statue == -3 then -- 没解锁
        else
            nodeIcon = "aumTech_attIcon_"..attType..".png"
            showPerIndex = j
        end

        local function showNodeInfo(a, b, tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            ----------- test -----------
            -- if tag == 1 then
            --     self:showStudyEff()
            --     do return end
            -- end
            ----------- test -----------

            local pid = "t"..(self.posIndex*1000 + j*100 + 1)
            local studyFlag = armyUniformTechVoApi:getStudyFlag(pid)
            if studyFlag == -3 then -- 没解锁的
                G_showTipsDialog(getlocal("auProduct_tipsNodeLock"))
            else
                armyUniformTechVoApi:showNodeLvSD(self.posIndex, j, self.layerNum+1)
            end
        end
        -- 属性图标
        local nodeIcon = G_addSp(proBar, posCfg[j], nodeIcon, {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=showNodeInfo, tag=j})
        -- 等级信息
        local maxLv = armyUniformTechVoApi:getMaxPNum()
        local showLv = armyUniformTechVoApi:getNodeLv(self.posIndex, j)
        if showLv then
            local lvLb = G_addLb(nodeIcon, ccp(G_getW(nodeIcon)/2, 0), getlocal("ac_redbagback_lb3", {showLv, maxLv}), G_getLS(18, 16), {anchorCcp=ccp(0.5, 1), childNum=3})
            G_addScale9Sp(nodeIcon, ccp(G_getW(nodeIcon)/2, lvLb:getPositionY()-G_getH(lvLb)/2), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(50, G_getH(lvLb)), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=180})
        end
        if showLv >= maxLv then -- 达到最大等级了
            G_addOneEff(nodeIcon, getCenterPoint(nodeIcon), 19, "aumTech_eff_lightRepeat",{startIdx=10,scale = 1,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
        -- 节点名字
        -- local nodeName = armyUniformTechVoApi:getNodeName(self.posIndex, i) -- 节点名字
        -- local nodeNameLb = G_addWrapLb(topBg, ccp(posCfg[i].x, posCfg[i].y-40), nodeName, G_getLS(20,18), 100, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=1})
    end

    -- 研究中的一个状态
    local nowP = armyUniformTechVoApi:getNowPoint()
    if nowP and nowP.s == 0 and base.serverTime >= nowP.st and base.serverTime < nowP.et then
        local studyingPid = nowP.pid
        local comparePos = tonumber(string.sub(studyingPid, 2, 2))
        local compareNode = tonumber(string.sub(studyingPid, 3, 3))
        if comparePos == self.posIndex then -- 该位置正在升级
            G_addOneEff(circleSp, getCenterPoint(circleSp), 9, "aumTech_eff_finishRepeat",{startIdx=0,scale=1,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,childNum=2})
        end
    end

    proBar:setPercentage(perTb[showPerIndex]*100)

    -- 整个位置已经研究完成的一个效果
    local curFirstActiveNode = armyUniformTechVoApi:getActiveMaxNode()
    local curPosFirstIndex, curPosMaxIndex = armyUniformTechVoApi:getSpecialNodeID(self.posIndex)
    if curFirstActiveNode and tonumber(string.sub(curFirstActiveNode, 2)) >= curPosMaxIndex then
        G_addOneEff(circleSp, getCenterPoint(circleSp), 9, "aumTech_eff_finishRepeat",{startIdx=0,scale=1,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,childNum=2})
    end
end

-- 研究时间进度条
function armyUniformTechStudyDialog:refreshStudyBar()
    local barX = 9999
    local barY = G_is5x(240, 90)
    if self.barNode and tolua.cast(self.barNode, "CCNode") then
    else
        self.barNode = CCNode:create()
        self.barNode:setAnchorPoint(ccp(0.5, 0.5))
        self.barNode:setPosition(ccp(barX, barY))
        self.bgLayer:addChild(self.barNode, 3)

        local barW = 548
        self.barNode:setContentSize(CCSizeMake(barW,1))

        -- 进度条
        AddProgramTimer(self.barNode,ccp(barW/2, 0),11,12,nil,"newUI_proBkg4.png", "newUI_pro4.png",13,2,1,nil,nil,5)
        
        -- 描述
        local lY = 23
        local desc1 = G_addLb(self.barNode, ccp(0, lY), getlocal("activity_shareHappiness_sub2_time"), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=3, tag=100})

        -- 剩余时间
        local timeLb = G_addLb(self.barNode, ccp(desc1:getPositionX()+G_getW(desc1)+10, lY), "", G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=3, tag=101, fColor=G_ColorGreenNew})
    end

    local timeBar = tolua.cast(self.barNode:getChildByTag(11),"CCProgressTimer")
    local barLb1 = tolua.cast(self.barNode:getChildByTag(100),"CCLabelTTF")
    local barLb2 = tolua.cast(self.barNode:getChildByTag(101),"CCLabelTTF")

    local nowPoint = armyUniformTechVoApi:getNowPoint() -- 当前的节点
    if nowPoint and nowPoint.pid and nowPoint.s == 0 then -- 正在研究中呢
        local studyingPid = nowPoint.pid
        local pos = tonumber(string.sub(studyingPid, 2, 2))
        local pC = armyUniformTechVoApi:getPointCfg(studyingPid)
        local needTime = pC.time -- 需要的总研究时间
        local leftTime = nowPoint.et - base.serverTime -- 剩余研究的时间

        if  self.posIndex == pos and base.serverTime >= nowPoint.st  and base.serverTime <= nowPoint.et then
            self.barNode:setPositionX(G_SW/2)

            if timeBar then
                timeBar:setPercentage((needTime-leftTime)/needTime*100)
            end
            if barLb2 then
                local timeStr = GetTimeStrForFleetSlot(leftTime)
                barLb2:setString(timeStr)
            end
        end

        if leftTime <= 0 then
            -- self:refreshData()
            -- self.barNode:setPositionX(barX)
        end

        self.leftTime = leftTime -- 剩余研究的时间
    else
        self.barNode:setPositionX(barX)
    end
end

-- 刷新数据
function armyUniformTechStudyDialog:refreshData()
    if self.refreshFlag == 1 then -- 刷新过了
        do return end
    end
    local function refreshCall()
        base:setWait()
        self:updateUI()
        base:cancleWait()
    end
    armyUniformTechVoApi:requestInit(refreshCall)
    self.refreshFlag = 1
end

function armyUniformTechStudyDialog:refreshAttContent()
    if self.botBg and tolua.cast(self.botBg, "LuaCCSprite") then
        self.botBg:removeFromParentAndCleanup(true)
        self.botBg = nil
    end

    local bgY = G_is5x(150, 0)
    local botBg = G_addSp_noPlist(self.bgLayer, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_SW/2, bgY), {anchorCcp=ccp(0.5, 0), childNum=2})
    local bgH = G_getH(botBg)
    self.botBg = botBg
    local lbX = 265
    local vLbX = 365
    
    -- 已经研究完成的节点中的最后一个
    local curFirstActiveNode = armyUniformTechVoApi:getActiveMaxNode()
    -- 每个位置的节点数
    local nodeNum = armyUniformTechVoApi:getTechNumCfg()
    -- 当前位置第一个节点和最后一个节点对应的索引
    local curPosFirstIndex, curPosMaxIndex = armyUniformTechVoApi:getSpecialNodeID(self.posIndex)
    -- 当前第一个可以研究的节点
    local firstCanStudyIdx, reachMax = armyUniformTechVoApi:getCurNodeIdx()

    local key
    if curFirstActiveNode then
        key = tonumber(string.sub(curFirstActiveNode, 2))
    end

    ---------- 一些描述文本 begin ----------
    -- 技术总进度
    local unlockNum, pointTotal = armyUniformTechVoApi:getUnlockNumByPos(self.posIndex)
    local schNumDesc = getlocal("auProduct_lb_studySch")
    local schLb = G_addWrapLb(botBg, ccp(lbX, bgH-63), schNumDesc, G_getLS(20, 18), 260, {anchorCcp=ccp(1, 0.5),lbType="right", childNum=2})
    local vLb1 = G_addLb(botBg, ccp(vLbX, schLb:getPositionY()), getlocal("ac_redbagback_lb3", {math.min(unlockNum, pointTotal), pointTotal}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=G_ColorGreenNew})

    -- 研究节点
    local desc1 = getlocal("auProduct_lb_studyDesc")
    local lbY1 = schLb:getPositionY()-35
    local descLb1 = G_addWrapLb(botBg, ccp(lbX, lbY1), desc1, G_getLS(20, 18), 260, {anchorCcp=ccp(1, 0.5),lbType="right", childNum=2})
    local descBg1 = G_addSp(botBg, ccp(G_getW(botBg)/2, lbY1), "aumTech_attBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 属性变化展示
    local lbY2 = descLb1:getPositionY()-35
    ---------- 一些描述文本 end ------------

    local showIdx = 1 -- 标题展示的是哪个节点
    local curNode = 1 -- 当前节点等级
    local curLvCfg
    local nextNode
    local nextLvCfg
    local attValue = 0 -- 当前属性
    local nextAttValue
    local curLv
    local nextLv
    local maxLv = armyUniformTechVoApi:getMaxPNum()

    -- 属性值类型
    local valueType = 1 -- 1 原始值 2 百分比类型

    if key and key >= curPosMaxIndex then -- 整个位置都已经解锁过的
        curNode = nodeNum

        -- 属性加成值
        local nodeKey = "t"..curPosMaxIndex
        local pCfg = armyUniformTechVoApi:getPointCfg(nodeKey)
        attValue = pCfg.value

        showIdx = nodeNum

        curLv = maxLv
        curLvCfg = armyUniformTechVoApi:getPointCfg("t"..curPosMaxIndex)
    elseif key == nil or (key and curPosFirstIndex > key) then -- 一个技能点都没研究过的
        curNode = 1
        nextNode = 1

        curLv = 0
        nextLv = 1

        -- 属性加成值
        local nodeKey = "t"..curPosFirstIndex
        local pCfg = armyUniformTechVoApi:getPointCfg(nodeKey)
        nextAttValue = pCfg.value

        nextLvCfg = pCfg

        showIdx = 1
    else
        -- 属性加成值
        local nodeKey1 = "t"..key -- 当前的
        local pCfg = armyUniformTechVoApi:getPointCfg(nodeKey1)
        attValue = pCfg.value

        local nodeKey2 = pCfg.next-- 下一级的
        local pCfg_next = armyUniformTechVoApi:getPointCfg(nodeKey2)
        nextAttValue = pCfg_next.value

        -- 节点变化
        curNode = tonumber(string.sub(nodeKey1, 3, 3))
        nextNode = tonumber(string.sub(nodeKey2, 3, 3))

        curLv = key%100
        if curLv == maxLv then
            curLv = 0
        end
        local nextKeyIndex = tonumber(string.sub(nodeKey2, 2))
        nextLv = nextKeyIndex%100

        nextLvCfg = pCfg_next

        showIdx = tonumber(string.sub(nodeKey1, 3, 3))
        if nextNode > curNode then -- 节点发生变化
            if pCfg_next and pCfg_next.attrType then
                attValue = pCfg.attr[pCfg_next.attrType]
            else
                attValue = 0
            end
            showIdx = tonumber(string.sub(nodeKey2, 3, 3))
        end
    end

    -- 标题
    local titleStr = armyUniformTechVoApi:getNodeName(self.posIndex, showIdx)
    if nextNode == nil then
        titleStr = getlocal("auProduct_lb_studyFinish")
    end

    G_addWrapLb(botBg, ccp(G_getW(botBg)/2, G_getH(botBg)-23), titleStr, G_getLS(20, 16), G_getW(botBg)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center"})

    local attValueStr_cur -- 属性值字符串
    local attValueStr_next
    local attType = armyUniformTechVoApi:getEffAttType(self.posIndex, showIdx)
    local attNameL = G_addWrapLb(botBg, ccp(lbX, lbY2), getlocal("property_"..attType).."：", G_getLS(20, 18), 260, {anchorCcp=ccp(1, 0.5),lbType="right", childNum=2})

    if attType == "arp" or attType == "armor" then
        valueType = 1
    else
        valueType = 2 
    end
    if valueType == 1 then
        attValueStr_cur = getlocal("sample_build_des_07_d98", {attValue})
        if nextAttValue then
            attValueStr_next = getlocal("sample_build_des_07_d98", {nextAttValue})
        end
    elseif valueType == 2 then
        attValueStr_cur = getlocal("armorMatrix_suit_add_attr", {attValue*100})
        if nextAttValue then
            attValueStr_next = getlocal("armorMatrix_suit_add_attr", {nextAttValue*100})
        end
    end

    if nextNode then -- 可以继续研究的
        -- 等级
        G_addSp(botBg, ccp(vLbX, lbY1), "aumTech_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        local curNodeLb = G_addLb(botBg, ccp(vLbX - 55, lbY1), curLv, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
        local nextNodeLb = G_addLb(botBg, ccp(vLbX + 55, lbY1),  nextLv, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})

        -- 属性值
        G_addSp(botBg, ccp(vLbX, lbY2), "aumTech_arrow.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        local curAttLb = G_addLb(botBg, ccp(vLbX - 55, lbY2), attValueStr_cur, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})  
        local nextAttLb = G_addLb(botBg, ccp(vLbX + 55, lbY2),  attValueStr_next, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})

        -- 研究消耗
        local lbY3 = lbY2 - 35
        G_addWrapLb(botBg, ccp(lbX, lbY3), getlocal("auProduct_lb_studyCost"), G_getLS(20, 18), 260, {anchorCcp=ccp(1, 0.5),lbType="right",childNum=2})
        G_addSp(botBg, ccp(G_getW(botBg)/2, lbY3), "aumTech_attBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        local costNode=CCNode:create()
        costNode:setAnchorPoint(ccp(0.5, 0.5))
        costNode:setPosition(ccp(vLbX, lbY3))
        botBg:addChild(costNode, 3)

        local propInfo = FormatItem(nextLvCfg.cost, nil, true)
        local nodeW = 0
        local iconSize = 35
        local propEnough = true -- 道具是否足够
        for k, v in pairs(propInfo) do
            local ownNum = armyUniformTechVoApi:getItemNum(v.key) -- 拥有的道具数量
    
            local icon,scale=G_getItemIcon(v, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            if icon then
                -- 图标
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(nodeW, 0))
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                costNode:addChild(icon,1)
                icon:setScale(scale)
                nodeW = nodeW + iconSize + 5

                -- 数量
                local numLb = G_addLb(costNode, ccp(nodeW, icon:getPositionY()), getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), v.num}), 20, {anchorCcp=ccp(0, 0.5), childNum=1})
                if ownNum < v.num then
                    propEnough = false
                    numLb:setColor(G_ColorRed)
                end
                nodeW = nodeW + G_getW(numLb) + 5
            end
        end

        -- 获取途径
        local getWayArr = armyUniformTechVoApi:getConfig("from")
        local wayNum = SizeOfTable(getWayArr)
        if wayNum > 1 or (wayNum == 1 and getWayArr[1] ~= "active") then
            local function getHandler(object, name, tag)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
        
                -- 道具获取途径的弹板
                armyUniformTechVoApi:showPropGetSD(self.layerNum+1, propInfo)
            end
            
            local getSp = G_addSp(costNode, ccp(nodeW, 0), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5), layerNum=self.layerNum, callFun=getHandler, touchNum=4})
            nodeW = nodeW + G_getW(getSp) + 25
        end

        costNode:setContentSize(CCSizeMake(nodeW,1))

        -- 按钮部分
        local btnY = 40
        local btnLbY = 65
        -- 需要花费的研究时间
        local needTime = nextLvCfg.time
        local gemCost = TimeToGems(needTime)

        local function btnHandler(tag,obj)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function reqCallFunc(sData)
                base:setWait()

                if tag == 1 then
                    self:updateUI()
                    self.refreshFlag = 0
                else
                    local pointInfo = sData.data.uniformtech.point
                    self:showStudyEff(tag, key, pointInfo, curNode, nextNode)
                end
                base:cancleWait()
            end

            if tag == 1 then -- 取消研究
                armyUniformTechVoApi:cancel(reqCallFunc)
                do return end
            end

            if (tag == 3 or tag == 4) and propEnough == false then
                G_showTipsDialog(getlocal("noenough_prop1"))
                do return end
            end

            if tag == 2 then -- 加速
                self:speedUp(self.posIndex, showIdx, needTime)
            elseif tag == 3 then -- 钻石立即研究
                local function studyFunc()
                    armyUniformTechVoApi:upgradeImme(reqCallFunc, gemCost)
                end
                G_checkGem(gemCost,getlocal("championshipWar_second_tip_des",{gemCost}),self.layerNum,studyFunc)
            elseif tag == 4 then -- 正常研究
                armyUniformTechVoApi:upgrade(reqCallFunc)
            end
        end
        -- 0 可以研究 -1 研究中 -2 研究完成了 -3 前置条件没完成
        local studyFlag = armyUniformTechVoApi:getStudyFlag(nextLvCfg.pointID)
        if studyFlag == -1 then -- 研究中的
            -- 取消按钮
            -- local btnCancel = G_addBtn(botBg, self.layerNum, ccp(G_SW/2-132, btnY), getlocal("cancel"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), tag=1})

            -- 加速按钮
            local btnSpeedUp = G_addBtn(botBg, self.layerNum, ccp(G_SW/2, btnY), getlocal("accelerateBuild"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), tag=2})

        elseif studyFlag == -2 then -- 研究完成的

        else
            -- 立即研究
            local btnStudyImme = G_addBtn(botBg, self.layerNum, ccp(G_SW/2-132, btnY), getlocal("newUI_speed_lb14"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), tag=3})
            local gemIcon = G_addSp(btnStudyImme,ccp(G_getW(btnStudyImme)/2-5, btnLbY),"IconGold.png",{anchorCcp=ccp(1, 0.5)})
            local gemLb = G_addLb(btnStudyImme, ccp(G_getW(btnStudyImme)/2, btnLbY), gemCost, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2})

            -- 花时间研究
            local btnStudy = G_addBtn(botBg, self.layerNum, ccp(G_SW/2+132, btnY), getlocal("startResearch"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), tag=4})
            local timeStr = GetTimeStrForFleetSlot(needTime)
            G_addLb(btnStudy, ccp(G_getW(btnStudy)/2, btnLbY), timeStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})

            if studyFlag == -3 then
                btnStudyImme:setEnabled(false)
                btnStudy:setEnabled(false)
            end
        end        
    else -- 已经达到最大等级的
        -- 等级
        -- G_addLb(botBg, ccp(vLbX, lbY1), curLv, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})

        -- 属性值
        if curLvCfg then -- 展示全部的属性
            descLb1:setVisible(false)
            descBg1:setVisible(false)
            attNameL:setVisible(false)
            local attInfo = armyUniformTechVoApi:formatCurAtt(curLvCfg.attr)

            local cellH = 35
            local eachLineAttNum = 2
            local hangNum = math.ceil(SizeOfTable(attInfo)/eachLineAttNum)
            local attBeginY = lbY1 + 35/2
            for index = 1, hangNum, 1 do
                local cellBg = G_addSp(botBg, ccp(G_getW(botBg)/2, attBeginY), "aumTech_attBg.png", {anchorCcp=ccp(0.5, 1), childNum=2, opacity=255})
                if index%2 == 0 then
                    cellBg:setOpacity(0)
                end
                
                local nLbX = {90, 385}
                local vLbX = {200, 495}
    
                for i = 1, eachLineAttNum, 1 do
                    local attIndex = (index-1)*eachLineAttNum+i
                    if attInfo[attIndex] then
                        local attData = attInfo[attIndex]                   
                        local nLb = G_addLb(cellBg, ccp(nLbX[i], G_getH(cellBg)/2), attData.nStr.." :", G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                        local vLb = G_addLb(cellBg, ccp(vLbX[i], G_getH(cellBg)/2), attData.vStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
                    end
                end
    
                attBeginY = attBeginY - cellH
            end
        end
    end
end

-- 节点变化的一个特效  key -- 操作之前最后一个已经激活的节点  newPointInfo -- 新的节点研究信息
function armyUniformTechStudyDialog:showStudyEff(tag, key, newPointInfo, curNode, nextNode)
    local function realRefresh()
        self:updateUI()
        self.refreshFlag = 0
    end

    local lineEffCfg = {
        {pos=ccp(175, G_SH-374.5), rot=-134, scaleX=0.55},
        {pos=ccp(252.5, G_SH-416.5), rot=-163, scaleX=0.95},
        {pos=ccp(328, G_SH-387), rot=-241, scaleX=0.75},
        {pos=ccp(392, G_SH-389.5), rot=-135, scaleX=1.05},
        {pos=ccp(454, G_SH-379), rot=-252, scaleX=0.9},
    }
    local nodePosCfg = {
        ccp(146, G_SH-346),
        ccp(201.5, G_SH-400.5),
        ccp(307, G_SH-430),
        ccp(350, G_SH-345.5),
        ccp(437.5, G_SH-429),
        ccp(469, G_SH-328),
    }

    -- 节点变化了没
    local nodeIsChange = false
    local lineIndex
    if curNode and nextNode and nextNode > curNode and nextNode >= 2 then
        nodeIsChange = true
        lineIndex = nextNode - 1
    end
    -- 整个位置完成了没
    local allFinish = false
    local curPosFirstIndex, curPosMaxIndex = armyUniformTechVoApi:getSpecialNodeID(self.posIndex)
    if newPointInfo and newPointInfo.pid and "t"..curPosMaxIndex == newPointInfo.pid and newPointInfo.s == 1 then
        allFinish = true
    end

    ------------- test ------------
    -- nodeIsChange = true
    -- lineIndex = 2
    -- nextNode = lineIndex+1
    ------------- test ------------

    if nodeIsChange == false and allFinish == false then
        realRefresh()
        do return end
    end
    if nodeIsChange == true then
        -- 线条展示
        local lineSp = G_addOneEff(self.bgLayer, lineEffCfg[lineIndex].pos, 19, "aumTech_eff_line",{startIdx=10,scale = 1,delay=0.1, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2})
        lineSp:setRotation(lineEffCfg[lineIndex].rot)
        lineSp:setScaleX(lineEffCfg[lineIndex].scaleX)
        -- 节点点亮的效果
        local function showLightNode()
            G_addOneEff(self.bgLayer, nodePosCfg[nextNode], 16, "aumTech_eff_light",{startIdx=10,scale = 1,delay=0.1, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2})
            G_addOneEff(self.bgLayer, nodePosCfg[nextNode], 19, "aumTech_eff_lightRepeat",{startIdx=10,scale = 1,delay=0.1, isOne=true, callBack=realRefresh, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2})
        end
        self.bgLayer:runAction(G_getActionSequence({CCDelayTime:create(0.5), CCCallFunc:create(showLightNode)}))
    end


    if allFinish == true then
        local bigCircleY = G_SH-80-295
        G_addOneEff(self.bgLayer, ccp(G_SW/2, bigCircleY), 9, "aumTech_eff_finish",{startIdx=0,scale = 1,delay=0.1, isOne=true, callBack=realRefresh,blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2, scale=2})
    end

end

-- 使用道具加速研究的逻辑
function armyUniformTechStudyDialog:speedUp(posIdx, showNodeIdx, totalTime)
    if self.leftTime > 0 then
        local speedCost=TimeToGems(self.leftTime)

        local function speedUpCallBck()
            base:setWait()
            local realCost=TimeToGems(self.leftTime)
            playerVoApi:setGems(playerVoApi:getGems()-realCost)
            self:updateUI()
            self.refreshFlag = 0

            if self.speedUpSmallDialog ~= nil then
                self.speedUpSmallDialog:close()
                self.speedUpSmallDialog = nil
            end
            
            base:cancleWait()
        end
        
        local function onSureLogic()
            armyUniformTechVoApi:speedup(1, speedUpCallBck)
        end

        local function superUpgradeHandler()
            local _priceNew=TimeToGems(self.leftTime)
            if _priceNew>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,_priceNew-playerVoApi:getGems(),self.layerNum+2,_priceNew)
            else
                if _priceNew > 0 then
                    local contenStr=getlocal("championshipWar_second_tip_des",{_priceNew})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onSureLogic,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+2)
                else
                    onSureLogic()
                end
            end
        end

        --使用加速道具
        if base.speedUpPropSwitch == 1 and newGuidMgr:isNewGuiding() == false then
            if self.speedUpSmallDialog ~= nil then
                self.speedUpSmallDialog:close()
                self.speedUpSmallDialog = nil
            end
            require "luascript/script/componet/speedUpPropSmallDialog"
            local needParam = {posIdx, showNodeIdx, totalTime}
            self.speedUpSmallDialog = speedUpPropSmallDialog:new(10, needParam, superUpgradeHandler)
            self.speedUpSmallDialog:init(self.layerNum + 1)
        else
            local tipStr = getlocal("championshipWar_second_tip_des", {speedCost})
            G_checkGem(speedCost,tipStr,self.layerNum+1,onSureLogic)
        end
    end
end

function armyUniformTechStudyDialog:tick()
    self:refreshStudyBar()
end
