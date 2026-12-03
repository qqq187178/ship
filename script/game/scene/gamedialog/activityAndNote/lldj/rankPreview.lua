--[[
	--排行榜奖励预览
]]
rankPreview=newSmallDialog:new()

function rankPreview:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acPlaneGame/acPlaneGame2")
    return nc
end

function rankPreview:dispose()
    G_rp("public/acPlaneGame/acPlaneGame2")
end

function rankPreview:initContent()
    local tvH = self.conH-20
    local tvY = 15
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0, tvY)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.contentBg, ccp(0, tvY + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW, G_SH), {anchorCcp=ccp(0, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
    local touchBlockBot=G_addScale9Sp(self.contentBg, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW, G_SH), {anchorCcp=ccp(0, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})

end


function rankPreview:eventHandler(handler,fn,idx,cel)
    local rankList=self.dataTb.rankList
    local openType=self.dataTb.openType
    self.tabIdx=self.dataTb.tabIdx
    local cellH=100
    if fn=="numberOfCellsInTableView" then
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.conW, cellH)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg6.png", CCRect(5,9,1,1), CCSizeMake(self.conW-20, cellH-2), {anchorCcp=ccp(0,0)} )
        
        local sy=G_getH(backSprie)*0.5
        
        local curIdx=idx+1
        local info = rankList[curIdx]
        local titleStr = ""
        local mc = info.mc or info.id
        local firstNum = mc[1]
        local secondNum = mc[2]

        if firstNum == secondNum then 
            titleStr = firstNum
        else 
            if curIdx>=#rankList then 
                titleStr = firstNum .."+"
            else 
                titleStr = firstNum .. "-" .. secondNum
            end
        end

        local cellStr="acPlaneGame2_rankCellBkg"..(curIdx<=3 and curIdx or 4)..".png"
        local bg=G_addSp(backSprie, ccp(0,0), cellStr, {anchorCcp=ccp(0,0)})
        bg:setScaleX(G_getW(backSprie)/G_getW(bg))
        bg:setScaleY(G_getH(backSprie)/G_getH(bg))
        
        G_addSp(cell, ccp(60, sy), "acPlaneGame2_rankNumBkg.png", {anchorCcp=ccp(0.5,0.5)})
        if curIdx==1 then
            G_addSp(cell, ccp(60, sy), "top1.png", {anchorCcp=ccp(0.5,0.5)})
        else
            G_addLb(cell,ccp(60, sy),titleStr,G_t6,{anchorCcp=ccp(0.5,0.5)})
        end

        local rTb=FormatItem(info.r, true, true)
        for k,v in pairs(rTb) do
            local sx=120+(k-1)*75
            local icon=G_addItem(cell, self.layerNum, ccp(sx, sy), 70, v, {anchorCcp=ccp(0,0.5), touchNum=3, isShowNum=true})
        end

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end