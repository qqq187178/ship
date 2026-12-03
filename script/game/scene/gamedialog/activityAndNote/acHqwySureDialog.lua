acHqwySureDialog = smallDialog:new()

function acHqwySureDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acHqwySureDialog:init(layerNum,callback,rdTb)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.rdTb=rdTb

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

    local thisH = self.bgLayer:getContentSize().height - 40
    local thisW = self.bgLayer:getContentSize().width

    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setPosition(0,-15)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(thisW-closeBtnItem:getContentSize().width,thisH))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_hqwy_lab7"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local vo=acHqwyVoApi:getAcVo()
    local cfg=vo.acCfg

    local descLb = GetTTFLabelWrap(getlocal("ac_hqwy_lab9",{cfg.pointNum}),20,CCSizeMake(thisW-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0,0.5))
    descLb:setPosition(30,thisH-80)
    self.bgLayer:addChild(descLb)

    local sx=G_getCenterSx(thisW,80,#rdTb,20)
    for k,v in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v, 80, true, self.layerNum, nil,nil,nil,nil,nil,true)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0.5, 0))
        icon:setPosition(sx+(k-1)*90,135)
        self.bgLayer:addChild(icon)
    end

    local function sureFun()
        if self.callback then
            self.callback()
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("confirm"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,10))
    self.bgLayer:addChild(btn2)
    
end

