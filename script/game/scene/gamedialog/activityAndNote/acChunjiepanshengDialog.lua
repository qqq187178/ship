acChunjiepanshengDialog=commonDialog:new()

function acChunjiepanshengDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.acTab1=nil
	self.acTab2=nil
	self.layerTab1=nil
	self.layerTab2=nil

	return nc
end

function acChunjiepanshengDialog:resetTab()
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
    self.selectedTabIndex = 0
end

function acChunjiepanshengDialog:update()
    if self.acTab2 then
        self.acTab2:refresh()
    end
end

-- function acChunjiepanshengDialog:doUserHandler()
-- 	local version=acChunjiepanshengVoApi:getVersion()
-- 	if version and version==1 then
-- 		self:showActivityBg(175)
-- 	end
-- end

function acChunjiepanshengDialog:initTableView()
	local version=acChunjiepanshengVoApi:getVersion()

	local bkgSp
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    if version and version==1 then
		bkgSp = CCScale9Sprite:create("public/acChunjiepansheng_ver1.jpg",CCRect(0,0,597,780),CCRect(1, 760, 1, 1))
	else
		bkgSp = CCScale9Sprite:create("public/acChunjiepanshengBg.jpg",CCRect(0,0,597,780),CCRect(1, 760, 1, 1))
	end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- bkgSp=LuaCCScale9Sprite:createWithSpriteFrameName("chrisBgImage.jpg",CCRect(300, 113, 1, 1),touch)
    bkgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-42,G_VisibleSizeHeight-190))
    bkgSp:setAnchorPoint(ccp(0,0))
    -- bkgSp:setOpacity(0)
    bkgSp:setPosition(ccp(21,30))
    -- self.bkgSp = bkgSp
    self.bgLayer:addChild(bkgSp)
	

	self:tabClick(0,false)
end
function acChunjiepanshengDialog:tabClick(idx,isEffect)
	if(isEffect)then
		PlayEffect(audioCfg.mouseClick)
	end
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
		else
			v:setEnabled(true)
		end
	end
	if(idx==0)then
		-- self.bkgSp:setVisible(true)
		if(self.acTab1==nil)then
			self.acTab1=acChunjiepanshengTab1:new()
			self.layerTab1=self.acTab1:init(self.layerNum)
			self.bgLayer:addChild(self.layerTab1)
		end
		if self.layerTab1 then
			self.layerTab1:setPosition(ccp(0,0))
			self.layerTab1:setVisible(true)
			self.acTab1:refresh()
		end
		if self.layerTab2 then
			self.layerTab2:setPosition(ccp(999333,0))
			self.layerTab2:setVisible(false)
		end
	elseif(idx==1)then
		-- self.bkgSp:setVisible(false)
		if(self.acTab2==nil)then
			self.acTab2=acChunjiepanshengTab2:new()
			self.layerTab2=self.acTab2:init(self.layerNum)
			self.bgLayer:addChild(self.layerTab2)
		end
		if self.layerTab1 then
			self.layerTab1:setPosition(ccp(999333,0))
			self.layerTab1:setVisible(false)
		end
		if self.layerTab2 then
			self.layerTab2:setPosition(ccp(0,0))
			self.layerTab2:setVisible(true)
		end
	end
end
function acChunjiepanshengDialog:tick()
	local vo=acChunjiepanshengVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
    if self and self.bgLayer and self.acTab2 and self.layerTab2 then 
		self.acTab2:tick()		
	end
end
function acChunjiepanshengDialog:fastTick()
end

function acChunjiepanshengDialog:dispose()
	if self.layerTab1 then
		self.acTab1:dispose()
	end
	if self.layerTab2 then
		self.acTab2:dispose()
	end
	self.acTab1=nil
	self.acTab2=nil
	self.layerTab1=nil
	self.layerTab2=nil
end