seaDrillWarBuyLifeDialog = smallDialog:new()

function seaDrillWarBuyLifeDialog:new(price,cb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.price = price
    self.cb = cb
    return nc
end

function seaDrillWarBuyLifeDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("buy"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addScale9Sp(self.bgLayer,ccp(270,120),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(535,self.bgSize.height-175),{anchorCcp=ccp(0.5,0)})
    G_addWrapLb(self.bgLayer,ccp(270,230),getlocal("seaDrillWar_buyLifeDesc",{self.price}),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    G_addLb(self.bgLayer,ccp(270,100),getlocal("arena_numLeft",{(seaDrillWarVoApi:getCfg("buyLimit") - seaDrillWarVoApi:getData("curBuyTimes")).."/"..seaDrillWarVoApi:getCfg("buyLimit")}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local buyFunc = function()
        local cb1 = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                playerVoApi:setGems(playerVoApi:getGems() - self.price)
                eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                if self.cb then
                    self.cb()
                end
                self:close()
            end
        end
        socketHelper:seaDrillWar_buy(cb1,self.price)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(160,50),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})

    G_addBtn(self.bgLayer,self.layerNum,ccp(380,50),getlocal("cancel"),"newUI_btn4.png","newUI_btn4.png",nilFunc,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end