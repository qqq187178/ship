acJrhdDialog=commonDialog:new()

function acJrhdDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        JrhdTab1=nil,
        JrhdTab2=nil,
        JrhdTab3=nil,
        isToday=false,

        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

-- function acJrhdDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acJrhdDialog:resetTab()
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

function acJrhdDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,360))
        self.topforbidSp:setPosition(ccp(0,G_VisibleSizeHeight-360))
        self.bottomforbidSp:setPosition(ccp(9999,0))
    end
end

function acJrhdDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end
    -- local function callBack(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    -- self.tv:setPosition(ccp(30,165))

    local lbY = G_SH-193
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local vo = acJrhdVoApi:getAcVo()
    if vo then
        local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt-24*3600)
        local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, lbY), getlocal("activity_timeLabel").." "..timeStr, fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center", childNum = 12, fColor=G_subTitleColor})
        local rewardTimeStr = activityVoApi:getActivityTimeStr(vo.acEt-86400 + 60, vo.acEt)
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, timeLabel1:getPositionY() - 2), getlocal("recRewardTime").." "..rewardTimeStr, fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 12})    
    end

    local touchMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-230))
    touchMask:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchMask,30)
    touchMask:setPosition(ccp(0,0))
    touchMask:setOpacity(200)
    touchMask:setTouchPriority(-(self.layerNum-1)*20-15)
    touchMask:setIsSallow(true)
    self.touchMask=touchMask
    self.touchMask:setPosition(9999,0)

    local maskLb=GetTTFLabelWrap(getlocal("activity_banzhangshilian_time_end"),G_getLS(30,22),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchMask:getContentSize().width*0.5,touchMask:getContentSize().height*0.5))
    touchMask:addChild(maskLb)

    self:tabClick(0)
end

function acJrhdDialog:tabClick(idx,isEffect)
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

        self:refreshRedSp()
    end
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jrhd then
            acJrhdVoApi:updata(sData.data.jrhd)
            callBack()
        end
    end
    if idx==0 then
        socketHelper:jrhd_refresh(realSwitchSubTab)
    elseif idx==1 then
        socketHelper:jrhd_tasklist(realSwitchSubTab)
    elseif idx==2 then
        socketHelper:jrhd_rankingList(realSwitchSubTab)
    end
end

-- 刷新任务页签红点
function acJrhdDialog:refreshRedSp()
    local show_tab2=acJrhdVoApi:canReward()
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acJrhdDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJrhdDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJrhdDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["JrhdTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acJrhdTab1:new()
	   	elseif(tabType==2)then
	   		tab=acJrhdTab2:new()
	   	else
	   		tab=acJrhdTab3:new()
	   	end
	   	self["JrhdTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["JrhdTab"..tabType].updateUI then
                    self["JrhdTab"..tabType]:updateUI()
                end
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
    if acJrhdVoApi:isOver() and tabType~=3 then
        self.touchMask:setPosition(0,0)
    else
        self.touchMask:setPosition(9999,0)
    end
end

function acJrhdDialog:tick()
    if acJrhdVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        self:refreshRedSp()

        for i=1,3 do
            if self["JrhdTab"..i]~=nil and self["JrhdTab"..i].tick then
                self["JrhdTab"..i]:tick()
            end
        end

        if self.touchMask and  acJrhdVoApi:isOver() and self.selectedTabIndex~=2 then
            self.touchMask:setPosition(0,0)
        else
            self.touchMask:setPosition(9999,0)
        end
    end
end

function acJrhdDialog:update()
    if self.JrhdTab1 then
        self.JrhdTab1:updateUI()
    end
    if self.JrhdTab2 then
        self.JrhdTab2:updateUI()
    end
end

function acJrhdDialog:refreshIconTipVisible()
end

function acJrhdDialog:dispose()
    if self.JrhdTab1 then
        self.JrhdTab1:dispose()
    end
    if self.JrhdTab2 then
        self.JrhdTab2:dispose()
    end
    if self.JrhdTab3 then
        self.JrhdTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.JrhdTab1=nil
    self.JrhdTab2=nil
    self.JrhdTab3=nil
end
