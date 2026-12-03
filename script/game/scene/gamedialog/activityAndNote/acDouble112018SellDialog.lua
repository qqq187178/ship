acDouble112018SellDialog={}

function acDouble112018SellDialog:new(parent)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.tv=nil
	nc.posTb=nil
	nc.sellID=1
	nc.bgLayer=nil
	nc.parent=parent
	nc.showIndx=nil
	nc.sellBtnTab ={}
	nc.whiNum=nil
    nc.sellGold=nil
    nc.version =1
    nc.oldScratchTb={}--保留旧代币数量
    nc.sgshopAddH=-235
	return nc
end

function acDouble112018SellDialog:init(layerNum,sellID,whiNum)
    self.version = acDouble112018VoApi:getVersion()
	
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.sellID=sellID
	self.whiNum =whiNum
    self.showIndx = 6 -------版面固定显示为6个，在Tip2中需做修改
	self:initTableView()
	return self.bgLayer
end

function acDouble112018SellDialog:initSellTab(whiBgLayer)
	local strSize2 = 14
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
    	strSize2 =20
    elseif G_getCurChoseLanguage() =="ru" then
        strSize2 =12
    end
    local cardUpbg = "ac_double112018_itemBkg.png"
    local cardDownBg = "ac_double112018_itemBkg.png"
    local btnNeedHeightPos =1.05
    local inBglayer = whiBgLayer
    if inBglayer ==nil then
    	inBglayer = self.bgLayer
    end

    local subGoldTb = acDouble112018VoApi:getScratchTb( )
    local subGold =0
    local otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(self.sellID)
    if self.sellGold and subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g"..whiShop] then
         subGold = tonumber(subGoldTb["g"..whiShop])
    end
        self.sellGold:setString(getlocal("activity_sgshop_sellShopGoldShow",{subGold}))
	local capInSet = CCRect(20, 20, 10, 10);
	local function nilFunc(hd,fn,idx)
	end
	local function touch(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        

        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then

	        if tag >10 and tag <30 then
				local idx = tag -10
                local costNum,halfNum,lastNums,rewardData,initRewardTb = acDouble112018VoApi:getSelfShopTbData(idx,3,self.sellID)
                -- print("tag------>",idx,costNum,halfNum,lastNums,rewardData)        
                --action  =grab     开始抢购      shop=1  是第几个抢购的商店   sid='i1'   是那个物品
                local function panicBack( ... )
                    self:panicBack(idx,rewardData,costNum,halfNum,lastNums,subGold,initRewardTb)
                end 
                local subGoldTb = acDouble112018VoApi:getScratchTb( )
                local subGold =nil
                local otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(self.sellID)
                if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g"..whiShop] then
                     subGold = subGoldTb["g"..whiShop]
                end
                local td=acDouble112018SellShowSureDialog:new()
                td:init(panicBack,nil,false,costNum,halfNum,true,subGold,sceneGame,rewardData[1],self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,true)
	        end
        end
    end
    local picStr = "Icon_BG.png"
    local picNums = 10
    local costNum = "1000"--------------假数据 用配置里的数据 
    local halfNum = "100"
    local larNums   = acDouble112018VoApi:getShowSelfAllNums(2,self.sellID)
    local needHeight = G_VisibleSizeHeight*0.18*larNums-20
    local hangshu,resNums = acDouble112018VoApi:getShowSelfAllNums(3,self.sellID)--拿到可显示的板子数量，num 页面可放置几列,idx 第几列
	local needSubHeight = 220
	local m = 0
    local n = 10
	for j=1,hangshu do
	    local jj = j-1
	    for i=1,3 do
	        m=m+1
	        n =n+1
            if m<= resNums then
    	        local needWidth = -15+self.bgLayer:getContentSize().width*0.22*i+self.bgLayer:getContentSize().width*0.08*(i-1)
                local rewardData = nil
                costNum,halfNum,lastNums,rewardData = acDouble112018VoApi:getSelfShopTbData(m,3,self.sellID)
                -- print("self.sellID ==1----->",costNum,halfNum,lastNum,rewardData)

                if rewardData and SizeOfTable(rewardData)> 0 then
                    picStr =rewardData[1].pic
                    picNums =rewardData[1].num
                end
    			local sellBtn=GetButtonItem(cardUpbg,cardDownBg,cardUpbg,touch,n)--------------假数据 用配置里的数据 
                sellBtn:setAnchorPoint(ccp(0.5,0.5))
                sellBtn:setTag(10+m)

                local sellMenu=CCMenu:createWithItem(sellBtn)
                sellMenu:setPosition(ccp(needWidth,needHeight-100-needSubHeight*jj))
                sellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                inBglayer:addChild(sellMenu,1)
                table.insert(self.sellBtnTab,sellBtn)

                pic =picStr --------------
                local picScale = 90/pic:getContentSize().width
                pic:setScale(picScale)
                pic:setAnchorPoint(ccp(0.5,0.5))
                pic:setPosition(ccp(sellMenu:getPositionX(),sellMenu:getPositionY()+36))-- +33
                inBglayer:addChild(pic,1)

                local picNumsStr = GetTTFLabel("x"..picNums,22)
                picNumsStr:setAnchorPoint(ccp(1,0))
                picNumsStr:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                inBglayer:addChild(picNumsStr,2)

                local strBg = CCSprite:createWithSpriteFrameName("BlackAlphaBg.png")
                strBg:setAnchorPoint(ccp(1,0))
                strBg:setOpacity(150)
                strBg:setScaleX((picNumsStr:getContentSize().width+5)/strBg:getContentSize().width)
                strBg:setScaleY((picNumsStr:getContentSize().height-3)/strBg:getContentSize().height)
                strBg:setPosition(ccp(pic:getPositionX()+40,pic:getPositionY()-40))
                inBglayer:addChild(strBg,1)

                local numSubWidth = 0
                local numSubWidth2 = 0
                if costNum >9999 then
                    numSubWidth =-17

                elseif costNum>999 then
                    numSubWidth =-10
                end
                if halfNum > 999 then
                    numSubWidth2 =-10
                elseif halfNum<10 and halfNum >-1 then
                    numSubWidth2 =10
                elseif (halfNum>99 and halfNum<1000) or halfNum <0 then
                    numSubWidth2 = -7
                end
                
                strHeightPos = sellMenu:getPositionY()-25 --pic:getPositionY()-pic:getContentSize().height*0.5-5

                local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setScale(0.8)
                goldIcon:setAnchorPoint(ccp(0,1))
                goldIcon:setPosition(ccp(pic:getPositionX()-50,strHeightPos))
                inBglayer:addChild(goldIcon,1)

                local costStr = GetTTFLabel(costNum,20)
                costStr:setAnchorPoint(ccp(0,0.55))
                costStr:setPosition(ccp(goldIcon:getPositionX()+35,strHeightPos+5))
                inBglayer:addChild(costStr,1)
                costStr:setColor(G_ColorRed)

    			local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
                rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
                rline:setPosition(ccp(costStr:getPositionX(),strHeightPos+5))
                rline:setAnchorPoint(ccp(0,0.5))
                inBglayer:addChild(rline,1)

                local costStr2 = GetTTFLabel(halfNum,22)
                costStr2:setAnchorPoint(ccp(0,0.5))
                costStr2:setColor(ccc3(75,226,125))
                -- costStr2:setPosition(ccp(goldIcon:getPositionX()+25,strHeightPos))
                costStr2:setPosition(ccp(costStr:getPositionX(),strHeightPos-15))
                inBglayer:addChild(costStr2,1)

       --          local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    			-- goldIcon2:setScale(0.8)
    			-- goldIcon2:setPosition(ccp(costStr2:getPositionX()+costStr2:getContentSize().width+numSubWidth2,strHeightPos))
    			-- inBglayer:addChild(goldIcon2,1)

    			-- local lineSp=CCSprite:createWithSpriteFrameName("double11_line.png")
    	  --       lineSp:setAnchorPoint(ccp(0.5,0.5))
    	  --       lineSp:setScaleX((sellBtn:getContentSize().width-20)/lineSp:getContentSize().width)
    	  --       lineSp:setPosition(ccp(pic:getPositionX(),strHeightPos-32)) -- -20
    	  --       inBglayer:addChild(lineSp,1)

                local buyedShopTb = acDouble112018VoApi:getbuyShopNums()
                local otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(self.sellID)

                if buyedShopTb and SizeOfTable(buyedShopTb) >0 and buyedShopTb[whiShop]["i"..m] then
                    lastNums = lastNums-buyedShopTb[whiShop]["i"..m]
                    if lastNums <0 then
                        lastNums =0
                    end
                    -- print("lastNums-buyedShopTb[self.sellID][..m]",lastNums,buyedShopTb[self.sellID]["i"..m])
                end
    	        local lastNumsStr = GetTTFLabel(getlocal("activity_sgshop_lastNums",{lastNums}),strSize2)
                lastNumsStr:setPosition(ccp(pic:getPositionX(),strHeightPos-45))-- -35
                inBglayer:addChild(lastNumsStr,1)

                local saleNum = string.format("%.2f",(costNum-halfNum)/costNum)*100
                local sellIcon = CCSprite:createWithSpriteFrameName("ac_double112018_zhe.png")
                sellIcon:setPosition(ccp(sellMenu:getPositionX()-85,sellMenu:getPositionY()+100))
                sellIcon:ignoreAnchorPointForPosition(false)
                sellIcon:setAnchorPoint(ccp(0,1))
                -- sellIcon:setScale(1)
                -- sellIcon:setRotation(0)
                inBglayer:addChild(sellIcon,1)

                local saleNumStr = GetTTFLabel("-"..saleNum.."%",25)
                saleNumStr:setAnchorPoint(ccp(0.5,0.5))
                saleNumStr:setPosition(sellIcon:getContentSize().width-50,sellIcon:getContentSize().height-25)
                saleNumStr:setRotation(-45)
                sellIcon:addChild(saleNumStr)

            end
		end
	end	
end

function acDouble112018SellDialog:initTableView( )
    local posWidht2 = 0
    local posHeight2 = 0
    local sellStr2 = 24
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw" then
        posWidht2 =60
        posHeight2 =-40
        sellStr2 =20
    end
    -- local iphon5SizeH = 0
    -- if G_isIphone5() == true or G_isIphoneX() == true then
    --     iphon5SizeH = 170
    -- end
    local function click(hd,fn,idx)
    end
    local cnNewYearBg =nil

-----------
    local groupPosY = G_VisibleSizeHeight-280+self.sgshopAddH
    local needLength2 = 20
    local groupSelf = CCSprite:createWithSpriteFrameName("ac_double112018_bkg2.png")
    groupSelf:setPosition(ccp(G_VisibleSizeWidth*0.5+needLength2,groupPosY))
    -- groupSelf:ignoreAnchorPointForPosition(false)
    groupSelf:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(groupSelf)

    local otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(self.sellID)
    local groupStr = GetTTFLabel(getlocal("activity_sgshop_shopName_"..whiShop),28)
    groupStr:setAnchorPoint(ccp(0.5,0.5))
    groupStr:setPosition(ccp(groupSelf:getPositionX()-needLength2,groupSelf:getPositionY()-15))
    -- groupStr:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(groupStr)

 -------   
    local subGoldTb = acDouble112018VoApi:getScratchTb( )
    local subGold =0
    local otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(self.sellID)
    if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g"..whiShop] then
        if self.oldScratchTb["g"..whiShop]==nil or self.oldScratchTb["g"..whiShop] ~= tonumber(subGoldTb["g"..whiShop]) then
            self.oldScratchTb["g"..whiShop] = tonumber(subGoldTb["g"..whiShop])
        end
        subGold = tonumber(subGoldTb["g"..whiShop])
    end
    self.sellGold=GetTTFLabel(getlocal("activity_sgshop_sellShopGoldShow",{subGold}),sellStr2)
    self.sellGold:setPosition(ccp(G_VisibleSizeWidth*0.5,groupSelf:getPositionY()-90))
    self.sellGold:setAnchorPoint(ccp(0.5,0.5));
    self.bgLayer:addChild(self.sellGold,2)

    local tvHeightNeedSub =430

    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- goldIcon:setScale(0.8)
    goldIcon:setPosition(ccp(self.sellGold:getPositionX()+self.sellGold:getContentSize().width*0.5+goldIcon:getContentSize().width/2,self.sellGold:getPositionY()))
    self.bgLayer:addChild(goldIcon,1)

    local function touchDialog( )  end 
    -- local maskBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    -- maskBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    -- local rect=CCSizeMake(G_VisibleSizeWidth-42,G_VisibleSizeHeight-300-tvHeightNeedSub-iphon5SizeH)
    -- maskBg1:setContentSize(rect)
    -- maskBg1:setOpacity(0)
    -- maskBg1:setAnchorPoint(ccp(0,0))
    -- maskBg1:setIsSallow(true) -- 点击事件透下去
    -- maskBg1:setPosition(ccp(22,G_VisibleSize.height-tvHeightNeedSub+40))
    -- self.bgLayer:addChild(maskBg1,10)
    -- maskBg1:setVisible(true)

    local function callBack(...)
         return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSize.height-tvHeightNeedSub+self.sgshopAddH),nil)-- -200
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,40))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)--120

    local maskBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    maskBg2:setTouchPriority(-(self.layerNum-1)*20-3)
    local rect2=CCSizeMake(G_VisibleSizeWidth,600)
    maskBg2:setContentSize(rect2)
    maskBg2:setOpacity(0)
    maskBg2:setAnchorPoint(ccp(0,0))
    maskBg2:setIsSallow(true) -- 点击事件透下去
    maskBg2:setPosition(ccp(0,groupSelf:getPositionY()-100))
    self.bgLayer:addChild(maskBg2,2)
    maskBg2:setVisible(true)
