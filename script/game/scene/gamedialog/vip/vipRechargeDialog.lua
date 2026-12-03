--vipRechargeDialog=commonDialog:new()
vipRechargeDialog=smallDialog:new()

function vipRechargeDialog:new()
    local nc=smallDialog:new()
    setmetatable(nc,self)
    self.__index=self
	self.panelLineBg=nil
	self.closeBtn=nil
    self.vipRechargeLabel=nil
	self.firstRechargeLabel=nil
	self.tv=nil
	self.layerNum=nil
	self.gems=0
	
	self.selectIndex=2
	self.vipExp=-1
	self.vipDescLabel=nil
	self.gotoVipBtn=nil
	self.rechargeBtn=nil
	self.isFirstRecharge=false
	self.topforbidSp=nil 	--顶端遮挡层
	self.bottomforbidSp=nil --底部遮挡层
	self.vipLevel=nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconGoldImage.plist")


    return nc
end

function vipRechargeDialog:init(bgSrc,isfullScreen,size,fullRect,inRect,tabTb,subTabTb,closeBtnSrc,title,needRefresh,layerNum)
    --[[
            local function connectHandler(...)
              print("登录成功！！1！！！！")
              local function  callback()
              
              
              end
              socketHelper2:sendRequest("{}",callback,"user.cb",false)
              --socketHelper2:disConnect()
              --base:cancleWait()
              --base:cancleNetWait()
        end
        socketHelper2:socketConnect("192.168.8.204",3008,connectHandler)
    ]]
    isfullScreen=true
	if isfullScreen then
		size=CCSizeMake(640,G_VisibleSize.height)
	else
		size=CCSizeMake(600+30,900)
	end
	
	self.isTouch=false
    self.isUseAmi=true
	if layerNum then
		self.layerNum=layerNum
	else
		self.layerNum=4
	end
	local rect=size
	local function touchHander()

	end

	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
	self.dialogLayer=CCLayer:create()
	self.dialogLayer:setBSwallowsTouches(true)
	self.bgLayer=dialogBg
	self.bgSize=size
	self.bgLayer:setContentSize(size)
	self:show()

	local function touchDialog()

	end

	self.dialogLayer:addChild(self.bgLayer,1);
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)

	self.panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",inRect,touchHander)
	self.bgLayer:addChild(self.panelLineBg)
	if isfullScreen then
		self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
		self.panelLineBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-100))
	else
		self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
		self.panelLineBg:setContentSize(CCSizeMake(610,800))
	end

	local function close()
		PlayEffect(audioCfg.mouseClick)    
		self:close()
		self:dispose()
	end
	local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
	closeBtnItem:setPosition(0, 0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))

	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(rect.width-closeBtnItem:getContentSize().width,rect.height-closeBtnItem:getContentSize().height))
	self.bgLayer:addChild(self.closeBtn)

	local titleLb=GetTTFLabel(title,40)
	titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(ccp(size.width/2,size.height-titleLb:getContentSize().height/2-25))
	dialogBg:addChild(titleLb)

	local buygems=playerVoApi:getBuygems()
	if buygems==0 then
		self.isFirstRecharge=true
	elseif buygems>0 then
		self.isFirstRecharge=false
	end
	
	local hotSellCfg=playerCfg.recharge.hotSell
	self.selectIndex=tonumber(hotSellCfg[1])
	
	self.vipLevel=playerVoApi:getVipLevel()
	self:initTableView()
	self:doUserHandler()
	
	--以下代码处理上下遮挡层
	local function forbidClick()

	end
	local capInSet1 = CCRect(20, 20, 10, 10);
	self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
	self.topforbidSp:setTouchPriority(-(layerNum-1)*20-3)
	self.topforbidSp:setAnchorPoint(ccp(0,0))
	self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
	self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-3)
	self.bottomforbidSp:setAnchorPoint(ccp(0,0))
	local tvX,tvY=self.tv:getPosition()
	local topY=tvY+self.tv:getViewSize().height
	local topHeight=self.bgSize.height-topY
	self.topforbidSp:setContentSize(CCSize(rect.width,topHeight))
	self.topforbidSp:setPosition(0,topY)
	self.bgLayer:addChild(self.topforbidSp)

	self.bgLayer:addChild(self.bottomforbidSp)
	self:resetForbidLayer()
	self.topforbidSp:setVisible(false)
	self.bottomforbidSp:setVisible(false)
	--以上代码处理上下遮挡层

	local function touchLuaSpr()

	end
	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchLuaSpr);
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSize.height)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(0)
	touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
	self.bgLayer:addChild(touchDialogBg,1);
	
	base:addNeedRefresh(self)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    if G_curPlatName()=="androidlongzhong" or G_curPlatName()=="efunandroid360" or (G_curPlatName()=="efunandroidtw" and G_Version~=nil and G_Version>=2) or G_curPlatName()=="androidom2" then

        do
            return nil
        end
    end

    if platCfg.platCfgAppid[G_curPlatName()]==10315 or platCfg.platCfgAppid[G_curPlatName()]==10215 or platCfg.platCfgAppid[G_curPlatName()]==10615 or platCfg.platCfgAppid[G_curPlatName()]==11815  or platCfg.platCfgAppid[G_curPlatName()]==1028 then
        local url="http://tank-android-01.raysns.com/tankheroclient/clickpage.php?uid="..(playerVoApi:getUid()==nil and 0 or playerVoApi:getUid()).."&appid="..platCfg.platCfgAppid[G_curPlatName()].."&tm="..base.serverTime.."&tp=page"
        HttpRequestHelper:sendAsynHttpRequest(url,"")
        print("发送了*****",url)

    end

	return self.dialogLayer
