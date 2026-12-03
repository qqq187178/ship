dormitoryGlssjDialog = smallDialog:new()

function dormitoryGlssjDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function dormitoryGlssjDialog:dispose()
    G_rj("public/dormitory/dormitory_bkg22.png")
end

function dormitoryGlssjDialog:init(layerNum,dialogSize,acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("dormitory_windowBg.png", CCRect(268, 50, 1, 1),function()end)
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

    local titleLb = GetTTFLabelWrap(getlocal("dormitory_glssj"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-22)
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

    G_addSp_noPlist(self.bgLayer,"public/dormitory/dormitory_bkg22.png",ccp(0,self.bgSize.height-40),{anchorCcp=ccp(0,1),childNum=0})
    
    local upLvReward = function()
        dormitoryVoApi:showRewardPreview(self.layerNum+1, CCSizeMake(560, 720),self)
    end

    self.rewardBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(600,535),"","dormitory_sjReward.png","dormitory_sjReward.png",upLvReward,{anchorCcp=ccp(0.5,0)})
    
    G_addScale9Sp(self.bgLayer,ccp(320,200),"dormitory_blackBg.png",CCRect(1,1,1,1),CCSizeMake(640,230),{anchorCcp=ccp(0.5,0.5),childNum=0})
    G_addSp(self.bgLayer,ccp(320,290),"dormitory_titleBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(320,290),getlocal("newUI_speed_lb13"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.msgNode = CCNode:create()
    self.msgNode:setPosition(0,0)
    self.bgLayer:addChild(self.msgNode)
    self:setLvUpMsg()

    local levelUp = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local items = FormatItem(dormitoryVoApi:getManageMent()[dormitoryVoApi:getManagerLv()+1].upProps)
                local useRes = {0,0,0,0,0,0}
                for k,v in pairs(items) do
                    if v.key == "r1" then
                        useRes[1] = v.num
                    end
                    if v.key == "r2" then
                        useRes[2] = v.num
                    end
                    if v.key == "r3" then
                        useRes[3] = v.num
                    end
                    if v.key == "r4" then
                        useRes[4] = v.num
                    end
                    if v.key == "gold" then
                        useRes[5] = v.num
                    end
                end
                playerVoApi:useResource(useRes[1],useRes[2],useRes[3],useRes[4],useRes[5],0)
                dormitoryVoApi:onRefreshData(sData.data.dormitory)
                dormitoryVoApi:addLvUpEffect(self.bgLayer,ccp(320,400))
                self.acDialog.mgdLb:setString(getlocal("dormitory_mgd",{dormitoryVoApi:getTotalMgd()}))
                self.acDialog.glsdjLb:setString(getlocal("dormitory_glsdj",{dormitoryVoApi:getManagerLv()}))
                self.acDialog:refreshAttr()
                self:setLvUpMsg()
            end
        end
        socketHelper:dormitory_lvUp(cb)
    end
    self.sjBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(320,40),getlocal("upgradeBuild"),"newUI_btn4.png","newUI_btn4.png",levelUp,{anchorCcp=ccp(0.5,0.5)})

    if dormitoryVoApi:getManagerLv() == #dormitoryVoApi:getManageMent() then
        self.sjBtn:setEnabled(false)
    end

    return self.dialogLayer
end

function dormitoryGlssjDialog:setLvUpMsg()
    self.msgNode:removeAllChildrenWithCleanup(true)

    if dormitoryVoApi:managerCanReward() then
        self.rewardBtn:stopAllActions()
        self.rewardBtn:setRotation(0)
        E_addEff1(self.rewardBtn)
    else
        self.rewardBtn:stopAllActions()
        self.rewardBtn:setRotation(0)
    end
    if dormitoryVoApi:getManagerLv() == #dormitoryVoApi:getManageMent() then
        G_addScale9Sp(self.msgNode,ccp(320,450),"dormitory_attrDi.png",CCRect(160,55,1,1),CCSizeMake(285,170),{anchorCcp=ccp(0.5,0.5),childNum=0})
        local attr = dormitoryVoApi:getManagerAttr()
        G_addLb(self.msgNode,ccp(320,520),getlocal("LV."..dormitoryVoApi:getManagerLv()),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        local initY = 450
        for k,v in pairs(attr) do
            local nameStr,valueStr = dormitoryVoApi:getAttUpStr(v)
            nameStr:setPosition(270,initY)
            self.msgNode:addChild(nameStr)
            valueStr:setPosition(270+nameStr:getContentSize().width*0.7,initY)
            self.msgNode:addChild(valueStr)
            initY = initY-30
        end
        G_addSp(self.msgNode,ccp(320,260),"dormitory_lvMaxBg.png",{anchorCcp=ccp(0.5,1)})
        G_addLb(self.msgNode,ccp(320,204),getlocal("show_tip_maxlevel"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})
        do return end
    end
    G_addScale9Sp(self.msgNode,ccp(160,450),"dormitory_attrDi.png",CCRect(160,55,1,1),CCSizeMake(285,170),{anchorCcp=ccp(0.5,0.5),childNum=0})
    G_addSp(self.msgNode,ccp(320,450),"dormitory_jt.png",{anchorCcp=ccp(0.5,0.5)})
    G_addScale9Sp(self.msgNode,ccp(480,450),"dormitory_attrDi.png",CCRect(160,55,1,1),CCSizeMake(285,170),{anchorCcp=ccp(0.5,0.5),childNum=0})

    G_addLb(self.msgNode,ccp(160,520),getlocal("LV."..dormitoryVoApi:getManagerLv()),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.msgNode,ccp(480,520),getlocal("LV."..dormitoryVoApi:getManagerLv()+1),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addLb(self.msgNode,ccp(90,480),getlocal("dormitory_mgd",{dormitoryVoApi:getTotalMgd(dormitoryVoApi:getManagerLv())}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.msgNode,ccp(410,480),getlocal("dormitory_mgd",{dormitoryVoApi:getTotalMgd(dormitoryVoApi:getManagerLv()+1)}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local initY = 450

    local attr = dormitoryVoApi:getManagerAttr()
    local attr2 = dormitoryVoApi:getManagerAttrLv(dormitoryVoApi:getManagerLv()+1)
    for k,v in pairs(attr2) do
        if dormitoryVoApi:getManagerLv() > 0 then 
            local nameStr,valueStr = dormitoryVoApi:getAttUpStr(attr[k])
            nameStr:setPosition(110,initY)
            self.msgNode:addChild(nameStr)
            valueStr:setPosition(110+nameStr:getContentSize().width*0.7,initY)
            self.msgNode:addChild(valueStr)
            -- G_addLb(self.msgNode,ccp(160,initY),dormitoryVoApi:getAttUpStr(attr[k]),18,{anchorCcp=ccp(0.5,0.5)})
        end
        local nameStr,valueStr = dormitoryVoApi:getAttUpStr(attr2[k])
        nameStr:setPosition(430,initY)
        self.msgNode:addChild(nameStr)
        valueStr:setPosition(430+nameStr:getContentSize().width*0.7,initY)
        self.msgNode:addChild(valueStr)
        -- G_addLb(self.msgNode,ccp(480,initY),dormitoryVoApi:getAttUpStr(attr2[k]),18,{anchorCcp=ccp(0.5,0.5)})
        initY = initY-30
    end

    if dormitoryVoApi:getManagerLv() < #dormitoryVoApi:getManageMent() then
        local items = FormatItem(dormitoryVoApi:getManageMent()[dormitoryVoApi:getManagerLv()+1].upProps)
        local initX = 180
        local initY = 260
        for k,v in pairs(items) do
            G_addItem(self.msgNode,self.layerNum,ccp(initX,initY),30,v,{anchorCcp=ccp(0.5,0.5),isNoBg=true})
            local need = v.num
            local have = nil
            local isRes = true
            if v.key == "r1" or v.key == "r2" or v.key == "r3" or v.key == "r4" then
                have = supplyShopVoApi:getResNumNow(v.key).ownNum
            elseif v.key == "gold" then
                have = playerVoApi:getGold()
            else
                isRes = false
                have = dormitoryVoApi:getPropNum(v.key)
            end
            local resNameLb = G_addLb(self.msgNode,ccp(initX+40,initY),v.name,20,{anchorCcp=ccp(0,0.5),fColor = G_ColorGreenNew})
            
            local numX = initX+200
            if G_isLongLanguage() then
                numX = initX+300
            end
            -- local numLb = G_addLb(self.msgNode,ccp(initX+180,initY),FormatNumber(have).."/"..FormatNumber(need),20,{anchorCcp=ccp(0.5,0.5),fColor = G_ColorGreenNew})
            local numLb1 = G_addLb(self.msgNode,ccp(numX,initY),FormatNumber(have),20,{anchorCcp=ccp(1,0.5),fColor = G_ColorGreenNew})
            local numLb2 = G_addLb(self.msgNode,ccp(numX+10,initY),"/",20,{anchorCcp=ccp(0.5,0.5),fColor = G_ColorGreenNew})
            local numLb3 = G_addLb(self.msgNode,ccp(numX+20,initY),FormatNumber(need),20,{anchorCcp=ccp(0,0.5),fColor = G_ColorGreenNew})
            if need > have then
                resNameLb:setColor(G_ColorRed)
                numLb1:setColor(G_ColorRed)
                numLb2:setColor(G_ColorRed)
                numLb3:setColor(G_ColorRed)
                if isRes then
                    local add = function()
                        local rTb={r1="metal",r2="oil",r3="silicon",r4="uranium",gold="money"}
                        G_showBuyResDialog(self.layerNum+1, rTb[v.key], need, function ()
                            self:setLvUpMsg()
                        end)
                    end
                    G_addBtn(self.msgNode,self.layerNum,ccp(initX+420,initY),"","newUI_plusBtn.png","newUI_plusBtn.png",add,{anchorCcp=ccp(0.5,0.5)})
                end
            end
            G_addSp(self.msgNode,ccp(initX+140,initY-18),"dormitory_line.png",{anchorCcp=ccp(0.5,0.5)})
            initY = initY-35
        end
    end

    if dormitoryVoApi:getManagerLv() == 100 then
        self.sjBtn:setEnabled(false)
    end
end