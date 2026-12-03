acHygdBoxSDialog=newSmallDialog:new()

function acHygdBoxSDialog:new(itemTb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.itemTb = itemTb

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function acHygdBoxSDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if tolua.cast(self.contentBg, "CCSprite") == nil then
        do return end
    end

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    self.tvW=bgWidth
    self.tvH=124
    self.tvLen=#self.itemTb
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.contentBg, ccp(0,80), self.layerNum+2, CCSizeMake(self.tvW, bgHeight-90), callFun, callFun2, self.tvH, self.tvLen)

    local function close()
        self:close()
    end
    G_addBtn(self.contentBg, self.layerNum+1, ccp(self.tvW/2,10), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", close, {anchorCcp=ccp(0.5,0)})
end

function acHygdBoxSDialog:tvHandler(cell,idx,cellH)

    local itemBg = G_addScale9Sp(cell, ccp(10,0), "newCellBg.png", CCRect(14,14,14,14), CCSizeMake(self.tvW-20,114), {anchorCcp=ccp(0,0)})
    G_addItem(itemBg, self.layerNum, ccp(20,G_getH(itemBg)/2), 80, self.itemTb[idx+1], {anchorCcp=ccp(0,0.5),isShowNum=true})
    local itemName,itemDesc
    itemName = self.itemTb[idx+1].name
    itemDesc = getlocal(self.itemTb[idx+1].desc)
    G_addLb(itemBg, ccp(120,G_getH(itemBg)-15), itemName, G_getLS(20,16), {anchorCcp=ccp(0,1)})
    G_addWrapLb(itemBg, ccp(120,G_getH(itemBg)-45), itemDesc, G_getLS(20,16), G_getW(itemBg)-140, {anchorCcp=ccp(0,1)})
    
end