acXrdzPrizeDialog = smallDialog:new()

function acXrdzPrizeDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acXrdzPrizeDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xrdz_prize_title"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    self.boxNode = CCNode:create()
    self.boxNode:setPosition(0,0)
    self.bgLayer:addChild(self.boxNode)
    self.stageNode = CCNode:create()
    self.stageNode:setPosition(0,0)
    self.bgLayer:addChild(self.stageNode)

    local tab1Cb = function()
        self.boxNode:setPosition(0,0)
        self.stageNode:setPosition(9999,0)
    end

    local tab2Cb = function()
        self.boxNode:setPosition(9999,0)
        self.stageNode:setPosition(0,0)
    end

    local btnStrTb = {
        {tabText = getlocal("ac_xrdz_box")},
        {tabText = getlocal("ac_xrdz_stageReward")},
    }

    local tabCb = function(idx)
        if idx == 1 then
            tab1Cb()
        elseif idx == 2 then
            tab2Cb()
        end
    end
    local multiTab = G_createMultiTabbed(btnStrTb, tabCb, "newUI_tab_gold_1.png", "newUI_tab_gold_2.png", 4,20,{col1=ccc3(255,255,255),col2=ccc3(112,148,163)})
    multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 7)
    multiTab:setTabPosition(6, self.bgSize.height-105)
    multiTab:setParent(self.bgLayer, 2)
    multiTab:tabClick(1)

    G_addSp(self.boxNode, ccp(self.bgSize.width*0.5, self.bgSize.height-120), "ac_xrdz_boardBg.png", {anchorCcp=ccp(0.5,1), childNum=0})
    G_addItem(self.boxNode,self.layerNum,ccp(270,460),100,FormatItem(cfg.timesGift)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})

    self.numLb = G_addLb(self.boxNode,ccp(270,410),"x"..(vo and vo.p2 or 0),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    -- if vo.p2 == 0 then
    --     self.numLb:setVisible(false)
    -- end

    G_addScale9Sp(self.boxNode,ccp(270,225),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,230),{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.boxNode,ccp(270,340),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.boxNode,ccp(270,340),getlocal("ac_xrdz_random"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local reward = FormatItem(cfg.giftPool1,nil,true)
    self.tv1 = G_addTv(self.boxNode,ccp(10,120),self.layerNum,CCSizeMake(520,190),callfun,callfun2,100,math.ceil(#reward/5),{anchorCcp=ccp(0,0)})

    local nilf = function()
        do return end
    end
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilf);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-5)
    local rect=CCSizeMake(self.bgSize.width,600)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(2)
    touchDialogBg1:setPosition(ccp(0,300))
    touchDialogBg1:setAnchorPoint(ccp(0,0))
    self.boxNode:addChild(touchDialogBg1,6);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilf);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-5)
    local rect=CCSizeMake(self.bgSize.width,480)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(2)
    touchDialogBg2:setPosition(ccp(0,-400))
    touchDialogBg2:setAnchorPoint(ccp(0,0))
    self.boxNode:addChild(touchDialogBg2,6);

    local use = function()
        if vo.p2 == 0 then
            G_showTipsDialog(getlocal("ac_xrdz_sdlhbz"))
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.xrdz then
                acXrdzVoApi:updateData(sData.data.xrdz)
                self.numLb:setString("x0")
                if sData.data.xrdz.reward then
                    FormatItem2(sData.data.xrdz.reward,true,true)
                end
                if self.acDialog then
                    self.acDialog.redPoint:setVisible(false)
                end
            end
        end
        socketHelper:xrdz_exchange(cb)
    end

    G_addBtn(self.boxNode,self.layerNum,ccp(270,60),getlocal("use"),"newUI_btn5.png","newUI_btn5.png",use,{anchorCcp=ccp(0.5,0.5),touchNum=6})

    local score = vo.curScore
    local dw,score1 = acXrdzVoApi:getStageByScore(score)
    G_addLb(self.stageNode,ccp(460,self.bgSize.height-125),getlocal("ac_xrdz_jrdwjf"),18,{anchorCcp=ccp(1,0.5)})
    G_addSp(self.stageNode,ccp(480,self.bgSize.height-125),"ac_xrdz_dw"..dw..".png",{anchorCcp=ccp(0.5,0.5),scale=0.16})
    G_addLb(self.stageNode,ccp(520,self.bgSize.height-125),score1,18,{anchorCcp=ccp(1,0.5)})

    G_addScale9Sp(self.stageNode,ccp(270,self.bgSize.height-160),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,30),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.stageNode,ccp(40,self.bgSize.height-160),getlocal("ac_xrdz_lqtj"),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.stageNode,ccp(320,self.bgSize.height-160),getlocal("ac_ryml_tab1"),G_getLS(18,16),{anchorCcp=ccp(0,0.5)})

    local callfun3 = function(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local callfun4 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(self.stageNode,ccp(10,10),self.layerNum,CCSizeMake(520,self.bgSize.height-190),callfun3,callfun4,100,5,{anchorCcp=ccp(0,0)})

    return self.dialogLayer
end

function acXrdzPrizeDialog:tvHandler(cell,idx,cellH)
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    local reward = FormatItem(cfg.giftPool1,nil,true)
    for i=1,5,1 do
        local index = idx*5+i
        local item = reward[index]
        if item ~= nil then
            G_addItem(cell,self.layerNum,ccp(100*i-40,50),80,item,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        end
    end
end

function acXrdzPrizeDialog:tvHandler2(cell,idx,cellH)
    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()
    local data = cfg.levelList[5-idx]
    local bgStr = "ac_xrdz_rankBg.png"
    if idx == 0 then
        bgStr = "ac_xrdz_rankBg1.png"
    elseif idx == 1 then
        bgStr = "ac_xrdz_rankBg2.png"
    elseif idx == 2 then
        bgStr = "ac_xrdz_rankBg3.png"
    end
    G_addSp(cell,ccp(0,cellH/2),bgStr,{anchorCcp=ccp(0,0.5)})
    G_addSp(cell,ccp(50,cellH/2),"ac_xrdz_dw"..(5-idx)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
    G_addLb(cell,ccp(100,cellH/2+15),getlocal("ac_xrdz_dw"..(5-idx)),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local dwNeed = 0
    for i=1,5-idx-1,1 do
        dwNeed = dwNeed + cfg.levelList[i].upNeed
    end
    G_addLb(cell,ccp(100,cellH/2-15),getlocal("serverwar_point")..dwNeed.."+",G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local initX = 220
    local reward = FormatItem(data.r)
    for k,v in pairs(reward) do
        G_addItem(cell,self.layerNum,ccp(initX+k*70,cellH/2),60,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end
end