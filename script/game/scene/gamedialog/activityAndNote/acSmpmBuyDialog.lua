acSmpmBuyDialog = smallDialog:new()

function acSmpmBuyDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acSmpmBuyDialog:init(layerNum,callback,maxNum,minNum,rd,hasMe)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 400)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_smpm_lb9"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local descLb = GetTTFLabelWrap(getlocal("ac_smpm_lb27"), G_getLS(22,18),CCSize(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(descLb)
    descLb:setPosition(visibleSizeWidth*0.5, 180)

    local maxLb = GetTTFLabelWrap(getlocal("ac_smpm_lb25",{maxNum}), G_getLS(22,18),CCSize(520,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    maxLb:setAnchorPoint(ccp(0.5, 0.5))
    maxLb:setPosition(ccp(visibleSizeWidth*0.5, 130))
    self.bgLayer:addChild(maxLb)
    maxLb:setColor(ccc3(77,192,255))

    local needStr=hasMe==true and "ac_smpm_lb37" or "ac_smpm_lb26"
    local needLb = GetTTFLabelWrap(getlocal(needStr,{minNum}), G_getLS(22,18),CCSize(520,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    needLb:setAnchorPoint(ccp(0.5, 0.5))
    needLb:setPosition(ccp(visibleSizeWidth*0.5, 100))
    self.bgLayer:addChild(needLb)
    needLb:setColor(ccc3(243,209,92))

    local rd=FormatItem(rd)[1]
    local rewardSp,scale=G_getItemIcon(rd,100,true,self.layerNum,nil,nil,nil,nil,nil,true)
    rewardSp:setAnchorPoint(ccp(0,0.5))
    rewardSp:setPosition(30,280)
    self.bgLayer:addChild(rewardSp)

    local itemNameLb = GetTTFLabelWrap(rd.name, G_getLS(22,18),CCSize(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    itemNameLb:setAnchorPoint(ccp(0, 0.5))
    itemNameLb:setPosition(rewardSp:getPositionX()+120,rewardSp:getPositionY()+30)
    self.bgLayer:addChild(itemNameLb)
    itemNameLb:setColor(ccc3(77,192,255))

    local itemDescLb = GetTTFLabelWrap(getlocal(rd.desc), G_getLS(22,18),CCSize(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    itemDescLb:setAnchorPoint(ccp(0, 0.5))
    itemDescLb:setPosition(itemNameLb:getPositionX(),rewardSp:getPositionY()-20)
    self.bgLayer:addChild(itemDescLb)

    local function sureFun()
        if self.callback then
            self.callback(self.curBuyNum)
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("ac_smpm_lb6"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    btnItem2:setScale(0.8)
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.75,10))
    self.bgLayer:addChild(btn2)

    local function cancelFun()
        self:close()
    end
    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",cancelFun,2,getlocal("cancel"),25)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    btnItem1:setScale(0.8)
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-22);
    btn1:setPosition(ccp(self.bgSize.width*0.25,10))
    self.bgLayer:addChild(btn1)
    
end