end

function acDouble112018SellDialog:tick( )
    local subGoldTb = acDouble112018VoApi:getScratchTb( )
    local subGold =0
    local otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(self.sellID)
    if subGoldTb and SizeOfTable(subGoldTb)>0 and subGoldTb["g"..whiShop] then
        if self.oldScratchTb["g"..whiShop]==nil or self.oldScratchTb["g"..whiShop] ~= tonumber(subGoldTb["g"..whiShop]) then
            self.oldScratchTb["g"..whiShop] = tonumber(subGoldTb["g"..whiShop])
            subGold = tonumber(subGoldTb["g"..whiShop])
            self.sellGold:setString(getlocal("activity_sgshop_sellShopGoldShow",{subGold}))
        end
    end
end

function acDouble112018SellDialog:eventHandler( handler,fn,idx,cel)

  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local larNums   = acDouble112018VoApi:getShowSelfAllNums(2,self.sellID)
    local needHeight = G_VisibleSizeHeight*0.18*larNums
    -- local needBgAddHeight =150
    -- if G_isIphone5() then
    --     needBgAddHeight =-100
    -- end
    return  CCSizeMake(G_VisibleSizeWidth-42,needHeight)-- -100
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()


    self:initSellTab(cell)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acDouble112018SellDialog:panicBack(idx,rewardData,costNum,halfNum,lastNums,subGold,initRewardTb)
    local vo=acDouble112018VoApi:getAcVo()
    subGold =tonumber(subGold)
    local halfNumOne=halfNum
    if subGold and subGold >0 then
        if halfNum-subGold >= math.floor(halfNum*(1-vo.rate)) then
            halfNumOne =halfNum-subGold
        else
            halfNumOne =halfNum -math.floor(halfNum*vo.rate)
        end
    end
    -- print("playerVo.gems<halfNumOne",playerVo.gems,halfNumOne)
    if playerVo.gems<halfNumOne then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem",{getlocal("notEnoughGem")}),30)
        do return end
    end
    local buyedShopTb = acDouble112018VoApi:getbuyShopNums()
    local otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(self.sellID)
    if buyedShopTb and SizeOfTable(buyedShopTb)>0 and  buyedShopTb[whiShop]["i"..idx]  and buyedShopTb[whiShop]["i"..idx] >=lastNums then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_sgshop_buyEndNums",{getlocal("activity_sgshop_buyEndNums")}),30)
        self.tv:reloadData()
        do return end
    end
    local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)--acDouble112018VoApi:getbuyShopNums( )
        if ret==true then
            if sData.data.double112018 then
                    acDouble112018VoApi:getAcVo():updateSpecialData(sData.data.double112018)
            end
            if sData.data.double112018.buyshop then
                 acDouble112018VoApi:setbuyShopNums(sData.data.double112018.buyshop)
            end
            
            acDouble112018VoApi.needUpdate=true
            -- print("yes~~~~~")
            local vo=acDouble112018VoApi:getAcVo()
            subGold =tonumber(subGold)
            if subGold and subGold >0 then
                if halfNum-subGold >= math.floor(halfNum*(1-vo.rate)) then
                    halfNum =halfNum-subGold
                else
                    halfNum =halfNum -math.floor(halfNum*vo.rate)
                end
            end
            local gems = playerVoApi:getGems()
            playerVoApi:setGems(gems-halfNum)
            if sData and sData.data and sData.data.double112018 then
                for k,v in pairs(rewardData) do
                    if v.type =="p" and v.key == "p601" then
                    else
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
                G_showRewardTip(initRewardTb,true)
                local voApi=acDouble112018VoApi
                local info=sData.data.double112018
                if info.qg then
                    voApi:setPanicedTab(info.qg )--设置本轮已抢购的tab
                end
                if info.dgem then
                    voApi:setNearScratchGold(info.dgem )--最近一次挂奖钱数
                end
                if info.shop then
                    voApi:setPanicedShopNums(info.shop)
                end
                if info.dg then
                    voApi:setScratchTb(info.dg)--更新刮刮奖 奖池的金币数量
                end
                if info.buyshop then
                    voApi:setbuyShopNums(info.buyshop)
                end
                self.tv:reloadData()

                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success",{getlocal("vip_tequanlibao_goumai_success")}),30)
            end
        else
            -- print("no~~~~~")
            local vo=acDouble112018VoApi:getAcVo()
            subGold =tonumber(subGold)
            if subGold and subGold >0 then
                if halfNum-subGold >= math.floor(halfNum*(1-vo.rate)) then
                    halfNum =halfNum-subGold
                else
                    halfNum =halfNum -math.floor(halfNum*vo.rate)
                end
            end
            local gems = playerVoApi:getGems()
            playerVoApi:setGems(gems-halfNum)
            if sData and sData.data and sData.data.double112018 then
                local voApi=acDouble112018VoApi
                local info=sData.data.double112018
                if info.qg then
                    voApi:setPanicedTab(info.qg )--设置本轮已抢购的tab
                end
                if info.dgem then
                    voApi:setNearScratchGold(info.dgem )--最近一次挂奖钱数
                end
                if info.shop then
                    voApi:setPanicedShopNums(info.shop)
                end
                if info.dg then
                    voApi:setScratchTb(info.dg)--更新刮刮奖 奖池的金币数量
                end
                if info.buyshop then
                    voApi:setbuyShopNums(info.buyshop)
                end
                self.tv:reloadData()
                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success",{getlocal("vip_tequanlibao_goumai_success")}),30)
            end
        end
    end
    socketHelper:double112018PanicBuying( getRawardCallback,"buy",whiShop,'i'..idx )
 end 


function acDouble112018SellDialog:dispose()
	self.tv=nil
	self.posTb=nil
	self.sellID=nil
	self.bgLayer=nil
	self.parent=nil
	self.showIndx=nil
	self.sellBtnTab ={}
	self.whiNum=nil
    self.sellGold=nil
    self.version =nil
end