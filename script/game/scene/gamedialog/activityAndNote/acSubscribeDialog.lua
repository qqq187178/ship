acSubscribeDialog=commonDialog:new()

function acSubscribeDialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    require "luascript/script/config/gameconfig/dylbCfg"
    self.giftList=dylbCfg.giftList[1]

    self.giftData=data

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("boatImage/mainUi/activity/acMonthlysign.plist")
    spriteController:addTexture("boatImage/mainUi/activity/acMonthlysign.pvr.ccz")
    spriteController:addPlist("public/acSubscribe.plist")
    spriteController:addTexture("public/acSubscribe.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

function acSubscribeDialog:getEndTime()
    local endTime1=self.giftData.subet2
    local endTime2=self.giftData.subet
    if base.serverTime<endTime1 then
        return endTime1
    else
        return endTime2
    end
end

function acSubscribeDialog:isOver()
    return base.serverTime>self:getEndTime()
end

function acSubscribeDialog:showDialog(layerNum)
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
            self.openDialog=acSubscribeDialog:new(sData.data)
            local vd = self.openDialog:init("panelBg.png",true,CCSizeMake(540,820),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_subscribe_title"),true,layerNum);
            sceneGame:addChild(vd,layerNum)

            -- local function reFun()
            --     self.openDialog:refreshData()
            -- end
            -- eventDispatcher:addEventListener("acSubscribeDialog_refreshData",reFun)
        end
    end
    socketHelper:subscribe_refresh(realSwitchSubTab)
end

function acSubscribeDialog:refreshData()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
            self.giftData=sData.data
            self:updateUI()
        end
    end
    socketHelper:subscribe_refresh(realSwitchSubTab)
end

function acSubscribeDialog:initTableView()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local sbkSp = LuaCCScale9Sprite:createWithSpriteFrameName("acSubscribe_all_bkg.png",CCRect(5, 5, 1, 1),function()end)
    sbkSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-80))
    sbkSp:setAnchorPoint(ccp(0,0))
    sbkSp:setPosition(ccp(0,0))
    self.bgLayer:addChild(sbkSp)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- local xxBkg =CCSprite:create("public/acSubscribeBkg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- xxBkg:setAnchorPoint(ccp(0.5,1))
    -- xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-80))
    -- self.bgLayer:addChild(xxBkg)

    -- local desLabel = G_LabelTableView(CCSizeMake(600,170),getlocal("ac_subscribe_desc"),22,kCCTextAlignmentLeft,ccc3(227,139,105))
    local desLabel = GetTTFLabelWrap(getlocal("ac_subscribe_desc"),16,CCSizeMake(620,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    -- desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-11)
    -- desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,1))
    desLabel:setPosition(20,G_VisibleSizeHeight-80)
    self.bgLayer:addChild(desLabel)

    -- self.tvBkgH=xxBkg:getPositionY()-xxBkg:getContentSize().height-320
    self.tvBkgH=G_VisibleSizeHeight-550
    local tvBkg = LuaCCScale9Sprite:createWithSpriteFrameName("acSubscribe_tv_bkg.png",CCRect(163, 43, 1, 1),function()end)
    tvBkg:setContentSize(CCSizeMake(600,self.tvBkgH))
    tvBkg:setAnchorPoint(ccp(0,0))
    tvBkg:setPosition(ccp(20,130))
    self.bgLayer:addChild(tvBkg)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_subscribe_info5"),"\n",getlocal("ac_subscribe_info4"),"\n",getlocal("ac_subscribe_info3"),"\n",getlocal("ac_subscribe_info2"),"\n",getlocal("ac_subscribe_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("acSubscribe_info.png","acSubscribe_info_down.png","acSubscribe_info.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(50,tvBkg:getContentSize().height-80)
    tvBkg:addChild(menuDesc,1)

    local priceLb = GetTTFLabel(getlocal("ac_subscribe_lb2"),G_getLS(26,20))
    priceLb:setAnchorPoint(ccp(1,0.5))
    priceLb:setPosition(tvBkg:getContentSize().width*G_getLS(0.4,0.6),self.tvBkgH-50)
    tvBkg:addChild(priceLb)
    priceLb:setColor(ccc3(243,209,92))

    local priceNumLb = GetBMLabel(self.giftList.showValue,G_GoldFontSrc2,25)
    priceNumLb:setAnchorPoint(ccp(0,0.5))
    priceNumLb:setPosition(priceLb:getPositionX(),priceLb:getPositionY())
    tvBkg:addChild(priceNumLb)

    local goldSp = CCSprite:createWithSpriteFrameName("acSubscribe_gold.png");
    goldSp:setAnchorPoint(ccp(0,0.5))
    goldSp:setPosition(priceNumLb:getPositionX()+priceNumLb:getContentSize().width,priceLb:getPositionY())
    tvBkg:addChild(goldSp)

    self.tvH=500
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth, self.tvBkgH-120), nil)
    -- self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 3))
    self.tv:setPosition(0, 165)
    self.bgLayer:addChild(self.tv)
    -- self.tv:setMaxDisToBottomOrTop(80)

    local function clkFun(tag,object)
        if self.giftData.sub==0 or self:isOver()==true then
            -- self:close()
            vipVoApi:gotoRecharge_forGer()
        else
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    FormatItem2(sData.data.r,true,true)
                    self.giftData=sData.data
                    self:updateUI()
                end
            end
            socketHelper:subscribe_reward(1,realSwitchSubTab)
        end
    end
    local btnItem1=GetButtonItem("acSubscribe_btn1.png","acSubscribe_btn2.png","acSubscribe_btn2.png",clkFun,1,"",25,11)
    -- elseif self.giftData.rd==0 then
    --     btnItem1=GetButtonItem("acSubscribe_btn1.png","acSubscribe_btn2.png","acSubscribe_btn2.png",clkFun,2,getlocal("ac_anniversary2_btn_get"),25,11)
    -- else
    --     btnItem1=GetButtonItem("acSubscribe_btn1.png","acSubscribe_btn2.png","acSubscribe_btn2.png",clkFun,3,getlocal("ac_anniversary2_btn_got"),25,11)
    --     btnItem1:setEnabled(false)
    -- end
    self.btn=btnItem1
    btnItem1:setAnchorPoint(ccp(0.5,0))
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-5);
    btn1:setPosition(G_VisibleSizeWidth*0.5,90)
    self.bgLayer:addChild(btn1)

    local timeLb = GetTTFLabel("",G_getLS(22,20))
    timeLb:setAnchorPoint(ccp(0.5,0))
    timeLb:setPosition(G_VisibleSizeWidth*0.5,170)
    self.bgLayer:addChild(timeLb)
    timeLb:setColor(ccc3(227,139,105))

    local btnStr=""
    if self.giftData.sub==0 or self:isOver()==true then
        local moneyNum=dylbCfg.moneyTb[GetMoneyName()] or 30.99
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg["moneyType"][GetMoneyName()]
        btnStr=mType.." "..moneyNum
        timeLb:setString(getlocal("ac_subscribe_lb3",{btnStr}))
    else
        timeLb:setString(getlocal("ac_subscribe_lb6",{G_getDataTimeStr(self:getEndTime(),true,true)}))
    end

    local fs=G_getLS(22,16)
    local function jumpToHandler()
        local tmpTb={}
        tmpTb["action"]="openUrl"
        tmpTb["parms"]={}
        tmpTb["parms"]["url"]="https://api.movga.com/site/service"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    local ysLb = GetTTFLabel(getlocal("ac_subscribe_lb4"),fs)
    local ysLb2 = GetTTFLabel(getlocal("ac_subscribe_lb9"),fs)
    ysLb2:setColor(ccc3(0, 102, 204))
    local leftTw=ysLb:getContentSize().width+ysLb2:getContentSize().width
    local leftSx=(G_VisibleSizeWidth-leftTw)*0.5
    ysLb:setAnchorPoint(ccp(0,0.5))
    ysLb:setPosition(leftSx,30)
    self.bgLayer:addChild(ysLb)

    local meunItem = CCMenuItemLabel:create(ysLb2)
    meunItem:registerScriptTapHandler(jumpToHandler)
    meunItem:setAnchorPoint(ccp(0,0.5))
    local menu = CCMenu:createWithItem(meunItem)
    menu:setAnchorPoint(ccp(0,0.5))
    menu:setPosition(ysLb:getPositionX()+ysLb:getContentSize().width,ysLb:getPositionY())
    self.bgLayer:addChild(menu)

    local function jumpToHandler2()
        local tmpTb={}
        tmpTb["action"]="openUrl"
        tmpTb["parms"]={}
        tmpTb["parms"]["url"]="https://api.movga.com/privacy"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
    local ysLb3 = GetTTFLabel(getlocal("ac_subscribe_lb5"),fs)
    local ysLb4 = GetTTFLabel(getlocal("ac_subscribe_lb10"),fs)
    ysLb4:setColor(ccc3(0, 102, 204))
    local leftTw=ysLb3:getContentSize().width+ysLb4:getContentSize().width
    local leftSx=(G_VisibleSizeWidth-leftTw)*0.5
    ysLb3:setAnchorPoint(ccp(0,0.5))
    ysLb3:setPosition(leftSx,70)
    self.bgLayer:addChild(ysLb3)

    local meunItem = CCMenuItemLabel:create(ysLb4)
    meunItem:registerScriptTapHandler(jumpToHandler2)
    meunItem:setAnchorPoint(ccp(0,0.5))
    local menu = CCMenu:createWithItem(meunItem)
    menu:setAnchorPoint(ccp(0,0.5))
    menu:setPosition(ysLb3:getPositionX()+ysLb3:getContentSize().width,ysLb3:getPositionY())
    self.bgLayer:addChild(menu)

    self:updateUI()

    return self.bgLayer
