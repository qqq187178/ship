-- 联合军演 创建房间 选择难度
unionDrillSelectDiffSD=newSmallDialog:new()
function unionDrillSelectDiffSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    return nc
end

function unionDrillSelectDiffSD:initOtherParams(params)
    if params then
        if params.selectCallBack then
            self.confirmCallBack=params.selectCallBack
        end
    end
end

function unionDrillSelectDiffSD:initContent()
    self.propList = unionDrillCfg.shop
    self.tvNum = math.ceil(#self.propList/4)

    self.selectDiff = 1
    self.cellWidth = self.conW
    self.cellHeight = 100
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW, self.conH-50-80),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setPosition(0,110)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local function confirmHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.confirmCallBack then
            self.confirmCallBack(self.selectDiff)
        end
        self:close()
    end
    local confirmItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",confirmHandler,nil,getlocal("createRole"),22)
    confirmItem:setAnchorPoint(ccp(0.5,0.5))
    confirmItem:setPosition(self.dialogWidth/2,50)

    local btnMenu = CCMenu:createWithItem(confirmItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(0,0)
    self.contentBg:addChild(btnMenu)
end

function unionDrillSelectDiffSD:refreshTv()
    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function unionDrillSelectDiffSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #unionDrillCfg.fight
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.conW,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local sidx = idx + 1
        local unlock,unlockStr = unionDrillVoApi:checkDiffUnlock(sidx)
        local checkBox
        local function clickHandler()
            PlayEffect(audioCfg.mouseClick)
            if unlock==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),unlockStr,28)
                do return end
            else
                self.selectDiff = sidx
                self:refreshTv()
            end
        end

        local cellBg=G_addScale9Sp(cell, ccp(5,0), "newUI_bkg9.png", CCRect(11, 11, 1, 1), CCSizeMake(self.conW-10, self.cellHeight-5), {anchorCcp=ccp(0, 0), childNum=1, touchNum=5, layerNum=self.layerNum, callFun=clickHandler})

        local cellBg2=G_addScale9Sp(cellBg, ccp(0,0), "unionDrill_cellBkg.png", CCRect(11, 11, 1, 1), CCSizeMake(self.conW-10, self.cellHeight-5), {anchorCcp=ccp(0, 0), childNum=0})

        local bgWidth = cellBg:getContentSize().width
        local bgHeight = cellBg:getContentSize().height

        checkBox=LuaCCSprite:createWithSpriteFrameName("common_select1.png",function()end)
        checkBox:setPosition(ccp(50,self.cellHeight/2))
        if sidx~=self.selectDiff then
            checkBox:setVisible(false)
            cellBg2:setVisible(false)
        else
            cellBg:setOpacity(1)
        end
        checkBox:setScale(1.15)
        cellBg:addChild(checkBox,2)

        local uncheckBox=LuaCCSprite:createWithSpriteFrameName("common_select2.png",function()end)
        uncheckBox:setPosition(checkBox:getPosition())
        uncheckBox:setScale(1.15)
        cellBg:addChild(uncheckBox,1)

        local signSp = CCSprite:createWithSpriteFrameName("unionDrill_taskDiff"..sidx..".png")
        signSp:setAnchorPoint(ccp(0,0.5))
        signSp:setPosition(checkBox:getPositionX()+checkBox:getContentSize().width/2+25,checkBox:getPositionY())
        signSp:setScale(50/signSp:getContentSize().height)
        cellBg:addChild(signSp)

        local fontVertical = kCCVerticalTextAlignmentCenter
        local anchorY = 0.5
        local posY = signSp:getPositionY()
        if unlockStr then
            fontVertical = kCCVerticalTextAlignmentTop
            anchorY = 1
            posY = bgHeight-G_getLS(20,10)
        end

        local diffLb = GetTTFLabelWrap(getlocal("unionDrill_diff"..sidx),G_getLS(22,18),CCSizeMake(330,0),kCCTextAlignmentLeft,fontVertical)
        diffLb:setAnchorPoint(ccp(0,anchorY))
        diffLb:setPosition(signSp:getPositionX()+signSp:getContentSize().width*signSp:getScale()+10,posY)
        diffLb:setColor(G_tenderPropColor[sidx]) 
        cellBg:addChild(diffLb)

        if unlockStr then
            local unlockLb = GetTTFLabelWrap("("..unlockStr..")",G_getLS(20,16),CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            unlockLb:setAnchorPoint(ccp(0,1))
            unlockLb:setPosition(diffLb:getPositionX(),diffLb:getPositionY()-diffLb:getContentSize().height-5)
            unlockLb:setColor(G_ColorRedFlower)
            cellBg:addChild(unlockLb)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function unionDrillSelectDiffSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
end




