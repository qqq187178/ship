-- 天梯科技 科技树界面
warTechTreeDialog=commonDialog:new()

function warTechTreeDialog:new(groupIndex, callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.groupIndex = groupIndex -- 科技分组
    nc.callBack = callBack -- 关界面回调
    nc.startDeaccleary=false
    nc.touchArr={}
    nc.multTouch=false

    nc.mapMoveDisPos=ccp(0,0)
    nc.lastTouchDownPoint=ccp(0,0)
    nc.firstOldPos=nil
    nc.secondOldPos=nil
    nc.startPos=ccp(0,0)
    nc.topPos=ccp(0, -115)
    nc.minScale=0.4
    nc.maxScale=1.3
    nc.touchEnable=true
    nc.originMapScale=1/0.6


    G_ap("public/warTech/warTechImages")
    G_ap("public/warTech/warTechImages2")

    return nc
end

function warTechTreeDialog:dispose()
    G_rp("public/warTech/warTechImages")
    G_rp("public/warTech/warTechImages2")
    G_rj("public/warTech/warTech_treeBg"..self.groupIndex..".png")

    if self.callBack then
        self.callBack()
    end

    self.startDeaccleary=false
    self.touchArr={}
    self.multTouch=false
    self.mapMoveDisPos=ccp(0,0)
    self.lastTouchDownPoint=ccp(0,0)
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.startPos=ccp(0, 0)
    self.topPos=ccp(0, -85)
    self.minScale=0.75
    self.maxScale=1.3
    self.touchEnable=true

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil   
end

function warTechTreeDialog:fastTick()

    if self.startDeaccleary==true then --缓动减速效果
    
        self.mapMoveDisPos=ccpMult(self.mapMoveDisPos,0.95)

        local tmpPos=ccpAdd(ccp(self.treeLayer:getPosition()),self.mapMoveDisPos)

        if tmpPos.x>0 then
            tmpPos.x=0
            self.mapMoveDisPos.x=0
        elseif tmpPos.x<(G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()) then
            tmpPos.x=G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()
            self.mapMoveDisPos.x=0
        end

        local maxH = G_VisibleSize.height
        if G_VisibleSize.height + self.topPos.y > self.sceneVisibleHeight*self.sceneSp:getScale() then
            maxH = self.sceneVisibleHeight*self.sceneSp:getScale()-self.topPos.y
        end
        
        if tmpPos.y>=self.startPos.y then
            tmpPos.y=self.startPos.y
            self.mapMoveDisPos.y=0
        elseif tmpPos.y<(maxH-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
            tmpPos.y=maxH-self.sceneSp:boundingBox().size.height+self.topPos.y
            self.mapMoveDisPos.y=0
        end

        self.treeLayer:setPosition(ccpAdd(ccp(self.treeLayer:getPosition()),self.mapMoveDisPos))
         
        if (math.abs(self.mapMoveDisPos.x)+math.abs(self.mapMoveDisPos.y))<1 then
            self.startDeaccleary=false
        end
    end

end

function warTechTreeDialog:show()
    local function callBack()
        
        self:hideMainUI()

        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    callBack()
    self.bgLayer:setPosition(G_VisibleSize.width/2,G_VisibleSize.height/2)
end

function warTechTreeDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    -- 背景
    local bkg = G_addSp_noPlist(self.bgLayer, "public/warTech/warTech_treeBg"..self.groupIndex..".png", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    bkg:setScaleY(math.max(1, (G_SH-80)/G_getH(bkg)))
    self.contentBg = bkg

    -- 一个边框遮罩
    local maskBg = G_addSp_noPlist(self.bgLayer, "public/warTech/warTech_maskBg.png", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=4})
    maskBg:setScaleX(G_SW/G_getW(maskBg))
    maskBg:setScaleY((G_SH-80)/G_getH(maskBg))

    self.techShowCfg = warTechVoApi:getTechCfg(nil, self.groupIndex)

    -- 道具数量展示
    self:refreshPropInfo()

    -- 科技树展示
    self:addTechContent()

    self:focusNode() -- 聚焦到当前科技最后解锁的节点

    -- 图标点击事件
    for k, v in pairs(self.techShowCfg) do
        local iconPos = self:getTechNodePos(k)

        local function iconTouch()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:showTechInfo(k)

        end
        local touchBg = G_addScale9Sp(self.sceneSp, iconPos, "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=2, callFun=iconTouch, opacity=0})
        
    end
end

-- 消耗的道具数量
function warTechTreeDialog:refreshPropInfo()
    if self.propLayer then
        self.propLayer:removeFromParentAndCleanup(true)
        self.propLayer = nil
    end

    self.propLayer = CCLayer:create()
    self.propLayer:setPosition(ccp(0, 0))
    self.propLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.propLayer, 5)

    local topBg = G_addScale9Sp(self.propLayer, ccp(G_SW/2, G_SH-80), "warTech_topBg.png", CCRect(40,8,1,1), CCSizeMake(G_SW,80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 需要展示的道具信息
    local showPropInfo = warTechVoApi:getShowProp(self.groupIndex)
    local pFormat = FormatItem(showPropInfo, nil, true)
    local iconSize = 45
    local iconBeignX = 20 + iconSize/2
    local iconBeignY = G_getH(topBg) - 20
    for k, v in pairs(pFormat) do
        local itemIcon = G_getItemIcon(v, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        itemIcon:setAnchorPoint(ccp(0.5, 0.5))
        itemIcon:setPosition(ccp(iconBeignX, iconBeignY))
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-5)
        topBg:addChild(itemIcon, 1)

        -- 拥有数量
        local ownNum = warTechVoApi:getPropNum(v.key)
        local ownNumLb = G_addLb(topBg, ccp(iconBeignX + iconSize/2 + 5, iconBeignY), "x"..FormatNumber(ownNum), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
        iconBeignX = iconBeignX + iconSize + G_getW(ownNumLb) + 20
    end
    
    -- 科技强度
    if self.groupIndex == 1 then -- 只有武装科技有强度
        local QDValue = warTechVoApi:getQDTotal(self.groupIndex)
        G_addLb(topBg, ccp(G_getW(topBg)-20, iconBeignY), getlocal("reactor_power", {FormatNumber(QDValue)}), G_getLS(20,18), {anchorCcp=ccp(1, 0.5)})
    end
end

-- 获取某个科技节点的位置
function warTechTreeDialog:getTechNodePos(techId)
    local techConfig = self.techShowCfg[techId]
    local nodePos = ccp(techConfig.pos[1], techConfig.pos[2]) or ccp(0, 0)
    return nodePos
end

-- 获取某条线段的位置信息
function warTechTreeDialog:getLinePos(lineId)
    return warTechVoApi:getConfig("lineList")[lineId]
end

-- 科技树展示
function warTechTreeDialog:addTechContent()
    local layerSize = CCSizeMake(3310, 2753)
    if self.groupIndex == 2 then
        layerSize = CCSizeMake(3088, 2756)
    end
    self.sceneVisibleWidth = layerSize.width
    self.sceneVisibleHeight = layerSize.height
    self.treeLayer = CCLayer:create()
    self.treeLayer:setPosition(ccp(0, 0))
    self.treeLayer:setContentSize(CCSizeMake(self.sceneVisibleWidth, layerSize.height + 30))
    self.treeLayer:setTouchEnabled(true)

    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_SW,G_SH-85))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,0)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(G_SW,G_SH-85),1,1)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(self.treeLayer)

    self.bgLayer:addChild(clipper, 3)

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
 
    self.treeLayer:registerScriptTouchHandler(tmpHandler,false,(-(self.layerNum - 1) * 20 - 3),false)

    self.sceneSp=G_addScale9Sp(self.treeLayer, ccp(0, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), layerSize, {anchorCcp=ccp(0, 0), childNum=2, opacity=0})

    -- 科技树底图
    local treeBg = G_addSp_noPlist(self.sceneSp, "public/warTech/warTech_treeMap"..self.groupIndex..".png", ccp(layerSize.width*0.5, layerSize.height*0.5), {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=self.originMapScale})

    self.imgBatchNode = CCSpriteBatchNode:create("public/warTech/warTechImages.pvr.ccz")
    self.sceneSp:addChild(self.imgBatchNode, 2)

    -- 初始点亮的线条
    if self.groupIndex == 1 then
        local initLine = warTechVoApi:getConfig("initLine")
        for k, v in pairs(initLine) do
            self:addLine(v, 999999+k, 2)
        end
    end

    -- 科技树节点
    for k, v in pairs(self.techShowCfg) do
        self:addTechNode(k)
        self:refreshTechLv(k)
    end
end

-- 添加科技节点
function warTechTreeDialog:addTechNode(techId)
    local pos = self:getTechNodePos(techId)
    local techTag = tonumber(string.sub(techId, 2))

    local techConfig = self.techShowCfg[techId]
    local showType = techConfig.showType -- 展示样式
    -- 科技解锁状态 0未解锁 1已解锁未升级 2已解锁并升级 3已满级
    local unlockStatus = warTechVoApi:getUnlcokStatusByTechID(techId)

    local iconStr, nameStr = warTechVoApi:getTechNameAndIcon(techId)
    local maskStr = "warTech_iconMask"..showType..".png"-- 遮罩

    -- 底板
    local bgTag = techTag * 1000 + 1
    local bgStr = "warTech_iconBg2"..showType..".png" -- 图标背景
    if unlockStatus >= 2 then
    else
        bgStr = "warTech_icon"..self.groupIndex.."Bg1"..showType..".png"-- 图标背景
    end
    local iconBg = self.imgBatchNode:getChildByTag(bgTag)
    if iconBg then
        iconBg:initWithSpriteFrameName(bgStr)
    else
        iconBg = G_addSp(self.imgBatchNode, pos, bgStr, {scale=1, anchorCcp=ccp(0.5,0.5), childNum=2})
    end
    iconBg:setVisible(unlockStatus ~= 0)

    -- 图标
    local iconTag = techTag * 1000 + 2
    local techIcon = self.imgBatchNode:getChildByTag(iconTag)
    if techIcon then
        techIcon:removeFromParentAndCleanup(true)
        techIcon = nil
    end
    techIcon = G_addSp(self.imgBatchNode, pos, iconStr, {scale=1, anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})
    techIcon:setTag(iconTag)

    if techIcon and string.sub(techConfig.icon, 1, 4) == "base" then
        techIcon:setOpacity(unlockStatus >=1 and 255 or (255*0.3))
    end

    -- 图标遮罩
    local maskTag = techTag * 1000 + 3
    local maskBgStr = "warTech_mask"..(unlockStatus == 3 and 3 or 2)..showType..".png"-- 图标背景
    local maskSp = self.imgBatchNode:getChildByTag(maskTag)
    if maskSp then
        maskSp:removeFromParentAndCleanup(true)
        maskSp = nil
    end
    maskSp = G_addSp(self.imgBatchNode, pos, maskBgStr, {scale=1, anchorCcp=ccp(0.5,0.5), childNum=4, noTouch=true})
    if showType == 1 then
        maskSp:setPositionY(pos.y + 1.5)
    end
    maskSp:setTag(maskTag)
    maskSp:setVisible(unlockStatus ~= 0 and unlockStatus ~= 1)

    -- 锁
    local lockTag = techTag * 1000 + 4
    local lockSp = self.imgBatchNode:getChildByTag(lockTag)
    if lockSp then
    else
        lockSp = G_addSp(self.imgBatchNode, ccp(pos.x+G_getW(techIcon)/2, pos.y-G_getW(techIcon)/2), "warTech_lock.png", {scale=1, anchorCcp=ccp(1, 0), childNum=5})
        lockSp:setTag(lockTag)
    end
    lockSp:setVisible(unlockStatus == 0)

    -- 线
    if unlockStatus >= 2 then
        local lineCfg = techConfig.lines or {}
        for k, v in pairs(lineCfg) do
            self:addLine(v, techTag * 2000 + k, unlockStatus)
        end 
    end

    -- 特殊线条的处理
    local spTechLine = warTechVoApi:getConfig("spTechLine")
    if spTechLine[techId] then
        --  两个前置节点
        local preTech = techConfig.preTech
        local allUp = true -- 是否都升级过
        for k, v in pairs(preTech) do
            local levelUpFlag = warTechVoApi:getUnlcokStatusByTechID(v)
            if levelUpFlag < 2 then
                allUp = false
                do break end
            end
        end
        if allUp == true then
            self:addLine(spTechLine[techId], techTag * 3000 + 1, 2)
        end
    end

end

function warTechTreeDialog:addLine(lineId, lineTag, unlockStatus)
    if unlockStatus >= 2 then
        local lineSp = self.imgBatchNode:getChildByTag(lineTag)
        -- local picIndex = unlockStatus == 1 and 1 or 2
        local picIndex = 2

        local lineInfo = self:getLinePos(lineId)
        local linePic = "warTech_line_ver_"..picIndex..".png"
        if lineInfo and lineInfo.linePic then
            linePic = "warTech_line_"..lineInfo.linePic.."_"..picIndex..".png"
        end
        if lineSp then
            lineSp:removeFromParentAndCleanup(true)
            lineSp = nil
        end
        lineSp = G_addSp(self.imgBatchNode, ccp(lineInfo.pos[1], lineInfo.pos[2]), linePic, {scale=1, anchorCcp=ccp(0.5,0.5), childNum=1})
        lineSp:setTag(lineTag)
        -- 缩放
        if lineInfo and lineInfo.scaleY then
            lineSp:setScaleY(lineInfo.scaleY)
        end
        -- 旋转角度
        if lineInfo and lineInfo.rot then
            lineSp:setRotation(lineInfo.rot)
        end

        -- 测试 -- todo
        -- local lineLb = G_addLb(self.sceneSp, ccp(lineInfo.pos[1], lineInfo.pos[2]), lineId, 20, {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(243, 209, 92)})
        -- if lineId == "l2052_3" or lineId == "2047" then
        --     lineLb:setPositionY(lineInfo.pos[2] - 25)
        -- end
        ---------
    end
end

function warTechTreeDialog:refreshTechLv(techId)
    local iconPos = self:getTechNodePos(techId)
    local techConfig = self.techShowCfg[techId]
    local lvTag = tonumber(string.sub(techId, 2))
    local unlockStatus = warTechVoApi:getUnlcokStatusByTechID(techId)

    -- 等级
    local techLv = warTechVoApi:getTechLv(self.groupIndex, techId)
    local lvStr = ""
    if unlockStatus ~= 0 then
        lvStr = getlocal("ac_redbagback_lb3",{techLv, techConfig.maxLv})
    end
    local lvLb = self.sceneSp:getChildByTag(lvTag)
    if lvLb and tolua.cast(lvLb, "CCLabelTTF") then
        lvLb:setString(lvStr)
    else
        lvLb = G_addLb(self.sceneSp, ccp(iconPos.x+40, iconPos.y-55), lvStr, 20, {anchorCcp=ccp(0, 0), childNum=2, tag=lvTag})
    end
    lvLb:setVisible(unlockStatus ~= 0)

    -- 测试 -- todo
    -- G_addLb(self.sceneSp, ccp(iconPos.x, iconPos.y-70), techId, 20, {anchorCcp=ccp(0.5, 0), childNum=3, fColor=ccc3(101, 227, 254)})
    ---------
end

-- 科技信息展示小弹框
function warTechTreeDialog:showTechInfo(techId)
    if self.tipsLayer and G_isNull(self.tipsLayer) == false then
        self.tipsLayer:removeFromParentAndCleanup(true)
        self.tipsLayer = nil
    end
    self.tipsLayer = CCLayer:create()
    self.tipsLayer:setPosition(0, 0)
    self.tipsLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.tipsLayer, 10)

    local techConfig = self.techShowCfg[techId]
    local showType = techConfig.showType -- 展示样式
    local techLv = warTechVoApi:getTechLv(self.groupIndex, techId)

    -- 科技解锁状态 0未解锁 1已解锁未升级 2已解锁并升级 3已满级
    local unlockStatus = warTechVoApi:getUnlcokStatusByTechID(techId)

    local iconStr, nameStr = warTechVoApi:getTechNameAndIcon(techId)
    local descStr = warTechVoApi:getTechDesc(techId, techLv)
    local bgStr = "warTech_iconBg2"..showType..".png"-- 图标背景

    local function removeBg()
        if self.tipsLayer and G_isNull(self.tipsLayer) == false then
            self.tipsLayer:removeFromParentAndCleanup(true)
            self.tipsLayer = nil
        end
    end
    local touchBg = G_addScale9Sp(self.tipsLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=5, callFun=removeBg, opacity=180})
    
    -- 信息展示背景
    local infoBg = G_addScale9Sp(touchBg, getCenterPoint(touchBg), "TankInforPanel.png",CCRect(130, 50, 1, 1), CCSizeMake(480, 185), {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 科技图标
    local iconX = 65
    local iconScale = 1
    if showType == 2 then
        iconScale = 0.8
    end
    local iconBg = G_addSp(infoBg, ccp(iconX, G_getH(infoBg)/2), bgStr, {scale=iconScale, anchorCcp=ccp(0.5,0.5), childNum=1})
    local techIcon = G_addSp(iconBg, getCenterPoint(iconBg), iconStr, {anchorCcp=ccp(0.5,0.5), childNum})

    -- 科技名称
    local nameLbX = 125
    local nameLbY = G_getH(infoBg)-40
    local nameLb = G_addWrapLb(infoBg, ccp(nameLbX, nameLbY), nameStr, G_getLS(20, 18), 200, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left"})
    -- 等级
    local lvStr = getlocal("ac_redbagback_lb3",{techLv, techConfig.maxLv})
    local lvLb = G_addLb(infoBg, ccp(nameLbX+G_getW(nameLb)+10, nameLbY), lvStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2})

    -- 升级按钮
    if unlockStatus ~= 0 and unlockStatus ~= 3 then

        local function clkFun()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            removeBg()
            
            -- 升级弹板
            local function callBack()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:addTechNode(techId)
                    self:refreshTechLv(techId)
                    -- 后置科技节点的刷新
                    local idTb = self.techShowCfg[techId].unlockTech or {}
                    for k, v in pairs(idTb) do
                        self:addTechNode(v)
                        self:refreshTechLv(v)
                    end
    
                    -- 刷新道具信息
                    self:refreshPropInfo()
                end
            end
            warTechVoApi:showUpLvSD(self.layerNum+1, techId, callBack)
        end
     
        G_addBtn(infoBg, self.layerNum, ccp(G_getW(infoBg)-40, nameLbY), nil, "warTech_btnUp.png", "warTech_btnUp.png", clkFun, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=6})

    end

    -- 科技效果描述
    local descLb = G_addWrapLb(infoBg, ccp(nameLbX, G_getH(infoBg)/2), descStr, G_getLS(20, 18), 340, {anchorCcp=ccp(0, 1), childNum=2, lbType="left", fColor=G_ColorGreenNew})
    if unlockStatus == 0 then
        descLb:setColor(G_ColorGray2)
    end
    -- 效果值
    -- if techLv < techConfig.maxLv and techConfig.maxLv > 1 then
    --     local curStr = warTechVoApi:getTechAttValueStr(techId, techLv) -- 当前效果
    --     local nextStr = warTechVoApi:getTechAttValueStr(techId, techLv+1) -- 下一级效果

    --     local arrowSp = G_addSp(infoBg, ccp(descLb:getPositionX()+G_getW(descLb)/2, 30), "newUI_arrow2.png", {scale=0.3, anchorCcp=ccp(0.5,0.5), childNum=1})
    --     local curLb = G_addLb(infoBg, ccp(arrowSp:getPositionX() - 65, arrowSp:getPositionY()), curStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=G_ColorGreenNew})
    --     local nextLb = G_addLb(infoBg, ccp(arrowSp:getPositionX() + 65, arrowSp:getPositionY()), nextStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2, fColor=G_ColorGreenNew})
    -- end

