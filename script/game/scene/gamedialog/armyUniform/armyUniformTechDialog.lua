-- 军装制作技术 主界面
armyUniformTechDialog = commonDialog:new()

function armyUniformTechDialog:new(callFunc)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    nc.callFunc = callFunc
    self.refreshFlag = false -- 刷新研究状态的标识
    G_ap("public/armyUniform/armyUniformTechImages")
    G_ap("public/armyUniform/armyUniformTechEff")

    return nc
end

function armyUniformTechDialog:dispose()
    G_rp("public/armyUniform/armyUniformTechImages")
    G_rp("public/armyUniform/armyUniformTechEff")
    G_rj("public/armyUniform/armyUniformTech_bkg1.jpg")
    G_rj("public/armyUniform/armyUniformTech_bkg3.png")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

function armyUniformTechDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/armyUniform/armyUniformTech_bkg1.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-37, G_SH-117), 4, "auProduct_info", {touchNum=5, childNum=3, anchorCcp=ccp(0.5, 0.5), paramTb={{getlocal("alienArms_shipColor"..armyUniformTechVoApi:getConfig("qualityNeed"))}}})

    -- 各个位置的信息展示
    self:refreshPosContent()
    -- 属性信息展示
    self:refreshAttContent()
end

function armyUniformTechDialog:refreshData()
    local function refreshFunc()
        eventDispatcher:dispatchEvent("uniformTech.data.refresh")
        
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:updateUI()
        end
	end
	armyUniformTechVoApi:requestInit(refreshFunc)
end

function armyUniformTechDialog:updateUI()
    self:refreshPosContent()
    self:refreshAttContent()
end

