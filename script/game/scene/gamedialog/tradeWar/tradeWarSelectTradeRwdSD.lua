
-- 贸易战 选择护航奖励类型 小界面
tradeWarSelectTradeRwdSD=newSmallDialog:new()

function tradeWarSelectTradeRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/tradeWar/tradeWarSelectRwdTypeImage")
    return nc
end

function tradeWarSelectTradeRwdSD:dispose()
    G_rp("public/tradeWar/tradeWarSelectRwdTypeImage")
end

function tradeWarSelectTradeRwdSD:initOtherParams(params)
    if params and params.dataList then
        self.dataList = params.dataList
    end
end

function tradeWarSelectTradeRwdSD:initContent()
    self:initLayer(self.contentBg)

    local list = tradeWarVoApi:getPersonTradeList()
    -- 没初始化护航任务时，不显示关闭按钮
    if (list == nil or SizeOfTable(list) == 0) and G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.addTableViewForbidSp = true -- 增加屏蔽层
    local posY = G_getPy(self.contentBg)-G_getH(self.contentBg)+80
    self.tvForbidCfg = { {posY+170, posY}, 6}
end

function tradeWarSelectTradeRwdSD:getTypeRewardLayer(moduleId)
    
    local cellWidth = self.conW-10

    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(cellWidth, 200))
    layer:setPosition(-9999,-9999)
    layer:setVisible(false)

    local rwdList = FormatItem(tradeWarVoApi:getCfg("show"..moduleId), nil, true)
    if acBjhhVoApi and acBjhhVoApi:isOpen() == true then
        local acAddRwd = FormatItem(tradeWarVoApi:getCfg("acShowAdd"), nil, true)
        if acAddRwd then
            local rwdNum = #acAddRwd
            for i = rwdNum, 1, -1 do
                local item = acAddRwd[i]
                if item then
                    table.insert(rwdList, 1, item)
                end
            end
        end
    end
    local oneRowNum = 5
    local cellNum = math.ceil(SizeOfTable(rwdList)/oneRowNum)
    local cellHeight = 90
    local posXTb = G_getIconSequencePosx(2,(cellWidth-10)/oneRowNum,cellWidth/2,oneRowNum)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for k = 1, oneRowNum, 1 do
                local cellIdx = idx * oneRowNum + k
                local item = rwdList[cellIdx]
                if item then
                    local iconSp = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight/2), cellHeight-10, item, {anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=1,showFdj=true,isHideInfoPanelNum=true})

                    if tradeWarVoApi:checkIsNewReward(item) == true then
                        G_addSp(iconSp, ccp(0, G_getH(iconSp)), "newUI_icon_new.png", {noTouch=true, anchorCcp=ccp(0.25, 0.75), childNum=10, scale=0.8})
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,155),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    return layer
end

