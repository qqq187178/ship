-- 欧米伽小队世界地图入口界面
omegaTeamMainDialog = commonDialog:new()

function omegaTeamMainDialog:new(landData, layerNum)
	local nc = {}
	setmetatable(nc, self)
	self.__index = self
	self.landData = landData
	self.layerNum = layerNum

    G_ap("public/defenceEnemy/defenceEnemyImage")
    G_ap("public/acNewUI")

    G_ap("boatImage/newUI2/newUI_build")
    
	return nc
end

function omegaTeamMainDialog:resetTab()
	self.panelLineBg:setVisible(false)
    
    require "luascript/script/game/scene/gamedialog/omegaTeam/omegaTeamMainTab1"
    require "luascript/script/game/scene/gamedialog/omegaTeam/omegaTeamMainTab2"
    self.tabObj = {omegaTeamMainTab1, omegaTeamMainTab2}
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

function omegaTeamMainDialog:initTableView()
    G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})
	self:tabClick(self.selectedTabIndex)
end

function omegaTeamMainDialog:tabClick(idx)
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

function omegaTeamMainDialog:tick()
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

function omegaTeamMainDialog:dispose()
    G_rp("public/defenceEnemy/defenceEnemyImage")
    G_rp("public/acNewUI")

    G_rp("boatImage/newUI2/newUI_build")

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