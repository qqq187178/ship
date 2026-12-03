acXnlhDzlpDialog = smallDialog:new()

function acXnlhDzlpDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acXnlhDzlpDialog:init(layerNum, dialogSize, acDialog, teamidx, boxidx, leaderdata)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.teamidx = teamidx
    self.boxidx = boxidx

    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xnlh_dzlp"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local nilcb = function()
        do return end
    end
    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-50),"ac_xnlh_banner1.png",{anchorCcp=ccp(0.5,1),childNum=0,touchNum=4,callFun=nilcb})

    G_addSp(self.bgLayer,ccp(130,580),"ac_xnlh_box"..self.boxidx..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.73})
    G_addWrapLb(self.bgLayer,ccp(130,500),getlocal("ac_xnlh_dzlpDesc"),G_getLS(20,16),200,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    
    -- local ret = function()
    --     self:close()
    -- end
    -- G_addBtn(self.bgLayer,self.layerNum,ccp(40,670),"","ac_xnlh_return.png","ac_xnlh_return.png",ret,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    local giftCfg = cfg.numrewardList[boxidx]
    local gifts = FormatItem(giftCfg.r,nil,true)

    self.numLbList = {}
    self.numList = {}
    for i=1,#gifts,1 do
        self.numList[i] = 0
    end
    if leaderdata ~= nil then
        self.numList = leaderdata
    end

    G_addScale9Sp(self.bgLayer,ccp(270,290),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,320),{anchorCcp=ccp(0.5,0.5),childNum=0,noTouch=true})

    G_addSp(self.bgLayer,ccp(270,450),"newUI_titleBkg3.png",{anchorCcp=ccp(0.5,1)})
    G_addLb(self.bgLayer,ccp(270,450),getlocal("ac_xnlh_lhnr"),G_getLS(20,16),{anchorCcp=ccp(0.5,1)})

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer,ccp(10,140),self.layerNum,CCSizeMake(520,270),callfun,callfun2,100,#gifts,{anchorCcp=ccp(0,0),touchNum=3,childNum=1,noBound=true})

    self.rewardNode = CCNode:create()
    self.rewardNode:setPosition(0,0)
    self.bgLayer:addChild(self.rewardNode)

    self:initRewardNode()
    local type = giftCfg.giftType
    if type == 1 then
        local midx = giftCfg.rechargeCN
        if G_isGermony() == true then
            midx = giftCfg.rechargeGem
        end
        local moneyNum,mType = G_getMoneyName(midx)
        G_addLb(self.bgLayer,ccp(270,105),getlocal("ac_dybjj_lb1",{moneyNum,mType}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    elseif type == 2 then
        G_addSp(self.bgLayer,ccp(230,105),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.bgLayer,ccp(290,105),FormatNumber(giftCfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    elseif type == 3 then
        G_addSp(self.bgLayer,ccp(230,105),"newUI_resIcon_gold.png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
        G_addLb(self.bgLayer,ccp(290,105),FormatNumber(giftCfg.price),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    local buyGift = function()
        if self.curWeight > giftCfg.maxweight then
            G_showTipsDialog(getlocal("ac_xnlh_overWeight"))
            do return end
        end
        if self.curWeight < giftCfg.maxweight then
            G_showTipsDialog(getlocal("ac_xnlh_lowWeight"))
            do return end
        end
        if self.teamidx == nil then
            if type == 1 then
                local midx = giftCfg.rechargeCN
                if G_isGermony() == true then
                    midx = giftCfg.rechargeGem
                end
                local parStr = (zgmatchCfg.xnlh+midx-1).."_"..boxidx
                for k,v in pairs(self.numList) do
                    parStr = parStr.."_"..v
                end
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        self.acDialog:close()
                        self:close()
                        G_closeAllSmallDialog()
                        G_closeAllCommonDialog()
                    end
                    socketHelper:jzpy_testPay(parStr,callBack)
                    ----- 直购测试接口 --------
                else
                    G_gotoPay(midx,parStr,self.layerNum)
                    self.acDialog:close()
                    self:close()
                    G_closeAllSmallDialog()
                    G_closeAllCommonDialog()
                end
                do return end
            end

            if type == 2 and playerVoApi:getGems() < giftCfg.price then
                G_showTipsDialog(getlocal("notEnoughGem"))
                do return end
            end

            if type == 3 and playerVoApi:getGold() < giftCfg.price then
                G_showTipsDialog(getlocal("backstage9101"))
                do return end
            end

            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    G_dadian2("ac_xnlh_buy"..self.boxidx,1)
                    local acVo = acXnlhVoApi:getAcVo()
                    acVo:updateSpecialData(sData.data.xnlh)
                    if type == 2 then
                        playerVoApi:setGems(playerVoApi:getGems()-giftCfg.price)
                    elseif type == 3 then
                        playerVoApi:useResource(0,0,0,0,giftCfg.price,0)
                    end
                    if sData.data.xnlh.reward then
                        FormatItem2(sData.data.xnlh.reward,true,true)
                    end
                    self:refreshMainList()
                    self.acDialog:close()
                    self:close()
                end
            end
            socketHelper:xnlh_buy(self.boxidx,self.numList,false,nil,cb)
        else
            if type == 1 then
                local midx = giftCfg.rechargeCN
                if G_isGermony() == true then
                    midx = giftCfg.rechargeGem
                end
                local parStr = (zgmatchCfg.xnlh+midx-1).."_"..boxidx
                for k,v in pairs(self.numList) do
                    parStr = parStr.."_"..v
                end
                parStr = parStr.."_"..self.teamidx
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        self.acDialog:close()
                        self:close()
                        G_closeAllCommonDialog()
                        G_closeAllSmallDialog()
                    end
                    socketHelper:jzpy_testPay(parStr,callBack)
                    ----- 直购测试接口 --------
                else
                    G_gotoPay(midx,parStr,self.layerNum)
                    self.acDialog:close()
                    self:close()
                    G_closeAllCommonDialog()
                    G_closeAllSmallDialog()
                end
                do return end
            end
            if type == 2 and playerVoApi:getGems() < giftCfg.price then
                G_showTipsDialog(getlocal("notEnoughGem"))
                do return end
            end

            if type == 3 and playerVoApi:getGold() < giftCfg.price then
                G_showTipsDialog(getlocal("backstage9101"))
                do return end
            end
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    G_dadian2("ac_xnlh_buy"..self.boxidx,1)
                    local acVo = acXnlhVoApi:getAcVo()
                    acVo:updateSpecialData(sData.data.xnlh)
                    if type == 2 then
                        playerVoApi:setGems(playerVoApi:getGems()-giftCfg.price)
                    elseif type == 3 then
                        playerVoApi:useResource(0,0,0,0,giftCfg.price,0)
                    end
                    if sData.data.xnlh.reward then
                        FormatItem2(sData.data.xnlh.reward,true,true)
                    end
                    self:refreshMainList()
                    self.acDialog:close()
                    self:close()
                end
            end
            socketHelper:xnlh_buy(self.boxidx,self.numList,true,self.teamidx,cb)
        end
        G_dayin(self.numList)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,60),getlocal("ac_xnlh_buyGift"),"newUI_btn4.png","newUI_btn4.png",buyGift,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function acXnlhDzlpDialog:initRewardNode()
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()

    self.rewardNode:removeAllChildrenWithCleanup(true)
    local posTb = {
        ccp(280,650),
        ccp(350,650),
        ccp(420,650),
        ccp(490,650),
        ccp(280,570),
        ccp(350,570),
        ccp(420,570),
        ccp(490,570),
    }
    local giftCfg = cfg.numrewardList[self.boxidx]
    local gifts = FormatItem(giftCfg.r,nil,true)
    self.curWeight = 0
    local gifts1 = {}
    for k,v in pairs(gifts) do
        v.num = v.num * (self.numList[k] or 0)
        self.curWeight = self.curWeight + (self.numList[k] or 0) * giftCfg.giftweight[k]
        if v.num > 0 then
            table.insert(gifts1,v)
        end
    end
    for k,v in pairs(gifts1) do
        G_addItem(self.rewardNode,self.layerNum,posTb[k],60,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,childNum=10})
    end
    G_addLb(self.rewardNode,ccp(380,500),getlocal("tender_prop_weight",{self.curWeight.."/"..giftCfg.maxweight}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
end

function acXnlhDzlpDialog:tvHandler(cell,idx,cellH)
    local vo = acXnlhVoApi:getAcVo()
    local cfg = acXnlhVoApi:getCfg()
    
    local giftCfg = cfg.numrewardList[self.boxidx]
    local gifts = FormatItem(giftCfg.r,nil,true)

    local itemicon = G_addItem(cell,self.layerNum,ccp(60,50),80,gifts[idx+1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    G_addLb(cell,ccp(110,40),getlocal("tender_prop_weight",{giftCfg.giftweight[idx+1]}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(420,70),getlocal("limit_up")..giftCfg.maxnum[idx+1],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addSp(cell,ccp(420,40),"item_numBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.numLbList[idx+1] = G_addLb(cell,ccp(420,40),self.numList[idx+1],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    local plus = function()
        if self.numList[idx+1] >= giftCfg.maxnum[idx+1] then
            G_showTipsDialog(getlocal("ac_xnlh_limitUp"))
            do return end
        end
        if self.curWeight + giftCfg.giftweight[idx+1] > giftCfg.maxweight then
            G_showTipsDialog(getlocal("ac_xnlh_overWeight"))
            do return end
        end
        self.numList[idx+1] = self.numList[idx+1] + 1
        self.numLbList[idx+1]:setString(self.numList[idx+1])
        self:initRewardNode()
        local realPos = ccp(70,190+cell:getPositionY()+self.tv:getRecordPoint().y)
        G_addOneEff(cell,ccp(60,50),5,"ac_xnlh_dzLight",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        G_addOneEff(self.bgLayer,realPos,6,"ac_xnlh_dzLine",{anchorCcp=ccp(0,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE},rotation=-1*(G_getAngleByPos(ccp(150,600),realPos)+180),scale=(600-realPos.y)/489})

        -- local animItem = G_addItem(self.bgLayer,self.layerNum,realPos,80,gifts[idx+1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})
        -- local move = CCMoveTo:create(1,ccp(150,600))
        -- local cb = CCCallFunc:create(function ()
        --     animItem:removeFromParentAndCleanup(true)
        -- end)
        -- local seq = CCSequence:createWithTwoActions(move,cb)
        -- animItem:runAction(seq)
    end
    local minus = function()
        if self.numList[idx+1] <= 0 then
            do return end
        end
        self.numList[idx+1] = self.numList[idx+1] - 1
        self.numLbList[idx+1]:setString(self.numList[idx+1])
        self:initRewardNode()
    end
    G_addBtn(cell,self.layerNum,ccp(360,40),"","newUI_minBtn.png","newUI_minBtn.png",minus,{anchorCcp=ccp(0.5,0.5)})
    G_addBtn(cell,self.layerNum,ccp(480,40),"","newUI_plusBtn.png","newUI_plusBtn.png",plus,{anchorCcp=ccp(0.5,0.5)})
    G_addScale9Sp(cell,ccp(0,0),"ac_xnlh_line.png",CCRect(0,0,0,0),CCSizeMake(520,2),{anchorCcp=ccp(0,0),noTouch=true})
end

function acXnlhDzlpDialog:refreshMainList()
    if self.acDialog ~= nil and self.acDialog.acDialog ~= nil and self.acDialog.acDialog.tv ~= nil then
        self.acDialog.acDialog.myteams = acXnlhVoApi:getMyTeams()
        self.acDialog.acDialog.tv:reloadData()
    end
end