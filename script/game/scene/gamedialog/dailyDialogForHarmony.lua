--大陆审核版幸运抽奖
dailyDialogForHarmony=commonDialog:new()

function dailyDialogForHarmony:new()
    local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self
	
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

	CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")

    G_addFlickerPlist()

    --新加字段
    self.descLabel2=nil --等待点击宝箱时的提示文字
    self.costNameLb=nil
	self.costValueLb=nil

    self.showRewardTb = nil--展示的奖励
    self.sureGetReward = nil --一定会获得的物品
    self.getRewardLb = nil--获得物品的提示文本框
    return nc
end

--设置或修改每个Tab页签
function dailyDialogForHarmony:resetTab()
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
function dailyDialogForHarmony:initTableView()
	local systemCfg = G_getShenHeAward("daily",true)
	self.sureGetReward = FormatItem(systemCfg)[1]

    self.rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_reward_bg.png",CCRect(40, 40, 10, 10),function()end)--CCSprite:createWithSpriteFrameName("7daysBg.png")--createRole_nameBg.png
    self.rewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-160,160))
    self.rewardBg:setAnchorPoint(ccp(0,1))
    self.rewardBg:setPosition(30,G_VisibleSizeHeight - 200)
    self.bgLayer:addChild(self.rewardBg)

    local rewardLb=GetTTFLabel(getlocal("harmony_lotteryrewardLb"),25)
    rewardLb:setAnchorPoint(ccp(0.5,0))
    rewardLb:setPosition(ccp(self.rewardBg:getContentSize().width*0.5,self.rewardBg:getContentSize().height + 4))
    self.rewardBg:addChild(rewardLb)
    rewardLb:setColor(G_ColorYellow2)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.rewardBg:getContentSize().width-30,120),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,(self.rewardBg:getContentSize().height - 120)/2))
    self.rewardBg:addChild(self.tv,3)
    self.tv:setMaxDisToBottomOrTop(0)
    
    if littleHelperGuide and littleHelperGuide.isGuiding==true then
        littleHelperGuide:toNextStep()
    end

    local ssx=G_VisibleSizeWidth-80
	local ssy=G_VisibleSizeHeight-260
	G_addHistoryBtn(3,self.bgLayer,self.layerNum,ssx,ssy)

	self:updateContent()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function dailyDialogForHarmony:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
        local cNum=0
        if self.showRewardTb then
        	cNum = SizeOfTable(self.showRewardTb)
        end
        return cNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(120,120)
	    return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemCfg = self.showRewardTb[idx+1]
        
        if itemCfg then
        	-- print("~~~~~~~~~~~itemCfg: ", idx, itemCfg.id, itemCfg.index,itemCfg.isflash)
        	local function isShowInfo( ... )
        		if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		            return true
		        end
		        return false
        	end
	        local itemIcon = G_getItemIcon(itemCfg,110,true,self.layerNum+1,isShowInfo)
	        itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
	        itemIcon:setAnchorPoint(ccp(0.5,0.5))
	        itemIcon:setPosition(ccp(60,60))
	        itemIcon:setTag(idx + 10)
	        cell:addChild(itemIcon)
            
            local isflash = itemCfg.isflash
            if isflash then
				G_addRectFlicker2(cell,1.4,1.4,isflash,nil,ccp(60,60))
			end
		end
       return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        elseif littleHelperGuide and littleHelperGuide:isNewGuiding()==true then
          return 0
        else
            return 1
        end
    end
end

