warTaleRaidRewardSD=newSmallDialog:new()

function warTaleRaidRewardSD:new()
    local nc={

    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function warTaleRaidRewardSD:initContent()
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    if self.dataTb.reward and #self.dataTb.reward > 0 then
        local cellH=135
        local len=#self.dataTb.reward
        local function callFun(cell,idx,cellH)
            self:tvHandler(cell,idx,cellH)
        end
        local function callFun2(isMoved)
            self.isMoved = isMoved
        end
        self.tv = G_addTv2(self.bgLayer, ccp(5,10), self.layerNum+1, CCSizeMake(self.dialogWidth-10, self.dialogHeight-80), callFun, callFun2, cellH, len, {anchorPoint=ccp(0,0),childNum = 5,touchNum=3})
    end

end

function warTaleRaidRewardSD:tvHandler(cell,idx,cellH)
    local cellBgPic = "newUI_bkg9.png"
    if idx%2 == 1 then
        cellBgPic = "newUI_bkg9.png"
    end
    local cellBg = G_addScale9Sp(cell, ccp((self.dialogWidth-10)/2,cellH/2), cellBgPic, CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-20, cellH-10), {anchorCcp=ccp(0.5,0.5),childNum=2,callFun=function ()end,layerNum=self.layerNum,touchNum=9})

    G_addLb(cellBg, ccp(30,G_getH(cellBg)-25), getlocal("championshipWar_checkpoint_numth",{idx+1}), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})

    for k, v in pairs(FormatItem(self.dataTb.reward[idx+1])) do
        G_addItem(cellBg, self.layerNum+1, ccp(45+75*(k-1)+30,40), 60, v, {anchorCcp=ccp(0.5,0.5),touchNum=5,isShowNum=true,childNum=5})
    end

end

function warTaleRaidRewardSD:disposeOther() 
    
end