end

function warTechTreeDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then

        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 or newGuidMgr:isNewGuiding()==true then
             return 0
        end
        if touch==nil then
            return 0
        end

        self.startDeaccleary=false
        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            if touchIndex==0 then
                 self.firstOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
            else
                 self.secondOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false or newGuidMgr:isNewGuiding()==true then
             do
                return
             end
        end
        self.isMoved=true

        if self.multTouch==true then --双点触摸
             self.zoomMidPosForSceneSp=self.sceneSp:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
             self.zoomMidPosForWorld=ccpMidpoint(self.firstOldPos,self.secondOldPos)
             local beforeZoomDis=ccpDistance(self.firstOldPos,self.secondOldPos)
             local pIndex=0
             local curFirstPos
             local curSecondPos
             for  k,v in pairs(self.touchArr) do
                 if v==touch then
                      if pIndex==0 then
                            curFirstPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
                      else 
                            curSecondPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
                      end
                      do
                          break
                      end
                 end
                 pIndex=pIndex+1
             end
             local afterZoomDis
             if curFirstPos~=nil then
                afterZoomDis=ccpDistance(curFirstPos,self.secondOldPos)
                self.firstOldPos=curFirstPos
             elseif curSecondPos~=nil then
                afterZoomDis=ccpDistance(self.firstOldPos,curSecondPos)
                self.secondOldPos=curSecondPos
             end
             local subDis=0
             local sl=1
             
             if afterZoomDis==nil or beforeZoomDis==nil then
                   afterZoomDis=0
                   beforeZoomDis=0
             end
             if afterZoomDis>beforeZoomDis then --放大
                 subDis=afterZoomDis-beforeZoomDis  
                 sl=(subDis/200)*0.2
                 self.sceneSp:setScale(math.min(self.maxScale,sl+self.sceneSp:getScale()))
             else --缩小
                 subDis=afterZoomDis-beforeZoomDis  
                 sl=(subDis/200)*0.2
                 self.sceneSp:setScale(math.max(self.minScale,sl+self.sceneSp:getScale()))   
             end
             --self.zoomMidPosForSceneSp=self.sceneSp:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
             --self.zoomMidPosForWorld=ccpMidpoint(self.firstOldPos,self.secondOldPos)
             local newPosForSceneSpToWorld=self.sceneSp:convertToWorldSpace(self.zoomMidPosForSceneSp)
             local newAddPos=ccpSub(newPosForSceneSpToWorld,self.zoomMidPosForWorld)
             local newClayerPos=ccpSub(ccp(self.treeLayer:getPosition()),newAddPos)
             
             local realPos = self:checkBound(newClayerPos)
             self.treeLayer:setPosition(realPos)
        else --单点触摸
             local curPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(touch))
             local moveDisPos=ccpSub(curPos,self.firstOldPos)
             local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
             self.mapMoveDisPos=moveDisPos
             if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<5 then
                 self.isMoved=false
                 do
                    return
                 end
             end
             
             self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)

            if self.treeLayer then
                local tmpPos=ccpAdd(ccp(self.treeLayer:getPosition()),moveDisPos)
                local realPos = self:checkBound(tmpPos)
                self.treeLayer:setPosition(realPos)
            end
            self.firstOldPos=curPos
            self.isMoving=true
        end
    elseif fn=="ended" then
        if self.touchEnable==false or newGuidMgr:isNewGuiding()==true then
             do
                return
             end
        end
        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            do
                return
             end
        end
        if otherGuideMgr and otherGuideMgr.isGuiding==true then
            do
                return
            end
        end
        local skinVersion = G_getSkinVersion()
        if skinVersion == 0 then
            if self.hideBuildLvTip==true and self.showBuildNameWhenMove == true then
                self.hideBuildLvTip=false
                self:buildLvTipController(true)
            end
        elseif skinVersion == 1 then
            if self.hideBuildLvTip==false then
                self.hideBuildLvTip=true
                self:buildLvTipController(false)
            end
        end

           
       if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
           local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
       end
       if  self.isMoving==true then
            self.isMoving=false
            self.startDeaccleary=true

            -- local tmpToPos=ccpAdd(ccp(self.treeLayer:getPosition()),self.autoMoveAddPos)
            -- tmpToPos=self:checkBound(tmpToPos)

            -- local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
            -- local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            -- self.treeLayer:runAction(cceaseOut)
       end
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function warTechTreeDialog:focusNode(focusX,focusY)
    local lastUnlockId = warTechVoApi:getLastUnlockTechID(self.groupIndex)
    local nodePos = self:getTechNodePos(lastUnlockId)
    local scale = self.sceneSp:getScale()
    local x = G_SW/2-nodePos.x*scale
    local y = G_SH/2-nodePos.y*scale

    if focusX then
        x = focusX
    end
    if focusY then
        y = focusY
    end

    local realPos = self:checkBound(ccp(x, y))
    self.treeLayer:setPosition(realPos)
