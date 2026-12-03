platWarDialogTab3={}

function platWarDialogTab3:new()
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
	self.curTab=1
	self.myPointLb=nil
	self.callbackNum=0

	return nc
end

function platWarDialogTab3:init(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogSubTab31"
	require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogSubTab32"
	require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogSubTab33"
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initDesc()
	self:initSubTab()
	return self.bgLayer
end

function platWarDialogTab3:initDesc()

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_pointMatch.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 85)
    self.bgLayer:addChild(jpgBgSp, -1)

    local topBgSp = CCSprite:createWithSpriteFrameName("platWar_pointTopBg.png")
	topBgSp:setAnchorPoint(ccp(0.5,1))
	topBgSp:setPosition(jpgBgSp:getPositionX(),G_VisibleSizeHeight - 210)
	topBgSp:setScaleX(G_VisibleSizeWidth/topBgSp:getContentSize().width)
	self.bgLayer:addChild(topBgSp)

	local myPointDescLb=GetTTFLabel(getlocal("platWar_shopProp"),G_getLS(20,16))
	myPointDescLb:setColor(G_ColorGreen)
	myPointDescLb:setAnchorPoint(ccp(0,0.5))
	myPointDescLb:setPosition(ccp(30,G_VisibleSizeHeight-235))
	self.bgLayer:addChild(myPointDescLb)

	local propData = platWarVoApi:getShopProp()
	local propSp = G_getItemIcon(propData, 30, true, self.layerNum + 1)
	propSp:setAnchorPoint(ccp(0, 0.5))
	propSp:setPosition(myPointDescLb:getPositionX()+myPointDescLb:getContentSize().width,myPointDescLb:getPositionY())
	propSp:setTouchPriority(-(self.layerNum-1)*20-6)
	self.bgLayer:addChild(propSp)

	self.myPointLb=GetTTFLabel(platWarVoApi:getPoint(),G_getLS(20,16))
	self.myPointLb:setAnchorPoint(ccp(0,0.5))
	self.myPointLb:setPosition(ccp(propSp:getPositionX()+30+10,myPointDescLb:getPositionY()))
	self.bgLayer:addChild(self.myPointLb)
end

function platWarDialogTab3:initSubTab()
	local tabStr={getlocal("world_war_sub_title31"),getlocal("world_war_sub_title32"),getlocal("platWar_point_detail")}
	local tabPosX = G_getIconSequencePosx(2,140,G_VisibleSizeWidth/2,SizeOfTable(tabStr))
	local function tabSubClick(idx)
		return self:switchSubTab(idx,true)
	end
	local subTabBtn=CCMenu:create()
	local tabPicName,tabPicNameDown = G_getTabPicName(3)
	for k,v in pairs(tabStr) do

		local subTabItem=CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
		subTabItem:setAnchorPoint(ccp(0.5,0))
		subTabItem:registerScriptTapHandler(tabSubClick)
		subTabItem:setPosition(tabPosX[k],G_VisibleSizeHeight-210)
		subTabBtn:addChild(subTabItem)
		subTabItem:setTag(k)
		self.subTabs[k]=subTabItem

		local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(subTabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		lb:setPosition(CCPointMake(subTabItem:getContentSize().width/2,subTabItem:getContentSize().height/2))
		subTabItem:addChild(lb)
	end
	subTabBtn:setPosition(0,0)
	subTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
	self.bgLayer:addChild(subTabBtn)
	
	self:switchSubTab(1)
end

function platWarDialogTab3:switchSubTab(type,isEffect)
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
		local function callback1()
			if(self.tab1==nil)then
				self.tab1=platWarDialogSubTab31:new()
				self.layerTab1=self.tab1:init(self.layerNum,self)
				self.bgLayer:addChild(self.layerTab1,1)
			end
		end
		platWarVoApi:getShopInfo(callback1)
	elseif(type==2)then
		local function callback2()
			if(self.tab2==nil)then
				self.tab2=platWarDialogSubTab32:new()
				self.layerTab2=self.tab2:init(self.layerNum,self)
				self.bgLayer:addChild(self.layerTab2,1)
			end
		end
		platWarVoApi:getShopInfo(callback2)
	elseif(type==3)then
		local function callback3()
			if(self.tab3==nil)then
				self.tab3=platWarDialogSubTab33:new()
				self.layerTab3=self.tab3:init(self.layerNum,self)
				self.bgLayer:addChild(self.layerTab3,1)
			end
		end
		platWarVoApi:formatPointDetail(callback3)
	end

	for i=1,3 do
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
end

function platWarDialogTab3:doUserHandler()
	local flag=platWarVoApi:getPointDetailFlag()
    local detailExpireTime=platWarVoApi:getDetailExpireTime()
    if (self.callbackNum<3 and ((detailExpireTime and detailExpireTime>0 and base.serverTime>=detailExpireTime) or flag==-1)) then
        local function callback()
            self.callbackNum=0
            platWarVoApi:setPointDetailFlag(0)
        end
        platWarVoApi:setPointDetailFlag(-1)
        platWarVoApi:formatPointDetail(callback)
        self.callbackNum=self.callbackNum+1
    end
    if self and self.myPointLb then
		self.myPointLb:setString(platWarVoApi:getPoint())
	end
end

function platWarDialogTab3:tick()
	for i=1,3 do
        if self["tab"..i]~=nil and self["tab"..i].tick then
            self["tab"..i]:tick()
        end
    end
    self:doUserHandler()
end

function platWarDialogTab3:dispose()
	if(self.tab1)then
		self.tab1:dispose()
	end
	if(self.tab2)then
		self.tab2:dispose()
	end
	if(self.tab3)then
		self.tab3:dispose()
	end
	self.subTabs={}
	self.tab1=nil
	self.layerTab1=nil
	self.tab2=nil
	self.layerTab2=nil
	self.tab3=nil
	self.layerTab3=nil
	self.curTab=1
	self.myPointLb=nil
	self.callbackNum=0

	spriteController:removeTexture("public/platWar/platWar_pointMatch.jpg")

end