--配件强化改造精炼科技的面板
accessoryEquipDialog=commonDialog:new()

function accessoryEquipDialog:new(tankID,partID,defaultTab,tabStr)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tankID=tankID
	nc.partID=partID
	if(defaultTab)then
		nc.selectedTabIndex=defaultTab - 1
	end
	nc.layerTab1=nil
	nc.layerTab2=nil
	nc.layerTab3=nil
	nc.layerTab4=nil
	nc.accessoryEquipTab1=nil
	nc.accessoryEquipTab2=nil
	nc.accessoryEquipTab3=nil
	nc.accessoryEquipTab4=nil

	nc.allTabStr = tabStr
	nc.allTabs = {}
	return nc
end

function accessoryEquipDialog:resetTab()
	local index=0
	local count=#self.allTabs
	local posX=(G_VisibleSizeWidth - count*self.allTabs[1]:getContentSize().width)/2
	if(count==4)then
		posX=20
	end

	for k,v in pairs(self.allTabs) do
		v:removeFromParentAndCleanup(true)
        v = nil
	end

	self.allTabs = {}
    local itemArr = CCArray:create()
    for k,v in pairs(self.allTabStr) do
        local function tabSubClick(tag)
			self:tabClick(tag)
            self:tabClickColor(tag)
        end
        local tabBtnItem = CCMenuItemImage:create("ladder_tab_btn.png","ladder_tab_btn_down.png","ladder_tab_btn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabSubClick)
        tabBtnItem:setTag(k-1)
        tabBtnItem:setScaleX(0.75)
        tabBtnItem:setPosition(ccp(tabBtnItem:getContentSize().width*0.75*(0.5+(k-1)),56.5))
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,22,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setColor(ccc3(283,247,255))
        lb:setTag(31)
        lb:setScaleX(1/0.75)
        tabBtnItem:addChild(lb)

        itemArr:addObject(tabBtnItem)
    end
    local tabBtn = CCMenu:createWithArray(itemArr)
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,3)

    self:tabClick(self.selectedTabIndex)
	self:tabClickColor(self.selectedTabIndex)

	self.panelLineBg:setVisible(false)

    local function closeCallBack()
        self:close()
    end
    G_addBottomBackBtn(self.bgLayer,closeCallBack,2,-(self.layerNum-1)*20-5)
end

function accessoryEquipDialog:resetForbidLayer()
   self.bottomforbidSp:setContentSize(self.bgLayer:getContentSize())
end

function accessoryEquipDialog:tabClick(idx)
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
		else
			v:setEnabled(true)
		end
	end
	self:switchTab(idx+1)
end

function accessoryEquipDialog:switchTab(type)
	if type==nil then
		type=self.selectedTabIndex + 1
	end
	if self["accessoryEquipTab"..type]==nil then
		local tab
		if(type==1)then
			tab=accessoryEquipDialogTabUpgrade:new(self.tankID,self.partID)
		elseif(type==2)then
			tab=accessoryEquipDialogTabSmelt:new(self.tankID,self.partID)
		elseif(type==3)then
			tab=accessoryEquipDialogTabPurify:new(self.tankID,self.partID)
		else
			tab=accessoryEquipDialogTabTech:new(self.tankID,self.partID)
		end
		self["accessoryEquipTab"..type]=tab
		self["layerTab"..type]=tab:init(self.layerNum)
		if self["layerTab"..type]~=nil then
			self.bgLayer:addChild(self["layerTab"..type])
		end
	end
	for i=1,4 do
		if(i==type)then
			if(self["layerTab"..i]~=nil)then
				local titleTb = {getlocal("upgrade"),getlocal("smelt"),getlocal("purifying"),getlocal("alliance_skill")}
				if G_getCurChoseLanguage()=="ar" then
					if i==3 then
						self.titleLabel:setString("هندسة"..getlocal("accessory"))
					else
						self.titleLabel:setString(titleTb[i]..getlocal("accessory"))
					end
				else
					self.titleLabel:setString(getlocal("accessory")..G_gerAddSpaceStr()..titleTb[i])
				end
				self["layerTab"..i]:setPosition(ccp(0,0))
				self["layerTab"..i]:setVisible(true)
			end
		else
			if(self["layerTab"..i]~=nil)then
				self["layerTab"..i]:setPosition(ccp(999333,0))
				self["layerTab"..i]:setVisible(false)
			end
		end
	end
end

function accessoryEquipDialog:tick()
	for i=1,4 do
		if(self["accessoryEquipTab"..i] and self["accessoryEquipTab"..i].tick)then
			self["accessoryEquipTab"..i]:tick()
		end
	end
end

function accessoryEquipDialog:dispose()
	self.allTabs = {}
	for i=1,4 do
		if(self["accessoryEquipTab"..i] and self["accessoryEquipTab"..i].dispose)then
			self["accessoryEquipTab"..i]:dispose()
		end
		self["accessoryEquipTab"..i]=nil
		self["layerTab"..i]=nil
	end

	CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/accessoryNew/accessoryFuncBg.jpg")
	eventDispatcher:dispatchEvent("accessory.dialog.closeEquip")
end
