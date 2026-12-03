--天梯排行榜面板
require "luascript/script/game/scene/gamedialog/ladder/ladderRankDialogTab1"
require "luascript/script/game/scene/gamedialog/ladder/ladderRankDialogTab2"

ladderRankDialog=commonDialog:new()
function ladderRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.tab1=nil
    self.tab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    G_ap("public/killRace/killRaceImage")

    return nc
end

function ladderRankDialog:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
        v = nil
    end
    self.allTabs = {}
    local tbArr={getlocal("ladderRank_title1"),getlocal("ladderRank_title2")}
    local itemArr = CCArray:create()
    for k,v in pairs(tbArr) do
        local function tabSubClick(tag)
            return self:tabClick(tag)
        end
        local tabBtnItem = CCMenuItemImage:create("ladder_tab_btn.png","ladder_tab_btn_down.png","ladder_tab_btn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabSubClick)
        tabBtnItem:setTag(k)
        tabBtnItem:setPosition(ccp(tabBtnItem:getContentSize().width*(0.5+(k-1)),56.5))
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,22,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setColor(ccc3(283,247,255))
        lb:setTag(101)
        tabBtnItem:addChild(lb)

        itemArr:addObject(tabBtnItem)
    end
    local tabBtn = CCMenu:createWithArray(itemArr)
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,3)

    local function closeCallBack()
        self:close()
    end
    G_addBottomBackBtn(self.bgLayer,closeCallBack,2,-(self.layerNum-1)*20-5)

    self:tabClick(1)

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-95-45-2-95-150))
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95-45-2))

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
end

function ladderRankDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)

    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx-1
            local label = tolua.cast(v:getChildByTag(101),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(283,247,255))
            end
        else
            v:setEnabled(true)
            local label = tolua.cast(v:getChildByTag(101),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(112,148,163))
            end
        end
    end
    self:getDataByType(idx)
end

function ladderRankDialog:getDataByType(type)
    if(type==nil)then
        type=1
    end
    local selectedIndex = self.selectedIndex
    if(type==1)then
        if(self.tab1==nil)then
                if self.tab2 then
                  selectedIndex=self.tab2.selectedIndex
                end
                self.tab1=ladderRankDialogTab1:new(1)
                self.layerTab1=self.tab1:init(self.layerNum)
                self.bgLayer:addChild(self.layerTab1)

                if(self.selectedTabIndex==0)then
                    self:switchTab(1)
                end
        else
            self:switchTab(1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
                local function showTab2Handler()
                    if self.tab1 then
                      selectedIndex=self.tab1.selectedIndex
                    end
                    self.tab2=ladderRankDialogTab2:new(2)
                    self.layerTab2=self.tab2:init(self.layerNum)
                    self.bgLayer:addChild(self.layerTab2)
                    if(self.selectedTabIndex==1)then
                        self:switchTab(2,false)
                    end    
                end
                local function callbackHandler(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.ladder then
                            -- ladderVoApi:formatData(sData.data.ladder)
                            ladderVoApi.lastRequestTime2=base.serverTime
                        end
                        showTab2Handler()
                    end
                end
                if (ladderVoApi:getAllianceLadderList()==nil and ladderVoApi:checkIfNeedRequestByNoData()) or ladderVoApi:checkIfNeedRequestData(2)==true then
                    local isCountScore=ladderVoApi:ifCountingScore()
                    if isCountScore==false then
                        socketHelper:getLadderRank(2,callbackHandler)
                    else
                        showTab2Handler()
                    end
                else
                    showTab2Handler()
                end
        else
            self:switchTab(2)
        end
    end
end

function ladderRankDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,2 do
        if(i==type)then
            if(self["layerTab"..i]~=nil)then
                local selectedIndex = self.selectedIndex
                if type==1 and self.tab2 then
                    selectedIndex=self.tab2.selectedIndex
                elseif type==2 and self.tab1 then
                    selectedIndex=self.tab1.selectedIndex
                end
                self["layerTab"..i]:setPosition(ccp(0,0))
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

function ladderRankDialog:tick()
    for i=1,2 do
          if self["tab"..i]~=nil and self["tab"..i].tick and self.selectedTabIndex+1==i then
            self["tab"..i]:tick()
        end
    end
end

function ladderRankDialog:dispose()
    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end
    self.tab1=nil
    self.tab2=nil
    self.layerTab1=nil
    self.layerTab2=nil

    G_rp("public/killRace/killRaceImage")
end