end
--顶部和底部的遮挡层
function vipRechargeDialog:resetForbidLayer()
   local tvX,tvY=self.tv:getPosition()
   self.bottomforbidSp:setContentSize(CCSizeMake(self.bgSize.width,tvY))
end

--设置对话框里的tableView
function vipRechargeDialog:initTableView()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local tvHight
    if G_curPlatName()=="androiduc" or G_curPlatName()=="androidmuzhiwan" then
    	tvHight = self.bgLayer:getContentSize().height-290-50
    	local goldChargeLabel = GetTTFLabel(getlocal("chargeToGold",{1,8}),40)
    	goldChargeLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2,120))
    	self.bgLayer:addChild(goldChargeLabel,1)
    elseif G_curPlatName()=="5" or G_curPlatName()=="45" then
    	tvHight = self.bgLayer:getContentSize().height-290-50
    	local goldChargeLabel = GetTTFLabel("ID："..playerVoApi:getUid(),40)
    	goldChargeLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2,120))
    	self.bgLayer:addChild(goldChargeLabel,1)
    else
    	tvHight = self.bgLayer:getContentSize().height-290
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,tvHight),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0.5,1))
    self.tv:setPosition(ccp(10,90+(self.bgLayer:getContentSize().height-290-tvHight)))

    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(110)
end

