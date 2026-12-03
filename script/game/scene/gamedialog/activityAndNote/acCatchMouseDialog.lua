acCatchMouseDialog=commonDialog:new()

function acCatchMouseDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        rtTab1=nil,
        rtTab2=nil,

        btnLayerNum = 100
    }
    setmetatable(nc,self)
    self.__index=self
   
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/aliencampsite2.plist")
    spriteController:addTexture("public/aliencampsite2.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

-- function acCatchMouseDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acCatchMouseDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-75)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acCatchMouseDialog:resetForbidLayer()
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

function acCatchMouseDialog:gotoTab1()
    self:tabClick(0)
end

function acCatchMouseDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self:tabClick(0)
end

function acCatchMouseDialog:tabClick(idx,isEffect)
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

    if idx==1 then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.catchmouse then
                acCatchMouseVoApi:updata(sData.data.catchmouse)   
                callBack()
            end
        end
        socketHelper:catchMouse_getTask(realSwitchSubTab)
    else
        callBack()
    end
end

function acCatchMouseDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acCatchMouseDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acCatchMouseDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["rtTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acCatchMouseTab1:new()
	   	elseif(tabType==2)then
            local function callFun()
                self:gotoTab1()
            end
	   		tab=acCatchMouseTab2:new(callFun)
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

function acCatchMouseDialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
end

function acCatchMouseDialog:tick()
    if acCatchMouseVoApi:isEnd()==true then
        self:close()
        do return end
    end
    if acCatchMouseVoApi:isToday()==false then
        if self.rtTab1 and self.rtTab1.updateUI then
            local vo=acCatchMouseVoApi:getAcVo()
            self.rtTab1:updateUI()
            self.rtTab1:resetTaSelect()
        end
    end
end

function acCatchMouseDialog:fastTick()
    if self.rtTab1 and self.rtTab1.fastTick then
        self.rtTab1:fastTick()
    end
end

function acCatchMouseDialog:refreshIconTipVisible()
end

function acCatchMouseDialog:dispose()
    spriteController:removePlist("public/aliencampsite2.plist")
    spriteController:removeTexture("public/aliencampsite2.png")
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
