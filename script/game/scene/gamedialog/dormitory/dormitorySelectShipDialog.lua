dormitorySelectShipDialog = smallDialog:new()

function dormitorySelectShipDialog:new(kid,quality,troops,enough)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.kid = kid
    self.quality = quality
    self.troops = troops
    self.enough = enough

    return nc
end

function dormitorySelectShipDialog:init(layerNum,dialogSize,acDialog)
    base:addNeedRefresh(self)
    self.layerNum = layerNum
    self.acDialog = acDialog

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_dispatch"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("dormitory_cha.png","dormitory_cha.png","dormitory_cha.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    G_addWrapLb(self.bgLayer,ccp(270,370),getlocal("dormitory_chooseShip"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    G_addScale9Sp(self.bgLayer,ccp(270,240),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,180),{anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addSp(self.bgLayer,ccp(270,330),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(270,330),getlocal("newUI_troops_tab1"),20,{anchorCcp=ccp(0.5,1)})

    self.shipNode = CCNode:create()
    self.shipNode:setPosition(0,0)
    self.bgLayer:addChild(self.shipNode,2)

    self:addShip()

    local chooseTime = dormitoryVoApi:getChooseTime()
    self.curLastTime = dormitoryVoApi:getChooseCd()-(base.serverTime-chooseTime)
    self.timeLb = G_addLb(self.bgLayer,ccp(140,120),"",18,{anchorCcp=ccp(0.5,0.5)})
    if chooseTime > 0 and self.curLastTime > 0 then
        self.timeLb:setString(dormitoryVoApi:formatTime(self.curLastTime))
    end

    local cb1 = function()
        local chooseTime = dormitoryVoApi:getChooseTime()
        self.curLastTime = dormitoryVoApi:getChooseCd()-(base.serverTime-chooseTime)
        if self.curLastTime > 0 then
            G_showTipsDialog(getlocal("dormitory_djsqjbnsx"))
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                self.troops = dormitoryVoApi:getTroops(self.kid)
                self.enough = dormitoryVoApi:getEnough(self.kid)
                self:addShip()
                local chooseTime = dormitoryVoApi:getChooseTime()
                self.curLastTime = dormitoryVoApi:getChooseCd()-(base.serverTime-chooseTime)
                self.timeLb:setString(dormitoryVoApi:formatTime(self.curLastTime))
            end
        end
        socketHelper:dormitory_choose(self.kid,self.quality,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(140,80),getlocal("dailyTaskFlush"),"newUI_btn4.png","newUI_btn4.png",cb1,{anchorCcp=ccp(0.5,0.5)})

    local cb2 = function()
        if not self.enough then
            G_showTipsDialog(getlocal("peakArena_buffPrompt2"))
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                if self.acDialog and self.acDialog.refreshLayer then
                    self.acDialog:refreshLayer()
                end
                self:close()
            end
        end
        socketHelper:dormitory_dispatch(self.kid,self.quality,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(420,80),getlocal("dormitory_dispatch"),"newUI_btn5.png","newUI_btn5.png",cb2,{anchorCcp=ccp(0.5,0.5)})
    
    return self.dialogLayer
end

function dormitorySelectShipDialog:addShip()
    self.shipNode:removeAllChildrenWithCleanup(true)
    local len = 0
    for k,v in pairs(self.troops) do
        len = len + 1
    end
    local shipInitX = 270-50*(len-1)
    for k,v in pairs(self.troops) do
        local shipKey = string.sub(k,8,-1)
        local item = {o={}}
        item.o[""..shipKey] = v
        G_addItem(self.shipNode,self.layerNum,ccp(shipInitX,240),80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5)})
        local allTank = tankVoApi:getAllTanks()
        local curHave
        if allTank[tonumber(RemoveFirstChar(shipKey))] == nil then
            curHave = 0
        else
            curHave = allTank[tonumber(RemoveFirstChar(shipKey))][1]
        end
        local need = v
        if curHave > need then
            curHave = need
        end
        G_addLb(self.shipNode,ccp(shipInitX,180),curHave.."/"..need,18,{anchorCcp=ccp(0.5,0.5),fColor = curHave < need and G_ColorRed or G_ColorGreenNew})
        shipInitX = shipInitX+100
    end
end

function dormitorySelectShipDialog:tick()
    if self.curLastTime and self.curLastTime > 0 then
        self.curLastTime = self.curLastTime - 1
        self.timeLb:setString(dormitoryVoApi:formatTime(self.curLastTime))
        if self.curLastTime <= 0 then
            self.timeLb:setString("")
        end
    end
end