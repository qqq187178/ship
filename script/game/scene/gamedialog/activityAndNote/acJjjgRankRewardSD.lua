-- 集结进攻 排行奖励预览弹板

acJjjgRankRewardSD=newSmallDialog:new()

function acJjjgRankRewardSD:new(rTb)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.rData = rTb
    nc.tvW = 540

    G_ap("public/acYjxd/acYjxd")
    G_ap("public/acYjxd/acYjxd1")

	return nc
end

function acJjjgRankRewardSD:disposeOther()
    G_rp("public/acYjxd/acYjxd")
    G_rp("public/acYjxd/acYjxd1")
end

function acJjjgRankRewardSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    if params.bottomDeco then
        self.bottomDeco = params.bottomDeco
    end

    if params.closeBtnPic then
        self.closeBtnPic = params.closeBtnPic
    end

    if params.tvW then
        self.tvW = params.tvW
    end

    if params.botDesc then
        self.botDesc = params.botDesc
    end
end

function acJjjgRankRewardSD:initContent()
    local tvY = 20
    local tvX = self.dialogWidth/2-self.tvW/2

    if self.botDesc then -- 一行描述
        local descLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, tvY), self.botDesc, G_getLS(20, 18), self.dialogWidth-15, {anchorCcp=ccp(0.5, 0), lbType="center"})
        tvY = tvY + G_getH(descLb) + 5
    end
    local tvH = self.dialogHeight-50-tvY

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(tvX,tvY))
    self.bgLayer:addChild(self.tv,5)
end

function acJjjgRankRewardSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.rData
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvW, 95)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx+1
        local rankRData = self.rData[cellIdx]

        local bgstr = "ac_yjxd_rank_"..cellIdx..".png"
        if cellIdx > 3 then
            bgstr = "ac_yjxd_rank_4.png"
        end
        local bkg
        if idx < 3 then 
            bkg = G_addSp(cell, ccp(self.tvW/2, 47), bgstr, {anchorCcp=ccp(0.5, 0.5)})
        else 
            bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(14, 14, 1, 1),function()end)
            bkg:setPosition(ccp(self.tvW/2, 47))
            bkg:setContentSize(CCSize(self.tvW, 89))
            cell:addChild(bkg)
        end
        if cellIdx <= 3 then
            local rank = idx +1
            local rankicon = "ac_yjxd_rank_icon"..cellIdx..".png"
            local icon = G_addSp(bkg, ccp(20, 45), rankicon, {anchorCcp=ccp(0, 0.5)})
        else
            local ranksmall = G_addSp(bkg, ccp(35, 45), "ac_yjxd_rank_icon4.png", {anchorCcp=ccp(0, 0.5)})

            local Numstr = rankRData.range[1].."-"..rankRData.range[2]
            if rankRData.range[2] == 99999 then
                Numstr = rankRData.range[1].."+"
            end
            if rankRData.range[1] == rankRData.range[2] then
                Numstr = rankRData.range[1]
            end
            G_addWrapLb(ranksmall, ccp(ranksmall:getContentSize().width/2, ranksmall:getContentSize().height/2), getlocal(Numstr), 20, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        end 

        local rd = FormatItem(rankRData.r, nil, true)
        local itemW1 = 70
        local midW1 = 10
        local sx = 180
        for k,v in pairs(rd) do
            local icon,iconScale
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setAnchorPoint(ccp(0.5,0))
            icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),10))
            bkg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
    
            if v.type == "p" then
                G_showPropDetail2(v.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
            end
        end
       
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end