acyurenjieDialog=commonDialog:new()

function acyurenjieDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        yurenjieTab1=nil,
        yurenjieTab2=nil,
        yurenjieTab3=nil,
        isToday=false,
    }
    setmetatable(nc,self)
    self.__index=self
   
    require "luascript/script/config/gameconfig/foolday2018Cfg"
    return nc
end

-- function acyurenjieDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acyurenjieDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acyurenjieDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==1) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex==0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        elseif (self.selectedTabIndex==2) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
        end
    end
end

function acyurenjieDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    local function nilFunction()
    end
    local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    self.bgLayer:addChild(lineBg)

    self:tabClick(0)
end

function acyurenjieDialog:tabClick(idx,isEffect)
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
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.aActivity then
            acyurenjieVoApi:updata(sData.data.aActivity)
        end
        if ret==true and sData.data.foolday2018 then
            acyurenjieVoApi:updata(sData.data.foolday2018)
            callBack()
        end
    end
    if idx==2 then
        socketHelper:foolday2018_rankingList(realSwitchSubTab)
    else
        socketHelper:foolday2018_get(realSwitchSubTab)
    end
end

function acyurenjieDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acyurenjieDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acyurenjieDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["yurenjieTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acyurenjieTab1:new()
	   	elseif(tabType==2)then
	   		tab=acyurenjieTab2:new()
	   	else
	   		tab=acyurenjieTab3:new()
	   	end
	   	self["yurenjieTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["yurenjieTab"..tabType].updateUI then
                    self["yurenjieTab"..tabType]:updateUI()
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

function acyurenjieDialog:tick()
    if acyurenjieVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["yurenjieTab"..i]~=nil and self["yurenjieTab"..i].tick then
                self["yurenjieTab"..i]:tick()
            end
        end
    end

    if acyurenjieVoApi:isToday()~=self.isToday then
        self.isToday=acyurenjieVoApi:isToday()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.foolday2018 then
                acyurenjieVoApi:updata(sData.data.foolday2018)
                self:update()
                if self.yurenjieTab2 and self.yurenjieTab2.updateRewardShow then
                    self.yurenjieTab2:updateRewardShow()
                end
            end
        end
        socketHelper:foolday2018_get(realSwitchSubTab)
    end
end

function acyurenjieDialog:update()
    if self.yurenjieTab1 then
        self.yurenjieTab1:updateUI()
    end
    if self.yurenjieTab2 then
        self.yurenjieTab2:updateUI()
    end
end

function acyurenjieDialog:refreshIconTipVisible()
end

function acyurenjieDialog:dispose()
    if self.yurenjieTab1 then
        self.yurenjieTab1:dispose()
    end
    if self.yurenjieTab2 then
        self.yurenjieTab2:dispose()
    end
    if self.yurenjieTab3 then
        self.yurenjieTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.yurenjieTab1=nil
    self.yurenjieTab2=nil
    self.yurenjieTab3=nil
end
