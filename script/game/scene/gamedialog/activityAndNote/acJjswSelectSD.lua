
-- jjsw 排兵布阵选择机甲小界面
acJjswSelectSD=newSmallDialog:new()

function acJjswSelectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectIdx = 1
    nc.mechaLayer = {}
    nc.jpgList = {}
    nc.sid = nil
    nc.setBtn = nil
    nc.cancelBtn = nil
    return nc
end

function acJjswSelectSD:dispose()

    for k,v in pairs(self.jpgList) do
        G_rj(v)
    end

end

function acJjswSelectSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end

    if params.selectId then
        self.sid = params.selectId
    end
end

function acJjswSelectSD:initContent()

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

function acJjswSelectSD:initLayer()
    local cellWidth = 140
    local cellHeight = 80
    self.mechaList = mechaVoApi:getAllFightMecha()
    local cellNum = #self.mechaList
    local btnItemTb = {}

    local vo = acJjswVoApi:getAcVo()

    for i=1,cellNum do
        local mechaId = self.mechaList[i]
        if acJjswVoApi:isUsed(mechaId)==false or self.sid==mechaId then
            self.selectIdx = i
        end
    end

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
                if checkTvScroll()==false then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                self.selectIdx = cellIdx
                self:refreshMechaInfo()
            end

            local status = mechaVoApi:getMechaStatus(mechaId)

            -- 已经出征
            if acJjswVoApi:isUsed(mechaId) and self.sid~=mechaId then
                btnItem = GetButtonItem4("mecha_fight_cell1.png","mecha_fight_cell1.png","mecha_fight_icon_"..mechaId..".png",clickHandler)
                btnItem:setPosition(cellWidth/2,cellHeight/2)
                btnItemTb[cellIdx] = btnItem

                -- local sp1 = GraySprite:createWithSpriteFrameName("mecha_fight_cell1.png")
                -- sp1:setPosition(cellWidth/2,cellHeight/2)
                -- cell:addChild(sp1, 1)
                -- local sp2 = GraySprite:createWithSpriteFrameName("mecha_fight_icon_"..mechaId..".png")
                -- sp2:setPosition(cellWidth/2,cellHeight/2)
                -- cell:addChild(sp2, 2)

                btnItem:setEnabled(false)
                G_addSp(btnItem, ccp(42,49), "mecha_fight_outFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
            else
                btnItem = GetButtonItem4("mecha_fight_cell1.png","mecha_fight_cell2.png","mecha_fight_icon_"..mechaId..".png",clickHandler)
                btnItem:setPosition(cellWidth/2,cellHeight/2)
                btnItemTb[cellIdx] = btnItem

                if self.selectIdx==cellIdx then
                    btnItem:setEnabled(false)
                else
                    btnItem:setEnabled(true)
                end

                -- 当前选择的
                if self.sid==mechaId then
                    G_addSp(btnItem, ccp(99,6), "mecha_fight_selectFlag.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5})
                end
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

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local mechaId = self:getSelectMechaId()
        local cb = self.operateCallBack
        self:close()
        cb(mechaId)
    end
    self.setBtn = G_addBtn(self.contentBg, self.layerNum, ccp(self.dialogWidth/2, 40), getlocal("heroMiniSter_lb13"), "newUI_btn5.png","newUI_btn5.png", clickHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6})
    self.setBtn:setEnabled(false)
    self.setBtn:setVisible(false)

    local function clickHandler2()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cb = self.operateCallBack
        self:close()
        cb(0)
    end
    self.cancelBtn = G_addBtn(self.contentBg, self.layerNum, ccp(self.dialogWidth/2, 40), getlocal("alienArms_branchOperate3"), "newUI_btn5.png","newUI_btn5.png", clickHandler2, {anchorCcp=ccp(0.5,0.5), touchNum=6})
    self.cancelBtn:setEnabled(false)
    self.cancelBtn:setVisible(false)


    self:refreshMechaInfo()
end

function acJjswSelectSD:refreshMechaInfo()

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

    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
print("sldjfdlsfj....", self.setBtn, self.selectIdx, self.sid, self.mechaList[self.selectIdx])
    if self.setBtn then
        local mechaId = self.mechaList[self.selectIdx]
        if self.sid==mechaId then
            self.setBtn:setVisible(false)
            self.setBtn:setEnabled(false)
            self.cancelBtn:setVisible(true)
            self.cancelBtn:setEnabled(true)
        else
            self.setBtn:setVisible(true)
            self.setBtn:setEnabled(true)
            self.cancelBtn:setVisible(false)
            self.cancelBtn:setEnabled(false)
        end
    end
end

function acJjswSelectSD:getSelectMechaId()
    if self.mechaList then
        return self.mechaList[self.selectIdx]
    end
end