function vipRechargeDialog:initFirstRecharge()
	local firstRechargeBg = CCSprite:createWithSpriteFrameName("ActivityBg.png")

	local titleLable = GetTTFLabel(getlocal("firstRechargeReward"),28)
	titleLable:setPosition(ccp(firstRechargeBg:getContentSize().width/2,firstRechargeBg:getContentSize().height-20))
	firstRechargeBg:addChild(titleLable,1)
	local firstGift=playerCfg.recharge.firstChargeGift
	local giftData=FormatItem(firstGift,true)
	local tempHeight = 0
	for k,v in pairs(giftData) do
		if v and v.pic and v.name then
			local awidth = k*(130+15)-37-27
			local aheight =0
			if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage()=="tw" then
				aheight=35
			else
				aheight = 65
			end
			local function showInfoHandler()
				if G_checkClickEnable()==false then
			        do
			            return
			        end
			    else
			    	base.setWaitTime=G_getCurDeviceMillTime()
			    end
			    if v and v.name and v.pic and v.num and v.desc then
			    	if v.key=="gems" or v.key=="gem" then
			    	else
			    		require "luascript/script/componet/propInfoDialog"
                        propInfoDialog:create(sceneGame,v,self.layerNum+1)
			    	end
			    end
			end
			local icon = LuaCCSprite:createWithSpriteFrameName(v.pic,showInfoHandler)
			icon:setAnchorPoint(ccp(0.5,0))
			icon:setPosition(ccp(awidth,aheight+40))
			firstRechargeBg:addChild(icon,1)
			if icon:getContentSize().width>100 then
				icon:setScaleX(100/150)
				icon:setScaleY(100/150)
			end
			icon:setTouchPriority(-(self.layerNum-1)*20-2)

			local nameLable = GetTTFLabelWrap(v.name.." x"..v.num,25,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			if k==1 then
              local  name = getlocal("doubleGems")
              if acFirstRechargeVoApi:getMulGems() and acFirstRechargeVoApi:getMulGems()>1 then
                  if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" then
                        name=tostring(acFirstRechargeVoApi:getMulGems()*100).."% Бонус"
                  else
                        name = getlocal("firstRechargeGems",{acFirstRechargeVoApi:getMulGems()+1})
                  end
              end
				nameLable = GetTTFLabelWrap(name,25,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			end
			nameLable:setAnchorPoint(ccp(0.5,1))
			nameLable:setPosition(ccp(awidth,aheight+40))
			firstRechargeBg:addChild(nameLable,1)
                
			if v.key=="gems" or v.key=="gem" then
				G_addRectFlicker(icon,1.4,1.4)
			end

			nameLable:setColor(G_ColorYellowPro)
			if tempHeight<aheight+35+nameLable:getContentSize().height then
				tempHeight = aheight+35+nameLable:getContentSize().height
			end
		end
	end
	return firstRechargeBg
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function vipRechargeDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		local sortCfg=playerCfg.recharge.indexSort
        return SizeOfTable(sortCfg)
    elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,120)
		if self.isFirstRecharge==true then
			if idx==0 then
				tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,275+120)
			end
		end
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		if self.isFirstRecharge==true then
			if idx==0 then
				local firstRechargeBg=self:initFirstRecharge()
				firstRechargeBg:setAnchorPoint(ccp(0,0))
				firstRechargeBg:setPosition(ccp(10,130))
				cell:addChild(firstRechargeBg,1)
			end
		end
		
		local index=idx
		local cellHeight=120-20
        local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(20, 20, 10, 10)
        local function cellClick(hd,fn,index1)
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
				self.selectIndex=tonumber(index1)-1000
				local recordPoint = self.tv:getRecordPoint()
				self.tv:reloadData()
				self.tv:recoverToRecordPoint(recordPoint)
            end
        end
		
		local vipRechargeSprie
        if self.selectIndex==(index+1) then
			vipRechargeSprie=LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBgSelect.png",CCRect(20, 20, 10, 10),cellClick)
		else
			vipRechargeSprie=LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",CCRect(20, 20, 10, 10),cellClick)
		end
		vipRechargeSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, 110))
        vipRechargeSprie:ignoreAnchorPointForPosition(false)
        vipRechargeSprie:setAnchorPoint(ccp(0,0))
        vipRechargeSprie:setPosition(ccp(10,10))
        vipRechargeSprie:setIsSallow(false)
        vipRechargeSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        vipRechargeSprie:setTag(1001+index)
        cell:addChild(vipRechargeSprie)
		
        --local vipRechargeSprie=LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20, 20, 10, 10),cellClick)
        local checkBg = CCSprite:createWithSpriteFrameName("BtnCheckBg.png")
        checkBg:setAnchorPoint(ccp(0,0.5))
        checkBg:setPosition(ccp(25,cellHeight/2))
        vipRechargeSprie:addChild(checkBg,1)
        local  tmpStoreCfg=platCfg.platCfgStoreCfg[G_curPlatName()]
        if tmpStoreCfg==nil then
                tmpStoreCfg=localCfg
        end

        local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
        local  mPrice=tmpStoreCfg["money"][GetMoneyName()][idx+1]
        local priceStr =getlocal("buyGemsPrice",{mType,mPrice})
        if G_curPlatName()=="13" or G_curPlatName()=="androidzsykonaver" or G_curPlatName()=="androidzsykoolleh" or G_curPlatName()=="androidzsykotstore" or G_curPlatName()=="androidzhongshouyouko" then
            priceStr =getlocal("buyGemsPrice",{mPrice,mType})
        end
        local buyGemsPrice=GetTTFLabel(priceStr,28)
        buyGemsPrice:setAnchorPoint(ccp(1,0.5))
        buyGemsPrice:setPosition(ccp(self.bgLayer:getContentSize().width-60,cellHeight/2))
        vipRechargeSprie:addChild(buyGemsPrice,1)
		buyGemsPrice:setColor(G_ColorGreen)
		
		--local buyGemsDiscount
		if tmpStoreCfg["goldPreferential"][idx+1]~="" then
	        local buyGemsDiscount=GetTTFLabel(getlocal("buyGemsDiscount",{tmpStoreCfg["goldPreferential"][idx+1]}),28)
	        buyGemsDiscount:setAnchorPoint(ccp(1,1))
	        buyGemsDiscount:setPosition(ccp(self.bgLayer:getContentSize().width-60,35))
	        buyGemsDiscount:setColor(G_ColorYellowPro)
            if platCfg.platCfgStoreShowDisCount[G_curPlatName()]==nil then
                vipRechargeSprie:addChild(buyGemsDiscount,1)
            end
        end
		
        if self.selectIndex==(index+1) then
	        local checkIcon = CCSprite:createWithSpriteFrameName("BtnCheck.png")
	        --checkIcon:setAnchorPoint(ccp(0,0.5))
	        checkIcon:setPosition(getCenterPoint(checkBg))
	        checkBg:addChild(checkIcon,1)
			buyGemsPrice:setColor(G_ColorWhite)
			if buyGemsDiscount~=nil then
				buyGemsDiscount:setColor(G_ColorWhite)
			end
		end

		local gemIcon
		if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
			local sortCfg=playerCfg.recharge.indexSort
        	local curIdx = sortCfg[index+1]
			local imageStrName="iconGold"..curIdx..".png"
        	gemIcon= CCSprite:createWithSpriteFrameName(imageStrName)
        	 gemIcon:setPosition(ccp(320,cellHeight/2))
		else
			gemIcon = CCSprite:createWithSpriteFrameName("GoldImage.png")
			 gemIcon:setPosition(ccp(280,cellHeight/2))
		end
       
        --gemIcon:setScaleX(0.78)
        --gemIcon:setScaleY(0.75)
        gemIcon:setAnchorPoint(ccp(0.5,0.5))
        --gemIcon:setPosition(ccp(320,cellHeight/2))
        vipRechargeSprie:addChild(gemIcon,1)

        --local buyGemsNum=GetTTFLabel(getlocal("buyGemsNum",{getlocal("buyGoldNum"..(idx+1))}),28)

		if  G_curPlatName()=="androidtencentyxb" then
			local scale = 0.6

			local str = tmpStoreCfg["gold"][idx+1]
			if idx>4 then
				str = tmpStoreCfg["gold"][idx+1]
			else
				str = mPrice*10
			end

			local buyGemsNum=GetBMLabel(str,G_GoldFontSrc,20)
	        buyGemsNum:setAnchorPoint(ccp(0,0.5))
	        buyGemsNum:setPosition(ccp(95,cellHeight/2-5))
	        vipRechargeSprie:addChild(buyGemsNum,1)
	        buyGemsNum:setScale(scale)

	        if idx<=1 then

		        local songLb=GetTTFLabel("送",33)
		        songLb:setAnchorPoint(ccp(0,0.5))
		        songLb:setPosition(ccp(buyGemsNum:getPositionX()+buyGemsNum:getContentSize().width*scale+5,cellHeight/2-5))
		        vipRechargeSprie:addChild(songLb,1)
				songLb:setColor(G_ColorYellowPro)

				local buyGemsNum2=GetBMLabel(tmpStoreCfg["gold"][idx+1]-mPrice*10,G_GoldFontSrc,20)
		        buyGemsNum2:setAnchorPoint(ccp(0,0.5))
		        buyGemsNum2:setPosition(ccp(songLb:getPositionX()+songLb:getContentSize().width+5,cellHeight/2-5))
		        buyGemsNum2:setScale(scale)
		        vipRechargeSprie:addChild(buyGemsNum2,1)
		        gemIcon:setPosition(ccp(360,cellHeight/2))
		    else
		    	gemIcon:setPosition(ccp(200,cellHeight/2))

	        end
	        -- gemIcon:setAnchorPoint(ccp(0,0.5))
	        -- gemIcon:setPosition(ccp(buyGemsNum2:getPositionX()+buyGemsNum2:getContentSize().width*scale+5,cellHeight/2-5))

		else
			local buyGemsNum=GetBMLabel(tmpStoreCfg["gold"][idx+1],G_GoldFontSrc,30)
	        buyGemsNum:setAnchorPoint(ccp(0,0.5))
	        buyGemsNum:setPosition(ccp(95,cellHeight/2-5))
	        vipRechargeSprie:addChild(buyGemsNum,1)
		end

		
		--[[
		local goldNumLabel=GetBMLabel(getlocal("buyGemsNum",{getlocal("buyGoldNum"..(idx+1))}),G_GoldFontSrc,30)
		goldNumLabel:setAnchorPoint(ccp(0,1))
		goldNumLabel:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height))
		--goldNumLabel:setVisible(false)
		goldNumLabel:setTag(11)
		tabBtnItem:addChild(goldNumLabel)
        ]]

		local hotSellCfg=playerCfg.recharge.hotSell
		local bestSellCfg=playerCfg.recharge.bestSell
		for k,v in pairs(hotSellCfg) do
			if tostring(index+1)==tostring(v) and (G_curPlatName()~="14" and G_curPlatName()~="androidkunlun1mobile" and G_curPlatName()~="androidkunlun" and G_curPlatName()~="androidkunlunz") and G_curPlatName()~="32" and G_curPlatName()~="androidklfy" then
		        local hotIcon = CCSprite:createWithSpriteFrameName("BgHot.png")
		        hotIcon:setAnchorPoint(ccp(1,1))
		        hotIcon:setPosition(ccp(self.bgLayer:getContentSize().width-10,cellHeight+12))
		        vipRechargeSprie:addChild(hotIcon)
				
		        local hotStr=GetTTFLabel(getlocal("hotSell"),25)
		        hotStr:setPosition(getCenterPoint(hotIcon))
		        hotIcon:addChild(hotStr,1)
			end
		end
		for k,v in pairs(bestSellCfg) do
			if tostring(index+1)==tostring(v) and (G_curPlatName()~="14" and G_curPlatName()~="androidkunlun1mobile" and G_curPlatName()~="androidkunlun" and G_curPlatName()~="androidkunlunz") and G_curPlatName()~="32" and G_curPlatName()~="androidklfy" then
		        local cheapIcon = CCSprite:createWithSpriteFrameName("BgCheap.png")
		        cheapIcon:setAnchorPoint(ccp(1,1))
		        cheapIcon:setPosition(ccp(self.bgLayer:getContentSize().width-10,cellHeight+14))
		        vipRechargeSprie:addChild(cheapIcon)
				
		        local cheapStr=GetTTFLabel(getlocal("bestSell"),25)
		        cheapStr:setPosition(getCenterPoint(cheapIcon))
		        cheapIcon:addChild(cheapStr,1)
			end
		end

		if G_curPlatName()=="androidwostore" and (idx==4 or idx==5) then
	        local hotIcon = CCSprite:createWithSpriteFrameName("BgHot.png")
	        hotIcon:setAnchorPoint(ccp(1,1))
	        hotIcon:setPosition(ccp(self.bgLayer:getContentSize().width-10,cellHeight+12))
	        vipRechargeSprie:addChild(hotIcon)
	        local hotStr=GetTTFLabel("话费一键支付",25)
	        hotStr:setPosition(getCenterPoint(hotIcon))
	        hotIcon:addChild(hotStr,1)

		end
    local VipNeedGoldCFG,nowRechargeGold,playerGetedGold
    nowRechargeGold =tonumber(tmpStoreCfg["gold"][idx+1])
    playerGetedGold =tonumber(playerVoApi:getBuygems())
    if(platCfg.platCfgPlayerVipCfg[G_curPlatName()]~=nil)then
      VipNeedGoldCFG=Split(platCfg.platCfgPlayerVipCfg[G_curPlatName()],",")
     else
      VipNeedGoldCFG=Split(playerCfg.gem4vip,",")
    end
    local vipIdx = 1 --vip等级计数
    for k,v in pairs(VipNeedGoldCFG) do
    	local num = tonumber(v)
    	if nowRechargeGold+playerGetedGold<num then
    		vipIdx= vipIdx-1   	
    		break
    	end
    	vipIdx = vipIdx+1
    end
	print("vip:",vipIdx,#VipNeedGoldCFG)
	if vipIdx >0 and vipIdx < #VipNeedGoldCFG-3 and vipIdx >playerVoApi:getVipLevel() then--全平台VIP最大为VIP10 所以需要#VipNeedGoldCFG-3
	    local nextVipIcon = CCSprite:createWithSpriteFrameName("Vip"..vipIdx..".png")
	    nextVipIcon:setAnchorPoint(ccp(1,1))
	    nextVipIcon:setPosition(ccp(vipRechargeSprie:getContentSize().width-10,cellHeight+10))
	    vipRechargeSprie:addChild(nextVipIcon,50)
	    nextVipIcon:setScale(0.8)

	    local vipUpIcon = CCSprite:createWithSpriteFrameName("upIcon.png")
	    vipUpIcon:setAnchorPoint(ccp(1,1))
	    vipUpIcon:setPosition(ccp(vipRechargeSprie:getContentSize().width-nextVipIcon:getContentSize().width*0.7-10,cellHeight-5))
	    vipRechargeSprie:addChild(vipUpIcon,50)
	    vipUpIcon:setRotation(15)
	    --vipUpIcon:setScale(0.7)	    

	end	

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

--用户处理特殊需求,没有可以不写此方法
function vipRechargeDialog:doUserHandler()
	--[[
    local vipRechargeStr = getlocal("have")..playerVoApi:getGems()
	self.gems=playerVoApi:getGems()
    self.vipRechargeLabel=GetTTFLabelWrap(vipRechargeStr,28,CCSizeMake(30*18, 30*5),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.vipRechargeLabel:setAnchorPoint(ccp(0,0.5))
    self.vipRechargeLabel:setPosition(ccp(40,self.bgLayer:getContentSize().height-185))
    self.bgLayer:addChild(self.vipRechargeLabel)
	
    --判断是否是首次充值 没充过值则显示下面这句话
    --if true then
        local firstRechargeStr = getlocal("buyGemsInfo")
        --vipRechargeStr = vipRechargeStr.."\n"..firstRechargeStr
	    self.firstRechargeLabel=GetTTFLabelWrap(firstRechargeStr,28,CCSizeMake(30*18, 30*5),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    self.firstRechargeLabel:setAnchorPoint(ccp(0,0.5))
	    self.firstRechargeLabel:setPosition(ccp(40,self.bgLayer:getContentSize().height-185-40))
	    self.bgLayer:addChild(self.firstRechargeLabel)
		self.firstRechargeLabel:setColor(G_ColorYellowPro)
		--end
	]]

    local function gotoVip(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        if newGuidMgr:isNewGuiding() then
        	do return end
        end
        require "luascript/script/game/scene/gamedialog/vipDialog"
        local vd1 = vipDialog:new();
        local vd = vd1:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("vipTitle"),true,4);
        sceneGame:addChild(vd,4);
        PlayEffect(audioCfg.mouseClick)
		self:close()
    end
    local textSize = 25
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
        textSize=20
    end
	self.gotoVipBtn = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoVip,nil,getlocal("gotoVip"),textSize);
	self.gotoVipBtn:setPosition(1,0)
	self.gotoVipBtn:setAnchorPoint(CCPointMake(0,0))

	local gotoVipBtnMenu = CCMenu:createWithItem(self.gotoVipBtn)
	gotoVipBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	
	gotoVipBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width-self.gotoVipBtn:getContentSize().width-25,self.bgLayer:getContentSize().height-200))
	self.bgLayer:addChild(gotoVipBtnMenu)
	
    local function rechargeHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        
        
   if platCfg.platCfgAppid[G_curPlatName()]==10315 or platCfg.platCfgAppid[G_curPlatName()]==10215 or platCfg.platCfgAppid[G_curPlatName()]==10615 or platCfg.platCfgAppid[G_curPlatName()]==11815 or platCfg.platCfgAppid[G_curPlatName()]==1028 then
        local url="http://tank-android-01.raysns.com/tankheroclient/clickpage.php?uid="..(playerVoApi:getUid()==nil and 0 or playerVoApi:getUid()).."&appid="..platCfg.platCfgAppid[G_curPlatName()].."&tm="..base.serverTime.."&tp=btn"
        HttpRequestHelper:sendAsynHttpRequest(url,"")

    end
        
        local curPlatformName = G_curPlatName()

        -- if curPlatformName=="androidkunlun" then
        --    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("betaNoRecharge"),28)
            
        --     do
        --         return
        --     end
        -- end

        if base.isPayOpen==0 then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("betaNoRecharge"),28)
            
            do
                return
            end

        end



        local  tmpStoreCfg=platCfg.platCfgStoreCfg[G_curPlatName()]
        if tmpStoreCfg==nil then
                tmpStoreCfg=localCfg
        end
        global.rechargeFailedNoticed=false --如果充值失败了是否要弹出失败面板 false:弹出  true:不弹
		local sortCfg=playerCfg.recharge.indexSort
		if sortCfg[self.selectIndex] then
            --统计充值
            local  mPrice=tmpStoreCfg["money"][GetMoneyName()][self.selectIndex]
            if G_judgeEncryption(self.selectIndex,mPrice)==true then
                do
                    return
                end
            end
           statisticsHelper:recharge("orderId",tonumber(mPrice),tonumber(sortCfg[self.selectIndex]),"appStore")
             CCUserDefault:sharedUserDefault():setStringForKey("UserOrderInfo",mPrice..","..sortCfg[self.selectIndex])
                  CCUserDefault:sharedUserDefault():flush()

            if PlatformManage~=nil then --判断是否存在PlatformManage类
                if G_isIOS()  then

                else

                	if platCfg.platSureBuy[G_curPlatName()]~=nil then

                		local function callBack()
                			local ext1=""
		                    if curPlatformName=="efunandroidtw" or curPlatformName=="efunandroiddny" then
		                        local shopItemArr={"one","two","three","four","five","six","seven","eight","nine","ten"} 
		                        ext1 = "pay"..shopItemArr[tonumber(sortCfg[self.selectIndex])]
		                    end
		                    local itemStr=""
                            if platCfg.platPaymentItemID[curPlatformName]~= nil then
                                itemStr=platCfg.platPaymentItemID[curPlatformName]
                            end
                            local itemId=itemStr..sortCfg[self.selectIndex]

		                    local itemDesc=getlocal(itemId.."_desc")
		                    local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(self.selectIndex)]

		                    local platLanTb=platCfg.platCfgStoreDesc[G_curPlatName()]
		                    if platLanTb~=nil then
		                        itemDesc=getlocal("daily_award_tip_3",{platCfg.platCfgStoreCfg[G_curPlatName()]["gold"][self.selectIndex]})
		                    end
		                    
		                    
		                    local theGoldNum=tmpStoreCfg["gold"][self.selectIndex]
		                    ext2 = theGoldNum
		                    if tag ==333 then  --俄罗斯安卓第三方支付按钮
		                        if curPlatformName=="efunandroiddny" then
		                            ext2 = "1"
		                        else
		                            ext1 = "1"
		                        end

		                    end
                            
                            local currency=GetMoneyName()

		                    AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,"",base.curZoneID,ext1,ext2);
                		end
                        
                        local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
                        local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(self.selectIndex)]
                        local moneyStr =getlocal("buyGemsPrice",{mType,mPrice})
                        if G_curPlatName()=="13" or G_curPlatName()=="androidzsykonaver" or G_curPlatName()=="androidzsykoolleh" or G_curPlatName()=="androidzsykotstore" or G_curPlatName()=="androidzhongshouyouko" then
                            moneyStr =getlocal("buyGemsPrice",{mPrice,mType})
                        end
	                	--local mPrice=tonumber(tmpStoreCfg["money"][GetMoneyName()][tonumber(self.selectIndex)])
	                    --local moneyStr=mPrice..GetMoneyName()
	       
	                    local goldNum=tmpStoreCfg["gold"][tonumber(self.selectIndex)]
	           		    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("sureBuy",{moneyStr,goldNum}),nil,self.layerNum+1)

	           		else

	                    local ext1=""
	                    if curPlatformName=="efunandroidtw" or curPlatformName=="efunandroiddny" then
	                        local shopItemArr={"one","two","three","four","five","six","seven","eight","nine","ten"} 
	                        ext1 = "pay"..shopItemArr[tonumber(sortCfg[self.selectIndex])]
	                    end
                        local itemStr=""
                        if platCfg.platPaymentItemID[curPlatformName]~= nil then
                            itemStr=platCfg.platPaymentItemID[curPlatformName]
                        end
	                    local itemId=itemStr..sortCfg[self.selectIndex]
	                    local itemDesc=getlocal(itemId.."_desc")
	                    local mPrice=tmpStoreCfg["money"][GetMoneyName()][tonumber(self.selectIndex)]

	                    local platLanTb=platCfg.platCfgStoreDesc[G_curPlatName()]
	                    if platLanTb~=nil then
	                        itemDesc=getlocal("daily_award_tip_3",{platCfg.platCfgStoreCfg[G_curPlatName()]["gold"][self.selectIndex]})
	                    end
	                    
	                    
	                    local theGoldNum=tmpStoreCfg["gold"][self.selectIndex]
	                    ext2 = theGoldNum
	                    if tag ==333 then  --俄罗斯安卓第三方支付按钮
	                        if curPlatformName=="efunandroiddny" then
	                            ext2 = "1"
	                        else
	                            ext1 = "1"
	                        end

	                    end
                        
                        local currency=GetMoneyName()

	                    AppStorePayment:shared():buyItemByTypeForAndroid(itemId,itemDesc,currency,mPrice,1,"",base.curZoneID,ext1,ext2);
	                end

                
                end
            else
                AppStorePayment:shared():buyItemByType(tonumber(sortCfg[self.selectIndex]))
            end

	        PlayEffect(audioCfg.mouseClick)
		end
    end


    

     if G_curPlatName()=="qihoo" then
            self.rechargeBtn = GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",rechargeHandler,nil,getlocal("recharge"),28);
     else
        	self.rechargeBtn = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge.png",rechargeHandler,nil,getlocal("recharge"),28);
     end
	--self.rechargeBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.rechargeBtn:getContentSize().height/2+20))
	local rechargeBtnMenu = CCMenu:createWithItem(self.rechargeBtn)
	rechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    
    if  G_curPlatName()=="efunandroidtw" or G_curPlatName()=="efunandroidnm" then --efun版
        rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,self.rechargeBtn:getContentSize().height/2+20))
        local function turnToOfficalHandler()
            --local cjson="{'action':'toOfficalWebSite','parms':{}}"
            local tmpTb={}
            tmpTb["action"]="toOfficalWebSite"
            tmpTb["parms"]={}
            tmpTb["parms"]["username"]=playerVoApi:getPlayerName()
            tmpTb["parms"]["uselv"]=playerVoApi:getPlayerLevel()
            tmpTb["parms"]["zoneid"]=tonumber(base.curZoneID)
            tmpTb["parms"]["gameid"]=playerVoApi:getUid()
            tmpTb["parms"]["svrname"]=base.curZoneServerName
            local cjson=G_Json.encode(tmpTb)
            
            G_accessCPlusFunction(cjson)
        end
        local turnToOfficalBtn=GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",turnToOfficalHandler,nil,getlocal("turnToOffical"),28);
        
        local turnToOfficalBtnMenu=CCMenu:createWithItem(turnToOfficalBtn)
        turnToOfficalBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        turnToOfficalBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,self.rechargeBtn:getContentSize().height/2+20))
        self.bgLayer:addChild(turnToOfficalBtnMenu)
    else
        rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.rechargeBtn:getContentSize().height/2+20))
    end
    
    
    if G_curPlatName()=="androidzhongshouyouru" and playerVoApi:getPlayerLevel()>=10 and G_Version>=2 then --俄罗斯安卓
        rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,self.rechargeBtn:getContentSize().height/2+20))
        local thirdRechargeBtn=GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",rechargeHandler,333,getlocal("otherMethodForRecharge"),28);
        
        local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
        thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,self.rechargeBtn:getContentSize().height/2+20))
        self.bgLayer:addChild(thirdRechargeBtnMenu)
    end
    if G_curPlatName()=="efunandroiddny" and G_Version>=2 then --东南亚
        local thetmpTb={}
        thetmpTb["action"]="getChannel"
        local thecjson=G_Json.encode(thetmpTb)
        local thechannelid = G_accessCPlusFunction(thecjson)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dnyBtn.plist")

        if  thechannelid == "19" then

        	self.rechargeBtn = GetButtonItem("dnyBtn.png","dnyBtn.png","dnyBtn.png",rechargeHandler,nil,"Pay by MOLPoints",28);
	--self.rechargeBtn:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.rechargeBtn:getContentSize().height/2+20))
			rechargeBtnMenu = CCMenu:createWithItem(self.rechargeBtn)
			rechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)

            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,self.rechargeBtn:getContentSize().height/2+20))
            local thirdRechargeBtn=GetButtonItem("dnyBtn.png","dnyBtn.png","dnyBtn.png",rechargeHandler,333,"Redeem MOLPoints Card($0.99=60 Gold)",28);
            self.tv:setPosition(ccp(999999,666666))

            local y1 = 250
            local y2 = 350
            if self.isFirstRecharge==true then
				local firstRechargeBg=self:initFirstRecharge()
				firstRechargeBg:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height-350))
				self.bgLayer:addChild(firstRechargeBg,1)
				y1 = 550
            	y2 = 650
			end
            
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,self.rechargeBtn:getContentSize().height/2+20))
            self.bgLayer:addChild(thirdRechargeBtnMenu)

            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-y1))
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-y2))

        elseif thechannelid == "2" or thechannelid == "14" or thechannelid == "15"  then
			rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,self.rechargeBtn:getContentSize().height/2+20))
            local thirdRechargeBtn=GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",rechargeHandler,333,getlocal("otherMethodForRecharge"),28);
            
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,self.rechargeBtn:getContentSize().height/2+20))
            self.bgLayer:addChild(thirdRechargeBtnMenu)
        end
    end

    self.bgLayer:addChild(rechargeBtnMenu)
	
	self:tick()
