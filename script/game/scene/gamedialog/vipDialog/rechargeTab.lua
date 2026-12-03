-- 充值界面的Tab
rechargeTab={}

function rechargeTab:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.parent=nil
	self.bgLayer=nil
	self.firstRechargeLabel=nil
	self.tv=nil
	self.layerNum=nil
	self.gems=0
	self.selectIndex=2
	self.rechargeBtn=nil
	self.isFirstRecharge=false
	self.bottomforbidSp=nil --底部遮挡层
	self.monthCardOpen=false
	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/iconGoldImage.plist")
	return nc
end



function rechargeTab:init(layerNum,parent,size)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self.bgLayer:setContentSize(size)

	local buygems=playerVoApi:getBuygems()
	if buygems==0 then
		self.isFirstRecharge=true
	elseif buygems>0 then
		self.isFirstRecharge=false
	end
	
	local hotSellCfg=playerCfg.recharge.hotSell
	self.selectIndex=tonumber(hotSellCfg[1])
	
	-- 查看是否开启军需卡功能（月卡）
	if(base.monthlyCardOpen==1 and platCfg.monthlyCardCfg[G_curPlatName()])then
		self.monthCardOpen = true
	end

	-- self.vipLevel=playerVoApi:getVipLevel()
	self:doUserHandler()
	self:initTableView()
	
	local function forbidClick()
	end
	local capInSet1 = CCRect(20, 20, 10, 10);
	self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet1,forbidClick)
	self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-3)
	self.bottomforbidSp:setAnchorPoint(ccp(0,0))
	self.bottomforbidSp:setVisible(false)
	self.bgLayer:addChild(self.bottomforbidSp)
	self:resetForbidLayer()

	return self.bgLayer
end
--顶部和底部的遮挡层
function rechargeTab:resetForbidLayer()
   local tvX,tvY=self.tv:getPosition()
   self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,tvY))
end

--设置对话框里的tableView
function rechargeTab:initTableView()
	local function callBack(...)
		return self:eventHandler(...)
	end
	local tvHight = G_VisibleSizeHeight-360
	local tvPosY = 90+(G_VisibleSizeHeight-350-tvHight)
	if self.monthCardOpen then
		tvHight = tvHight - 60
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,tvHight),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0.5,1))
	self.tv:setPosition(ccp(10,tvPosY))
    self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(110)
end

