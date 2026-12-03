acWsjkhDialog=commonDialog:new()

function acWsjkhDialog:new(closeCallBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        wsjkhTab1=nil,
        wsjkhTab2=nil,
        wsjkhTab3=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    nc.closeCallBack = closeCallBack

    self.__index=self

    G_ap("public/acWsjkh", 1)
   
    return nc
end

-- function acWsjkhDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acWsjkhDialog:resetTab()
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

function acWsjkhDialog:resetForbidLayer()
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

function acWsjkhDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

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
    lineBg:setOpacity(0)
    self.bgLayer:addChild(lineBg)

    self:tabClick(0)
end


-- 刷新红点展示
function acWsjkhDialog:refreshRedBg()
    -- 第一个页签的充值奖励
    local hasChargeR = acWsjkhVoApi:checkHasChargeR()
    self:setIconTipVisibleByIdx(hasChargeR, 1)
    -- 第三个页签的排行奖励
	local hasRankR = acWsjkhVoApi:checkHasRankR()
    self:setIconTipVisibleByIdx(hasRankR, 3)
end

function acWsjkhDialog:tabClick(idx,isEffect)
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
        if ret==true and sData.data.wsjkh then
            acWsjkhVoApi:updata(sData.data.wsjkh) 
            callBack()
        end
    end
    if idx==2 then
        socketHelper:wsjkh_getRank(realSwitchSubTab)
    else
        socketHelper:wsjkh_refresh(realSwitchSubTab)
    end
end

function acWsjkhDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acWsjkhDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acWsjkhDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["wsjkhTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acWsjkhTab1:new()
	   	elseif(tabType==2)then
	   		tab=acWsjkhTab2:new()
	   	else
	   		tab=acWsjkhTab3:new()
	   	end
	   	self["wsjkhTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["wsjkhTab"..tabType].updateUI then
                    self["wsjkhTab"..tabType]:updateUI()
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

function acWsjkhDialog:tick()
    if acWsjkhVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["wsjkhTab"..i]~=nil and self["wsjkhTab"..i].tick then
                self["wsjkhTab"..i]:tick()
            end
        end
    end
end

function acWsjkhDialog:update()
    if self.wsjkhTab1 then
        self.wsjkhTab1:updateUI()
    end
end

function acWsjkhDialog:refreshIconTipVisible()
end

function acWsjkhDialog:dispose()
    G_rp("public/acWsjkh", 1)
    if self.wsjkhTab1 then
        self.wsjkhTab1:dispose()
    end
    if self.wsjkhTab2 then
        self.wsjkhTab2:dispose()
    end
    if self.wsjkhTab3 then
        self.wsjkhTab3:dispose()
    end

    if self.closeCallBack then
        self.closeCallBack()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.wsjkhTab1=nil
    self.wsjkhTab2=nil
    self.wsjkhTab3=nil
end