end

function acSubscribeDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local sy=self.tvH
        local titleLb = GetTTFLabel(getlocal("ac_subscribe_lb8"),G_getLS(26,20))
        titleLb:setAnchorPoint(ccp(0.5,1))
        titleLb:setPosition(G_VisibleSizeWidth*0.5,sy)
        cell:addChild(titleLb)

        local isShow=G_is5x(true,false)
        local iconS=G_is5x(1,0.8)
        sy=sy-50+G_is5x(0,20)
        local posXTb={110,250,390,530}
        local rdTb1=FormatItem(self.giftList.get,true,true)
        for k,v in pairs(rdTb1) do
            local itemBkg = CCSprite:createWithSpriteFrameName("acSubscribe_item_bkg.png");
            itemBkg:setAnchorPoint(ccp(0.5,1));
            itemBkg:setPosition(posXTb[k],sy)
            cell:addChild(itemBkg)
            itemBkg:setScale(iconS)

            local icon,scale=G_getItemIcon(v,80,true,self.layerNum)
            icon:setAnchorPoint(ccp(0.5,0))
            icon:setPosition(itemBkg:getContentSize().width*0.5,28)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemBkg:addChild(icon)

            local numLable = GetTTFLabel("x"..FormatNumber(v.num),22)
            numLable:setAnchorPoint(ccp(0.5,0))
            numLable:setPosition(itemBkg:getContentSize().width*0.5,5)
            itemBkg:addChild(numLable)

            local nameLabel = GetTTFLabelWrap(v.name,G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            nameLabel:setAnchorPoint(ccp(0.5,1))
            nameLabel:setPosition(itemBkg:getContentSize().width*0.5,0)
            itemBkg:addChild(nameLabel)
            nameLabel:setColor(ccc3(211,211,211))
            nameLabel:setVisible(isShow)

            if self.giftData.sub==0 or self:isOver()==true then
            else
                local gouSp = CCSprite:createWithSpriteFrameName("monthlysignFreeGetIcon.png");
                gouSp:setAnchorPoint(ccp(0.5,0.5))
                -- gouSp:setScale(0.8+k*0.05)
                gouSp:setPosition(icon:getPositionX(),icon:getPositionY()+40)
                itemBkg:addChild(gouSp,3)
            end
        end

        sy=sy-180+G_is5x(0,80)

        local titleLb2 = GetTTFLabel(getlocal("ac_subscribe_lb7"),G_getLS(26,20))
        titleLb2:setAnchorPoint(ccp(0.5,1))
        titleLb2:setPosition(G_VisibleSizeWidth*0.5,sy)
        cell:addChild(titleLb2)

        sy=sy-30
        local rdTb2=FormatItem(self.giftList.r,true,true)
        for k,v in pairs(rdTb2) do
            local itemBkg = CCSprite:createWithSpriteFrameName("acSubscribe_item_bkg.png");
            itemBkg:setAnchorPoint(ccp(0.5,1));
            itemBkg:setPosition(posXTb[k],sy)
            cell:addChild(itemBkg)
            itemBkg:setScale(iconS)

            local icon,scale=G_getItemIcon(v,80,true,self.layerNum)
            icon:setAnchorPoint(ccp(0.5,0))
            icon:setPosition(itemBkg:getContentSize().width*0.5,28)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemBkg:addChild(icon)

            local numLable = GetTTFLabel("x"..FormatNumber(v.num),22)
            numLable:setAnchorPoint(ccp(0.5,0))
            numLable:setPosition(itemBkg:getContentSize().width*0.5,5)
            itemBkg:addChild(numLable)

            local nameLabel = GetTTFLabelWrap(v.name,G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            nameLabel:setAnchorPoint(ccp(0.5,1))
            nameLabel:setPosition(itemBkg:getContentSize().width*0.5,0)
            itemBkg:addChild(nameLabel)
            nameLabel:setColor(ccc3(211,211,211))
            nameLabel:setVisible(isShow)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    end
end

function acSubscribeDialog:updateUI()
    print("......refresh.....")
    G_dayin(self.giftData)
    local btnStr=""
    self.btn:setEnabled(true)
    if self.giftData.sub==0 or self:isOver()==true then
        btnStr=getlocal("ac_subscribe_lb1")
    elseif self.giftData.rd==0 then
        btnStr=getlocal("ac_anniversary2_btn_get")
    else
        btnStr=getlocal("ac_anniversary2_btn_got")
        self.btn:setEnabled(false)
    end
    tolua.cast(self.btn:getChildByTag(11),"CCLabelTTF"):setString(btnStr)
end

function acSubscribeDialog:canDraw()
    if self.giftData==nil then
        return
    end
    if self:isOver()==false and self.giftData.rd==0 and self.giftData.sub>0 then
        return true
    end
    return false
end

function acSubscribeDialog:tick()
    if base.dylb==0 then
        self:close()
        do return end
    end
    if base.dylbSucess==1 then
        base.dylbSucess=0
        self:refreshData()
    end
end

function acSubscribeDialog:dispose()
    -- eventDispatcher:removeEventListener("acSubscribeDialog_refreshData",self.refreshData)
    spriteController:removePlist("boatImage/mainUi/activity/acMonthlysign.plist")
    spriteController:removeTexture("boatImage/mainUi/activity/acMonthlysign.pvr.ccz")
    spriteController:removePlist("public/acSubscribe.plist")
    spriteController:removeTexture("public/acSubscribe.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end





