acMmmyUseSD=newSmallDialog:new()

function acMmmyUseSD:new(pid)
	local nc = {
    }
    setmetatable(nc, self)
    self.cjList = {{},{},{},{},{}}
    -- self.dialogHeight = 720
    -- self.dialogWidth = 540
    nc.pid = pid

	self.__index=self
	return nc
end

function acMmmyUseSD:initContent()
	local vo = acMmmyVoApi:getAcVo()
    local cfg = acMmmyVoApi:getAcCfg()

    self.addTableViewForbidSp = true -- 增加屏蔽层

    local layerNum = self.layerNum
    local size = CCSizeMake(self.dialogWidth,self.dialogHeight)
    G_addSp(self.bgLayer,ccp(size.width/2,size.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})

    if self.pid then
        local num = vo[self.pid] or 0
        self.maxNum = num
        
        local tempTb = {mmmy={}}
        tempTb.mmmy[self.pid] = num
        local item = FormatItem(tempTb)[1]
        
        if item then
            local spY = size.height-110
            local sprite = G_addSp(self.bgLayer, ccp(size.width/2,spY), item.pic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

            local itemNum = GetTTFLabelWrap(getlocal("ownedPropNum",{item.num}),G_t5,CCSizeMake(490,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            itemNum:setAnchorPoint(ccp(0.5,1))
            itemNum:setPosition(size.width/2, spY - 60)
            self.bgLayer:addChild(itemNum)
            G_addSp(self.bgLayer, ccp(self.dialogWidth/2,spY - 100), "acMmmy_line.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

            local height=380
            self.useNum=1
            
            local function sliderTouch(handler,object)
                if newGuidMgr:isNewGuiding() == true then
                    do
                      return
                    end
                end
                
                local count = math.floor(object:getValue())
                self.useNum=count                
                if self.numLb then
                  self.numLb:setString(self.useNum)
                end
            end
            local spBg =CCSprite:createWithSpriteFrameName("acMmmy_proBkg2.png")
            local spPr =CCSprite:createWithSpriteFrameName("acMmmy_pro2.png")
            local spPr1 =CCSprite:createWithSpriteFrameName("acMmmy_pro3.png")
            local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
            -- slider:setScale(0.8)
            slider:setTouchPriority(-(layerNum-1)*20-3)
            slider:setIsSallow(true)
            slider:setMinimumValue(1)
            slider:setMaximumValue(self.maxNum)
            slider:setScaleX(1.2)
            slider:setValue(self.useNum)
            slider:setPosition(ccp(size.width/2,height))
            self.bgLayer:addChild(slider)


            local function resetSliderValue(valueNum)
              if valueNum and valueNum >= 0 then
                slider:setValue(valueNum)
              end
            end

            local function touchNumBg(object,name,tag)
                
            end

            local numBg = LuaCCSprite:createWithSpriteFrameName("acMmmy_lbBkg.png",touchNumBg)
            numBg:setAnchorPoint(ccp(0.5,0.5))
            numBg:setTouchPriority(-(layerNum-1)*20-4)
            numBg:setPosition(size.width/2,height+60)
            self.bgLayer:addChild(numBg)
            
            self.numLb=GetTTFLabel(math.floor(slider:getValue()),G_t5)
            self.numLb:setAnchorPoint(ccp(0.5,0.5))
            self.numLb:setPosition(size.width/2,height+60)
            self.bgLayer:addChild(self.numLb)
            
            local function touchAdd()
                if newGuidMgr:isNewGuiding() then --新手引导
                        do
                          return
                        end
                end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                slider:setValue(slider:getValue()+1);
            end
            
            local function touchMinus()
                if newGuidMgr:isNewGuiding() then --新手引导
                        do
                          return
                        end
                end
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                if slider:getValue()-1>0 then
                    slider:setValue(slider:getValue()-1);
                end
            end
            
            local addSp=LuaCCSprite:createWithSpriteFrameName("acMmmy_plusBtn.png",touchAdd)
            addSp:setPosition(ccp(size.width-80,height))
            self.bgLayer:addChild(addSp)
            addSp:setTouchPriority(-(layerNum-1)*20-3)
            
            local minusSp=LuaCCSprite:createWithSpriteFrameName("acMmmy_minBtn.png",touchMinus)
            minusSp:setPosition(ccp(80,height))
            self.bgLayer:addChild(minusSp)
            minusSp:setTouchPriority(-(layerNum-1)*20-3)

            local backBg =LuaCCScale9Sprite:createWithSpriteFrameName("acMmmy_show_cellbg.png",CCRect(14, 14, 1, 1),function()end)
            backBg:setContentSize(CCSizeMake(525, 185))
            backBg:setPosition(ccp(size.width / 2 , 240));
            self.bgLayer:addChild(backBg)

            local titlebg =LuaCCScale9Sprite:createWithSpriteFrameName("acMmmy_show_title.png",CCRect(32, 14, 1, 1),function()end)
            titlebg:setContentSize(CCSizeMake(350, 28))
            titlebg:setPosition(ccp(size.width / 2 , G_getH(backBg)));
            titlebg:setAnchorPoint(ccp(0.5,1))
            backBg:addChild(titlebg)

            G_addWrapLb(titlebg, getCenterPoint(titlebg), getlocal("acMmmy_lb16"), G_getLS(20,16), G_getW(titlebg)-40, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

            local rewardTb = FormatItem(cfg.boxList[self.pid].r)
            local itemW,itemS = 100,20
            local itemPosX,itemPosY = 525/2-(#rewardTb*itemW + (#rewardTb - 1)*itemS)/2,80
            for k, v in pairs(rewardTb) do
                G_addItem(backBg, self.layerNum, ccp(itemPosX,itemPosY), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
                itemPosX = itemPosX + itemW + itemS
            end

            local function useHandler(tag,object)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if self.useNum > 0 then
                    local function requestCallBack()
                        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb7"),28)
                        self:closeNew()
                    end
                    acMmmyVoApi:openbox(self.pid,self.useNum,requestCallBack)
                end
            end
            local btnStr=getlocal("activity_openyear_fd_open")
            local useItem=GetButtonItem("acMmmy_btn8.png","acMmmy_btn8.png","acMmmy_btn8.png",useHandler,2,btnStr,G_getLS(22,20))
            local useMenu=CCMenu:createWithItem(useItem)
            useMenu:setPosition(ccp(size.width/2,80))
            useMenu:setTouchPriority(-(layerNum-1)*20-5)
            self.bgLayer:addChild(useMenu)
        end
    end
end

function acMmmyUseSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
