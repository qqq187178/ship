dailyDialog=commonDialog:new()

function dailyDialog:new()
    local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self
	
	self.characterSp=nil
	self.descBg=nil
	self.descLabel=nil
	self.backSprie=nil
	self.commonBoxTab={}
	self.seniorBoxTab={}
	self.canClick=true
	self.maskSp=nil
	self.freeBtn=nil
	self.upgradeBtn = nil
	self.playBtn=nil
	self.buyAndPlayBtn=nil
	self.costDescLabel=nil
	self.selectedBox=nil
	self.unlockSp=nil
	self.goldSp=nil
	self.gemsLabel=nil
	self.unlockLabel=nil

	self.isFree1=false
	self.isFree2=false
	if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end

    return nc
end

--设置或修改每个Tab页签
function dailyDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
         	tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         	tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end
end

--设置对话框里的tableView
function dailyDialog:initTableView()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-120,self.bgLayer:getContentSize().height-125),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    --self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    --self.tv:setPosition(ccp(10,40))
    --self.bgLayer:addChild(self.tv,1)
    --self.tv:setMaxDisToBottomOrTop(140)
	--self.panelLineBg:setVisible(false)
    
    if littleHelperGuide and littleHelperGuide.isGuiding==true then
        littleHelperGuide:toNextStep()
    end

	self:doUserHandler()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function dailyDialog:eventHandler(handler,fn,idx,cel)
	do return end	
end