function armyUniformTechDialog:refreshPosContent()
    if self.topBg and tolua.cast(self.topBg, "LuaCCScale9Sprite") then
        self.topBg:removeFromParentAndCleanup(true)
        self.topBg = nil
    end

    local topBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})
    local bgH = G_getH(topBg)
    self.topBg = topBg

    -- 已经解锁的总点数
    local unlockNum, allNodeNum = armyUniformTechVoApi:getUnlockTotalNum()
    local topNumBg = G_addSp(topBg, ccp(G_getW(topBg)/2, bgH - 20), "aumTech_numBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
    G_addLb(topNumBg, getCenterPoint(topNumBg), getlocal("auProduct_lb_nodeCount", {unlockNum, allNodeNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
    
    local curNodeIdx = armyUniformTechVoApi:getCurNodeIdx() -- 当前可以研究的第一个节点
    local posIndex = tonumber(string.sub(curNodeIdx, 2, 2))

    local nowPoint = armyUniformTechVoApi:getNowPoint() -- 当前的节点

    local cellBgH = 100
    local posCfg = {
        ccp(G_SW/2-145, bgH-125),
        ccp(G_SW/2+145, bgH-125),
        ccp(G_SW/2-235, bgH-295),
        ccp(G_SW/2, bgH-295),
        ccp(G_SW/2+235, bgH-295),
        ccp(G_SW/2-145, bgH-450),
        ccp(G_SW/2+145, bgH-450),
    }

    local typeNum = armyUniformTechVoApi:getConfig("typeNum")
    for i = 1, typeNum, 1 do
        -- 该位置的详细信息
        local function showDetail(a, b, tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local nodeIdx = armyUniformTechVoApi:getCurNodeIdx()
            local pIdx = tonumber(string.sub(nodeIdx, 2, 2))
            if tag > pIdx then -- 没解锁
                G_showTipsDialog(getlocal("auProduct_tipsPosLock", {tag-1}))
                do return end
            end

            local function refreshUI()
                self.refreshFlag = false
                self:updateUI()
            end
            -- 研究的面板
            armyUniformTechVoApi:showStudyDialog(self.layerNum+1, refreshUI, tag)
        end
        local bgStr = "aumTech_posBg.png"
        if i > posIndex then
            bgStr = "aumTech_posBgLock.png"
        end
        local cellBg = G_addSp(topBg, posCfg[i], bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=showDetail, tag=i})
        -- 图标
        local iconStr, nameStr = armyUniformTechVoApi:getTypePicAndName(i)
        if i > posIndex then
        else
            G_addSp(cellBg, getCenterPoint(cellBg), iconStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        end

        -- 解锁的技术点数量
        local unlockNum, pointTotal = armyUniformTechVoApi:getUnlockNumByPos(i)
        local numStr = getlocal("ac_redbagback_lb3", {unlockNum, pointTotal})
        local lbColor = G_ColorWhite
        if unlockNum >= pointTotal then
            numStr = getlocal("donatePointMax")
            lbColor = G_ColorGreenNew
        end
        G_addLb(cellBg, ccp(G_getW(cellBg)/2, 15), numStr, 18, {anchorCcp=ccp(0.5, 0), childNum=2, fColor=lbColor})

        -- 名字底图
        local nameBg = G_addSp(cellBg, ccp(-15, 18), "aumTech_nameBg.png", {anchorCcp=ccp(0, 1), childNum=1})

        -- 号位
        G_addLb(nameBg, ccp(17, G_getH(nameBg)/2), i, 18, {anchorCcp=ccp(0.5,0.5)})

        -- 武器位名字
        G_addWrapLb(nameBg, ccp(80, G_getH(nameBg)/2), nameStr, G_getLS(20,16), 90, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})

        -- 正在研究的状态
        if nowPoint and nowPoint.pid and nowPoint.s == 0 and nowPoint.st <= base.serverTime and nowPoint.et > base.serverTime then -- 正在研究中呢
            local studyingPid = nowPoint.pid
            local pos = tonumber(string.sub(studyingPid, 2, 2))
            if pos == i then
                G_addOneEff(cellBg, getCenterPoint(cellBg), 9, "aumTech_eff_studying",{startIdx=0,scale = 1,delay=0.1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
    end
end

function armyUniformTechDialog:refreshAttContent()
    if self.botBg and tolua.cast(self.botBg, "LuaCCSprite") then
        self.botBg:removeFromParentAndCleanup(true)
        self.botBg = nil
    end

    local bgY = G_is5x(200, 0)

    -- 属性背景
    local attBg = G_addSp_noPlist(self.bgLayer, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_SW/2, bgY), {anchorCcp=ccp(0.5, 0), childNum=1})
    local bgH = G_getH(attBg)
    local iconH = 100
    self.botBg = attBg

    -- 标题
    G_addLb(attBg, ccp(G_getW(attBg)/2, G_getH(attBg)-23), getlocal("auProduct_lb_attTitle"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})
    local titleH = 50
    -- 属性
    local eachLineH = 35
    local eachLineAttNum = 2
	local attInfo = armyUniformTechVoApi:formatCurAtt()
	local lineNum = SizeOfTable(attInfo)
    if lineNum <= 0 then
        G_addLb(attBg, ccp(G_getW(attBg)/2, (bgH - iconH - titleH - 5)/2+iconH), getlocal("tactical_pos_addAtt_no"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    else
        local cellH = 35
        local eachLineAttNum = 2
        local hangNum = math.ceil(lineNum/eachLineAttNum)
        local attBeginY = bgH-titleH-5
        for index = 1, hangNum, 1 do
            local cellBg = G_addSp(attBg, ccp(G_getW(attBg)/2, attBeginY), "aumTech_attBg.png", {anchorCcp=ccp(0.5, 1), childNum=2, opacity=255})
            if index%2 ~= 0 then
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

    -- 技能展示
    local skillData = armyUniformTechVoApi:getSkillData()
    local skillIdTb = armyUniformTechVoApi:getSkillIdTb()
    local sNum = #skillIdTb
    local iconW = 100
    local iconInterval = 35
    local iconY = 70
    local sx = (G_getW(attBg) - iconW*sNum - iconInterval*(sNum-1))/2
    local function showSkillInfo(a, b, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 技能信息弹板
        local sid = "b"..tag
        armyUniformTechVoApi:showSkillSD(self.layerNum+1, sid)
    end

    for k, v in pairs(skillIdTb) do
        local sInfo = skillData[v]

        local skillIndex = tonumber(string.sub(v, 2, 2))

        local iconBg = G_addSp(attBg, ccp(sx+(k-1)*(iconW+iconInterval), iconY), "aumTech_skillIconBg.png", {anchorCcp=ccp(0, 0.5), childNum=1, layerNum=self.layerNum, touchNum=2, callFun=showSkillInfo, tag=skillIndex})
        local bgScale = iconW/G_getW(iconBg)
        iconBg:setScale(bgScale)
        -- 技能图标
        local skillIcon = G_addSp(iconBg, getCenterPoint(iconBg), sInfo.icon, {anchorCcp=ccp(0.5, 0.5)})

        -- 解锁状态
        if sInfo.unlock == false then
            skillIcon:setColor(ccc3(128, 128, 128))
        end 
    end
end

function armyUniformTechDialog:tick()
    local nowPoint = armyUniformTechVoApi:getNowPoint() -- 当前的节点
    if nowPoint and nowPoint.pid and nowPoint.st and (nowPoint.st > base.serverTime or nowPoint.et < base.serverTime) and self.refreshFlag == false then -- 正在研究中呢
        self:refreshData()
        self.refreshFlag = true
    end
end
