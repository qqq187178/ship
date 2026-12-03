
-- 贸易战 个人护航报告界面
tradeWarReportDialog=commonDialog:new()

function tradeWarReportDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectedTabIndex = tabIdx or 0
    nc.useResetTabNew = 1
    G_ap("public/tradeWar/tradeWarReportImage")
    return nc
end

function tradeWarReportDialog:dispose()

    for i=1,2 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/tradeWar/tradeWarReportImage")
end

function tradeWarReportDialog:initTableView()
    self:switchTab(self.selectedTabIndex + 1)
end

function tradeWarReportDialog:tabClick(idx)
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

function tradeWarReportDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if(tabType==1) then
        if self.tab1==nil then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarReportDialogTab"
                self.tab1=tradeWarReportDialogTab:new()
                self.layerTab1=self.tab1:init(self.layerNum,self,tabType)
                self.bgLayer:addChild(self.layerTab1)
            end
            tradeWarVoApi:requestRecordListData(showTab)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function showTab()
                require "luascript/script/game/scene/gamedialog/tradeWar/tradeWarReportDialogTab"
                self.tab2=tradeWarReportDialogTab:new()
                self.layerTab2=self.tab2:init(self.layerNum,self,tabType)
                self.bgLayer:addChild(self.layerTab2)
            end
            tradeWarVoApi:request2GetTradeLog(showTab)
        end
    end

    for i=1,2 do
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

function tradeWarReportDialog:tick()
end