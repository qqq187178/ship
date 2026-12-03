-- 五星同盟打怪地图
acWxtmTab1={}

function acWxtmTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.tv = nil   -- tableview
    nc.isMoved = false -- tableview是否在移动
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.parent = nil
    nc.battleDetailNode = nil
    nc.selectBase = 1
    nc.mainContentMapBg = nil
    nc.refreshFlag = false
    nc.refreshNum = 0
    nc.refreshIntrval = 60
    nc.skinIdTb = {14,26,24,20,25, 38}
    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function acWxtmTab1:init(layerNum,parent,size)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bgSize = CCSizeMake(size.width,size.height-80)
    --self.bgLayer:setContentSize(self.bgSize)

    self:initTableView()

    return self.bgLayer
end

function acWxtmTab1:initTableView()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width, self.bgLayer:getContentSize().height - 80),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acWxtmTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width,self.bgSize.height)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width
        local cellHeight = self.bgSize.height - 10
        self.cellWidth = cellWidth
        self.cellHeight = cellHeight


        local vo=acWxtmVoApi:getAcVo()
        local fontSize = G_getLS(20,18)
        self:refreshBattlePanel(cell)
        -- 地图背景
        local contentMapBg = G_addSp_noPlist(cell, "public/acAnniversary5/ac_wxtm_baseMap.jpg", ccp(cellWidth/2, 0), {anchorCcp=ccp(0.5,0), touchNum=3, layerNum=self.layerNum, childNum = 1})
        self.mainContentMapBg = contentMapBg
        local mapSzie = contentMapBg:getContentSize()
        -- 守卫证道具配置信息
        G_addSp(contentMapBg, ccp(mapSzie.width - 40, mapSzie.height - 180), "ac_wxtm_monery_bg.png", {anchorCcp=ccp(1, 0.5), childNum = 0})

        local prop = FormatItem(vo.acCfg.prop1)[1]

        -- 守卫证数量
        local itemNum = vo.p
        local itemNumLb = G_addLb(contentMapBg, ccp(mapSzie.width - 40, mapSzie.height - 180), "x"..itemNum, fontSize, {anchorCcp=ccp(1, 0.5)})

        -- 守卫证图标
        local iconSp,scale,iconBg = G_getItemIcon(prop,50,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(1, 0.5))
        iconSp:setPosition(ccp(mapSzie.width - 40 - itemNumLb:getContentSize().width - 5, itemNumLb:getPositionY()))
        iconSp:setTouchPriority(-(self.layerNum-1)*20-4)
        contentMapBg:addChild(iconSp)
        if iconBg then
            iconBg:setVisible(false)
        end
        -- 主体部分
        local posTb = {ccp(263, 806), ccp(538, 691), ccp(320, 598), ccp(90, 555), ccp(423, 382), ccp(137, 307)}

        local function battleDetailHandler(a,b,tag)
            self.selectBase = tag
            if self.tv then
                self.tv:reloadData()
            end
            if self.selectBase > acWxtmVoApi:getAcDays() then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wxtm_funcNotOpen"),30)
                do return end
            else
                self:showDetailPanel(tag)
            end
        end

        for i = 1, 6 do
            local skinCfg = baseSkinVoApi:getSkinCfgById(self.skinIdTb[i])
            local baseBloodValueCur = vo.binfo[i][2]
            local baseHp = vo.binfo[i][4]
            -- 基地图片
            local skinIcon = G_addSp(contentMapBg, posTb[i], skinCfg.icon, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, callFun=battleDetailHandler, childNum = 1, tag=i})
            if skinCfg.id then
                G_getMainBuildAddSkin(skinCfg.id,skinIcon)
            end
            -- 基地名字
            local offsety = 80 
            if i == 2  or  i == 3 or i == 4 then
                offsety = 100
            elseif i == 5 or i == 6 then
                offsety = 120
            end
            local baseNameBg = G_addScale9Sp(contentMapBg, ccp(posTb[i].x, posTb[i].y + offsety), "ac_wxtm_baseNameBg.png", CCRect(75, 15, 1, 1), CCSizeMake(180, 31), {anchorCcp=ccp(0.5,0.5), childNum = 2} )
            G_addWrapLb(baseNameBg, ccp(G_getW(baseNameBg)/2, G_getH(baseNameBg)/2), getlocal("ac_wxtm_baseName"..i), G_getLS(20,16), G_getW(baseNameBg) - 10, {anchorCcp=ccp(0.5,0.5), lbType="center"})

            local baseState = acWxtmVoApi:getBaseState(i)
            if baseState ~= 3 then
                local per = string.format("%.4f",baseBloodValueCur/baseHp) * 100
                local proSpStr = "ac_wxtm_redPro.png"
                if baseState == 1 then -- 防守成功
                    proSpStr = "ac_wxtm_greenPro.png"
                end

                -- 基地守卫状态的图标
                G_addSp(contentMapBg, ccp(posTb[i].x - 90, posTb[i].y - 40), "ac_wxtm_battleIcon"..baseState..".png", {anchorCcp=ccp(0, 0.5), childNum = 3})

                -- 进度条
                AddProgramTimer(contentMapBg,ccp(posTb[i].x, posTb[i].y - 40),111 + i,12,nil,"ac_wxtm_mapProBg.png",proSpStr,131,1,1,nil,nil,2)
                local timerSpriteLv = contentMapBg:getChildByTag(111 + i)
                timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
                timerSpriteLv:setPercentage(per)

            end
    
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acWxtmTab1:refreshBattlePanel(cell)
    local vo=acWxtmVoApi:getAcVo()

    local battlePanelNode = CCNode:create()
    battlePanelNode:setAnchorPoint(ccp(0.5,1))
    battlePanelNode:setPosition(100000, 0)

    -- 底下的一行提示
    local tipLb = G_addWrapLb(battlePanelNode, ccp(self.cellWidth/2, 0), getlocal("ac_wxtm_lb1"), G_getLS(20,16), self.cellWidth - 20, {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", fColor=ccc3(187, 187, 187)})
    -- 底层的背景
    local detailPanelBg = G_addSp_noPlist(battlePanelNode, "public/acAnniversary5/ac_wxtm_battleDetailBg.jpg", ccp(self.cellWidth/2, tipLb:getPositionY() + G_getH(tipLb) + 5), {anchorCcp=ccp(0.5,0), touchNum=5, layerNum=self.layerNum, childNum = 1})
        
    -- 基地名字底
    local detailNameBg = G_addSp(battlePanelNode, ccp(self.cellWidth/2, detailPanelBg:getPositionY() + G_getH(detailPanelBg) - 215), "ac_wxtm_battleDetail_skinNameBg.png", {anchorCcp=ccp(0.5, 0), childNum = 1})
    -- 基地名字
    local baseState = acWxtmVoApi:getBaseState(self.selectBase) -- 基地状态
    local baseNameStr = getlocal("ac_wxtm_baseName"..self.selectBase)
    if baseState ~= 3 then
        baseNameStr = baseNameStr..getlocal("ac_wxtm_lb"..(28 + baseState))
    end
    G_addWrapLb(detailNameBg, ccp(G_getW(detailNameBg)/2, G_getH(detailNameBg)/2 + 3), baseNameStr, G_getLS(20,16), G_getW(detailNameBg) - 20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", fColor=ccc3(205, 253, 255)})
        
    -- 道具信息
    -- 道具图标背景
    G_addSp(detailPanelBg, ccp(self.cellWidth/2, G_getH(detailPanelBg) - 240), "ac_wxtm_monery_bg_long.png", {anchorCcp=ccp(0.5, 0.5), childNum = 0})
    local prop = FormatItem(vo.acCfg.prop1)[1]
    -- 守卫证数量
    local itemNum = vo.p
    local itemNumLb = G_addLb(detailPanelBg, ccp(self.cellWidth/2 + 30, G_getH(detailPanelBg) - 240), "x"..itemNum, G_getLS(20,18), {anchorCcp=ccp(1, 0.5)})
    -- 守卫证图标
    local iconSp,scale,iconBg = G_getItemIcon(prop,50,true,self.layerNum+1)
    iconSp:setAnchorPoint(ccp(1, 0.5))
    iconSp:setPosition(ccp(self.cellWidth/2 + 30 - itemNumLb:getContentSize().width - 5, itemNumLb:getPositionY()))
    iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
    detailPanelBg:addChild(iconSp)
    if iconBg then
        iconBg:setVisible(false)
    end

    -- 怪兽{1}后来袭
    local timeLb = G_addWrapLb(detailPanelBg, ccp(G_getW(detailPanelBg)/2, G_getW(detailPanelBg)  + 130), "", G_getLS(24,20), G_getW(detailPanelBg) - 20, {anchorCcp=ccp(0.5,1), childNum=4, lbType="center"})
    timeLb:setColor(ccc3(249, 78, 65))
    self.timeLb = timeLb

    -- 攻击怪兽的弹板
    local function showAttacKBoss()
        if acWxtmVoApi:getBaseState(self.selectBase) == 2 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wxtm_lb27"),30)
            do return end
        end
        local function refreshFun()
            self:updateUI()
            self.parent:refreshUI(true)
        end
        acWxtmBossAttackDialog:showDialog(self.layerNum + 1, self.selectBase, refreshFun)
    end
    -- 怪兽图片
    local bossSpBg = G_addScale9Sp(detailPanelBg, ccp(125, G_getH(detailPanelBg) - 360), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(150, 150), {anchorCcp=ccp(0.5, 1), childNum = 1, touchNum=6, callFun=showAttacKBoss, layerNum=self.layerNum} )
    bossSpBg:setOpacity(0)

    if self.selectBase == 1 or self.selectBase == 4 or self.selectBase == 6  then -- 章鱼
        require ("luascript/script/game/gamemodel/activity/acHglxVoApi")
        local bossSp = acHglxVoApi:getBossEff(bossSpBg, ccp(G_getW(bossSpBg)/2, G_getH(bossSpBg)/2))
        bossSp:setScale(0.5)
        bossSp:setRotationY(180)
    elseif self.selectBase == 2 then -- 海妖
        local bossSp = CCSprite:createWithSpriteFrameName("ac_hglx_small_boss1.png")
        bossSp:setAnchorPoint(ccp(0.5, 0.5))
        bossSp:setRotationY(180)
        bossSp:setScale(0.5)
        bossSp:setPosition(ccp(G_getW(bossSpBg)/2, G_getH(bossSpBg)/2))
        bossSpBg:addChild(bossSp, 2)
    elseif self.selectBase == 3 or self.selectBase == 5 then -- 哥斯拉
        local bossSp = CCSprite:createWithSpriteFrameName("ac_hglx_big_boss1.png")
        bossSp:setAnchorPoint(ccp(0.5, 0.5))
        bossSp:setRotationY(180)
        bossSp:setScale(0.5)
        bossSp:setPosition(ccp(G_getW(bossSpBg)/2, G_getH(bossSpBg)/2))
        bossSpBg:addChild(bossSp, 2)
   end
    -- 怪兽血量进度条
    local bossPer = string.format("%.4f",vo.binfo[self.selectBase][1]/vo.binfo[self.selectBase][3]) * 100
    AddProgramTimer(detailPanelBg,ccp(bossSpBg:getPositionX(), bossSpBg:getPositionY() + 10),121,12,nil,"ac_wxtm_monsterProBg.png","ac_wxtm_monsterPro.png",13,1,1,nil,nil,2)
    local timerSpriteLv = detailPanelBg:getChildByTag(121)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(bossPer)

    G_addSp(timerSpriteLv, ccp(5,timerSpriteLv:getContentSize().height), "ac_wxtm_map_numbg.png", {anchorCcp=ccp(0, 0), childNum = 0})
    local percentLb = GetTTFLabel(bossPer.."%",20)
    percentLb:setAnchorPoint(ccp(0, 0))
    percentLb:setPosition(ccp(5,timerSpriteLv:getContentSize().height))
    timerSpriteLv:addChild(percentLb)


    -- 维修基地的弹板
    local function showRepairBase()
        local function refreshFun()
            self:updateUI()
        end
        acWxtmBaseRepairDialog:showDialog(self.layerNum + 1, self.selectBase, refreshFun)
    end
    -- 基地图片
    local skinCfg = baseSkinVoApi:getSkinCfgById(self.skinIdTb[self.selectBase])
    local baseSp = G_addSp(detailPanelBg, ccp(G_getW(detailPanelBg)*0.65, G_getH(detailPanelBg)*0.35), skinCfg.pic, {anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, touchNum=6, callFun=showRepairBase})
    if skinCfg.id then
        G_getMainBuildAddSkin(skinCfg.id,baseSp)
    end
    -- 基地血量进度条
    local basePer = string.format("%.4f", vo.binfo[self.selectBase][2]/vo.binfo[self.selectBase][4]) * 100
    AddProgramTimer(detailPanelBg,ccp(baseSp:getPositionX(), baseSp:getPositionY() + 10),122,12,nil,"ac_wxtm_cityProBg.png","ac_wxtm_cityPro.png",14,1,1,nil,nil,2)
    local timerSpriteLv = detailPanelBg:getChildByTag(122)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(basePer)

    G_addSp(timerSpriteLv, ccp(5,timerSpriteLv:getContentSize().height), "ac_wxtm_map_numbg.png", {anchorCcp=ccp(0, 0), childNum = 0})
    local basePercentLb = GetTTFLabel(basePer.."%",20)
    basePercentLb:setAnchorPoint(ccp(0, 0))
    basePercentLb:setPosition(ccp(5,timerSpriteLv:getContentSize().height))
    timerSpriteLv:addChild(basePercentLb)

    battlePanelNode:setContentSize(CCSizeMake(self.cellWidth,1))
    self.battleDetailNode = battlePanelNode
    cell:addChild(self.battleDetailNode, 2)

    -- 返回按钮
    local function retFun()
        self.battleDetailNode:setPosition(ccp(100000, 0))
        self.mainContentMapBg:setPosition(ccp(self.cellWidth/2, 0))
    end
    G_addBtn(detailPanelBg, self.layerNum, ccp(G_getW(detailNameBg)/2,  80), getlocal("coverFleetBack"), "ac_wxtm_btny.png", "ac_wxtm_btnydown.png", retFun, {anchorCcp=ccp(0, 1), touchNum = 6})
end

function acWxtmTab1:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function acWxtmTab1:showDetailPanel()
    if self.battleDetailNode ~= nil and self.mainContentMapBg ~= nil then
        self.battleDetailNode:setPosition(ccp(self.cellWidth/2, 0))
        self.mainContentMapBg:setPosition(ccp(100000, 0))
    end
end

-- boss攻击基地的序列帧动画
function acWxtmTab1:showAttackEffect()
    -- local effSp=CCSprite:createWithSpriteFrameName("jiguang_0.png")
    -- local blendFunc = ccBlendFunc:new()
    -- blendFunc.src = GL_ONE
    -- blendFunc.dst = GL_ONE
    -- effSp:setBlendFunc(blendFunc)

    -- local pzArr=CCArray:create()
    -- for kk=0,22 do
    --     local nameStr="jiguang_"..kk..".png"
    --     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
    --     pzArr:addObject(frame)
    -- end
    
    -- local animation=CCAnimation:createWithSpriteFrames(pzArr)
    -- animation:setDelayPerUnit(0.085)
    -- local animate=CCAnimate:create(animation)
    -- effSp:setAnchorPoint(ccp(1, 1))
    -- effSp:setPosition(ccp(G_getW(self.baseBkg) * 0.52, G_getH(self.baseBkg)* 0.6))
    -- self.detailBossSp:addChild(effSp,5)
    -- effSp:setScale(2.0)
    -- effSp:setTag(3)
    -- effSp:runAction(animate)
end

function acWxtmTab1:tick()
    -- self.refreshNum = self.refreshNum + 1
    -- if self.refreshNum > self.refreshIntrval then
    --     self.refreshNum = 0
    --     self.refreshFlag = true
    -- end
    -- if self.refreshFlag == true then
    --     self:refreshData()
    -- end
    local zeroTime = G_getWeeTs(base.serverTime)
    local vo = acWxtmVoApi:getAcVo()
    
    if self.timeLb and  tolua.cast(self.timeLb, "CCLabelTTF") and self.selectBase == acWxtmVoApi:getAcDays() then
        local timeStr = ""
        if base.serverTime < (zeroTime + vo.acCfg.startTime[1]*3600 + vo.acCfg.startTime[2]*60) then
            local leftTime = zeroTime + vo.acCfg.startTime[1]*3600 + vo.acCfg.startTime[2]*60 - base.serverTime
            timeStr = getlocal("ac_wxtm_lb25",{GetTimeStrForFleetSlot(leftTime)})
        elseif base.serverTime >= (zeroTime + vo.acCfg.startTime[1]*3600 + vo.acCfg.startTime[2]*60) and base.serverTime <= (zeroTime + vo.acCfg.endTime[1]*3600 + vo.acCfg.endTime[2]*60) then
            local leftTime = zeroTime + vo.acCfg.endTime[1]*3600 + vo.acCfg.endTime[2]*60 - base.serverTime
            timeStr = getlocal("ac_wxtm_lb35",{GetTimeStrForFleetSlot(leftTime)})
        end
        self.timeLb:setString(timeStr)
    end
end

function acWxtmTab1:refreshData()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wxtm then
            acWxtmVoApi:updateData(sData.data.wxtm)
            self:updateUI()
        end
    end
    socketHelper:wxtm_refresh(realSwitchSubTab)
end

function acWxtmTab1:dispose()
    self.selectBase = nil
    self.battleDetailNode = nil
    self.mainContentMapBg = nil

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.bgSize = nil
    self.layerNum = nil
    self.isMoved = nil
    self.tv = nil
    self = nil
end

