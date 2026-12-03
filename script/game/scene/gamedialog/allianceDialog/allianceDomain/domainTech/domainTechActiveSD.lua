
-- 海域科技 个人科技 主动科技激活
domainTechActiveSD=smallDialog:new()
function domainTechActiveSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 350

    return nc
end

function domainTechActiveSD:dispose()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

end

function domainTechActiveSD:init(layerNum,parent,techKey)

    self.layerNum=layerNum
    self.parent = parent
    self.techKey = techKey
        
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        if self.upgradeFlag==true then
            if self.parent and self.parent.refreshContent then
                self.parent:refreshContent()
            end
        end
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(domainTechVoApi:getTechNameStr(self.techKey),G_getLS(22,18))
    titleLb:setColor(ccc3(183,247,255))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:initContent()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    base:addNeedRefresh(self)
end

function domainTechActiveSD:initContent()

    self.pauseTick = true

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-90-50))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local techLv = domainTechVoApi:getTechLevel(self.techKey)
    local techCfg = domainTechVoApi:getTechCfg(self.techKey)

    local iconSp = domainTechVoApi:getIconSp(self.techKey,nil,true)
    iconSp:setAnchorPoint(ccp(0,1))
    iconSp:setPosition(20,bgHeight-40)
    self.blackBg:addChild(iconSp)

    local levelLb = GetTTFLabel(G_LV()..techLv,G_getLS(20,16))
    levelLb:setAnchorPoint(ccp(0.5,1))
    levelLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2,iconSp:getPositionY()-iconSp:getContentSize().height-10)
    self.blackBg:addChild(levelLb)

    local techDescLb = GetTTFLabelWrap(domainTechVoApi:getTechDescStr(self.techKey,techLv),G_getLS(20,16),CCSizeMake(bgWidth-(iconSp:getPositionX()+iconSp:getContentSize().width+20),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    techDescLb:setAnchorPoint(ccp(0,1))
    techDescLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width+10,iconSp:getPositionY())
    self.blackBg:addChild(techDescLb)

    local cdLeftTime,cdStatus,cdTotalTime = domainTechVoApi:getTechCdTime(self.techKey)
    if cdLeftTime>0 then
        self.leftTimeLb = GetTTFLabelWrap(getlocal("domainTech_cdTime"..cdStatus,{GetTimeStrForFleetSlot(cdLeftTime)}),G_getLS(20,16),CCSizeMake(techDescLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        self.leftTimeLb:setAnchorPoint(ccp(0,0))
        self.leftTimeLb:setPosition(techDescLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height)
        self.blackBg:addChild(self.leftTimeLb)

        if cdStatus==1 then
            G_addRectFlicker(iconSp,1.37,1.37)
            self.leftTimeLb:setColor(G_ColorEquipGreen)
        else
            G_addIconCdAction(iconSp,cdLeftTime,cdTotalTime)
        end
    else
        local effectUpgradeLb = GetTTFLabelWrap(getlocal("domainTech_cdTime2",{GetTimeStr(domainTechVoApi:getPersonTechCdTime(self.techKey))}),G_getLS(20,16),CCSizeMake(techDescLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        effectUpgradeLb:setAnchorPoint(ccp(0,0))
        effectUpgradeLb:setPosition(techDescLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height)
        effectUpgradeLb:setColor(G_subTitleColor)
        self.blackBg:addChild(effectUpgradeLb)
    end

    local function operateHandler()
        PlayEffect(audioCfg.mouseClick)
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.upgradeFlag = true
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                self:initContent()
            end
        end
        socketHelper:domainTechPersonActive(requestCallBack,self.techKey)
    end
    local operateItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png",operateHandler,11,getlocal("use"),G_getLS(22,16))
    operateItem:setAnchorPoint(ccp(0.5,1))
    operateItem:setPosition(bgWidth/2, -20)
    if cdLeftTime==nil or cdLeftTime<=0 then
    else
        operateItem:setEnabled(false)
    end

    local operateMenu = CCMenu:createWithItem(operateItem)
    operateMenu:setPosition(0,0)
    operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.blackBg:addChild(operateMenu)

    self.pauseTick = nil
end

function domainTechActiveSD:tick()
    if self.pauseTick==true then
        do return end
    end
    if self.leftTimeLb then
        local cdLeftTime,cdStatus = domainTechVoApi:getTechCdTime(self.techKey)
        if cdLeftTime==nil or cdLeftTime<0 then
            self:initContent()
            do return end
        else
            self.leftTimeLb:setString(getlocal("domainTech_cdTime"..cdStatus,{GetTimeStrForFleetSlot(cdLeftTime)}))
        end
    end
end


