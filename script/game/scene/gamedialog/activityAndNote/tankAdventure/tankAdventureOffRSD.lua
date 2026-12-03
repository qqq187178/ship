tankAdventureOffRSD=newSmallDialog:new()

function tankAdventureOffRSD:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行 
function tankAdventureOffRSD:initContent()
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    self.bgLayer:setOpacity(0)
    -- self.titleBg:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    local bgSp = G_addSp_noPlist(self.bgLayer, "public/tankAdventure/tankAdventure_offRewardBg.png", ccp(self.dialogWidth/2, -5), {anchorCcp=ccp(0.5, 0)})
    local titleY = 521
    local itemTb = {}
    if self.dataTb.rewardTb[1] then
        for k, v in pairs(FormatItem(self.dataTb.rewardTb[1])) do
            if v.num > 0 then
                table.insert(itemTb,v)
            end
        end
    end
    if self.dataTb.rewardTb[2] then
        local tempItemTb = {g={}}
        for k, v in pairs(self.dataTb.rewardTb[2]) do
            for kk, vv in pairs(v) do
                local temp = {}
                temp["lot_"..string.sub(k,-1,-1).."_"..kk] = vv --假道具
                table.insert(tempItemTb.g,temp)
            end 
        end
        for k, v in pairs(FormatItem(tempItemTb)) do
            if v.num > 0 then
                table.insert(itemTb,v)
            end
        end
    end
    self.itemTb = itemTb

    G_addLb(bgSp, ccp(G_getW(bgSp)/2, titleY), getlocal("tankAdventure_Lb25"), G_getLS(22, 18), {anchorCcp = ccp(0.5,0.5), fColor = ccc3(51,51,51), childNum = 9})
    G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-30, titleY), "", "ac_lhlj_close1_1.png", "ac_lhlj_close1_1.png", function ()
        self:closeNew()
    end, {anchorCcp=ccp(0.5,0.5),touchNum=9})

    local btn, menu, lb = G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)/2,63), getlocal("confirm"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", function ()
        self:closeNew()
    end, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    lb:setColor(ccc3(51,51,51))

    -- 防止点穿
    G_addScale9Sp(bgSp, ccp(0, G_getH(bgSp)-140), "BlackAlphaBg.png", CCRect(240, 60, 1, 2), CCSizeMake(G_getW(bgSp), 140), {anchorCcp = ccp(0, 0),layerNum=self.layerNum,touchNum=6,opacity=0})
    G_addScale9Sp(bgSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(bgSp), 115), {anchorCcp = ccp(0,0),layerNum=self.layerNum,touchNum=6,opacity=0})

    self:refresh() 
end

function tankAdventureOffRSD:refresh() 
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    local rewardBg = G_addScale9Sp(self.thisNode, ccp(self.dialogWidth * 0.5, 110), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(self.dialogWidth-35, self.dialogHeight-110-140), {anchorCcp = ccp(0.5,0)})
    local itemW = 80
    local itemS = 15

    local cellH = (itemW + itemS)
    local len = math.ceil(#self.itemTb/5)
    local isMoved
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        isMoved = isMoved
    end
    G_addTv2(rewardBg, ccp(0, 10), self.layerNum, CCSizeMake(G_getW(rewardBg),G_getH(rewardBg)-20), callFun, callFun2, cellH, len, {childNum=3,touchNum=6})
end

function tankAdventureOffRSD:tvHandler(cell,idx,cellH)
    local itemW = 80
    local itemS = 15
    for i = 1, 5, 1 do
        if self.itemTb[idx*5+i] then
            G_addItem(cell, self.layerNum, ccp(20 + (i-1)*(itemW + itemS) + itemW/2,cellH/2), itemW, self.itemTb[idx*5+i], {childNum = 3,anchorCcp = ccp(0.5,0.5),touchNum = 5,isShowNum = true,formatNum = true})
        end
    end
end

function tankAdventureOffRSD:disposeOther() 

end

function tankAdventureOffRSD:tick() 
    
end