function tradeWarSelectTradeRwdSD:initLayer(layer)
    local cellHeight = 140
    local oneRowNum = 4
    local cellNum = math.ceil(SizeOfTable(self.dataList)/oneRowNum)
    
    local tmp = tradeWarVoApi:getPersonTradeSelectRwdType()
    local selectTb = {}
    for k, v in pairs(tmp) do
        selectTb[v] = 1
    end
    local curSelectIdx = 1

    local function checkIsMarked(moduleId)
        if selectTb[moduleId] == 1 then
            return true
        end
        return false
    end

    local rwdTvBgLayer
    local rwdTvLayerTb = {}
    local function showRwdTvHandler(idx)

        if G_isNull(rwdTvBgLayer) == true then
            do return end
        end

        if G_isNull(rwdTvLayerTb[idx]) == true then
            local moduleId = self.dataList[idx]
            if moduleId == nil then
                do return end
            end
            local l = self:getTypeRewardLayer(moduleId)
            if l then
                rwdTvBgLayer:addChild(l,3)
                rwdTvLayerTb[idx] = l
            end
        end

        if G_isNull(rwdTvLayerTb[curSelectIdx]) == false then
            rwdTvLayerTb[curSelectIdx]:setPosition(-9999,-9999)
            rwdTvLayerTb[curSelectIdx]:setVisible(false)
        end

        if G_isNull(rwdTvLayerTb[idx]) == false then
            rwdTvLayerTb[idx]:setPosition(0,0)
            rwdTvLayerTb[idx]:setVisible(true)
        end
    end

    local promptLb = G_addWrapLb(layer, ccp(self.conW*0.5,self.conH-5), getlocal("tradeWar_tradeSelectRwdTypeTips",{tradeWarVoApi:getCfg("tynum")}), G_getLS(20,16), self.conW-50, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", fColor=G_weakWarningColor})

    local typeBgSp = G_addScale9Sp(layer, ccp(self.conW*0.5, self.conH-40), "newUI_bkg6.png", CCRect(14, 14, 1, 1), CCSizeMake(self.conW-10, cellHeight*cellNum), {anchorCcp=ccp(0.5,1), childNum=1})
    local typeBgLayer = CCLayer:create()
    typeBgLayer:setContentSize(CCSizeMake(G_getW(typeBgSp), G_getH(typeBgSp)))
    typeBgLayer:setPosition(0,0)
    typeBgSp:addChild(typeBgLayer)

    local posXTb = G_getIconSequencePosx(2,G_getW(typeBgSp)/oneRowNum,G_getW(typeBgSp)/2,oneRowNum)

    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function setCheckFunc(idx,flag)
            if G_isNull(typeBgLayer) == false then
                local moduleId = self.dataList[idx]
                if moduleId == nil then
                    do return end
                end
                local sp = tolua.cast(typeBgLayer:getChildByTag(10+idx),"CCSprite")
                if sp then
                    local checkSp = tolua.cast(sp:getChildByTag(5),"CCSprite")
                    if checkSp then
                        local pic = 1
                        if flag == true then
                            selectTb[moduleId] = 1
                            pic = 2
                        else
                            selectTb[moduleId] = nil
                        end
                        G_changeSprite(sp, "tradeWar_rwdType_cell"..pic..".png")
                        G_changeSprite(checkSp, "newUI_check_"..pic..".png")
                        local iconSp = tolua.cast(sp:getChildByTag(6),"CCSprite")
                        if iconSp then
                            iconSp:setColor(pic == 1 and ccc3(200,200,200) or G_ColorWhite)
                        end
                    end
                end
            end
        end
        local idx = tag - 100
        local moduleId = self.dataList[idx]
        if moduleId == nil then
            do return end
        end
        if idx == curSelectIdx then
            if checkIsMarked(moduleId) == true then
                setCheckFunc(idx,false)
            else
                if SizeOfTable(selectTb) >= tradeWarVoApi:getCfg("tynum") then
                    G_showTipsDialog(getlocal("tradeWar_tradeSelectRwdTypePrompt1",{tradeWarVoApi:getCfg("tynum")}))
                    do return end
                else
                    setCheckFunc(idx,true)
                end
            end
        else
            if G_isNull(typeBgLayer) == false then
                local sp = tolua.cast(typeBgLayer:getChildByTag(10+curSelectIdx),"CCSprite")
                if sp then
                    local borderSp = tolua.cast(sp:getChildByTag(7),"CCSprite")
                    if borderSp then
                        borderSp:setVisible(false)
                    end
                end
                showRwdTvHandler(idx)
                curSelectIdx = idx
                local sp = tolua.cast(typeBgLayer:getChildByTag(10+idx),"CCSprite")
                if sp then
                    local borderSp = tolua.cast(sp:getChildByTag(7),"CCSprite")
                    if borderSp then
                        borderSp:setVisible(true)
                    end
                end
            end
        end
    end

    for cellIdx, moduleId in pairs(self.dataList) do
        local iconBgSp = G_addSp(typeBgLayer, ccp(posXTb[cellIdx], cellHeight-10), "tradeWar_rwdType_cell"..(checkIsMarked(moduleId) and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1, tag=10+cellIdx})

        local touchSp = G_addSp(iconBgSp, getCenterPoint(iconBgSp), "tradeWar_rwdType_cell1.png", {layerNum=self.layerNum, callFun=clickHandler, touchNum=7, anchorCcp=ccp(0.5, 0.5), childNum=-1, tag=100+cellIdx})
        touchSp:setVisible(false)

        local iconSp = G_addSp(iconBgSp, ccp(G_getW(iconBgSp)/2, G_getH(iconBgSp)/2), "tradeWar_rwdType_"..moduleId..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=6})

        local borderSp = G_addSp(iconBgSp, ccp(G_getW(iconBgSp)/2, G_getH(iconBgSp)/2), "tradeWar_rwdType_select.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=7})
        
        if checkIsMarked(moduleId) == false then
            iconSp:setColor(ccc3(200,200,200))
        end

        if cellIdx ~= curSelectIdx then
            borderSp:setVisible(false)
        end

        local nameLb = G_addWrapLb(typeBgLayer, ccp(G_getPx(iconBgSp),G_getPy(iconBgSp)-G_getH(iconBgSp)-5), getlocal("tradeWar_tradeSelectRwdType_"..moduleId), G_getLS(19,16), G_getW(iconBgSp)-5, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
        
        local checkBgSp = G_addSp(iconBgSp, ccp(G_getW(iconBgSp)+2,-2), "newUI_check_"..(checkIsMarked(moduleId) and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(1, 0), childNum=1, tag=5})
    end

    local staticRwdTvBgSp = G_addScale9Sp(layer, ccp(self.conW*0.5, G_getPy(typeBgSp)-G_getH(typeBgSp)-10), "newUI_bkg6.png", CCRect(14, 14, 1, 1), CCSizeMake(self.conW-10, 130), {anchorCcp=ccp(0.5,1), childNum=1})
    local staticTitleBgSp = G_addSp(staticRwdTvBgSp, ccp(G_getW(staticRwdTvBgSp)*0.5,G_getH(staticRwdTvBgSp)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(staticTitleBgSp, ccp(G_getW(staticTitleBgSp)*0.5,G_getH(staticTitleBgSp)/2), getlocal("tradeWar_staticReward"), G_getLS(20,16), G_getW(staticTitleBgSp)-60, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local staticRwdTb = FormatItem(tradeWarVoApi:getCfg("static"),nil,true)
    local oneRowNum = 6
    local cellNum = math.ceil(SizeOfTable(staticRwdTb)/oneRowNum)
    local cellHeight = 85
    local posXTb = G_getIconSequencePosx(2,cellHeight,G_getW(staticRwdTvBgSp)/2,oneRowNum)
    local posY = G_getH(staticRwdTvBgSp)-40
    for k, v in pairs(staticRwdTb) do
        G_addItem(staticRwdTvBgSp, self.layerNum, ccp(posXTb[(k-1)%oneRowNum+1],posY-math.floor((k-1)/oneRowNum)*cellHeight), cellHeight-10, v, {anchorCcp=ccp(0.5,1),touchNum=7,childNum=1,showFdj=true,isHideInfoPanelNum=true})
    end

    local rwdTvBgSp = G_addScale9Sp(layer, ccp(self.conW*0.5, G_getPy(staticRwdTvBgSp)-G_getH(staticRwdTvBgSp)-10), "newUI_bkg6.png", CCRect(14, 14, 1, 1), CCSizeMake(self.conW-10, 200), {anchorCcp=ccp(0.5,1), childNum=1})

    rwdTvBgLayer = CCLayer:create()
    rwdTvBgLayer:setContentSize(CCSizeMake(G_getW(rwdTvBgSp), G_getH(rwdTvBgSp)))
    rwdTvBgLayer:setPosition(0,0)
    rwdTvBgSp:addChild(rwdTvBgLayer,3)

    local titleBgSp = G_addSp(rwdTvBgSp, ccp(G_getW(rwdTvBgSp)*0.5,G_getH(rwdTvBgSp)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)*0.5,G_getH(titleBgSp)*0.5), getlocal("activity_customLottery_randomReward"), G_getLS(20,16), G_getW(titleBgSp)-60, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    showRwdTvHandler(curSelectIdx)

    local function changeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tradeWarVoApi:checkCanChangePersonTradeRwdType() == false then
            G_showTipsDialog(getlocal("tradeWar_tradeSelectRwdTypePrompt2"))
            do return end
        end
        local idTb = {}
        for k, v in pairs(selectTb) do
            if v == 1 then
                table.insert(idTb,k)
            end
        end
        if #idTb < tradeWarVoApi:getCfg("tynum") then
            G_showTipsDialog(getlocal("tradeWar_tradeSelectRwdTypePrompt3",{tradeWarVoApi:getCfg("tynum")}))
            do return end
        end
        local function changeCallBack()
            self:closeNew()
        end
        tradeWarVoApi:requestPersonTradeSelectRwdType(changeCallBack,idTb)
    end
    local changeItem = G_addBtn(layer, self.layerNum, ccp(0,0), getlocal("confirm"), "newUI_btn5.png","newUI_btn5.png", changeHandler, {fsize=G_getLS(20,16), textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=7, childNum=7})
    changeItem:setPosition(self.conW/2, 35)
end


