--表白屋幸运者小面板
acBbwLuckerSDNew=newSmallDialog:new()
function acBbwLuckerSDNew:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acBbwLuckerSDNew:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    self:initRankList(self.dataTb.peopleTb)
end

function acBbwLuckerSDNew:initRankList(luckerTb)    
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width,self.bgSize.height - 50 - 10))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 10))
    tvBg:setOpacity(0)
    self.bgLayer:addChild(tvBg)
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if luckerTb then
                return SizeOfTable(luckerTb)
            end
            return 0
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(self.bgSize.width,105)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local bgSprite = G_addScale9Sp(cell, ccp(10, 0), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(G_getW(tvBg) - 20, 100), {anchorCcp=ccp(0, 0), childNum=1})
            
            local cellH = 100
            local luckerData = luckerTb[idx+1]
            local uid = luckerData[2] or 0
            local uName = luckerData[3] or ""
            local pic = luckerData[5] or playerVoApi:getDefaultPic(1)
            local apic = luckerData[6] or ""
            local bpic = luckerData[7] or ""

            local posY = cellH * 0.5
            local lW,lH = 120,0
            local rW,rH = 150,0
            local playerPic = playerVoApi:getPlayerPhotoSpGroup(pic,{apic,bpic},"Icon_BG.png",nil,uid)
            playerPic:setAnchorPoint(ccp(0.5,0.5))
            playerPic:setPosition(ccp(lW * 0.5,posY))
            cell:addChild(playerPic, 2)

            -- 姓名
            local nameTitle = GetTTFLabel(getlocal("RankScene_name"),G_t4)
            nameTitle:setAnchorPoint(ccp(0,1))
            cell:addChild(nameTitle, 2)

            local lbName=GetTTFLabel(uName,G_t5)
            lbName:setAnchorPoint(ccp(0,0))
            cell:addChild(lbName, 2)

            lH = nameTitle:getContentSize().height + lbName:getContentSize().height + 10

            nameTitle:setPosition(ccp(lW-10,cellH - (cellH - lH) * 0.5))
            lbName:setPosition(lW-10, (cellH - lH) * 0.5)

            local ticketTitle = GetTTFLabel(getlocal("ac_bbw_ticket"),G_t4)
            ticketTitle:setAnchorPoint(ccp(0,1))
            cell:addChild(ticketTitle, 2)

            local lbTicket=GetTTFLabel(tostring(luckerData[1]),G_t5)
            lbTicket:setAnchorPoint(ccp(0,0))
            cell:addChild(lbTicket, 2)

            rH = ticketTitle:getContentSize().height + lbTicket:getContentSize().height + 10

            ticketTitle:setPosition(self.bgSize.width-rW,cellH - (cellH - rH) * 0.5)
            lbTicket:setPosition(self.bgSize.width-rW,(cellH - rH) * 0.5)

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(ccp(0,5))
    tvBg:addChild(tv)
    tv:setMaxDisToBottomOrTop(80)
end

function acBbwLuckerSDNew:dispose()
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end