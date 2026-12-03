acXhlbPageDialog={}

function acXhlbPageDialog:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acXhlbPageDialog:init(layerNum,pageNum,sy,callFun)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self:initTableView(layerNum,pageNum,sy,callFun)
	return self.bgLayer
end

function acXhlbPageDialog:initTableView(layerNum,pageNum,sy,callFun)
    local lineSp1 = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg2.png")
    lineSp1:setAnchorPoint(ccp(0.5,1))
    lineSp1:setPosition(G_VisibleSizeWidth*0.5,sy)
    self.bgLayer:addChild(lineSp1)

    local titleBkg = CCSprite:createWithSpriteFrameName("ac_hzdl_title_bkg3.png")
    titleBkg:setAnchorPoint(ccp(0.5,1))
    titleBkg:setPosition(G_VisibleSizeWidth*0.5,sy-16)
    self.bgLayer:addChild(titleBkg)

    local titleLb=GetTTFLabel(getlocal("ac_xhlb_gift_title"..pageNum),G_getLS(25,18))
    titleLb:setPosition(titleBkg:getContentSize().width*0.5,titleBkg:getContentSize().height*0.5)
    titleLb:setColor(ccc3(101,227,254))
    titleBkg:addChild(titleLb)

    local iconW=G_is5x(80,60)
    local vo=acXhlbVoApi:getAcVo()
    local cfg=vo.acCfg
    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(25, 25, 5, 5), function () end)
    cellBkg:setContentSize(CCSizeMake(500,G_is5x(160,135)))
    cellBkg:setAnchorPoint(ccp(0, 1))
    cellBkg:setPosition(70,sy-60)
    self.bgLayer:addChild(cellBkg)

    local titleLb=GetTTFLabelWrap(getlocal("ac_xhlb_lb3"),G_getLS(25,18),CCSizeMake(460,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(10,cellBkg:getContentSize().height-15)
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setColor(ccc3(101,227,254))
    cellBkg:addChild(titleLb)

    local itemCfg=cfg.giftList[pageNum]
    local item=FormatItem(itemCfg.r)
    local costNum=itemCfg.price
    for k,v in pairs(item) do
        local item1=item[k]
        local icon = G_getItemIcon(v,iconW,true,self.layerNum,nil,nil,nil,nil,nil,true)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(10+(k-1)*(iconW+5),10)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        cellBkg:addChild(icon)
    end

    local cellBkg2 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(25, 25, 5, 5), function () end)
    cellBkg2:setContentSize(CCSizeMake(500,sy-G_is5x(380,320)))
    cellBkg2:setAnchorPoint(ccp(0, 1))
    cellBkg2:setPosition(cellBkg:getPositionX(),cellBkg:getPositionY()-cellBkg:getContentSize().height-10)
    self.bgLayer:addChild(cellBkg2)

    local titleLb2=GetTTFLabelWrap(getlocal("ac_xhlb_lb4"),G_getLS(25,18),CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb2:setPosition(10,cellBkg2:getContentSize().height-15)
    titleLb2:setAnchorPoint(ccp(0,1))
    titleLb2:setColor(ccc3(101,227,254))
    cellBkg2:addChild(titleLb2)

    local itemLen=G_is5x(5,7)
    local xxTb={cfg.p1, cfg.p2, cfg.p3, cfg.p4}
    local itemCfg=xxTb[pageNum]
    local item=FormatItem(itemCfg)
    for k,v in pairs(item) do
        local idx_x=(k%itemLen==0 and itemLen or k%itemLen)-1
        local idx_y=math.ceil(k/itemLen)-1
        local xxx=10+idx_x*(iconW+10)
        local yyy=cellBkg2:getContentSize().height-50-idx_y*(iconW+10)-G_getLS(0,10)
        local item1=item[k]
        local icon = G_getItemIcon(v,iconW,true,self.layerNum,nil,nil,nil,nil,nil,true)
        icon:setAnchorPoint(ccp(0,1))
        icon:setPosition(xxx,yyy)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        cellBkg2:addChild(icon)
    end

    local function buyHandler()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.xhlb then
                acXhlbVoApi:updata(sData.data.xhlb)

                FormatItem2(sData.data.xhlb.r,true,true)

                local playerGem=playerVoApi:getGems()
                playerVoApi:setGems(playerGem-costNum)

                local curBuyNum=vo.times[pageNum]
                local maxBuyNum=cfg.giftList[pageNum].limit
                self.titleLb2:setString(getlocal("ac_xhlb_lb6",{maxBuyNum-curBuyNum}))

                G_dadian2("ac_xhlb_"..pageNum,1)

                if callFun then
                    callFun()
                end
            end
        end
        
        local function callFun2() 
            socketHelper:xhlb_shop(pageNum,1,realSwitchSubTab)
        end
        local maxNum=math.min(cfg.sellLimit, math.floor(vo.gems/cfg.rechargeNum)+cfg.freeNum)
        local lastNum=maxNum-vo.buy
        local curBuyNum=vo.times[pageNum]
        local maxBuyNum=cfg.giftList[pageNum].limit
        if lastNum>0 then
            if maxBuyNum-curBuyNum<1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xhlb_lb9"),30)
            else
                G_checkGem(costNum,getlocal("championshipWar_second_tip_des",{costNum}),self.layerNum,callFun2)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xhlb_lb5"),30)
        end
    end

    local btnY=G_is5x(80,56)
    
    local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",buyHandler,2,getlocal("youhua_buyNum"),25)
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setAnchorPoint(ccp(0.5,0))
    buyMenu:setPosition(320,btnY)
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(buyMenu)

    local goldIconAddH=8
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(buyItem:getContentSize().width/2+10,buyItem:getContentSize().height+goldIconAddH)
    buyItem:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(costNum, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(buyItem:getContentSize().width/2,buyItem:getContentSize().height+goldIconAddH))
    buyItem:addChild(costLb1)


     -- 添加抽奖记录
    local function callback()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end

    local heroInfoItem = GetButtonItem("acSdrl_log_btn1.png","acSdrl_log_btn2.png","acSdrl_log_btn1.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0.5))
    -- heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(30,btnY))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local curBuyNum=vo.times[pageNum]
    local maxBuyNum=cfg.giftList[pageNum].limit
    local titleLb2=GetTTFLabelWrap("",G_getLS(25,18),CCSizeMake(200,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    titleLb2:setAnchorPoint(ccp(1,0.5))
    titleLb2:setPosition(G_VisibleSizeWidth-30,80)
    titleLb2:setColor(ccc3(101,227,254))
    self.titleLb2=titleLb2
    self.bgLayer:addChild(titleLb2)
    self.titleLb2:setString(getlocal("ac_xhlb_lb6",{maxBuyNum-curBuyNum}))
end

function acXhlbPageDialog:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  local xxxStr=getlocal("ac_xhlb_gift_title"..v[3])
                  desc=getlocal("ac_xhlb_lb8",{xxxStr})
                  reward={}

                  for m,n in pairs(FormatItem(v[4][1])) do
                      table.insert(reward,n)
                  end
                  local colorTb={nil,G_ColorYellowPro,nil}
                  table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_xhlb_lb7"),record,false,self.layerNum+1,confirmHandler,true,10)
        end
    end
    socketHelper:xhlb_getReportLog(callback)
end

function acXhlbPageDialog:dispose()
end