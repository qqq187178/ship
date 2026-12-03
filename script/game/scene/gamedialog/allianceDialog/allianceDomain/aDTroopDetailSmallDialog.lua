-- 公海领地部队详情
aDTroopDetailSmallDialog=smallDialog:new()
function aDTroopDetailSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogWidth = 530
    self.dialogHeight = 650

    return nc
end

function aDTroopDetailSmallDialog:init(layerNum,troopData)

    self.layerNum=layerNum
    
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
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("fleet_slot_title"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local fleetPosX = 0
    local fleetPosY = 0
    for i=0,1 do
        if i==0 then
            fleetPosX = self.bgLayer:getContentSize().width/2 + 110
        elseif i==1 then
            fleetPosX = self.bgLayer:getContentSize().width/2 - 110
        end
        for j=0,2 do
            local tag=((j+1)+(i*3))
            fleetPosY=self.dialogHeight-50-80-(((tag-1)%3)*180+10)
            local troopVo = troopData[tag]
            if troopVo and troopVo[2] and troopVo[2]>0 then
                local slotId=tonumber(RemoveFirstChar(troopVo[1]))
                local fleetIcon = CCSprite:createWithSpriteFrameName(tankCfg[slotId].icon)
                fleetIcon:setPosition(fleetPosX,fleetPosY)
                fleetIcon:setScale(100/fleetIcon:getContentSize().height)
                dialogBg:addChild(fleetIcon)

                local str=(getlocal(tankCfg[slotId].name)).."("..tostring(troopVo[2])..")"
                local nameLb = GetTTFLabelWrap(str,fontSize,CCSizeMake(185,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5,1))
                nameLb:setPosition(ccp(fleetIcon:getContentSize().width/2,-10))
                nameLb:setScale(1/(100/fleetIcon:getContentSize().height))
                fleetIcon:addChild(nameLb)
            else
                local emptySp = CCSprite:createWithSpriteFrameName("BgEmptyTank.png")
                emptySp:setScale(100/emptySp:getContentSize().height)
                emptySp:setAnchorPoint(ccp(0.5,0.5))
                emptySp:setPosition(fleetPosX,fleetPosY)
                dialogBg:addChild(emptySp)
            end
        end
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
      
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function aDTroopDetailSmallDialog:dispose()
    
    self = nil
end




