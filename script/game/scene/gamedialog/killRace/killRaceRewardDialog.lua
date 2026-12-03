require "luascript/script/game/scene/gamedialog/killRace/killRaceRewardDialogTab1"
require "luascript/script/game/scene/gamedialog/killRace/killRaceRewardDialogTab2"
require "luascript/script/game/scene/gamedialog/killRace/killRaceRewardDialogTab3"

-- 夺海奇兵 奖励界面
killRaceRewardDialog=commonDialog:new()

function killRaceRewardDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.layerTab1=nil
    nc.tab2=nil
    nc.layerTab2=nil
    nc.tab3=nil
    nc.layerTab3=nil
    nc.selectedTabIndex = nil
    nc.parent = parent

    G_ap("public/daily_task_image_2016")
    return nc
end

function killRaceRewardDialog:resetTab()
	local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-83)
        elseif index==1 then
            tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-83)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-83)
        end
		if index==self.selectedTabIndex then
		 	tabBtnItem:setEnabled(false)
		end
		index=index+1
    end
    self:tabClick(0)
    self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
end

function killRaceRewardDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:getDataByType(idx+1)
        else
            v:setEnabled(true)
        end
    end
end

-- 刷新页签上的红点
function killRaceRewardDialog:refreshTabRedIcon()
    
    local showNum = 0
    for k,v in pairs(self.allTabs) do
        showNum = killRaceVoApi:getCanRewardByType(k)
        local redIcon = tolua.cast(v:getChildByTag(111),"CCSprite")
        if redIcon then
            if showNum>0 then
                local numLb = tolua.cast(redIcon:getChildByTag(112),"CCLabelTTF")
                if numLb then
                    numLb:setString(showNum)
                end
            else
                redIcon:removeFromParentAndCleanup(true)
                redIcon =nil
            end
        else
            if showNum>0 then
                local numHeight=25
                local iconWidth=36
                local iconHeight=36
                local unreadNum=killRaceVoApi:getCanRewardByType(k)
                local newsNumLabel = GetTTFLabel(unreadNum,numHeight)
                newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
                local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function()end)
                if newsNumLabel:getContentSize().width+10>iconWidth then
                    iconWidth=newsNumLabel:getContentSize().width+10
                end
                newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
                newsIcon:ignoreAnchorPointForPosition(false)
                newsIcon:setAnchorPoint(CCPointMake(1,0.5))
                newsIcon:setPosition(ccp(v:getContentSize().width,v:getContentSize().height-15))
                newsIcon:setTag(111)
                newsIcon:addChild(newsNumLabel,1)
                newsNumLabel:setColor(G_ColorWhite)
                newsNumLabel:setPosition(getCenterPoint(newsIcon))
                newsNumLabel:setTag(112)
                v:addChild(newsIcon)
            end
        end
    end
    -- 刷新主页面
    eventDispatcher:dispatchEvent("killRace.main.refresh",{eType=2})
end

function killRaceRewardDialog:getDataByType(tabType)
    if tabType==nil then
        tabType=1
    end
    if self.tab1==nil and self.tab2==nil and self.tab3==nil and self.selectedTabIndex~=nil then
        tabType=self.selectedTabIndex + 1
    end
    if(tabType==1)then
        if(self.tab1==nil)then
            local function callback()
                if self.bgLayer==nil then
                    do return end
                end
                self.tab1=killRaceRewardDialogTab1:new()
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
                if(self.selectedTabIndex==0)then
                    self:switchTab(1)
                end
                self:refreshTabRedIcon()
            end
            killRaceVoApi:requestRewardInit(callback)
        else
            self:switchTab(1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            if self.bgLayer==nil then
                do return end
            end
            self.tab2=killRaceRewardDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    elseif(tabType==3)then
        if(self.tab3==nil)then
            if self.bgLayer==nil then
                do return end
            end
            self.tab3=killRaceRewardDialogTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
            if(self.selectedTabIndex==2)then
                self:switchTab(3)
            end
        else
            self:switchTab(3)
        end
    end
end

function killRaceRewardDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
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

--用户处理特殊需求,没有可以不写此方法
function killRaceRewardDialog:doUserHandler()

end


function killRaceRewardDialog:tick()

end

function killRaceRewardDialog:dispose()

    if self.tab1 and self.tab1.dispose then
        self.tab1:dispose()
        self.tab1 = nil
    end
    if self.tab2 and self.tab2.dispose then
        self.tab2:dispose()
        self.tab2 = nil
    end
    if self.tab3 and self.tab3.dispose then
        self.tab3:dispose()
        self.tab3 = nil
    end
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.selectedTabIndex = nil
    if self.parent and self.parent.backToMainDialogHandler then
        self.parent:backToMainDialogHandler()
        self.parent = nil
    end
    self = nil

    G_rp("public/daily_task_image_2016")
end