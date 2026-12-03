--成就系统的总览面板
achievementWallDialog=commonDialog:new()

function achievementWallDialog:new()
	local nc={
        avtLayer=nil,
	}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function achievementWallDialog:initTableView()
    self.panelLineBg:setVisible(false)
    -- local panelBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    -- panelBg:setAnchorPoint(ccp(0.5,0))
    -- panelBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-85))
    -- panelBg:setPosition(G_VisibleSizeWidth/2,5)
    -- self.bgLayer:addChild(panelBg)

    require "luascript/script/game/scene/gamedialog/playerDialog/achievementWallLayer"
    self.avtLayer=achievementWallLayer:new()
    local detailLayer=self.avtLayer:initLayer(self.layerNum+1)
    detailLayer:setPosition(0,0)
    self.bgLayer:addChild(detailLayer)
end

function achievementWallDialog:dispose()
    if self.avtLayer and self.avtLayer.dispose then
        self.avtLayer:dispose()
        self.avtLayer=nil
    end
end