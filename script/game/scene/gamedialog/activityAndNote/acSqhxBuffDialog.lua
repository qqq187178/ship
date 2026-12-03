acSqhxBuffDialog={

}

function acSqhxBuffDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acSqhxBuffDialog:init(layerNum)
 self.layerNum=layerNum
 -- base:setWait()
    isfullScreen=true

   local size=CCSizeMake(500,350)

    self.isTouch=false
    self.isUseAmi=true
    if layerNum then
        self.layerNum=layerNum
    else
        self.layerNum=4
    end
    local rect=size
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        PlayEffect(audioCfg.mouseClick)    
        self:close()
    end

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0.5,0.5))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(size.width*0.5,size.height*0.5))
    self.bgLayer:addChild(blackBkg)


    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
    bkg:setContentSize(size)
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(size.width*0.5,size.height*0.5))
    self.bgLayer:addChild(bkg,2)

    -- local closeBtnItem=GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",close,nil,nil,nil)
    -- closeBtnItem:setAnchorPoint(ccp(0,1))    
    -- local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    -- closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    -- dialogBg:addChild(closeBtn)

    local titleLb=GetTTFLabel(getlocal("gainInformation"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-12))
    dialogBg:addChild(titleLb,3)
  -- titleLb:setColor(G_mainTitleColor)


    local buygems=playerVoApi:getBuygems()
    if buygems==0 then
        self.isFirstRecharge=true
    elseif buygems>0 then
        self.isFirstRecharge=false
    end

    self.bgLayer:setPosition(getCenterPoint(sceneGame))

    if base.sqhxBuff and base.sqhxBuff[1] then
        local buffLb=G_addWrapLb(self.bgLayer, ccp(size.width*0.5,G_getH(self.bgLayer)-60), G_getHxBuffName(base.sqhxBuff[1]), G_getLS(25,20), 380, {anchorCcp=ccp(0.5,1), lbType="center", childNum=5})
        
        local lastTime=base.sqhxBuff[2]-base.serverTime
        self.lastTimeLb=G_addLb(buffLb, ccp(G_getW(buffLb)*0.5,-5), GetTimeStr(lastTime) , G_getLS(25,20), {anchorCcp=ccp(0.5,1), childNum=5})
    end

    local worldBuff = base:getWorldBuff()
    for k, v in pairs(worldBuff) do
        local buffLb=G_addWrapLb(self.bgLayer, ccp(size.width*0.5,G_getH(self.bgLayer)/2-10), G_getHxBuffName(v.id), G_getLS(25,20), 380, {anchorCcp=ccp(0.5,1), lbType="center", childNum=5})
        
        local lastTime=v.et-base.serverTime
        self.lastTimeLb2=G_addLb(buffLb, ccp(G_getW(buffLb)*0.5,-5), GetTimeStr(lastTime) , G_getLS(25,20), {anchorCcp=ccp(0.5,1), childNum=5})
    end

    -- self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
    sceneGame:addChild(self.bgLayer,self.layerNum)

    -- self:show()
end

function acSqhxBuffDialog:tick()
    local worldBuff = base:getWorldBuff()
    if self and self.bgLayer and self.lastTimeLb and base.sqhxBuff[2] then
        local lastTime=base.sqhxBuff[2]-base.serverTime
        if lastTime<=0 then
            self:close()
        else
            self.lastTimeLb:setString(GetTimeStr(lastTime))
        end
    end
    if self and self.bgLayer and self.lastTimeLb2 and worldBuff[1].et then
        local lastTime=worldBuff[1].et-base.serverTime
        if lastTime<=0 then
            self:close()
        else
            self.lastTimeLb2:setString(GetTimeStr(lastTime))
        end
    end
end

function acSqhxBuffDialog:close()
    if self.lastTimeLb then
        self.lastTimeLb:removeFromParentAndCleanup(true)
        self.lastTimeLb=nil
    end
    if self.lastTimeLb2 then
        self.lastTimeLb2:removeFromParentAndCleanup(true)
        self.lastTimeLb2=nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end

-- function acSqhxBuffDialog:show()
--    local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
--    local function callBack()
        
--    end
--    -- base.allShowedCommonDialog=base.allShowedCommonDialog+1
--    -- table.insert(base.commonDialogOpened_WeakTb,self)
--    local callFunc=CCCallFunc:create(callBack)
--    local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
--    self.bgLayer:runAction(seq)
-- end

function acSqhxBuffDialog:dispose()
end
