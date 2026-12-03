-- 伟大航线 随机事件 
greatRouteRandEventSmallDialog=smallDialog:new()
function greatRouteRandEventSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function greatRouteRandEventSmallDialog:init(layerNum,parent,eventData)

    self.layerNum = layerNum
    self.parent = parent
    self.dialogWidth = 530
    self.dialogHeight = 500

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

    local titleLb=GetTTFLabel(getlocal("greatRoute_explore_ok"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local eventCfg = greatRouteCfg.buff[eventData.id]
    if eventCfg then

        local eventDescLb=GetTTFLabelWrap(getlocal("greatRoute_island_event_"..eventCfg.type),G_t5,CCSizeMake(self.dialogWidth-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        eventDescLb:setAnchorPoint(ccp(0,1))
        eventDescLb:setPosition(20,self.dialogHeight-80)
        dialogBg:addChild(eventDescLb)

        local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        blackBg:setContentSize(CCSize(self.dialogWidth-4,eventDescLb:getPositionY()-eventDescLb:getContentSize().height-35-100))
        blackBg:setAnchorPoint(ccp(0.5,0))
        blackBg:setPosition(ccp(self.dialogWidth/2,100))
        dialogBg:addChild(blackBg)

        local bgWidth = blackBg:getContentSize().width
        local bgHeight = blackBg:getContentSize().height

        local posX = 100
        local posY = bgHeight - 20
        if eventCfg.type==1 or eventCfg.type==2 then
            for k,v in pairs(eventCfg.attType) do
                local buffNameLb=GetTTFLabelWrap(getlocal(buffEffectCfg[v].name)..":",G_t4,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                buffNameLb:setAnchorPoint(ccp(0,1))
                buffNameLb:setPosition(posX,posY)
                blackBg:addChild(buffNameLb)

                local buffValueLb=GetTTFLabelWrap("+"..(eventCfg.att[k]*100).."%",G_t5,CCSizeMake(bgWidth-40-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                buffValueLb:setAnchorPoint(ccp(0,0.5))
                buffValueLb:setPosition(buffNameLb:getPositionX()+buffNameLb:getContentSize().width+5,buffNameLb:getPositionY()-buffNameLb:getContentSize().height/2)
                blackBg:addChild(buffValueLb)

                posY = buffNameLb:getPositionY()-buffNameLb:getContentSize().height - 20
            end
        elseif eventCfg.type==3 then
            for k=1,2 do

                local buffNameLb=GetTTFLabelWrap(getlocal("greatRoute_eventAddPoint"..k)..":",G_t4,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                buffNameLb:setAnchorPoint(ccp(0,1))
                buffNameLb:setPosition(posX,posY)
                blackBg:addChild(buffNameLb)

                local buffValueLb=GetTTFLabelWrap("+"..eventData.params[k],G_t5,CCSizeMake(bgWidth-40-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                buffValueLb:setAnchorPoint(ccp(0,0.5))
                buffValueLb:setPosition(buffNameLb:getPositionX()+buffNameLb:getContentSize().width+5,buffNameLb:getPositionY()-buffNameLb:getContentSize().height/2)
                blackBg:addChild(buffValueLb)

                posY = buffNameLb:getPositionY()-buffNameLb:getContentSize().height - 20
            end
        elseif eventCfg.type==4 then
            local buffNameLb=GetTTFLabelWrap(getlocal("greatRoute_step_point")..":",G_t4,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            buffNameLb:setAnchorPoint(ccp(0,1))
            buffNameLb:setPosition(posX,posY)
            blackBg:addChild(buffNameLb)

            local buffValueLb=GetTTFLabelWrap("+"..eventData.params[1],G_t5,CCSizeMake(bgWidth-40-130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            buffValueLb:setAnchorPoint(ccp(0,0.5))
            buffValueLb:setPosition(buffNameLb:getPositionX()+buffNameLb:getContentSize().width+5,buffNameLb:getPositionY()-buffNameLb:getContentSize().height/2)
            blackBg:addChild(buffValueLb)
        else
            local noRewardLb=GetTTFLabelWrap(getlocal("greatRoute_eventNoReward"),G_t4,CCSizeMake(bgWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noRewardLb:setAnchorPoint(ccp(0.5,0.5))
            noRewardLb:setPosition(bgWidth/2,bgHeight/2)
            blackBg:addChild(noRewardLb)
        end
    end

    local function confirm()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local confirmItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",confirm,nil,getlocal("confirm"),27)
    confirmItem:setAnchorPoint(ccp(0.5,0.5))
    confirmItem:setScale(0.7)
    confirmItem:setPosition(self.dialogWidth/2,45)

    local btnMenu=CCMenu:createWithItem(confirmItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
        
    base:addNeedRefresh(self)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function greatRouteRandEventSmallDialog:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end




