acFlzbUnlockDialog = smallDialog:new()

function acFlzbUnlockDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acFlzbUnlockDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    
    local vo=acFlzbVoApi:getAcVo()
    local cfg=vo.acCfg

    local dialogBg = LuaCCSprite:createWithSpriteFrameName("acFlzb_newWindow.png",function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight*3)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setPosition(ccp(0,G_SH/2))
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    self.dialogLayer:addChild(touchDialogBg,1);

    G_addSp(self.dialogLayer,ccp(G_SW/2,G_SH/2),"acFlzb_chendi.png",{anchorCcp=ccp(0.5,0.5),scale=1.7,noTouch=true})
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2+100))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(320,285),getlocal("ac_flzb_unlockTitle"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=G_ColorBlack})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    self.reward = FormatItem(cfg.r2ShowList2,nil,true)
    
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(110,30),self.layerNum,CCSizeMake(460,200),callfun,callfun2,100,math.ceil(#self.reward/5),{anchorCcp=ccp(0,0)})

    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,(G_SH-540)/2)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,-G_SH/2))
    touchDialogBg1:setAnchorPoint(ccp(0.5,0))
    self.dialogLayer:addChild(touchDialogBg1,10);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,G_SH/2)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,G_SH/2))
    touchDialogBg2:setAnchorPoint(ccp(0.5,1))
    self.dialogLayer:addChild(touchDialogBg2,10);

    local price = cfg.rChargeCN
    local vip = cfg.vipPointCN
    if G_isGermony() then
        price = cfg.rChargeGEM
        vip = cfg.vipPointGEM
    elseif kingBattleVoApi:getPlatId() == "ship_us" then
        price = cfg.rChargeNA
        vip = cfg.vipPointNA
    end
    local function unlock()
        -- print("解锁高级奖励")
        local six=price
        local parStr=(""..zgmatchCfg.flzb+six-1)
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                G_closeAllCommonDialog()
                self:close()
            end
            socketHelper:jzpy_testPay(parStr,callBack)
            ----- 直购测试接口 --------
        else
            if kingBattleVoApi:getPlatId() == "ship_us" then
                parStr=(zgmatchCfg.flzb + six - 1)
                G_goZeroPay(price, parStr, self.layerNum)
            else
                G_gotoPay(six,parStr,self.layerNum)
            end
            self:close()
            G_closeAllCommonDialog()
        end
    end

    local vipPic = G_addSp(self.bgLayer,ccp(290,-20),"vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
    local vipNum = G_addLb(self.bgLayer,ccp(340,-20),""..vip,20,{anchorCcp=ccp(0.5,0.5)})

    local moneyNum,mType = G_getMoneyName(price)

    local buyBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(320,-70),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"newUI_btn8.png","newUI_btn8.png",unlock,{anchorCcp=ccp(0.5,0.5),touchNum=7})

    if vo.rf == 1 then
        buyBtn:setEnabled(false)
    end

    return self.dialogLayer
end

function acFlzbUnlockDialog:tvHandler(cell,idx,cellH)
    for i=1,5,1 do
        local index = idx*5+i
        local item = self.reward[index]
        if item then
            G_addItem(cell,self.layerNum,ccp(90*i-45,50),80,item,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        end
    end
end