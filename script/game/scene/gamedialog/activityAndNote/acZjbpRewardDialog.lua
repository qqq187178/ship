acZjbpRewardDialog=newSmallDialog:new()

function acZjbpRewardDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 710
	return nc
end

function acZjbpRewardDialog:initContent()
    local tvY = 20
    local tvH = self.dialogHeight-50-tvY
    self.vo= acZjbpVoApi:getAcVo()
    local function callBack(...)
        return self:eventHandler(...)
    end
    
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)
end

function acZjbpRewardDialog:eventHandler(handler,fn,idx,cel)
    local rankList = self.vo.acCfg.rankList
    if fn=="numberOfCellsInTableView" then
        if(next(rankList)==nil)then
            return 0
        end
        return #rankList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(540, 120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellIdx = idx+1
        local rankRData = rankList[cellIdx]

        local bgstr = "ac_zjbp_rank_floor"..cellIdx..".png"
        if cellIdx > 3 then
            bgstr = "ac_zjbp_task_sc9.png"
        end
        local bkg
        if idx < 3 then 
            bkg = G_addSp(cell, ccp(270, 47), bgstr, {anchorCcp=ccp(0.5, 0.5)})
        else 
            bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(14, 14, 1, 1),function()end)
            bkg:setPosition(ccp(270, 47))
            bkg:setContentSize(CCSize(520, 112))
            cell:addChild(bkg)
        end
        if cellIdx <= 3 then
            local rank = idx +1
            local rankicon = "ac_yjxd_rank_icon"..cellIdx..".png"
            local icon = G_addSp(bkg, ccp(20, 50), rankicon, {anchorCcp=ccp(0, 0.5)})
        else
            local ranksmall = G_addSp(bkg, ccp(30, 50), "ac_zjbp_rank_4.png", {anchorCcp=ccp(0, 0.5)})
            local Numstr = rankRData.range[1].."-"..rankRData.range[2]
            if rankRData.range[2] == 99999 then
                Numstr = rankRData.range[1].."+"
            end
            if rankRData.range[1] == rankRData.range[2] then
                Numstr = rankRData.range[1]
            end
            G_addWrapLb(ranksmall, ccp(ranksmall:getContentSize().width/2, ranksmall:getContentSize().height/2), getlocal(Numstr), 20, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        end 
        
        local tipsLabel=GetTTFLabel(getlocal("ac_zjbp_reward_des",{FormatNumber(rankRData.pointNeed)}),20)
        tipsLabel:setAnchorPoint(ccp(0,0.5))
        tipsLabel:setPosition(146,bkg:getContentSize().height - 16)
        bkg:addChild(tipsLabel)
        tipsLabel:setVisible(false)

        local rd = FormatItem(rankRData.r, nil, true)
        local itemW1 = 67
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
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0))
            icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),22))
            bkg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
    
            if v.type == "p" then
                G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acZjbpRewardDialog:dispose()
   
end




