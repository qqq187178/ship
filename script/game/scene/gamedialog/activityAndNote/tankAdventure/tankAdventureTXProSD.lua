tankAdventureTXProSD=newSmallDialog:new()

function tankAdventureTXProSD:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventureTXProSD:initContent()
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height
    
    G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight - 80), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth - 40, self.dialogHeight - 80 - 30), {anchorCcp=ccp(0.5, 1)})

    self.taCfg = tankAdventureVoApi:getCfg()
    local isMoved
    local cellH = 470
    local tvLen = #self.taCfg.txeffect + 1
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.bgLayer, ccp(0, 40), self.layerNum, CCSizeMake(self.dialogWidth,self.dialogHeight - 90 - 40), callFun, callFun2, cellH, tvLen, {childNum=3,touchNum=3})
end

function tankAdventureTXProSD:tvHandler(cell,idx,cellH)
    if idx == 0 then
        local titleLb = G_addLb(cell, ccp(self.dialogWidth/2, cellH - 20), getlocal("tankAdventure_Lb44"), G_getLS(24,18), {anchorCcp = ccp(0.5,0.5)})
        G_addSp(cell, ccp(self.dialogWidth/2-5-G_getW(titleLb)/2, cellH - 20), "tankAdventure_nTXTitleBg1.png", {anchorCcp = ccp(1,0.5)})
        G_addSp(cell, ccp(self.dialogWidth/2+5+G_getW(titleLb)/2, cellH - 20), "tankAdventure_nTXTitleBg2.png", {anchorCcp = ccp(0,0.5)})
        local tPosY = cellH - 50
        for k, v in pairs(self.taCfg.txchance) do
            local textBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, tPosY), "tankAdventure_txCellBg0.png", CCRect(25, 25, 1, 1), CCSizeMake(485, 45), {anchorCcp=ccp(0.5, 1)})
            G_addSp(textBg, ccp(20, G_getH(textBg)/2), "tankAdventure_txQuality"..k..".png", {anchorCcp = ccp(0,0.5)})
            G_addLb(textBg, ccp(280, G_getH(textBg)/2), (v*100).."%", G_getLS(20,20), {anchorCcp = ccp(0.5,0.5)})

            tPosY = tPosY - 52.5
        end
    else
        local useCfg = self.taCfg.txeffect[idx]
        if useCfg then
            local titleLb = G_addLb(cell, ccp(self.dialogWidth/2, cellH - 20), getlocal("tankAdventure_TX_pName_"..useCfg.t), G_getLS(24,18), {anchorCcp = ccp(0.5,0.5)})
            G_addSp(cell, ccp(self.dialogWidth/2-5-G_getW(titleLb)/2, cellH - 20), "tankAdventure_nTXTitleBg1.png", {anchorCcp = ccp(1,0.5)})
            G_addSp(cell, ccp(self.dialogWidth/2+5+G_getW(titleLb)/2, cellH - 20), "tankAdventure_nTXTitleBg2.png", {anchorCcp = ccp(0,0.5)})
            local tPosY = cellH - 50
            for k, v in pairs(useCfg.x) do
                local textBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, tPosY), "tankAdventure_txCellBg0.png", CCRect(25, 25, 1, 1), CCSizeMake(485, 45), {anchorCcp=ccp(0.5, 1)})
                G_addSp(textBg, ccp(20, G_getH(textBg)/2), "tankAdventure_txQuality"..k..".png", {anchorCcp = ccp(0,0.5)})
                G_addWrapLb(textBg, ccp(425/2+60, G_getH(textBg)/2), getlocal("tankAdventure_TXGroup_property_"..useCfg.t,{v*100}), G_getLS(20,18), 420, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
                tPosY = tPosY - 52.5
            end
        end
    end
end

function tankAdventureTXProSD:disposeOther() 

end

function tankAdventureTXProSD:tick() 
    
end