function dailyDialogForHarmony:updateContent()
	if self.selectedBox~=nil then
		self.selectedBox:removeFromParentAndCleanup(true)
		self.selectedBox=nil
	end
	
	if(self.rateBtn)then
		self.rateBtn:removeFromParentAndCleanup(true)
	end
	if(self.selectedTabIndex==0)then
		self.rateBtn = G_addRateBtn(self.bgLayer,"xytb1",self.layerNum)
	elseif(self.selectedTabIndex==1)then
		self.rateBtn = G_addRateBtn(self.bgLayer,"xytb2",self.layerNum)
	end

	local btnHeight=150
	local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
	if dailyVo and dailyVo.award3 then
		self.showRewardTb = dailyVo.award3
	end
	local unlockLevel=dailyVoApi:getUnlockLevel()
	self:setLockVisibleByIdx(false,2)
	if playerVoApi:getPlayerLevel()<unlockLevel then
		self:setLockVisibleByIdx(true,2)
		if self.selectedTabIndex==1 then
			if(self.rateBtn)then
				self.rateBtn:setVisible(false)
			end
			if self.descLabel then
			    self.descLabel:setVisible(false)
			end

			if self.backSprie then
				self.backSprie:setVisible(false)
			end

			if self.maskSp then
				self.maskSp:setVisible(false)
			end

			if self.descLabel2 then
				self.descLabel2:setVisible(false)
			end

			if self.getRewardLb then
				self.getRewardLb:setVisible(false)
			end

			self.rewardBg:setVisible(false)
			
			if self.unlockLabel==nil then
				local unlockStr=getlocal("harmony_lotteryUnlock",{unlockLevel})
				self.unlockLabel=GetTTFLabelWrap(unlockStr,25,CCSizeMake(self.maskSp:getContentSize().width-50,350),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
			    self.unlockLabel:setAnchorPoint(ccp(0.5,0.5))
			    self.unlockLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-50))
			    self.bgLayer:addChild(self.unlockLabel,1)
			else
				self.unlockLabel:setVisible(true)
			end
			do return end
		else
			if(self.rateBtn)then
				self.rateBtn:setVisible(true)
			end
			if self.unlockLabel then
				self.unlockLabel:setVisible(false)
			end
			self.rewardBg:setVisible(true)
			self.tv:reloadData()
		end
	else
		if self.unlockLabel then
			self.unlockLabel:setVisible(false)
		end
		self.rewardBg:setVisible(true)
		self.tv:reloadData()
		if self.selectedTabIndex==1 then
			self:setTabBtnEffect(false,2)
		else
			self:setTabBtnEffect(true,2)
		end
	end


	local function touch()
	end

	if self.backSprie==nil then
		self.backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touch)
	    self.backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60,self.rewardBg:getPositionY() - self.rewardBg:getContentSize().height - 50))
	    self.backSprie:setAnchorPoint(ccp(0,0))
	    self.backSprie:setPosition(ccp(30,40))
	    self.bgLayer:addChild(self.backSprie,4)
	else
		self.backSprie:setVisible(true)
	end

	if self.descLabel2==nil then
		self.descLabel2=GetTTFLabelWrap(getlocal("lotteryHarmonyCDesc",{self.sureGetReward.name}),21,CCSizeMake(self.bgLayer:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    self.descLabel2:setAnchorPoint(ccp(0.5,0.5))
	    self.descLabel2:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height-50))
	    self.backSprie:addChild(self.descLabel2,2)
		self.descLabel2:setColor(G_ColorYellow2)
        
        local costNameLb = GetTTFLabel(getlocal("lotteryHarmonyHasDesc"),25)
	    costNameLb:setAnchorPoint(ccp(0,0.5))
	    self.descLabel2:addChild(costNameLb)
	    costNameLb:setTag(1)
	    costNameLb:setVisible(false)

	    local costValueLb = GetTTFLabel("",25)
	    costValueLb:setAnchorPoint(ccp(1,0.5))
	    self.descLabel2:addChild(costValueLb)
	    costValueLb:setTag(2)
	    costValueLb:setVisible(false)

	    local totalW = costNameLb:getContentSize().width + costValueLb:getContentSize().width

	    costNameLb:setPosition(ccp(self.descLabel2:getContentSize().width/2 - totalW/2,-self.descLabel2:getContentSize().height))
        costValueLb:setPosition(ccp(self.descLabel2:getContentSize().width/2+totalW/2,-self.descLabel2:getContentSize().height))

	else
		self.descLabel2:setVisible(true)
		local costNameLb = tolua.cast(self.descLabel2:getChildByTag(1),"CCLabelTTF")
		if costNameLb then
			costNameLb:setVisible(false)
		end

		local costValueLb = tolua.cast(self.descLabel2:getChildByTag(2),"CCLabelTTF")
		if costValueLb then
			costValueLb:setVisible(false)
		end
	end


	
	
	if self.maskSp==nil then
	    self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),touch)
	    self.maskSp:setOpacity(185)
	    local size=CCSizeMake(self.backSprie:getContentSize().width,self.backSprie:getContentSize().height-25)
	    self.maskSp:setContentSize(size)
	    self.maskSp:setAnchorPoint(ccp(0.5,0.5))
	    self.maskSp:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height/2+5))
		self.maskSp:setIsSallow(true)
		self.maskSp:setTouchPriority(-(self.layerNum-1)*20-4)
	    self.backSprie:addChild(self.maskSp,3)
	else
		self.maskSp:setVisible(true)
		self.maskSp:setPosition(ccp(self.backSprie:getContentSize().width/2,self.backSprie:getContentSize().height/2+5))
	end


	if self.descLabel==nil then
		self.descLabel=GetTTFLabelWrap(getlocal("lotteryHarmonyCFDesc"),21,CCSizeMake(self.bgLayer:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    self.descLabel:setAnchorPoint(ccp(0.5,0.5))
	    self.descLabel:setPosition(ccp(G_VisibleSizeWidth/2,self.backSprie:getPositionY()+self.backSprie:getContentSize().height-50))
	    self.bgLayer:addChild(self.descLabel,7)
		self.descLabel:setColor(G_ColorYellow2)
	else
		self.descLabel:setVisible(true)
		if self.selectedTabIndex==0 then
			self.descLabel:setString(getlocal("lotteryHarmonyCFDesc"))
		elseif self.selectedTabIndex==1 then
			self.descLabel:setString(getlocal("lotteryHarmonySFDesc"))
		end
	end
    
    if self.getRewardLb == nil then
		self.getRewardLb = GetTTFLabelWrap(getlocal("harmony_lottery_get",{self.sureGetReward.name,self.sureGetReward.num}),21,CCSizeMake(self.bgLayer:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    self.getRewardLb:setAnchorPoint(ccp(0.5,0.5))
	    self.getRewardLb:setPosition(ccp(G_VisibleSizeWidth/2,self.backSprie:getPositionY()+self.backSprie:getContentSize().height-75))
	    self.bgLayer:addChild(self.getRewardLb,8)
		self.getRewardLb:setColor(G_ColorYellow2)
	end
	self.getRewardLb:setVisible(false)

	local currentLucky = dailyVoApi:getLuckyCoins()
	if self.costDescLabel==nil then
		local costStr=getlocal("lotteryHarmonyCostDesc",{dailyVo.cost > 1 and getlocal("lotteryHarmonyCostNum", {dailyVo.cost}) or "",self.sureGetReward.name,dailyVo.cost})--.."\n"
        local costDescSize=self.maskSp:getContentSize().width-120
        if G_getCurChoseLanguage()=="ru" then
            costDescSize=self.maskSp:getContentSize().width-40
        end
		self.costDescLabel=GetTTFLabelWrap(costStr,25,CCSizeMake(costDescSize,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	    self.costDescLabel:setAnchorPoint(ccp(0.5,0.5))
	    self.costDescLabel:setPosition(ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2 + 50))
	    self.maskSp:addChild(self.costDescLabel,1)


	    self.costNameLb = GetTTFLabel(getlocal("lotteryHarmonyHasDesc"),25)
	    self.costNameLb:setAnchorPoint(ccp(0,0.5))
	    self.maskSp:addChild(self.costNameLb,2)

	    self.costValueLb = GetTTFLabel(currentLucky,25)
	    self.costValueLb:setAnchorPoint(ccp(1,0.5))
	    self.maskSp:addChild(self.costValueLb,3)

	    local totalW = self.costNameLb:getContentSize().width + self.costValueLb:getContentSize().width

	    self.costNameLb:setPosition(ccp(self.maskSp:getContentSize().width/2 - totalW/2,self.maskSp:getContentSize().height/2))
        self.costValueLb:setPosition(ccp(self.maskSp:getContentSize().width/2+totalW/2,self.maskSp:getContentSize().height/2))

	    if currentLucky > 0 then
	    	self.costValueLb:setColor(G_ColorWhite)
	    else
	    	self.costValueLb:setColor(G_ColorRed)
	    end
	else
		self.costDescLabel:setVisible(true)
		self.costNameLb:setVisible(true)
		self.costValueLb:setVisible(true)

		local costStr=getlocal("lotteryHarmonyCostDesc",{dailyVo.cost > 1 and getlocal("lotteryHarmonyCostNum", {dailyVo.cost}) or "",self.sureGetReward.name,dailyVo.cost})--.."\n"
		self.costDescLabel:setString(costStr)
		self.costDescLabel:setPosition(ccp(self.maskSp:getContentSize().width/2,self.maskSp:getContentSize().height/2 + 50))

		self.costValueLb:setString(tostring(currentLucky))
		local totalW = self.costNameLb:getContentSize().width + self.costValueLb:getContentSize().width
		self.costNameLb:setPosition(ccp(self.maskSp:getContentSize().width/2 - totalW/2,self.maskSp:getContentSize().height/2))
        self.costValueLb:setPosition(ccp(self.maskSp:getContentSize().width/2+totalW/2,self.maskSp:getContentSize().height/2))
		        
		if currentLucky > 0 then
	    	self.costValueLb:setColor(G_ColorWhite)
	    else
	    	self.costValueLb:setColor(G_ColorRed)
	    end
	end
	

	
	
	local function btnCallback(tag,object)
        PlayEffect(audioCfg.mouseClick)
		if tag>=4 then			--抽奖结束 确定按钮
			-- 移除抽奖的特效（粒子效果）
			self:removeLotteryParticle()
			self.getRewardLb:setVisible(false)
			if tag == 5 then
				local id = self.selectedTabIndex+1
                local function callbackUpgrade(fn,data)
                    if base:checkServerData(data)==true then
                        dailyVoApi:afterUpgrade(id)
                        self:updateContent()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acUpgradeBtn_upgradeSuc"),30)
                    end
                end
                socketHelper:upgradeDaily(id,callbackUpgrade)
			else
               self:updateContent()
			end
		else
			if tag==1 then		--免费
				self.maskSp:setVisible(false)
				self.maskSp:setPosition(ccp(10000,0))
				self.descLabel:setVisible(false)
				local costNameLb = tolua.cast(self.descLabel2:getChildByTag(1),"CCLabelTTF")
				if costNameLb then
					costNameLb:setVisible(false)
				end

				local costValueLb = tolua.cast(self.descLabel2:getChildByTag(2),"CCLabelTTF")
				if costValueLb then
					costValueLb:setVisible(false)
				end
			elseif tag==2 then	--花费幸运币
				if dailyVoApi:coinLessNum(self.selectedTabIndex+1)>0 then
					do return end
				end
				self.maskSp:setVisible(false)
				self.maskSp:setPosition(ccp(10000,0))
				--self.descLabel:setString(getlocal("lotteryBeginDesc"))
				-- local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
				self.descLabel:setVisible(false)
				local costNameLb = tolua.cast(self.descLabel2:getChildByTag(1),"CCLabelTTF")
				if costNameLb then
					costNameLb:setVisible(false)
				end

				local costValueLb = tolua.cast(self.descLabel2:getChildByTag(2),"CCLabelTTF")
				if costValueLb then
					costValueLb:setVisible(false)
				end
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
								self.descLabel:setVisible(false)
								local costNameLb = tolua.cast(self.descLabel2:getChildByTag(1),"CCLabelTTF")

								local costValueLb = tolua.cast(self.descLabel2:getChildByTag(2),"CCLabelTTF")
								if costNameLb and costValueLb then
									costNameLb:setVisible(true)

									local currentLucky = dailyVoApi:getLuckyCoins()
									costValueLb:setString(tostring(currentLucky))
									costValueLb:setVisible(true)

									local totalW = costNameLb:getContentSize().width + costValueLb:getContentSize().width

								    costNameLb:setPosition(ccp(self.descLabel2:getContentSize().width/2 - totalW/2,-self.descLabel2:getContentSize().height))
							        costValueLb:setPosition(ccp(self.descLabel2:getContentSize().width/2+totalW/2,-self.descLabel2:getContentSize().height))
								end
		                    end
		                end
		                socketHelper:buyProc(47,callbackBuyprop,coinLessNum)
					end
				end
			end
			
		end
	end
	
	if self.freeBtn==nil then
		self.freeBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",btnCallback,1,getlocal("lotteryHarmonyBtnF"),25,501)
	    self.freeBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu=CCMenu:createWithItem(self.freeBtn)
	    boxSpMenu:setPosition(ccp(self.maskSp:getContentSize().width/2,btnHeight))
	    boxSpMenu:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu,2)
		--self.freeBtn:setVisible(false)
	end
	if self.playBtn==nil then
		self.playBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",btnCallback,2,getlocal("lotteryHarmonyBtnP"),25)
	    self.playBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu1=CCMenu:createWithItem(self.playBtn)
	    boxSpMenu1:setPosition(ccp(self.maskSp:getContentSize().width/2,btnHeight))
	    boxSpMenu1:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu1,2)
		--self.playBtn:setVisible(false)
	end
	if self.buyAndPlayBtn==nil then
		self.buyAndPlayBtn=GetButtonItem("BigBtnGreen.png","BigBtnGreen_Down.png","BigBtnGreen_Down.png",btnCallback,3,getlocal("lotteryHarmonyBtnBAndP"),25)
	    self.buyAndPlayBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu2=CCMenu:createWithItem(self.buyAndPlayBtn)
	    boxSpMenu2:setPosition(ccp(self.maskSp:getContentSize().width/2,btnHeight))
	    boxSpMenu2:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu2,2)
	end
	if self.confirmBtn==nil then
		self.confirmBtn=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",btnCallback,4,getlocal("confirm"),25)
	    self.confirmBtn:setAnchorPoint(ccp(0.5,0.5))
	    local boxSpMenu3=CCMenu:createWithItem(self.confirmBtn)
	    boxSpMenu3:setPosition(ccp(self.maskSp:getContentSize().width/2,self.backSprie:getContentSize().height/2-180))
	    boxSpMenu3:setTouchPriority(-(self.layerNum-1)*20-5)
	    self.maskSp:addChild(boxSpMenu3,2)
	end
	self.confirmBtn:setVisible(false)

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
		self.gemsLabel=GetTTFLabel(diffGem,25)
	    self.gemsLabel:setAnchorPoint(ccp(0,0.5))
	    self.gemsLabel:setPosition(ccp(self.maskSp:getContentSize().width/2+10,btnHeight+75))
	    self.maskSp:addChild(self.gemsLabel,1)
	end

	local upgrade = dailyVoApi:checkIfNeedUpgrade(self.selectedTabIndex+1)
	if upgrade then
        self.upgradeBtn:setVisible(true)
        self.freeBtn:setVisible(false)
        self.playBtn:setVisible(false)
        self.buyAndPlayBtn:setVisible(false)
        self.goldSp:setVisible(false)
		self.gemsLabel:setVisible(false)
		self.costNameLb:setVisible(false)
		self.costValueLb:setVisible(false)
		self.costDescLabel:setString(getlocal("acUpgradeBtn_desc"))
		self.descLabel:setString(getlocal("lotteryHarmonySDesc"))
	else
		local isFree,isVipFree=dailyVoApi:isFreeByType(self.selectedTabIndex+1)
		if isFree then
			self.freeBtn:setVisible(true)
			if self.selectedTabIndex==0 then
				tolua.cast(self.freeBtn:getChildByTag(501),"CCLabelTTF"):setString(getlocal("lotteryHarmonyBtnF"))
			elseif self.selectedTabIndex==1 then
				if isVipFree==true then
					tolua.cast(self.freeBtn:getChildByTag(501),"CCLabelTTF"):setString(getlocal("vip_special_use"))
				else
					tolua.cast(self.freeBtn:getChildByTag(501),"CCLabelTTF"):setString(getlocal("lotteryHarmonyBtnSF"))
				end
			end
			self.playBtn:setVisible(false)
			self.buyAndPlayBtn:setVisible(false)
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
				self.descLabel:setVisible(false)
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
				self.descLabel:setVisible(false)
				self.goldSp:setVisible(false)
				self.gemsLabel:setVisible(false)

				local costNameLb = tolua.cast(self.descLabel2:getChildByTag(1),"CCLabelTTF")

				local costValueLb = tolua.cast(self.descLabel2:getChildByTag(2),"CCLabelTTF")
				if costNameLb and costValueLb then
					costNameLb:setVisible(true)

					costValueLb:setString(tostring(currentLucky))
					costValueLb:setVisible(true)

					local totalW = costNameLb:getContentSize().width + costValueLb:getContentSize().width

				    costNameLb:setPosition(ccp(self.descLabel2:getContentSize().width/2 - totalW/2,-self.descLabel2:getContentSize().height))
			        costValueLb:setPosition(ccp(self.descLabel2:getContentSize().width/2+totalW/2,-self.descLabel2:getContentSize().height))
				end

			end
		end
	end
	
	
	--刷新箱子
	self:updateRewardBoxs()
	
end

function dailyDialogForHarmony:updateRewardBoxs()
	local wSpace=177
	local hSpace=(self.maskSp:getContentSize().height - 100)/3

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
							local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
							local posX,posY=self:getPosition(wSpace,hSpace,k,scale)
							-- 显示抽奖的粒子特效
							showLotteryBombParticle(self.backSprie,ccp(posX,posY))
						    boxSp:setAnchorPoint(ccp(0.5,0.5))
							boxSp:setEnabled(false)
						    self.selectedBox=CCMenu:createWithItem(boxSp)
						    self.selectedBox:setPosition(ccp(posX,posY))
						    self.selectedBox:setOpacity(0)
						    self.backSprie:addChild(self.selectedBox,3)
	
							local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
						    lightSp:setAnchorPoint(ccp(0.5,0.5))
						    lightSp:setPosition(getCenterPoint(boxSp))
						    boxSp:addChild(lightSp,1)

							local itemSp = G_getItemIcon(item, 100)
							itemSp:setAnchorPoint(ccp(0.5,0.5))
							itemSp:setPosition(getCenterPoint(self.commonBoxTab[k].lightSp))

							if self:checkIsBigReward(item) == true then
								G_addRectFlicker2(lightSp,1.4,1.4,1,nil,getCenterPoint(self.commonBoxTab[k].lightSp))
							end
							lightSp:addChild(itemSp,1)
							
							local function playEndCallback()
								self.costDescLabel:setVisible(true)
								self.confirmBtn:setVisible(true)
								local posX,posY = self:getPosition(wSpace,hSpace,2,scale)
								showLotteryLightParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
								showLotteryStarParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
							end
							local delay=CCDelayTime:create(0.5)
							local posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							local mvTo0=CCMoveTo:create(0.3,ccp(posX,self.backSprie:getContentSize().height/2+100))
							
							local ms=2
					        local scaleTo=CCScaleTo:create(0.1,ms)
							posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							posX=(posX+8*ms)*ms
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
					local costNameLb = tolua.cast(self.descLabel2:getChildByTag(1),"CCLabelTTF")
					if costNameLb then
						costNameLb:setVisible(false)
					end

					local costValueLb = tolua.cast(self.descLabel2:getChildByTag(2),"CCLabelTTF")
					if costValueLb then
						costValueLb:setString(tostring(currentLucky))
						costValueLb:setVisible(false)
					end
					self.goldSp:setVisible(false)
					self.gemsLabel:setVisible(false)
					self.descLabel:setVisible(true)
					if awardType and awardType=="o" then
						self.descLabel:setString(getlocal("lotteryFinishTankDesc"))
					else
						self.descLabel:setString(getlocal("lotteryFinishDesc"))
					end

					local haward = retTb.data.hReward
					if base.harmonyversion == 1 and haward and haward[1] then
						local hawardf = FormatItem(haward[1])
						local hitem = hawardf[1]
						self.getRewardLb:setString(getlocal("harmony_lottery_get",{hitem.name,hitem.num}))
						self.getRewardLb:setVisible(true)
			        end
					self.freeBtn:setVisible(false)
					self.playBtn:setVisible(false)
					self.buyAndPlayBtn:setVisible(false)
					self.costNameLb:setVisible(false)
					self.costValueLb:setVisible(false)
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
						local itemSp = G_getItemIcon(awardTab[k],100)--CCSprite:createWithSpriteFrameName(pic)
					    itemSp:setAnchorPoint(ccp(0.5,0.5))
					    itemSp:setPosition(getCenterPoint(self.seniorBoxTab[k].lightSp))

					    self.seniorBoxTab[k].lightSp:addChild(itemSp,1)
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
							local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
							local posX,posY=self:getPosition(wSpace,hSpace,k,scale)
							-- 显示抽奖的粒子特效
							showLotteryBombParticle(self.backSprie,ccp(posX,posY))
							boxSp:setAnchorPoint(ccp(0.5,0.5))
							boxSp:setEnabled(false)
						    self.selectedBox=CCMenu:createWithItem(boxSp)
						    self.selectedBox:setPosition(ccp(posX,posY))
						    self.selectedBox:setOpacity(0)
						    self.backSprie:addChild(self.selectedBox,3)
	
							local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
						    lightSp:setAnchorPoint(ccp(0.5,0.5))
						    lightSp:setPosition(getCenterPoint(boxSp))
						    boxSp:addChild(lightSp,1)
							
							local itemSp = G_getItemIcon(item,100)--CCSprite:createWithSpriteFrameName(item.pic)
						    itemSp:setAnchorPoint(ccp(0.5,0.5))
						    itemSp:setPosition(getCenterPoint(self.seniorBoxTab[k].lightSp))
							lightSp:addChild(itemSp,1)

							if self:checkIsBigReward(item) == true then
								G_addRectFlicker2(lightSp,1.4,1.4,1,nil,getCenterPoint(self.seniorBoxTab[k].lightSp))
							end
							
							local function playEndCallback()
								self.costDescLabel:setVisible(true)
								self.confirmBtn:setVisible(true)
								local posX,posY = self:getPosition(wSpace,hSpace,2,scale)
								showLotteryLightParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
								showLotteryStarParticle(self.backSprie,ccp(posX,self.backSprie:getContentSize().height/2+100))
							end
							local delay=CCDelayTime:create(0.5)
							local posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							local mvTo0=CCMoveTo:create(0.3,ccp(posX,self.backSprie:getContentSize().height/2+100))
							
							local ms=2
					        local scaleTo=CCScaleTo:create(0.1,ms)
							posX,posY=self:getPosition(wSpace,hSpace,2,scale)
							posX=(posX+8*ms)*ms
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
					local costNameLb = tolua.cast(self.descLabel2:getChildByTag(1),"CCLabelTTF")
					if costNameLb then
						costNameLb:setVisible(false)
					end

					local costValueLb = tolua.cast(self.descLabel2:getChildByTag(2),"CCLabelTTF")
					if costValueLb then
						costValueLb:setString(tostring(currentLucky))
						costValueLb:setVisible(false)
					end
					self.goldSp:setVisible(false)
					self.gemsLabel:setVisible(false)
					self.descLabel:setVisible(true)
					if awardType and awardType=="o" then
						self.descLabel:setString(getlocal("lotteryFinishTankDesc"))
					else
						self.descLabel:setString(getlocal("lotteryFinishDesc"))
					end
		
					local haward = retTb.data.hReward
					if base.harmonyversion == 1 and haward and haward[1] then
						local hawardf = FormatItem(haward[1])
						local hitem = hawardf[1]
						self.getRewardLb:setString(getlocal("harmony_lottery_get",{hitem.name,hitem.num}))
						self.getRewardLb:setVisible(true)
			        end
					self.freeBtn:setVisible(false)
					self.playBtn:setVisible(false)
					self.buyAndPlayBtn:setVisible(false)
					self.confirmBtn:setVisible(false)
					self.upgradeBtn:setVisible(false)
		
					self.costDescLabel:setPosition(ccp(self.maskSp:getContentSize().width/2,self.backSprie:getContentSize().height/2-55))
					self.costDescLabel:setString(rewardStr)
					self.costDescLabel:setVisible(false)
					self.costNameLb:setVisible(false)
					self.costValueLb:setVisible(false)
				
					self.canClick=true
				end
			end
			socketHelper:luckygoods(2,lotterySeniorCallback)
		end
	end

	for i=1,9 do
		if self.selectedTabIndex==0 then
			if self.commonBoxTab==nil then
				self.commonBoxTab={}
			end
			if self.commonBoxTab[i]==nil then
				local buttonName1 = "CommonBox.png"
				local buttonName2 = "CommonBoxOpen.png"
				local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
				boxSp:registerScriptTapHandler(lotteryCommonHandler)
				boxSp:setTag(100+i)
				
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
				local buttonName1 = "SeniorBox.png"
				local buttonName2 = "SeniorBoxOpen.png"
				local boxSp=CCMenuItemImage:create(buttonName1, buttonName1,buttonName2)
				boxSp:registerScriptTapHandler(lotterySeniorHandler)
				boxSp:setTag(200+i)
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

function dailyDialogForHarmony:getPosition(wSpace,hSpace,index,scale)
	local posX=wSpace*((index-1)%3)+100*scale+10
	-- local posY=self.backSprie:getContentSize().height/2-(hSpace-10)*(math.ceil(index/3)-2)-100*scale+100
	local posY=(hSpace-10)*(math.ceil(index/3))-100*scale*0.5
	return posX,posY
end

function dailyDialogForHarmony:checkIsBigReward(item)
	if self.showRewardTb then
		for k,v in pairs(self.showRewardTb) do
			if v.type == item.type and v.id == item.id then
				return true
			end
		end
	end
	return false
end
--点击tab页签 idx:索引
function dailyDialogForHarmony:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			self:removeLotteryParticle()
			v:setEnabled(false)
			self.selectedTabIndex=idx
		else
			v:setEnabled(true)
		end
	end

	self:updateContent()

end

function dailyDialogForHarmony:tick()
end

function dailyDialogForHarmony:chatSystemMessage(item)
	-- local dailyVo=dailyVoApi:getDailyVo(self.selectedTabIndex+1)
	-- if item and item.name and item.num and dailyVo.award2 then
	-- 	for k,v in pairs(dailyVo.award2) do
	-- 		if v and v.type == item.type and v.num == item.num and v.id == item.id then
    --             local awardType=item.type	
	-- 			if awardType=="p" then
	-- 				local pid="p"..item.id
	-- 				local prop=propCfg[pid]
	-- 				local nameData={key=prop.name,param={}}
	-- 				local message={key="harmony_chatSystemMessage5",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameData}}
	-- 				chatVoApi:sendSystemMessage(message)
	-- 			elseif awardType=="o" then
	-- 				local tank=tankCfg[item.id]
	-- 				local nameData={key=tank.name,param={}}
	-- 				local paramData={nameData,item.num}
	-- 				local msgData={key="item_number",param=paramData}
	-- 				local message={key="harmony_chatSystemMessage5",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),msgData}}
	-- 				chatVoApi:sendSystemMessage(message)
	-- 			end
	-- 		end
	-- 	end
	-- end
end

function dailyDialogForHarmony:removeLotteryParticle()
	if self.lightParticleS~=nil then
		self.lightParticleS:removeFromParentAndCleanup(true)
		self.lightParticleS = nil
	end
	if self.starParticleS~=nil then
		self.starParticleS:removeFromParentAndCleanup(true)
		self.starParticleS = nil
	end
end

function dailyDialogForHarmony:dispose()

	self.descLabel2=nil --等待点击宝箱时的提示文字
    self.costNameLb=nil
	self.costValueLb=nil

    self.showRewardTb = nil--展示的奖励
    self.sureGetReward = nil --一定会获得的物品

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
 	CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.png")

 	G_removeFlickerPlist()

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




