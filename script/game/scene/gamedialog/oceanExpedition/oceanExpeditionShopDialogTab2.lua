-- 远洋出征 队长商店
oceanExpeditionShopDialogTab2={}

function oceanExpeditionShopDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.shopId = 2
	nc.tv = nil
	nc.propList = {}
	nc.tvNum = 0

	return nc
end

function oceanExpeditionShopDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

	return self.bgLayer
end

function oceanExpeditionShopDialogTab2:initTableView()
	
	self.propList = oceanExpeditionCfg.middleShop
	self.tvNum = SizeOfTable(self.propList)

	if self.tv==nil then
		self.tvBgWidth = G_VisibleSizeWidth-50
		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-250),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
		self.tv:setPosition(ccp(25,30))
		self.bgLayer:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(80)
	else
		self.tv:reloadData()
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanExpeditionShopDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
		return  CCSizeMake(self.tvBgWidth,150)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellData = self.propList[idx+1]

		local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
	    backSprie:setContentSize(CCSizeMake(self.tvBgWidth,146))
	    backSprie:setAnchorPoint(ccp(0.5,0.5))
	    backSprie:setTag(1000+idx)
	    backSprie:setIsSallow(false)
	    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
		backSprie:setPosition(ccp(self.tvBgWidth/2,75))
	    cell:addChild(backSprie,1)

	    local reward = cellData.r
	    reward = FormatItem(reward)
	    reward = reward[1]

	    local function touchIconHandler()

	    end
	    local iconSp = LuaCCSprite:createWithSpriteFrameName(reward.pic,touchIconHandler)
	    iconSp:setAnchorPoint(ccp(0.5,0.5))
	    iconSp:setPosition(70,backSprie:getContentSize().height/2)
	    iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:addChild(iconSp,2)

	    if reward.iconbg and reward.iconbg~="" then
		    local iconBgSp = CCSprite:createWithSpriteFrameName(reward.iconbg)
	        iconBgSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
	        iconBgSp:setScale(100/iconBgSp:getContentSize().height)
	        backSprie:addChild(iconBgSp,1)
		end

	    local nameLb = GetTTFLabelWrap(reward.name,G_getLS(20,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
	    nameLb:setAnchorPoint(ccp(0,1))
	    nameLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width/2+10,iconSp:getPositionY()+iconSp:getContentSize().height/2)
	    backSprie:addChild(nameLb)

	    local descLb = GetTTFLabelWrap(getlocal(reward.desc),G_getLS(20,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
	    descLb:setAnchorPoint(ccp(0,0))
	    descLb:setPosition(nameLb:getPositionX(),iconSp:getPositionY()-iconSp:getContentSize().height/2)
	    backSprie:addChild(descLb)

	    local leftNum = cellData.bn-oceanExpeditionVoApi:getShopBuyNum(self.shopId,cellData.key)
		local function buyHandler()
			if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
		    	if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
		    	PlayEffect(audioCfg.mouseClick)
		    	if oceanExpeditionVoApi:getStatus()~=8 then
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_shop_prompt_3"),28)
			    	do return end
		    	end
		    	if oceanExpeditionVoApi:getMyJob()>self.shopId then
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_shop_prompt_2"),28)
			    	do return end
		    	end
		    	if leftNum<=0 then
		    		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_shop_no_item"),28)
			    	do return end
		    	end
		    	local function selectNumCallBack(num)
		    		local function buyCallBack(reward)
			    		if reward then
			    			for k,v in pairs(reward) do
								G_addPlayerAward(v.type,v.key,v.id,v.num)
							end
							G_showRewardTip(reward)
			    		end
			    		if self.bgLayer and self.bgLayer:isVisible()==true and self.tv then
			    			local recordPoint = self.tv:getRecordPoint()
					        self.tv:reloadData()
					        self.tv:recoverToRecordPoint(recordPoint)
			    			if self.parent then
				    			self.parent:refreshScoreLb()
				    		end
			    		end
			    	end
			    	local price = num*cellData.p
			    	oceanExpeditionVoApi:requestShopBuy(buyCallBack,cellData.key,self.shopId,num,price)
		    	end
		    	oceanExpeditionVoApi:showSelectNumSmallDialog(self.layerNum+1,self,leftNum,selectNumCallBack,cellData.p,"oe_point_icon.png",oceanExpeditionVoApi:getMyScore())
	    	end
	    end
	    local buyItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",buyHandler)
	    buyItem:setAnchorPoint(ccp(1,0.5))
	    buyItem:setScale(0.75)
	    buyItem:setPosition(self.tvBgWidth-15,45)

	    if cellData.p then
        	local gemIcon=CCSprite:createWithSpriteFrameName("oe_point_icon.png")
            gemIcon:setAnchorPoint(ccp(1,0.5))
            gemIcon:setPosition(buyItem:getContentSize().width/2-15,buyItem:getContentSize().height/2)
            gemIcon:setScale(40/gemIcon:getContentSize().height)
            buyItem:addChild(gemIcon)

            local gemLb=GetTTFLabel(cellData.p,26)
            gemLb:setAnchorPoint(ccp(0,0.5))
            gemLb:setPosition(buyItem:getContentSize().width/2-12,buyItem:getContentSize().height/2)
            buyItem:addChild(gemLb)
            if(oceanExpeditionVoApi:getMyScore()<cellData.p)then
                gemLb:setColor(G_ColorRed)
            end
        end

	    local cellMenu=CCMenu:createWithItem(buyItem)
	    cellMenu:setPosition(0,0)
	    cellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
	    backSprie:addChild(cellMenu)

	    local leftNumLb = GetTTFLabelWrap(getlocal("activity_hundredactive_buy",{leftNum}),G_t11,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	    leftNumLb:setAnchorPoint(ccp(0.5,0))
	    leftNumLb:setPosition(buyItem:getPositionX()-buyItem:getContentSize().width*0.75/2,buyItem:getPositionY()+buyItem:getContentSize().height*0.75/2+10)
	    backSprie:addChild(leftNumLb)

	    if leftNum<=0 then
	    	leftNumLb:setColor(G_ColorRed)
	    end

		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function oceanExpeditionShopDialogTab2:tick()
	
end

function oceanExpeditionShopDialogTab2:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.propList = nil
	self.tvNum = nil

	self = nil
end