end

function vipRechargeDialog:tick()
	if self.gems~=playerVoApi:getGems() then
		self.gems=playerVoApi:getGems()
		local vipRechargeStr = getlocal("have")..playerVoApi:getGems().."  "..getlocal("curVipLevel",{playerVoApi:getVipLevel()})
		if self.vipRechargeLabel==nil then
		    self.vipRechargeLabel=GetTTFLabelWrap(vipRechargeStr,25,CCSizeMake(25*20, 30*6),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		    self.vipRechargeLabel:setAnchorPoint(ccp(0,0.5))
		    self.vipRechargeLabel:setPosition(ccp(30,self.bgLayer:getContentSize().height-185))
		    self.bgLayer:addChild(self.vipRechargeLabel)
		else
			self.vipRechargeLabel:setString(vipRechargeStr)
		end
	end
	
	local buygems=playerVoApi:getBuygems()
	local vipExp=playerVoApi:getVipExp()
	if self.vipExp~=vipExp then
		self.vipExp=vipExp	
	    local vipLevel=playerVoApi:getVipLevel()
	    local vipLevelCfg=Split(playerCfg.vipLevel,",")
	    local gem4vipCfg=Split(playerCfg.gem4vip,",")
	    local vipStr = ""
	    if tostring(vipLevel) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
	        vipStr = getlocal("richMan")
	    else
	        local nextVip=vipLevel+1
	        local nextGem=gem4vipCfg[nextVip]
	        local needGem=nextGem-self.vipExp
	        --vipStr = getlocal("currentVip",{vipLevel})

	        vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})

	        
	    end
		if self.vipDescLabel==nil then
		    self.vipDescLabel=GetTTFLabelWrap(vipStr,25,CCSizeMake(25*15, 30*5),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
		    self.vipDescLabel:setAnchorPoint(ccp(0,0.5))
		    self.vipDescLabel:setPosition(ccp(30,self.bgLayer:getContentSize().height-205))
		    self.bgLayer:addChild(self.vipDescLabel,1)
		else
 		    self.vipDescLabel:setString(vipStr)
		end
	end
	local gem4vipCfg=Split(playerCfg.gem4vip,",")
	local nextVip=playerVoApi:getVipLevel()+1
    local nextGem=gem4vipCfg[nextVip]
    local needGem=nextGem-self.vipExp
	if needGem<0 and playerVoApi:getVipLevel()<playerVoApi:getMaxLvByKey("maxVip") then
    	local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local nextVip=playerVoApi:getVipLevel()+1
		        local nextGem=gem4vipCfg[nextVip]
		        local needGem=nextGem-self.vipExp
		        local vipStr = ""
		        vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})
		        if tostring(playerVoApi:getVipLevel()) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
			        vipStr = getlocal("richMan")
			    end
		        self.vipDescLabel:setString(vipStr)
		        local vipRechargeStr = getlocal("have")..playerVoApi:getGems().."  "..getlocal("curVipLevel",{playerVoApi:getVipLevel()})
		        self.vipRechargeLabel:setString(vipRechargeStr)

            end
        end
    	socketHelper:userefvip(callback)
    end
	
	if self.vipLevel and self.vipLevel~=playerVoApi:getVipLevel() then
		self.vipLevel=playerVoApi:getVipLevel()
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vipLevelUp",{playerVoApi:getVipLevel()}),28)
	end
	
	if buygems==0 and self.isFirstRecharge==false then
		if self.tv~=nil then
			self.isFirstRecharge=true
			self.tv:reloadData()
		end
	elseif buygems>0 and self.isFirstRecharge==true then
		if self.tv~=nil then
			self.isFirstRecharge=false
			self.tv:reloadData()
		end
	end
end

function vipRechargeDialog:dispose()
	self.panelLineBg=nil
	self.closeBtn=nil
    self.vipRechargeLabel=nil
	self.firstRechargeLabel=nil
	self.tv=nil
	self.layerNum=nil
	self.gems=nil
	self.selectIndex=nil
	self.vipExp=nil
	self.vipDescLabel=nil
	self.gotoVipBtn=nil
	self.rechargeBtn=nil
	self.isFirstRecharge=nil
	self.topforbidSp=nil
	self.bottomforbidSp=nil
	self.vipLevel=nil
    self=nil
end






