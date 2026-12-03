acHappydayDialog=commonDialog:new()

function acHappydayDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        rtTab1=nil,
        rtTab2=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

-- function acHappydayDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acHappydayDialog:fastTick()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:fastTick()
    end
end

function acHappydayDialog:resetTab()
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

function acHappydayDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==1) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex==0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acHappydayDialog:initTableView()
    local version = acHappydayVoApi:getVersion(  )
    if version>1 then
        self.panelLineBg:setVisible(false)
    else
        local bigBg=CCSprite:createWithSpriteFrameName("acHappyday_bigBg.png")
        bigBg:setAnchorPoint(ccp(0.5,1))
        self.bgLayer:addChild(bigBg)
        bigBg:setScaleX(G_VisibleSizeWidth/bigBg:getContentSize().width)
        bigBg:setScaleY((G_VisibleSizeHeight)/bigBg:getContentSize().height)
        bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-165))

        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local xxBkg =CCSprite:create("public/acHappyday_Bg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        xxBkg:setAnchorPoint(ccp(0.5,1))
        xxBkg:setScaleX(600/xxBkg:getContentSize().width)
        xxBkg:setScaleY((G_VisibleSizeHeight-16-165)/xxBkg:getContentSize().height)
        xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-165))
        self.bgLayer:addChild(xxBkg)
    end

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self:tabClick(0)
end

function acHappydayDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
     local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    if idx==0 then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.happyday then
                print_r(sData,"happyday_refresh")
                acHappydayVoApi:updata(sData.data.happyday)
                callBack()
            end
        end
        socketHelper:happyday_refresh(realSwitchSubTab)
    else
        callBack()
    end
end

function acHappydayDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acHappydayDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acHappydayDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["rtTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acHappydayTab1:new()
	   	elseif(tabType==2)then
	   		tab=acHappydayTab2:new()
	   	end
	   	self["rtTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["rtTab"..tabType].updateUI then
                    self["rtTab"..tabType]:updateUI()
                end
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
end

function acHappydayDialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
end

function acHappydayDialog:tick()
    if acHappydayVoApi:isEnd()==true then
        self:close()
        do return end
    end
    -- if acHappydayVoApi:isToday()==false then
    --     self:update()
    --     local vo=acHappydayVoApi:getAcVo()
    --     if vo and vo.t then
    --         vo.t=G_getWeeTs(base.serverTime)
    --     end
    -- end
end

function acHappydayDialog:dispose()
    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.rtTab1=nil
    self.rtTab2=nil
end
