useMedalBoxDialog=smallDialog:new()

function useMedalBoxDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.curSelectNum=0
	return nc
end

function useMedalBoxDialog:showBuyPanel()
    local tipStr=""
    local sd,td,tw,th=G_showNewDialog(self.layerNum, CCSizeMake(600, 350))
    local onePrice=badgeCfg.keyList[self.keyId].keysPrice
    local costNum=self.buyNum*onePrice

    local function sureHandler()
        sd:close()
        if self.curSelectNum<1 then
            return
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data then
                G_dadian2("siren_open_"..self.sid,self.curSelectNum)
                if costNum>0 then
                    G_dadian2("siren_openCost"..self.sid,costNum)
                    playerVoApi:setGems(playerVoApi:getGems()-costNum)
                end
                FormatItem2(sData.data.reward, true, true)
                if self.callFun then
                    self.callFun()
                end
            end
        end

        local function gemFun()
            socketHelper:siren_box(self.sid,self.curSelectNum,realSwitchSubTab)
        end
        
        if self.buyNum<1 then
            gemFun()
        else
            G_checkGem(costNum,getlocal("ac_jhxg_lb4",{costNum}),self.layerNum,gemFun)
        end
    end
    local function cancelHandler()
        sd:close()
    end

    if self.buyNum<1 then
        tipStr=getlocal("ac_siren_shoRd_lb10",{self.curSelectNum, self.boxItem.name})
    else
        tipStr=getlocal("ac_siren_shoRd_lb11",{self.curSelectNum, self.boxItem.name, self.buyNum, self.keyItem.name, costNum})
    end
    G_addWrapLb(td, ccp(tw*0.5,180), tipStr, 22, tw-30, {anchorCcp=ccp(0.5,0.5),lbType="center"})
    G_addBtn(td, self.layerNum, ccp(tw*0.25,10), getlocal("confirm"), "BtnOkSmall.png","BtnOkSmall_Down.png", sureHandler, {anchorCcp=ccp(0.5,0)})
    G_addBtn(td, self.layerNum, ccp(tw*0.75,10), getlocal("cancel"), "BtnOkSmall.png","BtnOkSmall_Down.png", cancelHandler, {anchorCcp=ccp(0.5,0)})
end

function useMedalBoxDialog:init(layerNum, pid, callFun)
	local strHeight2 = G_getLS(40,25)
	self.layerNum=layerNum
    self.callFun=callFun

	self.isTouch=true
    self.isUseAmi=true

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
	self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(600,550)
	self.bgLayer:setContentSize(self.bgSize)
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)
	
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	local bkg3 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_bkg.png",CCRect(1,1,1,1),function () end)
    bkg3:setContentSize(CCSizeMake(self.bgSize.width-10,self.bgSize.height-60-280))
    bkg3:setAnchorPoint(ccp(0,0))
    bkg3:setPosition(5,280)
    self.bgLayer:addChild(bkg3)

    local itemSy=self.bgSize.height-160
    local sid=string.sub(pid,4)
    self.sid=sid
    self.keyId="key"..sid
    pid="box"..sid
    local item = medalVoApi:getPropItemFormat2(pid)
    local boxItem=FormatItem(item)
    local rd=boxItem[1]
    self.boxItem=rd
    G_addItem(self.bgLayer, self.layerNum, ccp(20,itemSy), 120, rd)
    G_addWrapLb(self.bgLayer, ccp(150, itemSy), getlocal(rd.desc), 22, 420)
    
    local function sureHandler()
        if self.curSelectNum>0 then
            self:showBuyPanel()
            self:close()
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),30)
        end
    end
    G_addBtn(self.bgLayer, layerNum, ccp(self.bgSize.width*0.5,10), getlocal("confirm"), "BtnOkSmall.png","BtnOkSmall_Down.png", sureHandler, {anchorCcp=ccp(0.5,0)})

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    local item = medalVoApi:getPropItemFormat2(self.keyId)
    item = FormatItem(item)
    self.keyItem=item[1]
    function callfun(numTb)
        self.maxKeyNum=numTb[1]

        function callfun2(numTb)
            self:initSlider(numTb[1])
        end
        G_getModuleNumByItemId(boxItem,callfun2)
    end
    G_getModuleNumByItemId(item,callfun)

	return self.bgLayer
end

function useMedalBoxDialog:initSlider(maxNum)
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.hasLb then
            self.curSelectNum=count
            self:resetLb(count,maxNum)
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(0);
    slider:setMaximumValue( maxNum );
    slider:setValue(0);
    slider:setPosition(ccp(self.bgSize.width*0.5,160))
    self.bgLayer:addChild(slider,2)
    self.slider=slider

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-15,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-5);
    self.minusSp=minusSp

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+15,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-5);
    self.addSp=addSp

    local hasLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{0,maxNum}), G_getLS(25,18))
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(self.bgSize.width*0.5-20,slider:getPositionY()+50)
    self.bgLayer:addChild(hasLb)
    self.hasLb=hasLb

    local item = medalVoApi:getPropItemFormat2(self.keyId)
    item = FormatItem(item)[1]
    self.keySp=G_addSp(self.bgLayer, ccp(200,110), item.pic, {anchorCcp=ccp(0,0.5), scale=0.35})
    self.keyLb=G_addLb(self.bgLayer, ccp(self.keySp:getPositionX()+40, self.keySp:getPositionY()), "0/0", 25, {anchorCcp=ccp(0,0.5)})
    self.goldSp=G_addSp(self.bgLayer, ccp(self.keyLb:getPositionX()+self.keyLb:getContentSize().width+50, self.keySp:getPositionY()), "IconGold.png", {anchorCcp=ccp(0,0.5)})
    self.goldLb=G_addLb(self.bgLayer, ccp(self.goldSp:getPositionX()+self.goldSp:getContentSize().width, self.goldSp:getPositionY()), "0", 25, {anchorCcp=ccp(0,0.5), scale=1.2})

end

function useMedalBoxDialog:resetLb(count, maxNum)
    self.hasLb:setString(getlocal("ac_redbagback_lb3",{count,maxNum}))
    self.keyLb:setString(count.."/"..self.maxKeyNum)
    self.goldSp:setPosition(ccp(self.keyLb:getPositionX()+self.keyLb:getContentSize().width+50, self.keySp:getPositionY()))
    self.goldLb:setPosition(ccp(self.goldSp:getPositionX()+self.goldSp:getContentSize().width, self.goldSp:getPositionY()))
    self.buyNum=math.max(count-self.maxKeyNum, 0)
    if self.buyNum>0 then
        local onePrice=badgeCfg.keyList[self.keyId].keysPrice
        self.keyLb:setColor(G_ColorRed)
        self.goldLb:setString(self.buyNum*onePrice)
    else
        self.keyLb:setColor(G_attributeColor)
        self.goldLb:setString("0")
    end
end

function useMedalBoxDialog:dispose()
end