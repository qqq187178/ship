acQsjcXzDialog = smallDialog:new()

function acQsjcXzDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acQsjcXzDialog:init(layerNum, dialogSize, acDialog, group, raceID, country,isAdd,result)
    self.layerNum = layerNum
    self.acDialog = acDialog
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_qsjc_window.png", CCRect(268, 50, 1, 1),function()end)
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
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,(self.bgSize.height-660)/2)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,-G_SH/2))
    touchDialogBg1:setAnchorPoint(ccp(0.5,0))
    self.dialogLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,(self.bgSize.height-660)/2)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,G_SH/2))
    touchDialogBg2:setAnchorPoint(ccp(0.5,1))
    self.dialogLayer:addChild(touchDialogBg2,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("ac_qsjc_xzTitle"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_qsjc_close.png","ac_qsjc_close.png","ac_qsjc_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-10,self.bgSize.height-10))
    dialogBg:addChild(closeBtn)

    G_addSp(self.bgLayer,ccp(6,self.bgSize.height-50),"ac_qsjc_xzBanner.png",{anchorCcp=ccp(0,1)})

    local myDb = acQsjcVoApi:getDb()
    local raceInfo = cfg.guessList["d"..group][raceID]

    G_addSp(self.bgLayer,ccp(135,self.bgSize.height-240),"ac_qsjc_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(85,self.bgSize.height-240),40,FormatItem(cfg.acProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.db1Num = G_addLb(self.bgLayer,ccp(135,self.bgSize.height-240),myDb[1],20,{anchorCcp=ccp(0.5,0.5)})
    local getway1 = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/getWay2Dialog"
        local td = getWay2Dialog:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("accessory_sourceDesc"), width = 540, height = 730, dataTb={acType="qsjc", wayTb=cfg.getP1}}
        td:init(params)
        self:close()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(195,self.bgSize.height-240),"","ac_qsjc_plus.png","ac_qsjc_plus.png",getway1,{anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer,ccp(405,self.bgSize.height-240),"ac_qsjc_itemBg.png",{anchorCcp=ccp(0.5,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(355,self.bgSize.height-240),40,FormatItem(cfg.acProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.db2Num = G_addLb(self.bgLayer,ccp(405,self.bgSize.height-240),myDb[2],20,{anchorCcp=ccp(0.5,0.5)})
    local getway2 = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/getWay2Dialog"
        local td = getWay2Dialog:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("accessory_sourceDesc"), width = 540, height = 730, dataTb={acType="qsjc", wayTb=cfg.getP2}}
        td:init(params)
        self:close()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(465,self.bgSize.height-240),"","ac_qsjc_plus.png","ac_qsjc_plus.png",getway2,{anchorCcp=ccp(0.5,0.5)})

    if type(country) == "table" then
        G_addSp(self.bgLayer,ccp(140,self.bgSize.height-120),"ac_qsjc_flag"..country[1]..".png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bgLayer,ccp(140,self.bgSize.height-160),getlocal("ac_qsjc_country"..country[1]),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.bgLayer,ccp(400,self.bgSize.height-120),"ac_qsjc_flag"..country[2]..".png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bgLayer,ccp(400,self.bgSize.height-160),getlocal("ac_qsjc_country"..country[2]),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    else
        G_addSp(self.bgLayer,ccp(270,self.bgSize.height-120),"ac_qsjc_flag"..country..".png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bgLayer,ccp(270,self.bgSize.height-160),getlocal("ac_qsjc_country"..country),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    
    G_addScale9Sp(self.bgLayer,ccp(270,self.bgSize.height-280),"ac_qsjc_title1.png",CCRect(0,0,0,0),CCSizeMake(524,34),{anchorCcp=ccp(0.5,0.5)})
    G_addScale9Sp(self.bgLayer,ccp(270,self.bgSize.height-340),"ac_qsjc_logBg.png",CCRect(0,0,0,0),CCSizeMake(524,160),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(270,self.bgSize.height-280),getlocal("ac_qsjc_dbNum1"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(30,self.bgSize.height-360),40,FormatItem(cfg.acProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    G_addSp(self.bgLayer,ccp(100,self.bgSize.height-360),"ac_qsjc_numBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.db1NumLb = G_addLb(self.bgLayer,ccp(100,self.bgSize.height-360),raceInfo.stakeLimit[1],18,{anchorCcp=ccp(0.5,0.5)})
    local minNum1 = raceInfo.stakeLimit[1]
    if isAdd then
        minNum1 = raceInfo.stakePer[1]
    end
    self.curDb1 = minNum1

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        self.curDb1 = count * raceInfo.stakePer[1]
        self.db1NumLb:setString(count*raceInfo.stakePer[1])
    end
    local spBg =CCSprite:createWithSpriteFrameName("ac_qsjc_slider2.png");
    local spPr =CCSprite:createWithSpriteFrameName("ac_qsjc_slider1.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ac_qsjc_slideBar.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum1/raceInfo.stakePer[1]);
    slider:setMaximumValue(myDb[1]/raceInfo.stakePer[1]);
    slider:setValue(minNum1/raceInfo.stakePer[1]);
    slider:setPosition(340,self.bgSize.height-360)

    self.bgLayer:addChild(slider,2)
    local add = function()
        self.curDb1 = self.curDb1 + raceInfo.stakePer[1]
        if self.curDb1 > myDb[1] then
            self.curDb1 = myDb[1]
        end
        slider:setValue(self.curDb1/raceInfo.stakePer[1])
        self.db1NumLb:setString(self.curDb1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(510,self.bgSize.height-360),"","ac_qsjc_plus2.png","ac_qsjc_plus2.png",add,{anchorCcp=ccp(0.5,0.5)})
    local minus = function()
        self.curDb1 = self.curDb1 - raceInfo.stakePer[1]
        if self.curDb1 < raceInfo.stakeLimit[1] then
            self.curDb1 = raceInfo.stakeLimit[1]
        end
        slider:setValue(self.curDb1/raceInfo.stakePer[1])
        self.db1NumLb:setString(self.curDb1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(170,self.bgSize.height-360),"","ac_qsjc_minus2.png","ac_qsjc_minus2.png",minus,{anchorCcp=ccp(0.5,0.5)})
    
    -- if raceInfo.group >= 2 then
    --     G_addScale9Sp(self.bgLayer,ccp(270,260),"ac_qsjc_title1.png",CCRect(0,0,0,0),CCSizeMake(524,34),{anchorCcp=ccp(0.5,0.5)})
    --     G_addScale9Sp(self.bgLayer,ccp(270,200),"ac_qsjc_logBg.png",CCRect(0,0,0,0),CCSizeMake(524,160),{anchorCcp=ccp(0.5,0.5)})
    --     G_addLb(self.bgLayer,ccp(270,260),getlocal("ac_qsjc_dbNum2"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    --     G_addItem(self.bgLayer,self.layerNum,ccp(30,180),40,FormatItem(cfg.acProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    --     G_addSp(self.bgLayer,ccp(100,180),"ac_qsjc_numBg.png",{anchorCcp=ccp(0.5,0.5)})
    --     self.db2NumLb = G_addLb(self.bgLayer,ccp(100,180),raceInfo.stakeLimit[2],20,{anchorCcp=ccp(0.5,0.5)})
    --     local minNum2 = raceInfo.stakeLimit[2]
    --     if isAdd then
    --         minNum2 = raceInfo.stakePer[2]
    --     end
    --     self.curDb2 = minNum2
    
    --     local function sliderTouch2(handler,object)
    --         local count = math.floor(object:getValue())
    --         self.curDb2 = count * raceInfo.stakePer[2]
    --         self.db2NumLb:setString((count*raceInfo.stakePer[2]))
    --     end
    --     local spBg =CCSprite:createWithSpriteFrameName("ac_qsjc_slider2.png");
    --     local spPr =CCSprite:createWithSpriteFrameName("ac_qsjc_slider1.png");
    --     local spPr1 =CCSprite:createWithSpriteFrameName("ac_qsjc_slideBar.png");
    --     local slider2 = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch2);
    --     slider2:setTouchPriority(-(self.layerNum-1)*20-22);
    --     slider2:setIsSallow(true);
    --     slider2:setAnchorPoint(ccp(0.5,0.5))
    --     slider2:setMinimumValue(minNum2/raceInfo.stakePer[2]);
    --     slider2:setMaximumValue(myDb[2]/raceInfo.stakePer[2]);
    --     slider2:setValue(minNum2/raceInfo.stakePer[2]);
    --     slider2:setPosition(340,180)
    --     self.bgLayer:addChild(slider2,2)

    --     local add2 = function()
    --         self.curDb2 = self.curDb2 + raceInfo.stakePer[2]
    --         if self.curDb2 > myDb[2] then
    --             self.curDb2 = myDb[2]
    --         end
    --         slider2:setValue(self.curDb2/raceInfo.stakePer[2])
    --         self.db2NumLb:setString(self.curDb2)
    --     end
    --     G_addBtn(self.bgLayer,self.layerNum,ccp(510,180),"","ac_qsjc_plus2.png","ac_qsjc_plus2.png",add2,{anchorCcp=ccp(0.5,0.5)})
    --     local minus2 = function()
    --         self.curDb2 = self.curDb2 - raceInfo.stakePer[2]
    --         if self.curDb2 < raceInfo.stakeLimit[2] then
    --             self.curDb2 = raceInfo.stakeLimit[2]
    --         end
    --         slider2:setValue(self.curDb2/raceInfo.stakePer[2])
    --         self.db2NumLb:setString(self.curDb2)
    --     end
    --     G_addBtn(self.bgLayer,self.layerNum,ccp(170,180),"","ac_qsjc_minus2.png","ac_qsjc_minus2.png",minus2,{anchorCcp=ccp(0.5,0.5)})
        
    -- end

    local zcCallBack = function()
        local xiazhu = function()
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.qsjc then
                    acQsjcVoApi:updateData(sData.data.qsjc)
                    self.acDialog:changeTab(self.acDialog.curGroup)
                    local myDb = acQsjcVoApi:getDb()
                    self.db1Num:setString(myDb[1])
                    self.db2Num:setString(myDb[2])
                    G_showTipsDialog(getlocal("ac_qsjc_xzcg"))
                    self:close()
                end
            end
            local prop = {acProp1=self.curDb1,acProp2=self.curDb2}
            socketHelper:qsjc_guess("d"..group,raceID,result,prop,cb)
        end
        smallDialog:showSureAndCancle("acZqjlBkg.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),xiazhu,getlocal("dialog_title_prompt"),getlocal("ac_qsjc_qrxz"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
    end

    local zcBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(270,80),getlocal("boatRace_bet"),"newUI_btn4.png","newUI_btn4.png",zcCallBack,{anchorCcp=ccp(0.5,0.5)})

    -- if raceInfo.group >= 2 then
    --     local minNum2 = raceInfo.stakeLimit[2]
    --     if isAdd then
    --         minNum2 = raceInfo.stakePer[2]
    --     end
    --     if myDb[1] < minNum1 and myDb[2] < minNum2 then
    --         zcBtn:setEnabled(false)
    --     end
    -- else
        if myDb[1] < minNum1 then
            zcBtn:setEnabled(false)
        end
    -- end

    G_addLb(self.bgLayer,ccp(270,30),getlocal("ac_qsjc_sbfh",{(cfg.failRate*100).."%%"}),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})

    return self.dialogLayer
end