function rechargeTab:initFirstRecharge()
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
				-- 0604添加tv拖动判断
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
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

			local fontSize = 25
			if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="ru" then
				fontSize = 21
			end
			local nameLable = GetTTFLabelWrap(v.name.." x"..v.num,fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			if k==1 then
                local  name = getlocal("doubleGems")
                  if acFirstRechargeVoApi:getMulGems() and acFirstRechargeVoApi:getMulGems()>1 then
                    if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
                        name=tostring(acFirstRechargeVoApi:getMulGems()*100).."% Бонус"
                    else
                        name = getlocal("firstRechargeGems",{acFirstRechargeVoApi:getMulGems()+1})
                    end
                  end
				nameLable = GetTTFLabelWrap(name,fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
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
function rechargeTab:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
        local num
        if G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
            if self.isFirstRecharge==true then
                num=2
            else
                num=1
            end
        else
            local sortCfg=playerCfg.recharge.indexSort
            num=SizeOfTable(sortCfg)
        end

		return num
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,120)
		if self.isFirstRecharge==true then
			if idx==0 then
                if self:isShowOtherRecharge()==true then
                    tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,275+120*5)
                else
                    tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,275+120)
                end

			end
        else
            if idx==0 then
                if self:isShowOtherRecharge()==true then
                    tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,120*5)
                end
            end
		end

		return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        
        if G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" then
            if self.isFirstRecharge==true then
                if idx==0 then
                    local firstRechargeBg=self:initFirstRecharge()
                    -- 如果开启军需卡，则缩放cellWidth
                    if self.monthCardOpen == true then
                        firstRechargeBg:setScaleX(0.98)
                        firstRechargeBg:setPosition(ccp(18,130))
                    else
                        firstRechargeBg:setPosition(ccp(10,130))
                    end
                    firstRechargeBg:setAnchorPoint(ccp(0,0))
                    cell:addChild(firstRechargeBg,1)
                end
            end

        else
            
            if idx==0 and self:isShowOtherRecharge()==true then
                for i=1,4 do
                    local function rechargeClick()
                        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            PlayEffect(audioCfg.mouseClick)
                            require "luascript/script/game/scene/gamedialog/vipDialog/otherRechargeDialog"
                            local vd1 = otherRechargeDialog:new(i)
                            local vd = vd1:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,"Top Up",true,self.layerNum+1)
                            sceneGame:addChild(vd,self.layerNum+1)
                        end
                    end
                    local otherRechargeSP = LuaCCSprite:createWithFileName("in/otherRecharge"..i..".jpg",rechargeClick)
                    otherRechargeSP:setTouchPriority(-(self.layerNum-1)*20-2)
                    -- otherRechargeSP:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, 110))
                    otherRechargeSP:setPosition(ccp(10,10+120*i))
                    otherRechargeSP:setAnchorPoint(ccp(0,0))
                    cell:addChild(otherRechargeSP,1)
                end
            end
            local num = 0
            if self:isShowOtherRecharge()==true then
                num = 4
            end
            if self.isFirstRecharge==true then
                if idx==0 then
                    local firstRechargeBg=self:initFirstRecharge()
                    -- 如果开启军需卡，则缩放cellWidth
                    if self.monthCardOpen == true then
                        firstRechargeBg:setScaleX(0.98)
                        firstRechargeBg:setPosition(ccp(18,130+120*num))
                    else
                        firstRechargeBg:setPosition(ccp(10,130+120*num))
                    end
                    firstRechargeBg:setAnchorPoint(ccp(0,0))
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
            -- 如果开启军需卡，则缩放cellWidth
            if self.monthCardOpen == true then
                vipRechargeSprie:setScaleX(0.97)
                vipRechargeSprie:setPosition(ccp(19,10))
            else
                vipRechargeSprie:setPosition(ccp(10,10))
            end
            vipRechargeSprie:ignoreAnchorPointForPosition(false)
            vipRechargeSprie:setAnchorPoint(ccp(0,0))
            vipRechargeSprie:setIsSallow(false)
            vipRechargeSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            vipRechargeSprie:setTag(1001+index)
            cell:addChild(vipRechargeSprie)
            
            local checkBg = CCSprite:createWithSpriteFrameName("BtnCheckBg.png")
            checkBg:setAnchorPoint(ccp(0,0.5))
            checkBg:setPosition(ccp(25,cellHeight/2))
            vipRechargeSprie:addChild(checkBg,1)
            local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
            if tmpStoreCfg==nil then
                    tmpStoreCfg=localCfg
            end

            local mType=tmpStoreCfg["moneyType"][GetMoneyName()]
            local mPrice=tmpStoreCfg["money"][GetMoneyName()][idx+1]
            local priceStr =getlocal("buyGemsPrice",{mType,mPrice})
            if G_isKakao()==true then
                priceStr =getlocal("buyGemsPrice",{mPrice,mType})
            end
            local buyGemsPrice=GetTTFLabel(priceStr,28)
            buyGemsPrice:setAnchorPoint(ccp(1,0.5))
            buyGemsPrice:setPosition(ccp(self.bgLayer:getContentSize().width-60,cellHeight/2))
            vipRechargeSprie:addChild(buyGemsPrice,1)
            buyGemsPrice:setColor(G_ColorGreen)
            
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
                local posX = 280
                if G_curPlatName()=="9006001" or G_curPlatName()=="9006002" then
                    posX = 300
                end
                gemIcon:setPosition(ccp(posX,cellHeight/2))
            end
            gemIcon:setAnchorPoint(ccp(0.5,0.5))
            vipRechargeSprie:addChild(gemIcon,1)

            -------------------------金币显示方式不同---------------------------
            if G_curPlatName()=="9010001" then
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

                    local songLb=GetTTFLabel(getlocal("rechage_money_give"),33)
                    songLb:setAnchorPoint(ccp(0,0.5))
                    songLb:setPosition(ccp(buyGemsNum:getPositionX()+buyGemsNum:getContentSize().width*scale+5,cellHeight/2-5))
                    vipRechargeSprie:addChild(songLb,1)
                    songLb:setColor(G_ColorYellowPro)

                    local buyGemsNum2=GetBMLabel(tmpStoreCfg["gold"][idx+1]-mPrice*10,G_GoldFontSrc,20)
                    buyGemsNum2:setAnchorPoint(ccp(0,0.5))
                    buyGemsNum2:setPosition(ccp(songLb:getPositionX()+songLb:getContentSize().width+5,cellHeight/2-5))
                    buyGemsNum2:setScale(scale)
                    vipRechargeSprie:addChild(buyGemsNum2,1)
                    gemIcon:setPosition(ccp(360,cellHeight/2-5))
                else
                    gemIcon:setPosition(ccp(200,cellHeight/2-5))

                end
                -- gemIcon:setAnchorPoint(ccp(0,0.5))
                -- gemIcon:setPosition(ccp(buyGemsNum2:getPositionX()+buyGemsNum2:getContentSize().width*scale+5,cellHeight/2-5))

            else
                local buyGemsNum=GetBMLabel(tmpStoreCfg["gold"][idx+1],G_GoldFontSrc,30)
                buyGemsNum:setAnchorPoint(ccp(0,0.5))
                buyGemsNum:setPosition(ccp(95,cellHeight/2-5))
                vipRechargeSprie:addChild(buyGemsNum,1)
            end
            -----------------------------------------------------------------
            

            local hotSellCfg=playerCfg.recharge.hotSell
            local bestSellCfg=playerCfg.recharge.bestSell
            for k,v in pairs(hotSellCfg) do
                if tostring(index+1)==tostring(v) then
                    local hotIcon = CCSprite:createWithSpriteFrameName("BgHot.png")
                    hotIcon:setAnchorPoint(ccp(1,1))
                    hotIcon:setPosition(ccp(self.bgLayer:getContentSize().width-10,cellHeight+12))
                    vipRechargeSprie:addChild(hotIcon)
                    local hotText=getlocal("hotSell")
                    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                        hotText="حزمة رمضان القيمة"
                    end
                    local hotStr=GetTTFLabel(hotText,25)
                    hotStr:setPosition(getCenterPoint(hotIcon))
                    hotIcon:addChild(hotStr,1)
                end
            end
            for k,v in pairs(bestSellCfg) do
                
                if tostring(index+1)==tostring(v) then
                    local cheapIcon = CCSprite:createWithSpriteFrameName("BgCheap.png")
                    cheapIcon:setAnchorPoint(ccp(1,1))
                    cheapIcon:setPosition(ccp(self.bgLayer:getContentSize().width-10,cellHeight+14))
                    vipRechargeSprie:addChild(cheapIcon)
                    
                    local cheapStr=GetTTFLabel(getlocal("bestSell"),25)
                    cheapStr:setPosition(getCenterPoint(cheapIcon))
                    cheapIcon:addChild(cheapStr,1)
                end
            end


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

