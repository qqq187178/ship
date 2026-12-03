tankAdventureTXCombineSD=newSmallDialog:new()

function tankAdventureTXCombineSD:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventureTXCombineSD:initContent()
    base:addNeedRefresh(self)
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    self:refresh() 
end

function tankAdventureTXCombineSD:refresh() 
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    local gCfg = tankAdventureVoApi:getCfg().txgroud
    local gLvTb1,gLvTb2 = tankAdventureVoApi:getTXGroudLv()

    local isMoved
    local cellH = 140
    local tvLen = #gCfg
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.thisNode, ccp(0, 10), self.layerNum, CCSizeMake(self.dialogWidth,self.dialogHeight - 80), callFun, callFun2, cellH, tvLen, {childNum=3,touchNum=0})
end

function tankAdventureTXCombineSD:tvHandler(cell,idx,cellH)
    local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH/2), "tankAdventure_txCellBg0.png", CCRect(25, 25, 1, 1), CCSizeMake(self.dialogWidth - 20, 130), {anchorCcp = ccp(0.5, 0.5), childNum = 9, layerNum = self.layerNum, touchNum = 4, opacity = 255})
    local gCfg = tankAdventureVoApi:getCfg().txgroud[idx+1]
    local gLvTb1,gLvTb2 = tankAdventureVoApi:getTXGroudLv()

    G_addSp(cellBg, ccp(10,G_getH(cellBg)/2), "tankAdventure_txGroup"..(idx+1)..".png", {anchorCcp = ccp(0,0.5),scale = 1})
    G_addLb(cellBg, ccp(44, 15), getlocal("fightLevel",{gLvTb1[idx+1]}), 20, {anchorCcp = ccp(0.5,0.5)})
    for k, v in pairs(gCfg.condition) do
        local lbColor = ccc3(145,145,145)
        local lbStr
        if k == gLvTb1[idx+1] then
            lbColor = G_ColorOrange2
        end
        if gCfg.sx[2] and gCfg.sx[2] == "vt" then
            lbStr = "("..v..")"..getlocal("tankAdventure_TXGroup_property_hpvt",{gCfg.s[1][k]*100,gCfg.s[2][k]*100})
        else
            lbStr = "("..v..")"..getlocal("tankAdventure_TXGroup_property_"..gCfg.sx[1],{gCfg.s[1][k]*100})
        end
        G_addLb(cellBg, ccp(G_getLS(135, 100), G_getH(cellBg)/2+(#gCfg.condition*25-5)/2-25*(k-1)+5), lbStr, G_getLS(20, 16), {anchorCcp = ccp(0,1),fColor = lbColor})
    end

end

function tankAdventureTXCombineSD:disposeOther() 
    base:removeFromNeedRefresh(self)
end

function tankAdventureTXCombineSD:tick() 
    
end