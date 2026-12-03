alienTechDialogTab3={}

function alienTechDialogTab3:new(flag)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.subTabs={}
	self.tab1=nil
	self.layerTab1=nil
	self.tab2=nil
	self.layerTab2=nil
	self.tab3=nil
	self.layerTab3=nil
	self.tab4=nil
	self.layerTab4=nil
	self.curTab=1
	self.flag=flag
	return nc
end

function alienTechDialogTab3:init(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialogSubTab31"
	require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialogSubTab32"
	require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialogSubTab33"
	-- require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechDialogSubTab34"
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initSubTab()

	local function refreshNumIcon()
		if G_checkCanRrefreshAfterRequest(self) then
			self:refreshTabNumIcon()
		end
	end

	-- 每隔5分钟刷新一次好友列表
	if mainUI and mainUI.m_showFriendTime>=300 then
		mainUI.m_showFriendTime=0
		local function callback(fn,data)
	        local ret,sData=base:checkServerData(data)
	        if ret==true then
	        	if G_checkCanRrefreshAfterRequest(self) then
		        	alienTechVoApi:initFriend(refreshNumIcon)
		        end
	        end
	    end
	    socketHelper:friendsList(callback)
	else
		alienTechVoApi:initFriend(refreshNumIcon)
    end

	return self.bgLayer
end

function alienTechDialogTab3:refreshTabNumIcon()
	local canAcceptNum = alienTechVoApi:checkHasCanAccept()
	if canAcceptNum>0 then
		if self.subTabs[2]~=nil then
			local newsIcon = tolua.cast(self.subTabs[2]:getChildByTag(10),"CCSprite")
			if newsIcon~=nil then
				local newsNumLb = tolua.cast(newsIcon:getChildByTag(11),"CCLabelTTF")
				if newsNumLb~=nil then
					local iconWidth=36
			      	local iconHeight=36
					newsNumLb:setString(canAcceptNum)
					if newsNumLb:getContentSize().width+10>iconWidth then
						iconWidth=newsNumLb:getContentSize().width+10
					end
					newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
					newsIcon:setVisible(true)
				end
			end
		end
	else
		if self.subTabs[2]~=nil then
			local newsIcon = tolua.cast(self.subTabs[2]:getChildByTag(10),"CCSprite")
			if newsIcon~=nil then
				newsIcon:setVisible(false)
				newsIcon:removeFromParentAndCleanup(true)
				newsIcon = nil
			end
		end
	end
end

function alienTechDialogTab3:initSubTab()
	local tabStr={getlocal("alien_tech_propTitle1"),getlocal("alien_tech_propTitle2"),getlocal("alien_tech_propTitle3")}
	for k,v in pairs(tabStr) do
		
		local function tabSubClick(idx)
			return self:switchSubTab(idx,true)
		end
		local tabPicName,tabPicNameDown = G_getTabPicName(1)
		local subTabItem=CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
		subTabItem:setAnchorPoint(ccp(0,0))
		subTabItem:registerScriptTapHandler(tabSubClick)
		subTabItem:setTag(k)
		local itemScale = 195/subTabItem:getContentSize().width
		subTabItem:setScale(itemScale)
		self.subTabs[k]=subTabItem

		local lb=GetTTFLabelWrap(v,20,CCSizeMake(subTabItem:getContentSize().width*itemScale-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setAnchorPoint(ccp(0.5,0.5))
		lb:setPosition(ccp(subTabItem:getContentSize().width/2,subTabItem:getContentSize().height/2))
		lb:setScale(1/itemScale)
		subTabItem:addChild(lb)
		
		if k==2 then
			local numHeight=25
	      	local iconWidth=36
	      	local iconHeight=36
	        local newsNumLabel = GetTTFLabel("00",numHeight)
	        newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
	        newsNumLabel:setTag(11)
	        newsNumLabel:setColor(G_ColorWhite)
			local capInSet1 = CCRect(17, 17, 1, 1)
			local function touchClick()
			end
			local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
			if newsNumLabel:getContentSize().width+10>iconWidth then
				iconWidth=newsNumLabel:getContentSize().width+10
			end
			newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
			newsIcon:ignoreAnchorPointForPosition(false)
			newsIcon:setAnchorPoint(CCPointMake(1,0.5))
			newsIcon:setPosition(ccp(subTabItem:getContentSize().width+5,subTabItem:getContentSize().height-15))
			newsIcon:addChild(newsNumLabel,1)
			newsIcon:setTag(10)
			newsIcon:setScale(1/itemScale)
			newsIcon:setVisible(false)
			subTabItem:addChild(newsIcon)
		end
		
		local subTabBtn=CCMenu:createWithItem(subTabItem)
		subTabBtn:setPosition(ccp((k-1)*(subTabItem:getContentSize().width*itemScale+3)+22,self.bgLayer:getContentSize().height-139))
		subTabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
		self.bgLayer:addChild(subTabBtn)
	end

	if self.flag == nil then
		self:switchSubTab(1)
	elseif self.flag == true then
		self:switchSubTab(2)
	elseif self.flag == false then
		self:switchSubTab(3)
	end
	
end

function alienTechDialogTab3:switchSubTab(type,isEffect)
	if isEffect==false then
	else
		PlayEffect(audioCfg.mouseClick)
	end
	if type==nil then
		type=1
	end
	for k,v in pairs(self.subTabs) do
		if k==type then
			v:setEnabled(false)
			self.curTab=type
		else
			v:setEnabled(true)
		end
	end

	if(type==1)then
		if(self.tab1==nil)then
			self.tab1=alienTechDialogSubTab31:new()
			self.layerTab1=self.tab1:init(self.layerNum + 1,self)
			self.bgLayer:addChild(self.layerTab1,1)
		end
	elseif(type==2)then
		if(self.tab2==nil)then
			self.tab2=alienTechDialogSubTab32:new()
			self.layerTab2=self.tab2:init(self.layerNum + 1,self)
			self.bgLayer:addChild(self.layerTab2,1)
		end
	elseif(type==3)then
		if(self.tab3==nil)then
			self.tab3=alienTechDialogSubTab33:new()
			self.layerTab3=self.tab3:init(self.layerNum + 1,self)
			self.bgLayer:addChild(self.layerTab3,1)
		end
	elseif(type==4)then
		if(self.tab4==nil)then
			-- self.tab4=alienTechDialogSubTab34:new()
			-- self.layerTab4=self.tab4:init(self.layerNum + 1,self)
			-- self.bgLayer:addChild(self.layerTab4,1)
		end
	end

	for i=1,4 do
		if self["layerTab"..i] then
			if i==type then
				self["layerTab"..i]:setPositionX(0)
				self["layerTab"..i]:setVisible(true)
			else
				self["layerTab"..i]:setPositionX(999333)
				self["layerTab"..i]:setVisible(false)
			end
		end
	end
	

	if self.parent then
		self.parent.selectSubTab3=type
		if self.parent.resetForbidLayer then
			self.parent:resetForbidLayer()
		end
	end
end

function alienTechDialogTab3:closeDialog()
	if self.parent and self.parent.closeDialog then
		self.parent:closeDialog()
	end
end

function alienTechDialogTab3:dispose()
	if(self.tab1)then
		self.tab1:dispose()
	end
	if(self.tab2)then
		self.tab2:dispose()
	end
	if(self.tab3)then
		self.tab3:dispose()
	end
	if(self.tab4)then
		self.tab4:dispose()
	end
	self.subTabs={}
	self.tab1=nil
	self.layerTab1=nil
	self.tab2=nil
	self.layerTab2=nil
	self.tab3=nil
	self.layerTab3=nil
	self.tab4=nil
	self.layerTab4=nil
	self.curTab=1
end