function rechargeTab:doUserHandler()
	local function rechargeHandler(tag,object)
		if G_checkClickEnable()==false then
			do
				return
			end
		end
		PlayEffect(audioCfg.mouseClick)
		if tag==444 then
		  require "luascript/script/game/scene/gamedialog/vipDialog/otherRechargeDialog"
	      local vd1 = otherRechargeDialog:new()
	      local vd = vd1:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,"Пополнение",true,self.layerNum+1)
	      sceneGame:addChild(vd,self.layerNum+1)
		  do return end
		end
		local specialFlag
		if(tag==333)then
			specialFlag=1
		else
			specialFlag=0
		end
		vipVoApi:gotoRecharge(self.selectIndex,self.layerNum,specialFlag)
	end
    self.rechargeBtn = GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge.png",rechargeHandler,nil,getlocal("recharge"),28);
	local rechargeBtnMenu = CCMenu:createWithItem(self.rechargeBtn)
	rechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	
	if G_curPlatName()=="efunandroidtw" or G_curPlatName()=="efunandroidnm" then --efun版
		rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,self.rechargeBtn:getContentSize().height/2+30))
		local function turnToOfficalHandler()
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
		local turnToOfficalBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",turnToOfficalHandler,nil,getlocal("turnToOffical"),28);

		local turnToOfficalBtnMenu=CCMenu:createWithItem(turnToOfficalBtn)
		turnToOfficalBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
		turnToOfficalBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,self.rechargeBtn:getContentSize().height/2+30))
		self.bgLayer:addChild(turnToOfficalBtnMenu)
	else
		rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.rechargeBtn:getContentSize().height/2+15))
	end
	if  (G_curPlatName()=="9009001") then --俄罗斯IOS
        if base.isPay1Open and base.isPay1Open==1 then
            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,self.rechargeBtn:getContentSize().height/2+20))
            local thirdRechargeBtn=GetButtonItem("BtnRecharge.png","BtnRecharge.png","BtnRecharge.png",rechargeHandler,333,getlocal("otherMethodForRecharge"),28)
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,self.rechargeBtn:getContentSize().height/2+20))
            self.bgLayer:addChild(thirdRechargeBtnMenu)
        end
    elseif G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then --俄罗斯Android
        if base.isAndroidPay and base.isAndroidPay==1 and playerVoApi:getPlayerLevel()>=10 then
            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/4,self.rechargeBtn:getContentSize().height/2+20))
            local thirdRechargeBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",rechargeHandler,333,getlocal("otherMethodForRecharge"),28)
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4,self.rechargeBtn:getContentSize().height/2+20))
            self.bgLayer:addChild(thirdRechargeBtnMenu)
        
        elseif base.isAndroidPay and base.isAndroidPay==2 and playerVoApi:getPlayerLevel()>=10 then
            if self.rechargeBtn and rechargeBtnMenu then
                self.rechargeBtn:removeFromParentAndCleanup(true)
                self.rechargeBtn=nil
                
                --rechargeBtnMenu::removeFromParentAndCleanup(true)
                --rechargeBtnMenu=nil
            end
            self.rechargeBtn = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",rechargeHandler,nil,getlocal("recharge"),28);
            rechargeBtnMenu = CCMenu:createWithItem(self.rechargeBtn)
            rechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            rechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.rechargeBtn:getContentSize().height/2+15))
            local thirdRechargeBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rechargeHandler,333,"Другие",28)
            --thirdRechargeBtn:setScaleX(btnScale)
            local thirdRechargeBtnMenu=CCMenu:createWithItem(thirdRechargeBtn)
            thirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            thirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*3/4+50,self.rechargeBtn:getContentSize().height/2+15))
            self.bgLayer:addChild(thirdRechargeBtnMenu)
            
            
            local otherthirdRechargeBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",rechargeHandler,444,"CMC",28)
           -- otherthirdRechargeBtn:setScaleX(btnScale)
            local otherthirdRechargeBtnMenu=CCMenu:createWithItem(otherthirdRechargeBtn)
            otherthirdRechargeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            otherthirdRechargeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width*1/4-50,self.rechargeBtn:getContentSize().height/2+15))
            self.bgLayer:addChild(otherthirdRechargeBtnMenu)
        
        end
        
	end
    if G_curPlatName()=="9011005" then
        local descLb=GetTTFLabelWrap("네이버 앱스토어를 설치해주세요",25,CCSizeMake(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setPosition(self.bgLayer:getContentSize().width/2,80)
        self.bgLayer:addChild(descLb)
        rechargeBtnMenu:setPosition(self.bgLayer:getContentSize().width/2,30)
    end
    self.bgLayer:addChild(rechargeBtnMenu)
	self:tick()
end

function rechargeTab:tick()
	-- if self.gems~=playerVoApi:getGems() then
	-- 	self.gems=playerVoApi:getGems()
	-- 	local vipRechargeStr = getlocal("have")..playerVoApi:getGems().."  "..getlocal("curVipLevel",{playerVoApi:getVipLevel()})
	-- 	if self.vipRechargeLabel==nil then
	-- 		self.vipRechargeLabel=GetTTFLabelWrap(vipRechargeStr,25,CCSizeMake(25*20, 30*6),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	-- 		self.vipRechargeLabel:setAnchorPoint(ccp(0,0.5))
	-- 		self.vipRechargeLabel:setPosition(ccp(30,G_VisibleSizeHeight-255))
	-- 		self.bgLayer:addChild(self.vipRechargeLabel)
	-- 	else
	-- 		self.vipRechargeLabel:setString(vipRechargeStr)
	-- 	end
	-- end
	
	
	-- local vipExp=playerVoApi:getVipExp()
	-- if self.vipExp~=vipExp then
	-- 	self.vipExp=vipExp	
	-- 	local vipLevel=playerVoApi:getVipLevel()
	-- 	local vipLevelCfg=Split(playerCfg.vipLevel,",")
	-- 	local gem4vipCfg=Split(playerCfg.gem4vip,",")
	-- 	local vipStr = ""
	-- 	if tostring(vipLevel) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
	-- 		vipStr = getlocal("richMan")
	-- 	else
	-- 		local nextVip=vipLevel+1
	-- 		local nextGem=gem4vipCfg[nextVip]
	-- 		local needGem=nextGem-self.vipExp
	-- 		--vipStr = getlocal("currentVip",{vipLevel})
	-- 		vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})
	-- 	end
	-- 	if self.vipDescLabel==nil then
	-- 		self.vipDescLabel=GetTTFLabelWrap(vipStr,25,CCSizeMake(25*15, 30*5),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	-- 		self.vipDescLabel:setAnchorPoint(ccp(0,0.5))
	-- 		self.vipDescLabel:setPosition(ccp(30,self.bgLayer:getContentSize().height-280))
	-- 		self.bgLayer:addChild(self.vipDescLabel,1)
	-- 	else
 -- 			self.vipDescLabel:setString(vipStr)
	-- 	end
	-- end

	-- local gem4vipCfg=Split(playerCfg.gem4vip,",")
	-- local nextVip=playerVoApi:getVipLevel()+1
 --    local nextGem=gem4vipCfg[nextVip]
 --    local needGem=nextGem-self.vipExp
	-- if needGem<0 and playerVoApi:getVipLevel()<playerVoApi:getMaxLvByKey("maxVip") then
 --    	local function callback(fn,data)
 --            local ret,sData=base:checkServerData(data)
 --            if ret==true then
 --                local nextVip=playerVoApi:getVipLevel()+1
	-- 	        local nextGem=gem4vipCfg[nextVip]
	-- 	        local needGem=nextGem-self.vipExp
	-- 	        local vipStr = ""
	-- 	        vipStr = vipStr..getlocal("nextVip",{needGem,nextVip})
	-- 	        if tostring(playerVoApi:getVipLevel()) == tostring(playerVoApi:getMaxLvByKey("maxVip")) then
	-- 		        vipStr = getlocal("richMan")
	-- 		    end
	-- 	        self.vipDescLabel:setString(vipStr)
	-- 	        local vipRechargeStr = getlocal("have")..playerVoApi:getGems().."  "..getlocal("curVipLevel",{playerVoApi:getVipLevel()})
	-- 	        self.vipRechargeLabel:setString(vipRechargeStr)

 --            end
 --        end
 --    	socketHelper:userefvip(callback)
 --    end
	
	-- if self.vipLevel and self.vipLevel~=playerVoApi:getVipLevel() then
	-- 	self.vipLevel=playerVoApi:getVipLevel()
	-- 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vipLevelUp",{playerVoApi:getVipLevel()}),28)
	-- end
	local buygems=playerVoApi:getBuygems()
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

function rechargeTab:isShowOtherRecharge()
    if (G_curPlatName()=="0" or G_curPlatName()=="9014002"  or G_curPlatName()=="9014005") and base.isAndroidPay and base.isAndroidPay>0 and playerVoApi:getPlayerLevel()>=10 then
        return true
    end
    return false
end

function rechargeTab:dispose()
	self.parent=nil
	self.bgLayer=nil
	self.firstRechargeLabel=nil
	self.tv=nil
	self.layerNum=nil
	self.gems=nil
	self.selectIndex=nil
	self.rechargeBtn=nil
	self.isFirstRecharge=nil
	self.bottomforbidSp=nil --底部遮挡层
	self.monthCardOpen=nil
	self=nil
end
