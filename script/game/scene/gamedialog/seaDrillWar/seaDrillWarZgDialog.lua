seaDrillWarZgDialog = smallDialog:new()

function seaDrillWarZgDialog:new(flag)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.flag = flag
    return nc
end

function seaDrillWarZgDialog:init(layerNum, dialogSize, acDialog)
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
    -- G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("seaDrillWar_zgTitle"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    G_addSp_noPlist(self.bgLayer,"public/seaDrillWar/seaDrillWar_zgBox.png",ccp(240,0),{anchorCcp=ccp(0.5,0)})

    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(450,580),2,"seaDrillWar_zgInfo",{anchorCcp=ccp(0.5,0.5)})
    -- G_addSp(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),noTouch=true,childNum=0})

    local giftList = seaDrillWarVoApi:getCfg("giftList")
    self.zgTimes = seaDrillWarVoApi:getData("zgTimes")
    self.lqTimes = seaDrillWarVoApi:getData("lqTimes")

    -- local self.curLv = self.lqTimes + 1
    self.curLv = 1

    for k,v in pairs(self.lqTimes) do
        if v == giftList["gf"..k].limit then
            self.curLv = k+1
        end
    end

    self.titleLb = G_addLb(self.bgLayer,ccp(350,580),getlocal("seaDrillWar_zgTitle"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    self.numNode = CCNode:create()
    self.numNode:setPosition(0,0)
    self.bgLayer:addChild(self.numNode,10)

    self:initNum()

    self.descLb = G_addLb(self.bgLayer,ccp(240,240),getlocal("seaDrillWar_zgDesc"..self.curLv),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(101,227,254)})
    
    local gift = giftList["gf"..self.curLv]

    self.rewardNode = CCNode:create()
    self.rewardNode:setPosition(0,0)
    self.bgLayer:addChild(self.rewardNode,10)
    local rewards = FormatItem(gift.r,nil,true)
    local initX = 140 - 100 * ((#rewards-1) / 2)
    for k,v in pairs(rewards) do
        G_addItem(self.rewardNode,self.layerNum,ccp(initX+100*k,170),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
    end

    local price = gift.chargeCN
    local vip = gift.vipPointCN
    if G_isGermony() then
        price = gift.chargeGEM
        vip = gift.vipPointGEM
    end

    local moneyNum,mType = G_getMoneyName(price)

    G_addSp(self.bgLayer,ccp(210,100),"vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
    self.vipLb = G_addLb(self.bgLayer,ccp(250,100),vip,18,{anchorCcp=ccp(0,0.5)})

    local lqFunc = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData.data.reward then
                    FormatItem2(sData.data.reward,true,true)
                end
                seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
                if self.flag == 1 then
                    --从选海区界面打开
                    self.acDialog:initSeaInfo()
                elseif self.flag == 2 then
                    --从演习主界面领取提示打开
                    -- self.acDialog:initStarted()
                    eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                elseif self.flag == 3 then
                    --从海区升级弹窗打开
                    self.acDialog:initSeaInfo()
                    -- self.acDialog.acDialog:initStarted()
                    eventDispatcher:dispatchEvent("seaDrillWar.startYX",{})
                end
                self.buyBtn:setVisible(true)
                self.lqBtn:setVisible(false)
                self.zgTimes = seaDrillWarVoApi:getData("zgTimes")
                self.lqTimes = seaDrillWarVoApi:getData("lqTimes")
                for k,v in pairs(self.lqTimes) do
                    if v == giftList["gf"..k].limit then
                        self.curLv = k+1
                    end
                end
                
                if self.lqTimes[SizeOfTable(giftList)] >= giftList["gf"..SizeOfTable(giftList)].limit then
                    self:close()
                else
                    self.descLb:setString(getlocal("seaDrillWar_zgDesc"..self.curLv))
                    self.limitLb:setString(getlocal("activity_limitdiscount_buyLimit",{giftList["gf"..self.curLv].limit-self.zgTimes[self.curLv],giftList["gf"..self.curLv].limit}))

                    self.rewardNode:removeAllChildrenWithCleanup(true)

                    local gift = giftList["gf"..self.curLv]
                    local rewards = FormatItem(gift.r,nil,true)
                    local initX = 140 - 100 * ((#rewards-1) / 2)
                    for k,v in pairs(rewards) do
                        G_addItem(self.rewardNode,self.layerNum,ccp(initX+100*k,170),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true})
                    end
                    self:initNum()
                    local price = gift.chargeCN
                    local vip = gift.vipPointCN
                    if G_isGermony() then
                        price = gift.chargeGEM
                        vip = gift.vipPointGEM
                    end
                
                    local moneyNum,mType = G_getMoneyName(price)
                    self.buyLb:setString(getlocal("ac_dybjj_lb1",{moneyNum,mType}))
                    self.vipLb:setString(vip)
                end
            end
        end

        socketHelper:seaDrillWar_zgReward(cb,"gf"..self.curLv)
    end
    local buyFunc = function()
        if self.zgTimes[self.curLv] > self.lqTimes[self.curLv] then
        else
            local gift = giftList["gf"..self.curLv]
            local price = gift.chargeCN
            local vip = gift.vipPointCN
            if G_isGermony() then
                price = gift.chargeGEM
                vip = gift.vipPointGEM
            end
            local parStr = ""..(zgmatchCfg.seaDrillWar+price-1).."_gf"..(self.curLv)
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
                G_gotoPay(price,parStr,self.layerNum)
                self.acDialog:close()
                self:close()
                G_closeAllCommonDialog()
                G_closeAllSmallDialog()
            end
        end
    end
    local btnLb = getlocal("ac_dybjj_lb1",{moneyNum,mType})
    local btnPic = "newUI_btn4.png"
    local btnLb2 = getlocal("daily_scene_get")
    local btnPic2 = "newUI_btn6.png"
    local btnLb3 = getlocal("activity_hadReward")
    local btnPic3 = "newUI_btn6.png"

    self.buyBtn,self.buyMenu,self.buyLb = G_addBtn(self.bgLayer,self.layerNum,ccp(240,60),btnLb,btnPic,btnPic,buyFunc,{anchorCcp=ccp(0.5,0.5)})

    self.lqBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(240,60),btnLb2,btnPic2,btnPic2,lqFunc,{anchorCcp=ccp(0.5,0.5)})

    if self.zgTimes[self.curLv] > self.lqTimes[self.curLv] then
        self.buyBtn:setVisible(false)
        self.lqBtn:setVisible(true)
    else
        self.buyBtn:setVisible(true)
        self.lqBtn:setVisible(false)
        if self.lqTimes[SizeOfTable(giftList)] >= giftList["gf"..SizeOfTable(giftList)].limit then
            self.buyLb:setString(btnLb3)
            self.buyBtn:setEnabled(false)
        end
    end

    self.limitLb = G_addLb(self.bgLayer,ccp(240,15),getlocal("activity_limitdiscount_buyLimit",{giftList["gf"..self.curLv].limit-self.zgTimes[self.curLv],giftList["gf"..self.curLv].limit}),G_getLS(18,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(227,139,105)})

    return self.dialogLayer
end

function seaDrillWarZgDialog:initNum()
    self.numNode:removeAllChildrenWithCleanup(true)
    local giftCfg = seaDrillWarVoApi:getCfg("giftList")["gf"..self.curLv]
    local rate = giftCfg.showRate*100

    G_addSp(self.numNode,ccp(210,520),"seaDrillWar_rateAdd.png",{anchorCcp=ccp(0.5,0.5)})
    
    local rateStr = tostring(rate)
    for i=1,#rateStr,1 do
        local numSp = "seaDrillWar_rateNum"..string.sub(rateStr,i,i)..".png"
        G_addSp(self.numNode,ccp(200+50*i,520),numSp,{anchorCcp=ccp(0.5,0.5)})
    end
    G_addSp(self.numNode,ccp(250+50*#rateStr,520),"seaDrillWar_ratePercent.png",{anchorCcp=ccp(0.5,0.5)})
end