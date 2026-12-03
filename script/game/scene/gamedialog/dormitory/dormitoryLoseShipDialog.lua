dormitoryLoseShipDialog = smallDialog:new()

function dormitoryLoseShipDialog:new(kid,ship,reward)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.kid = kid
    self.ship = ship
    self.reward = reward
    return nc
end

function dormitoryLoseShipDialog:init(layerNum,dialogSize,acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_dispatchResult"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-4))
    dialogBg:addChild(closeBtn)

    G_addWrapLb(self.bgLayer,ccp(270,480),getlocal("dormitory_loseShipDesc"),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=G_ColorBlue})

    G_addScale9Sp(self.bgLayer,ccp(270,360),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,160),{anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addSp(self.bgLayer,ccp(270,440),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(270,440),getlocal("dormitory_loseShip"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})

    local len=0
    for k,v in pairs(self.ship) do
        len = len + 1
    end
    local shipInitX = 270-50*(len-1)
    for k,v in pairs(self.ship) do
        local shipKey = string.sub(k,8,-1)
        local item = {o={}}
        item.o[""..shipKey] = v
        G_addItem(self.bgLayer,self.layerNum,ccp(shipInitX,360),80,FormatItem(item)[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        shipInitX = shipInitX+100
    end

    G_addScale9Sp(self.bgLayer,ccp(270,180),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,160),{anchorCcp=ccp(0.5,0.5),childNum=1})
    G_addSp(self.bgLayer,ccp(270,260),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(270,260),getlocal("activity_wheelFortune4_reward"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})

    local len1 = 0
    G_dayin(self.reward)
    local r = FormatItem(self.reward)
    for k,v in pairs(r) do
        len1 = len1 + 1
    end
    local rewardInitX = 270-50*(len1-1)
    for k,v in pairs(r) do
        G_addItem(self.bgLayer,self.layerNum,ccp(rewardInitX,180),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        rewardInitX = rewardInitX+100
    end

    local getReward = function()
        if dormitoryVoApi:checkFurnLimit() == false then
            G_showTipsDialog(getlocal("dormitory_limit"))
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end

                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                if self.acDialog.mainDialog then
                    self.acDialog.mainDialog.redPoint:setVisible(false)
                end

                local state = dormitoryVoApi:getDispatchState()
                self.acDialog.curLvList = {1,1,1,1}
                for i=1,4,1 do
                    self.acDialog.curLvList[i] = state["k"..i].quality
                end
                if self.acDialog and self.acDialog.refreshLayer then
                    self.acDialog:refreshLayer()
                end
                self:close()
            end
        end
        socketHelper:dormitory_pqReward(self.kid,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("daily_scene_get"),"newUI_btn6.png","newUI_btn6.png",getReward,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end