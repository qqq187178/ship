--表白屋幸运者小面板
acBbwLuckerSDialog=smallDialog:new()
function acBbwLuckerSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acBbwLuckerSDialog:init(layerNum,titleStr,luckerTb)
    self.isTouch=nil
    self.layerNum=layerNum
    self.bgSize=CCSizeMake(600,700)
    self.dialogLayer=CCLayer:create()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    self.bgLayer = G_getNewDialogBg(self.bgSize,titleStr,G_getLS(24,20),nil,self.layerNum,true,close)

    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 20))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 10))
    self.bgLayer:addChild(tvBg)
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if luckerTb then
                return SizeOfTable(luckerTb)
            end
            return 0
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(self.bgSize.width,100)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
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
            cell:addChild(playerPic)

            -- 姓名
            local nameTitle = GetTTFLabel(getlocal("RankScene_name"),G_t4)
            nameTitle:setAnchorPoint(ccp(0,1))
            cell:addChild(nameTitle)

            local lbName=GetTTFLabel(uName,G_t5)
            lbName:setAnchorPoint(ccp(0,0))
            cell:addChild(lbName)

            lH = nameTitle:getContentSize().height + lbName:getContentSize().height + 10

            nameTitle:setPosition(ccp(lW-10,cellH - (cellH - lH) * 0.5))
            lbName:setPosition(lW-10, (cellH - lH) * 0.5)

            local ticketTitle = GetTTFLabel(getlocal("ac_bbw_ticket"),G_t4)
            ticketTitle:setAnchorPoint(ccp(0,1))
            cell:addChild(ticketTitle)

            local lbTicket=GetTTFLabel(tostring(luckerData[1]),G_t5)
            lbTicket:setAnchorPoint(ccp(0,0))
            cell:addChild(lbTicket)

            rH = ticketTitle:getContentSize().height + lbTicket:getContentSize().height + 10

            ticketTitle:setPosition(self.bgSize.width-rW,cellH - (cellH - rH) * 0.5)
            lbTicket:setPosition(self.bgSize.width-rW,(cellH - rH) * 0.5)

            local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("common_line_1.png",CCRect(39, 1, 1, 1),function()end)
            lineSp:setContentSize(CCSizeMake(self.bgSize.width-20,lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0,0))
            lineSp:setPosition(ccp(10,0))
            cell:addChild(lineSp)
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
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
    tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    tv:setPosition(ccp(0,5))
    tvBg:addChild(tv)
    tv:setMaxDisToBottomOrTop(80)

    self:show() 
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    return self.dialogLayer
end

function acBbwLuckerSDialog:dispose()
    self = nil
end