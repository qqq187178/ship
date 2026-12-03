
-- 灭世机甲 排兵布阵选择机甲小界面
mechaFightSelectSD=newSmallDialog:new()

function mechaFightSelectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectIdx = 1
    nc.mechaLayer = {}
    nc.jpgList = {}
    nc.troopType = nil

    return nc
end

function mechaFightSelectSD:dispose()

    for k,v in pairs(self.jpgList) do
        G_rj(v)
    end

end

function mechaFightSelectSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end

    if params.noTouch then
        self.noTouch = params.noTouch
    end

    if params.troopType then
        self.troopType = params.troopType
    end

    if params.displayMechaId then
        self.displayMechaId = params.displayMechaId
    end
end

function mechaFightSelectSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    self.contentBg = CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    self:initLayer()
end

function mechaFightSelectSD:initLayer()
    local cellWidth = 140
    local cellHeight = 80
    self.mechaList = mechaVoApi:getAllFightMecha()
    local cellNum = #self.mechaList
    local btnItemTb = {}
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local cellIdx = idx + 1
            local mechaId = self.mechaList[cellIdx]

            local btnItem
            local function clickHandler()
                if self.noTouch then
                    do return end
                end
                if checkTvScroll()==false then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if self.selectIdx == cellIdx then
                    do return end
                end

                -- 刷新按钮状态
                if G_isNull(btnItemTb[self.selectIdx]) == false then
                    btnItemTb[self.selectIdx]:setEnabled(true)
                end
                self.selectIdx = cellIdx
                if G_isNull(btnItemTb[self.selectIdx]) == false then
                    btnItemTb[self.selectIdx]:setEnabled(false)
                end

                self:refreshMechaInfo()
            end

            local status = mechaVoApi:getMechaStatus(mechaId)
            if status == 1 or status == 3 then
                btnItem = GetButtonItem4("mecha_fight_cell1.png","mecha_fight_cell2.png","mecha_fight_icon_"..mechaId..".png",clickHandler)
                btnItem:setPosition(cellWidth/2,cellHeight/2)
                btnItem:setEnabled(self.selectIdx ~= cellIdx)
                btnItemTb[cellIdx] = btnItem
            else
                local sp1 = GraySprite:createWithSpriteFrameName("mecha_fight_cell1.png")
                sp1:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(sp1, 1)
                local sp2 = GraySprite:createWithSpriteFrameName("mecha_fight_icon_"..mechaId..".png")
                sp2:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(sp2, 2)
            end

            -- 已经出征
            if mechaTroopsVoApi:isOut(mechaId) == true and btnItem then
                G_addSp(btnItem, ccp(42,49), "mecha_fight_outFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
            end

            -- 当前选择的
            if mechaTroopsVoApi:getTempMechaId(self.troopType) == mechaId and btnItem then
               G_addSp(btnItem, ccp(99,6), "mecha_fight_selectFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5}) 
            end

            local btnMenu = CCMenu:createWithItem(btnItem)
            btnMenu:setPosition(0,0)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(btnMenu)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.dialogWidth-40,cellHeight),nil)
    self.tv:setPosition(20,80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv,5)

    self:refreshMechaInfo()

    local function clickHandler()
        if self.noTouch then
            do return end
        end
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local mechaId = self:getSelectMechaId()
        if mechaTroopsVoApi:checkCanFight(self.troopType, mechaId, true) == false then
            do return end
        end
        local cb = self.operateCallBack
        self:close()
        cb(mechaId)
    end
    G_addBtn(self.contentBg, self.layerNum, ccp(self.dialogWidth/2, 40), getlocal("heroMiniSter_lb13"), "newUI_btn5.png","newUI_btn5.png", clickHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6})
end

function mechaFightSelectSD:refreshMechaInfo()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self:getSelectMechaId() == nil then
        do return end
    end

    for k,v in pairs(self.mechaLayer) do
        if G_isNull(v) == false then
            v:setPositionX(-9999)
            v:setVisible(false)
        end
    end

    if self.mechaLayer[self.selectIdx] == nil then

        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight-45-80))
        layer:setPosition(0,80)
        self.contentBg:addChild(layer,1)
        self.mechaLayer[self.selectIdx] = layer

        local mechaId = self:getSelectMechaId()

        local jpgPic = "public/mecha/fight/mecha_fightBg_"..mechaId..".jpg"
        G_addSp_noPlist(layer, jpgPic, ccp(0,0), {anchorCcp=ccp(0,0), childNum=1})
        table.insert(self.jpgList,jpgPic)

        local nameBg = G_addSp(layer, ccp(370, 410), "mecha_fight_nameBg.png", {anchorCcp=ccp(0,1), noTouch=true})
        G_addWrapLb(nameBg, ccp(15,G_getH(nameBg)/2), mechaVoApi:getMechaNameStr(mechaId), G_getLS(24,20), G_getW(nameBg), {fColor=G_newGoldColor, anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
        local powerLb = G_addWrapLb(nameBg, ccp(0,-15), getlocal("mecha_power",{FormatNumber(mechaVoApi:getMechaPower(mechaId))}), G_getLS(20,16), 150, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
        G_addWrapLb(nameBg, ccp(G_getPx(powerLb),G_getPy(powerLb)-G_getH(powerLb)-10), G_LV()..mechaVoApi:getMechaLv(mechaId), G_getLS(20,16), 150, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
        -- 添加核心芯片缩略图
        mechaVoApi:getPlanCpuColorGroup(mechaVoApi:getMechaEquipPlan(mechaId), nameBg, ccp(170,-45), layerNum, touchNum, callFunc, ccp(0,0.5), 3, true)

        G_addSp(layer, ccp(360+140, G_getPy(nameBg)-G_getH(nameBg)-105), "mecha_fight_line.png", {childNum=3,anchorCcp=ccp(0.5,0.5), noTouch=true})

        local posY = G_getLS(-130, -100)
        local attrValue = mechaVoApi:getMechaAttrValueStr(mechaId)
        -- 显示机甲特殊属性
        for i=1,4,1 do
            local wordStr = getlocal("mecha_attrShow_str"..i,{getlocal("mecha_upgrade_attackType"..mechaVoApi:getMechaSpType(mechaId))})
            local wordLb = G_addWrapLb(nameBg, ccp(G_getPx(powerLb),posY), wordStr, G_getLS(19,16), 180, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
            local curValue = attrValue[i]
            local valuePosX = G_getPx(wordLb)+G_getW(wordLb)+10
            local curAttLb = G_addWrapLb(nameBg, ccp(valuePosX,G_getPy(wordLb)-G_getH(wordLb)/2), curValue, G_getLS(19,16), self.dialogWidth-5-valuePosX, {fColor=G_ColorEquipGreen,anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
            posY = posY - G_getH(wordLb) - (G_isIOS()==true and 20 or 10)
        end
    else
        if G_isNull(self.mechaLayer[self.selectIdx]) == false then
            self.mechaLayer[self.selectIdx]:setPositionX(0)
            self.mechaLayer[self.selectIdx]:setVisible(true)
        end
    end
end

function mechaFightSelectSD:getSelectMechaId()
    if self.mechaList then
        return self.mechaList[self.selectIdx]
    end
end