--用户处理特殊需求,没有可以不写此方法
function dailyDialog:doUserHandler()
	local btnHeight=150
	local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
	local function touch()
	end
	local capInSet = CCRect(20, 20, 10, 10)
	if self.characterSp==nil then
        if platCfg.platCfgChangeGuideUI[G_curPlatName()] then
            self.characterSp=CCSprite:create("boatImage/guide/guide.png")
        else
            self.characterSp=CCSprite:createWithSpriteFrameName("GuideCharacter.png")
        end
		self.characterSp:setAnchorPoint(ccp(0,0))
		self.characterSp:setPosition(ccp(10,self.bgLayer:getContentSize().height-430))
		self.bgLayer:addChild(self.characterSp,2)
	end

	local ssx=G_VisibleSizeWidth-80
	local ssy=G_VisibleSizeHeight-300
	G_addHistoryBtn(3,self.bgLayer,self.layerNum,ssx,ssy)

	if self.descBg==nil then
	    self.descBg =LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",capInSet,touch)
	    self.descBg:setContentSize(CCSizeMake(280, 200))
	    self.descBg:setAnchorPoint(ccp(0,0))
	    self.descBg:setPosition(ccp(220,self.bgLayer:getContentSize().height-410))
	    self.bgLayer:addChild(self.descBg,1)
	end
	if self.descLabel==nil then
		self.descLabel=GetTTFLabelWrap(getlocal("lotteryCommonDesc"),G_t5,CCSizeMake(self.descBg:getContentSize().width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	    self.descLabel:setAnchorPoint(ccp(0,0.5))
	    self.descLabel:setPosition(ccp(10,self.descBg:getContentSize().height-60*1.5))
	    self.descBg:addChild(self.descLabel,1)
		-- self.descLabel:setColor(G_ColorGreen)
	else
		if self.selectedTabIndex==0 then
			self.descLabel:setString(getlocal("lotteryCommonDesc"))
		elseif self.selectedTabIndex==1 then
			self.descLabel:setString(getlocal("lotterySeniorDesc"))
		end
	end
	if self.backSprie==nil then
	    --self.backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touch)
		self.backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touch)
	    self.backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,self.bgLayer:getContentSize().height-470))
	    self.backSprie:setAnchorPoint(ccp(0,0))
	    self.backSprie:setPosition(ccp(30,40))
	    self.bgLayer:addChild(self.backSprie,1)
	end
	
	if self.maskSp==nil then
		local function tmpFunc()
	    end
	    self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
	    self.maskSp:setOpacity(255)
	    local size=CCSizeMake(self.backSprie:getContentSize().width,self.backSprie:getContentSize().height-25)
	    self.maskSp:setContentSize(size)
	    self.maskSp:setAnchorPoint(ccp(0.5,0.5))
	    self.maskSp:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height/2+5))
		self.maskSp:setIsSallow(true)
		self.maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
	    self.backSprie:addChild(self.maskSp,2)
	else
		self.maskSp:setVisible(true)
		self.maskSp:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height/2+5))
	end
	if self.costDescLabel==nil then
		local costStr=getlocal("lotteryCostDesc",{dailyVo.cost}).."\n"
		--[[
		local luckyCoins=dailyVoApi:getLuckyCoins()
		if luckyCoins==0 then
			costStr=costStr..getlocal("lotteryGemsDesc",{dailyVoApi:getGemsCost(self.selectedTabIndex+1)}).."\n"
		end
		]]
		costStr=costStr..getlocal("lotteryHasDesc",{dailyVoApi:getLuckyCoins()})
        local costDescSize=self.maskSp:getContentSize().width-120
        if G_getCurChoseLanguage()=="ru" then
            costDescSize=self.maskSp:getContentSize().width-40
        end
		self.costDescLabel=GetTTFLabelWrap(costStr,G_t5,CCSizeMake(costDescSize,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
	    self.costDescLabel:setAnchorPoint(ccp(0.5,0.5))
	    self.costDescLabel:setPosition(ccp(self.maskSp:getContentSize().width/2,320))
	    self.maskSp:addChild(self.costDescLabel,1)
	else
		local costStr=getlocal("lotteryCostDesc",{dailyVo.cost}).."\n"
		--[[
		local luckyCoins=dailyVoApi:getLuckyCoins()
		if luckyCoins==0 then
			costStr=costStr..getlocal("lotteryGemsDesc",{dailyVoApi:getGemsCost(self.selectedTabIndex+1)}).."\n"
		end
		]]
		costStr=costStr..getlocal("lotteryHasDesc",{dailyVoApi:getLuckyCoins()})
		self.costDescLabel:setString(costStr)
		self.costDescLabel:setPosition(ccp(self.maskSp:getContentSize().width/2,320))
		self.costDescLabel:setVisible(true)
	end
	if self.selectedBox~=nil then
		self.selectedBox:removeFromParentAndCleanup(true)
		self.selectedBox=nil
	end
	
	local unlockLevel=dailyVoApi:getUnlockLevel()
	self:setLockVisibleByIdx(false,2)
	if playerVoApi:getPlayerLevel()<unlockLevel then
		self:setLockVisibleByIdx(true,2)
		if self.selectedTabIndex==1 then
			self.characterSp:setVisible(false)
		    self.descBg:setVisible(false)
			self.backSprie:setVisible(false)
			self.maskSp:setVisible(false)
			
			if self.unlockLabel==nil then
				local unlockStr=getlocal("lotteryUnlock",{unlockLevel})
				self.unlockLabel=GetTTFLabelWrap(unlockStr,G_t5,CCSizeMake(self.maskSp:getContentSize().width-50,350),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			    self.unlockLabel:setAnchorPoint(ccp(0.5,0.5))
			    self.unlockLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-50))
			    self.bgLayer:addChild(self.unlockLabel,1)
			else
				self.unlockLabel:setVisible(true)
			end
			--[[
			if self.unlockSp==nil then
				local function tmpFunc()
			    end
			    self.unlockSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
			    self.unlockSp:setOpacity(255)
			    local size=CCSizeMake(self.backSprie:getContentSize().width,200)
			    self.unlockSp:setContentSize(size)
			    self.unlockSp:setAnchorPoint(ccp(0,0))
			    self.unlockSp:setPosition(ccp(30,self.bgLayer:getContentSize().height-410))
			    self.bgLayer:addChild(self.unlockSp,2)
				self.unlockSp:setVisible(true)
		
				local unlockStr=getlocal("lotteryUnlock",{unlockLevel})
				self.unlockLabel=GetTTFLabelWrap(unlockStr,25,CCSizeMake(self.maskSp:getContentSize().width-50,120),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			    self.unlockLabel:setAnchorPoint(ccp(0.5,0.5))
			    self.unlockLabel:setPosition(ccp(self.unlockSp:getContentSize().width/2,self.unlockSp:getContentSize().height/2))
			    self.unlockSp:addChild(self.unlockLabel,1)
			else
				self.unlockSp:setVisible(true)
			end
			]]
			do return end
		end
	else
		if self.selectedTabIndex==1 then
			self:setTabBtnEffect(false,2)
		else
			self:setTabBtnEffect(true,2)
		end
	end
	self.characterSp:setVisible(true)
    self.descBg:setVisible(true)
	self.backSprie:setVisible(true)
	if self.unlockLabel then
		self.unlockLabel:setVisible(false)
	end
	
	local function btnCallback(tag,object)
        PlayEffect(audioCfg.mouseClick)
		if tag>=4 then			--抽奖结束 确定按钮
			-- 移除抽奖的特效（粒子效果）
			self:removeLotteryParticle()
			if tag == 5 then
				local id = self.selectedTabIndex+1
                local function callbackUpgrade(fn,data)
                    if base:checkServerData(data)==true then
                        dailyVoApi:afterUpgrade(id)
                        self:doUserHandler()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acUpgradeBtn_upgradeSuc"),30)
                    end
                end
                socketHelper:upgradeDaily(id,callbackUpgrade)
			else
               self:doUserHandler()
			end
		else
			if tag==1 then		--免费
				self.maskSp:setVisible(false)
				self.maskSp:setPosition(ccp(10000,0))
				self.descLabel:setString(getlocal("lotteryBeginDesc"))
			elseif tag==2 then	--花费幸运币
				if dailyVoApi:coinLessNum(self.selectedTabIndex+1)>0 then
					do return end
				end
				self.maskSp:setVisible(false)
				self.maskSp:setPosition(ccp(10000,0))
				--self.descLabel:setString(getlocal("lotteryBeginDesc"))
				local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
				self.descLabel:setString(getlocal("lotteryBeginCostDesc",{dailyVo.cost,dailyVoApi:getLuckyCoins()}))
			elseif tag==3 then	--花费金币
				local diffGems=dailyVoApi:gemLessNum(self.selectedTabIndex+1)
				if diffGems>0 then
					local gemsCost=dailyVoApi:getGemsCost(self.selectedTabIndex+1)
					GemsNotEnoughDialog(nil,nil,diffGems,self.layerNum+1,gemsCost)
					do return end
				else
					local coinLessNum=dailyVoApi:coinLessNum(self.selectedTabIndex+1)
					if coinLessNum>0 then
						local function callbackBuyprop(fn,data)
		                    if base:checkServerData(data)==true then
                                --统计购买物品
                                statisticsHelper:buyItem("p47",propCfg["p47"].gemCost,coinLessNum,tonumber(propCfg["p47"].gemCost)*coinLessNum)
								if self.maskSp==nil then
									do return end
								end
								self.maskSp:setVisible(false)
								self.maskSp:setPosition(ccp(10000,0))
								--self.descLabel:setString(getlocal("lotteryBeginDesc"))
								local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
								self.descLabel:setString(getlocal("lotteryBeginCostDesc",{dailyVo.cost,dailyVoApi:getLuckyCoins()}))
		                    end
		                end
		                socketHelper:buyProc(47,callbackBuyprop,coinLessNum)
					end
				end
			end
			
		end
	end
	
	if self.freeBtn==nil then
		self.freeBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",btnCallback,1,getlocal("lotteryBtnFree"),G_t11,501)
	    self.freeBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu=CCMenu:createWithItem(self.freeBtn)
	    boxSpMenu:setPosition(ccp(self.maskSp:getContentSize().width/2,btnHeight))
	    boxSpMenu:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu,2)
		--self.freeBtn:setVisible(false)
	end
	if self.playBtn==nil then
		self.playBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",btnCallback,2,getlocal("lotteryBtnPlay"),25)
	    self.playBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu1=CCMenu:createWithItem(self.playBtn)
	    boxSpMenu1:setPosition(ccp(self.maskSp:getContentSize().width/2,btnHeight))
	    boxSpMenu1:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu1,2)
		--self.playBtn:setVisible(false)
	end
	if self.buyAndPlayBtn==nil then
		self.buyAndPlayBtn=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",btnCallback,3,getlocal("lotteryBtnBuyAndPlay"),25)
	    self.buyAndPlayBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu2=CCMenu:createWithItem(self.buyAndPlayBtn)
	    boxSpMenu2:setPosition(ccp(self.maskSp:getContentSize().width/2,btnHeight))
	    boxSpMenu2:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu2,2)
		--self.buyAndPlayBtn:setVisible(false)
	end
	if self.confirmBtn==nil then
		self.confirmBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",btnCallback,4,getlocal("confirm"),25)
	    self.confirmBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu3=CCMenu:createWithItem(self.confirmBtn)
	    boxSpMenu3:setPosition(ccp(self.maskSp:getContentSize().width/2,self.backSprie:getContentSize().height/2-180))
	    boxSpMenu3:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu3,2)
		--self.confirmBtn:setVisible(false)
	end

	if self.upgradeBtn==nil then
		self.upgradeBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",btnCallback,5,getlocal("acUpgradeBtn_lable"),25)
	    self.upgradeBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu1=CCMenu:createWithItem(self.upgradeBtn)
	    boxSpMenu1:setPosition(ccp(self.maskSp:getContentSize().width/2,btnHeight))
	    boxSpMenu1:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu1,2)
	end
	
	local diffGem=dailyVoApi:buyCoinNeedGems(self.selectedTabIndex+1)	
	if self.goldSp==nil then
	    self.goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
	    self.goldSp:setAnchorPoint(ccp(1,0.5))
	    self.goldSp:setPosition(ccp(self.maskSp:getContentSize().width/2-10,btnHeight+75))
	    self.maskSp:addChild(self.goldSp)
	end
	if self.gemsLabel==nil then
		self.gemsLabel=GetTTFLabel(diffGem,G_t11)
	    self.gemsLabel:setAnchorPoint(ccp(0,0.5))
	    self.gemsLabel:setPosition(ccp(self.maskSp:getContentSize().width/2+10-10,btnHeight+75))
	    self.maskSp:addChild(self.gemsLabel,1)
	end
	  
	local wSpace=177
	-- local hSpace=150
	-- if G_isIphone5() then
	-- 	hSpace=self.maskSp:getContentSize().height/4
	-- end
	local boxHeight=60
	--local hSpace=(self.maskSp:getContentSize().height-3*boxHeight)/4
	local hSpace=(self.maskSp:getContentSize().height)/3
	
	local scaleX=0.8
	local scaleY=0.8
	--local scale=0.8
	local scale=1

	-- 抽奖的爆炸特效
	local function showLotteryBombParticle(parent,pos)
		if parent then
			-- 按钮点击加粒子特效
	        local bombParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryBombParticle.plist")
	        bombParticleS.positionType=kCCPositionTypeFree
	        bombParticleS:setPosition(ccp(pos.x,pos.y))
	        bombParticleS:setAutoRemoveOnFinish(true) -- 自动移除
	        parent:addChild(bombParticleS,10)
		end
	end

	-- 抽奖的发光特效
	local function showLotteryLightParticle(parent,pos)
		if parent then
			if self.lightParticleS~=nil then
				self.lightParticleS:removeFromParentAndCleanup(true)
				self.lightParticleS = nil
			end
			-- 按钮点击加粒子特效
	        self.lightParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryLightParticle.plist")
	        self.lightParticleS.positionType=kCCPositionTypeFree
	        self.lightParticleS:setPosition(ccp(pos.x,pos.y))
	        self.lightParticleS:setScale(2)
	        parent:addChild(self.lightParticleS,1)
		end
	end

	-- 抽奖的亮晶晶特效
	local function showLotteryStarParticle(parent,pos)
		if parent then
			if self.starParticleS~=nil then
				self.starParticleS:removeFromParentAndCleanup(true)
				self.starParticleS = nil
			end
			-- 按钮点击加粒子特效
	        self.starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
	        self.starParticleS.positionType=kCCPositionTypeFree
	        self.starParticleS:setPosition(ccp(pos.x,pos.y))
	        self.starParticleS:setScale(1.5)
	        parent:addChild(self.starParticleS,5)
		end
	end

	local function lotteryCommonHandler(tag,object)
		if self.canClick==true then
			self.canClick=false
			local function lotteryCommonCallback(fn,data)
                local success,retTb=base:checkServerData(data)
				if success==true and retTb~=nil then
                    --统计使用物品
			        if retTb.data.ConsumeType~=3 then
			            statisticsHelper:useItem("p47",1)
			        end
					local award=retTb.data.awards
					if award==nil or SizeOfTable(award)==0 then
						do return end
					end
					
					local awardTab=FormatItem(award)
					local item = awardTab[1]
					local awardType=item.type

					local rewardStrTab={}
					local rewardStr=""
	                if item and item.name and item.num then	
						rewardStr = item.name.." x"..item.num.."\n"..getlocal(item.desc)
						self:chatSystemMessage(item)
					end
					if base.playIntegrateSwitch == 1 then
						eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
					end

					local index=tag-100
					local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
					--local awardPool=dailyVo.awardPool
					local awardPool=dailyVo.award
					local awardTab={}
					while SizeOfTable(awardTab)<9 do
						local randomNum=math.random(SizeOfTable(awardPool))
						if tostring(item.name)~=tostring(awardPool[randomNum].name) then
							table.insert(awardTab,awardPool[randomNum])
						end
						table.remove(awardPool,randomNum)
					end

					for k,v in pairs(self.commonBoxTab) do
						if self.commonBoxTab[k].itemSp~=nil then
							self.commonBoxTab[k].itemSp:removeFromParentAndCleanup(true)
							self.commonBoxTab[k].itemSp=nil
						end

						local itemSp = G_getItemIcon(awardTab[k], 100)
					    itemSp:setAnchorPoint(ccp(0.5,0.5))
					    itemSp:setPosition(getCenterPoint(self.commonBoxTab[k].lightSp))

					    self.commonBoxTab[k].lightSp:addChild(itemSp,1)
						--itemSp:setVisible(false)
						self.commonBoxTab[k].itemSp=itemSp
						
						self.commonBoxTab[k].boxSp:setEnabled(false)
						self.commonBoxTab[k].lightSp:setVisible(true)
						
						if index==k then
							self.commonBoxTab[k].boxSp:setEnabled(false)
							self.commonBoxTab[k].boxSpMenu:setVisible(false)

							if self.selectedBox~=nil then
								self.selectedBox:removeFromParentAndCleanup(true)
								self.selectedBox=nil
							end
							local buttonName1 = "CommonBox.png"
							local buttonName2 = "CommonBoxOpen.png"
							if platCfg.platCfgBMImage[G_curPlatName()]~=nil  then
								buttonName1="kunlunCommonBox.png"
								buttonName2="kunlunCommonBoxOpen.png"
							end
							local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
							--local posX=wSpace*((k-1)%3)+28+100*scale
							--local posY=self.backSprie:getContentSize().height/2-(hSpace-10)*(math.ceil(k/3)-2)+80-100*scale
							--local posY=self.backSprie:getContentSize().height-hSpace*(math.ceil(k/3)-1)-100*scale-15
							--local posY=hSpace*k+boxHeight/2+(math.ceil(k/3)-1)*boxHeight+boxHeight
							local posX,posY=self:getPosition(wSpace,hSpace,k,scale)
							-- 显示抽奖的粒子特效
							showLotteryBombParticle(self.backSprie,ccp(posX,posY))
						    boxSp:setAnchorPoint(ccp(0.5,0.5))
							boxSp:setEnabled(false)
						    self.selectedBox=CCMenu:createWithItem(boxSp)
						    self.selectedBox:setPosition(ccp(posX,posY))
						    self.selectedBox:setOpacity(0)
						    --self.selectedBox:setTouchPriority(-(self.layerNum-1)*20-3)
						    self.backSprie:addChild(self.selectedBox,3)
	
							local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
						    lightSp:setAnchorPoint(ccp(0.5,0.5))
						    lightSp:setPosition(getCenterPoint(boxSp))
						    boxSp:addChild(lightSp,1)
							--lightSp:setVisible(true)

							local itemSp = G_getItemIcon(item, 100)
							itemSp:setAnchorPoint(ccp(0.5,0.5))
							itemSp:setPosition(getCenterPoint(self.commonBoxTab[k].lightSp))

							lightSp:addChild(itemSp,1)
							
							local function playEndCallback()
								self.costDescLabel:setVisible(true)
								self.confirmBtn:setVisible(true)
								self.costDescLabel:setVisible(true)
								local posX,posY = self:getPosition(wSpace,hSpace,2,scale)
								showLotteryLightParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
								showLotteryStarParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
							end
							local delay=CCDelayTime:create(0.5)
							local posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							local mvTo0=CCMoveTo:create(0.3,ccp(posX,self.backSprie:getContentSize().height/2+100))
							
							local ms=2
					        local scaleTo=CCScaleTo:create(0.1,ms)
					        --local mvTo=CCMoveTo:create(0.3,ccp(wSpace+28+100*scale,self.backSprie:getContentSize().height/2-(hSpace-10)*(-1)+80-100*scale))
							posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							posX=(posX+8*ms)*ms
							--posY=(posY)*ms-30
							posY=(self.backSprie:getContentSize().height/2+160)*ms
							local mvTo=CCMoveTo:create(0.1,ccp(posX,posY))
							local carray=CCArray:create()
					        carray:addObject(mvTo)
					        carray:addObject(scaleTo)
					        local spawn=CCSpawn:create(carray)
							
							ms=1.3
							local scaleTo1=CCScaleTo:create(0.2,ms)
							posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							posX=(posX+7*ms)*ms
							local yDiff = 130
							if G_getCurChoseLanguage()=="fr" then
                                yDiff = 140
                            end
							posY=(self.backSprie:getContentSize().height/2+yDiff)*ms
							local mvTo1=CCMoveTo:create(0.2,ccp(posX,posY))
							local carray1=CCArray:create()
					        carray1:addObject(mvTo1)
					        carray1:addObject(scaleTo1)
					        local spawn1=CCSpawn:create(carray1)
							local callFunc=CCCallFuncN:create(playEndCallback)
							
						    local acArr=CCArray:create()
						    acArr:addObject(delay)
							acArr:addObject(mvTo0)
						    acArr:addObject(spawn)
							acArr:addObject(spawn1)
						    acArr:addObject(callFunc)
						    local seq=CCSequence:create(acArr)
						    self.selectedBox:runAction(seq)
						end
					end
					self.maskSp:setVisible(true)
					self.maskSp:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height/2+5))
					self.goldSp:setVisible(false)
					self.gemsLabel:setVisible(false)
					if awardType and awardType=="o" then
						self.descLabel:setString(getlocal("lotteryFinishTankDesc"))
					else
						self.descLabel:setString(getlocal("lotteryFinishDesc"))
					end
		
					self.freeBtn:setVisible(false)
					self.playBtn:setVisible(false)
					self.buyAndPlayBtn:setVisible(false)
					self.costDescLabel:setVisible(false)
					self.confirmBtn:setVisible(false)
					self.upgradeBtn:setVisible(false)
		
					self.costDescLabel:setPosition(ccp(self.maskSp:getContentSize().width/2,self.backSprie:getContentSize().height/2-55))
					self.costDescLabel:setString(rewardStr)
					self.costDescLabel:setVisible(false)
				
					self.canClick=true
				end
			end
			socketHelper:luckygoods(1,lotteryCommonCallback)
		end
	end
	local function lotterySeniorHandler(tag,object)
		if self.canClick==true then
			self.canClick=false
			local function lotterySeniorCallback(fn,data)
                local success,retTb=base:checkServerData(data)
				if success==true and retTb~=nil then
                    --统计使用物品

		        if retTb.data.ConsumeType~=3 then
		            statisticsHelper:useItem("p47",3)
		        end
					local award=retTb.data.awards
					
					if award.e ~= nil then-- 配件材料需要手动添加
						local material = {}
						material["e"] = award.e
						local needAdd = FormatItem(material)
						for k,v in pairs(needAdd) do
							G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
						end
					end

					local awardTab=FormatItem(award)
					local item = awardTab[1]
					local awardType=item.type

					local rewardStrTab={}
					local rewardStr=""
	                if item and item.name and item.num then	
						rewardStr = item.name.." x"..item.num.."\n"..getlocal(item.desc)
						self:chatSystemMessage(item)
					end
					if base.playIntegrateSwitch == 1 then
						eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
					end

					local index=tag-200
					local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
					--local awardPool=dailyVo.awardPool
					local awardPool=dailyVo.award
					local awardTab={}
					while SizeOfTable(awardTab)<9 do
						local randomNum=math.random(SizeOfTable(awardPool))
						if tostring(item.name)~=tostring(awardPool[randomNum].name) then
							table.insert(awardTab,awardPool[randomNum])
						end
						table.remove(awardPool,randomNum)
					end

					for k,v in pairs(self.seniorBoxTab) do
						if self.seniorBoxTab[k].itemSp~=nil then
							self.seniorBoxTab[k].itemSp:removeFromParentAndCleanup(true)
							self.seniorBoxTab[k].itemSp=nil
						end
						-- local pic=awardTab[k].pic
						local itemSp = G_getItemIcon(awardTab[k],100)--CCSprite:createWithSpriteFrameName(pic)
					    itemSp:setAnchorPoint(ccp(0.5,0.5))
					    itemSp:setPosition(getCenterPoint(self.seniorBoxTab[k].lightSp))
						-- if itemSp:getContentSize().width>100 then
						-- 	itemSp:setScaleX(100/itemSp:getContentSize().width*scale)
						-- 	itemSp:setScaleY(100/itemSp:getContentSize().height*scale)
						-- else
						-- 	itemSp:setScaleX(scale)
						-- 	itemSp:setScaleY(scale)
						-- end
					    self.seniorBoxTab[k].lightSp:addChild(itemSp,1)
						--itemSp:setVisible(false)
						self.seniorBoxTab[k].itemSp=itemSp
						
						self.seniorBoxTab[k].boxSp:setEnabled(false)
						self.seniorBoxTab[k].lightSp:setVisible(true)
						
						if index==k then
							self.seniorBoxTab[k].boxSp:setEnabled(false)
							self.seniorBoxTab[k].boxSpMenu:setVisible(false)

							if self.selectedBox~=nil then
								self.selectedBox:removeFromParentAndCleanup(true)
								self.selectedBox=nil
							end
							local buttonName1 = "SeniorBox.png"
							local buttonName2 = "SeniorBoxOpen.png"
							if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
								buttonName1="kunlunSeniorBox.png"
								buttonName2="kunlunSeniorBoxOpen.png"
							end
							local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
							--local posX=wSpace*((k-1)%3)+40
							--local posY=self.backSprie:getContentSize().height-hSpace*(math.ceil(k/3)-1)-28
							--local posX=wSpace*((k-1)%3)+28+100*scale
							--local posY=self.backSprie:getContentSize().height/2-(hSpace-10)*(math.ceil(k/3)-2)+80-100*scale
							local posX,posY=self:getPosition(wSpace,hSpace,k,scale)
							-- 显示抽奖的粒子特效
							showLotteryBombParticle(self.backSprie,ccp(posX,posY))
							boxSp:setAnchorPoint(ccp(0.5,0.5))
							boxSp:setEnabled(false)
						    self.selectedBox=CCMenu:createWithItem(boxSp)
						    self.selectedBox:setPosition(ccp(posX,posY))
						    self.selectedBox:setOpacity(0)
						    --self.selectedBox:setTouchPriority(-(self.layerNum-1)*20-3)
						    self.backSprie:addChild(self.selectedBox,3)
	
							local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
						    lightSp:setAnchorPoint(ccp(0.5,0.5))
						    lightSp:setPosition(getCenterPoint(boxSp))
						    boxSp:addChild(lightSp,1)
							--lightSp:setVisible(true)
							
							local itemSp = G_getItemIcon(item,100)--CCSprite:createWithSpriteFrameName(item.pic)
						    itemSp:setAnchorPoint(ccp(0.5,0.5))
						    itemSp:setPosition(getCenterPoint(self.seniorBoxTab[k].lightSp))
							-- if itemSp:getContentSize().width>100 then
							-- 	itemSp:setScaleX(100/itemSp:getContentSize().width*scale)
							-- 	itemSp:setScaleY(100/itemSp:getContentSize().height*scale)
							-- else
							-- 	itemSp:setScaleX(scale)
							-- 	itemSp:setScaleY(scale)
							-- end
							lightSp:addChild(itemSp,1)
							
							local function playEndCallback()
								self.costDescLabel:setVisible(true)
								self.confirmBtn:setVisible(true)
								self.costDescLabel:setVisible(true)
								local posX,posY = self:getPosition(wSpace,hSpace,2,scale)
								showLotteryLightParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
								showLotteryStarParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
							end
							local delay=CCDelayTime:create(0.5)
							local posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							local mvTo0=CCMoveTo:create(0.3,ccp(posX,self.backSprie:getContentSize().height/2+100))
							
							local ms=2
					        local scaleTo=CCScaleTo:create(0.1,ms)
					        --local mvTo=CCMoveTo:create(0.3,ccp(wSpace+28+100*scale,self.backSprie:getContentSize().height/2-(hSpace-10)*(-1)+80-100*scale))
							posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							posX=(posX+8*ms)*ms
							--posY=(posY)*ms-30
							posY=(self.backSprie:getContentSize().height/2+160)*ms
							local mvTo=CCMoveTo:create(0.1,ccp(posX,posY))
							local carray=CCArray:create()
					        carray:addObject(mvTo)
					        carray:addObject(scaleTo)
					        local spawn=CCSpawn:create(carray)
							
							ms=1.3
							local scaleTo1=CCScaleTo:create(0.2,ms)
							posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							posX=(posX+7*ms)*ms
							local yDiff = 130
							if G_getCurChoseLanguage()=="fr" then
                                yDiff = 140
                            end
							posY=(self.backSprie:getContentSize().height/2+yDiff)*ms
							
                            local mvTo1=CCMoveTo:create(0.2,ccp(posX,posY))
							local carray1=CCArray:create()
					        carray1:addObject(mvTo1)
					        carray1:addObject(scaleTo1)
					        local spawn1=CCSpawn:create(carray1)
							local callFunc=CCCallFuncN:create(playEndCallback)
							
						    local acArr=CCArray:create()
						    acArr:addObject(delay)
							acArr:addObject(mvTo0)
						    acArr:addObject(spawn)
							acArr:addObject(spawn1)
						    acArr:addObject(callFunc)
						    local seq=CCSequence:create(acArr)
						    self.selectedBox:runAction(seq)
						end
					end
					self.maskSp:setVisible(true)
					self.maskSp:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height/2+5))
					self.goldSp:setVisible(false)
					self.gemsLabel:setVisible(false)
					if awardType and awardType=="o" then
						self.descLabel:setString(getlocal("lotteryFinishTankDesc"))
					else
						self.descLabel:setString(getlocal("lotteryFinishDesc"))
					end
		
					self.freeBtn:setVisible(false)
					self.playBtn:setVisible(false)
					self.buyAndPlayBtn:setVisible(false)
					self.costDescLabel:setVisible(false)
					self.confirmBtn:setVisible(false)
					self.upgradeBtn:setVisible(false)
		
					self.costDescLabel:setPosition(ccp(self.maskSp:getContentSize().width/2,self.backSprie:getContentSize().height/2-55))
					self.costDescLabel:setString(rewardStr)
					self.costDescLabel:setVisible(false)
				
					self.canClick=true
				end
			end
			socketHelper:luckygoods(2,lotterySeniorCallback)
		end
	end
	
	local upgrade = dailyVoApi:checkIfNeedUpgrade(self.selectedTabIndex+1)
	if upgrade then
        self.upgradeBtn:setVisible(true)
        self.freeBtn:setVisible(false)
        self.playBtn:setVisible(false)
        self.buyAndPlayBtn:setVisible(false)
        self.goldSp:setVisible(false)
		self.gemsLabel:setVisible(false)
		self.costDescLabel:setString(getlocal("acUpgradeBtn_desc"))
	else
		local isFree,isVipFree=dailyVoApi:isFreeByType(self.selectedTabIndex+1)
		if isFree then
			self.freeBtn:setVisible(true)
			if self.selectedTabIndex==0 then
				tolua.cast(self.freeBtn:getChildByTag(501),"CCLabelTTF"):setString(getlocal("lotteryBtnFree"))
			elseif self.selectedTabIndex==1 then
				if isVipFree==true then
					tolua.cast(self.freeBtn:getChildByTag(501),"CCLabelTTF"):setString(getlocal("vip_special_use"))
				else
					tolua.cast(self.freeBtn:getChildByTag(501),"CCLabelTTF"):setString(getlocal("lotteryBtnSeniorFree"))
				end
			end
			self.playBtn:setVisible(false)
			self.buyAndPlayBtn:setVisible(false)
			if self.selectedTabIndex==0 then
				self.descLabel:setString(getlocal("lotteryCommonFreeDesc"))
			elseif self.selectedTabIndex==1 then
				self.descLabel:setString(getlocal("lotterySeniorFreeDesc"))
			end
			self.goldSp:setVisible(false)
			self.gemsLabel:setVisible(false)
			self.upgradeBtn:setVisible(false)
		else
			local diffCoins=dailyVoApi:coinLessNum(self.selectedTabIndex+1)
			--判断幸运币是否够
			if diffCoins>0 then
				self.freeBtn:setVisible(false)
				self.playBtn:setVisible(false)
				self.buyAndPlayBtn:setVisible(true)
				
				self.maskSp:setVisible(true)
				self.upgradeBtn:setVisible(false)
				self.maskSp:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height/2+5))
				if self.selectedTabIndex==0 then
					self.descLabel:setString(getlocal("lotteryCommonDesc"))
				elseif self.selectedTabIndex==1 then
					self.descLabel:setString(getlocal("lotterySeniorDesc"))
				end
				local diffGem1=dailyVoApi:buyCoinNeedGems(self.selectedTabIndex+1)
				if diffGem1>0 then
					self.goldSp:setVisible(true)
					self.gemsLabel:setVisible(true)
					self.gemsLabel:setString(diffGem1)
				end
			else
				self.freeBtn:setVisible(false)
				self.playBtn:setVisible(true)
				self.buyAndPlayBtn:setVisible(false)
				self.upgradeBtn:setVisible(false)
				
				self.maskSp:setVisible(false)
				self.maskSp:setPosition(ccp(10000,0))
				self.descLabel:setString(getlocal("lotteryBeginCostDesc",{dailyVo.cost,dailyVoApi:getLuckyCoins()}))
				self.goldSp:setVisible(false)
				self.gemsLabel:setVisible(false)
			end
		end
	end
	self.confirmBtn:setVisible(false)
	
	for i=1,9 do
		if self.selectedTabIndex==0 then
			if self.commonBoxTab==nil then
				self.commonBoxTab={}
			end
			if self.commonBoxTab[i]==nil then
				--local boxSp=GetButtonItem("kunlunCommonBox.png","kunlunCommonBox.png","kunlunCommonBoxOpen.png",lotteryCommonHandler,100+i,nil,nil)
				local buttonName1 = "CommonBox.png"
				local buttonName2 = "CommonBoxOpen.png"
				if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
					buttonName1="kunlunCommonBox.png"
					buttonName2="kunlunCommonBoxOpen.png"
				end
				local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
				boxSp:registerScriptTapHandler(lotteryCommonHandler)
				boxSp:setTag(100+i)
				
				--local posX=wSpace*((i-1)%3)+28+100*scale
				--local posY=self.backSprie:getContentSize().height-hSpace*(math.ceil(i/3)-1)-28
				--local posY=self.backSprie:getContentSize().height/2-(hSpace-10)*(math.ceil(i/3)-2)+80-100*scale
				local posX,posY=self:getPosition(wSpace,hSpace,i,scale)
			    boxSp:setAnchorPoint(ccp(0.5,0.5))
			    local boxSpMenu=CCMenu:createWithItem(boxSp)
			    boxSpMenu:setPosition(ccp(posX,posY))
			    boxSpMenu:setTouchPriority(-(self.layerNum-1)*20-3)
			    self.backSprie:addChild(boxSpMenu,1)
	
				local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp:setAnchorPoint(ccp(0.5,0.5))
			    lightSp:setPosition(getCenterPoint(boxSp))
			    boxSp:addChild(lightSp,1)
				lightSp:setVisible(false)
				table.insert(self.commonBoxTab,i,{boxSp=boxSp,boxSpMenu=boxSpMenu,lightSp=lightSp})
			else
				self.commonBoxTab[i].boxSpMenu:setVisible(true)
				self.commonBoxTab[i].boxSp:setEnabled(true)
				self.commonBoxTab[i].lightSp:setVisible(false)
			end
			if self.seniorBoxTab and SizeOfTable(self.seniorBoxTab)>0 then
				self.seniorBoxTab[i].boxSpMenu:setVisible(false)
			end
			if self.commonBoxTab[i].itemSp~=nil then
				self.commonBoxTab[i].itemSp:removeFromParentAndCleanup(true)
				self.commonBoxTab[i].itemSp=nil
			end
		elseif self.selectedTabIndex==1 then
			if self.seniorBoxTab==nil then
				self.seniorBoxTab={}
			end
			if self.seniorBoxTab[i]==nil then   
				--local boxSp=GetButtonItem("kunlunSeniorBox.png","kunlunSeniorBox.png","kunlunSeniorBoxOpen.png",lotterySeniorHandler,200+i,nil,nil)
				local buttonName1 = "SeniorBox.png"
				local buttonName2 = "SeniorBoxOpen.png"
				if platCfg.platCfgBMImage[G_curPlatName()]~=nil then
					buttonName1="kunlunSeniorBox.png"
					buttonName2="kunlunSeniorBoxOpen.png"
				end
				local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
				boxSp:registerScriptTapHandler(lotterySeniorHandler)
				boxSp:setTag(200+i)
				--local posX=wSpace*((i-1)%3)+40
				--local posY=self.backSprie:getContentSize().height-hSpace*(math.ceil(i/3)-1)-28
			    local posX,posY=self:getPosition(wSpace,hSpace,i,scale)
				boxSp:setAnchorPoint(ccp(0.5,0.5))
			    local boxSpMenu=CCMenu:createWithItem(boxSp)
			    boxSpMenu:setPosition(ccp(posX,posY))
			    boxSpMenu:setTouchPriority(-(self.layerNum-1)*20-3)
			    self.backSprie:addChild(boxSpMenu,1)
	
				local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
			    lightSp:setAnchorPoint(ccp(0.5,0.5))
			    lightSp:setPosition(getCenterPoint(boxSp))
			    boxSp:addChild(lightSp,1)
				lightSp:setVisible(false)
				table.insert(self.seniorBoxTab,i,{boxSp=boxSp,boxSpMenu=boxSpMenu,lightSp=lightSp})
			else
				self.seniorBoxTab[i].boxSpMenu:setVisible(true)
				self.seniorBoxTab[i].boxSp:setEnabled(true)
				self.seniorBoxTab[i].lightSp:setVisible(false)
			end
			if self.commonBoxTab and SizeOfTable(self.commonBoxTab)>0 then
				self.commonBoxTab[i].boxSpMenu:setVisible(false)
			end
			if self.seniorBoxTab[i].itemSp~=nil then
				self.seniorBoxTab[i].itemSp:removeFromParentAndCleanup(true)
				self.seniorBoxTab[i].itemSp=nil
			end
		end
	end