end

function warTechTreeDialog:checkBound(pos)
    if self.treeLayer and tolua.cast(self.treeLayer, "CCLayer") then
        local tmpPos
        if pos==nil then
           tmpPos= ccp(self.treeLayer:getPosition())
        else
           tmpPos=pos
        end
        if tmpPos.x>0 then
            tmpPos.x=0
        elseif tmpPos.x<(G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()) then
            tmpPos.x=G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()
        end
        
        local maxH = G_VisibleSize.height
        if G_VisibleSize.height + self.topPos.y > self.sceneVisibleHeight*self.sceneSp:getScale() then
            maxH = self.sceneVisibleHeight*self.sceneSp:getScale()-self.topPos.y
        end
        if tmpPos.y>=self.startPos.y then
            tmpPos.y=self.startPos.y
        elseif tmpPos.y<(maxH-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
            tmpPos.y=maxH-self.sceneSp:boundingBox().size.height+self.topPos.y
        end
        --  print("tmpPos: ",tmpPos.x, tmpPos.y)
        if pos==nil then
            self.treeLayer:setPosition(tmpPos)
        else
            return tmpPos
        end
    end
end

function warTechTreeDialog:getLocationInViewNew(touch)
    if G_isNull(touch) == false then
        return touch:getLocationInView()
    end
    return ccp(0,0)
end

function warTechTreeDialog:refreshSch()

end

function warTechTreeDialog:tick()
    
end