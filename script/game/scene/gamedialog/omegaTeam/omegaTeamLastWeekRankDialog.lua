-- 欧米伽小队上周排行奖励以及排行数据
omegaTeamLastWeekRankDialog = commonDialog:new()

function omegaTeamLastWeekRankDialog:new(layerNum, closeCallback)
	local nc = {}
	setmetatable(nc, self)
	self.__index = self
	self.layerNum = layerNum
    self.closeCallback = closeCallback

    G_ap("public/defenceEnemy/defenceEnemyImage")
    G_ap("public/acNewUI")

	return nc
end

function omegaTeamLastWeekRankDialog:resetTab()
	self.panelLineBg:setVisible(false)
    
    require "luascript/script/game/scene/gamedialog/omegaTeam/omegaTeamRankTab1"
    require "luascript/script/game/scene/gamedialog/omegaTeam/omegaTeamRankTab2"
    self.tabObj = {omegaTeamRankTab1, omegaTeamRankTab2}
	self.tabNum = SizeOfTable(self.tabObj)
    local index = 0
    local tabBtnItemSpaceX = 3
    for k, tabBtnItem in pairs(self.allTabs) do
        local btnItemFirstPosX = (G_VisibleSizeWidth - (tabBtnItem:getContentSize().width * self.tabNum + tabBtnItemSpaceX * (self.tabNum - 1))) / 2 + (tabBtnItem:getContentSize().width / 2)
        local btnItemPosY = G_VisibleSizeHeight - tabBtnItem:getContentSize().height / 2 - 80
        tabBtnItem:setPosition(btnItemFirstPosX + index * (tabBtnItem:getContentSize().width + tabBtnItemSpaceX), btnItemPosY)
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function omegaTeamLastWeekRankDialog:initTableView()
    G_addSp(self.bgLayer, ccp(0, 0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})

	self:tabClick(self.selectedTabIndex)

end

function omegaTeamLastWeekRankDialog:tabClick(idx)

    if idx == 1 then -- 没排行数据的处理
        local rankData = omegaTeamVoApi:getLastWeekRankData() or {}
        if SizeOfTable(rankData) <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_fqdzz_no_rank"),30)
            self:tabClickColor(self.oldSelectedTabIndex)
            do return end
        end
    end

	for k, v in pairs(self.allTabs) do
        if v:getTag() == idx then
            v:setEnabled(false)
            self.selectedTabIndex = idx
        else
        	v:setEnabled(true)
        end
    end
    local tabIndex = idx + 1
    if self["tab" .. tabIndex] == nil then
        local tab = self.tabObj[tabIndex]:new(self)
        self["tab" .. tabIndex] = tab
        self["layerTab" .. tabIndex] = tab:init()
        self.bgLayer:addChild(self["layerTab" .. tabIndex], 1)
    end
    for i = 1, self.tabNum do
        local tabPos = ccp(999333, 0)
        local tabVisible = false
        if i == tabIndex then
            tabPos = ccp(0, 0)
            tabVisible = true
        end
        if self["layerTab" .. i] ~= nil then
            self["layerTab" .. i]:setPosition(tabPos)
            self["layerTab" .. i]:setVisible(tabVisible)
        end
    end
end

function omegaTeamLastWeekRankDialog:tick()
	if self then
    	if self.tabNum then
            for i = 1, self.tabNum do
                if self["tab" .. i] and type(self["tab" .. i].tick) == "function" then
                    self["tab" .. i]:tick()
                end
            end
        end
    end
end

function omegaTeamLastWeekRankDialog:dispose()
    if self.closeCallback then
        self.closeCallback()
    end
    
    G_rp("public/defenceEnemy/defenceEnemyImage")
    G_rp("public/acNewUI")

	if self.tabNum then
		for i = 1, self.tabNum do
	        if self["tab" .. i] and type(self["tab" .. i].dispose) == "function" then
	            self["tab" .. i]:dispose()
	        end
	        self["layerTab" .. i] = nil
	        self["tab" .. i] = nil
	    end
	end

	self = nil
end