end
function dailyDialog:getPosition(wSpace,hSpace,index,scale)
	local posX=wSpace*((index-1)%3)+100*scale+10
	local posY=self.backSprie:getContentSize().height/2-(hSpace-10)*(math.ceil(index/3)-2)-100*scale+100
	return posX,posY
end

--点击tab页签 idx:索引
function dailyDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			self:removeLotteryParticle()
			--self.canClick=true
			v:setEnabled(false)
			self.selectedTabIndex=idx
			--self.tv:reloadData()
			self:doUserHandler()
		else
			v:setEnabled(true)
		end
	end
end

function dailyDialog:tick()
	-- if self.isFree1~=dailyVoApi:isFreeByType(1) then
	-- 	self.isFree1=dailyVoApi:isFreeByType(1)
	-- 	self:doUserHandler()
	-- end
	-- if self.isFree2~=dailyVoApi:isFreeByType(2) then
	-- 	self.isFree2=dailyVoApi:isFreeByType(2)
	-- 	self:doUserHandler()
	-- end
end

function dailyDialog:chatSystemMessage(item)
	-- local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
	-- if item and item.name and item.num and dailyVo.award2 then
	-- 	for k,v in pairs(dailyVo.award2) do
	-- 		if v and v.type == item.type and v.num == item.num and v.id == item.id then
    --             local awardType=item.type	
	-- 			if awardType=="p" then
					-- chatVoApi:sendSystemMessage(getlocal("chatSystemMessage5",{playerVoApi:getPlayerName(),item.name}))
					-- local pid="p"..item.id
					-- local prop=propCfg[pid]
					-- local nameData={key=prop.name,param={}}
					-- local message={key="chatSystemMessage5",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameData}}
					-- chatVoApi:sendSystemMessage(message)
				-- elseif awardType=="o" then
					-- chatVoApi:sendSystemMessage(getlocal("chatSystemMessage5",{playerVoApi:getPlayerName(),item.name.." x"..item.num}))
					-- local tank=tankCfg[item.id]
					-- local nameData={key=tank.name,param={}}
					-- local paramData={nameData,item.num}
					-- local msgData={key="item_number",param=paramData}
					-- local message={key="chatSystemMessage5",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),msgData}}
					-- chatVoApi:sendSystemMessage(message)
				-- elseif awardType == "e" then
				-- 	local accessoryProp=accessoryCfg.propCfg[item.id]
				-- 	local nameData={key=accessoryProp.name,param={}}
				-- 	local paramData={nameData,item.num}
				-- 	local msgData={key="item_number",param=paramData}
				-- 	local message={key="chatSystemMessage5",param={playerVoApi:getPlayerName(),msgData}}
				-- 	chatVoApi:sendSystemMessage(message)
	-- 			end
	-- 		end
	-- 	end
	-- end
end

function dailyDialog:removeLotteryParticle()
	if self.lightParticleS~=nil then
		self.lightParticleS:removeFromParentAndCleanup(true)
		self.lightParticleS = nil
	end
	if self.starParticleS~=nil then
		self.starParticleS:removeFromParentAndCleanup(true)
		self.starParticleS = nil
	end
end

function dailyDialog:dispose()
	if G_isPressedPkg()==false then
		CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
	  	CCTextureCache:sharedTextureCache():removeTextureForKeyForce("public/accessoryImage.pvr.ccz")
	else
	end
	self.characterSp=nil
	self.descBg=nil
	self.descLabel=nil
	self.backSprie=nil
	self.commonBoxTab=nil
	self.seniorBoxTab=nil
	self.canClick=nil
	self.maskSp=nil
	self.freeBtn=nil
	self.upgradeBtn = nil
	self.playBtn=nil
	self.buyAndPlayBtn=nil
	self.costDescLabel=nil
	self.selectedBox=nil
	self.unlockSp=nil
	self.goldSp=nil
	self.gemsLabel=nil
	self.unlockLabel=nil
	self.isFree1=nil
	self.isFree2=nil
    self=nil
end




